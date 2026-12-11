package thainlp

import (
	"strings"
	"testing"
)

// 単語辞書・音節辞書に無い語で末子音だけが取り残されていた（2026-12-04、X の投稿で เสี่ยว が เสี่ย|ว）。
func TestSegmentSyllablesStranded(t *testing.T) {
	cases := map[string]string{
		"เสี่ยว":       "เสี่ยว",
		"เนอะ":         "เนอะ",
		"แอป":          "แอป",
		"แอปฟังเพลง":   "แอป|ฟัง|เพลง",
		"จอย":          "จอย",
		"แม่ง":         "แม่ง",
		"แอคเคานต์":    "แอค|เคานต์",
		"การเรียนภาษา": "การ|เรียน|ภา|ษา",
		"เป็นอะไร":     "เป็น|อะ|ไร",
		"อัปสกิล":      "อัป|สกิล",
	}
	for w, want := range cases {
		got, err := SegmentSyllables(w)
		if err != nil || strings.Join(got, "|") != want {
			t.Errorf("%s: got %v (%v), want %s", w, got, err, want)
		}
	}
}
