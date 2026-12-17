package sentence

import (
	"context"
	"errors"
	"reflect"
	"testing"
	"time"

	"cloud.google.com/go/firestore"

	"github.com/mnbst/thai-memo/functions/go/internal/lang"
)

type fixStub struct {
	fixed map[string]string
	err   error
	calls int
}

func (f *fixStub) FixedText(_ context.Context, _ *firestore.Client, _ lang.Lang, text string) (string, error) {
	f.calls++
	return f.fixed[text], f.err
}

func TestLatestPooled(t *testing.T) {
	topic := Topics[1]
	old := &Sentence{ThaiText: "old", Scene: "場面", ShotID: "s1", Context: map[string]any{"topic": topic}}
	inPool := func(text, topic string) *CorpusBank {
		s := corpusSentence("w", topic, text)
		s.JapaneseTranslation = "直した訳"
		return corpusBankStub(s)
	}
	fixes := map[string]string{"old": "new"}
	for _, c := range []struct {
		name      string
		bank      *CorpusBank
		fix       *fixStub
		want      string
		wantCalls int
	}{
		{"同じ本文はプールの版", inPool("old", topic), &fixStub{fixed: fixes}, "old", 0},
		{"直した本文", inPool("new", topic), &fixStub{fixed: fixes}, "new", 1},
		{"直した文がプールに無い", inPool("other", topic), &fixStub{fixed: fixes}, "", 2},
		{"2回直した文", inPool("new2", topic), &fixStub{fixed: map[string]string{"old": "new", "new": "new2"}}, "new2", 2},
		{"記録が輪", inPool("other", topic), &fixStub{fixed: map[string]string{"old": "new", "new": "old"}}, "", maxFixHops},
		{"記録が無ければ同じ語・テーマでも替えない", inPool("new", topic), &fixStub{}, "", 1},
		{"テーマが違えば替えない", inPool("new", Topics[2]), &fixStub{fixed: fixes}, "", 1},
		{"記録を読めない", inPool("new", topic), &fixStub{fixed: fixes, err: errors.New("x")}, "", 1},
	} {
		p := &Producer{Corpus: c.bank, Fixes: c.fix}
		got := p.latestPooled(context.Background(), nil, lang.JA, "w", old)
		if c.fix.calls != c.wantCalls {
			t.Errorf("%s: 記録の読み取り %d回, want %d", c.name, c.fix.calls, c.wantCalls)
		}
		if c.want == "" {
			if got != nil {
				t.Errorf("%s: 差し替えた %+v", c.name, got)
			}
			continue
		}
		if got == nil || got.ThaiText != c.want || got.JapaneseTranslation != "直した訳" {
			t.Errorf("%s: %+v", c.name, got)
			continue
		}
		if got.ShotID != "s1" || got.Scene != "場面" {
			t.Errorf("%s: 場面が落ちた %+v", c.name, got)
		}
	}
	// 在庫を引けない構成では何もしない。
	if got := (&Producer{}).latestPooled(context.Background(), nil, lang.JA, "w", old); got != nil {
		t.Errorf("在庫なし: %+v", got)
	}
}

// 直した文を別の doc で受け取っていれば、それも置き換え、回数とお気に入りを引き継ぐ。
func TestAddReplacedFixedText(t *testing.T) {
	base := map[string]any{
		"thai_text": "old", "japanese_translation": "訳", "lang": "ja",
		"word_breakdown": []any{map[string]any{"word": "w", "meaning": "訳", "notes": ""}},
	}
	docs := []sentenceDoc{
		{ID: "old", Data: base},
		{ID: "new", Data: merge(base, map[string]any{
			"thai_text": "new", "favorite": true, AppearanceCountField: int64(2)})},
		{ID: "newUnread", Data: merge(base, map[string]any{
			"thai_text": "new", "daily": true, "viewed": false})},
	}
	_, reuse := pickReusableDoc(docs, lang.JA, nil, func(int) int { return 0 }, time.Now())
	reuse.addReplaced(docs, "new")
	if want := []string{"old", "new"}; !reflect.DeepEqual(reuse.Replaces, want) {
		t.Errorf("Replaces %v, want %v", reuse.Replaces, want)
	}
	if reuse.Appearances != 2 || !reuse.Favorite {
		t.Errorf("引き継ぎ %+v", reuse)
	}
}
