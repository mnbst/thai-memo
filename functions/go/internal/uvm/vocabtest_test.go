package uvm

import (
	"fmt"
	"math/rand"
	"testing"
)

// runTest は開始段から NextStage を回し、正答数を answers で与えて履歴を作る。
// answers は出題順の正答数。足りなくなったら 0 とみなす。
func runTest(start int, answers []int) []StageResult {
	var history []StageResult
	stage := start
	for i := 0; ; i++ {
		correct := 0
		if i < len(answers) {
			correct = answers[i]
		}
		history = append(history, StageResult{Stage: stage, Correct: correct})
		next, done := NextStage(history)
		if done {
			return history
		}
		stage = next
	}
}

// 初心者は 1 段目で落ちて 1 段ぶんで終わる（テストを入れる目的そのもの）。
func TestNextStageBeginnerStopsAfterOneStage(t *testing.T) {
	history := runTest(0, []int{0})
	if len(history) != 1 {
		t.Fatalf("段数 = %d, want 1 (履歴=%v)", len(history), history)
	}
	if items := len(history) * TestItemsPerStage; items != TestItemsPerStage {
		t.Errorf("出題数 = %d, want %d", items, TestItemsPerStage)
	}
}

func TestNextStageClimbsToCeiling(t *testing.T) {
	history := runTest(0, fill(len(TestStages), TestItemsPerStage))
	if len(history) != len(TestStages) {
		t.Fatalf("段数 = %d, want %d", len(history), len(TestStages))
	}
	last := history[len(history)-1]
	if last.Stage != len(TestStages)-1 {
		t.Errorf("最終段 = %d, want %d", last.Stage, len(TestStages)-1)
	}
}

// 落ちたらそこで終わる。下へ戻る経路は無い（開始段が常に 0 なので不要）。
func TestNextStageStopsOnFailure(t *testing.T) {
	history := runTest(0, []int{TestItemsPerStage, 0})
	if len(history) != 2 {
		t.Fatalf("履歴 = %v, want 2 段", history)
	}
	if history[1].Stage != 1 {
		t.Errorf("2 段目 = %d, want 1", history[1].Stage)
	}
	if _, done := NextStage(history); !done {
		t.Error("不通過なのに続行になった")
	}
}

func TestScoreVocab(t *testing.T) {
	cases := []struct {
		name    string
		history []StageResult
		want    int
	}{
		// 期待値は内挿の結果そのもの（ScoreBias は 0）。出題は 1 段 6 問、
		// 通過は 5 問（TestItemsPerStage / TestPassThreshold）。
		//
		// 1 段目 [1,50] で 0/6 → 推測補正後 0 → 下限に張り付く
		{"完全初心者", []StageResult{{0, 0}}, 0},
		// 1 段目 3/6 → c=(0.5-0.35)/0.65=0.2308 → 0 + round(50*0.2308)=12
		{"1段目で半分", []StageResult{{0, 3}}, 12},
		// 1 段目通過、2 段目 [51,150] で 1/6 → c=0 → 50（1 段目の上限）
		{"1段目のみ通過", []StageResult{{0, 6}, {1, 1}}, 50},
		// 3 段目 [151,300] で 3/6 → 150 + round(150*0.2308)=185
		{"3段目で半分", []StageResult{{0, 6}, {1, 6}, {2, 3}}, 185},
		// 全段通過 → 最上段の上限
		{"天井", allPassed(), 3000},
		// 1 段落としても通過（6 問中 5 問）
		{"1問落として通過", []StageResult{{0, 5}, {1, 1}}, 50},
		{"下降して通過", []StageResult{{2, 1}, {1, 6}}, 150},
	}
	for _, c := range cases {
		if got := ScoreVocab(c.history); got != c.want {
			t.Errorf("%s: ScoreVocab(%v) = %d, want %d", c.name, c.history, got, c.want)
		}
	}
}

// スコアは段を上がるほど単調に増える（下がる帯があるとレベルが逆転する）。
func TestScoreVocabMonotonic(t *testing.T) {
	prev := -1
	for stage := range TestStages {
		history := runTest(0, append(fill(stage, TestItemsPerStage), 0))
		got := ScoreVocab(history)
		if got < prev {
			t.Errorf("段 %d で %d に下がった（前段 %d）", stage, got, prev)
		}
		prev = got
	}
}

// allPassed は全段を通過した履歴。
func allPassed() []StageResult {
	out := make([]StageResult, 0, len(TestStages))
	for i := range TestStages {
		out = append(out, StageResult{i, TestItemsPerStage})
	}
	return out
}

func fill(n, v int) []int {
	out := make([]int, n)
	for i := range out {
		out[i] = v
	}
	return out
}

func testItems(n int) []TestItem {
	out := make([]TestItem, 0, n)
	for i := 1; i <= n; i++ {
		out = append(out, TestItem{
			Word:  fmt.Sprintf("คำ%d", i),
			Rank:  i,
			Gloss: fmt.Sprintf("訳%d", i),
		})
	}
	return out
}

func TestBuildStageQuestions(t *testing.T) {
	items := testItems(3000)
	rnd := rand.New(rand.NewSource(1))
	qs := BuildStageQuestions(items, TestStages[2], TestItemsPerStage, rnd)

	if len(qs) != TestItemsPerStage {
		t.Fatalf("問題数 = %d, want %d", len(qs), TestItemsPerStage)
	}
	seen := map[string]bool{}
	for _, q := range qs {
		if len(q.Choices) != 4 {
			t.Errorf("%s の選択肢 = %d, want 4", q.Word, len(q.Choices))
		}
		if q.AnswerIndex < 0 || q.AnswerIndex >= len(q.Choices) {
			t.Errorf("%s の正解位置 = %d", q.Word, q.AnswerIndex)
		}
		if seen[q.Word] {
			t.Errorf("%s が重複した", q.Word)
		}
		seen[q.Word] = true

		dup := map[string]bool{}
		for _, c := range q.Choices {
			if dup[c] {
				t.Errorf("%s の選択肢が重複した: %v", q.Word, q.Choices)
			}
			dup[c] = true
		}
	}
}

// 正解の位置が偏ると、位置だけで当てられる。
func TestBuildStageQuestionsAnswerPositionSpread(t *testing.T) {
	items := testItems(3000)
	counts := map[int]int{}
	for seed := range 100 {
		rnd := rand.New(rand.NewSource(int64(seed)))
		for _, q := range BuildStageQuestions(items, TestStages[0], TestItemsPerStage, rnd) {
			counts[q.AnswerIndex]++
		}
	}
	for i := range 4 {
		if counts[i] == 0 {
			t.Errorf("正解が位置 %d に一度も来なかった: %v", i, counts)
		}
	}
}

// 訳が重複した語が混ざっても、n 問そろえて返す。
//
// 先頭 n 語だけを見ていた頃は、重複を 1 つ引いた段が 3 問になり、
// buildVocabTestStage がテスト全体を Internal で落としていた。
func TestBuildStageQuestionsFillsAroundDuplicateGlosses(t *testing.T) {
	stage := TestStage{Low: 1, High: 20}
	var items []TestItem
	for r := 1; r <= 20; r++ {
		gloss := fmt.Sprintf("g%02d", r)
		if r%2 == 0 {
			gloss = "かぶった訳" // 半分を潰す。残り 10 語で 4 問は組める
		}
		items = append(items, TestItem{
			Word: fmt.Sprintf("w%02d", r), Rank: r, Gloss: gloss,
		})
	}

	for seed := int64(0); seed < 50; seed++ {
		qs := BuildStageQuestions(items, stage, TestItemsPerStage,
			rand.New(rand.NewSource(seed)))
		if len(qs) != TestItemsPerStage {
			t.Fatalf("seed=%d: 出題数 = %d, want %d", seed, len(qs), TestItemsPerStage)
		}
		seen := map[string]bool{}
		for _, q := range qs {
			if seen[q.Word] {
				t.Fatalf("seed=%d: %s が重複して出た", seed, q.Word)
			}
			seen[q.Word] = true
			if len(q.Choices) != 4 {
				t.Fatalf("seed=%d: %s の選択肢が %d 個", seed, q.Word, len(q.Choices))
			}
		}
	}
}

// 出題語は必ずその段のランク帯に入る（帯がずれると測定値がずれる）。
func TestBuildStageQuestionsStaysInBand(t *testing.T) {
	items := testItems(3000)
	rankOf := map[string]int{}
	for _, it := range items {
		rankOf[it.Word] = it.Rank
	}
	for si, stage := range TestStages {
		rnd := rand.New(rand.NewSource(int64(si)))
		for _, q := range BuildStageQuestions(items, stage, TestItemsPerStage, rnd) {
			if r := rankOf[q.Word]; r < stage.Low || r > stage.High {
				t.Errorf("段 %d: %s の rank=%d が帯 [%d,%d] の外",
					si, q.Word, r, stage.Low, stage.High)
			}
		}
	}
}

// runLadder は正答数の並びを与えて V2 の段を進め、出した段の履歴を返す。
// 並びが尽きたら残りは 6 問正解で埋める。
func runLadder(l TestLadder, corrects ...int) []StageResult {
	var history []StageResult
	stage, done := 0, false
	for i := 0; !done; i++ {
		c := TestItemsPerStage
		if i < len(corrects) {
			c = corrects[i]
		}
		history = append(history, StageResult{Stage: stage, Correct: c})
		stage, done = l.Next(history)
	}
	return history
}

func stagesOf(history []StageResult) []int {
	out := make([]int, 0, len(history))
	for _, r := range history {
		out = append(out, r.Stage)
	}
	return out
}

func TestLadderV2Next(t *testing.T) {
	cases := []struct {
		name     string
		corrects []int
		want     []int
	}{
		{"1段目で落ちる", []int{4}, []int{0}},
		{"5問で1段飛ばし→落ちて戻りも落ちる", []int{5, 4, 4}, []int{0, 2, 1}},
		{"5問で1段飛ばし→落ちて戻りは通る", []int{5, 4, 5}, []int{0, 2, 1}},
		{"全問で2段飛ばし→落ちて下の戻りで落ちる", []int{6, 3, 4}, []int{0, 3, 1}},
		{"全問で2段飛ばし→落ちて戻りを両方通る", []int{6, 3, 5, 5}, []int{0, 3, 1, 2}},
		{"戻りの下は通り上で落ちる", []int{6, 3, 5, 2}, []int{0, 3, 1, 2}},
		{"飛んだ先を5問で通れば1段飛ばし→落ちて戻る", []int{6, 5, 4, 4}, []int{0, 3, 5, 4}},
		// 12 段目（添字）で全問 → 飛ぶと 15 を越えるので 1 段だけ飛ばす。
		{"最上段の手前は飛び過ぎない", []int{6, 6, 6, 6, 6}, []int{0, 3, 6, 9, 12, 14}},
	}
	for _, c := range cases {
		got := stagesOf(runLadder(TestLadderV2, c.corrects...))
		if fmt.Sprint(got) != fmt.Sprint(c.want) {
			t.Errorf("%s: 段 = %v, want %v", c.name, got, c.want)
		}
	}
}

func TestLadderV2Score(t *testing.T) {
	// 0 を全問 → 3 段目（301-450）で 3/6 → 戻り 1,2 を通過。
	// 落ちた一番下は 3 段目（301-450）。c=(0.5-0.35)/0.65≈0.2308 → 300+35=335。
	h := runLadder(TestLadderV2, 6, 3, 5, 5)
	if got := TestLadderV2.Score(h); got != 335 {
		t.Errorf("戻りを通過: Score = %d, want 335", got)
	}
	// 戻りの 1 段目（51-150）で 4/6 → そこで採点。c≈0.4872 → 50+49=99。
	h = runLadder(TestLadderV2, 6, 3, 4)
	if got := TestLadderV2.Score(h); got != 99 {
		t.Errorf("戻りで落ちる: Score = %d, want 99", got)
	}
	// 全段通過は最上段の上限。
	if got := TestLadderV2.Score(runLadder(TestLadderV2)); got != 4000 {
		t.Errorf("全段通過: Score = %d, want 4000", got)
	}
}

func TestLadderV2QuitScore(t *testing.T) {
	cases := []struct {
		name    string
		history []StageResult
		want    int
	}{
		{"何も通過していない", nil, 0},
		{"1段目で落ちた", []StageResult{{0, 3}}, 0},
		// 0 を全問で通過し 3 段目を出したところで終える。1,2 は未確認。
		{"飛ばした段は数えない", []StageResult{{0, 6}}, 50},
		{"飛んだ先を通過すれば下も通過", []StageResult{{0, 6}, {3, 5}}, 450},
		{"戻りの途中", []StageResult{{0, 6}, {3, 2}, {1, 5}}, 150},
	}
	for _, c := range cases {
		if got := TestLadderV2.QuitScore(c.history); got != c.want {
			t.Errorf("%s: QuitScore = %d, want %d", c.name, got, c.want)
		}
	}
}

// どの正答の並びでも、出す段は 9 段（54 問）以内で終わり、同じ段を 2 度出さない。
func TestLadderV2Bounded(t *testing.T) {
	var walk func(history []StageResult)
	worst := 0
	walk = func(history []StageResult) {
		stage, done := TestLadderV2.Next(history)
		if done {
			worst = max(worst, len(history))
			seen := map[int]bool{}
			for _, r := range history {
				if seen[r.Stage] {
					t.Fatalf("同じ段を 2 度出した: %v", history)
				}
				seen[r.Stage] = true
			}
			return
		}
		if len(history) > len(TestStagesV2) {
			t.Fatalf("終わらない: %v", history)
		}
		for _, c := range []int{4, 5, 6} {
			walk(append(append([]StageResult{}, history...), StageResult{stage, c}))
		}
	}
	walk(nil)
	if worst > 9 {
		t.Errorf("最大の段数 = %d, want <= 9", worst)
	}
}

func TestTestLadderFor(t *testing.T) {
	if TestLadderFor(2).Version != 2 || TestLadderFor(0).Version != 1 || TestLadderFor(9).Version != 1 {
		t.Error("TestLadderFor の版の解決が違う")
	}
}

func TestLadderHasItems(t *testing.T) {
	var items []TestItem
	for _, st := range TestStages {
		for i := range minItemsPerStage {
			items = append(items, TestItem{Word: fmt.Sprint("w", st.Low+i), Gloss: fmt.Sprint("g", st.Low+i), Rank: st.Low + i})
		}
	}
	if !LadderHasItems(items, TestLadderV1) {
		t.Error("V1 の段を埋めているのに false")
	}
	// V1 の段の頭にしか語が無いので、V2 の 801-1000 などが空く。
	if LadderHasItems(items, TestLadderV2) {
		t.Error("V2 の段が空いているのに true")
	}
}
