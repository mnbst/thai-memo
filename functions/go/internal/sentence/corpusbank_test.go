package sentence

import (
	"context"
	"math/rand"
	"testing"

	"github.com/mnbst/thai-memo/functions/go/internal/lang"
)

// TestProducePremiumUsesCorpus は premium が静的コーパスを先に引くこと。
//
// free 例文バンク（Bank）は引かない。出どころはティアで分かれていて、
// free 側の挙動は従来のまま（handlers_golden.json がそれを押さえている）。
func TestProducePremiumUsesCorpus(t *testing.T) {
	corpus := &stubBank{hits: []bool{true}}
	free := &stubBank{hits: []bool{true}}
	svc := &stubService{}
	p := &Producer{Selector: &stubSelector{}, Bank: free, Corpus: corpus, Service: svc}

	got, err := p.Produce(context.Background(), nil, nil, ProduceRequest{
		UID:            "uid",
		Params:         map[string]any{"topic": "指定"},
		UsePremiumSpec: true,
		EstimatedVocab: 42,
		SelectRetry:    1,
		Lang:           lang.JA,
	})
	if err != nil {
		t.Fatal(err)
	}
	if len(corpus.calls) != 1 {
		t.Fatalf("コーパス参照の回数 %d, want 1", len(corpus.calls))
	}
	if len(free.calls) != 0 {
		t.Errorf("premium なのに free 例文バンクを %d 回引いている", len(free.calls))
	}
	if len(svc.calls) != 0 {
		t.Errorf("コーパスに当たったのに LLM を %d 回呼んでいる", len(svc.calls))
	}
	if !got.FromCache {
		t.Error("FromCache が false")
	}
	if got.Sentence.GenerationTier != "premium" {
		t.Errorf("generation_tier = %q, want premium", got.Sentence.GenerationTier)
	}
}

// TestProducePremiumCorpusMissFallsBackToLLM はコーパスに無い語だけ LLM へ
// 落ちること。コーパスのランク上限より先へ進んだ人がここを通る。
func TestProducePremiumCorpusMissFallsBackToLLM(t *testing.T) {
	corpus := &stubBank{hits: []bool{false}}
	svc := &stubService{}
	p := &Producer{Selector: &stubSelector{}, Corpus: corpus, Service: svc}

	got, err := p.Produce(context.Background(), nil, nil, ProduceRequest{
		UID:            "uid",
		Params:         map[string]any{"topic": "指定"},
		UsePremiumSpec: true,
		EstimatedVocab: 42,
		SelectRetry:    1,
		Lang:           lang.JA,
	})
	if err != nil {
		t.Fatal(err)
	}
	if len(svc.calls) != 1 {
		t.Fatalf("LLM 生成の回数 %d, want 1", len(svc.calls))
	}
	if got.FromCache {
		t.Error("FromCache が true")
	}
}

func corpusBankStub(sentences ...Sentence) *CorpusBank {
	index := map[string][]Sentence{}
	for _, s := range sentences {
		index[s.KeyWord] = append(index[s.KeyWord], s)
	}
	return &CorpusBank{
		Rand:  rand.New(rand.NewSource(1)),
		index: map[lang.Lang]map[string][]Sentence{lang.JA: index},
	}
}

func corpusSentence(keyWord, topic, text string) Sentence {
	return Sentence{
		ThaiText:      text,
		KeyWord:       keyWord,
		WordBreakdown: []Word{{Word: keyWord, Meaning: "意味"}},
		Context:       map[string]any{"topic": topic},
	}
}

func TestCorpusBankPickPrefersTopic(t *testing.T) {
	bank := corpusBankStub(
		corpusSentence("ฉัน", "食べ物", "a"),
		corpusSentence("ฉัน", "旅行", "b"),
	)
	got, err := bank.Pick(context.Background(), "ฉัน", lang.JA, "旅行", false)
	if err != nil {
		t.Fatal(err)
	}
	if got.ThaiText != "b" {
		t.Errorf("thai_text = %q, want b", got.ThaiText)
	}
}

// 指定されたテーマの在庫が無いときは、別テーマの文で埋めずに nil を返す
// （LLM がそのテーマで作る）。
func TestCorpusBankPickReturnsNilWhenTopicMissing(t *testing.T) {
	bank := corpusBankStub(corpusSentence("ฉัน", "食べ物", "a"))
	got, err := bank.Pick(context.Background(), "ฉัน", lang.JA, "宗教・信仰", true)
	if err != nil {
		t.Fatal(err)
	}
	if got != nil {
		t.Fatalf("テーマ違いの文を返さないこと: %+v", got)
	}
}

// おまかせで選ばれたテーマの在庫が無いときは、別テーマの在庫から返す。
func TestCorpusBankPickFallsBackWhenTopicNotStrict(t *testing.T) {
	bank := corpusBankStub(corpusSentence("ฉัน", "食べ物", "a"))
	got, err := bank.Pick(context.Background(), "ฉัน", lang.JA, "宗教・信仰", false)
	if err != nil {
		t.Fatal(err)
	}
	if got == nil || got.ThaiText != "a" {
		t.Fatalf("おまかせでは在庫を返すこと: %+v", got)
	}
}

// テーマ未指定のときは在庫から選ぶ（テーマで絞らない）。
func TestCorpusBankPickWithoutTopicUsesStock(t *testing.T) {
	bank := corpusBankStub(corpusSentence("ฉัน", "食べ物", "a"))
	got, err := bank.Pick(context.Background(), "ฉัน", lang.JA, "", false)
	if err != nil {
		t.Fatal(err)
	}
	if got == nil || got.ThaiText != "a" {
		t.Fatalf("テーマ未指定では在庫を返すこと: %+v", got)
	}
}

func TestCorpusBankPickUnknownWordReturnsNil(t *testing.T) {
	bank := corpusBankStub(corpusSentence("ฉัน", "食べ物", "a"))
	got, err := bank.Pick(context.Background(), "ไม่มี", lang.JA, "", false)
	if err != nil {
		t.Fatal(err)
	}
	if got != nil {
		t.Errorf("コーパスに無い語は nil を返すこと: %+v", got)
	}
}

// 返した文への変更がバンクへ伝播しないこと（generation_tier を足すのは
// 呼び出し側で、バンクはインスタンスの寿命ぶん使い回される）。
func TestCorpusBankPickDoesNotShareState(t *testing.T) {
	bank := corpusBankStub(corpusSentence("ฉัน", "食べ物", "a"))
	first, err := bank.Pick(context.Background(), "ฉัน", lang.JA, "", false)
	if err != nil {
		t.Fatal(err)
	}
	first.GenerationTier = "premium"
	first.WordBreakdown[0].Meaning = "書き換え"

	second, err := bank.Pick(context.Background(), "ฉัน", lang.JA, "", false)
	if err != nil {
		t.Fatal(err)
	}
	if second.GenerationTier != "" {
		t.Errorf("generation_tier が残っている: %q", second.GenerationTier)
	}
	if second.WordBreakdown[0].Meaning != "意味" {
		t.Errorf("word_breakdown が書き換わっている: %q", second.WordBreakdown[0].Meaning)
	}
}

// TestProduceFreeUsesCorpus は free も Bank ではなくコーパスを引くこと。
func TestProduceFreeUsesCorpus(t *testing.T) {
	corpus := corpusBankStub(corpusSentence("w1", "旅行", "pool"))
	free := &stubBank{hits: []bool{true}}
	p := &Producer{Selector: &stubSelector{}, Bank: free, Corpus: corpus, Service: &stubService{}}

	got, err := p.Produce(context.Background(), nil, nil, ProduceRequest{
		UID:            "uid",
		Params:         map[string]any{},
		EstimatedVocab: 42,
		SelectRetry:    1,
		Lang:           lang.JA,
	})
	if err != nil {
		t.Fatal(err)
	}
	if len(free.calls) != 0 {
		t.Errorf("free 例文バンクを %d 回引いている", len(free.calls))
	}
	if got == nil || got.Sentence.ThaiText != "pool" || got.Sentence.GenerationTier != "free" {
		t.Errorf("got = %+v", got)
	}
}

// TestCorpusBankPickUnseen は用途のテーマの未出を先に、無ければ別テーマの未出を返すこと。
func TestCorpusBankPickUnseen(t *testing.T) {
	bank := corpusBankStub(
		corpusSentence("ฉัน", "天気", "sky"),
		corpusSentence("ฉัน", "旅行", "trip1"),
		corpusSentence("ฉัน", "交通", "bus"),
	)
	ctx := context.Background()
	pref := map[string]bool{"旅行": true, "交通": true}
	pick := func(seen map[string]bool) string {
		t.Helper()
		got, _, err := bank.PickUnseen(ctx, "ฉัน", lang.JA, seen, pref)
		if err != nil {
			t.Fatal(err)
		}
		if got == nil {
			return ""
		}
		return got.ThaiText
	}
	for range 20 {
		if got := pick(nil); got != "trip1" && got != "bus" {
			t.Fatalf("用途のテーマがあるのに %q", got)
		}
	}
	if got := pick(map[string]bool{"trip1": true}); got != "bus" {
		t.Errorf("既出を避けて = %q, want bus", got)
	}
	if got := pick(map[string]bool{"trip1": true, "bus": true}); got != "sky" {
		t.Errorf("用途を出し切ったら = %q, want sky", got)
	}
	if got := pick(map[string]bool{"trip1": true, "bus": true, "sky": true}); got != "" {
		t.Errorf("全部既出なのに %q", got)
	}
}

// 確認クイズを作れない文（key_word が複合語の一部にしか無い）だけを索引から外す。
// ๆ の揺れの文は残す。
func TestAddToIndexSkipsUnblankable(t *testing.T) {
	words := func(ws ...string) []Word {
		out := make([]Word, len(ws))
		for i, w := range ws {
			out[i] = Word{Word: w}
		}
		return out
	}
	index := map[string][]Sentence{}
	skipped := addToIndex(index, []Sentence{
		{ThaiText: "ที่นี่มีคนพูดคุยกันเยอะ", KeyWord: "พูด",
			WordBreakdown: words("ที่นี่", "มี", "คน", "พูดคุย", "กัน", "เยอะ")},
		{ThaiText: "เมื่อกี้พูดว่าไงครับ", KeyWord: "พูด",
			WordBreakdown: words("เมื่อกี้", "พูด", "ว่า", "ไง", "ครับ")},
		{ThaiText: "ท้องฟ้าค่อยๆมืดลง", KeyWord: "ค่อย",
			WordBreakdown: words("ท้องฟ้า", "ค่อยๆ", "มืด", "ลง")},
	})
	if skipped != 1 {
		t.Fatalf("skipped = %d, want 1", skipped)
	}
	if got := index["พูด"]; len(got) != 1 || got[0].ThaiText != "เมื่อกี้พูดว่าไงครับ" {
		t.Fatalf("index[พูด] = %+v", got)
	}
	if len(index["ค่อย"]) != 1 {
		t.Fatalf("ๆ の揺れの文が外れた: %+v", index["ค่อย"])
	}
}
