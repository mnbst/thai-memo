"""「こんな時なんて言う？」の縦動画を作る（build_pitch_short.py が線を出せなかったときの代わり）。

pick_sentence.py --style scene が書いた <out>/sentence.json と <out>/scene.json から、
場面の問いかけ → 画面を切り替えてタイ語・読み・訳 → 単語ごとの意味 → 文をもう一度
→ 学習単語の解説、の縦動画（1080×1920、20〜25秒）を <out>/post.mp4 に作る。
--opening で冒頭を選ぶ（本番の YouTube・TikTok は scene）。ask は場面と問いかけ、scene は場面だけ読んで問いかけを省き、none は
1コマ目からタイ語を出す。scene と none は訳を日本語でも読む。広告に見えないよう、アプリの案内は
入れず、最後の1秒だけ下に小さくアプリ名を出す（案内は説明欄に任せる）。
絵は scene_short.html を Chrome で1コマずつ撮る（タイ文字の声調記号を正しく重ねるため。
Chrome は GitHub のランナーに入っているものを使う）。カナはローマ字から kana.py で作る。
音声は Google Cloud TTS、音の重ね方と BGM は build_video.py と同じ。

  python tools/x_post/build_scene_short.py --out build/x_post --bgm build/x_post/bgm.mp3
"""

from __future__ import annotations

import argparse
import array
import io
import json
import math
import re
import shutil
import subprocess
import sys
import wave
from pathlib import Path

from google.api_core import exceptions, retry
from google.cloud import texttospeech
from playwright.sync_api import sync_playwright

from build_video import build
from kana import to_kana
from pick_sentence import GRAMMAR_MARKERS, SCENE_ASK, scene_question, scene_title, title_lines
from synth_tts import choose_voice

HERE = Path(__file__).resolve().parent
JA_VOICE = "ja-JP-Chirp3-HD-Aoede"
JA_RATE = 1.25
SYNTH_ATTEMPTS = 6
TAKES = 3
SPARE_VOICE = "th-TH-Neural2-C"
# 一時的なエラーだけ、間を空けて最長60秒やり直す（2026-12-24 に UNAVAILABLE 1回で投稿が落ちた）。
SYNTH_RETRY = retry.Retry(
    predicate=retry.if_exception_type(exceptions.ServiceUnavailable, exceptions.InternalServerError),
    initial=2, maximum=15, multiplier=2, timeout=60,
)
SIGN_SECONDS = 1.2  # 最後にアプリ名を出す長さ
FPS = 30
# 疑問文の丁寧語は ค่ะ ではなく คะ になる。
QUESTIONS = GRAMMAR_MARKERS["疑問"]


def voiced(wav: bytes) -> tuple[float, bool]:
    """声の出ている長さ（秒）と、最後まで読み切って静かに終わっているか。"""
    with wave.open(io.BytesIO(wav)) as f:
        samples, step = array.array("h", f.readframes(f.getnframes())), f.getframerate() // 50
    levels = [
        20 * math.log10(max(1.0, math.sqrt(sum(x * x for x in samples[i:i + step]) / step)) / 32768)
        for i in range(0, len(samples) - step, step)
    ]
    return sum(x > -35 for x in levels) / 50, not levels or max(levels[-2:]) < -30


def synth(client, path: Path, text: str, voice: str, rate: float, count: int = TAKES) -> float:
    """読み上げを書き出し、前後の無音を除いた長さ（秒）を返す。

    Chirp3-HD は「มี」のような1語だけの短い文で、約2割がほぼ無音で返る（2026-12-16 に測定）。
    声が短すぎるか途中で切れていれば録り直し、それでも駄目なら SPARE_VOICE で読む。
    同じ文でも頭の約0.3秒（อันนี้ の「อัน」）が抜けて返ることがあるので（2026-12-22 に8回中2回）、
    使える録音を count 回集め、声の一番長いものを使う。
    """
    # 欠けた音は声がほぼ0秒。ครับ のように元から短い語（0.15〜0.2秒）は通す。
    shortest = 0.1 if len(text) <= 8 else 0.03 * len(text)
    takes: list[tuple[float, bytes]] = []
    for attempt in range(SYNTH_ATTEMPTS + count):
        spare = attempt >= SYNTH_ATTEMPTS + len(takes)
        if spare and takes:
            break
        if spare and not voice.startswith("th-TH"):
            raise SystemExit(f"読み上げが欠けたまま直らない: {text}")
        name = SPARE_VOICE if spare else voice
        raw = client.synthesize_speech(
            input=texttospeech.SynthesisInput(text=text),
            voice=texttospeech.VoiceSelectionParams(language_code=name[:5], name=name),
            audio_config=texttospeech.AudioConfig(
                audio_encoding=texttospeech.AudioEncoding.LINEAR16, speaking_rate=rate
            ),
            retry=SYNTH_RETRY,
        ).audio_content
        length, finished = voiced(raw)
        if length >= shortest and (finished or spare):
            takes.append((length, raw))
            if len(takes) == count or spare:
                break
            continue
        print(f"読み上げが欠けたので録り直す: {text}（{name}、声 {length:.2f}秒）", file=sys.stderr)
    if not takes:
        raise SystemExit(f"読み上げが欠けたまま直らない: {text}")
    raw = max(takes, key=lambda x: x[0])[1]
    raw_path = path.with_suffix(".raw.wav")
    raw_path.write_bytes(raw)
    # 語尾は小さく消えるので、頭より低い音量まで残す。
    trim = "silenceremove=start_periods=1:start_threshold={}dB"
    ffmpeg("-i", str(raw_path), "-af",
           f"{trim.format(-45)},areverse,{trim.format(-50)},areverse,apad=pad_dur=0.12", str(path))
    out = subprocess.run(
        ["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", str(path)],
        capture_output=True, text=True, check=True,
    )
    return float(out.stdout)


def ffmpeg(*args: str) -> None:
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", *args], check=True)


def polite_note(words: list[str]) -> str:
    """男女で変わる文末の言い換え。一人称も変わる文や、文末が丁寧語でない文には付けない。"""
    if {"ผม", "ดิฉัน"} & set(words) or not words:
        return ""
    if words[-1] == "ครับ":
        # 「ได้ไหม」のようにまとまった語もあるので語尾で見る。นะ のあとも คะ になる。
        soft = any(w.endswith(QUESTIONS) for w in words) or words[-2:-1] == ["นะ"]
        return f"女性は ครับ を {'คะ' if soft else 'ค่ะ'}（カ）に"
    if words[-1] in ("ค่ะ", "คะ"):
        return f"男性は {words[-1]} を ครับ（クラップ）に"
    return ""


def load_item(out: Path) -> dict:
    """選んだ例文と書き出しを、画面に出す形に揃える。"""
    sentence = json.loads((out / "sentence.json").read_text(encoding="utf-8"))
    scene = json.loads((out / "scene.json").read_text(encoding="utf-8"))
    words = [
        {"word": w["word"], "roman": w["pronunciation"], "kana": to_kana(w["pronunciation"]),
         "meaning": re.sub(r"^[（(]([^（）()]*)[）)]$", r"\1", w["meaning"]),
         "key": w["word"] == sentence["key_word"]}
        for w in sentence["word_breakdown"]
    ]
    return {
        "lang": "ja",
        "ask": [SCENE_ASK],
        "voice": scene_question(scene["hook"]),
        **scene,
        "sentence": sentence,
        "thai_text": sentence["thai_text"],
        "words": words,
        "key": next((w for w in words if w["key"]), None),
        "ja": sentence["japanese_translation"],
        "roman": sentence["pronunciation"],
        "kana": to_kana(sentence["pronunciation"]),
        "note": polite_note([w["word"] for w in words]),
    }


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--out", type=Path, default=Path("build/x_post"))
    parser.add_argument("--bgm", type=Path)
    # 冒頭。ask: 場面＋「なんて言う？」、scene: 場面だけ、none: いきなり例文。
    parser.add_argument("--opening", choices=("ask", "scene", "none"), default="ask")
    args = parser.parse_args()
    out: Path = args.out
    shutil.rmtree(out / "frames", ignore_errors=True)
    (out / "frames").mkdir(parents=True)

    item = load_item(out)
    if item["lang"] != "ja":
        print("線の無い動画は日本語だけ", file=sys.stderr)
        return 1
    thai = item["thai_text"]
    voice = choose_voice(item["sentence"])
    opening = args.opening
    if opening == "scene":
        item["ask"], item["voice"] = [], scene_title(item["hook"])
        item["hook"] = title_lines(item["hook"])
    # 動画の頭ちょうどから鳴らすと再生側で最初の音（อัน の「ア」）が欠けるので、少し待つ。
    lead = 0.0 if opening == "ask" else 0.4

    client = texttospeech.TextToSpeechClient()
    hook_len = 0 if opening == "none" else synth(client, out / "hook.wav", item["voice"], JA_VOICE, JA_RATE)
    thai_len = synth(client, out / "thai.wav", thai, voice, 1.0)
    word_lens = [synth(client, out / f"word{i}.wav", w["word"], voice, 1.0)
                 for i, w in enumerate(item["words"])]
    # 切り替わりの「ポン」
    ffmpeg("-f", "lavfi", "-i",
           "aevalsrc='0.25*exp(-9*t)*(sin(2*PI*1047*t)+0.6*sin(2*PI*1568*t))':d=0.6:s=44100",
           str(out / "pop.wav"))

    # 答えまでが長いと離れるので、間は詰める（問いかけ込みで4秒台）。
    ask = hook_len * max(0.3, 1 - 1.2 * len(SCENE_ASK) / len(item["voice"]))  # 「なんて言う？」のあたり
    cut = lead + hook_len + 0.35  # 考える間
    first = cut + 0.25
    if opening == "scene":
        ask, cut = 1e9, lead + hook_len + 0.2  # 問いかけは出さず、すぐ答えへ
        first = cut + 0.25
    if opening == "none":
        # 切り替えを1コマ目より前に置き、例文が出た状態から始める（サムネイルになる）。
        cut, first = -1.0, 0.7
    ja = first + thai_len + 0.15
    words, t = [], ja + 1.5  # 訳を読む間
    if opening != "ask":
        # 問いかけが無いので、訳は日本語でも読み上げる。
        ja_len = synth(client, out / "ja.wav", item["ja"], JA_VOICE, 1.0)
        t = ja + 0.2 + ja_len + 0.5
    for length in word_lens:
        words.append({"at": t})
        t += max(length + 0.45, 1.0)  # 意味を読む間
    again = t + 0.1
    sign = again + 0.25 + thai_len + 0.2
    point = None
    if item["key"] and item.get("point"):
        # 「〜」は読み上げで余計な音になるので外す。
        text = re.sub("[〜～]", "", "".join(item["point"]))
        point = sign
        sign = point + 0.3 + synth(client, out / "point.wav", text, JA_VOICE, JA_RATE) + 0.2
    times = {"ask": ask, "cut": cut, "ja": ja, "words": words, "again": again, "point": point,
             "sign": sign}
    count = round((sign + SIGN_SECONDS) * FPS)

    with sync_playwright() as p:
        browser = p.chromium.launch(channel="chrome")
        page = browser.new_page(viewport={"width": 1080, "height": 1920})
        page.goto((HERE / "scene_short.html").as_uri())
        page.evaluate("([d, t]) => setup(d, t)", [item, times])
        for i in range(count):
            page.evaluate("t => seek(t)", i / FPS)
            page.screenshot(path=str(out / "frames" / f"frame_{i:04d}.png"))
        browser.close()

    audio = [] if opening == "none" else [("hook.wav", lead), ("pop.wav", cut)]
    audio += [("thai.wav", first), ("thai.wav", again + 0.25)]
    if opening != "ask":
        audio.append(("ja.wav", ja + 0.2))
    if point:
        audio.append(("point.wav", point + 0.3))
    audio += [(f"word{i}.wav", w["at"] + 0.15) for i, w in enumerate(words)]
    (out / "frames.json").write_text(json.dumps({
        "fps": FPS, "count": count,
        "audio": [{"file": f, "at_ms": round(at * 1000)} for f, at in audio],
    }))
    final = build(out, out, "tiktok", out / "post.mp4", args.bgm)
    print(f"{final}（{count / FPS:.1f}秒）")
    return 0 if final else 1


if __name__ == "__main__":
    raise SystemExit(main())
