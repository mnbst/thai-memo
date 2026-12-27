"""投稿素材（TikTok 用の動画・画像と説明文）を Google Drive のフォルダに置く。

鍵は環境変数 GOOGLE_DRIVE_UPLOAD（secret `google-drive-upload` の JSON。
issue_drive_token.py が作る）。ファイル名の頭に日付と枠を付け、並べたときに
投稿順になるようにする。

  python tools/x_post/upload_to_drive.py --prefix 2026-11-16_0700_ja \\
    build/x_post/post.mp4 build/x_post/text.txt

--record <dir> を付けると、同じ --prefix の分は1回しか置かない（slot_claim.py）。また、全部置けたときに <dir> の例文を TikTok の投稿済みとして
記録する（pick_sentence.py --platform tiktok で選んだ文。次から同じ文を選ばない）。

--replace を付けると洗い替えにする。全部置けたあと、フォルダに残っている前の日の分
（名前が --prefix の日付で始まらないもの）をゴミ箱へ移す。置けなかったときは消さない。
移すのは自動で置いた Tips・ガイド・例文だけで、手で置いた試し用の動画などは残す。

置けなくても投稿（X）は止めない。失敗は終了コード 1 で知らせる。
"""

from __future__ import annotations

import argparse
import json
import mimetypes
import os
import re
import sys
from pathlib import Path

import requests

TOKEN_URL = "https://oauth2.googleapis.com/token"
FILES_URL = "https://www.googleapis.com/drive/v3/files"
UPLOAD_URL = "https://www.googleapis.com/upload/drive/v3/files?uploadType=resumable"
# 自動で置いたファイルの名前（<日付>_<種類>_…）。洗い替えで消すのはこれだけ。
AUTO_NAME = re.compile(r"\d{4}-\d{2}-\d{2}_(tip|guide|sentence)_")


def access_token(config: dict) -> str:
    response = requests.post(
        TOKEN_URL,
        data={
            "client_id": config["client_id"],
            "client_secret": config["client_secret"],
            "refresh_token": config["refresh_token"],
            "grant_type": "refresh_token",
        },
        timeout=30,
    )
    response.raise_for_status()
    return response.json()["access_token"]


def upload(token: str, folder_id: str, path: Path, name: str) -> str:
    """resumable で1ファイル送る（動画が数 MB あるので multipart にしない）。"""
    mime = mimetypes.guess_type(path.name)[0] or "application/octet-stream"
    start = requests.post(
        UPLOAD_URL,
        headers={
            "Authorization": f"Bearer {token}",
            "X-Upload-Content-Type": mime,
        },
        json={"name": name, "parents": [folder_id]},
        timeout=30,
    )
    start.raise_for_status()
    response = requests.put(
        start.headers["Location"],
        headers={"Content-Type": mime},
        data=path.read_bytes(),
        timeout=300,
    )
    response.raise_for_status()
    return response.json()["id"]


def trash_old(token: str, folder_id: str, date: str) -> None:
    """フォルダの中の、自動で置いた前の日の分（名前が date で始まらないもの）をゴミ箱へ移す。"""
    headers = {"Authorization": f"Bearer {token}"}
    params = {
        "q": f"'{folder_id}' in parents and trashed = false",
        "fields": "nextPageToken,files(id,name)",
        "pageSize": 1000,
    }
    old = []
    while True:
        response = requests.get(FILES_URL, headers=headers, params=params, timeout=30)
        response.raise_for_status()
        page = response.json()
        old += [f for f in page["files"]
                if AUTO_NAME.match(f["name"]) and not f["name"].startswith(date)]
        if not page.get("nextPageToken"):
            break
        params["pageToken"] = page["nextPageToken"]
    for file in old:
        requests.patch(
            f"{FILES_URL}/{file['id']}", headers=headers, json={"trashed": True}, timeout=30
        ).raise_for_status()
        print(f"前の分をゴミ箱へ移した: {file['name']}")


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--prefix", required=True, help="ファイル名の頭（日付_枠_言語など）")
    parser.add_argument("files", nargs="+", type=Path)
    parser.add_argument("--record", type=Path, help="TikTok の投稿済みに記録する例文の置き場")
    parser.add_argument("--project", default="", help="--record の記録先の GCP プロジェクト")
    parser.add_argument("--lang", default="ja", help="--record の言語")
    parser.add_argument("--replace", action="store_true",
                        help="置けたら前の日の分をゴミ箱へ移す（--prefix は YYYY-MM-DD で始める）")
    args = parser.parse_args()
    if args.replace and not re.match(r"\d{4}-\d{2}-\d{2}", args.prefix):
        parser.error("--replace のときは --prefix を YYYY-MM-DD で始める")

    raw = os.environ.get("GOOGLE_DRIVE_UPLOAD", "")
    if not raw:
        print("GOOGLE_DRIVE_UPLOAD が無いので Drive には置かない", file=sys.stderr)
        return 1
    config = json.loads(raw)
    token = access_token(config)

    # 記録する分（TikTok 用）は、同じ日の同じ枠を2回置かない。
    slot = f"tiktok/{args.prefix}" if args.record else ""
    if slot:
        from slot_claim import claim, release

        if not claim(args.project, slot):
            return 0

    failed = False
    names = []
    for path in args.files:
        if not path.exists():
            print(f"無いので飛ばす: {path}", file=sys.stderr)
            continue
        name = f"{args.prefix}_{path.name}"
        try:
            upload(token, config["folder_id"], path, name)
            names.append(name)
            print(f"Drive に置いた: {name}")
        except requests.RequestException as e:
            failed = True
            print(f"Drive に置けなかった: {name}（{e}）", file=sys.stderr)
    if args.record and names and not failed:
        # tweepy 等を読むので、記録するときだけ取り込む。
        from post_to_x import record_post

        key = (args.record / "key.txt").read_text(encoding="utf-8").strip()
        text = (args.record / "text.txt").read_text(encoding="utf-8")
        record_post(args.project, args.record, key, text,
                    {"drive_name": names[0]}, platform="tiktok", lang=args.lang)
        print(f"TikTok の投稿済みに記録した: {key}")
    if slot and (failed or not names):
        release(args.project, slot)
    if args.replace and names and not failed:
        # 掃除に失敗しても素材は置けているので、止めない（次の日にまとめて消える）。
        try:
            trash_old(token, config["folder_id"], args.prefix[:10])
        except requests.RequestException as e:
            print(f"前の分を消せなかった: {e}", file=sys.stderr)
    return 1 if failed else 0


if __name__ == "__main__":
    raise SystemExit(main())
