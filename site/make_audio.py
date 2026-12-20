#!/usr/bin/env python3
"""layout: cards の記事にあるフレーズの音声を static/audio/ に作る（まだ無い文だけ）。

声はアプリのお手本と同じ Google Cloud TTS（Chirp3-HD）。男性の一人称・文末だけ男性の声にする。
使い方: python3 site/make_audio.py（gcloud にログインしておく）
"""
import base64
import json
import re
import subprocess
from concurrent.futures import ThreadPoolExecutor

import build

PROJECT = "thai-memo-67139"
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
                    if build.is_phrases(rows):
                        found |= {build.thai_only(r[1]) for r in rows[2:]}
    return sorted(found)


def synth(token, thai):
    male = thai.startswith("ผม") or thai.endswith("ครับ")
    body = {
        "input": {"text": thai},
        "voice": {"languageCode": "th-TH", "name": MALE if male else FEMALE},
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
