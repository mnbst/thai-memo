"""例文の単語分解を、声調の線を引く音節に分ける（pitch.py と pick_sentence.py 用）。

pitch.py は音声認識モデル（torch 等）を読むので、文を選ぶだけの pick_sentence.py からはこちらを使う。
"""

from __future__ import annotations

import re

from kana import syllable_kana

# 前の音節をもう一度読む記号。音声認識モデルの文字に無いので、当てはめには前の音節の文字を使う。
REPEAT = "ๆ"


class PitchError(Exception):
    """線を出せるだけの確かさが無い。"""


def split_syllables(words: list[dict]) -> list[dict]:
    """単語分解を音節に分ける。

    th は画面に出すタイ文字、say は音声に当てはめる文字（ๆ は前の音節の文字）、ro はローマ字、
    read は画面に出す読み、head は語の頭の音節。

    文字に書かれない母音（สบาย の sà、เทศกาล の sà）があると、タイ文字の区切りが読みより少なく
    なり、音節ごとの線を引けないので PitchError。
    """
    out: list[dict] = []
    for w in words:
        romans = [r for r in re.split(r"[\s-]+", w["pronunciation"]) if r]
        thai = w.get("syllables") or []
        if not thai or len(thai) != len(romans):
            raise PitchError(f"音節の数が読みと合わない: {w['word']}")
        # 画面の読みはカナ。カナにできない綴りの語だけローマ字。
        kana = [k for part in w["pronunciation"].split() for k in syllable_kana(part)]
        reads = kana if len(kana) == len(romans) else romans
        for i, (t, r, k) in enumerate(zip(thai, romans, reads)):
            say = t
            if t == REPEAT:
                if not out:
                    raise PitchError(f"{REPEAT} の前に音節が無い: {w['word']}")
                say = out[-1]["say"]
            out.append({"th": t, "say": say, "ro": r, "read": k, "head": i == 0})
    return out


def can_draw(sentence: dict) -> bool:
    """音節ごとの線を引ける文か（音声との当てはまりは見ない）。"""
    try:
        split_syllables(sentence.get("word_breakdown") or [])
    except PitchError:
        return False
    return True
