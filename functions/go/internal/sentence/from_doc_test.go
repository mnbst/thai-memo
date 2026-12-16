package sentence

import "testing"

// 保存した doc から、アプリが読むレスポンスの形に戻せること。
func TestFromDoc(t *testing.T) {
	data := map[string]any{
		"thai_text":            "ขอน้ำหน่อยครับ",
		"pronunciation":        "khɔ̌ɔ náam nɔ̀i khráp",
		"japanese_translation": "お水をください。",
		"word_breakdown": []any{
			map[string]any{"word": "น้ำ", "pronunciation": "náam", "meaning": "水"},
		},
		"context":         map[string]any{"topic": "食べ物・料理"},
		"key_word":        "น้ำ",
		"generation_tier": "free",
	}
	s, err := FromDoc("doc1", data)
	if err != nil {
		t.Fatal(err)
	}
	if s.ID != "doc1" || s.ThaiText != data["thai_text"] || s.GenerationTier != "free" ||
		s.JapaneseTranslation != data["japanese_translation"] ||
		len(s.TargetWords) != 1 || s.TargetWords[0] != "น้ำ" ||
		len(s.WordBreakdown) != 1 || s.WordBreakdown[0].Meaning != "水" ||
		s.Context["topic"] != "食べ物・料理" {
		t.Errorf("= %+v", s)
	}
}
