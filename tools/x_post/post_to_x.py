"""X へ投稿し、投稿済みの記録を GCS に書き戻す。

例文（pick_sentence.py）と Tips・ガイド（pick_study_post.py）のどちらの出力も受ける。

添付は「お手本を聞く操作の動画」1本と画面の画像3枚。X が動画と画像の同時添付を
受け付けない場合に備えて、動画だけ → 画像だけ → テキストだけ、と落としていく。
読み上げや画像が載らなくても、その日の投稿は出す方を選ぶ。

認証は OAuth 1.0a のユーザーコンテキスト。鍵は環境変数で渡す:
  X_API_KEY / X_API_SECRET / X_ACCESS_TOKEN / X_ACCESS_TOKEN_SECRET
"""

from __future__ import annotations

import argparse
import hashlib
import json
import os
import re
import sys
import time
from datetime import datetime, timedelta, timezone
from pathlib import Path

import tweepy
from google.cloud import storage

from pick_study_post import TWEET_LIMIT, weighted_length
from platforms import LANGS, post_id, posted_object
from tone_notes import tone_notes

# 投稿済みキーの保持数。バンクの規模より十分大きければ一巡を検知できる。
POSTED_LIMIT = 5000
# 反応の参照に使う履歴の保持数。pick_sentence.py が枠×テーマ・曜日×テーマの
# 表示回数を集計するので、半年ぶん程度を残す。
HISTORY_LIMIT = 1000
# 選んだ理由の文章は、枠ごとに直近この件数だけ残す（pick_sentence.py の RECENT_POSTS）。
# それより古い投稿は数字と特徴だけ残す。
REASON_LIMIT = 10
# この時間内に同じアカウントへ投稿済みなら、スケジューラの重複起動とみなして出さない。
DUPLICATE_WINDOW = timedelta(minutes=15)
# 添付できるメディアは4件まで。1件は読み上げ動画に使う。
IMAGE_LIMIT = 3
# 本文にリンクを入れると表示が落ちるという話があるので、リンクは自分へのリプライに置く。
# 同じ文の繰り返しは機械的な重複と見なされうるので、文は投稿ごとに替える。
# 流入は app.html の ?c=<名前>（iOS は App Analytics の Campaigns、Android は GA4）で数える。
LINK_REPLY_URL = "https://thai-memo-prod.web.app/app?c="
# X は URL を長さによらず23字と数える。
URL_WEIGHT = 23
# 例文のリプライ。動画は例文・読み・訳だけなので、単語ごとの意味をここに書き、
# そのあとにこの一言とリンクを付ける（2026-12-20 から。それまでは x_reply_word / x_reply_feature）。
LINK_REPLY_WORDS = (
    "x_reply_words",
    [
        "単語ごとの発音はアプリで聞けます👇",
        "発音の練習はアプリでできます👇",
        "こんな例文が毎日アプリに届きます👇",
    ],
)
# 例文の問いかけの型（訳をリプライで明かす）の計測名。
LINK_REPLY_HIDDEN = "x_reply_hidden"
# 語の使い方（kind=nuance）。クイズは答え（<out>/reply.txt）の下にリンクを付ける。
# 答えの無い✕○の文は、この文から選ぶ。
LINK_REPLY_NUANCE = (
    "x_reply_nuance",
    [
        "こういう使い分けは、単語ごとの意味つきの例文で身につきます👇",
        "単語の意味と発音つきの例文が、毎日アプリに届きます👇",
    ],
)


def credentials() -> dict[str, str]:
    keys = ["X_API_KEY", "X_API_SECRET", "X_ACCESS_TOKEN", "X_ACCESS_TOKEN_SECRET"]
    missing = [k for k in keys if not os.environ.get(k)]
    if missing:
        raise SystemExit(f"環境変数が足りない: {', '.join(missing)}")
    return {k: os.environ[k] for k in keys}


def upload_media(api: tweepy.API, out: Path) -> tuple[str | None, list[str]]:
    """動画と画像をアップロードし、それぞれの media_id を返す。

    片方が失敗しても、残った方だけで投稿できるようにする。
    """
    video_id = None
    video = out / "post.mp4"
    if video.exists():
        try:
            media = api.chunked_upload(
                filename=str(video),
                file_type="video/mp4",
                media_category="tweet_video",
                wait_for_async_finalize=True,
            )
            video_id = media.media_id_string
        except Exception as error:  # noqa: BLE001 - 落とさず画像へ退避する
            print(f"動画のアップロードに失敗: {error}", file=sys.stderr)

    image_ids = []
    for path in sorted(out.glob("image_*.png"))[:IMAGE_LIMIT]:
        try:
            image_ids.append(api.media_upload(filename=str(path)).media_id_string)
        except Exception as error:  # noqa: BLE001
            print(f"画像のアップロードに失敗: {path.name}: {error}", file=sys.stderr)
    return video_id, image_ids


def _is_cloudflare_challenge(error: tweepy.HTTPException) -> bool:
    """X の前段（Cloudflare）が API 呼び出しを人間確認ページで弾いた 403 か。

    認証やクレジットの 403 は JSON で返る。こちらは HTML で、時間を置けば通る。
    """
    res = error.response
    return (res is not None and res.status_code == 403
            and "text/html" in res.headers.get("Content-Type", ""))


def create_tweet(client: tweepy.Client, text: str, media_ids: list[str],
                 attempts: int = 4, wait: int = 60):
    """Cloudflare に弾かれたときだけ間を空けて出し直す。"""
    for attempt in range(1, attempts + 1):
        try:
            return client.create_tweet(text=text, media_ids=media_ids or None)
        except tweepy.HTTPException as error:
            if attempt == attempts or not _is_cloudflare_challenge(error):
                raise
            print(f"Cloudflare の確認ページで弾かれた。{wait * attempt}秒待って再試行"
                  f"（{attempt}/{attempts - 1}）", file=sys.stderr)
            time.sleep(wait * attempt)


def media_candidates(video_id: str | None, image_ids: list[str]) -> list[list[str]]:
    """添付の組み合わせを、望ましい順に並べて返す。

    X が動画と画像の同時添付を拒む場合があるので、拒まれたら動画だけ、
    それも駄目なら画像だけ、最後はテキストだけへ落とす。
    """
    sets = []
    if video_id and image_ids:
        sets.append([video_id, *image_ids])
    if video_id:
        sets.append([video_id])
    if image_ids:
        sets.append(image_ids)
    sets.append([])
    return sets


def drop_old_reasons(history: list[dict]) -> list[dict]:
    """枠ごとに直近 REASON_LIMIT 件より古い投稿から、理由の文章を落とす。"""
    seen: dict[str, int] = {}
    kept = []
    for entry in reversed(history):
        slot = entry.get("slot")
        if slot and "reason" in entry:
            seen[slot] = seen.get(slot, 0) + 1
            if seen[slot] > REASON_LIMIT:
                entry = {
                    k: v
                    for k, v in entry.items()
                    if k not in ("reason", "theme_reason")
                }
        kept.append(entry)
    return kept[::-1]


def mark_posted(
    project: str,
    key: str,
    entry: dict,
    metrics: dict,
    platform: str = "x",
    lang: str = "ja",
) -> None:
    """投稿済みキーと、後で反応を引くための履歴を書き戻す。

    履歴は pick_sentence.py が「伸びた投稿に近いもの」を選ぶのに使う。
    投稿 ID が無いと反応を引けないので、投稿が通ってから呼ぶこと。
    metrics は pick_sentence.py が取り直した表示回数と反応（投稿 ID ごと）。
    """
    bucket = storage.Client(project=project).bucket(f"{project}-uvm-data")
    blob = bucket.blob(posted_object(platform, lang))
    state = json.loads(blob.download_as_bytes()) if blob.exists() else {}

    posted = [k for k in state.get("posted", []) if k != key]
    posted.append(key)

    history = [
        {**h, **metrics.get(post_id(h), {})}
        for h in state.get("history", [])
        if h.get("key") != key
    ]
    history.append(entry)
    history = drop_old_reasons(history)

    blob.upload_from_string(
        json.dumps(
            {
                "posted": posted[-POSTED_LIMIT:],
                "history": history[-HISTORY_LIMIT:],
            },
            ensure_ascii=False,
        ),
        content_type="application/json",
    )


def posted_recently(project: str, lang: str) -> str | None:
    """直近 DUPLICATE_WINDOW 内に同じアカウントへ投稿していれば、その時刻を返す。

    Cloud Scheduler はまれに同じジョブを2回起動する（2026-12-09 20:00 枠で発生）。
    枠は数時間おきなので、直前の投稿があれば重複起動とみなして投稿しない。
    """
    blob = storage.Client(project=project).bucket(f"{project}-uvm-data").blob(
        posted_object("x", lang)
    )
    if not blob.exists():
        return None
    history = json.loads(blob.download_as_bytes()).get("history", [])
    if not history or not history[-1].get("posted_at"):
        return None
    last = datetime.fromisoformat(history[-1]["posted_at"])
    if datetime.now(timezone.utc) - last < DUPLICATE_WINDOW:
        return history[-1]["posted_at"]
    return None


def _read_json(path: Path, fallback):
    return json.loads(path.read_text(encoding="utf-8")) if path.exists() else fallback


def word_lines(sentence: dict, pron: bool, notes: bool) -> str:
    """単語ごとの意味（1行1語）。pron は読み、notes は意味の括弧書きを付けるか。"""
    def line(word: dict) -> str:
        meaning = word["meaning"].strip()
        if not notes:
            # 意味が括弧書きだけの語は、そのまま残す。
            meaning = re.sub(r"（[^（）]*）", "", meaning).strip() or meaning
        reading = (word.get("pronunciation") or "").strip() if pron else ""
        return f"{word['word']} {reading}".strip() + f"＝{meaning}"

    # 同じ語が2回出る文は1行にまとめる。
    return "\n".join(dict.fromkeys(
        line(w) for w in sentence.get("word_breakdown") or []
        if w and w.get("word") and w.get("meaning")
    ))


def link_reply(
    key: str, sentence: dict, nuance: bool = False, answer: str = "",
    explanation: str = "", short: bool = False,
) -> tuple[str, str]:
    """リンクのリプライの本文と計測名。例文のキーで決める（再実行しても同じになる）。

    例文は「（問いかけの型なら訳）→ 単語ごとの意味 → （声調の線の動画なら explanation の
    声調と発音の解説）→ アプリの一言とリンク」。一言は
    投稿ごとに替える（同じ文の繰り返しは機械的な重複と見なされうる）。語の使い方は、
    クイズなら答え、それ以外は LINK_REPLY_NUANCE の文にリンクを付ける。

    アカウントは Premium で長文を出せるので、何も省かない。short は長文を拒まれたとき
    （Premium が切れたなど）の控えで、280字に収める。
    """
    digest = int(hashlib.sha256(key.encode()).hexdigest(), 16)
    if nuance:
        campaign, texts = LINK_REPLY_NUANCE
        text = answer or texts[digest % len(texts)]
        return f"{text}\n{LINK_REPLY_URL}{campaign}", campaign
    campaign, texts = LINK_REPLY_WORDS
    if answer:
        # 例文の問いかけの型（hook_type=hidden）。本文で伏せた訳を答えとして書く。
        campaign = LINK_REPLY_HIDDEN
    closing = texts[digest % len(texts)]
    words = word_lines(sentence, pron=True, notes=True)
    if short:
        words = explanation = ""
        # 280字に入るまで、意味の括弧書き → 一言 → 単語の読みの順に省く。読みは、
        # 単語と音の対応が本文の読みだけでは分からないので、最後まで残す。
        for pron, notes, tail in (
            (True, True, closing),
            (True, False, closing),
            (True, False, ""),
            (False, True, closing),
            (False, False, closing),
            (False, False, ""),
        ):
            # 段落の間の空行と、リンクの前の改行の分も引く。
            used = URL_WEIGHT + 1 + sum(weighted_length(p) + 2 for p in (answer, tail) if p)
            lines = word_lines(sentence, pron, notes)
            if lines and weighted_length(lines) <= TWEET_LIMIT - used:
                words, closing = lines, tail
                break
    body = "\n\n".join(part for part in (answer, words, explanation, closing) if part)
    return f"{body}\n{LINK_REPLY_URL}{campaign}", campaign


def post_link_reply(
    client: tweepy.Client, tweet_id: str, text: str, short_text: str
) -> str | None:
    """投稿にアプリへのリンクをリプライで付け、その ID を返す。

    X に拒まれたら、280字に収めた short_text で出し直す。
    失敗しても本体の投稿は出ているので、ジョブは落とさない。
    """
    # 同じ文は1回だけ試す。
    for body in dict.fromkeys((text, short_text)):
        try:
            response = client.create_tweet(
                text=body, in_reply_to_tweet_id=tweet_id
            )
            reply_id = str(response.data["id"])
            print(f"リンクのリプライ: https://x.com/i/status/{reply_id}")
            return reply_id
        except (tweepy.BadRequest, tweepy.Forbidden) as error:
            print(f"リンクのリプライを拒まれた: {error}", file=sys.stderr)
        except Exception as error:  # noqa: BLE001 リプライの失敗で投稿の記録を落とさない
            # 届いたか分からない失敗もあるので、二重に付けないよう出し直さない。
            print(f"リンクのリプライを付けられず: {error}", file=sys.stderr)
            return None
    return None


def record_post(
    project: str,
    out: Path,
    key: str,
    text: str,
    ids: dict,
    platform: str = "x",
    lang: str = "ja",
) -> None:
    """選んだときの出力（<out>）から履歴の1件を組み、posted.json に書き戻す。

    ids は投稿 ID（X は {"tweet_id": ...}、Threads は {"post_id": ...}）。
    """
    # Tips・ガイドには例文が無い。履歴には本文の1行目を残す。
    sentence = _read_json(
        out / "sentence.json", {"thai_text": text.splitlines()[0]}
    )
    theme_file = out / "theme.txt"
    theme = theme_file.read_text(encoding="utf-8") if theme_file.exists() else ""
    mark_posted(
        project,
        key,
        {
            "key": key,
            **ids,
            "thai_text": sentence.get("thai_text", ""),
            "japanese_translation": sentence.get("japanese_translation", ""),
            "theme": theme,
            "posted_at": datetime.now(timezone.utc).isoformat(),
            # 例文のときだけある。枠・曜日・選んだ理由・例文の特徴。
            **_read_json(out / "selection.json", {}),
        },
        _read_json(out / "metrics.json", {}),
        platform,
        lang,
    )


def record_followers(client: tweepy.Client, project: str, lang: str) -> None:
    """アカウントのフォロワー数などを日ごとに残す（x_post/followers.json）。

    X の API で取れるのは今の値だけなので、推移は投稿のたびに記録して作る。
    日付は JST で、同じ日は最後の投稿のときの値で上書きする。
    記録は流入の分析用なので、失敗しても投稿は止めない。
    """
    try:
        me = client.get_me(user_fields=["public_metrics"], user_auth=True)
        metrics = me.data.public_metrics or {}
        bucket = storage.Client(project=project).bucket(f"{project}-uvm-data")
        blob = bucket.blob(
            posted_object("x", lang).replace("posted.json", "followers.json")
        )
        log = json.loads(blob.download_as_bytes()) if blob.exists() else {}
        now = datetime.now(timezone.utc)
        day = (now + timedelta(hours=9)).date().isoformat()
        log[day] = {
            "followers": metrics.get("followers_count"),
            "following": metrics.get("following_count"),
            "tweets": metrics.get("tweet_count"),
            "listed": metrics.get("listed_count"),
            "at": now.isoformat(),
        }
        blob.upload_from_string(
            json.dumps(log, ensure_ascii=False, sort_keys=True),
            content_type="application/json",
        )
        print(f"フォロワー数: {log[day]['followers']}")
    except Exception as error:  # noqa: BLE001 記録の失敗で投稿を落とさない
        print(f"フォロワー数を記録できず: {error}", file=sys.stderr)


# 声調の線の動画（build_pitch_short.py --format x）を付けた投稿の、書き出しに足す言葉。
TONE_NOTE = "（声調解説付き）"


def has_tone_video(out: Path) -> bool:
    """声調の線の動画を作れたか（selection.json の video が pitch）。"""
    return _read_json(out / "selection.json", {}).get("video") == "pitch"


def with_tone_note(text: str, out: Path) -> str:
    """線の動画を作れたときだけ、書き出しの👇の前に足す。"""
    if not has_tone_video(out):
        return text
    hook, line, rest = text.partition("\n")
    return hook.removesuffix("👇").rstrip() + TONE_NOTE + "👇" + line + rest


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--project", required=True)
    parser.add_argument("--out", default="build/x_post")
    # 投稿するアカウントの言語。鍵（X_ACCESS_TOKEN 等）もその言語のものを渡すこと。
    parser.add_argument("--lang", choices=LANGS, default="ja")
    parser.add_argument(
        "--dry-run",
        action="store_true",
        help="投稿はせず、本文と添付するメディアだけ出す。",
    )
    parser.add_argument(
        "--link-reply",
        action="store_true",
        help="投稿のあと、アプリへのリンクを自分へのリプライで付ける。",
    )
    args = parser.parse_args()

    out = Path(args.out)
    text = with_tone_note((out / "text.txt").read_text(encoding="utf-8"), out)
    key = (out / "key.txt").read_text(encoding="utf-8").strip()
    theme_file = out / "theme.txt"
    answer_file = out / "reply.txt"
    sentence = _read_json(out / "sentence.json", {})
    reply_args = {
        "key": key,
        "sentence": sentence,
        "explanation": tone_notes(sentence) if has_tone_video(out) else "",
        "nuance": theme_file.exists()
        and theme_file.read_text(encoding="utf-8").strip() == "語の使い方",
        "answer": answer_file.read_text(encoding="utf-8").strip()
        if answer_file.exists()
        else "",
    }
    reply_text, reply_campaign = link_reply(**reply_args)
    short_reply_text, _ = link_reply(**reply_args, short=True)

    if args.dry_run:
        media = [p.name for p in sorted(out.glob("image_*.png"))[:IMAGE_LIMIT]]
        if (out / "post.mp4").exists():
            media = ["post.mp4", *media]
        print(text)
        print(f"--- media: {', '.join(media) or 'なし'}")
        if args.link_reply:
            print(f"--- reply:\n{reply_text}")
        return 0

    recent = posted_recently(args.project, args.lang)
    if recent and not os.environ.get("ALLOW_RECENT_POST"):
        print(f"{recent} に投稿済み。重複起動とみなして投稿しない"
              "（続けて出すなら ALLOW_RECENT_POST=1）")
        return 0

    creds = credentials()
    auth = tweepy.OAuth1UserHandler(
        creds["X_API_KEY"],
        creds["X_API_SECRET"],
        creds["X_ACCESS_TOKEN"],
        creds["X_ACCESS_TOKEN_SECRET"],
    )
    api = tweepy.API(auth)
    client = tweepy.Client(
        consumer_key=creds["X_API_KEY"],
        consumer_secret=creds["X_API_SECRET"],
        access_token=creds["X_ACCESS_TOKEN"],
        access_token_secret=creds["X_ACCESS_TOKEN_SECRET"],
    )

    video_id, image_ids = upload_media(api, out)
    response = None
    for media_ids in media_candidates(video_id, image_ids):
        try:
            response = create_tweet(client, text, media_ids)
            break
        except tweepy.HTTPException as error:
            # 添付の組み合わせが原因なら次の組で通る。それ以外（クレジット
            # 切れなど）はどの組でも同じなので、そこで諦める。
            if error.response is not None and error.response.status_code != 400:
                # tweepy の例外文は本文を落とすことがあるので、原因を追えるよう出す。
                print(f"X の応答 {error.response.status_code}: "
                      f"{error.response.text[:1000]}", file=sys.stderr)
                # x-transaction-id は X への問い合わせに、x-rate-limit-* は上限切れの見分けに使う。
                headers = {k: v for k, v in error.response.headers.items()
                           if k.lower().startswith(("x-", "retry-after", "content-type"))}
                print(f"X の応答ヘッダー: {headers}", file=sys.stderr)
                raise
            print(f"添付{len(media_ids)}件で投稿できず、減らして試す: {error}",
                  file=sys.stderr)
    if response is None:
        raise SystemExit("投稿できなかった")

    tweet_id = response.data["id"]
    print(f"投稿した: https://x.com/i/status/{tweet_id}")

    ids = {"tweet_id": str(tweet_id)}
    if args.link_reply:
        reply_id = post_link_reply(
            client, str(tweet_id), reply_text, short_reply_text
        )
        if reply_id:
            # 付けた投稿と付けていない投稿の表示回数を、後で比べられるように残す。
            ids["link_reply_id"] = reply_id
            ids["link_reply_campaign"] = reply_campaign
    record_post(args.project, out, key, text, ids, lang=args.lang)
    record_followers(client, args.project, args.lang)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
