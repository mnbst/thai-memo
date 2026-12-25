"""読み上げ音声から、音節ごとの声の高さの線を作る（build_pitch_short.py 用）。

音節の切れ目は、タイ語の音声認識モデル（AIResearch.in.th の wav2vec2-large-xlsr-53-th、
CC BY-SA 4.0）に例文の文字を順に当てはめて決める。アプリの発音採点（lib/core/pronunciation）の
切れ目は声調のお手本に合わせる方式で、普通の速さの読み上げでは最大0.2秒ずれた（2026-12-25 に3本で比較）。

当てはまりが悪い・声の高さが取れないときは PitchError。呼び出し側は線の無い動画に切り替える。
"""

from __future__ import annotations

import difflib
import json
import re
from functools import lru_cache
from pathlib import Path

import numpy as np
import parselmouth

MODEL = "airesearch/wav2vec2-large-xlsr-53-th"
# 変えたら post-daily-x.yml のキャッシュの key も変える。
REVISION = "3155938c549b23eee16b1d4b55dcb161b7fe4bcf"
RATE = 16000
PAD = 0.1  # 前後に足す無音（頭の音が最初のコマに押し込まれないように）
STEP = 0.005
# 聞き取った文字と例文の一致の下限と、音節ごとの当てはまり（対数確率の平均）の下限。
MIN_MATCH = 0.75
MIN_SCORE = -4.0
MIN_SYLLABLE = 0.06  # 秒
MIN_VOICED = 6  # コマ（30ms）
MOVE = 1.5  # 半音。これ以上動いたら「上げる」「下げる」と言う
MAX_JUMP = 5  # 半音。隣のコマとこれ以上離れたら読み違いとみなす


class PitchError(Exception):
    """線を出せるだけの確かさが無い。"""


def split_syllables(words: list[dict]) -> list[dict]:
    """単語分解を音節（タイ文字とローマ字）に分ける。"""
    out = []
    for w in words:
        romans = [r for r in re.split(r"[\s-]+", w["pronunciation"]) if r]
        thai = w.get("syllables") or []
        if not thai or len(thai) != len(romans):
            raise PitchError(f"音節の数が読みと合わない: {w['word']}")
        out += [{"th": t, "ro": r} for t, r in zip(thai, romans)]
    return out


@lru_cache(maxsize=1)
def _model():
    from huggingface_hub import hf_hub_download
    from transformers import Wav2Vec2FeatureExtractor, Wav2Vec2ForCTC

    model = Wav2Vec2ForCTC.from_pretrained(MODEL, revision=REVISION, use_safetensors=False).eval()
    extractor = Wav2Vec2FeatureExtractor.from_pretrained(MODEL, revision=REVISION)
    vocab = json.loads(Path(hf_hub_download(MODEL, "vocab.json", revision=REVISION)).read_text())
    return model, extractor, vocab


def _align(logp: np.ndarray, targets: list[int], blank: int) -> list[tuple[int, int]]:
    """CTC の強制アラインメント。targets それぞれの [始まり, 終わり) のコマを返す。"""
    states = [blank]
    for token in targets:
        states += [token, blank]
    frames, count = len(logp), len(states)
    if frames < len(targets):
        raise PitchError("音声が文より短い")
    best = np.full((frames, count), -np.inf)
    back = np.zeros((frames, count), int)
    best[0, :2] = logp[0, states[:2]]
    for t in range(1, frames):
        for j in range(count):
            options = [(best[t - 1, j], j)]
            if j:
                options.append((best[t - 1, j - 1], j - 1))
            if j > 1 and states[j] != blank and states[j] != states[j - 2]:
                options.append((best[t - 1, j - 2], j - 2))
            value, back[t, j] = max(options)
            best[t, j] = value + logp[t, states[j]]
    j = count - 1 if best[-1, -1] > best[-1, -2] else count - 2
    if not np.isfinite(best[-1, j]):
        raise PitchError("文字を音声に当てはめられない")
    path = np.zeros(frames, int)
    for t in range(frames - 1, -1, -1):
        path[t] = j
        j = back[t, j]
    spans = []
    for k in range(len(targets)):
        hit = np.flatnonzero(path == 2 * k + 1)
        spans.append((int(hit[0]), int(hit[-1]) + 1))
    return spans


def find_syllables(wav: Path, thai: list[str]) -> tuple[list[tuple[float, float]], float, float]:
    """音節ごとの (始まり, 終わり) 秒と、聞き取りの一致（0〜1）、一番悪い音節の当てはまりを返す。"""
    import torch

    model, extractor, vocab = _model()
    sound = parselmouth.Sound(str(wav)).convert_to_mono().resample(RATE)
    samples = np.pad(sound.values[0].astype(np.float32), int(PAD * RATE))
    with torch.inference_mode():
        inputs = extractor(samples, sampling_rate=RATE, return_tensors="pt").input_values
        logp = torch.log_softmax(model(inputs).logits[0], -1).numpy()

    blank = model.config.pad_token_id
    targets = [(vocab[c], i) for i, s in enumerate(thai) for c in s if c in vocab]
    if {i for _, i in targets} != set(range(len(thai))):
        raise PitchError("モデルの知らない文字だけの音節がある")
    spans = _align(logp, [t for t, _ in targets], blank)

    # 聞き取り（区切りの | は比べない）
    letters = {v: k for k, v in vocab.items()}
    heard, previous = "", blank
    for token in logp.argmax(1):
        if token not in (previous, blank):
            heard += letters[int(token)]
        previous = token
    match = difflib.SequenceMatcher(None, heard.replace("|", ""), "".join(thai), autojunk=False).ratio()

    second = len(samples) / RATE / len(logp)
    edges, scores = [], []
    for i in range(len(thai)):
        own = [(span, token) for span, (token, k) in zip(spans, targets) if k == i]
        edges.append((own[0][0][0] * second - PAD, own[-1][0][1] * second - PAD))
        scores.append(float(np.mean([logp[a:b, token].max() for (a, b), token in own])))
    # 隣どうしの間の真ん中を切れ目にする
    length = sound.duration
    cuts = [0.0] + [(a[1] + b[0]) / 2 for a, b in zip(edges, edges[1:])] + [length]
    return list(zip(cuts, cuts[1:])), match, min(scores)


def snap(sound: parselmouth.Sound, cuts: list[float]) -> list[float]:
    """切れ目が音の途中にあり、近くに 6dB 以上小さい所（子音の閉鎖）があれば、そこへ寄せる。"""
    level = sound.to_intensity(minimum_pitch=150, time_step=STEP)
    times, values = level.xs(), level.values[0]
    out = []
    for cut in cuts:
        near = np.flatnonzero(np.abs(times - cut) <= 0.08)
        if len(near):
            low = near[np.argmin(values[near])]
            here = np.interp(cut, times, values)
            # 声の出始め・消え際へ寄せないよう、反対側でも音が戻る谷だけを使う。
            side = -1 if times[low] < cut else 1
            beyond = (times - times[low]) * side
            back = values[(beyond > 0) & (beyond <= 0.08)]
            if (here - values[low] >= 6 and here > values.max() - 20
                    and len(back) and back.max() - values[low] >= 6):
                cut = float(times[low])
        out.append(cut)
    return out


def motion(line: np.ndarray, low: float, high: float) -> str:
    """線の形から、まねする動きの言葉を付ける（line は半音、low / high は文全体の範囲）。

    始まりと終わりだけで比べると、途中で大きく動く音節が「高いまま」になるので、山と谷も見る。
    「〜まま」は、線がほぼ平らなときだけ使う。
    """
    start, end = line[0], line[-1]
    peak, bottom = line.max(), line.min()
    up_down = min(peak - start, peak - end)
    down_up = min(start - bottom, end - bottom)
    if max(up_down, down_up) >= MOVE:
        return "上げて下げる" if up_down >= down_up else "下げて上げる"
    if abs(end - start) >= MOVE:
        return "上げる" if end > start else "下げる"
    # 片側だけ大きく動いて少し戻る形は、大きい方の動きで言う。
    rise = (line - np.minimum.accumulate(line)).max()
    fall = (np.maximum.accumulate(line) - line).max()
    if max(rise, fall) >= MOVE:
        return "上げる" if rise > fall else "下げる"
    place = (line.mean() - low) / max(high - low, 1.0)
    return "高いまま" if place > 2 / 3 else "低いまま" if place < 1 / 3 else "そのまま"


def pitch_lines(wav: Path, syllables: list[dict], male: bool) -> dict:
    """音節ごとの声の高さの線 {syl: [{th, ro, p: [[秒, 半音]], cap}], lo, hi}。"""
    spans, match, score = find_syllables(wav, [s["th"] for s in syllables])
    print(f"切れ目: 聞き取りの一致 {match:.2f}、一番悪い音節 {score:.2f}")
    if match < MIN_MATCH or score < MIN_SCORE:
        raise PitchError(f"音声と文の当てはまりが悪い（一致 {match:.2f}、音節 {score:.2f}）")

    sound = parselmouth.Sound(str(wav))
    cuts = [0.0, *snap(sound, [a for a, _ in spans[1:]]), sound.duration]
    if min(b - a for a, b in zip(cuts, cuts[1:])) < MIN_SYLLABLE:
        raise PitchError("短すぎる音節がある")
    pitch = sound.to_pitch_ac(time_step=STEP, pitch_floor=65 if male else 110,
                              pitch_ceiling=320 if male else 480)
    hz, times = pitch.selected_array["frequency"], pitch.xs()

    out, lines = [], []
    for syllable, start, end in zip(syllables, cuts, cuts[1:]):
        index = np.flatnonzero((times >= start) & (times < end) & (hz > 0))
        if len(index) < MIN_VOICED:
            raise PitchError(f"声の高さが取れない音節がある: {syllable['th']}")
        # 途切れるか、高さが急に跳ぶ（倍の高さに読み違える）所で分け、一番長い所だけを使う。
        jump = (np.diff(index) > 3) | (np.abs(np.diff(12 * np.log2(hz[index]))) > MAX_JUMP)
        run = max(np.split(index, np.flatnonzero(jump) + 1), key=len)
        if len(run) < max(MIN_VOICED, len(index) / 2):
            raise PitchError(f"声の高さが途切れている音節がある: {syllable['th']}")
        # 隣の音節と声が続く側は、移り変わりの15msを落とす。
        if len(run) > 16:
            head = 3 if run[0] > 0 and hz[run[0] - 1] > 0 else 0
            tail = 3 if run[-1] + 1 < len(hz) and hz[run[-1] + 1] > 0 else 0
            run = run[head:len(run) - tail]
        line = 12 * np.log2(hz[run])
        line = np.convolve(np.pad(line, 3, mode="edge"), np.ones(7) / 7, "valid")
        lines.append(line)
        out.append({**syllable, "p": [[float(t), float(v)] for t, v in zip(times[run], line)]})
    low, high = float(min(x.min() for x in lines)), float(max(x.max() for x in lines))
    for syllable, line in zip(out, lines):
        syllable["cap"] = motion(line, low, high)
    return {"syl": out, "lo": low, "hi": high}
