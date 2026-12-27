"""例文の学習単語（key_word）の声調と発音の解説を作る（声調の線の動画を付けた X 投稿のリプライ用）。

声調は「頭の子音の種類 × 声調記号 × 音節の終わり方」で決まる。子音と記号は綴りから、母音の長さと
終わりの音はローマ字読みから取り、規則で出した声調が読みの声調と一致した音節にだけ理由を書く。
合わない音節（会話で声調が変わる ไหม mái など）は、理由を書かず声調だけを出す。
生成 AI は使わない。
"""

from __future__ import annotations

import re
import unicodedata

from syllables import PitchError, split_syllables

MID = "กจฎฏดตบปอ"
HIGH = "ขฃฉฐถผฝศษสห"
CLASS_NAMES = {"mid": "中子音", "high": "高子音", "low": "低子音"}
# ローマ字読みの声調記号（分解した結合文字）→ 声調。無ければ平声。
ROMAN_TONES = {"\u0300": "low", "\u0302": "falling", "\u0301": "high", "\u030c": "rising"}
# 名前と動きの言葉は動画（pitch.py の TONES）と同じ。pitch.py は音声認識モデルの依存を読むので写す。
TONES = {
    "mid": "平声（まっすぐ）",
    "low": "低声（低くまっすぐ）",
    "falling": "下降声（下げる）",
    "high": "高声（高い所で上げる）",
    "rising": "上昇声（低い所から上げる）",
}
# 声調記号が付いた音節の声調。中子音以外の ๊ ๋ は規則に無いので載せない。
MARKED = {
    "mid": {"่": "low", "้": "falling", "๊": "high", "๋": "rising"},
    "high": {"่": "low", "้": "falling"},
    "low": {"่": "falling", "้": "high"},
}
_ROMAN = re.compile(r"(kh|ng|ch|ph|th|[kjsydtnbpfmrlwh])?([rlw])?([aiueoʉɛɔə]+)(ng|[ptknmwy])?")
STOPS = ("k", "t", "p")
# 日本語に無い音・日本語と出し方が違う音のコツ。日本語とほぼ同じ音（m・n・h・b・d・a・i・e・o など）は載せない。
# 文言はガイドの発音の投稿（study_posts.json）に合わせる。
HEAD_TIPS = {
    "k": "息を強く出さない（ガ寄り）",
    "t": "息を強く出さない「タ」の音",
    "p": "息を強く出さない「パ」の音",
    "j": "息を強く出さない「チャ」の音（ジャ寄り）",
    "kh": "息を強く出す「カ」の音",
    "th": "息を強く出す「タ」の音",
    "ph": "息を強く出す「パ」の音",
    "ch": "息を強く出す「チャ」の音",
    "ng": "鼻にかけた「ガ」の音",
    "r": "舌先を震わせる巻き舌",
    "l": "舌先を上の歯ぐきに付ける「ラ」の音",
    "f": "上の歯を下唇に軽く当てて息を出す",
    "w": "唇を丸めて突き出してから「ワ」",
}
VOWEL_TIPS = {
    "ʉa": "口を「イ」の形にして「ウ」と言ってから「ア」へ",
    "ua": "唇を丸めた「ウ」から「ア」へ",
    "ia": "「イ」から「ア」へ、切らずにつなげる",
    "ʉ": "口を「イ」の形にして「ウ」",
    "u": "唇を丸めてすぼめ、前に突き出して「ウ」",
    "ə": "力の抜けた「ウ」と「ア」の間",
    "ɛ": "口を大きく開けた「エ」",
    "ɔ": "口を丸く開けた「オ」",
}
FINAL_TIPS = {
    "k": "舌の奥で止め、音は出さない",
    "t": "舌先で止め、音は出さない",
    "p": "唇を閉じて止め、音は出さない",
    "ng": "口は閉じず、舌の奥を上げて鼻に抜く「ン」",
    "n": "舌先を上の歯ぐきに付けて「ン」",
    "m": "唇を閉じて「ム」（後ろに「ウ」を付けない）",
}


def _plain(roman: str) -> str:
    return "".join(c for c in unicodedata.normalize("NFD", roman.lower())
                   if not unicodedata.combining(c))


def roman_tone(roman: str) -> str:
    return next((ROMAN_TONES[c] for c in unicodedata.normalize("NFD", roman)
                 if c in ROMAN_TONES), "mid")


def tone_reason(say: str, roman: str) -> str:
    """その声調になる理由。規則で出した声調が読みと合わなければ空。"""
    match = _ROMAN.fullmatch(_plain(roman))
    first = next((c for c in say if "ก" <= c <= "ฮ"), "")
    if not match or not first:
        return ""
    kind = "mid" if first in MID else "high" if first in HIGH else "low"
    # ไหม の ห や อย่า の อ は、声調を決めるだけで音は無い。
    silent = first == "ห" and match[1] != "h" or first == "อ" and match[1]
    head = f"{CLASS_NAMES[kind]} {first}" + ("（読まない）" if silent else "")
    mark = next((c for c in say if c in "่้๊๋"), "")
    if mark:
        tone = MARKED[kind].get(mark)
        reason = f"{head}＋記号 {mark}"
    else:
        vowel, final = match[3], match[4]
        short = len(vowel) == 1
        stop = final in STOPS
        if stop or (short and not final):
            ending = f"-{final} で終わる" if stop else "短い母音で終わる"
            if kind != "low":
                tone = "low"
            else:
                tone = "high" if short else "falling"
                if stop:
                    ending = ("短い" if short else "長い") + f"母音＋-{final}"
            reason = f"{head}＋記号なし＋{ending}"
        else:
            tone = "rising" if kind == "high" else "mid"
            reason = f"{head}＋記号なし"
    return reason if tone == roman_tone(roman) else ""


def _syllable_tips(roman: str) -> list[str]:
    """1音節の音のコツ。頭の子音 → 2つ目の子音 → 母音 → 語末の順。"""
    match = _ROMAN.fullmatch(_plain(roman))
    if not match:
        return []
    head, glide, vowel, final = match.groups()
    tips = []
    if head == "s" and vowel.startswith("i"):
        tips.append("・s：「シ」ではなく「スィ」")
    elif head == "y" and vowel.startswith("i"):
        tips.append("・y：「イ」の前に軽く「ユ」の構えを入れる")
    elif head in HEAD_TIPS:
        tips.append(f"・{head}：{HEAD_TIPS[head]}")
    if glide:
        tips.append(f"・{glide}：{HEAD_TIPS[glide]}")
        tips.append(f"・{head}{glide}：間に母音を入れず、一息で")
    # 長い母音は同じ字を重ねて書く。コツは長さによらないので1つにして引く。
    short = re.sub(r"(.)\1", r"\1", vowel)
    if sound := next((v for v in VOWEL_TIPS if v in short), ""):
        shown = next((v for v in (sound[0] * 2 + sound[1:], sound) if v in vowel), sound)
        tips.append(f"・{shown}：{VOWEL_TIPS[sound]}")
    if final in FINAL_TIPS:
        tips.append(f"・語末の -{final}：{FINAL_TIPS[final]}")
    return tips


def sound_tips(syllables: list[dict]) -> str:
    """単語に出てくる、日本語に無い音のコツを音節ごとに全部。前の音節と同じコツは繰り返さない。"""
    seen: set[str] = set()
    blocks = []
    for s in syllables:
        tips = [t for t in _syllable_tips(s["ro"]) if t not in seen]
        seen.update(tips)
        if tips:
            blocks.append("\n".join([f"{s['th']} {s['ro']}", *tips]))
    return "\n".join(blocks)


def tone_notes(sentence: dict) -> str:
    """学習単語の「声調」と「発音のコツ」の解説。単語が分解に無い・音節に分けられないときは空。"""
    key_word = sentence.get("key_word")
    word = next((w for w in sentence.get("word_breakdown") or [] if w["word"] == key_word), None)
    if not word:
        return ""
    try:
        syllables = split_syllables([word])
    except PitchError:
        return ""
    lines = []
    for s in syllables:
        reason = tone_reason(s["say"], s["ro"])
        line = f"{s['th']} {s['ro']}：{TONES[roman_tone(s['ro'])]}"
        lines.append(line + (f"\n└ {reason}" if reason else ""))
    parts = [f"📌きょうの単語：{key_word}", "🎵声調\n" + "\n".join(dict.fromkeys(lines))]
    if tips := sound_tips(syllables):
        parts.append("👄発音のコツ\n" + tips)
    return "\n\n".join(parts)
