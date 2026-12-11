package sentence

import (
	"context"
	"errors"
	"math/rand"
	"testing"

	"cloud.google.com/go/firestore"

	"github.com/mnbst/thai-memo/functions/go/internal/uvm"
)

// fakeCandidates は語ごとに固定の候補を返す SceneMatcher / SceneCandidates。
type fakeCandidates map[string][]ScenePick

func (f fakeCandidates) PickScene(word string, _ []string, _ float64) (ScenePick, bool) {
	if c := f[word]; len(c) > 0 {
		return c[0], true
	}
	return ScenePick{}, false
}

func (f fakeCandidates) HasScene(word string, topics []string, z float64) bool {
	_, ok := f.PickScene(word, topics, z)
	return ok
}

func (f fakeCandidates) PickScenes(word string, _ []string, _ float64, n int) []ScenePick {
	c := f[word]
	return c[:min(n, len(c))]
}

func (f fakeCandidates) PickScenesExcept(word string, _ []string, _ float64, used map[string]bool, _, n int) []ScenePick {
	var out []ScenePick
	for _, p := range f[word] {
		if !used[p.Scene] && len(out) < n {
			out = append(out, p)
		}
	}
	return out
}

// UsesScene は会話か BL のときだけ場面を使う（媒体の例文がある形）。
func (f fakeCandidates) UsesScene(topic, medium string) bool {
	return medium == Media[0].Name || topic == Topics[15]
}

func (f fakeCandidates) PickSceneExcept(word string, topics []string, z float64, used map[string]bool, unknown int) (ScenePick, bool) {
	if c := f.PickScenesExcept(word, topics, z, used, unknown, 1); len(c) > 0 {
		return c[0], true
	}
	return ScenePick{}, false
}

// fakeFitter はショット ID ごとの点を返す。err があれば常に失敗する。
type fakeFitter struct {
	scores map[string]float64
	err    error
	calls  *int
}

func (f fakeFitter) SceneFit(_ context.Context, _ string, picks []ScenePick) ([]float64, error) {
	if f.calls != nil {
		*f.calls++
	}
	if f.err != nil {
		return nil, f.err
	}
	out := make([]float64, len(picks))
	for i, p := range picks {
		out[i] = f.scores[p.ShotID]
	}
	return out, nil
}

var fitCands = fakeCandidates{
	"แว่น": {
		{Topic: Topics[5], Scene: "スマホ用品を探す", ShotID: "shop_389"},
		{Topic: Topics[5], Scene: "品物を選ぶ", ShotID: "shop_260"},
		{Topic: Topics[5], Scene: "店員に相談する", ShotID: "shop_391"},
	},
	"บุก": {{Topic: Topics[15], Scene: "市場からの帰りが遅いと叱る", ShotID: "ob_39"}},
}

// 点のいちばん高い候補を使い、全部が SceneFitMin 未満ならショットを付けない。
// 採点に失敗したら1つ目の候補（従来の選び方）に戻す。
func TestAssignScenesFit(t *testing.T) {
	s := &TargetWordSelector{Scenes: fitCands, Fit: fakeFitter{scores: map[string]float64{
		"shop_389": 0.06, "shop_260": 0.91, "shop_391": 0.40, "ob_39": 0.07,
	}}}
	got := s.assignScenes(context.Background(), []string{"แว่น", "บุก", "ไม่มี"}, TopicChoice{Topic: Topics[5]}, Media[0].Name)
	s.ScoreScenes(context.Background(), got)
	if got[0].ShotID != "shop_260" {
		t.Errorf("แว่น: 点の高い shop_260 のはず: %+v", got[0])
	}
	if got[1].ShotID != "" {
		t.Errorf("บุก: 全部 %.1f 未満ならショットなし: %+v", SceneFitMin, got[1])
	}
	if got[2].ShotID != "" || got[2].Topic != Topics[5] {
		t.Errorf("候補の無い語は指定テーマのままショットなし: %+v", got[2])
	}

	s.Fit = fakeFitter{err: errors.New("down")}
	got = s.assignScenes(context.Background(), []string{"แว่น"}, TopicChoice{Topic: Topics[5]}, Media[0].Name)
	s.ScoreScenes(context.Background(), got)
	if got[0].ShotID != "shop_389" {
		t.Errorf("採点に失敗したら1つ目の候補: %+v", got[0])
	}
}

// 作り直しも同じ選び方。使った場面は候補から外れ、合う場面が残らなければ作り直さない。
func TestFreshSceneTargetFit(t *testing.T) {
	// 媒体は抽選で決まり、会話以外が当たると場面を使わない。乱数を 0 に固定して会話を引かせる。
	s := &TargetWordSelector{Rand: rand.New(zeroSource{}), Scenes: fitCands, Fit: fakeFitter{scores: map[string]float64{
		"shop_389": 0.06, "shop_260": 0.91, "shop_391": 0.40,
	}}}
	tw, ok := s.FreshSceneTarget("แว่น", Topics[5], map[string]bool{"品物を選ぶ": true}, 0)
	if !ok || tw.ShotID != "shop_391" {
		t.Errorf("使っていない場面で点の高い shop_391 のはず: %+v %v", tw, ok)
	}
	if _, ok := s.FreshSceneTarget("แว่น", Topics[5], map[string]bool{"品物を選ぶ": true, "店員に相談する": true}, 0); ok {
		t.Error("残る場面が SceneFitMin 未満なら作り直さない")
	}
}

// 場面を使わない媒体（媒体の例文がある）の回は採点せず、ショットも付けない。
// 決めた媒体は TargetWord に残し、生成でも同じ媒体を使う。BL は会話に固定なので採点する。
func TestAssignScenesFitSkipsWrittenMedium(t *testing.T) {
	calls := 0
	s := &TargetWordSelector{Scenes: fitCands, Fit: fakeFitter{calls: &calls, scores: map[string]float64{
		"shop_260": 0.91, "ob_39": 0.9,
	}}}
	written := Media[1].Name
	got := s.assignScenes(context.Background(), []string{"แว่น"}, TopicChoice{Topic: Topics[5]}, written)
	s.ScoreScenes(context.Background(), got)
	if calls != 0 || got[0].ShotID != "" || got[0].Medium != written {
		t.Errorf("媒体の例文の回は採点しない: calls=%d %+v", calls, got[0])
	}
	got = s.assignScenes(context.Background(), []string{"บุก"}, TopicChoice{Topic: Topics[15]}, written)
	s.ScoreScenes(context.Background(), got)
	if calls != 1 || got[0].ShotID != "ob_39" {
		t.Errorf("BL は採点する: calls=%d %+v", calls, got[0])
	}
	got = s.assignScenes(context.Background(), []string{"แว่น"}, TopicChoice{Topic: Topics[5]}, "")
	if got[0].Medium == "" {
		t.Errorf("媒体を決めて残す: %+v", got[0])
	}
}

// zeroSource は常に 0 を返す乱数源。drawMedium が先頭の媒体（対面の会話）を引く。
type zeroSource struct{}

func (zeroSource) Int63() int64 { return 0 }
func (zeroSource) Seed(int64)   {}

// scoringSelector は batchSelector の語に採点前の候補を付け、ScoreScenes に来た語を記録する。
type scoringSelector struct {
	batchSelector
	scored []string
}

func (s *scoringSelector) SelectTargetWords(
	ctx context.Context, db *firestore.Client, fr uvm.FreqRank,
	uid string, params map[string]any, maxVocab *int, count int, premium bool, vocab *int, tested int,
) ([]TargetWord, error) {
	out, err := s.batchSelector.SelectTargetWords(ctx, db, fr, uid, params, maxVocab, count, premium, vocab, tested)
	for i := range out {
		out[i].Matched = true
		out[i].sceneCands = []ScenePick{{Topic: out[i].Topic, ShotID: "shot_" + out[i].Word}}
	}
	return out, err
}

func (s *scoringSelector) ScoreScenes(_ context.Context, tws []TargetWord) {
	for i := range tws {
		s.scored = append(s.scored, tws[i].Word)
		tws[i].ShotID = tws[i].sceneCands[0].ShotID
	}
}

// 在庫から出した語は場面を採点しない。LLM で作る語だけ採点し、決めたショットで作る。
func TestProduceScoresScenesOnlyForLLM(t *testing.T) {
	sel := &scoringSelector{}
	svc := &batchService{}
	p := &Producer{Selector: sel, Service: svc, Corpus: &batchBank{hits: map[string]bool{"w1": true, "w2": true}}}

	got, err := p.ProduceBatch(context.Background(), nil, nil, batchRequest(false, true, 1), 3)
	if err != nil || len(got) != 3 {
		t.Fatalf("got %d err %v", len(got), err)
	}
	if len(sel.scored) != 1 || sel.scored[0] != "w3" {
		t.Errorf("採点した語 %v, want [w3]", sel.scored)
	}
}
