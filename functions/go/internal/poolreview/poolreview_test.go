package poolreview

import (
	"testing"

	"github.com/mnbst/thai-memo/functions/go/internal/sentence"
)

func TestMergePoolSkipsDuplicatesWithoutCap(t *testing.T) {
	existing := []sentence.Sentence{{ThaiText: "a"}, {ThaiText: "b"}}
	incoming := []sentence.Sentence{{ThaiText: "b"}, {ThaiText: "c"}, {ThaiText: "c"}}

	merged, added := MergePool(existing, incoming)
	if added != 1 {
		t.Errorf("added = %d, want 1（b は既存・c は入力内で重複）", added)
	}
	if len(merged) != 3 || merged[0].ThaiText != "a" {
		t.Fatalf("古い文を落とさず全部残すはず: %+v", merged)
	}
}

func TestApplyFix(t *testing.T) {
	orig := map[string]any{
		"thai_text": "ab", "pronunciation": "a b", "japanese_translation": "旧訳", "key_word": "a",
		"word_breakdown": []any{map[string]any{"word": "a"}, map[string]any{"word": "b"}},
	}

	s, err := ApplyFix(orig, map[string]any{"japanese_translation": "新訳"})
	if err != nil || s.JapaneseTranslation != "新訳" || s.ThaiText != "ab" {
		t.Errorf("書いたキーだけ差し替わっていない: %+v %v", s, err)
	}

	// 本文だけ直して分解を直し忘れたら止める。
	if _, err := ApplyFix(orig, map[string]any{"thai_text": "ac"}); err == nil {
		t.Error("分解と本文の食い違いを通した")
	}
	// key_word を本文から消したら止める。
	if _, err := ApplyFix(orig, map[string]any{
		"thai_text": "cb", "word_breakdown": []any{map[string]any{"word": "c"}, map[string]any{"word": "b"}},
	}); err == nil {
		t.Error("key_word のない本文を通した")
	}
}

// 直しで key_word を複合語にまとめた文は止める（หยุด → หยุดพัก）。
// 本文に文字列として残っていても、確認クイズで空欄にできない。
func TestApplyFixRejectsKeyWordMergedIntoCompound(t *testing.T) {
	orig := map[string]any{
		"thai_text": "ขอหยุดพักครับ", "pronunciation": "x", "japanese_translation": "訳", "key_word": "หยุด",
		"word_breakdown": []any{
			map[string]any{"word": "ขอ"}, map[string]any{"word": "หยุด"},
			map[string]any{"word": "พัก"}, map[string]any{"word": "ครับ"},
		},
	}
	if _, err := ApplyFix(orig, nil); err != nil {
		t.Fatalf("元の文（หยุด が1語）は通るはず: %v", err)
	}
	_, err := ApplyFix(orig, map[string]any{"word_breakdown": []any{
		map[string]any{"word": "ขอ"}, map[string]any{"word": "หยุดพัก"}, map[string]any{"word": "ครับ"},
	}})
	if err == nil {
		t.Error("key_word を複合語にまとめた直しを通した")
	}
	// ๆ の揺れ（เบา と เบาๆ）は空欄にできるので通す。
	if _, err := ApplyFix(map[string]any{
		"thai_text": "เบาๆหน่อย", "pronunciation": "x", "japanese_translation": "訳", "key_word": "เบา",
		"word_breakdown": []any{map[string]any{"word": "เบาๆ"}, map[string]any{"word": "หน่อย"}},
	}, nil); err != nil {
		t.Errorf("ๆ の揺れを止めた: %v", err)
	}
}
