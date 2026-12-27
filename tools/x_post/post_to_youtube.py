"""例文の縦動画（または Tips・ガイドのカード動画）を YouTube Shorts に出し、投稿済みを x_post/youtube/posted.json に記録する。

鍵は環境変数 YOUTUBE_UPLOAD（secret `youtube-upload` の JSON。issue_youtube_token.py が作る）。
縦（9:16）で3分以内の動画は Shorts として扱われる。タイトルに #Shorts も付ける。

  python tools/x_post/post_to_youtube.py --project thai-memo-prod --out build/x_post [--dry-run]

API の審査（YouTube API Services の監査）を通す前のプロジェクトから上げた動画は
非公開に固定される。審査が通るまでは YouTube Studio で手で公開にする。
"""

from __future__ import annotations

import argparse
import json
import os
import sys
from datetime import datetime, timedelta, timezone
from pathlib import Path

import requests

from platforms import LANGS
from pick_sentence import SCENE_ASK
from slot_claim import claim, release

TOKEN_URL = "https://oauth2.googleapis.com/token"
UPLOAD_URL = (
    "https://www.googleapis.com/upload/youtube/v3/videos"
    "?uploadType=resumable&part=snippet,status"
)
VIDEOS_URL = "https://www.googleapis.com/youtube/v3/videos"
APP_URL = "https://thai-memo-prod.web.app/app?c=youtube_shorts"
TITLE_LIMIT = 100
JST = timezone(timedelta(hours=9))
# YouTube の「教育」カテゴリ。
CATEGORY_EDUCATION = "27"
TAGS = {
    "ja": ["タイ語", "タイ語勉強", "タイ語学習", "タイ語会話", "タイ旅行", "Shorts"],
    "en": ["Thai language", "learn Thai", "Thai phrases", "speak Thai", "Thailand travel", "Shorts"],
    "ko": ["태국어", "태국어 공부", "태국어 회화", "태국어 배우기", "태국 여행", "Shorts"],
}
TITLE_TAILS = {"ja": " #タイ語 #Shorts", "en": " #LearnThai #Shorts", "ko": " #태국어 #Shorts"}
# 声調の線の動画の題名の頭に付ける目印。一覧では後ろが切れるので前に置く。
TONE_MARKS = {"ja": "【声調が見える】", "en": "See the tones: ", "ko": "[성조가 보이는 태국어] "}
FALLBACK_TITLES = {"ja": "今日のタイ語", "en": "Thai phrase of the day", "ko": "오늘의 태국어"}
# 説明欄の最後に付けるアプリの案内。ja 以外は流入元を分ける。
FOOTERS = {
    "ja": [
        "📱 毎日1文、タイ語の例文が届くアプリ「まいにちタイ語」",
        "単語分解・発音採点・クイズで、タイ文字が読めなくても始められます。",
        APP_URL,
        "",
        "#タイ語 #タイ語勉強 #タイ語学習 #Shorts",
    ],
    "en": [
        "📱 Daily Thai: an app that sends you one Thai sentence a day",
        "Word breakdowns, pronunciation scoring and quizzes. No Thai script needed to start.",
        f"{APP_URL}_en",
        "",
        "#LearnThai #ThaiLanguage #ThaiPhrases #Shorts",
    ],
    "ko": [
        "📱 매일 태국어 예문 하나가 도착하는 앱 ‘매일 태국어’",
        "단어 풀이, 발음 채점, 퀴즈로 태국 문자를 몰라도 시작할 수 있어요.",
        f"{APP_URL}_ko",
        "",
        "#태국어 #태국어공부 #태국어회화 #Shorts",
    ],
}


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


def load_config() -> dict | None:
    raw = os.environ.get("YOUTUBE_UPLOAD", "")
    return json.loads(raw) if raw else None


def fetch_youtube_metrics(video_ids: list[str]) -> dict[str, dict]:
    """動画ごとの再生回数と反応の数を引く。引けなければ空（選定は止めない）。

    videos.list は1回 1 ユニット。50件までまとめて引ける。
    """
    config = load_config()
    if not video_ids or not config:
        return {}
    try:
        token = access_token(config)
        response = requests.get(
            VIDEOS_URL,
            headers={"Authorization": f"Bearer {token}"},
            params={"part": "statistics", "id": ",".join(video_ids[:50])},
            timeout=30,
        )
        response.raise_for_status()
    except requests.RequestException as error:
        print(f"反応の取得を諦める: {error}", file=sys.stderr)
        return {}
    result = {}
    for item in response.json().get("items", []):
        stats = item.get("statistics", {})
        # X・Threads と同じく、表示回数（ここでは再生回数）と反応の和を持つ。
        result[item["id"]] = {
            "impressions": int(stats.get("viewCount", 0)),
            "score": int(stats.get("likeCount", 0))
            + int(stats.get("commentCount", 0)),
        }
    return result


def build_title(text: str, thai: str, lang: str = "ja", tones: bool = False) -> str:
    """「書き出し｜タイ語 #Shorts」。長ければタイ語を落とし、書き出しだけにする。

    tones は声調の線の動画。頭に目印を付ける。
    """
    first = text.splitlines()[0] if text else ""
    # 書き出しが無い本文は1行目からタイ語になる。
    hook = first.rstrip("👇").strip() if first.endswith("👇") else ""
    # 「なんて言う？」は題名では外してタイ語を前に出す。
    hook = hook.removesuffix(SCENE_ASK).rstrip("、。")
    mark = TONE_MARKS[lang] if tones else ""
    if mark and lang == "ko":
        # 目印に「태국어」が入るので、書き出しの「쓰는 태국어」は外す。
        hook = hook.removesuffix(" 쓰는 태국어")
    tail = TITLE_TAILS[lang]
    bar = "｜" if lang == "ja" else " | "
    candidates = [f"{hook}{bar}{thai}", hook] if hook else [thai]
    for head in candidates:
        if head and len(mark + head + tail) <= TITLE_LIMIT:
            return mark + head + tail
    return mark + FALLBACK_TITLES[lang] + tail


def build_study_title(text: str, lang: str = "ja") -> str:
    """Tips・ガイドは本文の1段落目（見出し）をタイトルにする。"""
    tail = TITLE_TAILS[lang]
    head = text.strip().split("\n\n")[0].replace("\n", " ").strip()
    limit = TITLE_LIMIT - len(tail)
    if len(head) > limit:
        head = head[: limit - 1] + "…"
    return (head or FALLBACK_TITLES[lang]) + tail


def build_description(text: str, lang: str = "ja") -> str:
    """X と同じ本文（タイ語・読み・訳）のあとにアプリの案内を足す。"""
    lines = text.splitlines()
    # 1行目の書き出しはタイトルに入れたので、本文からは外す。
    if lines and lines[0].endswith("👇"):
        lines = lines[1:]
    body = "\n".join(lines).strip()
    return "\n".join([body, "", *FOOTERS[lang]])


def upload(token: str, video: Path, title: str, description: str, lang: str = "ja") -> str:
    """resumable で動画を上げ、動画 ID を返す。"""
    metadata = {
        "snippet": {
            "title": title,
            "description": description,
            "tags": TAGS[lang],
            "categoryId": CATEGORY_EDUCATION,
            "defaultLanguage": lang,
            "defaultAudioLanguage": "th",
        },
        "status": {
            "privacyStatus": "public",
            "selfDeclaredMadeForKids": False,
        },
    }
    start = requests.post(
        UPLOAD_URL,
        headers={
            "Authorization": f"Bearer {token}",
            "X-Upload-Content-Type": "video/mp4",
            "Content-Type": "application/json; charset=UTF-8",
        },
        data=json.dumps(metadata, ensure_ascii=False).encode(),
        timeout=30,
    )
    start.raise_for_status()
    response = requests.put(
        start.headers["Location"],
        headers={"Content-Type": "video/mp4"},
        data=video.read_bytes(),
        timeout=600,
    )
    response.raise_for_status()
    return response.json()["id"]


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--project", required=True)
    parser.add_argument("--out", default="build/x_post")
    parser.add_argument("--dry-run", action="store_true")
    parser.add_argument("--slot", default="", help="投稿の枠（1900 など）。同じ日の同じ枠は1本だけ出す。空なら確かめない")
    parser.add_argument("--lang", choices=LANGS, default="ja", help="題名と説明欄の言語。ja 以外は例文と Tips だけ")
    args = parser.parse_args()

    out = Path(args.out)
    text = (out / "text.txt").read_text(encoding="utf-8")
    key = (out / "key.txt").read_text(encoding="utf-8").strip()
    # Tips・ガイドには sentence.json が無い。
    sentence_file = out / "sentence.json"
    sentence = (json.loads(sentence_file.read_text(encoding="utf-8"))
                if sentence_file.exists() else None)
    video = out / "post.mp4"
    if not video.exists():
        print("post.mp4 が無いので出さない", file=sys.stderr)
        return 1

    # 語の使い方のショートは build_nuance_short.py がタイトルを書く。
    title_file = out / "title.txt"
    if title_file.exists():
        title = title_file.read_text(encoding="utf-8").strip() + " #タイ語 #Shorts"
    else:
        # build_pitch_short.py が線の動画を作れたときだけ video: pitch を書く。
        selection_file = out / "selection.json"
        selection = (json.loads(selection_file.read_text(encoding="utf-8"))
                     if selection_file.exists() else {})
        tones = selection.get("video") == "pitch"
        title = (build_title(text, sentence.get("thai_text", ""), args.lang, tones) if sentence
                 else build_study_title(text, args.lang))
    description = build_description(text, args.lang)
    # クレジットの要る BGM（fetch_bgm.py が書く）。
    credit_file = out / "bgm_credit.txt"
    if credit_file.exists():
        description += "\n\n" + credit_file.read_text(encoding="utf-8").strip()
    if args.dry_run:
        print(f"--- title\n{title}\n--- description\n{description}")
        return 0

    config = load_config()
    if not config:
        print("YOUTUBE_UPLOAD が無いので出さない", file=sys.stderr)
        return 1
    token = access_token(config)
    slot = f"youtube/{datetime.now(JST):%Y-%m-%d}_{args.slot}" if args.slot else ""
    if slot and args.lang != "ja":
        slot += f"_{args.lang}"
    if slot and not claim(args.project, slot):
        return 0
    try:
        video_id = upload(token, video, title, description, args.lang)
    except requests.HTTPError:
        # 断られたときは出ていないので枠を戻す。応答が無いとき（時間切れなど）は出ているかも
        # しれないので戻さない。YouTube Studio で確かめてから出し直す。
        if slot:
            release(args.project, slot)
        raise
    print(f"YouTube に出した: https://youtube.com/shorts/{video_id}")

    # tweepy 等を読むので、記録するときだけ取り込む。
    from post_to_x import record_post

    record_post(args.project, out, key, text, {"post_id": video_id},
                platform="youtube", lang=args.lang)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
