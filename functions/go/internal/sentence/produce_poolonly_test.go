package sentence

import (
	"context"
	"slices"
	"testing"

	"cloud.google.com/go/firestore"

	"github.com/mnbst/thai-memo/functions/go/internal/uvm"
)

// queueSelector は先頭に pinned の語を置き、残りを w1, w2, ... で埋める。
type queueSelector struct {
	pinned []string
	issued int
	counts []int
}

func (s *queueSelector) SelectTargetWords(
	_ context.Context, _ *firestore.Client, _ uvm.FreqRank,
	_ string, _ map[string]any, _ *int, count int, _ bool, _ *int, _ int,
) ([]TargetWord, error) {
	s.counts = append(s.counts, count)
	out := make([]TargetWord, 0, count)
	for _, w := range s.pinned {
		if len(out) < count {
			out = append(out, TargetWord{Word: w, Topic: "topic1"})
		}
	}
	for len(out) < count {
		s.issued++
		out = append(out, TargetWord{Word: "w" + string(rune('0'+s.issued)), Topic: "topic1"})
	}
	return out, nil
}

// TestProduceBatchPoolOnlyNotGenerated は王室の語（在庫だけの語）が在庫切れのとき
// LLM に回さず、別の語を引き直してセットを埋めること。
func TestProduceBatchPoolOnlyNotGenerated(t *testing.T) {
	const royal = "เสด็จ"
	if !uvm.IsPoolOnlyTargetWord(royal) {
		t.Fatalf("%s が在庫だけの語に入っていない", royal)
	}
	sel := &queueSelector{pinned: []string{royal}}
	svc := &batchService{}
	p := &Producer{Selector: sel, Service: svc, Bank: &batchBank{hits: map[string]bool{}}}

	got, err := p.ProduceBatch(context.Background(), nil, nil, batchRequest(false, false, 1), 3)
	if err != nil {
		t.Fatalf("生成に失敗: %v", err)
	}
	if len(got) != 3 {
		t.Fatalf("本数 %d, want 3（外した語のぶんを引き直す）: %v", len(got), words(got))
	}
	if slices.Contains(words(got), royal) {
		t.Errorf("在庫切れの %s がセットに入った: %v", royal, words(got))
	}
	for _, c := range svc.calls {
		if c.targetWords[0] == royal {
			t.Errorf("%s を LLM で生成した", royal)
		}
	}
}

// TestProduceBatchPoolOnlyFromCache は在庫があれば王室の語も出すこと。
func TestProduceBatchPoolOnlyFromCache(t *testing.T) {
	const royal = "เสด็จ"
	sel := &queueSelector{pinned: []string{royal}}
	svc := &batchService{}
	p := &Producer{Selector: sel, Service: svc, Bank: &batchBank{hits: map[string]bool{royal: true}}}

	got, err := p.ProduceBatch(context.Background(), nil, nil, batchRequest(false, false, 1), 3)
	if err != nil {
		t.Fatalf("生成に失敗: %v", err)
	}
	if w := words(got); len(w) != 3 || !slices.Contains(w, royal) {
		t.Errorf("語 %v, want %s を含む3本", w, royal)
	}
	if len(sel.counts) != 1 {
		t.Errorf("選定 %v, want 1回（外した語が無ければ引き直さない）", sel.counts)
	}
}
