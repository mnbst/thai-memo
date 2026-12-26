"""例文の声調を線で見せる縦動画を作る（YouTube ショートの12時）。

pick_sentence.py --style scene が書いた <out>/sentence.json と <out>/scene.json から、
場面 → 例文を普通の速さで（声に合わせて線が伸びる）→ 訳 → ゆっくり（声調の名前と「上げる」「下げる」の言葉付き）
→ 単語ごとの意味 → もう一度、の縦動画（1080×1920、約20秒）を <out>/post.mp4 に作る。
最後にアプリの紹介（CTA、約16秒）を付け、合わせて約33秒になる。
線は声調ごとに決まった直線で、読み上げの実際の高さではない（pitch.py）。

訳・場面・画面の言葉は scene.json の lang（ja / en / ko）に合わせる。ja 以外の読みはローマ字。

--format x は X の12時用。例文を普通の速さ → ゆっくり → もう一度、と読み上げるだけの動画（1080×1350、4:5）。
場面・訳・単語の意味は動画に入れない。本文は意味当てで、訳と単語の意味はリプライに書く（pick_sentence.py・post_to_x.py）。

線を出せる音声が作れなければ終了コード 1。呼び出し側は線の無い動画に切り替える。

  python tools/x_post/build_pitch_short.py --out build/x_post --bgm build/x_post/bgm.mp3
  python tools/x_post/build_pitch_short.py --out build/x_post --format x
"""

from __future__ import annotations

import argparse
import json
import os
import shutil
import sys
import time
from concurrent.futures import ProcessPoolExecutor
from multiprocessing import get_context
from pathlib import Path

from google.cloud import texttospeech
from playwright.sync_api import sync_playwright

from build_scene_short import FPS, JA_RATE, JA_VOICE, SIGN_SECONDS, ffmpeg, load_item, synth
from build_video import build
from pick_sentence import scene_title, title_lines
from pitch import PitchError, hear, split_syllables, tone_lines
from syllables import REPEAT
from synth_tts import FEMALE_VOICES, MALE_VOICES, choose_voice

HERE = Path(__file__).resolve().parent
SLOW = 0.55
WORD_TAKES = 4  # 単語の読み上げを、1つの声で録り直す回数
WORD_SECONDS = 120  # 録り直しに使う時間の上限（全単語の合計）。CI は動画作り全体を600秒で打ち切る
WORD_RATE = 0.7  # 例文から切り出した単語の速さ（文の中の音は短いので少し遅くする）
LEAD = 0.4  # 動画の頭ちょうどから鳴らすと最初の音が欠ける
HEIGHT = {"tiktok": 1920, "x": 1350}
# 場面と訳を読む声
VOICES = {"ja": JA_VOICE, "en": "en-US-Chirp3-HD-Aoede", "ko": "ko-KR-Chirp3-HD-Aoede"}
HOOK_RATES = {"ja": JA_RATE, "en": 1.1, "ko": 1.15}
# 画面の固定の言葉
LABELS = {
    "ja": {"app": "まいにちタイ語", "high": "高い", "low": "低い", "key": "きょうの単語", "thai": "タイ語"},
    "en": {"app": "Daily Thai", "high": "High", "low": "Low", "key": "Today's word", "thai": "Thai for"},
    "ko": {"app": "매일 태국어", "high": "높음", "low": "낮음", "key": "오늘의 단어", "thai": "태국어"},
}
# 動画の最後に付けるアプリの紹介。(画面の画像, 読み上げ)。画像が無い最後の1つは締めの画面
CTA = {
    "ja": [
        ("cta_images/ja/score.png", "今の文、声に出して言えた？ アプリなら、声調を採点してくれるよ。"),
        ("feature_images/07.png", "単語をタップすると、文字のしくみがわかるよ。"),
        ("feature_images/04.png", "クイズで、覚えたか確かめよう。"),
        ("", "「まいにちタイ語」は無料で始められるよ。アプリ名で検索してみて。"),
    ],
    "en": [
        ("cta_images/en/score.png", "Can you say it out loud? The app scores your tones."),
        ("cta_images/en/word.png", "Tap any word to see how its spelling works."),
        ("../tiktok/shots/en/04.png", "Then take a quiz to see what you remember."),
        ("", "Daily Thai is free to start. Just search for the app by name."),
    ],
    "ko": [
        ("cta_images/ko/score.png", "방금 문장, 소리 내어 말해 봤나요? 앱이 성조를 채점해 줘요."),
        ("cta_images/ko/word.png", "단어를 누르면 글자의 원리를 알 수 있어요."),
        ("../tiktok/shots/ko/04.png", "외웠는지 퀴즈로 확인해 봐요."),
        ("", "‘매일 태국어’는 무료로 시작할 수 있어요. 앱 이름으로 검색해 보세요."),
    ],
}
# 締めの画面の言葉
END_LABELS = {
    "ja": {"free": "無料ではじめられる", "store": "App Store・Google Play で検索"},
    "en": {"free": "Free to start", "store": "Search on App Store & Google Play"},
    "ko": {"free": "무료로 시작", "store": "App Store・Google Play에서 검색"},
}
NEVER = 1e9  # X の動画で出さない場面の時刻


def speak_with_lines(client, out: Path, item: dict) -> tuple[str, float, list[dict]]:
    """例文を読み上げ、線を作る。線を出せない音声なら、同じ性別の別の声で録り直す。"""
    syllables = split_syllables(item["sentence"]["word_breakdown"])
    first = choose_voice(item["sentence"])
    family = MALE_VOICES if first in MALE_VOICES else FEMALE_VOICES
    for voice in [first, *(v for v in family if v != first)]:
        length = synth(client, out / "thai.wav", item["thai_text"], voice, 1.0)
        try:
            lines = tone_lines(out / "thai.wav", syllables, item["lang"])
            if item["lang"] != "ja":
                lines = [{**s, "read": s["ro"]} for s in lines]
            return voice, length, lines
        except PitchError as error:
            print(f"線を出せないので別の声にする（{voice}）: {error}", file=sys.stderr)
    raise PitchError("どの声でも線を出せない")


def speak_words(client, out: Path, lines: list[dict], voice: str) -> list[float]:
    """単語を1語ずつ読み上げて <out>/word<i>.wav に書き、長さ（秒）を返す。

    1語だけを Chirp3-HD に読ませると、ไม่ が「マー」になる、二重子音の2つ目が落ちるなど
    発音が崩れることがある（2026-12-26 に測定。文の中では崩れない）。音声認識で綴りどおりに
    聞き取れる録音が出るまで録り直し、同じ性別の別の声でも出ないか、WORD_SECONDS を過ぎたら、例文の読み上げから切り出す。
    """
    words: list[dict] = []
    for s in lines:
        if s["head"]:
            words.append({"say": "", "th": "", "cut": list(s["cut"])})
        words[-1]["say"] += s["say"]
        words[-1]["th"] += s["th"]
        words[-1]["cut"][1] = s["cut"][1]
    deadline = time.monotonic() + WORD_SECONDS
    return [_speak_word(client, out, out / f"word{i}.wav", w, voice, deadline)
            for i, w in enumerate(words)]


def _speak_word(client, out: Path, path: Path, word: dict, voice: str,
                deadline: float) -> float:
    family = MALE_VOICES if voice in MALE_VOICES else FEMALE_VOICES
    # ๆ だけの語は記号の名前を読まれるので、繰り返す音のほうを渡す。
    text = word["say"] if word["th"] == REPEAT else word["th"]
    for name in [voice, *(v for v in family if v != voice)]:
        for _ in range(WORD_TAKES):
            if time.monotonic() > deadline:
                break
            length = synth(client, path, text, name, 1.0, count=1)
            heard = hear(path)
            if heard == word["say"]:
                print(f"単語: {word['th']}（{name}）")
                return length
            print(f"単語の発音が違うので録り直す: {word['th']} → {heard}（{name}）", file=sys.stderr)
    print(f"単語: {word['th']}（例文から切り出し）")
    start, end = word["cut"]
    length = (end - start) / WORD_RATE
    # 前後の fade は切り口の「プツッ」を消すため
    ffmpeg("-i", str(out / "thai.wav"), "-af",
           f"atrim={start:.3f}:{end:.3f},asetpts=PTS-STARTPTS,atempo={WORD_RATE},"
           f"afade=t=in:d=0.01,afade=t=out:st={max(length - 0.03, 0):.3f}:d=0.03", str(path))
    return length


def shoot(job: tuple[int, int, int, str, dict]) -> None:
    """worker 本おきのコマを撮る。"""
    offset, workers, count, frames, data = job
    with sync_playwright() as p:
        browser = p.chromium.launch(channel="chrome")
        page = browser.new_page(viewport={"width": 1080, "height": HEIGHT[data["format"]]})
        page.goto((HERE / "pitch_short.html").as_uri())
        page.evaluate("d => setup(d)", data)
        for i in range(offset, count, workers):
            page.evaluate("t => seek(t)", i / FPS)
            page.screenshot(path=f"{frames}/frame_{i:04d}.png")
        browser.close()


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--out", type=Path, default=Path("build/x_post"))
    parser.add_argument("--bgm", type=Path)
    parser.add_argument("--format", choices=list(HEIGHT), default="tiktok",
                        help="x はタイ語の読み上げだけの 4:5 の動画")
    args = parser.parse_args()
    out: Path = args.out
    shutil.rmtree(out / "frames", ignore_errors=True)
    (out / "frames").mkdir(parents=True)

    item = load_item(out)
    lang = item["lang"]
    client = texttospeech.TextToSpeechClient()
    try:
        voice, thai_len, lines = speak_with_lines(client, out, item)
    except PitchError as error:
        print(f"声調の線の動画は作らない: {error}", file=sys.stderr)
        return 1
    print("線: " + " / ".join(f"{s['th']} {s['tone']} {s['width']:.2f}秒" for s in lines) + f"（{voice}）")

    if args.format == "x":
        ffmpeg("-i", str(out / "thai.wav"), "-af", f"atempo={SLOW}", str(out / "slow.wav"))
        first = LEAD
        slow = first + thai_len + 0.5
        again = slow + thai_len / SLOW + 0.4
        sign = again + thai_len + 0.3
        data = {
            "format": "x", "lang": lang, "label": LABELS[lang], "syl": lines, "emoji": "", "hook": [], "ja": "", "words": [],
            "plays": [[first, 1], [slow, SLOW], [again, 1]],
            "T": {"cut": 0, "ja": NEVER, "words": [NEVER], "back": NEVER, "sign": sign},
        }
        audio = [("thai.wav", first), ("slow.wav", slow), ("thai.wav", again)]
        return render(out, data, round((sign + SIGN_SECONDS) * FPS), audio, "x", None)

    hook_len = synth(client, out / "hook.wav", scene_title(item["hook"], lang), VOICES[lang], HOOK_RATES[lang])
    ja_len = synth(client, out / "ja.wav", item["ja"], VOICES[lang], 1.0)
    word_lens = speak_words(client, out, lines, voice)
    ffmpeg("-i", str(out / "thai.wav"), "-af", f"atempo={SLOW}", str(out / "slow.wav"))
    # 切り替わりの「ポン」
    ffmpeg("-f", "lavfi", "-i",
           "aevalsrc='0.25*exp(-9*t)*(sin(2*PI*1047*t)+0.6*sin(2*PI*1568*t))':d=0.6:s=44100",
           str(out / "pop.wav"))

    cut = LEAD + hook_len + 0.1
    first = cut + 0.3
    ja = first + thai_len + 0.05
    slow = ja + ja_len + 0.3
    words, t = [], slow + thai_len / SLOW + 0.1
    for length in word_lens:
        words.append(t)
        t += max(length + 0.45, 1.0)  # 意味を読む間
    back = t + 0.1
    again = back + 0.2
    cta, cta_audio, end = add_cta(client, out, again + thai_len + 0.35, lang)
    count = round(end * FPS)

    data = {
        "format": "tiktok", "lang": lang, "label": {**LABELS[lang], **END_LABELS[lang]}, "syl": lines, "emoji": item["emoji"],
        "hook": title_lines(item["hook"], lang), "ja": item["ja"],
        "words": item["words"],
        "plays": [[first, 1], [slow, SLOW], [again, 1]],
        "T": {"cut": cut, "ja": ja, "words": words, "back": back, "sign": NEVER, "cta": cta},
    }
    audio = [*cta_audio, ("hook.wav", LEAD), ("pop.wav", cut), ("thai.wav", first), ("ja.wav", ja),
             ("slow.wav", slow), ("thai.wav", again)]
    audio += [(f"word{i}.wav", at + 0.15) for i, at in enumerate(words)]
    return render(out, data, count, audio, "tiktok", args.bgm)


def add_cta(client, out: Path, start: float, lang: str) -> tuple[list[dict], list[tuple[str, float]], float]:
    """アプリの紹介の場面と読み上げを作り、(場面, 音声, 終わりの時刻) を返す。"""
    scenes, audio, t = [], [], start
    for i, (image, text) in enumerate(CTA[lang]):
        length = synth(client, out / f"cta{i}.wav", text, VOICES[lang], HOOK_RATES[lang])
        scene = {"at": t, "image": image}
        # 同じ名前の録画があれば、画像の画面の部分に重ねる（30fps）
        live = (HERE / image).with_suffix(".mp4") if image else None
        if live and live.exists():
            frames = out.resolve() / f"cta{i}"
            shutil.rmtree(frames, ignore_errors=True)
            frames.mkdir(parents=True)
            ffmpeg("-i", str(live), "-q:v", "2", str(frames / "%03d.jpg"))
            scene["live"] = {"dir": frames.as_uri(), "count": len(list(frames.glob("*.jpg")))}
        scenes.append(scene)
        audio += [("pop.wav", t), (f"cta{i}.wav", t + 0.2)]
        t += 0.2 + length + (0.3 if image else 1.6)  # 締めは検索の文字を読む間を取る
    return scenes, audio, t


def render(out: Path, data: dict, count: int, audio: list[tuple[str, float]],
           fmt: str, bgm: Path | None) -> int:
    """コマを撮り、読み上げを重ねて <out>/post.mp4 にする。"""
    workers = min(4, os.cpu_count() or 1)
    # Linux の既定の fork は、TTS の通信（gRPC）を持ったまま複製されて固まることがある。
    with ProcessPoolExecutor(workers, mp_context=get_context("spawn")) as pool:
        list(pool.map(shoot, [(i, workers, count, str(out / "frames"), data)
                              for i in range(workers)]))

    (out / "frames.json").write_text(json.dumps({
        "fps": FPS, "count": count,
        "audio": [{"file": f, "at_ms": round(at * 1000)} for f, at in audio],
    }))
    final = build(out, out, fmt, out / "post.mp4", bgm)
    selection = out / "selection.json"
    if final and selection.exists():
        # 履歴に残し、線の無い動画と再生回数を比べられるようにする。
        chosen = json.loads(selection.read_text(encoding="utf-8"))
        selection.write_text(json.dumps({**chosen, "video": "pitch", "cta": bool(data["T"].get("cta"))}, ensure_ascii=False),
                             encoding="utf-8")
    print(f"{final}（{count / FPS:.1f}秒）")
    return 0 if final else 1


if __name__ == "__main__":
    raise SystemExit(main())
