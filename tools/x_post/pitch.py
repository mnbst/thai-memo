"""例文の音節ごとに、声調を表す直線と言葉を作る（build_pitch_short.py 用）。

線は声調ごとに決まった直線で、読み上げの実際の高さではない（文の中では声調が崩れ、実際の
高さを描くと習った声調と違って見えるため）。音声からは、音節の時刻と長さだけを取る。

音節の切れ目は、タイ語の音声認識モデル（AIResearch.in.th の wav2vec2-large-xlsr-53-th、
CC BY-SA 4.0）に例文の文字を順に当てはめて決める。アプリの発音採点（lib/core/pronunciation）の
切れ目は声調のお手本に合わせる方式で、普通の速さの読み上げでは最大0.2秒ずれた（2026-12-25 に3本で比較）。

当てはまりが悪いときは PitchError。呼び出し側は線の無い動画に切り替える。
"""

from __future__ import annotations

import difflib
import json
import unicodedata
from functools import lru_cache
from pathlib import Path

import numpy as np
import parselmouth

from syllables import PitchError, split_syllables  # noqa: F401 - 呼び出し側は pitch から読む

MODEL = "airesearch/wav2vec2-large-xlsr-53-th"
# 変えたら post-daily-x.yml のキャッシュの key も変える。
REVISION = "3155938c549b23eee16b1d4b55dcb161b7fe4bcf"
RATE = 16000
PAD = 0.1  # 前後に足す無音（頭の音が最初のコマに押し込まれないように）
STEP = 0.005
# 聞き取った文字と例文の一致の下限と、音節ごとの当てはまり（対数確率の平均）の下限。
MIN_MATCH = 0.75
MIN_SCORE = -4.0
MIN_SYLLABLE = 0.04  # 秒
MIN_WIDTH = 0.08  # 秒。線の横の長さの下限（短い音節の線が点にならないように）

# 声調の名前、まねする動きの言葉、直線の始まりと終わりの高さ（0=低い、1=高い）。
# 高声と上昇声は同じ向きで、高声は真ん中より上、上昇声は真ん中より下に置く。
TONES = {
    "mid": ("平声", "まっすぐ", (0.5, 0.5)),
    "low": ("低声", "低くまっすぐ", (0.08, 0.08)),
    "falling": ("下降声", "下げる", (0.95, 0.1)),
    "high": ("高声", "高い所で上げる", (0.6, 1.0)),
    "rising": ("上昇声", "低い所から上げる", (0.0, 0.4)),
}
# 画面に出す声調の名前と動きの言葉（日本語は TONES）。韓国語の名前はアプリ（app_ko.arb の tone*）と同じ。
TONES_L10N = {
    "en": {
        "mid": ("Mid", "keep it flat"), "low": ("Low", "flat and low"),
        "falling": ("Falling", "drop it"), "high": ("High", "rise, up high"),
        "rising": ("Rising", "rise from low"),
    },
    "ko": {
        "mid": ("평성", "평평하게"), "low": ("저성", "낮고 평평하게"),
        "falling": ("하강성", "내리기"), "high": ("고성", "높은 데서 올리기"),
        "rising": ("상승성", "낮은 데서 올리기"),
    },
}
# ローマ字読みの声調記号（分解した結合文字）。無ければ平声。
MARKS = {"\u0300": "low", "\u0302": "falling", "\u0301": "high", "\u030c": "rising"}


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


def _listen(sound: parselmouth.Sound) -> tuple[np.ndarray, str, int]:
    """音声認識の結果。コマごとの文字の対数確率、聞き取った文字（区切りなし）、サンプル数を返す。"""
    import torch

    model, extractor, vocab = _model()
    mono = sound.convert_to_mono().resample(RATE)
    samples = np.pad(mono.values[0].astype(np.float32), int(PAD * RATE))
    with torch.inference_mode():
        inputs = extractor(samples, sampling_rate=RATE, return_tensors="pt").input_values
        logp = torch.log_softmax(model(inputs).logits[0], -1).numpy()

    blank = model.config.pad_token_id
    letters = {v: k for k, v in vocab.items()}
    heard, previous = "", blank
    for token in logp.argmax(1):
        if token not in (previous, blank):
            heard += letters[int(token)]
        previous = token
    return logp, heard.replace("|", ""), len(samples)


def hear(wav: Path) -> str:
    """音声から聞き取ったタイ文字。"""
    return _listen(parselmouth.Sound(str(wav)))[1]


def find_syllables(wav: Path, thai: list[str]) -> tuple[list[tuple[float, float]], float, float]:
    """音節ごとの (始まり, 終わり) 秒と、聞き取りの一致（0〜1）、一番悪い音節の当てはまりを返す。"""
    model, _, vocab = _model()
    sound = parselmouth.Sound(str(wav))
    logp, heard, samples = _listen(sound)

    blank = model.config.pad_token_id
    targets = [(vocab[c], i) for i, s in enumerate(thai) for c in s if c in vocab]
    if {i for _, i in targets} != set(range(len(thai))):
        raise PitchError("モデルの知らない文字だけの音節がある")
    spans = _align(logp, [t for t, _ in targets], blank)

    match = difflib.SequenceMatcher(None, heard, "".join(thai), autojunk=False).ratio()

    second = samples / RATE / len(logp)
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
    edges = [0.0, *cuts, sound.duration]
    for before, cut, after in zip(edges, cuts, edges[2:]):
        # 短い音節をつぶさないよう、隣の切れ目までの4割より先へは動かさない。
        near = np.flatnonzero((times >= cut - min(0.08, 0.4 * (cut - before)))
                              & (times <= cut + min(0.08, 0.4 * (after - cut))))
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


def tone_of(roman: str) -> str:
    """ローマ字読み（1音節）の声調。"""
    found = {MARKS[c] for c in unicodedata.normalize("NFD", roman) if c in MARKS}
    if len(found) > 1:
        raise PitchError(f"声調記号が2つある読み: {roman}")
    return found.pop() if found else "mid"


def tone_lines(wav: Path, syllables: list[dict], lang: str = "ja") -> list[dict]:
    """音節ごとの {th, ro, tone, cap, line, width, from, to, cut}。

    from / to は声の出ている間（音声の中の秒）、width は線の長さ（秒）、cut は頭の子音も含む音節の範囲。
    """
    spans, match, score = find_syllables(wav, [s["say"] for s in syllables])
    print(f"切れ目: 聞き取りの一致 {match:.2f}、一番悪い音節 {score:.2f}")
    if match < MIN_MATCH or score < MIN_SCORE:
        raise PitchError(f"音声と文の当てはまりが悪い（一致 {match:.2f}、音節 {score:.2f}）")

    sound = parselmouth.Sound(str(wav))
    cuts = [0.0, *snap(sound, [a for a, _ in spans[1:]]), sound.duration]
    if min(b - a for a, b in zip(cuts, cuts[1:])) < MIN_SYLLABLE:
        raise PitchError("短すぎる音節がある")
    pitch = sound.to_pitch_ac(time_step=STEP, pitch_floor=65, pitch_ceiling=480)
    voiced, times = pitch.selected_array["frequency"] > 0, pitch.xs()

    out = []
    for syllable, start, end in zip(syllables, cuts, cuts[1:]):
        cut = [start, end]
        # 線は声の出ている間に伸ばす（頭の子音や、語尾のあとの無音では動かさない）。
        own = times[(times >= start) & (times < end) & voiced]
        if len(own) and own[-1] - own[0] >= MIN_SYLLABLE:
            start, end = float(own[0]), float(own[-1])
        tone = tone_of(syllable["ro"])
        name, cap, line = TONES[tone]
        name, cap = TONES_L10N.get(lang, {}).get(tone, (name, cap))
        out.append({**syllable, "tone": name, "cap": cap, "line": line,
                    "width": max(end - start, MIN_WIDTH), "from": start, "to": end, "cut": cut})
    return out
