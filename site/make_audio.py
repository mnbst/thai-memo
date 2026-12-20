#!/usr/bin/env python3
"""layout: cards の記事にあるフレーズの音声を static/audio/ に作る（まだ無い文だけ）。

文の声はアプリのお手本と同じ Google Cloud TTS の Chirp3-HD（男性の一人称・文末だけ男性の声）。
単語だけだと Chirp3-HD は声調が崩れる（มา が下がる、ม้า が上がらない、ซวย が別の音になる。声の高さを
測って確認、2026-12-20）ので、短い語は Neural2-C で作る。
使い方: python3 site/make_audio.py（gcloud にログインしておく）
"""
import base64
import json
import re
import subprocess
from concurrent.futures import ThreadPoolExecutor

import build

PROJECT = "thai-memo-67139"
WORD = "th-TH-Neural2-C"
WORD_MAX = 7  # この文字数までは単語として扱う（長い語は Chirp3-HD のほうが聞き取りやすい）
FEMALE, MALE = "th-TH-Chirp3-HD-Kore", "th-TH-Chirp3-HD-Charon"


def phrases():
    found = set()
    for t in build.LANGS.values():
        for p in (build.ROOT / t["src"]).glob("*.md"):
            head, _, text = p.read_text(encoding="utf-8").partition("\n\n")
            if "\nlayout: cards" not in head:
                continue
            for block in re.split(r"\n\s*\n", text):
                if block.lstrip().startswith("|"):
                    rows = [[c.strip() for c in l.strip().strip("|").split("|")] for l in block.strip().split("\n")]
                    found |= {build.thai_only(p[1]) for p in build.phrase_rows(rows) or []}
    return sorted(found)


def synth(token, thai):
    male = thai.startswith("ผม") or thai.endswith("ครับ")
    voice = MALE if male else WORD if len(thai) <= WORD_MAX else FEMALE
    body = {
        "input": {"text": thai},
        "voice": {"languageCode": "th-TH", "name": voice},
        "audioConfig": {"audioEncoding": "MP3"},
    }
    # トークンをコマンドの引数に出さないよう、ヘッダーは標準入力で渡す
    r = subprocess.run(
        ["curl", "-sS", "--max-time", "30", "-H", "@-", "-d", json.dumps(body),
         "https://texttospeech.googleapis.com/v1/text:synthesize"],
        input=f"Authorization: Bearer {token}\nx-goog-user-project: {PROJECT}\nContent-Type: application/json\n",
        capture_output=True, text=True, check=True,
    )
    data = json.loads(r.stdout)
    if "audioContent" not in data:
        raise RuntimeError(f"{thai}: {data}")
    out = build.ROOT / "static" / build.audio_path(thai)[1:]
    out.parent.mkdir(exist_ok=True)
    out.write_bytes(base64.b64decode(data["audioContent"]))
    print(out.name, thai)


def main():
    todo = [t for t in phrases() if not (build.ROOT / "static" / build.audio_path(t)[1:]).exists()]
    if todo:
        token = subprocess.check_output(["gcloud", "auth", "print-access-token"], text=True).strip()
        with ThreadPoolExecutor(6) as ex:
            list(ex.map(lambda t: synth(token, t), todo))
    print(f"{len(todo)} 件を作成")


if __name__ == "__main__":
    main()
