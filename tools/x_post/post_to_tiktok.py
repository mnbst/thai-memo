"""英語の例文の縦動画を TikTok（@daily_thai4）に出し、投稿済みを x_post/en/tiktok/posted.json に記録する。

鍵は環境変数 TIKTOK_UPLOAD（secret `tiktok-upload` の JSON。issue_tiktok_token.py が作る）。
Content Posting API の Direct Post で出す（FILE_UPLOAD、1回で送る）。

  python tools/x_post/post_to_tiktok.py --project thai-memo-prod --out build/tiktok \\
    --token-secret projects/thai-memo-prod/secrets/tiktok-upload [--dry-run]

TikTok の監査を通す前のアプリは「自分だけ」（SELF_ONLY）にしか出せない。
creator_info の選べる公開範囲に PUBLIC_TO_EVERYONE があればそれ、無ければ SELF_ONLY で出す。
監査が通るまでは TikTok アプリで手で公開にする。

リフレッシュトークン（365日）は更新のたびに新しいものが返ることがあるので、
変わったら secret に新しい版を足す（足せなくても投稿は止めない）。

終了コード: 0 出した / 1 失敗 / 2 鍵が無いので出していない（Drive に置く従来の流れに戻す）。
"""

from __future__ import annotations

import argparse
import json
import os
import sys
import time
from pathlib import Path

import requests

API = "https://open.tiktokapis.com/v2"
TOKEN_URL = f"{API}/oauth/token/"
HASHTAGS = "#learnthai #thailanguage #learningthai"
# 動画のキャプション（title）の上限。
TITLE_LIMIT = 2200


def refresh(config: dict) -> dict:
    """アクセストークン（24時間）をリフレッシュトークンから取る。"""
    response = requests.post(
        TOKEN_URL,
        headers={"Content-Type": "application/x-www-form-urlencoded"},
        data={
            "client_key": config["client_key"],
            "client_secret": config["client_secret"],
            "grant_type": "refresh_token",
            "refresh_token": config["refresh_token"],
        },
        timeout=30,
    )
    response.raise_for_status()
    body = response.json()
    if "access_token" not in body:
        raise RuntimeError(f"トークンを取れない: {body}")
    return body


def save_refresh_token(secret: str, config: dict, new_token: str) -> None:
    """リフレッシュトークンが変わっていたら secret に新しい版を足し、古い版を無効にする。"""
    if not secret or new_token == config["refresh_token"]:
        return
    try:
        from google.cloud import secretmanager

        client = secretmanager.SecretManagerServiceClient()
        client.add_secret_version(
            parent=secret,
            payload={"data": json.dumps({**config, "refresh_token": new_token}).encode()},
        )
        for version in list(client.list_secret_versions(parent=secret))[2:]:
            if version.state == secretmanager.SecretVersion.State.ENABLED:
                client.disable_secret_version(name=version.name)
        print("リフレッシュトークンが変わったので secret に版を足した", file=sys.stderr)
    except Exception as error:  # noqa: BLE001 投稿は止めない
        print(f"リフレッシュトークンを保存できない: {error}", file=sys.stderr)


def call(token: str, path: str, body: dict) -> dict:
    response = requests.post(
        f"{API}{path}",
        headers={
            "Authorization": f"Bearer {token}",
            "Content-Type": "application/json; charset=UTF-8",
        },
        json=body,
        timeout=60,
    )
    payload = response.json() if response.content else {}
    error = payload.get("error", {})
    if response.status_code != 200 or error.get("code", "ok") != "ok":
        raise RuntimeError(f"{path}: {response.status_code} {error or response.text[:300]}")
    return payload.get("data", {})


def choose_privacy(options: list[str]) -> str:
    return "PUBLIC_TO_EVERYONE" if "PUBLIC_TO_EVERYONE" in options else "SELF_ONLY"


def build_caption(text: str) -> str:
    """英語の X と同じ本文に、ハッシュタグを足す。"""
    body = text.strip()
    if "#" not in body:
        body = f"{body}\n\n{HASHTAGS}"
    return body[:TITLE_LIMIT]


def post_video(token: str, video: Path, caption: str, privacy: str, creator: dict) -> str:
    """動画を送り、publish_id を返す。64MB までは1回で送れる。"""
    size = video.stat().st_size
    data = call(
        token,
        "/post/publish/video/init/",
        {
            "post_info": {
                "title": caption,
                "privacy_level": privacy,
                # 作者の設定で止めているものは止めたままにする。
                "disable_comment": bool(creator.get("comment_disabled")),
                "disable_duet": bool(creator.get("duet_disabled")),
                "disable_stitch": bool(creator.get("stitch_disabled")),
                "video_cover_timestamp_ms": 1000,
            },
            "source_info": {
                "source": "FILE_UPLOAD",
                "video_size": size,
                "chunk_size": size,
                "total_chunk_count": 1,
            },
        },
    )
    response = requests.put(
        data["upload_url"],
        headers={
            "Content-Type": "video/mp4",
            "Content-Length": str(size),
            "Content-Range": f"bytes 0-{size - 1}/{size}",
        },
        data=video.read_bytes(),
        timeout=600,
    )
    response.raise_for_status()
    return data["publish_id"]


def wait_published(token: str, publish_id: str, timeout_sec: int = 300) -> str | None:
    """公開まで待ち、投稿 ID（取れなければ None）を返す。失敗なら例外。"""
    deadline = time.time() + timeout_sec
    while time.time() < deadline:
        data = call(token, "/post/publish/status/fetch/", {"publish_id": publish_id})
        status = data.get("status")
        if status == "PUBLISH_COMPLETE":
            # SELF_ONLY のときは公開 ID が返らない。
            ids = data.get("publicaly_available_post_id") or []
            return str(ids[0]) if ids else None
        if status == "FAILED":
            raise RuntimeError(f"公開に失敗した: {data.get('fail_reason')}")
        time.sleep(10)
    print("公開の完了を確かめきれなかった（TikTok 側で処理中）", file=sys.stderr)
    return None


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--project", required=True)
    parser.add_argument("--out", default="build/tiktok")
    parser.add_argument("--token-secret", default="",
                        help="鍵の secret（projects/<p>/secrets/tiktok-upload）。トークンが変われば版を足す")
    parser.add_argument("--dry-run", action="store_true")
    args = parser.parse_args()

    out = Path(args.out)
    text = (out / "text.txt").read_text(encoding="utf-8")
    key = (out / "key.txt").read_text(encoding="utf-8").strip()
    video = out / "post.mp4"
    if not video.exists():
        print("post.mp4 が無いので出さない", file=sys.stderr)
        return 1

    caption = build_caption(text)
    if args.dry_run:
        print(f"--- caption\n{caption}")
        return 0

    raw = os.environ.get("TIKTOK_UPLOAD", "")
    if not raw:
        print("TIKTOK_UPLOAD が無いので TikTok には出さない", file=sys.stderr)
        return 2
    config = json.loads(raw)
    tokens = refresh(config)
    save_refresh_token(args.token_secret, config, tokens.get("refresh_token", config["refresh_token"]))
    token = tokens["access_token"]

    creator = call(token, "/post/publish/creator_info/query/", {})
    max_sec = creator.get("max_video_post_duration_sec")
    privacy = choose_privacy(creator.get("privacy_level_options", []))
    print(f"アカウント: @{creator.get('creator_username')}（公開範囲 {privacy}、上限 {max_sec}秒）")

    publish_id = post_video(token, video, caption, privacy, creator)
    post_id = wait_published(token, publish_id)
    print(f"TikTok に出した: publish_id={publish_id} post_id={post_id}")

    # tweepy 等を読むので、記録するときだけ取り込む。
    from post_to_x import record_post

    record_post(args.project, out, key, text,
                {"post_id": post_id or publish_id, "publish_id": publish_id, "privacy": privacy},
                platform="tiktok", lang="en")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
