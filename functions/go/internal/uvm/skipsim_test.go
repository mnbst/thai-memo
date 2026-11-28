//go:build sim

package uvm

import (
	"fmt"
	"math"
	"math/rand"
	"os"
	"testing"
)

// 語彙テストを 4000 まで伸ばしつつ問題数を減らす案の比較（SIM=1 で実行）。
//
//	SIM=1 go test -tags sim ./internal/uvm -run TestSimSkipLadder -v
//
// 全問正解した段の次の段を飛ばす（skip）。飛ばした先で落ちたら、飛ばした段へ
// 戻って出す（backfill）かどうかも比べる。

var simStages4000 = append(append([]TestStage{}, TestStages...),
	TestStage{3001, 3500}, TestStage{3501, 4000})

type skipLadder struct {
	stages   []TestStage
	items    int
	pass     int
	skip     int  // 全問正解のとき追加で飛ばす段数（0 で飛ばさない）
	backfill bool // 飛ばした先で落ちたら、飛ばした段を下から出し直す
	// lives は落ちても続けられる回数。落ちたら次の段へ進み、その段を通れば
	// 落ちた段は「まぐれ落ち」として通過扱いにする。もう一度落ちたら終了。
	lives  int
	chance float64
}

// evenStages は low..4000 を幅 w で均等に刻む（先頭の 1..50・51..150 は今のまま）。
func evenStages(w int) []TestStage {
	st := []TestStage{{1, 50}, {51, 150}}
	for lo := 151; lo <= 4000; lo += w {
		st = append(st, TestStage{lo, min(lo+w-1, 4000)})
	}
	return st
}

func (s skipLadder) base() simLadder {
	return simLadder{s.stages, s.items, s.pass, 4, false, s.chance, false}
}

func (s skipLadder) take(rnd *rand.Rand, truth int, guess, slip float64) int {
	if s.lives > 0 {
		return s.takeLives(rnd, truth, guess, slip)
	}
	l := s.base()
	var history []StageResult
	stage := 0
	var skipped []int
	for {
		c := l.askStage(rnd, stage, truth, guess, slip)
		history = append(history, StageResult{stage, c})
		if !l.passed(c) {
			break
		}
		next := stage + 1
		if c == s.items && s.skip > 0 {
			skipped = skipped[:0]
			for k := 1; k <= s.skip && stage+k+1 < len(s.stages); k++ {
				skipped = append(skipped, stage+k)
			}
			next = stage + 1 + len(skipped)
		} else {
			skipped = skipped[:0]
		}
		if next >= len(s.stages) {
			break
		}
		stage = next
	}
	last := history[len(history)-1]
	if s.backfill && !l.passed(last.Correct) && len(skipped) > 0 {
		// 飛ばした段を下から出し、落ちたらそこで止める。
		trimmed := history[:len(history)-1]
		failedAt := last
		for _, sk := range skipped {
			c := l.askStage(rnd, sk, truth, guess, slip)
			if !l.passed(c) {
				failedAt = StageResult{sk, c}
				break
			}
			trimmed = append(trimmed, StageResult{sk, c})
		}
		history = append(trimmed, failedAt)
	}
	return l.score(history)
}

// takeLives は飛ばしなしで、落ちても lives 回まで次の段へ進む版。
// 落ちた段の次を通れば、落ちた段は通過扱い。連続で落ちたら、最初に落ちた段で採点。
func (s skipLadder) takeLives(rnd *rand.Rand, truth int, guess, slip float64) int {
	l := s.base()
	var history []StageResult
	pending := -1 // 落ちてまだ確定していない段
	lives := s.lives
	for stage := 0; stage < len(s.stages); stage++ {
		c := l.askStage(rnd, stage, truth, guess, slip)
		if l.passed(c) {
			if pending >= 0 {
				history = append(history, StageResult{pending, s.pass})
				pending = -1
			}
			history = append(history, StageResult{stage, c})
			continue
		}
		if pending >= 0 || lives == 0 {
			if pending < 0 {
				pending = stage
				history = append(history, StageResult{stage, c})
			} else {
				history = append(history, StageResult{pending, histPend})
			}
			return l.score(history)
		}
		lives--
		pending = stage
		histPend = c
	}
	if pending >= 0 {
		history = append(history, StageResult{pending, histPend})
	}
	return l.score(history)
}

var histPend int

func (s skipLadder) eval(truth int, guess, slip float64, trials int) (bias, sd, items float64) {
	rnd := rand.New(rand.NewSource(int64(truth)*7919 + int64(guess*1000) + int64(slip*100)))
	sum, sumSq, asked := 0.0, 0.0, 0
	for range trials {
		simAsked = 0
		d := float64(s.take(rnd, truth, guess, slip) - truth)
		asked += simAsked
		sum += d
		sumSq += d * d
	}
	n := float64(trials)
	mean := sum / n
	return mean, math.Sqrt(math.Max(0, sumSq/n-mean*mean)), float64(asked) / n
}

func TestSimSkipLadder(t *testing.T) {
	if os.Getenv("SIM") == "" {
		t.Skip("SIM=1 で実行する")
	}
	const trials = 4000
	truths := []int{80, 350, 1200, 2000, 3000, 3800}
	worlds := []struct{ guess, slip float64 }{{0.25, 0}, {0.55, 0}, {0.45, 0.10}}
	pk := []simWorld{{"線形60", pKnow}, {"logランク slope3.0", logWorld(3.0)}}
	configs := []struct {
		name string
		l    skipLadder
	}{
		{"13段 飛ばしなし 1回落ちてもOK", skipLadder{stages: simStages4000, items: 6, pass: 5, lives: 1, chance: TestChanceRate}},
		{"均等300幅 2段飛ばし+戻り", skipLadder{evenStages(300), 6, 5, 2, true, 0, TestChanceRate}},
		{"均等200幅 2段飛ばし+戻り", skipLadder{evenStages(200), 6, 5, 2, true, 0, TestChanceRate}},
		{"均等200幅 4問4通過 2段飛ばし+戻り", skipLadder{evenStages(200), 4, 4, 2, true, 0, TestChanceRate}},
		{"均等200幅 4問3通過 2段飛ばし+戻り", skipLadder{evenStages(200), 4, 3, 2, true, 0, TestChanceRate}},
		{"本番 11段3000", skipLadder{TestStages, 6, 5, 0, false, 0, TestChanceRate}},
		{"13段4000", skipLadder{simStages4000, 6, 5, 0, false, 0, TestChanceRate}},
		{"13段 6/6で1段飛ばし", skipLadder{simStages4000, 6, 5, 1, false, 0, TestChanceRate}},
		{"13段 6/6で1段飛ばし+戻り", skipLadder{simStages4000, 6, 5, 1, true, 0, TestChanceRate}},
		{"13段 6/6で2段飛ばし+戻り", skipLadder{simStages4000, 6, 5, 2, true, 0, TestChanceRate}},
		{"13段 5問4通過 5/5で1段飛ばし+戻り", skipLadder{simStages4000, 5, 4, 1, true, 0, TestChanceRate}},
	}
	defer func() { worldPK = pKnow }()
	for _, w := range pk {
		worldPK = w.pk
		fmt.Printf("\n########## 世界: %s ##########\n", w.name)
		for _, wd := range worlds {
			fmt.Printf("\n=== 推測率 %.2f / slip %.2f ===\n%-34s", wd.guess, wd.slip, "真値 →")
			for _, tr := range truths {
				fmt.Printf("%17d", tr)
			}
			fmt.Println("  （誤差±SD/問題数）")
			for _, c := range configs {
				fmt.Printf("%-34s", c.name)
				for _, tr := range truths {
					b, sd, n := c.l.eval(tr, wd.guess, wd.slip, trials)
					fmt.Printf("%+6.0f±%-4.0f/%3.0f問", b, sd, n)
				}
				fmt.Println()
			}
		}
	}
}

// adaptLadder は正答数で飛ばす段数を変える階段。飛ばした先で落ちたら、飛ばした段を
// 下から出し直す（戻り）。lives 回までは落ちても次の段へ進み、次を通れば落ちた段は
// 通過扱い。
type adaptLadder struct {
	stages []TestStage
	items  int
	pass   int
	skipBy map[int]int // 正答数 → 追加で飛ばす段数
	lives  int
	// streak が非 nil なら skipBy の代わりに使う。連続全問正解の回数 → 飛ばす段数。
	streak func(n int) int
}

func (a adaptLadder) take(rnd *rand.Rand, truth int, guess, slip float64) int {
	l := simLadder{a.stages, a.items, a.pass, 4, false, TestChanceRate, false}
	var history []StageResult
	var skipped []int
	pending := StageResult{-1, 0}
	lives := a.lives
	stage := 0
	run := 0
	finish := func(fail StageResult) int {
		if pending.Stage >= 0 && pending.Stage < fail.Stage {
			fail = pending
		}
		return l.score(append(history, fail))
	}
	for stage < len(a.stages) {
		c := l.askStage(rnd, stage, truth, guess, slip)
		if l.passed(c) {
			if pending.Stage >= 0 {
				history = append(history, StageResult{pending.Stage, a.pass})
				pending.Stage = -1
			}
			history = append(history, StageResult{stage, c})
			skipped = skipped[:0]
			want := a.skipBy[c]
			if a.streak != nil {
				if c == a.items {
					run++
					want = a.streak(run)
				} else {
					run = 0
					want = 0
				}
			}
			for k := 1; k <= want && stage+k+1 < len(a.stages); k++ {
				skipped = append(skipped, stage+k)
			}
			stage += 1 + len(skipped)
			continue
		}
		fail := StageResult{stage, c}
		for _, sk := range skipped {
			bc := l.askStage(rnd, sk, truth, guess, slip)
			if !l.passed(bc) {
				fail = StageResult{sk, bc}
				break
			}
			history = append(history, StageResult{sk, bc})
		}
		skipped = skipped[:0]
		run = 0
		if lives > 0 && pending.Stage < 0 {
			lives--
			pending = fail
			stage = fail.Stage + 1
			continue
		}
		return finish(fail)
	}
	if pending.Stage >= 0 {
		return l.score(append(history, pending))
	}
	return l.score(history)
}

func (a adaptLadder) eval(truth int, guess, slip float64, trials int) (bias, sd, items float64) {
	rnd := rand.New(rand.NewSource(int64(truth)*7919 + int64(guess*1000) + int64(slip*100)))
	sum, sumSq, asked := 0.0, 0.0, 0
	for range trials {
		simAsked = 0
		d := float64(a.take(rnd, truth, guess, slip) - truth)
		asked += simAsked
		sum += d
		sumSq += d * d
	}
	n := float64(trials)
	mean := sum / n
	return mean, math.Sqrt(math.Max(0, sumSq/n-mean*mean)), float64(asked) / n
}

// 4000 まで、900 より上を少し細かく刻んだ階段。
var simStages15 = []TestStage{
	{1, 50}, {51, 150}, {151, 300}, {301, 450}, {451, 600}, {601, 800}, {801, 1000},
	{1001, 1250}, {1251, 1500}, {1501, 1800}, {1801, 2100}, {2101, 2500},
	{2501, 3000}, {3001, 3500}, {3501, 4000},
}

var simStages18 = []TestStage{
	{1, 50}, {51, 150}, {151, 300}, {301, 450}, {451, 600}, {601, 800}, {801, 1000},
	{1001, 1250}, {1251, 1500}, {1501, 1800}, {1801, 2100}, {2101, 2400},
	{2401, 2700}, {2701, 3000}, {3001, 3300}, {3301, 3650}, {3651, 4000},
}

func TestSimAdaptSkip(t *testing.T) {
	if os.Getenv("SIM") == "" {
		t.Skip("SIM=1 で実行する")
	}
	const trials = 4000
	truths := []int{80, 350, 1200, 2000, 3000, 3800}
	worlds := []struct{ guess, slip float64 }{{0.25, 0}, {0.55, 0}, {0.45, 0.10}}
	pk := []simWorld{{"線形60", pKnow}, {"logランク slope3.0", logWorld(3.0)}}
	s13 := simStages4000
	configs := []struct {
		name string
		l    adaptLadder
	}{
		{"13段 2段飛ばし+戻り", adaptLadder{s13, 6, 5, map[int]int{6: 2}, 0, nil}},
		{"15段 2段飛ばし+戻り", adaptLadder{simStages15, 6, 5, map[int]int{6: 2}, 0, nil}},
		{"17段 2段飛ばし+戻り", adaptLadder{simStages18, 6, 5, map[int]int{6: 2}, 0, nil}},
		{"17段 3段飛ばし+戻り", adaptLadder{simStages18, 6, 5, map[int]int{6: 3}, 0, nil}},
		{"15段 連続2,3,4段", adaptLadder{simStages15, 6, 5, nil, 0, func(n int) int { return n + 1 }}},
		{"17段 連続2,3,4段", adaptLadder{simStages18, 6, 5, nil, 0, func(n int) int { return n + 1 }}},
		{"17段 連続1,2,3段", adaptLadder{simStages18, 6, 5, nil, 0, func(n int) int { return n }}},
	}
	defer func() { worldPK = pKnow }()
	for _, w := range pk {
		worldPK = w.pk
		fmt.Printf("\n########## 世界: %s ##########\n", w.name)
		for _, wd := range worlds {
			fmt.Printf("\n=== 推測率 %.2f / slip %.2f ===\n%-28s", wd.guess, wd.slip, "真値 →")
			for _, tr := range truths {
				fmt.Printf("%17d", tr)
			}
			fmt.Println()
			for _, c := range configs {
				fmt.Printf("%-28s", c.name)
				for _, tr := range truths {
					b, sd, n := c.l.eval(tr, wd.guess, wd.slip, trials)
					fmt.Printf("%+6.0f±%-4.0f/%3.0f問", b, sd, n)
				}
				fmt.Println()
			}
		}
	}
}
