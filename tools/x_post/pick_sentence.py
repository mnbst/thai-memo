"""X 投稿に使う例文を1件選ぶ。

候補は GCS の静的コーパスとプール。枠（--slot）ごとに、過去の表示回数からテーマを
コードで決め、テーマと語数で絞った候補から SELECT_CANDIDATES 件を抽選し、その中から
品質がよく目を引く1件を Gemini に選ばせる（答えられなければ抽選）。1行目の書き出し（👇まで）は
Gemini に考えさせる。日本語は長さの上限なし（アカウントが Premium）、英語だけ上限を渡す。

投稿済みと履歴は gs://<project>-uvm-data/x_post/posted.json（X）と
x_post/threads/posted.json（Threads）で管理する（--platform で切り替える）。
例文は X と Threads で別の文にするので、両方の投稿済みを外して選ぶ。
--lang で投稿するアカウントの言語（訳の言語）を切り替える。ja 以外は記録を
x_post/<lang>/ に分け、候補はその言語のコーパス。
選んだ例文は <out>/sentence.json、投稿本文は <out>/text.txt、選んだ文脈は
<out>/selection.json に書く。実際に投稿できたかは post_to_x.py が確かめてから
posted.json を更新する。

--style scene は声調の線のショート（build_pitch_short.py）用。短い文（SCENE_WORDS）
だけから選び、動画の書き出し2行と絵文字を <out>/scene.json に書く。
英語は確認済みの短い文がほとんど無いので、日本語の確認済みの文から選び、選んだ1件を英訳する。
"""

from __future__ import annotations

import argparse
import hashlib
import json
import os
import random
import re
import statistics
import sys
from datetime import datetime, timedelta, timezone
from pathlib import Path
from zoneinfo import ZoneInfo

import requests
from google.cloud import secretmanager, storage
from requests_oauthlib import OAuth1Session

from pick_study_post import TWEET_LIMIT, weighted_length
from kana import to_kana
from syllables import can_draw
from platforms import LANGS, PLATFORMS, post_id, posted_object

# premium と同じ静的コーパスと、運用中に貯めたプール（CorpusBank と同じ2本）。
# 静的コーパスはプールへ移して空にしたので、両方を読む。訳はどの言語でも
# japanese_translation に入り、context.topic は日本語のテーマ名のまま。
def corpus_objects(lang: str) -> tuple[str, str]:
    return (f"corpus_sentences_{lang}.json", f"corpus_pool_{lang}.json")

# 投稿は日本時間の朝に出る。「前日」も日本時間で切る。
JST = timezone(timedelta(hours=9))

# 表示回数は2〜3日で頭打ちになる。それより新しい投稿の数字は暫定として扱い、
# X から取り直す。古い投稿は posted.json に残した値を使い、読み取りの課金を抑える。
SETTLE_DAYS = 3
# X の /2/tweets で一度に引ける ID の数。
FETCH_LIMIT = 100

# テーマ選び。枠ごとに、投稿がこの数に届いていないテーマがあれば先に試す。
EXPLORE_POSTS = 5
# X の声調の線の動画の枠（12:00）は、早く絞るために少なくする。
EXPLORE_POSTS_X_PITCH = 4
# そのうち、今の形式（声調の線の動画）で出す最低の本数。点数は動画の投稿だけでつけるため。
EXPLORE_PITCH_MIN = 2
# 試し終えたあとも、この割合は抽選して偏りを避ける。
EXPLORE_RATE = 0.2
# 曜日の補正をかけるのに要る件数。
WEEKDAY_MIN_POSTS = 3

WEEKDAYS = "月火水木金土日"

# 投稿に回す例文の語数。短すぎると学びが薄く、長すぎると詳細画面に収まらない。
MIN_WORDS = 7
MAX_WORDS = 11
# 「こんな時なんて言う？」のショート。語数の下限と上限。
# 単語ごとの意味を縦に並べるので、6語を超えると画面に収まらない。
SCENE_WORDS = (3, 6)

# 投稿のテーマ。--themes で渡したものから毎日1つ抽選し、コーパスの
# context.topic か subTheme が挙げた個別テーマで始まるものだけを候補にする。旅行・生活の
# 中身はアプリの「タイ旅行」「タイ暮らし」（GenerationConstants.travelTopic /
# lifeTopic）に揃える。--themes は Cloud Scheduler の起動リクエストから来る。
THEMES = {
    "タイ旅行": ("旅行", "交通", "買い物", "食べ物"),
    "タイ生活": ("買い物", "交通", "健康", "家族", "天気", "食べ物"),
    "恋愛": ("恋愛・男女関係",),
    "仕事": ("仕事",),
    "BLドラマ": ("タイBLドラマ",),
    # 独立テーマ「推し活」に加え、趣味・買い物・宗教の subTheme（推しの配信 等）も拾う。
    "推し活": ("推し",),
    "趣味": ("趣味",),
    "学校": ("学校",),
    "タイ文化": ("伝統・祭り", "宗教・信仰", "礼儀作法"),
    "あいさつ": ("あいさつ",),
}

# BLドラマの日は、作品の見当がつく例文だけ出す。作品ごとに、本文か使い方
# （context.usage_scenarios）に出ればその作品と分かる語（登場人物名とそのカタカナ・
# 象徴的な小道具や場所）を並べる。人物名は必須にしない。2026-10-11 から生成側は
# 本文に名前を必須にせず、使い方に名前を書かせる。一般語と紛れる語（หมู=豚、สไตล์、ดาว、
# พระเจ้า 等）は入れない。作品の設定は functions/go/internal/bldrama/data.go の
# shotContext。
BL_DRAMA_MARKERS = {
    "Only Boo!": ("พี่แกง", "カン", "ムー", "ข้าวแกง"),
    "The Heart Killers": (
        "ไบซัน", "ฟาเดล", "คานต์", "カーン",
        "バイソン", "ファデル", "นักฆ่า",
    ),
    "Peaceful Property": ("พีช", "โฮม", "ピーチ", "ホーム", "ผี"),
    "MuTeLuv": ("มาวิน", "เอ้อ", "マーウィン", "หมอดู", "ดูดวง"),
    "Cat for Cash": ("ไทเกอร์", "ลิงซ์", "タイガー", "リンクス", "แมว"),
    "Unlucky Bae": ("ขอบฟ้า", "コープファー", "คำสาป", "ซวย"),
    "Match Point": ("เบย์", "เทนนิส", "ติ่มซำ"),
    "A Dog and A Plane": (
        "คณิต", "โตโต้", "カニット", "トートー",
        "กัปตัน", "กู้ภัย", "กระเป๋าเดินทาง",
    ),
    "When Oranges Fall": ("โก๋", "コーヌン", "コーソーン", "ส้ม"),
    "Ticket to Heaven": (
        "แทนรัก", "บาร์ธ", "タンラック",
        "バース", "บาทหลวง", "โบสถ์",
    ),
    "WEIRDO-101": ("นิรันดร์", "ชีวา", "ニラン", "チーワー", "ยูโด"),
    "You Maniac": ("ดีน", "มอธ", "モス"),
    "Only Friends: Dream On": ("แจ็ค", "ジャック", "ละคร", "เวที"),
}

# 品詞ラベル。プールは言語によらず日本語の品詞で持つので、ja 以外は投稿画面に出す前に
# 差し替える。functions/go/internal/thainlp/enrich.go の posLabelEN / posLabelKO の写し。
POS_LABELS = {
    "en": {
        "名詞": "noun", "動詞": "verb", "形容詞": "adjective", "副詞": "adverb",
        "代名詞": "pronoun", "限定詞": "determiner", "前置詞": "preposition",
        "助動詞": "auxiliary", "接続詞": "conjunction", "助詞": "particle",
        "感嘆詞": "interjection", "数詞": "numeral", "固有名詞": "proper noun",
        "句読点": "punctuation", "類別詞": "classifier", "否定詞": "negator",
        "その他": "other",
    },
    "ko": {
        "名詞": "명사", "動詞": "동사", "形容詞": "형용사", "副詞": "부사",
        "代名詞": "대명사", "限定詞": "한정사", "前置詞": "전치사",
        "助動詞": "조동사", "接続詞": "접속사", "助詞": "조사",
        "感嘆詞": "감탄사", "数詞": "수사", "固有名詞": "고유 명사",
        "句読点": "문장 부호", "類別詞": "분류사", "否定詞": "부정어",
        "その他": "기타",
    },
}


def localize_pos(sentence: dict, lang: str) -> dict:
    """単語分解の品詞を訳文の言語に合わせる。知らないラベルはそのまま。"""
    labels = POS_LABELS.get(lang)
    if not labels:
        return sentence
    words = []
    for word in sentence.get("word_breakdown") or []:
        word = dict(word or {})
        role = word.get("grammatical_role")
        if role in labels:
            word["grammatical_role"] = labels[role]
        words.append(word)
    return {**sentence, "word_breakdown": words}


# 文法の特徴。単語分解の語と完全に一致したときだけ付ける（部分一致だと
# คะแนน の คะ のような誤判定が増える）。分解が語をまとめていると取りこぼすが、
# 傾向を見るには足りる。
GRAMMAR_MARKERS = {
    "疑問": (
        "ไหม", "มั้ย", "หรือเปล่า", "หรือยัง", "อะไร", "ที่ไหน", "เมื่อไร",
        "เมื่อไหร่", "ทำไม", "ยังไง", "อย่างไร", "ใคร", "เท่าไร", "เท่าไหร่",
    ),
    "依頼": ("ช่วย", "หน่อย", "ขอ", "กรุณา"),
    "否定": ("ไม่", "อย่า"),
    "勧誘": ("เถอะ", "กันเถอะ", "ด้วยกัน"),
    "丁寧語尾": ("ครับ", "ค่ะ", "คะ", "ครับผม"),
    "くだけた語尾": ("นะ", "จ้า", "จ้ะ", "น่ะ", "ล่ะ", "สิ", "ซิ", "เนอะ"),
    "時制": ("แล้ว", "กำลัง", "จะ", "เคย", "เพิ่ง"),
    "比較・程度": ("กว่า", "ที่สุด", "มาก", "เกินไป", "ค่อนข้าง"),
}


def sentence_key(sentence: dict) -> str:
    """例文の同一性はタイ語本文で見る。出どころが変わってもぶれない。"""
    return hashlib.sha1(sentence["thai_text"].encode("utf-8")).hexdigest()


def load_json(bucket: storage.Bucket, name: str, fallback):
    blob = bucket.blob(name)
    if not blob.exists():
        return fallback
    return json.loads(blob.download_as_bytes())


# 書き出しが使えなかったときの代わり。1行目がタイ語だと読み飛ばされるので必ず入れる。
FALLBACK_HOOKS = {
    "ja": {
        "タイ旅行": "タイ旅行の時のひとこと",
        "タイ生活": "タイ暮らしの時のひとこと",
        "恋愛": "恋人と話す時のひとこと",
        "仕事": "職場で話す時のひとこと",
        "BLドラマ": "BLドラマのあの場面のセリフ",
        "推し活": "推し活の時のひとこと",
        "趣味": "趣味の話をする時のひとこと",
        "学校": "学校で話す時のひとこと",
        "タイ文化": "タイの文化にふれる時のひとこと",
        "あいさつ": "あいさつの時のひとこと",
    },
    "en": {
        "タイ旅行": "A phrase for your Thailand trip",
        "タイ生活": "A phrase for daily life in Thailand",
        "恋愛": "Something to say to your partner",
        "仕事": "A phrase for the office",
        "BLドラマ": "A line straight out of a Thai BL drama",
        "推し活": "A phrase for fans",
        "趣味": "A phrase for talking about hobbies",
        "学校": "A phrase for school",
        "タイ文化": "A phrase for Thai culture",
        "あいさつ": "A Thai greeting to use today",
    },
    "ko": {},
}
DEFAULT_HOOK = {
    "ja": "タイで話す時のひとこと",
    "en": "A phrase to use in Thailand",
    "ko": "태국에서 쓰는 한마디",
}


# 日本語の X の書き出しは、意味当て（hidden）だけ（2026-12-23 から）。意味を問いかけて、訳は本文に書かず
# 自分へのリプライに回す。2026-12-13〜23 は使う場面から入る型（scene）と交互に出していた。
# 型は履歴の hook_type に残す。型の無い過去の投稿と、X の日本語以外は scene。
# 直訳の型も試したが、単語分解は語全体の意味しか持たず（ใจเย็น＝落ち着いた）部品の直訳が
# 作れないため、崩れた直訳や誤り（หาง を「尻」）が出た（2026-12-13）。入れていない。
# 「こんな時なんて言う？」のショート（--style scene）の印。上の型とは別。
SCENE_HOOK_TYPE = "konna"
# hidden の本文で訳の代わりに置く行。
HIDDEN_LINE = "意味はリプで💬"
# hidden の書き出しの形。同じ見た目が続かないよう、投稿ごとに順に回す。
# Gemini には場面と話し手だけを選ばせ、文はここで組む。文ごと書かせると「誘われたら、何を伝えたい？」の
# ような主語のずれや、タイ語での言い方を聞く問い（本文にタイ語が見えている）になった（2026-12-23）。
HIDDEN_HOOKS = (
    "{scene}、{speaker}にこう言われたら、どういう意味？",
    "{scene}、{speaker}がひとこと。何て言ってる？",
    "{scene}、{speaker}のこのひとこと、どういう意味？",
)
# 場面・話し手が決まらなかったときの hidden の書き出し。
HIDDEN_FALLBACK_HOOK = "このタイ語、どういう意味？"
HIDDEN_SCENE_MAX = 14
HIDDEN_SPEAKER_MAX = 8


def body_lines(sentence: dict, hidden: bool = False) -> list[str]:
    """書き出しのあとに並ぶ本文（タイ語・読み・訳）。hidden は訳をリプライに回す。"""
    body = [sentence["thai_text"]]
    if sentence.get("pronunciation"):
        body.append(sentence["pronunciation"])
    return body + ["", HIDDEN_LINE if hidden else sentence["japanese_translation"]]


def hidden_reply(sentence: dict) -> str:
    """hidden の型で、自分へのリプライに書く答え（訳）。下にリンクが付く。"""
    return f"＝{sentence['japanese_translation']}"


def hook_point(lang: str) -> str:
    # 英語は語と絵文字の間を空ける。
    return " 👇" if lang == "en" else "👇"


def build_text(
    sentence: dict,
    hook: str = "",
    theme: str = "",
    lang: str = "ja",
    hidden: bool = False,
) -> str:
    """投稿本文。「書き出し👇 → タイ語・読み → 訳」の順に揃える。

    書き出しが空か、英語で280字を超えるときはテーマの決まり文句に替える。
    ハッシュタグは付けない（2026-11 から。表示はおすすめ欄が中心で効きが薄い）。
    """
    body = body_lines(sentence, hidden)
    point = hook_point(lang)
    for h in (hook, FALLBACK_HOOKS[lang].get(theme, DEFAULT_HOOK[lang])):
        if not h:
            continue
        text = "\n".join([h.rstrip("👇").rstrip() + point, ""] + body)
        if lang not in HOOK_MAX or weighted_length(text) <= TWEET_LIMIT:
            return text
    return "\n".join(body)


GEMINI_SECRET = "gemini-api-key"
GEMINI_MODEL = "gemini-3.1-flash-lite"
GEMINI_ENDPOINT = (
    "https://generativelanguage.googleapis.com/v1beta/models/"
    "{model}:generateContent"
)
# Gemini に見せる候補の数。全候補は多すぎるので、抽選で絞ってから選ばせる。
SELECT_CANDIDATES = 8
# 書き出しが決まりに合わなかったとき、理由を添えて考え直させる回数（初回を含む）。
HOOK_ATTEMPTS = 3
# 伸びた書き出しの参考に渡す数。
TOP_HOOKS = 5
_THAI = re.compile("[\u0e00-\u0e7f]")
# 書き出しの上限。日本語のアカウントは Premium で長文を出せるので持たない（2026-12-21 に外した）。
HOOK_MAX = {"en": 45}
# BLドラマ回の書き出しに入れない語（作品の手がかりのほか）。登場人物を「推し」と
# 言い換えると推し活の話に読める（2026-11-03 に出た）。
BL_OFF_THEME_WORDS = ["推し"]

HOOK_PROMPT = {
    "ja": """あなたは日本語話者向けのタイ語学習アカウントの中の人です。
X に次の例文を投稿します。投稿は「書き出し👇 → タイ語 → 発音 → 日本語訳」の順に並びます。
タイ語が読めない人もタイムラインで手を止める「書き出し」（1行目）を1つ書いてください。
型は決めません。この例文に一番合う書き方を自分で考えてください。

テーマ: {theme}
タイ語: {thai}
日本語訳: {translation}
使い方: {usage}

決まり:
- 日本語の1行。字数の上限はないが、場面が伝わる範囲で簡潔に書く。末尾の👇はこちらで付けるので書かない
- タイ文字・ハッシュタグ・絵文字は使わない
- 読んだ人が「この一言をいつ・誰に言うのか」が分かるように、使う場面を書く
- 例文の中身を説明・実況しない（「〜がこちら」「〜です」のような紹介文にしない）
- 例文の内容と食い違うことを書かない
- 使い方に書かれた「誰が・誰に言うか」を変えない（仲間に話す場面を、相手本人に言う場面にしない 等）
- 訳は最後に出るので、訳をそのまま繰り返さない
- BLドラマのときは作品名・登場人物名・「推し」を出さない
{top_hooks}
出力は JSON で {{"hook": "書き出し"}}。""",
    "en": """You run a Thai-learning account for English speakers.
You are posting this sentence on X. The post is laid out as: hook 👇 -> Thai -> pronunciation -> English translation.
Write one hook (the first line) that makes people who cannot read Thai stop scrolling.
There is no fixed template. Choose the wording that fits this sentence best.

Theme: {theme}
Thai: {thai}
Translation: {translation}
Usage: {usage}

Rules:
- One line in English, at most {limit} characters (aim for about {target}). Do not add the 👇; it is appended for you
- No Thai script, no hashtags, no emoji
- Make it clear when and to whom you would say this line: describe the moment you would use it
- Do not narrate or introduce the sentence's content (no "Here is..." style captions)
- Do not contradict what the sentence actually says
- Keep who is speaking and who is being addressed exactly as the Usage says (do not turn a line said to an ally into one said to the target, etc.)
- The translation comes last, so do not repeat it
- For BL drama posts, never name the drama, its characters, or say "oshi"/"fave"
{top_hooks}
Output JSON: {{"hook": "the hook"}}.""",
}

# hidden の場面と話し手を選ばせる。言われる人と言う瞬間を先に決めさせると、話し手の逆転や、
# 済んだことを途中に戻す場面（「車を降りたよ」に「車の中で」）が減る（2026-12-29）。
# テーマは渡さない（例文に無い空港などを足すため）。
HIDDEN_PROMPT = """タイ語の例文を「どういう意味？」と読者に当てさせる投稿の1行目を作る。
読者は、この例文を言われる側。1行目はこちらで
「〈scene〉、〈speaker〉にこう言われたら、どういう意味？」のように組み立てる。

タイ語: {thai}
日本語訳: {translation}
使い方: {usage}

listener: 使い方で、この例文を言われる人。読者はこの人になる
speaker: この例文を言う人を listener から見た呼び方で、{speaker_max}字以内
- ○「友達」「恋人」「店員さん」「上司」「ガイドさん」
- 使い方が「目上の人に尋ねる」なら listener が目上の人で、speaker は「後輩」。×「先輩」
- 例文の中で話題にしている人を speaker にしない
moment: 言う瞬間に、もう済んでいることと、これからすることを30字以内で
scene: moment の時点の、時・場所を1つ、{scene_max}字以内。「、」の前に置いて自然につながる形
- ○「放課後の教室で」「帰り際に」「屋台で注文したら」「試験の前の日」
- 済んだことを、途中や前に戻さない。×「もう店を出たよ」に「店で食事中に」
- 話し手の行動・気持ち、何の話かは書かない（答えのヒントになる）。×「休む理由を伝えるとき」「推しの話をしているとき」
共通: 例文と使い方の状況だけから選び、書かれていない事実を足さない。タイ文字・絵文字・記号・日本語訳に出てくる語は使わない（場所の名前は可）。
ドラマの作品名・登場人物名・「推し」を出さない。

出力は JSON で {{"listener": "言われる人", "speaker": "話し手", "moment": "言う瞬間の状況", "scene": "場面"}}。"""

# 組み立てた書き出しが例文と食い違わないかを見直させる。上の決まりだけでは4件に1件ほど食い違い、
# 見直すと大きく減った（2026-12-29）。
HIDDEN_CHECK_PROMPT = """タイ語の例文を読者に当てさせる投稿の書き出しが、例文と食い違わないか確かめる。

書き出し: {opening}
例文の訳: {translation}
使い方: {usage}

conflict: 書き出しの時・場所にいる〈言う人〉が、その場で例文を言うと食い違う点を30字以内で書く。無ければ空
- 済んだはずのことが、まだ途中か前になっている（×「もう店を出たよ」を「店で食事中に」言う）
- 言う人がいるはずの場所と違う、または使い方の時・場所と違う
- 言う人と言われる人が逆（使い方が「先輩に尋ねる」なのに先輩が言う）、または例文の中で話題にしている人が言う人になっている
- 例文が出来事や事実を説明する文章で、誰かが相手に向けて言うせりふにならない
ok: conflict が空なら true、あれば false
場面が細かくないこと、好みの言い換え、訳の不自然さは conflict に書かない。

出力は JSON で {{"conflict": "食い違う点", "ok": true か false}}。"""

SELECT_PROMPT = {
    "ja": """あなたは日本語話者向けのタイ語学習アカウントの中の人です。
X に例文を1つ投稿します。次の候補から、投稿するのに一番よい1件を選んでください。

テーマ: {theme}

選ぶ基準（上ほど大事）:
1. タイ人が実際にその場面で言う自然なタイ語で、日本語訳が正確で自然
2. 場面が具体的で、読んだ人が「自分も言いそう」「言ってみたい」と思える
3. タイムラインで目を引く（意外・ちょっと笑える・感情がある）。教科書的で平凡な文は避ける

候補:
{candidates}

出力は JSON で {{"index": 候補の番号, "reason": "選んだ理由を40字以内で"}}。""",
    "en": """You run a Thai-learning account for English speakers.
You are posting one sentence on X. Pick the best one to post from the candidates below.

Theme: {theme}

Criteria (most important first):
1. Natural Thai that a Thai person would actually say in that moment, with an accurate, natural translation
2. A concrete situation that makes readers think "I'd say that" or "I want to try saying that"
3. Stands out in the timeline (surprising, a little funny, or emotional). Avoid bland textbook sentences

Candidates:
{candidates}

Output JSON: {{"index": candidate number, "reason": "why you picked it, under 80 characters"}}.""",
}
# 「こんな時なんて言う？」のショートの例文選び。
SCENE_SELECT_PROMPT = """あなたは日本語話者向けのタイ語学習ショート動画の作り手です。
動画は「（場面）こんな時なんて言う？」と問いかけ、答えのタイ語を見せます。次の候補から一番よい1件を選んでください。

テーマ: {theme}

選ぶ基準（上ほど大事）:
1. 見る人（タイ旅行やタイ人との会話をする日本人）が自分で言う文。店員・運転手・医者などが客に言う文、誰が言うのか分からない文は選ばない
2. 「こんな時なんて言う？」と問える具体的な場面がある（頼む・尋ねる・断る・褒める・驚く・気持ちを伝える など）。習慣や事実を述べるだけの文は避ける
3. タイ人が実際にその場面で言う自然なタイ語で、日本語訳が正確で自然

候補:
{candidates}

出力は JSON で {{"index": 候補の番号, "reason": "選んだ理由を40字以内で"}}。"""
# 動画の書き出し。画面に大きく2行で出し、そのまま読み上げる。
# 動画では問いかけを省いて場面だけ読むので、「〈place〉、〈want〉とき」だけで意味が通る形に固定する。
# 2行を自由に書かせると「注文した料理が、辛すぎると困るから」のような独り言や訳そのものが混ざった（2026-12-23）。
SCENE_PROMPT = """タイ語の例文を「こんなとき、なんて言う？」と見せるショート動画の書き出しを作る。
例文を言う人の「場面」と「したいこと」を選ぶ。書き出しはこちらで「〈place〉、〈want〉とき」に組み立てる。

タイ語（答え）: {thai}
日本語訳: {translation}
使い方: {usage}

place: 時・場所・相手のどれか1つ、{place_max}字以内。「、」の前に置いて自然につながる形
- ○「屋台で」「タクシーで」「ホテルの受付で」「試験の前に」「道に迷って」「友達と話していて」
- 「〜とき」「〜時」で終えない（後ろの「とき」と重なる）
want: その場面で例文を言う人がしたいこと。{want_max}字以内で、必ず「たい」か「ほしい」で終える
- ○「辛さをひかえてほしい」「別の日に変えたい」「推しを自慢したい」「道を聞きたい」「はげましたい」「さそいたい」「迎えを断りたい」「お礼を言いたい」「聞き返したい」
- 相手に何かしてほしい文は「〜してほしい」、感想・報告の文は「ほめたい」「自慢したい」「お礼を言いたい」「ぐちを言いたい」のように、言う目的を書く
- 例文の中身と目的を合わせる。例文に無い目的を作らない
- 「何を・どうしたい」の助詞を正しく（×「おすすめを感謝したい」→○「お礼を言いたい」）
共通:
- 言うのは使い方に書かれた「話す側」。誰が誰に言うかを変えない。相手を気遣う文を「気遣ってほしい」のように逆にしない
- 続けて読んで助詞や主語がねじれない、ふつうの日本語にする
- 訳をそのまま写さない。「〜と伝えたい」と引用の形にしない（「喜びを伝えたい」はよい）
- タイ文字・絵文字・記号は入れない
- emoji は場面に合う絵文字をちょうど2つ（1つ目は物や場所、2つ目は顔）

出力は JSON で {{"place": "場面", "want": "したいこと", "emoji": "絵文字2つ"}}。"""
# BLドラマのときだけ、選ぶ基準と書き出しの決まりに足す。見る人は作品を知らない前提にする。
SCENE_BL_SELECT_NOTE = """4. ドラマを知らない人にも場面が通じ、日常でも使える文。登場人物の名前が入った文は避ける
"""
SCENE_BL_NOTE = """- 作品名・登場人物の名前を書かない。ドラマを知らない人にも通じる場面にする
"""
# 組み立てた書き出しを、答えを知らない人の目で見直させる。
SCENE_CHECK_PROMPT = """動画の書き出しの日本語を校正する。

書き出し: {opening}
この場面で言う文: {translation}

次のどれかに当てはまれば ok を false にし、problem に直し方を30字以内で書く。当てはまらなければ ok は true、problem は空。
- 助詞や語のつながりがおかしい（×「写真を誘いたい」「初めて会った友達と、喜びを伝えたい」）
- 日本語の話し手がふつう言わない組み合わせ（×「おすすめを感謝したい」「行き先をさそいたい」）
- 言う文の目的と合わない、または言う人と言われる人が逆（×「疲れたら休んでね」に「休ませてほしい」）
見るのは「書き出し」だけ。「この場面で言う文」はタイ語の訳なので、不自然でも直さず、ok の判断に使わない。
好みの言い換えや、場面が細かくないことは理由にしない。書き出しは「〜とき。」で終わる決まりなので、せりふに直さない。

出力は JSON で {{"ok": true か false, "problem": "直し方"}}。"""
# 英語・韓国語のショートの書き出し。組み立ては title_lines / scene_title。
SCENE_PROMPT_L10N = {
    "en": """Write the opening of a short video that teaches one Thai sentence to English speakers.
Pick what the speaker is doing ("want") and the situation ("place"). The opening is assembled as "Thai for <want> <place>".

Thai: {thai}
Translation: {translation}
Usage (may be in Japanese): {usage}

want: what the speaker of the sentence is doing, as an -ing phrase in lowercase. At most {want_max} characters
- OK: "asking for less spice", "turning down a ride", "thanking a friend", "bragging about your idol"
place: where, when, or to whom, as a short phrase that follows "want" naturally. Lowercase. At most {place_max} characters
- OK: "at a food stall", "in a taxi", "before an exam", "when you're lost"
Rules:
- The speaker is the one who says the sentence. Never swap speaker and listener
- Match the actual purpose of the sentence. Do not invent facts that are not in it or in the usage
- Natural, simple English when read aloud. Do not copy the translation
- No Thai script, emoji, or punctuation (apostrophes are fine). Do not write "Thai"
- emoji: exactly two emoji for the scene (first an object or place, second a face)

Output JSON: {{"place": "...", "want": "...", "emoji": "..."}}""",
    "ko": """한국어 화자에게 태국어 한 문장을 알려 주는 쇼츠의 첫 문구를 만든다.
문장을 말하는 사람의 "상황"(place)과 "하려는 말"(want)을 고른다. 문구는 "<place> <want> 때 쓰는 태국어"로 조립한다.

태국어: {thai}
한국어 번역: {translation}
사용 상황: {usage}

place: 때・장소・상대 중 하나. {place_max}자 이내. 뒤의 want 와 자연스럽게 이어지는 형태
- 좋은 예: "노점에서", "택시에서", "시험 전에", "친구에게"
want: 말하는 사람이 하려는 것. {want_max}자 이내. 반드시 "때" 앞에 오는 관형형(-ㄹ/-을)으로 끝낸다. "때"는 쓰지 않는다
- 좋은 예: "덜 맵게 부탁할", "약속을 미루고 싶을", "고맙다고 할", "길을 물어볼"
규칙:
- 말하는 사람과 듣는 사람을 바꾸지 않는다
- 문장의 실제 목적에 맞춘다. 문장이나 사용 상황에 없는 사실을 만들지 않는다
- 이어서 읽었을 때 조사와 어미가 자연스러운 한국어로 쓴다. 번역을 그대로 옮기지 않는다
- 태국 문자・이모지・문장 부호를 넣지 않는다
- emoji 는 상황에 맞는 이모지 정확히 2개(첫째는 사물이나 장소, 둘째는 얼굴)

출력은 JSON: {{"place": "...", "want": "...", "emoji": "..."}}""",
}
SCENE_BL_NOTE_L10N = {
    "en": "- Never name the drama or its characters. The scene must make sense to people who do not know the drama\n",
    "ko": "- 작품명과 등장인물 이름을 쓰지 않는다. 드라마를 모르는 사람도 이해할 상황으로 쓴다\n",
}
SCENE_CHECK_PROMPT_L10N = """次の{language}は、タイ語の一文を教える動画の題名。{language}の話し手の目で校正する。

題名: {opening}
この場面で言う文: {translation}

次のどれかに当てはまれば ok を false にし、problem に直し方を短く書く。当てはまらなければ ok は true、problem は空。
- 文法や語のつながりがおかしい、または{language}の話し手がふつう言わない組み合わせ
- 言う文の目的と合わない、または言う人と言われる人が逆
好みの言い換えは理由にしない。題名の形（{tail}）は決まりなので直さない。

出力は JSON で {{"ok": true か false, "problem": "直し方"}}。"""
LANGUAGE_NAMES = {"ja": "日本語", "en": "英語", "ko": "韓国語"}
# 題名の決まった部分。
SCENE_TAILS = {"en": "先頭の Thai for", "ko": "末尾の 때 쓰는 태국어"}
# 書き出しの (place, want) の上限の字数。
SCENE_LIMITS_L10N = {"en": (24, 28), "ko": (10, 14)}
# 書き出しが作れなかったとき。
SCENE_FALLBACK_HOOKS = {
    "ja": {
        "タイ旅行": ["タイ旅行で話すとき"],
        "タイ生活": ["タイで暮らすとき"],
        "恋愛": ["恋人と話すとき"],
        "仕事": ["職場で話すとき"],
        "BLドラマ": ["ドラマみたいに話すとき"],
        "推し活": ["推しの話をするとき"],
        "趣味": ["趣味の話をするとき"],
        "学校": ["学校で話すとき"],
        "タイ文化": ["タイの文化にふれるとき"],
        "あいさつ": ["あいさつするとき"],
    },
    "en": {},
    "ko": {},
}
DEFAULT_SCENE_HOOK = {"ja": ["タイで話すとき"], "en": ["everyday conversations"], "ko": ["일상에서 말할 때"]}
# 日本語の確認済みの文を英語にする。
TRANSLATE_PROMPT = """Translate a Thai sentence and its word list into English for Thai learners. The Japanese was checked by a human; use it to fix the intended sense.

Thai: {thai}
Japanese: {translation}
Usage: {usage}
Words, in order:
{words}

- translation: natural spoken English that keeps the meaning, tone and level of politeness. No added information
- meanings: one entry per word, same order and same count ({count}). The meaning in this sentence, at most 24 characters, lowercase except names and "I". No Thai script
- For particles, give the function: "polite (male)", "question", "softener"

Output JSON: {{"translation": "...", "meanings": ["...", ...]}}"""
TRANSLATE_SCHEMA = {
    "type": "object",
    "properties": {
        "translation": {"type": "string"},
        "meanings": {"type": "array", "items": {"type": "string"}},
    },
    "required": ["translation", "meanings"],
}
SCENE_CHECK_SCHEMA = {
    "type": "object",
    "properties": {"ok": {"type": "boolean"}, "problem": {"type": "string"}},
    "required": ["ok", "problem"],
}
SCENE_SCHEMA = {
    "type": "object",
    "properties": {k: {"type": "string"} for k in ("place", "want", "emoji")},
    "required": ["place", "want", "emoji"],
}
# 画面の1行に入る長さ。長いほど文字が小さくなる（want には「とき」が付く）。
SCENE_PLACE_MAX = 10
SCENE_WANT_MAX = 11
# 数え間違いで落とさないよう、検査は少し緩める。
SCENE_SLACK = 4
# 何度考えさせても長いとき、文字を小さくして使ってよい緩さ（2026-12-26 の YouTube は長いだけで決まり文句になった）。
SCENE_SPARE_SLACK = 8
SCENE_ASK = "なんて言う？"
# 字数の決まりで落ちやすいので、ほかの書き出しより多めに考え直させる。
SCENE_ATTEMPTS = 5
# 動画の最後に出す学習単語の解説。アプリの確認クイズの解説（functions/go/internal/quizgen/prompt.go の
# meaningSystemPrompt）と同じ中身を、読み上げて3〜5秒の1文に縮めたもの。例文の中での使い方ではなく、単語の一般的な解説にする。
# 使う場面の文も付けていたが、場面を限定しすぎるのでやめた（2026-12-20）。
POINT_PROMPT = """あなたは日本語話者向けのタイ語学習ショート動画の作り手です。
動画の最後に出す、学習単語そのものの解説を1文で書いてください。

学習単語: {word}（この文での意味: {meaning}）
例文（どの意味の語かを見分けるためだけに使う）: {thai}（{translation}）

決まり:
- 例文を見ていない人にも通じる、その単語の一般的な意味とニュアンスを書く。例文の中での役割や状況の説明にしない
- 1つの意味だけを短く言い切る。ほかの使い方や語源（〜から転じて・もともとは）を付け足さない
- 例外: この文での意味がふだんの意味と違う比喩や強調のときだけ、ふだんの意味 → この文での意味の順に1文でつなぐ（例: 「寒い」という意味で、態度が冷たいことも表します。）
- 使う場面の例（お店で・旅行で・〜する時に など）は、使い方を狭く見せるので書かない
- 確かでないこと、例文と関係のない別の意味や品詞の一覧は書かない
- 語順（前・後ろ・文末に置く など）は間違えやすいので書かない
- 20〜30字（最大{line_max}字）の、初心者にわかるやさしい話し言葉。「です・ます」で終える
- 「重要」「頻繁に使われる」のような中身のない文にしない。文法用語（副詞・助動詞など）を使わない
- 単語は「この言葉」とも書かず、主語を省く。タイ文字・ローマ字・カタカナ読み・絵文字・新しい例文は入れない

出力は JSON で {{"point": "解説"}}。"""
POINT_SCHEMA = {
    "type": "object",
    "properties": {"point": {"type": "string"}},
    "required": ["point"],
}
POINT_LINE_MAX = 36
SCENE_EMOJI = "🇹🇭🤔"

SELECT_SCHEMA = {
    "type": "object",
    "properties": {"index": {"type": "integer"}, "reason": {"type": "string"}},
    "required": ["index", "reason"],
}
HOOK_SCHEMA = {
    "type": "object",
    "properties": {"hook": {"type": "string"}},
    "required": ["hook"],
}

# 書く順も決める。言われる人・言う瞬間を先に書かせて、場面と話し手をそれに合わせる。
HIDDEN_FIELDS = ["listener", "speaker", "moment", "scene"]
HIDDEN_SCHEMA = {
    "type": "object",
    "properties": {k: {"type": "string"} for k in HIDDEN_FIELDS},
    "required": HIDDEN_FIELDS,
    "propertyOrdering": HIDDEN_FIELDS,
}
HIDDEN_CHECK_SCHEMA = {
    "type": "object",
    "properties": {"conflict": {"type": "string"}, "ok": {"type": "boolean"}},
    "required": ["conflict", "ok"],
    "propertyOrdering": ["conflict", "ok"],
}

TOP_HOOKS_SECTION = {
    "ja": "\n参考: これまで表示回数が多かった書き出し（多い順）。文言は使い回さないこと。\n{lines}\n",
    "en": "\nReference: hooks that got the most views so far. Do not reuse their wording.\n{lines}\n",
}
RETRY_NOTE = {
    "ja": "\n前回の書き出し「{hook}」は使えなかった（{problem}）。直して書き直してください。",
    "en": "\nYour last hook \"{hook}\" was rejected ({problem}). Write a new one.",
}


def hook_limit(sentence: dict, lang: str, hidden: bool = False) -> int | None:
    """書き出しに使える字数。1行に収まる長さか、280字から本文と👇を引いた残りの
    短いほう。上限の無い言語（日本語）は None。"""
    if lang not in HOOK_MAX:
        return None
    rest = "\n".join([hook_point(lang), ""] + body_lines(sentence, hidden))
    budget = TWEET_LIMIT - weighted_length(rest)
    return min(HOOK_MAX[lang], budget)


def hook_problem(hook: str, theme: str, limit: int | None) -> str:
    """書き出しが決まりに合わない理由。合えば空。"""
    if not hook:
        return "空"
    if limit is not None and len(hook) > limit:
        return f"{len(hook)}字で{limit}字を超えた。{len(hook) - limit}字以上削る"
    if "#" in hook or _THAI.search(hook):
        return "ハッシュタグかタイ文字が入った"
    return bl_clue_problem(hook) if theme == "BLドラマ" else ""


def bl_clue_problem(hook: str) -> str:
    """BLドラマの書き出しに作品名・人物名などが入っていれば、その理由。無ければ空。"""
    clues = list(BL_DRAMA_MARKERS) + [
        m for ms in BL_DRAMA_MARKERS.values() for m in ms if not _THAI.search(m)
    ] + BL_OFF_THEME_WORDS
    hit = next((c for c in clues if c.lower() in hook.lower()), "")
    return f"作品の手がかり「{hit}」が入った" if hit else ""


def top_hooks_section(
    history: list[dict], now: datetime, lang: str, hook_type: str = "scene"
) -> str:
    """表示回数が確定した投稿から、同じ型で伸びた書き出しを上から並べる。"""
    done = [
        h
        for h in history
        if h.get("hook")
        and "impressions" in h
        and settled(h, now)
        and h.get("hook_type", "scene") == hook_type
    ]
    top = sorted(done, key=lambda h: h["impressions"], reverse=True)[:TOP_HOOKS]
    if not top:
        return ""
    lines = "\n".join(f"- {h['hook']}（{h['impressions']}）" for h in top)
    return TOP_HOOKS_SECTION[lang].format(lines=lines)


def gemini_key(project: str) -> str:
    """Gemini の鍵。取れなければ空（投稿は止めない）。"""
    try:
        return secretmanager.SecretManagerServiceClient().access_secret_version(
            request={
                "name": f"projects/{project}/secrets/{GEMINI_SECRET}/versions/latest"
            }
        ).payload.data.decode("utf-8")
    except Exception as error:  # noqa: BLE001 鍵が取れなくても投稿は止めない
        print(f"Gemini の鍵が取れない: {error}", file=sys.stderr)
        return ""


def ask_gemini(key: str, prompt: str, schema: dict, max_tokens: int = 256) -> dict:
    response = requests.post(
        GEMINI_ENDPOINT.format(model=GEMINI_MODEL),
        headers={"x-goog-api-key": key},
        json={
            "contents": [{"role": "user", "parts": [{"text": prompt}]}],
            "generationConfig": {
                "temperature": 0.7,
                # 思考は使わず、出力の上限で費用を抑える。
                "maxOutputTokens": max_tokens,
                "thinkingConfig": {"thinkingLevel": "minimal"},
                "responseMimeType": "application/json",
                "responseSchema": schema,
            },
        },
        timeout=60,
    )
    response.raise_for_status()
    text = response.json()["candidates"][0]["content"]["parts"][0]["text"]
    return json.loads(text)


def ask_hook(key: str, prompt: str) -> str:
    hook = str(ask_gemini(key, prompt, HOOK_SCHEMA).get("hook") or "").strip()
    # 1行目だけ使い、付けてしまった👇は外す（こちらで付ける）。
    return hook.splitlines()[0].rstrip("👇").strip() if hook else ""


def scene_select_prompt(theme: str, lang: str = "ja") -> str:
    """ショートの例文を選ばせるプロンプト。BLドラマは基準を1つ足す。"""
    prompt = SCENE_SELECT_PROMPT
    if lang != "ja":
        name = LANGUAGE_NAMES[lang]
        prompt = (prompt.replace("日本語話者", f"{name}話者").replace("する日本人", f"する{name}話者")
                  .replace("日本語訳", "訳"))
    if theme != "BLドラマ":
        return prompt
    return prompt.replace("\n候補:", SCENE_BL_SELECT_NOTE + "\n候補:", 1)


def choose_with_gemini(
    key: str, candidates: list[dict], theme: str, lang: str, template: str = ""
) -> tuple[int, str] | None:
    """候補から品質がよく目を引く1件を Gemini に選ばせる。答えられなければ None。"""
    lines = "\n".join(
        f"[{i}] {s['thai_text']} / {s['japanese_translation']}"
        f" / {(s.get('context') or {}).get('usage_scenarios') or '-'}"
        for i, s in enumerate(candidates)
    )
    prompt = (template or SELECT_PROMPT[lang]).format(theme=theme, candidates=lines)
    try:
        answer = ask_gemini(key, prompt, SELECT_SCHEMA)
        index = int(answer["index"])
    except (requests.RequestException, KeyError, IndexError, ValueError, TypeError) as error:
        print(f"Gemini の例文選びに失敗: {error}", file=sys.stderr)
        return None
    if not 0 <= index < len(candidates):
        print(f"Gemini が候補に無い番号を返した: {index}", file=sys.stderr)
        return None
    return index, str(answer.get("reason") or "").strip()


def generate_hook(
    key: str,
    sentence: dict,
    theme: str,
    lang: str,
    top_hooks: str,
) -> str:
    """Gemini に書き出しを考えさせる。決まりに合わなければ理由を添えて考え直させ、
    最後まで合わなければ空を返す（呼び出し側でテーマの決まり文句に替わる）。"""
    limit = hook_limit(sentence, lang)
    if not key or (limit is not None and limit <= 0):
        return ""
    prompt = HOOK_PROMPT[lang].format(
        theme=theme,
        thai=sentence["thai_text"],
        translation=sentence["japanese_translation"],
        usage=(sentence.get("context") or {}).get("usage_scenarios") or "-",
        limit=limit,
        target=limit * 3 // 4 if limit else None,
        top_hooks=top_hooks,
    )
    note = ""
    for _ in range(HOOK_ATTEMPTS):
        try:
            hook = ask_hook(key, prompt + note)
        except (requests.RequestException, KeyError, IndexError, ValueError) as error:
            print(f"Gemini の書き出しに失敗: {error}", file=sys.stderr)
            continue
        problem = hook_problem(hook, theme, limit)
        if not problem:
            return hook
        print(f"書き出しを考え直させる: {hook}（{problem}）", file=sys.stderr)
        note = RETRY_NOTE[lang].format(hook=hook, problem=problem)
    return ""


def hidden_part_problem(scene: str, speaker: str, theme: str) -> str:
    """意味当ての場面・話し手が決まりに合わない理由。合えば空。"""
    for name, value, limit in (
        ("scene", scene, HIDDEN_SCENE_MAX), ("speaker", speaker, HIDDEN_SPEAKER_MAX)
    ):
        if not value:
            return f"{name} が空"
        if len(value) > limit:
            return f"{name} が{len(value)}字で{limit}字を超えた"
        if _THAI.search(value) or re.search(r"[、。，？?！!「」👇#\n]", value):
            return f"{name} にタイ文字か記号が入った"
    return bl_clue_problem(scene + speaker) if theme == "BLドラマ" else ""


def check_hidden_hook(key: str, hook: str, sentence: dict) -> str:
    """書き出しが例文と食い違う点。無いか、見直せなければ空。"""
    prompt = HIDDEN_CHECK_PROMPT.format(
        opening=hook,
        translation=sentence["japanese_translation"],
        usage=usage_of(sentence),
    )
    try:
        answer = ask_gemini(key, prompt, HIDDEN_CHECK_SCHEMA)
    except (requests.RequestException, KeyError, IndexError, ValueError) as error:
        print(f"書き出しの見直しに失敗: {error}", file=sys.stderr)
        return ""
    return "" if answer.get("ok") else str(answer.get("conflict") or "例文と食い違う")


def usage_of(sentence: dict) -> str:
    return (sentence.get("context") or {}).get("usage_scenarios") or "-"


def generate_hidden_hook(key: str, sentence: dict, theme: str, shape: str) -> str:
    """意味当ての書き出し。場面と話し手を Gemini に選ばせて shape に入れ、例文との食い違いを
    見直させる。決まらなければ空。"""
    if not key:
        return ""
    prompt = HIDDEN_PROMPT.format(
        thai=sentence["thai_text"],
        translation=sentence["japanese_translation"],
        usage=usage_of(sentence),
        scene_max=HIDDEN_SCENE_MAX,
        speaker_max=HIDDEN_SPEAKER_MAX,
    )
    note = ""
    for _ in range(HOOK_ATTEMPTS):
        try:
            answer = ask_gemini(key, prompt + note, HIDDEN_SCHEMA)
        except (requests.RequestException, KeyError, IndexError, ValueError) as error:
            print(f"Gemini の書き出しに失敗: {error}", file=sys.stderr)
            continue
        scene, speaker = (str(answer.get(k) or "").strip() for k in ("scene", "speaker"))
        scene = scene.rstrip("、")
        hook = shape.format(scene=scene, speaker=speaker)
        problem = hidden_part_problem(scene, speaker, theme) or check_hidden_hook(
            key, hook, sentence
        )
        if not problem:
            return hook
        print(f"場面・話し手を考え直させる: {scene}／{speaker}（{problem}）", file=sys.stderr)
        note = f"\n\n前回の答え「{scene}／{speaker}」は使えない（{problem}）。直して答える。"
    return ""


def pick_with_hidden_hook(
    key: str, picked: dict, shortlist: list[dict], theme: str, shape: str
) -> tuple[dict, str]:
    """意味当ての書き出しが決まる例文と、その書き出し。

    説明文のように誰かのせりふにならない文では決まらないので、候補の別の文に替える。
    どの文でも決まらなければ、最初に選んだ文と空（決まり文句になる）。
    """
    for sentence in [picked, *(s for s in shortlist if s is not picked)]:
        hook = generate_hidden_hook(key, sentence, theme, shape)
        if hook:
            return sentence, hook
        print(f"書き出しが決まらない: {sentence['thai_text']}", file=sys.stderr)
    return picked, ""


def join_scene(lines: list[str]) -> str:
    """画面では2行の書き出しを、題名と読み上げ用に句読点でつなぐ。"""
    marks = tuple("、。！？!?…")
    out = ""
    for i, line in enumerate(lines):
        out += line if line.endswith(marks) else line + ("。" if i == len(lines) - 1 else "、")
    return out


def scene_question(lines: list[str]) -> str:
    """本文に使う「〜とき、なんて言う？」。"""
    return join_scene(lines).rstrip("。") + "、" + SCENE_ASK


def title_lines(lines: list[str], lang: str = "ja") -> list[str]:
    """動画の最初の画面。「〜とき」を「〜ときの／タイ語」にして、次にタイ語が来ると分かるようにする。"""
    if lang == "en":
        return ["Thai for", *lines]
    if lang == "ko":
        return [*lines[:-1], lines[-1] + " 쓰는", "태국어"]
    return [*lines[:-1], lines[-1] + "の", "タイ語"] if lines[-1].endswith("とき") else lines


def scene_title(lines: list[str], lang: str = "ja") -> str:
    """読み上げ・題名・説明文に使う「〜ときのタイ語」。"""
    if lang != "ja":
        return " ".join(title_lines(lines, lang))
    text = join_scene(lines)
    return text.rstrip("。") + "のタイ語" if lines[-1].endswith("とき") else text


def scene_problem(place: str, want: str, sentence: dict, theme: str, slack: int = SCENE_SLACK) -> str:
    """ショートの書き出しが決まりに合わない理由。合えば空。"""
    for name, value, limit in (
        ("place", place, SCENE_PLACE_MAX), ("want", want, SCENE_WANT_MAX)
    ):
        if not value:
            return f"{name} が空"
        if len(value) > limit + slack:
            return f"{name} が{len(value)}字で{limit}字を超えた。細かい説明を削って短い言葉にする"
        if _THAI.search(value) or re.search(r"[、。，？?！!…「」👇#\n]", value):
            return f"{name} にタイ文字か記号が入った"
    if place.endswith(("とき", "時")):
        return "place が「とき」で終わり、後ろの「とき」と重なる"
    if not want.endswith(("たい", "ほしい", "欲しい")):
        return "want が「たい」「ほしい」で終わっていない"
    if want.count("を") > 1 or re.search(r"を(さそ|誘|(ぐち|愚痴)を)|へ提案", want):
        return "want の助詞がおかしい。「〜にさそいたい」「ぐちを言いたい」「〜を提案したい」のようにする"
    if "と伝えたい" in want:
        return "「〜と伝えたい」は使えない。言う目的を書く"
    if sentence["japanese_translation"].rstrip("。！!？?") in want:
        return "答えの訳がそのまま入った"
    return bl_clue_problem(place + want) if theme == "BLドラマ" else ""


def scene_problem_l10n(place: str, want: str, sentence: dict, theme: str, lang: str) -> str:
    """英語・韓国語の書き出しが決まりに合わない理由。合えば空。"""
    for name, value, limit in zip(("place", "want"), (place, want), SCENE_LIMITS_L10N[lang]):
        if not value:
            return f"{name}: empty"
        if len(value) > limit + SCENE_SLACK:
            return f"{name}: {len(value)} characters, over the limit of {limit}"
        if _THAI.search(value) or re.search(r"[.,?!:;\"#\n]", value):
            return f"{name}: contains Thai script or punctuation"
    if lang == "en" and not re.match(r"[a-z]\w*ing\b", want):
        return "want: must start with a lowercase -ing verb"
    if lang == "en" and re.search(r"\bthai\b", f"{want} {place}", re.IGNORECASE):
        return 'do not write "Thai"'
    # 関係形の語尾（-ㄹ/-을）。ハングル1字の終声が ㄹ かを見る。
    if lang == "ko" and (ord(want[-1]) - 0xAC00) % 28 != 8:
        return "want: -ㄹ/-을 로 끝나지 않는다"
    if sentence["japanese_translation"].rstrip(".!?").lower() in want.lower():
        return "want: copies the translation"
    return bl_clue_problem(f"{place} {want}") if theme == "BLドラマ" else ""


def translate_sentence(key: str, sentence: dict) -> dict | None:
    """日本語の訳と単語の意味を英語に替える。訳せなければ None。"""
    words = sentence["word_breakdown"]
    prompt = TRANSLATE_PROMPT.format(
        thai=sentence["thai_text"],
        translation=sentence["japanese_translation"],
        usage=(sentence.get("context") or {}).get("usage_scenarios") or "-",
        words="\n".join(f"- {w['word']}: {w['meaning']}" for w in words),
        count=len(words),
    )
    for _ in range(HOOK_ATTEMPTS):
        try:
            answer = ask_gemini(key, prompt, TRANSLATE_SCHEMA, max_tokens=512)
            text = str(answer["translation"]).strip()
            meanings = [str(m).strip() for m in answer["meanings"]]
        except (requests.RequestException, KeyError, IndexError, ValueError, TypeError) as error:
            print(f"Gemini の英訳に失敗: {error}", file=sys.stderr)
            continue
        if (text and len(meanings) == len(words) and all(meanings)
                and not re.search(r"[\u0e00-\u0e7f\u3040-\u30ff\u4e00-\u9fff]", " ".join([text, *meanings]))):
            return {
                **sentence,
                "japanese_translation": text,
                "word_breakdown": [{**w, "meaning": m} for w, m in zip(words, meanings)],
            }
        print(f"英訳をやり直す: {text} / {meanings}", file=sys.stderr)
    return None


def check_scene(key: str, lines: list[str], sentence: dict, lang: str = "ja") -> str:
    """書き出しの言葉の崩れを Gemini に見直させる。問題が無いか、見直せなければ空。"""
    if lang == "ja":
        prompt = SCENE_CHECK_PROMPT.format(
            opening=join_scene(lines), translation=sentence["japanese_translation"]
        )
    else:
        prompt = SCENE_CHECK_PROMPT_L10N.format(
            language=LANGUAGE_NAMES[lang], opening=scene_title(lines, lang),
            translation=sentence["japanese_translation"], tail=SCENE_TAILS[lang],
        )
    try:
        answer = ask_gemini(key, prompt, SCENE_CHECK_SCHEMA)
    except (requests.RequestException, KeyError, IndexError, ValueError) as error:
        print(f"書き出しの見直しに失敗: {error}", file=sys.stderr)
        return ""
    return "" if answer.get("ok") else str(answer.get("problem") or "日本語が不自然")


def generate_scene(key: str, sentence: dict, theme: str, lang: str = "ja") -> dict | None:
    """ショートの書き出し2行と絵文字を Gemini に考えさせる。最後まで合わなければ None。"""
    if not key:
        return None
    place_max, want_max = SCENE_LIMITS_L10N.get(lang, (SCENE_PLACE_MAX, SCENE_WANT_MAX))
    prompt = SCENE_PROMPT_L10N.get(lang, SCENE_PROMPT).format(
        thai=sentence["thai_text"],
        translation=sentence["japanese_translation"],
        usage=(sentence.get("context") or {}).get("usage_scenarios") or "-",
        place_max=place_max,
        want_max=want_max,
    )
    if theme == "BLドラマ":
        prompt = prompt.replace(
            "- emoji", SCENE_BL_NOTE_L10N.get(lang, SCENE_BL_NOTE) + "- emoji", 1)
    note = ""
    spare = None  # 決まりには合うが、見直しで指摘された書き出し。最後まで通らなければこれを使う。
    for _ in range(SCENE_ATTEMPTS):
        try:
            answer = ask_gemini(key, prompt + note, SCENE_SCHEMA)
            place, want = (str(answer[k]).strip().rstrip("、。.") for k in ("place", "want"))
            # 「友達と」で止まると want につながらないので補う。
            if place.endswith("と"):
                place += "話していて"
            emoji = str(answer["emoji"]).replace(" ", "")
            if not emoji or len(emoji) > 8 or any(c.isalnum() for c in emoji):
                emoji = SCENE_EMOJI
        except (requests.RequestException, KeyError, IndexError, ValueError, TypeError) as error:
            print(f"Gemini の書き出しに失敗: {error}", file=sys.stderr)
            continue
        if lang == "ja":
            problem = scene_problem(place, want.removesuffix("とき"), sentence, theme)
            lines = [place, want.removesuffix("とき") + "とき"]
        else:
            want = want.removesuffix("때").rstrip() if lang == "ko" else want
            problem = scene_problem_l10n(place, want, sentence, theme, lang)
            lines = [want, place] if lang == "en" else [place, want + " 때"]
        if not problem:
            problem = check_scene(key, lines, sentence, lang)
            if not problem:
                return {"hook": lines, "emoji": emoji}
            spare = spare or {"hook": lines, "emoji": emoji}
        elif lang == "ja" and not scene_problem(
            place, want.removesuffix("とき"), sentence, theme, SCENE_SPARE_SLACK
        ):
            spare = spare or {"hook": lines, "emoji": emoji}
        print(f"書き出しを考え直させる: {place}／{want} {emoji}（{problem}）", file=sys.stderr)
        note = RETRY_NOTE["en" if lang == "en" else "ja"].format(
            hook=f"{place}／{want}", problem=problem)
    return spare


def generate_point(key: str, sentence: dict) -> list[str]:
    """動画の最後に出す学習単語の解説1文。作れなければ空（その画面を飛ばす）。"""
    words = sentence.get("word_breakdown") or []
    target = next((w for w in words if w["word"] == sentence.get("key_word")), None)
    if not key or not target:
        return []
    prompt = POINT_PROMPT.format(
        word=target["word"],
        meaning=target["meaning"],
        thai=sentence["thai_text"],
        translation=sentence["japanese_translation"],
        line_max=POINT_LINE_MAX,
    )
    note = ""
    for _ in range(HOOK_ATTEMPTS):
        try:
            point = str(ask_gemini(key, prompt + note, POINT_SCHEMA)["point"]).strip()
        except (requests.RequestException, KeyError, IndexError, ValueError, TypeError) as error:
            print(f"Gemini の解説に失敗: {error}", file=sys.stderr)
            continue
        if not point:
            problem = "空"
        elif len(point) > POINT_LINE_MAX:
            problem = f"{POINT_LINE_MAX}字を超えた"
        elif re.search(r"[A-Za-z]", point) or _THAI.search(point):
            problem = "タイ文字かローマ字が入った"
        elif re.search(r"置[きくい]|[前後]に|後ろ|文末|直[前後]", point):
            # 語順は、例文と逆の説明が出ることがあった（2026-12-17）。
            problem = "語順の説明が入った。意味とニュアンスだけを書く"
        else:
            return [point]
        print(f"解説を考え直させる: {point}（{problem}）", file=sys.stderr)
        note = RETRY_NOTE["ja"].format(hook=point, problem=problem)
    return []


# 発音表記に算用数字が残っていたら、数字が読みに変換されていない
# （例: 「50 บาท」が「5 bàat」）。生成側の取りこぼしなので投稿には回さない。
_DIGITS = re.compile(r"[0-9\u0e50-\u0e59]")


def looks_broken(sentence: dict, words: tuple[int, int] = (MIN_WORDS, MAX_WORDS)) -> bool:
    """機械的に分かる破綻だけ弾く。中身の自然さはプールの確認で見ている。"""
    thai = sentence.get("thai_text") or ""
    pronunciation = sentence.get("pronunciation") or ""
    japanese = sentence.get("japanese_translation") or ""

    if not thai or not pronunciation or not japanese:
        return True
    if _DIGITS.search(pronunciation):
        return True
    # 画像1枚に収まらない長さは詳細画面の見栄えが崩れる。
    if len(thai) > 80:
        return True

    breakdown = sentence.get("word_breakdown") or []
    if not breakdown:
        return True
    if not words[0] <= len(breakdown) <= words[1]:
        return True
    # 分解した単語が本文に無い＝分解がずれている。
    for word in breakdown:
        text = (word or {}).get("word") or ""
        if not text or text not in thai:
            return True
    return False


def sound_only(
    pool: list[dict], words: tuple[int, int] = (MIN_WORDS, MAX_WORDS)
) -> list[dict]:
    """破綻と語数で候補を絞る。残らなければ空を返して呼び出し側に落とさせる。"""
    if not pool:
        return []
    sound = [s for s in pool if not looks_broken(s, words)]
    print(f"破綻を除いて {len(sound)}/{len(pool)} 件", file=sys.stderr)
    return sound


def reviewed_only(pool: list[dict]) -> list[dict]:
    """確認（pool_review か Codex の見直し）を通った文に絞る。

    確認前の在庫には自然さを見ていない文が混じり、X に出て目立ったため（2026-12-03）。
    印（reviewed）の付いた文が1件も無いプール（en など、印を付ける前）は絞らない。
    """
    reviewed = [s for s in pool if s.get("reviewed")]
    if not reviewed:
        print("確認済みの印が無いので絞らない", file=sys.stderr)
        return pool
    print(f"確認済みに絞って {len(reviewed)}/{len(pool)} 件", file=sys.stderr)
    return reviewed


def theme_only(pool: list[dict], theme: str) -> list[dict]:
    """テーマに含まれる個別テーマだけ残す。トピックが無い例文は落とす。"""
    prefixes = THEMES[theme]

    def in_theme(sentence: dict) -> bool:
        context = sentence.get("context") or {}
        topic = context.get("topic") or ""
        sub_theme = context.get("subTheme") or ""
        return topic.startswith(prefixes) or sub_theme.startswith(prefixes)

    picked = [s for s in pool if in_theme(s)]
    print(f"{theme}に絞って {len(picked)}/{len(pool)} 件", file=sys.stderr)
    return picked


def bl_drama_only(pool: list[dict], rng: random.Random) -> list[dict]:
    """作品の見当がつく例文だけ残し、そのうち1作品に絞る。

    作品で分けずに抽選すると例文の多い作品（猫・幽霊）ばかり出るので、
    先に作品を抽選する。
    """
    by_drama: dict[str, list[dict]] = {}
    for sentence in pool:
        for drama, markers in BL_DRAMA_MARKERS.items():
            text = sentence["thai_text"] + (
                (sentence.get("context") or {}).get("usage_scenarios") or ""
            )
            if any(m in text for m in markers):
                by_drama.setdefault(drama, []).append(sentence)
                break
    if not by_drama:
        return []
    drama = rng.choice(sorted(by_drama))
    print(f"作品: {drama}（{len(by_drama[drama])}件）", file=sys.stderr)
    return by_drama[drama]


def names_person(sentence: dict) -> bool:
    """本文に人物名が入った文か（単語分解の品詞か意味の注記で見る）。"""
    return any(
        w.get("grammatical_role") == "固有名詞"
        or re.search(r"人名|名前[）)]|あだ名", w.get("meaning") or "")
        for w in sentence.get("word_breakdown") or []
    )


def word_count(sentence: dict) -> int:
    return len(sentence.get("word_breakdown") or [])


def scene_of(sentence: dict) -> str:
    context = sentence.get("context") or {}
    return context.get("subTheme") or context.get("topic") or ""


def grammar_tags(sentence: dict) -> list[str]:
    words = {(w or {}).get("word") or "" for w in sentence.get("word_breakdown") or []}
    return [
        tag for tag, markers in GRAMMAR_MARKERS.items() if words.intersection(markers)
    ]


def features(sentence: dict) -> dict:
    """投稿の記録に残す例文の特徴。過去の投稿と比べる材料にする。"""
    return {
        "word_count": word_count(sentence),
        "char_count": len(sentence["thai_text"]),
        "scene": scene_of(sentence),
        "grammar": grammar_tags(sentence),
    }


def posted_at(entry: dict) -> datetime | None:
    try:
        return datetime.fromisoformat(entry["posted_at"]).astimezone(JST)
    except (KeyError, ValueError):
        return None


def post_slot(entry: dict) -> str:
    """投稿の枠。枠を記録する前の投稿は投稿時刻から割り出す（指定時刻の
    数分後に出るので、時の値がそのまま枠になる）。"""
    if entry.get("slot"):
        return entry["slot"]
    at = posted_at(entry)
    return f"{at.hour:02d}00" if at else ""


def post_weekday(entry: dict) -> int | None:
    if "weekday" in entry:
        return entry["weekday"]
    at = posted_at(entry)
    return at.weekday() if at else None


def settled(entry: dict, now: datetime) -> bool:
    at = posted_at(entry)
    return at is not None and now - at >= timedelta(days=SETTLE_DAYS)


def slot_history(history: list[dict], slot: str) -> list[dict]:
    """同じ枠の例文の投稿。Tips・ガイドはテーマが THEMES に無いので落ちる。"""
    return [
        h
        for h in history
        if post_id(h) and h.get("theme") in THEMES and post_slot(h) == slot
    ]


def refresh_metrics(
    history: list[dict], slot: str, now: datetime, platform: str
) -> dict:
    """同じ枠で、表示回数が未取得か、まだ確定していない投稿の数字を取り直す。"""
    stale = [
        post_id(h)
        for h in slot_history(history, slot)
        if "impressions" not in h or not settled(h, now)
    ][-FETCH_LIMIT:]
    if platform == "threads":
        return fetch_threads_metrics(stale)
    if platform == "youtube":
        from post_to_youtube import fetch_youtube_metrics

        return fetch_youtube_metrics(stale)
    return fetch_metrics(stale)


def fetch_threads_metrics(post_ids: list[str]) -> dict[str, dict]:
    """投稿ごとの表示回数と反応の数を Threads のインサイトから引く。引けなければ空。

    1件ずつ問い合わせる（まとめて引く口が無い）。読み取りは無料。
    """
    token = os.environ.get("THREADS_ACCESS_TOKEN")
    if not post_ids or not token:
        return {}
    result = {}
    for pid in post_ids:
        try:
            response = requests.get(
                f"https://graph.threads.net/v1.0/{pid}/insights",
                params={
                    "metric": "views,likes,replies,reposts",
                    "access_token": token,
                },
                timeout=30,
            )
        except requests.RequestException as error:
            print(f"反応の取得に失敗: {error}", file=sys.stderr)
            return result
        if response.status_code != 200:
            print(
                f"反応の取得を諦める: {response.status_code} "
                f"{response.text[:120]}",
                file=sys.stderr,
            )
            return result
        values = {}
        for metric in response.json().get("data", []):
            points = metric.get("values") or [metric.get("total_value") or {}]
            values[metric.get("name")] = points[0].get("value", 0) if points else 0
        # X と同じく、いいね・リポスト・返信を同じ重みで足す。
        result[pid] = {
            "impressions": values.get("views", 0),
            "score": values.get("likes", 0)
            + values.get("reposts", 0)
            + values.get("replies", 0),
        }
    return result


def fetch_metrics(tweet_ids: list[str]) -> dict[str, dict]:
    """投稿ごとの表示回数と反応の数を X から引く。引けなければ空。"""
    if not tweet_ids:
        return {}

    keys = [
        "X_API_KEY",
        "X_API_SECRET",
        "X_ACCESS_TOKEN",
        "X_ACCESS_TOKEN_SECRET",
    ]
    if any(not os.environ.get(k) for k in keys):
        return {}

    session = OAuth1Session(*(os.environ[k] for k in keys))
    try:
        response = session.get(
            "https://api.x.com/2/tweets",
            params={
                "ids": ",".join(tweet_ids),
                "tweet.fields": "public_metrics",
            },
            timeout=30,
        )
        if response.status_code != 200:
            print(
                f"反応の取得を諦める: {response.status_code} "
                f"{response.text[:120]}",
                file=sys.stderr,
            )
            return {}
        metrics = {
            t["id"]: t.get("public_metrics", {})
            for t in response.json().get("data", [])
        }
    except requests.RequestException as error:
        print(f"反応の取得に失敗: {error}", file=sys.stderr)
        return {}

    # いいね・リポスト・返信を同じ重みで足す。
    return {
        tweet_id: {
            "impressions": m.get("impression_count", 0),
            "score": m.get("like_count", 0)
            + m.get("retweet_count", 0)
            + m.get("reply_count", 0),
        }
        for tweet_id, m in metrics.items()
    }


def _median_impressions(entries: list[dict]) -> float | None:
    values = [h["impressions"] for h in entries if "impressions" in h]
    return statistics.median(values) if values else None


def weekday_factor(
    history: list[dict], theme: str, weekday: int
) -> tuple[float, str]:
    """そのテーマの曜日の伸びやすさ（全体の中央値との比）。件数が足りなければ
    平日／週末でまとめ、それでも足りなければ補正しない。"""
    mine = [h for h in history if h.get("theme") == theme and "impressions" in h]
    overall = _median_impressions(mine)
    if not overall:
        return 1.0, ""
    weekend = weekday >= 5
    for label, same in (
        (f"{WEEKDAYS[weekday]}曜", lambda d: d == weekday),
        ("週末" if weekend else "平日", lambda d: d is not None and (d >= 5) == weekend),
    ):
        group = [h for h in mine if same(post_weekday(h))]
        if len(group) >= WEEKDAY_MIN_POSTS:
            return _median_impressions(group) / overall, label
    return 1.0, ""


def choose_theme(
    history: list[dict],
    slot: str,
    weekday: int,
    themes: list[str],
    rng: random.Random,
    tried: list[dict] | None = None,
    explore_posts: int = EXPLORE_POSTS,
    scored_min: int = 0,
) -> tuple[list[str], str]:
    """枠と曜日からテーマの順位を決める。候補が無いテーマは呼び出し側が飛ばす。

    まだ試していないテーマ（枠の中で explore_posts 件未満か、点数に使う history で
    scored_min 件未満）があればそれを先に、
    試し終えたら EXPLORE_RATE の割合で抽選し、残りは点数の高い順にする。
    点数 ＝ 枠×テーマの表示回数の中央値 × 曜日の補正。
    tried は試した件数を数える履歴。空なら点数と同じ history で数える。
    """
    mine = slot_history(history, slot)
    done = mine if tried is None else slot_history(tried, slot)
    counts = {t: sum(1 for h in done if h["theme"] == t) for t in themes}
    scored_counts = {t: sum(1 for h in mine if h["theme"] == t) for t in themes}
    shuffled = rng.sample(themes, len(themes))

    unexplored = [
        t
        for t in shuffled
        if counts[t] < explore_posts or scored_counts[t] < scored_min
    ]
    if unexplored:
        rest = [t for t in shuffled if t not in unexplored]
        first = unexplored[0]
        return unexplored + rest, f"探索（{slot}で{first}は{counts[first]}件）"
    if rng.random() < EXPLORE_RATE:
        return shuffled, "抽選（偏り防止）"

    scores: dict[str, tuple[float, str]] = {}
    for theme in themes:
        base = _median_impressions([h for h in mine if h["theme"] == theme]) or 0
        factor, label = weekday_factor(history, theme, weekday)
        n = sum(1 for h in mine if h["theme"] == theme and "impressions" in h)
        note = f"{slot}の中央値{base:.0f}（{n}件）"
        if label:
            note += f"×{label}補正{factor:.2f}"
        scores[theme] = (base * factor, note)
    ranked = sorted(themes, key=lambda t: -scores[t][0])
    return ranked, f"点数最大: {scores[ranked[0]][1]}"


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--project", required=True)
    parser.add_argument("--out", default="build/x_post")
    parser.add_argument(
        "--seed",
        default="",
        help="抽選の種。再現用。",
    )
    parser.add_argument(
        "--themes",
        default="",
        help=f"抽選するテーマをカンマ区切りで。空なら全部。候補: {','.join(THEMES)}",
    )
    parser.add_argument(
        "--slot",
        default="",
        help="投稿の枠（0700 など）。空なら今の --tz の時から決める。",
    )
    # 枠・曜日を数える時間帯。英語アカウントは米国西部に合わせる。
    parser.add_argument("--tz", default="Asia/Tokyo")
    parser.add_argument("--platform", choices=PLATFORMS, default="x")
    parser.add_argument("--lang", choices=LANGS, default="ja")
    parser.add_argument(
        "--style",
        choices=("app", "scene"),
        default="app",
        help="scene は声調の線のショート用",
    )
    args = parser.parse_args()
    lang = args.lang
    scene_style = args.style == "scene"
    if lang == "ko" and not scene_style:
        print("韓国語は --style scene だけ", file=sys.stderr)
        return 1
    # 英語のショートは、日本語の確認済みの文から選んで英訳する。
    translate = scene_style and lang == "en"
    corpus_lang = "ja" if translate else lang

    themes = [t.strip() for t in args.themes.split(",") if t.strip()] or list(
        THEMES
    )
    unknown = [t for t in themes if t not in THEMES]
    if unknown:
        print(f"知らないテーマ: {','.join(unknown)}", file=sys.stderr)
        return 1

    bucket = storage.Client(project=args.project).bucket(
        f"{args.project}-uvm-data"
    )
    state = load_json(bucket, posted_object(args.platform, lang), {})
    # 例文は投稿先ごとに別の文にする。同じ言語のほかの投稿先で出した文も外す。
    posted = set(state.get("posted", [])).union(
        *(
            load_json(bucket, posted_object(p, lang), {}).get("posted", [])
            for p in PLATFORMS
            if p != args.platform
        )
    )
    # YouTube は全言語を同じチャンネルに出すので、ほかの言語で出した文も外す。
    if args.platform == "youtube":
        for other in LANGS:
            if other != lang:
                posted |= set(load_json(bucket, posted_object("youtube", other), {}).get("posted", []))
    now = datetime.now(ZoneInfo(args.tz))
    slot = args.slot or f"{now.hour:02d}00"
    weekday = now.weekday()

    # 同じ本文が両方にあれば先に読んだほうを残す。
    corpus = list(
        {
            sentence_key(s): s
            for name in reversed(corpus_objects(corpus_lang))
            for s in load_json(bucket, name, [])
        }.values()
    )
    if not corpus:
        print(
            f"コーパスが無い: gs://{bucket.name}/{corpus_objects(corpus_lang)}",
            file=sys.stderr,
        )
        return 1
    if scene_style:
        # 確認済みの印が無いときに reviewed_only は全件を通すので、ここで止める。
        if not any(s.get("reviewed") for s in corpus):
            print("確認済みの例文が無いので動画を作らない", file=sys.stderr)
            return 1
        sound = sound_only(reviewed_only(corpus), SCENE_WORDS)
        # 動画の読みはカナで出すので、カナにできない綴り（S-N-S、khráp/khá など）の文は使わない。
        # 声調の線を音節ごとに引けない文（文字に書かれない母音がある สบาย など）も使わない。
        sound = [s for s in sound if to_kana(s.get("pronunciation") or "") and can_draw(s)]
    else:
        sound = sound_only(reviewed_only(corpus))

    # 取り直した数字を先に履歴へ重ねる。テーマの点数も過去の投稿の並びも新しい値で見る。
    fetched = refresh_metrics(state.get("history", []), slot, now, args.platform)
    history = [{**h, **fetched.get(post_id(h), {})} for h in state.get("history", [])]

    rng = random.Random(args.seed or None)
    # YouTube は 2026-12-16 に動画の形式を替えて再生回数の水準が変わった。前の形式の数字を混ぜると、
    # 替えたあとに出したテーマだけが高く見えるので、今の形式の投稿だけで点数をつける。
    scored, tried, explore_posts, scored_min = history, None, EXPLORE_POSTS, 0
    if scene_style and args.platform == "youtube":
        scored = [h for h in history if h.get("hook_type") == SCENE_HOOK_TYPE]
    # X の 12:00 も 2026-12-26 に声調の線の動画へ替えて表示の水準が変わったので、点数はその動画の投稿だけでつける。
    # 試した件数には前の形式の投稿も数える（全テーマを動画で試し直すと1か月かかるため）。
    # ただし、どのテーマも動画で EXPLORE_PITCH_MIN 本は出す。
    elif scene_style and args.platform == "x":
        scored = [h for h in history if h.get("video") == "pitch"]
        tried = history
        explore_posts = EXPLORE_POSTS_X_PITCH
        scored_min = EXPLORE_PITCH_MIN
    order, theme_reason = choose_theme(
        scored, slot, weekday, themes, rng, tried, explore_posts, scored_min
    )

    # 順位の高いテーマから、未投稿の候補が残るものを使う。
    # どのテーマも出し切ったら、投稿済みも含めて最初から回す（止まるよりは繰り返す）。
    unposted = [s for s in sound if sentence_key(s) not in posted]
    theme, candidates = "", []
    for pool in (unposted, sound):
        for theme in order:
            candidates = theme_only(pool, theme)
            if theme == "BLドラマ":
                if scene_style:
                    # 動画の見る人は作品を知らないので、人物名の入ったセリフは使わない。
                    candidates = [s for s in candidates if not names_person(s)]
                candidates = bl_drama_only(candidates, rng)
            if candidates:
                break
            print(f"{theme}は候補が無いので次のテーマへ", file=sys.stderr)
        if candidates:
            break
    if not candidates:
        print("条件に合う候補が無い", file=sys.stderr)
        return 1
    print(f"テーマ: {theme}（{theme_reason}）", file=sys.stderr)

    # 抽選で絞った候補から、品質がよく目を引く1件を Gemini に選ばせる。
    key = gemini_key(args.project)
    shortlist = rng.sample(candidates, min(SELECT_CANDIDATES, len(candidates)))
    chosen = (
        choose_with_gemini(
            key, shortlist, theme, lang, scene_select_prompt(theme, corpus_lang) if scene_style else ""
        )
        if key
        else None
    )
    if chosen:
        picked, reason, chooser = shortlist[chosen[0]], chosen[1], "gemini"
    else:
        picked, reason, chooser = rng.choice(shortlist), "", "抽選"
    print(f"選定: {chooser}（{len(shortlist)}件から）{reason}", file=sys.stderr)

    # 日本語の X は、声調の線の動画の枠も含めて意味当て。ほかは場面の型のまま。
    hook_type = "hidden" if args.platform == "x" and lang == "ja" else "scene"
    generated = ""
    if hook_type == "hidden" and key:
        shown = sum(h.get("hook_type") == "hidden" for h in history)
        first_pick = picked
        picked, generated = pick_with_hidden_hook(
            key, picked, shortlist, theme, HIDDEN_HOOKS[shown % len(HIDDEN_HOOKS)]
        )
        if picked is not first_pick:
            reason = "最初に選んだ文は書き出しが例文と合わず、候補の別の文に替えた"
            print(f"例文を替えた: {picked['thai_text']}", file=sys.stderr)

    # 詳細画面は作成日を出す。Firestore の Timestamp はそのままでは JSON に
    # できないので、投稿日に置き換えて「不明」を出さない。
    picked = dict(picked)
    picked["created_at"] = now.isoformat()
    # UVM 由来の内部フィールドは投稿画面に出ないので落とす。
    picked = {k: v for k, v in picked.items() if _serializable(v)}
    if translate:
        picked = translate_sentence(key, picked) if key else None
        if not picked:
            print("英訳できないので動画を作らない", file=sys.stderr)
            return 1
    picked = localize_pos(picked, lang)

    out = Path(args.out)
    out.mkdir(parents=True, exist_ok=True)
    (out / "sentence.json").write_text(
        json.dumps(picked, ensure_ascii=False, indent=2), encoding="utf-8"
    )
    scene_fallback = ""
    if scene_style:
        # X の動画（build_pitch_short.py --format x）はタイ語と線だけで、場面も解説も出さない。
        in_video = hook_type != "hidden"
        if in_video:
            hook_type = SCENE_HOOK_TYPE
        scene = generate_scene(key, picked, theme, lang) if in_video else None
        if in_video:
            generated = scene_title(scene["hook"], lang) if scene else ""
        # 書き出しが作れなければ、テーマの決まり文句にする（形は同じ「〜ときのタイ語」）。
        if not scene:
            scene = {"hook": SCENE_FALLBACK_HOOKS[lang].get(theme, DEFAULT_SCENE_HOOK[lang]),
                     "emoji": SCENE_EMOJI}
        scene_fallback = scene_title(scene["hook"], lang)
        (out / "scene.json").write_text(
            json.dumps(
                # 解説は線の無い動画（日本語だけ）で使う。
                {"lang": lang, "point": generate_point(key, picked) if in_video and lang == "ja" else []}
                | scene,
                ensure_ascii=False,
            ),
            encoding="utf-8",
        )
    if hook_type != "hidden" and not scene_style:
        generated = generate_hook(
            key, picked, theme, lang, top_hooks_section(history, now, lang)
        )
    hidden = hook_type == "hidden"
    fallback = HIDDEN_FALLBACK_HOOK if hidden else scene_fallback
    text = build_text(picked, generated or fallback, theme, lang, hidden)
    if hidden:
        (out / "reply.txt").write_text(hidden_reply(picked), encoding="utf-8")
    # 実際に使った書き出し（決まり文句に替わった場合も含む）を履歴に残す。
    first = text.splitlines()[0]
    hook = first if first.endswith("👇") else ""
    print(f"書き出し: {first}（{'Gemini' if generated else '決まり文句'}）", file=sys.stderr)
    (out / "text.txt").write_text(text, encoding="utf-8")
    (out / "key.txt").write_text(sentence_key(picked), encoding="utf-8")
    (out / "theme.txt").write_text(theme, encoding="utf-8")
    # 取り直した数字は post_to_x.py / post_to_threads.py が posted.json の履歴へ書き戻す。
    (out / "metrics.json").write_text(json.dumps(fetched), encoding="utf-8")
    # 選んだ文脈。post_to_x.py が履歴に残し、次の回の判断材料にする。
    (out / "selection.json").write_text(
        json.dumps(
            {
                "slot": slot,
                "weekday": weekday,
                "theme_reason": theme_reason,
                "reason": reason,
                "hook": hook,
                "chooser": chooser,
                "hook_by": "gemini" if generated else "fallback",
                "hook_type": hook_type,
                **features(picked),
            },
            ensure_ascii=False,
        ),
        encoding="utf-8",
    )

    print(picked["thai_text"])
    return 0


def _serializable(value) -> bool:
    try:
        json.dumps(value)
        return True
    except TypeError:
        return False


if __name__ == "__main__":
    raise SystemExit(main())
