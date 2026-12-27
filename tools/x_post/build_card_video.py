"""Tips・ガイドのカード画像（tip_card_screenshot.dart が書く 9:16 の PNG）を、
読み切れる尺の静止画の縦動画（1080x1920）にする。YouTube Shorts は動画しか出せないため。

尺は本文の文字数から決める（読む速さ 1秒あたり READ_CPS 字＋余白）。
--bgm を渡すと BGM を敷く（build_video.py と同じ大きさ・フェード）。

  python tools/x_post/build_card_video.py --card build/x_post/card.png \
    --text build/x_post/text.txt --out build/x_post/post.mp4 [--bgm build/x_post/bgm.mp3]
"""

from __future__ import annotations

import argparse
import subprocess
import sys
from pathlib import Path

from build_video import SIZES, _bgm_graph

# 英語は1語の字数が多いので、1秒に読む字数も多い。
READ_CPS = {"ja": 7, "en": 14, "ko": 7}
MIN_S = 8
MAX_S = 30


def seconds_for(text: str, lang: str = "ja") -> int:
    chars = len("".join(text.split()))
    return max(MIN_S, min(MAX_S, round(chars / READ_CPS[lang]) + 3))


def build(card: Path, seconds: int, target: Path, bgm: Path | None) -> bool:
    width, height = SIZES["tiktok"]
    total_ms = seconds * 1000
    command = ["ffmpeg", "-y", "-loop", "1", "-framerate", "30", "-i", str(card)]
    if bgm:
        command += ["-stream_loop", "-1", "-i", str(bgm)]
        audio = _bgm_graph(1, total_ms, None)
    else:
        command += ["-f", "lavfi", "-i", "anullsrc=r=44100:cl=stereo"]
        audio = "[1:a]anull[a]"
    # 頭は少しフェードインする。
    video = (f"[0:v]scale={width}:{height}:flags=lanczos,setsar=1,"
             f"fade=t=in:st=0:d=0.4[v]")
    command += [
        "-filter_complex", f"{video};{audio}",
        "-map", "[v]", "-map", "[a]",
        "-t", str(seconds),
        "-c:v", "libx264", "-pix_fmt", "yuv420p", "-r", "30", "-tune", "stillimage",
        "-c:a", "aac", "-b:a", "128k",
        "-movflags", "+faststart",
        str(target),
    ]
    result = subprocess.run(command, capture_output=True, text=True)
    if result.returncode != 0:
        print(result.stderr[-2000:], file=sys.stderr)
        return False
    return True


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--card", type=Path, required=True)
    parser.add_argument("--text", type=Path, required=True, help="尺を決める本文")
    parser.add_argument("--out", type=Path, required=True)
    parser.add_argument("--bgm", type=Path, help="敷く BGM（無ければ付けない）")
    parser.add_argument("--lang", choices=list(READ_CPS), default="ja")
    args = parser.parse_args()
    seconds = seconds_for(args.text.read_text(encoding="utf-8"), args.lang)
    bgm = args.bgm if args.bgm and args.bgm.exists() else None
    print(f"カード動画 {seconds}秒（BGM {'あり' if bgm else 'なし'}）", file=sys.stderr)
    return 0 if build(args.card, seconds, args.out, bgm) else 1


if __name__ == "__main__":
    raise SystemExit(main())
