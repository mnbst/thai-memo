"""X のリプライに付ける声調と発音の解説の検査。

実行: python3 -m unittest scripts.tests.test_tone_notes
"""

from __future__ import annotations

import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "tools/x_post"))

from tone_notes import sound_tips, tone_notes, tone_reason  # noqa: E402


class ToneNotesTest(unittest.TestCase):
    def test_reason(self):
        for say, roman, expected in (
            ("แก", "kɛɛ", "中子音 ก＋記号なし"),
            ("กลับ", "klàp", "中子音 ก＋記号なし＋-p で終わる"),
            ("นะ", "ná", "低子音 น＋記号なし＋短い母音で終わる"),
            ("รัก", "rák", "低子音 ร＋記号なし＋短い母音＋-k"),
            ("มาก", "mâak", "低子音 ม＋記号なし＋長い母音＋-k"),
            ("ข้าว", "khâaw", "高子音 ข＋記号 ้"),
            ("ไหม", "mǎi", "高子音 ห（読まない）＋記号なし"),
            ("อย่า", "yàa", "中子音 อ（読まない）＋記号 ่"),
        ):
            with self.subTest(say):
                self.assertEqual(tone_reason(say, roman), expected)

    def test_no_reason_when_rule_and_reading_differ(self):
        self.assertEqual(tone_reason("ไหม", "mái"), "")
        self.assertEqual(tone_reason("ก็", "kɔ̂ɔ"), "")

    def test_every_foreign_sound_has_a_tip(self):
        tips = sound_tips([{"th": "พรุ่ง", "ro": "phrûng"}, {"th": "นี้", "ro": "níi"}])
        self.assertEqual([t.split("：")[0] for t in tips.splitlines()],
                         ["พรุ่ง phrûng", "・ph", "・r", "・phr", "・u", "・語末の -ng"])
        for roman, sound in (("mʉang", "ʉa"), ("mʉʉ", "ʉʉ"), ("tua", "ua"), ("dəən", "əə")):
            with self.subTest(roman):
                self.assertIn(f"・{sound}：", sound_tips([{"th": "", "ro": roman}]))

    def test_only_key_word(self):
        words = [
            {"word": "แก", "pronunciation": "kɛɛ", "syllables": ["แก"]},
            {"word": "กลับ", "pronunciation": "klàp", "syllables": ["กลับ"]},
        ]
        notes = tone_notes({"key_word": "กลับ", "word_breakdown": words})
        self.assertIn("กลับ klàp：低声", notes)
        self.assertNotIn("แก", notes)
        self.assertEqual(tone_notes({"key_word": "ไป", "word_breakdown": words}), "")

    def test_empty_when_syllables_do_not_match(self):
        self.assertEqual(tone_notes({"key_word": "สบาย", "word_breakdown": [
            {"word": "สบาย", "pronunciation": "sà-baai", "syllables": ["สบาย"]},
        ]}), "")


if __name__ == "__main__":
    unittest.main()
