#!/usr/bin/env python3
"""声調の線付きの例文（lines.json）の音声と、音節ごとの時刻を作る（まだ無い文だけ）。

lines.json の words を手で書いてから実行すると、static/audio/line/<id>.mp3 を作り、times を書き足す。
声と切れ目の出し方は X・YouTube の動画と同じ（tools/x_post/pitch.py）。作り直すときは times を消す。
使い方: uv run --python 3.12 --with-requirements tools/x_post/requirements-pitch.txt site/make_lines.py
        （gcloud と ffmpeg が要る。音声認識モデル約1.2GBを初回だけ落とす）
"""
import base64
import json
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent
sys.path.insert(0, str(ROOT.parent / "tools" / "x_post"))
from pitch import PitchError, tone_lines  # noqa: E402

PROJECT = "thai-memo-67139"
DATA = ROOT / "lines.json"
VOICES = {
    "female": ("Kore", "Aoede", "Leda"),
    "male": ("Charon", "Puck", "Orus"),
}


def synth(token, thai, voice, path):
    body = {
        "input": {"text": thai},
        "voice": {"languageCode": "th-TH", "name": f"th-TH-Chirp3-HD-{voice}"},
        "audioConfig": {"audioEncoding": "LINEAR16"},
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
    raw = path.with_suffix(".raw.wav")
    raw.write_bytes(base64.b64decode(data["audioContent"]))
    trim = "silenceremove=start_periods=1:start_threshold={}dB"
    ffmpeg("-i", raw, "-af", f"{trim.format(-45)},areverse,{trim.format(-50)},areverse,"
                             "adelay=60:all=1,apad=pad_dur=0.15", path)


def ffmpeg(*args):
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", *map(str, args)], check=True)


def make(token, item, tmp):
    syllables = [{"say": s["th"], **s} for w in item["words"] for s in w["syl"]]
    for voice in VOICES[item["voice"]]:
        wav = tmp / f"{item['id']}.wav"
        synth(token, "".join(s["th"] for s in syllables), voice, wav)
        try:
            lines = tone_lines(wav, syllables)
        except PitchError as error:
            print(f"別の声にする（{item['id']} {voice}）: {error}", file=sys.stderr)
            continue
        out = ROOT / "static" / "audio" / "line" / f"{item['id']}.mp3"
        out.parent.mkdir(parents=True, exist_ok=True)
        ffmpeg("-i", wav, "-b:a", "64k", out)
        item["times"] = [[round(l["from"], 3), round(l["to"], 3)] for l in lines]
        print(item["id"], voice)
        return
    raise SystemExit(f"どの声でも線を出せない: {item['id']}")


def main():
    items = json.loads(DATA.read_text(encoding="utf-8"))
    todo = [i for i in items if "times" not in i]
    if todo:
        token = subprocess.check_output(["gcloud", "auth", "print-access-token"], text=True).strip()
        with tempfile.TemporaryDirectory() as tmp:
            for item in todo:
                make(token, item, Path(tmp))
        # 1文を1行にして、差分を読みやすくする
        rows = ",\n".join(json.dumps(i, ensure_ascii=False) for i in items)
        DATA.write_text(f"[\n{rows}\n]\n", encoding="utf-8")
    print(f"{len(todo)} 件を作成")


if __name__ == "__main__":
    main()
