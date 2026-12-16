package sentence

import (
	"context"
	"reflect"
	"testing"
	"time"

	"cloud.google.com/go/firestore"

	"github.com/mnbst/thai-memo/functions/go/internal/lang"
	"github.com/mnbst/thai-memo/functions/go/internal/uvm"
)

// unseenStub は帯の未出語 unseen と、出し直せる語 reusable を持つ選定。
type unseenStub struct {
	batchSelector
	unseen   []string
	reusable []string
	legacy   int
	wants    []int
}

func (s *unseenStub) SelectTargetWords(
	ctx context.Context, db *firestore.Client, fr uvm.FreqRank,
	uid string, params map[string]any, mv *int, count int, prem bool, est *int, tested int,
) ([]TargetWord, error) {
	s.legacy++
	return s.batchSelector.SelectTargetWords(ctx, db, fr, uid, params, mv, count, prem, est, tested)
}

func (s *unseenStub) SelectUnseenTargetWords(
	_ context.Context, _ *firestore.Client, _ uvm.FreqRank,
	_ string, _ map[string]any, _ *int, count int, _ bool, _ *int, _ int,
) ([]TargetWord, error) {
	if len(s.unseen) == 0 {
		return nil, ErrNoTargetWords
	}
	out := []TargetWord{}
	for _, w := range s.unseen[:min(count, len(s.unseen))] {
		out = append(out, TargetWord{Word: w})
	}
	return out, nil
}

func (s *unseenStub) PickReused(
	_ context.Context, _ *firestore.Client, _ uvm.FreqRank,
	_ ProduceRequest, count int, skip map[string]bool,
) ([]*Produced, error) {
	s.wants = append(s.wants, count)
	var out []*Produced
	for _, w := range s.reusable {
		if len(out) < count && !skip[w] {
			out = append(out, &Produced{
				Sentence: &Sentence{ThaiText: "old " + w}, TargetWords: []string{w}, FromCache: true,
			})
		}
	}
	return out, nil
}

func TestUnseenOnlyProduce(t *testing.T) {
	for _, c := range []struct {
		name             string
		unseen, reusable []string
		n                int
		fail             map[string]bool
		want             []string
		wantLegacy       int
		wantErr          bool
	}{
		{name: "未出3語なら3本で埋めない", unseen: []string{"a", "b", "c"}, reusable: []string{"x"}, n: 5, want: []string{"a", "b", "c"}},
		{name: "未出1語なら既出で2本", unseen: []string{"a"}, reusable: []string{"x", "y"}, n: 5, want: []string{"a", "x"}},
		{name: "未出なしなら既出2本", reusable: []string{"x", "y", "z"}, n: 5, want: []string{"x", "y"}},
		{name: "生成が全滅なら既出2本", unseen: []string{"a", "b"}, reusable: []string{"x", "y"}, n: 5, fail: map[string]bool{"a": true, "b": true}, want: []string{"x", "y"}},
		{name: "生成が全滅で既出なしならエラー", unseen: []string{"a"}, n: 5, fail: map[string]bool{"a": true}, wantErr: true},
		{name: "未出も既出もなければ従来の選び方", n: 2, want: []string{"w1", "w2"}, wantLegacy: 1},
		{name: "1本の要求は埋めない", unseen: []string{"a"}, reusable: []string{"x"}, n: 1, want: []string{"a"}},
	} {
		t.Run(c.name, func(t *testing.T) {
			sel := &unseenStub{unseen: c.unseen, reusable: c.reusable}
			p := &Producer{Selector: sel, Service: &batchService{fail: c.fail}}
			req := batchRequest(false, true, 1)
			req.UnseenOnly = true
			got, err := p.ProduceBatch(context.Background(), nil, nil, req, c.n)
			if c.wantErr {
				if err == nil {
					t.Fatal("エラーにならない")
				}
				return
			}
			if err != nil {
				t.Fatal(err)
			}
			w := words(got)
			if len(w) != len(c.want) {
				t.Fatalf("語 %v, want %v", w, c.want)
			}
			for i := range w {
				if w[i] != c.want[i] {
					t.Fatalf("語 %v, want %v", w, c.want)
				}
			}
			if sel.legacy != c.wantLegacy {
				t.Errorf("従来の選定 %d回, want %d", sel.legacy, c.wantLegacy)
			}
		})
	}
}

// 既定（旧クライアント）は未出語だけの選定を通らない。
func TestUnseenOnlyOffUsesLegacy(t *testing.T) {
	sel := &unseenStub{unseen: []string{"a"}}
	p := &Producer{Selector: sel, Service: &batchService{}}
	got, err := p.ProduceBatch(context.Background(), nil, nil, batchRequest(false, true, 1), 5)
	if err != nil || len(got) != 5 || sel.legacy != 1 {
		t.Fatalf("本数 %d legacy %d err %v", len(got), sel.legacy, err)
	}
}

func TestPickReusableDoc(t *testing.T) {
	good := map[string]any{
		"thai_text": "ไป", "japanese_translation": "行く", "lang": "ja", "viewed": true, "favorite": true,
		"word_breakdown": []any{map[string]any{"word": "ไป", "meaning": "行く", "notes": ""}},
	}
	for _, c := range []struct {
		name string
		doc  map[string]any
		want bool
	}{
		{"出せる", good, true},
		{"消した例文", merge(good, map[string]any{"deleted": true}), false},
		{"訳の言語が違う", merge(good, map[string]any{"lang": "en"}), false},
		{"単語分解なし", merge(good, map[string]any{"word_breakdown": []any{}}), false},
	} {
		got, _ := pickReusableDoc([]sentenceDoc{{ID: "a", Data: c.doc}}, lang.Lang("ja"),
			nil, func(int) int { return 0 }, time.Now())
		if (got != nil) != c.want {
			t.Errorf("%s: %v", c.name, got)
		}
		if got != nil && got.WordBreakdown[0].Meaning != "行く" {
			t.Errorf("%s: 語が読めていない %+v", c.name, got.WordBreakdown)
		}
	}
}

func merge(a, b map[string]any) map[string]any {
	out := map[string]any{}
	for k, v := range a {
		out[k] = v
	}
	for k, v := range b {
		out[k] = v
	}
	return out
}

func TestQuizSizeFor(t *testing.T) {
	interview := map[string]any{"level": "none"}
	newApp, oldApp := "1.4.29", "1.4.28"
	for _, c := range []struct {
		name string
		user map[string]any
		want int
	}{
		{"入門者は実際の本数に連動", map[string]any{"interview": interview, "estimated_vocab": int64(34), "app_version": newApp, LastSetSizeField: int64(2)}, 2},
		{"入門者でも本数の上限は超えない", map[string]any{"interview": interview, "estimated_vocab": int64(0), "app_version": newApp, LastSetSizeField: int64(5)}, 2},
		{"本数が5に戻ったら連動しない", map[string]any{"interview": interview, "estimated_vocab": int64(50), "app_version": newApp, LastSetSizeField: int64(2)}, 5},
		{"入門者以外は連動しない", map[string]any{"app_version": newApp, LastSetSizeField: int64(2)}, 5},
		{"最初の1セットは1問", map[string]any{"app_version": newApp, FirstSetSizeField: int64(1), "sentence_generated_count": int64(1), LastSetSizeField: int64(1)}, 1},
		{"最初のセット中に配信が届いても1問", map[string]any{"app_version": newApp, FirstSetSizeField: int64(1), "sentence_generated_count": int64(1), LastSetSizeField: int64(5)}, 1},
		{"2セット目からは従来どおり", map[string]any{"interview": interview, "estimated_vocab": int64(2), "app_version": newApp, FirstSetSizeField: int64(1), "sentence_generated_count": int64(3), LastSetSizeField: int64(2)}, 2},
		{"旧版は従来どおり", map[string]any{"interview": interview, "estimated_vocab": int64(34), "app_version": oldApp, LastSetSizeField: int64(2)}, 4},
	} {
		if got := QuizSizeFor(c.user); got != c.want {
			t.Errorf("%s: %d, want %d", c.name, got, c.want)
		}
	}
}

// 出し直す文と同じ本文の doc を置き換え対象にし、未読の配信・別の文・本人が消した文は残す。
func TestPickReusableDocReuse(t *testing.T) {
	now := time.Now()
	base := map[string]any{
		"thai_text": "ไป", "japanese_translation": "行く", "lang": "ja",
		"word_breakdown": []any{map[string]any{"word": "ไป", "meaning": "行く", "notes": ""}},
	}
	docs := []sentenceDoc{
		{ID: "picked", Data: base},
		{ID: "dupFavorite", Data: merge(base, map[string]any{"favorite": true, "viewed": true})},
		{ID: "dupReadDelivery", Data: merge(base, map[string]any{"daily": true, "viewed": true})},
		{ID: "dupUnreadDelivery", Data: merge(base, map[string]any{"daily": true, "viewed": false})},
		{ID: "otherText", Data: merge(base, map[string]any{"thai_text": "มา"})},
		{ID: "userDeleted", Data: merge(base, map[string]any{"deleted": true})},
		{ID: "retiredFresh", Data: merge(base, map[string]any{
			"deleted": true, "purged_at": now.Add(-RetiredSentenceRetention + time.Hour)})},
		{ID: "retiredExpired", Data: merge(base, map[string]any{
			"deleted": true, "purged_at": now.Add(-RetiredSentenceRetention)})},
	}
	got, reuse := pickReusableDoc(docs, lang.Lang("ja"), nil, func(int) int { return 0 }, now)
	if got == nil || got.ThaiText != "ไป" || got.ID != "" {
		t.Fatalf("選んだ文 %+v", got)
	}
	if want := []string{"picked", "dupFavorite", "dupReadDelivery"}; !reflect.DeepEqual(reuse.Replaces, want) {
		t.Errorf("Replaces %v, want %v", reuse.Replaces, want)
	}
	if want := []string{"retiredExpired"}; !reflect.DeepEqual(reuse.Expired, want) {
		t.Errorf("Expired %v, want %v", reuse.Expired, want)
	}
	if !reuse.Favorite {
		t.Error("お気に入りを引き継いでいない")
	}
}

// テーマ指定で既出例文が足りないときは、別テーマで埋めず従来の選び方で作る。
func TestUnseenOnlyTopicFillsByLegacy(t *testing.T) {
	sel := &unseenStub{unseen: []string{"a"}}
	p := &Producer{Selector: sel, Service: &batchService{}}
	req := batchRequest(false, true, 1)
	req.UnseenOnly = true
	req.Params = map[string]any{"topic": Topics[1]}
	got, err := p.ProduceBatch(context.Background(), nil, nil, req, 5)
	if err != nil {
		t.Fatal(err)
	}
	if w := words(got); !reflect.DeepEqual(w, []string{"a", "w1"}) || sel.legacy != 1 {
		t.Fatalf("語 %v legacy %d", w, sel.legacy)
	}
}

// テーマ指定の出し直しは、そのテーマ（訳文の言語のラベルでも）の例文だけ。
func TestPickReusableDocTopic(t *testing.T) {
	doc := func(id, topic string) sentenceDoc {
		return sentenceDoc{ID: id, Data: map[string]any{
			"thai_text": "ไป " + id, "japanese_translation": "行く", "lang": "ja",
			"word_breakdown": []any{map[string]any{"word": "ไป", "meaning": "行く", "notes": ""}},
			"context":        map[string]any{"topic": topic},
		}}
	}
	food := TopicLabel(Topics[1])
	docs := []sentenceDoc{doc("other", Topics[2]), doc("food", food), doc("none", "")}
	got, _ := pickReusableDoc(docs, lang.JA, reuseTopicSet(Topics[1]), func(int) int { return 0 }, time.Now())
	if got == nil || got.ThaiText != "ไป food" {
		t.Fatalf("got %v", got)
	}
	if got, _ := pickReusableDoc(docs[:1], lang.JA, reuseTopicSet(Topics[1]), nil, time.Now()); got != nil {
		t.Fatalf("別テーマを出した: %v", got.ThaiText)
	}
	for g := range TopicGroups {
		set := reuseTopicSet(g)
		if len(set) != len(TopicGroups[g]) {
			t.Errorf("%s: %v", g, set)
		}
	}
}
