package poolreview

import (
	"testing"
	"time"

	"github.com/mnbst/thai-memo/functions/go/internal/sentence"
)

func TestPatchRecords(t *testing.T) {
	s := func(text string) sentence.Sentence { return sentence.Sentence{ThaiText: text, KeyWord: "w"} }
	pool := []sentence.Sentence{s("a"), s("b"), s("c")}
	got := PatchRecords(pool, PoolEdit{
		Replace: map[string]sentence.Sentence{"a": s("a2"), "none": s("x")},
		Remove:  map[string]bool{"b": true, "gone": true},
	}, []sentence.Sentence{s("c"), s("d")})

	want := []struct{ orig, fixed, status string }{
		{"a", "a2", StatusApproved},
		{"b", "", StatusRejected},
		{"d", "", StatusApproved},
	}
	if len(got) != len(want) {
		t.Fatalf("記録 %d件, want %d: %+v", len(got), len(want), got)
	}
	for i, w := range want {
		fixed := ""
		if got[i].Fixed != nil {
			fixed = got[i].Fixed.ThaiText
		}
		if got[i].Orig.ThaiText != w.orig || fixed != w.fixed || got[i].Status != w.status {
			t.Errorf("%d: %+v, want %+v", i, got[i], w)
		}
	}
	// 書いた記録から、出し直しが直した本文を引ける。
	doc, err := got[0].result(time.Now())
	if err != nil {
		t.Fatal(err)
	}
	if text := fixedText(doc); text != "a2" {
		t.Errorf("直した本文 %q, want a2", text)
	}
}
