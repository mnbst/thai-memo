package main

import (
	"testing"

	"github.com/mnbst/thai-memo/functions/go/internal/lang"
	"github.com/mnbst/thai-memo/functions/go/internal/sentence"
)

func TestHighConfidence(t *testing.T) {
	cases := []struct {
		word, meaning, tag string
		l                  lang.Lang
		want               bool
	}{
		{"พรุ่งนี้", "明日", "名詞", lang.JA, true},
		{"พรุ่งนี้", "明日", "副詞", lang.JA, false},
		{"ของ", "物", "名詞", lang.JA, true},
		{"ไป", "行く", "動詞", lang.JA, true},
		{"ไป", "〜してしまう", "動詞", lang.JA, false},
		{"ไป", "行く", "助動詞", lang.JA, false},
		{"ไป", "〜してしまう", "助動詞", lang.JA, true},
		{"ไป", "to go", "動詞", lang.EN, true},
		{"ไป", "to go", "助動詞", lang.EN, false},
		{"ไป", "가다", "助動詞", lang.KO, false},
		{"มา", "来る", "助動詞", lang.JA, true},
		{"ขึ้น", "上がる", "動詞", lang.JA, false},
		{"พวกนี้", "これらの", "限定詞", lang.JA, true},
		{"ขนม", "お菓子", "動詞", lang.JA, false},
		{"ใบ", "（バケツの）個数詞", "類別詞", lang.JA, true},
		{"ฉัน", "召し上がる", "動詞", lang.JA, true},
		{"ฉัน", "私", "名詞", lang.JA, false},
		{"ทัวร์", "ツアー", "名詞", lang.JA, true},
	}
	for _, c := range cases {
		if got := highConfidence(c.word, c.meaning, c.tag, c.l); got != c.want {
			t.Errorf("highConfidence(%q, %q, %q, %v) = %v, want %v", c.word, c.meaning, c.tag, c.l, got, c.want)
		}
	}
}

func TestApplyChanges(t *testing.T) {
	newPool := func() []sentence.Sentence {
		return []sentence.Sentence{{ThaiText: "อันนี้ดี", WordBreakdown: []sentence.Word{
			{Word: "อันนี้", GrammaticalRole: "限定詞"}, {Word: "ดี", GrammaticalRole: "形容詞"},
		}}}
	}
	ok := change{ThaiText: "อันนี้ดี", Index: 0, Word: "อันนี้", Old: "限定詞", New: "代名詞"}
	pool := newPool()
	if err := applyChanges(pool, []change{ok}); err != nil {
		t.Fatal(err)
	}
	if w := pool[0].WordBreakdown; w[0].GrammaticalRole != "代名詞" || w[1].GrammaticalRole != "形容詞" {
		t.Errorf("品詞 %q %q", w[0].GrammaticalRole, w[1].GrammaticalRole)
	}
	for name, edit := range map[string]func(*change){
		"プールに無い文":   func(c *change) { c.ThaiText = "ไม่มี" },
		"番号が範囲外":    func(c *change) { c.Index = 2 },
		"語が違う":      func(c *change) { c.Index = 1 },
		"今の品詞が違う":   func(c *change) { c.Old = "名詞" },
		"タガーに無いラベル": func(c *change) { c.New = "文末詞" },
	} {
		c := ok
		edit(&c)
		if err := applyChanges(newPool(), []change{c}); err == nil {
			t.Errorf("%s: エラーになるはず", name)
		}
	}
	if err := applyChanges(append(newPool(), newPool()...), []change{ok}); err == nil {
		t.Error("同じ文が複数: エラーになるはず")
	}
}
