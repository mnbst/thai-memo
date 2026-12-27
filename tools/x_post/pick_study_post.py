"""X 投稿に使う Tips・ガイドの投稿文を1件選ぶ。

投稿文は study_posts.json に確認済みの完成文として置く（その場で書かせると
タイ語の誤りが混ざるため）。--kind で tip / guide / feature を選び、その中から抽選する。

一巡するまで同じ文は出さない。投稿済みのキーを「study:<id>:<巡目>」にして
posted.json に積み、巡目が一番若い文から抽選する。全部出し終えたら
巡目がそろうので、自然に最初から繰り返しになる。新しく足した文は今の巡に
入れ、その巡の残りと一緒に抽選する。

ガイドの文には、アプリのガイド画面の該当する欄を画像で付ける。描画は
test/screenshots/guide_screenshot.dart に任せ、ここでは <out>/guide_shot.env に
SCREEN と FROM を書くだけ。機能紹介（feature）の文には、image_file に書いた
固定の画像（ストア用スクショ）を <out>/image_1.png に置く。

語の使い方（nuance）は、辞書の訳のまま使うと誤用になる語を✕○・クイズで見せる文。
クイズの答えは reply に持ち、<out>/reply.txt に書く。post_to_x.py が自分への
リプライにアプリのリンクと一緒に付ける（答えを開かせて滞在と返信を増やす）。
YouTube には short（ショート動画の台本）のある文だけを出し、<out>/short.json に書く
（build_nuance_short.py が動画にする）。

一部の Tips・ガイドは、読んだ人に体験を聞く一言を ask に持つ。日本語の X にだけ本文の
最後に付け（返信をもらうため）、<out>/selection.json の ask で履歴に残す。アプリ・TikTok・
YouTube・Threads には付けない（text は揃えたまま）。

機能紹介は1つの機能に書き出しの型ちがいの文（variants）を2〜3本持つ。まず機能を
上の一巡の決まりで均等に選び、次にその機能の型を均等に選ぶ。選んだ機能と型は
<out>/selection.json に書き、post_to_x.py が履歴に残す（型ごとに表示回数を比べるため）。

出力は pick_sentence.py と同じく <out>/text.txt・key.txt・theme.txt。英語の文があれば
<out>/text_en.txt にも書く。--platform tiktok --lang en は英語の文がある投稿だけから選び、
一巡は x_post/en/tiktok/posted.json で数える（--lang ja は x_post/tiktok/posted.json）。
実際に投稿できたかは post_to_x.py が確かめてから posted.json を更新する。
"""

from __future__ import annotations

import argparse
import json
import random
import re
import shlex
import shutil
import sys
from datetime import datetime, timedelta, timezone
from pathlib import Path

from google.cloud import storage

from platforms import LANGS, PLATFORMS, posted_object

POSTS_FILE = Path(__file__).with_name("study_posts.json")

# 履歴に残すテーマ名。例文のテーマと混ざらないようにする。
KIND_THEMES = {
    "tip": "Tips",
    "guide": "ガイド",
    "feature": "機能紹介",
    "nuance": "語の使い方",
}
# この日数以内に出した文は選ばない（巡の変わり目の続けての再登場を防ぐ）。
RECENT_DAYS = 30
GUIDE_SCREENS = ("script", "pron", "word_order", "tone")
# 機能紹介の書き出しの型。problem は「〇〇問題」、question は読み手への問いかけ、
# scene は使う場面（時間・場所・操作）から入る。
FEATURE_HOOKS = ("problem", "question", "scene")

# Premium でないアカウントの文字数の上限（重み付き）。日本語・絵文字は2、ASCII・タイ文字などは1。
# 日本語のアカウントは Premium なので、投稿文の長さは縛らない。英語の書き出しと、長文を
# 拒まれたときの控えのリプライ（post_to_x.py）で使う。
TWEET_LIMIT = 280
_LIGHT = re.compile(
    "[\u0000-ჿ -‍‐-‟′-‷]"
)


def weighted_length(text: str) -> int:
    """X が数える文字数。URL は含めない前提。"""
    return sum(1 if _LIGHT.match(c) else 2 for c in text)


def build_text(post: dict, ask: str = "") -> str:
    # ハッシュタグは付けない（例文の投稿と揃える）。
    text = post["text"].rstrip()
    return f"{text}\n\n{ask.strip()}" if ask else text


def texts_of(post: dict) -> list[dict]:
    """投稿の文の候補。機能紹介は型ちがいの variants、それ以外は text の1本。"""
    return post.get("variants") or [{"hook": "", "text": post.get("text", "")}]


def load_posts(kind: str | None = None) -> list[dict]:
    """投稿文を読み、壊れていたら止める。"""
    posts = json.loads(POSTS_FILE.read_text(encoding="utf-8"))
    errors = []
    ids = set()
    for post in posts:
        pid = post.get("id", "")
        if not pid or pid in ids:
            errors.append(f"id が空か重複: {pid!r}")
        ids.add(pid)
        if post.get("kind") not in KIND_THEMES:
            errors.append(f"{pid}: kind が不正")
        for variant in texts_of(post):
            if not variant.get("text", "").strip():
                errors.append(f"{pid}: 文が空")
        if post.get("kind") == "feature":
            hooks = [v.get("hook") for v in post.get("variants", [])]
            if "text" in post or not 2 <= len(hooks) <= 3:
                errors.append(f"{pid}: 機能紹介は variants に2〜3本の文を書く")
            if len(set(hooks)) != len(hooks) or not set(hooks) <= set(FEATURE_HOOKS):
                errors.append(f"{pid}: 書き出しの型が不正か重複: {hooks}")
        elif "variants" in post:
            errors.append(f"{pid}: variants は機能紹介だけ")
        short = post.get("short")
        if short is not None:
            keys = ("title", "hook", "hook_voice", "wrong", "wrong_voice",
                    "right", "points", "points_voice")
            if post.get("kind") != "nuance" or any(not short.get(k) for k in keys):
                errors.append(f"{pid}: short は語の使い方だけで、{'/'.join(keys)} が要る")
            elif len(short["hook"]) != 2 or len(short["points"]) != 2:
                errors.append(f"{pid}: short の hook と points は2つずつ")
        reply = post.get("reply")
        if reply is not None:
            if post.get("kind") != "nuance" or not reply.strip():
                errors.append(f"{pid}: reply は語の使い方だけ（空は不可）")
        ask = post.get("ask")
        if ask is not None:
            if post.get("kind") not in ("tip", "guide") or not ask.strip():
                errors.append(f"{pid}: ask は Tips・ガイドだけ（空は不可）")
        image = post.get("image")
        if post.get("kind") == "guide" and not image:
            errors.append(f"{pid}: ガイドなのに画像の指定が無い")
        if image and (
            image.get("screen") not in GUIDE_SCREENS or not image.get("from")
        ):
            errors.append(f"{pid}: 画像の指定が不正")
        elif image and "," in "".join(
            image.get(k, "") for k in ("from", "to", "after", "expand")
        ):
            # flutter の --dart-define はカンマで値を区切ってしまう。
            errors.append(f"{pid}: 画像の見出しにカンマは使えない")
        if "x_first" in post and (
            post.get("kind") not in ("tip", "guide") or post["x_first"] is not True
        ):
            errors.append(f"{pid}: x_first は Tips・ガイドだけで、値は true")
        if "tiktok_first" in post and (
            post.get("kind") not in ("tip", "guide") or post["tiktok_first"] is not True
        ):
            errors.append(f"{pid}: tiktok_first は Tips・ガイドだけで、値は true")
        if "youtube_first" in post and (
            post.get("kind") not in ("tip", "guide") or post["youtube_first"] is not True
        ):
            errors.append(f"{pid}: youtube_first は Tips・ガイドだけで、値は true")
        if post.get("kind") in ("tip", "guide") and not post.get("text_en"):
            errors.append(f"{pid}: 英語版（text_en）が無い")
        if post.get("youtube_first") and not post.get("text_ko"):
            errors.append(f"{pid}: youtube_first には韓国語版（text_ko）が要る")
        image_file = post.get("image_file")
        if post.get("kind") == "feature" and not image_file:
            errors.append(f"{pid}: 機能紹介なのに image_file が無い")
        if image_file and not (POSTS_FILE.parent / image_file).is_file():
            errors.append(f"{pid}: image_file が見つからない: {image_file}")
    if errors:
        raise SystemExit("study_posts.json が不正:\n" + "\n".join(errors))
    return [p for p in posts if kind is None or p["kind"] == kind]


def rounds_done(posted: list[str], pid: str) -> int:
    """出し終えた巡の数（記録の巡目の最大＋1）。途中から足した文は巡目が飛ぶので数では数えない。"""
    prefix = f"study:{pid}:"
    rounds = [
        int(key[len(prefix):]) for key in posted
        if key.startswith(prefix) and key[len(prefix):].isdigit()
    ]
    return max(rounds) + 1 if rounds else 0


def drop_recent(candidates: list[dict], history: list[dict], now: datetime) -> list[dict]:
    """直近 RECENT_DAYS 日に出した文を候補から外す。巡の変わり目で同じ文が続けて出るのを防ぐ。

    文が少なくて全部が直近に入るときは、出したのが古い方の半分を残す。
    """
    last: dict[str, datetime] = {}
    for h in history:
        parts = str(h.get("key") or "").split(":")
        if parts[0] == "study" and len(parts) == 3 and h.get("posted_at"):
            at = datetime.fromisoformat(h["posted_at"])
            last[parts[1]] = max(at, last.get(parts[1], at))
    since = now - timedelta(days=RECENT_DAYS)
    rested = [p for p in candidates if p["id"] not in last or last[p["id"]] < since]
    if rested:
        return rested
    return sorted(candidates, key=lambda p: last[p["id"]])[: (len(candidates) + 1) // 2]


def refresh_metrics(
    history: list[dict], themes: tuple[str, ...], platform: str = "x"
) -> dict[str, dict]:
    """同じ種類（Tips・ガイド・機能紹介）の投稿で、表示回数が未取得か
    まだ確定していないものの数字を取り直す。post_to_x.py が履歴に重ねる。
    YouTube は再生回数を取る（Tips とガイドは日替わりなので両方まとめて取る）。"""
    # pick_sentence は読み込み時にこのファイルを読むので、ここで読む。
    from datetime import datetime, timezone

    from pick_sentence import FETCH_LIMIT, fetch_metrics, settled
    from platforms import post_id

    now = datetime.now(timezone.utc)
    stale = [
        post_id(h)
        for h in history
        if post_id(h)
        and h.get("theme") in themes
        and ("impressions" not in h or not settled(h, now))
    ][-FETCH_LIMIT:]
    if platform == "youtube":
        from post_to_youtube import fetch_youtube_metrics

        return fetch_youtube_metrics(stale)
    return fetch_metrics(stale)


# YouTube 向け Tips の案（2026-12-25。まだ study_posts.json に入れていない16本）。
# 伸びた回の傾向：見出しにタイ文字が無い／タイ文字を読んだり音を聞き分けたりしなくても日本語で分かる／
# 1本で完結したオチか、一言で言えるコツがある（文字の形・発音の聞き分け・文の組み立ての回は伸びなかった）。
# 足すときは text_en と読み込み中 tips（lib/l10n/app_*.arb の loadTip_*）も同じ文言で作り、youtube_first を付ける。
# タイ語は出す前にネイティブに確かめる。同じ時に出した #1 rot_fai・#11 chaang・#17 day_planets・
# #19 wan_phut_haircut は追加済み。
# YOUTUBE_TIP_IDEAS = [
#     # 語の成り立ちがオチ
#     {"id": "tip_mae_thap", "text": "タイ語の「将軍」は「軍のお母さん」🪖\n\nแม่น้ำ mɛ̂ɛ náam＝川（母＋水）\nแม่ทัพ mɛ̂ɛ tháp＝将軍（母＋軍）\n\nแม่ mɛ̂ɛ（母）は「いちばん大きいもの・まとめ役」にも付きます。"},
#     {"id": "tip_luuk_khaa", "text": "タイ語で「お客さん」は「商売の子ども」🛍\n\nลูกค้า lûuk kháa＝お客さん（子＋商売）\nลูกน้อง lûuk nɔ́ɔng＝部下（子＋弟妹）\n\nลูก lûuk（子）は、下につく人にも付きます。"},
#     {"id": "tip_naa_rak", "text": "タイ語の「かわいい」は「愛したくなる」🥰\n\nน่ารัก nâa rák＝かわいい（愛する）\nน่ากิน nâa kin＝おいしそう（食べる）\nน่าเบื่อ nâa bʉ̀a＝つまらない（飽きる）\n\nน่า nâa＋動詞で「〜したくなる」。3つめだけ残念です。"},
#     {"id": "tip_jai_dii_dii_jai", "text": "「優しい」と「うれしい」は、並びを逆にしただけ🔄\n\nใจดี jai dii＝優しい（心＋良い）\nดีใจ dii jai＝うれしい（良い＋心）\n\n心が良い人は優しく、心が良くなるとうれしい。"},
#     {"id": "tip_khao_jai", "text": "タイ語の「わかる」は「心に入る」💡\n\nเข้าใจ khâo jai＝わかる（入る＋心）\nเข้าใจผิด khâo jai phìt＝誤解（間違って心に入る）"},
#     {"id": "tip_tuu_yen", "text": "タイ語の「冷蔵庫」は「冷たい戸棚」🧊\n\nตู้เย็น tûu yen＝冷蔵庫（戸棚＋冷たい）\nตู้เสื้อผ้า tûu sʉ̂a-phâa＝クローゼット（戸棚＋服）\n\n箱型のものは、だいたい ตู้ tûu です。"},
#     {"id": "tip_phii_suea", "text": "タイ語の「チョウチョ」は「服のおばけ」🦋\n\nผี phǐi＝おばけ\nผีเสื้อ phǐi sʉ̂a＝チョウ（おばけ＋服）"},
#     {"id": "tip_mue_thue", "text": "タイ語の「スマホ」は「手で持つ」📱\n\nมือถือ mʉʉ thʉ̌ʉ＝携帯電話（手＋持つ）\n\n正式には โทรศัพท์มือถือ（手で持つ電話）。会話では後ろ半分だけで通じます。"},
#     # 同じ語・似た音がオチ
#     {"id": "tip_taa", "text": "タイ語では「目」と「おじいちゃん」が同じ単語👀\n\nตา taa＝目／母方の祖父\nยาย yaai＝母方の祖母"},
#     {"id": "tip_chaa", "text": "タイ語で「お茶」と「しびれる」は同じ単語🍵\n\nชา chaa＝お茶\nมือชา mʉʉ chaa＝手がしびれる"},
#     {"id": "tip_maeo", "text": "タイ語の「猫」は、鳴き声そのまま🐱\n\nแมว mɛɛo＝猫\nตุ๊กแก túk-kɛɛ＝トッケイ（大きいヤモリ）\n\n夜に「トッケー」と鳴くヤモリも、鳴き声が名前です。"},
#     {"id": "tip_muu_muu", "text": "タイ語で「楽勝」は「豚」🐷\n\nหมูๆ mǔu mǔu＝楽勝（豚）\nกล้วยๆ klûai klûai＝簡単（バナナ）\n\nタイ語では、ちょろいものの代表が豚とバナナです。"},
#     {"id": "tip_ai_tim", "text": "タイ語の「アイス」は「アイティム」🍦\n\nไอติม ai-tim＝アイス（会話）\nไอศกรีม ai-sà-kriim＝アイスクリーム（正式）"},
#     # 日本語と比べる・ルールが1つだけ
#     {"id": "tip_naa_naa", "text": "「面の皮が厚い」は、タイ語でも同じ😤\n\nหน้าหนา nâa nǎa＝厚かましい（顔が厚い）\nหน้าบาง nâa baang＝恥ずかしがり（顔が薄い）"},
#     {"id": "tip_khun_name", "text": "タイ語の「〜さん」は、名前の前に付ける🙋\n\nคุณทาโร่ khun taa-rôo＝タローさん\n\n日本語と逆。"},
#     # 文化
#     {"id": "tip_anthem", "text": "タイでは1日2回、みんなが立ち止まる🇹🇭\n\nเพลงชาติ phleeng châat＝国歌\n\n朝8時と夕方6時、駅や公園で国歌が流れると、その場で立ち止まります。"},
# ]


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--project")
    parser.add_argument("--out", default="build/x_post")
    parser.add_argument("--kind", choices=sorted(KIND_THEMES))
    parser.add_argument("--seed", default="")
    # 一巡の数え方は投稿先ごと（Tips・ガイドは X と Threads で同じ文を出してよい）。
    parser.add_argument("--platform", choices=PLATFORMS, default="x")
    parser.add_argument("--lang", choices=LANGS, default="ja")
    parser.add_argument(
        "--check",
        action="store_true",
        help="投稿文の検査だけして終わる（GCS には触らない）。",
    )
    args = parser.parse_args()

    if args.check:
        posts = load_posts()
        for kind in KIND_THEMES:
            print(f"{kind}: {sum(1 for p in posts if p['kind'] == kind)}件")
        hooks = [v["hook"] for p in posts for v in p.get("variants", [])]
        print("機能紹介の型: " + ", ".join(f"{h} {hooks.count(h)}本" for h in FEATURE_HOOKS))
        return 0
    if not args.project or not args.kind:
        parser.error("--project と --kind が要る")

    posts = load_posts(args.kind)
    # YouTube の語の使い方は、ショートの台本がある文だけ。
    if args.platform == "youtube" and args.kind == "nuance":
        posts = [p for p in posts if p.get("short")]
    # YouTube の Tips・ガイドは、オチのある文（youtube_first）だけを出す（2026-12-25 から）。
    # 再生が伸びたのは、タイ文字を読まなくても日本語で話が分かり、オチがある回だった。
    if args.platform == "youtube" and args.kind in ("tip", "guide"):
        posts = [p for p in posts if p.get("youtube_first")]
        if not posts:
            print(f"{args.kind}: youtube_first の文が無い", file=sys.stderr)
            return 1
    # 日本語以外は、その言語の文がある投稿から選ぶ。記録も言語ごと（x_post/<lang>/）。
    lang = args.lang
    if lang != "ja":
        posts = [p for p in posts if p.get(f"text_{lang}")]
        if not posts:
            print(f"{args.kind}: {lang} の文が無い", file=sys.stderr)
            return 1
    bucket = storage.Client(project=args.project).bucket(
        f"{args.project}-uvm-data"
    )
    blob = bucket.blob(posted_object(args.platform, lang))
    state = json.loads(blob.download_as_bytes()) if blob.exists() else {}
    posted = state.get("posted", [])

    done = {p["id"]: rounds_done(posted, p["id"]) for p in posts}
    # 今の巡は、一番進んだ文が出し終えた巡。全部そろっていれば次の巡を始める。
    most = max(done.values())
    behind = [p for p in posts if done[p["id"]] < most]
    if behind:
        fewest = most - 1
        # 今の巡の残りと途中から足した文をまとめて抽選する（足した文を後回しにしない）。
        candidates = behind
    else:
        fewest = most
        candidates = posts
    candidates = drop_recent(
        candidates, state.get("history", []), datetime.now(timezone.utc)
    )
    # TikTok は、タイ人も「そうそう」と言える文（tiktok_first）を今の巡で先に出す（2026-12-25 から）。
    # 視聴者の1〜2割はタイで、伸びた回ほどタイの割合が高かった。
    if args.platform == "tiktok":
        candidates = [p for p in candidates if p.get("tiktok_first")] or candidates
    # 日本語の X は、表示が伸びた型の文（x_first）を今の巡で先に出す（2026-12-25 から）。
    # 伸びたのは、文字の仕組みの「へえ」・定番の言葉の意外な意味・旅行ですぐ使う一言・失敗談。
    # 文化の雑学・抽象的な文法・音の聞き分けは伸びなかった。
    if args.platform == "x" and lang == "ja":
        candidates = [p for p in candidates if p.get("x_first")] or candidates
    rng = random.Random(args.seed or None)
    picked = rng.choice(candidates)
    # 機能紹介は、選んだ機能の中から書き出しの型を均等に選ぶ。
    variant = rng.choice(texts_of(picked))
    print(
        f"{args.kind}: {picked['id']}{'/' + variant['hook'] if variant['hook'] else ''}"
        f"（{fewest + 1}巡目、残り{len(candidates)}件）",
        file=sys.stderr,
    )

    out = Path(args.out)
    out.mkdir(parents=True, exist_ok=True)
    # 体験を聞く一言は日本語の X だけ。ほかの投稿先とアプリは本文を揃える。
    ask = picked.get("ask", "") if args.platform == "x" and lang == "ja" else ""
    text = build_text(variant, ask)
    # YouTube は言語ごとに別の動画なので、本文そのものをその言語にする。
    if args.platform == "youtube" and lang != "ja":
        text = picked[f"text_{lang}"].rstrip()
    (out / "text.txt").write_text(text, encoding="utf-8")
    if ask:
        (out / "selection.json").write_text(json.dumps({"ask": True}), encoding="utf-8")
    if variant["hook"]:
        (out / "selection.json").write_text(
            json.dumps({"feature_id": picked["id"], "hook_type": variant["hook"]}),
            encoding="utf-8",
        )
    (out / "key.txt").write_text(
        f"study:{picked['id']}:{fewest}", encoding="utf-8"
    )
    (out / "theme.txt").write_text(KIND_THEMES[args.kind], encoding="utf-8")
    # X と YouTube は、過去の投稿の数字を取り直して履歴に重ねる（post_to_x.record_post）。
    # YouTube の Tips・ガイドは 2026-12-13 まで取っておらず、再生回数が空だった。
    if args.platform in ("x", "youtube"):
        themes = (KIND_THEMES[args.kind],)
        if args.platform == "youtube" and args.kind != "nuance":
            themes = (KIND_THEMES["tip"], KIND_THEMES["guide"])
        fetched = refresh_metrics(state.get("history", []), themes, args.platform)
        (out / "metrics.json").write_text(json.dumps(fetched), encoding="utf-8")
    # 英語版（画像・説明文）。英語の文がある Tips・ガイドだけ。
    if picked.get("short") and args.platform == "youtube":
        (out / "short.json").write_text(
            json.dumps(picked["short"], ensure_ascii=False), encoding="utf-8"
        )
    if picked.get("reply"):
        (out / "reply.txt").write_text(picked["reply"].rstrip(), encoding="utf-8")
    if picked.get("text_en"):
        (out / "text_en.txt").write_text(picked["text_en"].rstrip(), encoding="utf-8")
    image_file = picked.get("image_file")
    if image_file:
        shutil.copyfile(POSTS_FILE.parent / image_file, out / "image_1.png")
    image = picked.get("image")
    if image:
        (out / "guide_shot.env").write_text(
            f"SCREEN={image['screen']}\nFROM={shlex.quote(image['from'])}\n"
            f"TO={shlex.quote(image.get('to', ''))}\n"
            f"AFTER={shlex.quote(image.get('after', ''))}\n"
            f"EXPAND={shlex.quote(image.get('expand', ''))}\n",
            encoding="utf-8",
        )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
