"""アプリのローマ字読みをカナにする（「こんな時なんて言う？」のショート用）。

規則だけで変える。書き方は study_posts.json の short の kana に揃える
（無気音の k はガ行、末子音の -ng はン、-ɛɛw はエーオ）。声調はカナでは表さない。
読めない綴りが1つでもあれば空を返し、呼び出し側はローマ字だけを出す。
"""

from __future__ import annotations

import re
import unicodedata

# 頭子音 → ア・イ・ウ・エ・オ の段
_ROWS = {
    "": "ア イ ウ エ オ", "k": "ガ ギ グ ゲ ゴ", "kh": "カ キ ク ケ コ",
    "ng": "ンガ ンギ ング ンゲ ンゴ", "j": "ジャ ジ ジュ ジェ ジョ",
    "ch": "チャ チ チュ チェ チョ", "s": "サ シ ス セ ソ", "y": "ヤ イ ユ イェ ヨ",
    "d": "ダ ディ ドゥ デ ド", "t": "タ ティ トゥ テ ト", "th": "タ ティ トゥ テ ト",
    "n": "ナ ニ ヌ ネ ノ", "b": "バ ビ ブ ベ ボ", "p": "パ ピ プ ペ ポ",
    "ph": "パ ピ プ ペ ポ", "f": "ファ フィ フ フェ フォ", "m": "マ ミ ム メ モ",
    "r": "ラ リ ル レ ロ", "l": "ラ リ ル レ ロ", "w": "ワ ウィ ウ ウェ ウォ",
    "h": "ハ ヒ フ ヘ ホ",
}
# 二重子音の1つ目
_CLUSTER = {"k": "グ", "kh": "ク", "p": "プ", "ph": "プ", "t": "ト", "th": "ト",
            "b": "ブ", "f": "フ", "d": "ド"}
# 母音 → (段, 後ろに付けるカナ)
_VOWELS = {
    "a": (0, ""), "aa": (0, "ー"), "i": (1, ""), "ii": (1, "ー"),
    "ʉ": (2, ""), "ʉʉ": (2, "ー"), "u": (2, ""), "uu": (2, "ー"),
    "e": (3, ""), "ee": (3, "ー"), "ɛ": (3, ""), "ɛɛ": (3, "ー"),
    "o": (4, ""), "oo": (4, "ー"), "ɔ": (4, ""), "ɔɔ": (4, "ー"),
    "ə": (2, ""), "əə": (2, "ー"), "iia": (1, "ア"), "ʉʉa": (2, "ア"), "uua": (2, "ア"),
    "ai": (0, "イ"), "aai": (0, "ーイ"), "aw": (0, "オ"), "aaw": (0, "ーオ"),
    "iw": (1, "ウ"), "ew": (3, "オ"), "eew": (3, "ーオ"), "ɛɛw": (3, "ーオ"),
    "iiaw": (1, "アオ"), "ɔɔi": (4, "ーイ"), "ooi": (4, "ーイ"), "ui": (2, "イ"),
    "uuai": (2, "アイ"), "ʉʉai": (2, "アイ"), "əəi": (2, "ーイ"),
}
_SYLLABLE = re.compile(r"(kh|ng|ch|ph|th|[kjsydtnbpfmrlwh])?([rlw])?([aiueoʉɛɔəw]+)(ng|[ptknm])?")


def _syllable(roman: str) -> str:
    plain = "".join(
        c for c in unicodedata.normalize("NFD", roman.lower()) if not unicodedata.combining(c)
    )
    m = _SYLLABLE.fullmatch(plain)
    if not m or m[3] not in _VOWELS:
        return ""
    head, glide, vowel, final = m[1] or "", m[2], m[3], m[4]
    step, tail = _VOWELS[vowel]
    if vowel == "əə" and not final:
        step = 0  # เธอ ター
    if glide and head:
        if head not in _CLUSTER:
            return ""
        out = _CLUSTER[head] + _ROWS[glide].split()[step]
    else:
        out = _ROWS[glide or head].split()[step]
    out += tail
    if final in ("p", "t", "k"):
        # 短い母音のあとは「ッ」を挟む（トック）。長い母音・二重母音のあとは挟まない（イーク）。
        return out + ("" if tail else "ッ") + {"p": "プ", "t": "ト", "k": "ク"}[final]
    return out + {"n": "ン", "ng": "ン", "m": "ム", None: ""}[final]


def syllable_kana(word: str) -> list[str]:
    """1語の読みを音節ごとのカナにする。読めない綴りがあれば空。"""
    parts = [_syllable(s) for s in word.split("-") if s]
    if not all(parts):
        return []
    for i in range(1, len(parts)):
        # キット＋トゥン は「キッ＋トゥン」、ヤン＋ンガイ は「ヤン＋ガイ」
        if parts[i - 1].endswith("ット") and parts[i].startswith("ト"):
            parts[i - 1] = parts[i - 1][:-1]
        elif parts[i - 1].endswith("ン") and parts[i].startswith("ン"):
            parts[i] = parts[i][1:]
    return parts


def to_kana(roman: str) -> str:
    """「khɔ̌ɔ ìik jaan khráp」→「コー イーク ジャーン クラップ」。"""
    words = ["".join(syllable_kana(word)) for word in roman.split()]
    return " ".join(words) if all(words) else ""
