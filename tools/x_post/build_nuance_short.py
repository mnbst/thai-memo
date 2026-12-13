"""語の使い方（kind=nuance）の YouTube ショートを作る。

pick_study_post.py が書いた <out>/short.json（study_posts.json の short）から、
問いかけ → ✕ よくある間違い → ○ 正しい文（ネイティブ音声2回）→ 使い分け → アプリ、
の5場面の縦動画（1080×1920、15秒前後）を <out>/post.mp4 に作る。タイトルは <out>/title.txt。

音声は Google Cloud TTS（Chirp3-HD）。日本語のナレーションは少し速め（1.15倍）。
場面の長さは音声の長さで決まる。
"""

from __future__ import annotations

import argparse
import json
import subprocess
from pathlib import Path

from google.cloud import texttospeech
from PIL import Image, ImageDraw, ImageFont

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
W, H = 1080, 1920
BG = (1, 44, 224)  # アプリアイコンの青
WHITE = (255, 255, 255)
SUB = (200, 212, 255)
RED = (255, 90, 90)
GREEN = (90, 230, 140)
JA_BOLD = HERE / "fonts" / "NotoSansJP-Bold.otf"
JA_MID = HERE / "fonts" / "NotoSansJP-Regular.otf"
THAI = ROOT / "google_fonts" / "NotoSansThai-SemiBold.ttf"
LATIN = ROOT / "google_fonts" / "NotoSans-Medium.ttf"
ICON = ROOT / "assets" / "appicon.png"
JA_VOICE = "ja-JP-Chirp3-HD-Aoede"
TH_VOICE = "th-TH-Chirp3-HD-Kore"
JA_RATE = 1.15
# 同じ文の2回目の前の間（秒）。
REPEAT_GAP = 0.5


def font(path: Path, size: int) -> ImageFont.FreeTypeFont:
    # 太字が取れなかったときは標準の太さで描く。
    if not path.exists() and path == JA_BOLD:
        path = JA_MID
    return ImageFont.truetype(str(path), size)


def draw_scene(path: Path, lines: list[tuple[str, Path, int, tuple, int]]) -> None:
    """lines は (文, フォント, 大きさ, 色, 下の間)。縦の中央に並べ、下にアプリ名を置く。"""
    img = Image.new("RGB", (W, H), BG)
    d = ImageDraw.Draw(img)
    blocks = []
    for text, fpath, size, color, gap in lines:
        f = font(fpath, size)
        while d.textlength(text, font=f) > W - 120 and size > 30:
            size -= 4
            f = font(fpath, size)
        blocks.append((text, f, color, d.textbbox((0, 0), text, font=f), gap))
    total = sum(b[3][3] - b[3][1] + b[4] for b in blocks)
    y = (H - total) // 2 - 80
    for text, f, color, box, gap in blocks:
        d.text(((W - d.textlength(text, font=f)) / 2, y - box[1]), text, font=f, fill=color)
        y += box[3] - box[1] + gap
    icon = Image.open(ICON).convert("RGBA").resize((72, 72))
    img.paste(icon, (W // 2 - 190, H - 230), icon)
    d.text((W // 2 - 100, H - 218), "まいにちタイ語", font=font(JA_MID, 44), fill=SUB)
    img.save(path)


def synth(client, path: Path, text: str, lang: str) -> None:
    response = client.synthesize_speech(
        input=texttospeech.SynthesisInput(text=text),
        voice=texttospeech.VoiceSelectionParams(
            language_code=lang, name=JA_VOICE if lang == "ja-JP" else TH_VOICE
        ),
        audio_config=texttospeech.AudioConfig(
            audio_encoding=texttospeech.AudioEncoding.MP3,
            speaking_rate=JA_RATE if lang == "ja-JP" else 1.0,
        ),
    )
    path.write_bytes(response.audio_content)


def ffmpeg(*args: str) -> None:
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", *args], check=True)


def duration(path: Path) -> float:
    out = subprocess.run(
        ["ffprobe", "-v", "error", "-show_entries", "format=duration",
         "-of", "csv=p=0", str(path)],
        capture_output=True, text=True, check=True,
    )
    return float(out.stdout.strip())


def scene_audio(work: Path, name: str, clips: list[Path], pause: float) -> Path:
    """場面の音声。複数あれば間を挟んでつなぎ、最後に pause 秒の間を足す。無ければ無音。"""
    out = work / f"{name}.wav"
    if not clips:
        ffmpeg("-f", "lavfi", "-i", "anullsrc=r=44100:cl=stereo", "-t", str(pause), str(out))
        return out
    inputs, filters = [], []
    for i, clip in enumerate(clips):
        inputs += ["-i", str(clip)]
        pad = REPEAT_GAP if i < len(clips) - 1 else pause
        filters.append(f"[{i}:a]aresample=44100,apad=pad_dur={pad}[x{i}]")
    joined = "".join(f"[x{i}]" for i in range(len(clips)))
    ffmpeg(*inputs, "-filter_complex",
           ";".join(filters) + f";{joined}concat=n={len(clips)}:v=0:a=1[out]",
           "-map", "[out]", "-ac", "2", str(out))
    return out


def build(short: dict, out: Path) -> Path:
    work = out / "short_work"
    work.mkdir(parents=True, exist_ok=True)
    right, wrong = short["right"], short["wrong"]
    (p1, p2) = short["points"]
    scenes = [
        ("s1", [(short["hook"][0], JA_BOLD, 84, WHITE, 40),
                (short["hook"][1], JA_BOLD, 84, WHITE, 0)],
         [(short["hook_voice"], "ja-JP")], 0.3),
        ("s2", [("× よくある間違い", JA_BOLD, 64, RED, 60),
                (wrong["thai"], THAI, 120, WHITE, 30),
                (wrong["roman"], LATIN, 52, SUB, 0)],
         [(short["wrong_voice"], "ja-JP")], 0.2),
        ("s3", [("○ 正しくは", JA_BOLD, 64, GREEN, 60),
                (right["thai"], THAI, 120, WHITE, 30),
                (right["kana"], JA_MID, 54, SUB, 16),
                (right["roman"], LATIN, 52, SUB, 50),
                ("＝" + right["ja"], JA_BOLD, 64, WHITE, 0)],
         [(right["thai"], "th-TH"), (right["thai"], "th-TH")], 0.4),
        ("s4", [(p1["thai"], THAI, 110, WHITE, 16), (p1["kana"], JA_MID, 50, SUB, 30),
                (p1["ja"], JA_BOLD, 66, WHITE, 90),
                (p2["thai"], THAI, 110, WHITE, 16), (p2["kana"], JA_MID, 50, SUB, 30),
                (p2["ja"], JA_BOLD, 66, WHITE, 0)],
         [(short["points_voice"], "ja-JP")], 0.4),
        ("s5", [("毎日1文、単語に分けて", JA_BOLD, 64, WHITE, 30),
                ("アプリ「まいにちタイ語」", JA_BOLD, 64, WHITE, 0)],
         [], 1.5),
    ]
    client = texttospeech.TextToSpeechClient()
    parts = []
    for name, lines, voices, pause in scenes:
        image = work / f"{name}.png"
        draw_scene(image, lines)
        clips = []
        for i, (text, lang) in enumerate(voices):
            clip = work / f"{name}_{i}.mp3"
            # 同じ文の2回目は1回目の音声を使い回す。
            if i and text == voices[i - 1][0]:
                clip = work / f"{name}_{i - 1}.mp3"
            else:
                synth(client, clip, text, lang)
            clips.append(clip)
        audio = scene_audio(work, name, clips, pause)
        video = work / f"{name}.mp4"
        ffmpeg("-loop", "1", "-i", str(image), "-i", str(audio),
               "-t", f"{duration(audio):.3f}", "-c:v", "libx264", "-pix_fmt", "yuv420p",
               "-r", "30", "-c:a", "aac", "-b:a", "128k", "-shortest", str(video))
        parts.append(video)
    listing = work / "list.txt"
    listing.write_text("".join(f"file '{p.resolve()}'\n" for p in parts), encoding="utf-8")
    final = out / "post.mp4"
    ffmpeg("-f", "concat", "-safe", "0", "-i", str(listing), "-c", "copy", str(final))
    return final


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--out", default="build/x_post")
    args = parser.parse_args()
    out = Path(args.out)
    short = json.loads((out / "short.json").read_text(encoding="utf-8"))
    final = build(short, out)
    (out / "title.txt").write_text(short["title"], encoding="utf-8")
    print(f"{final}（{duration(final):.1f}秒）")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
