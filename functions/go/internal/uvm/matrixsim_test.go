//go:build sim

package uvm

import (
	"fmt"
	"math"
	"math/rand"
	"testing"
)

// simMaxRank は freq_rank_top10000 に合わせる。語彙テストの上限 3000 より上の
// 層（ceilingsim）を測るため。
const simMaxRank = 10000

func pKnow(rank, trueVocab int) float64 {
	return 1.0 / (1.0 + math.Exp(float64(rank-trueVocab)/60.0))
}

type simWord struct {
	p        float64
	attempts int
	evidence float64 // 累積証拠量（ResultEvidence の合計）
	graded   bool    // 等倍で採点されたクイズ（まとめクイズ）に1回でも答えたか
}

type simUser struct {
	rnd    *rand.Rand
	truth  int
	words  map[int]*simWord // rank -> doc
	est    int
	floor  int // vocab_test_vocab
	sel    *SessionSelector
	seen   []int // 出題済み key_word（まとめクイズの母集団）
	srsIdx int

	// --- 実験用のつまみ（0/false は現行実装どおり） ---
	aheadOverride      int         // >0 なら前方幅をこの値に固定する
	aheadScale         float64     // >0 なら前方幅を max(現行, est×この値) に広げる
	startEst           int         // >0 なら受験後の est をこの値から始める（床は測定値のまま）
	ceilingOnly        bool        // aheadScale を語彙テストの上限に届いた人だけに効かせる
	noCeilingScale     bool        // 本番の上限到達者の拡幅（CeilingAheadScale）を外す（旧現行の再現）
	answeredOnly       bool        // 推定の母数を回答済み（quiz_attempts>0）の語だけにする
	legacyUngraded     bool        // graded 導入前の挙動（採点区分を見ずに全部を母数に入れる）
	binaryGraded       bool        // evidence 導入前の挙動（graded の二値ゲート）
	evidenceK          float64     // >0 なら旧 ShrinkP を K=この値で掛ける
	summaryHint        int         // まとめクイズで常用するヒント段階
	hintMix            []float64   // 非 nil ならまとめクイズの 1 問ごとにヒント段をこの割合で引く（hintsim_test.go）
	learningInPool     bool        // 確認クイズだけで答えた語も推定の母数に入れる（2026-10 までの挙動）
	bandSummary        bool        // prodSummary の補充枠を、推定の走査帯（est±50）の語から先に選ぶ（案）
	prodSummary        bool        // まとめクイズの出題を本番の選び方（SRS 2問 + P の低い順の補充）にする
	day                int         // 今日（prodSummary の SRS 用）
	bornDay            map[int]int // key_word として初めて出た日（prodSummary の SRS 用）
	recentCorrectScale float64     // >0 ならその日に見た語のまとめクイズ正解の重みをこの倍率にする（recallsim_test.go）

	// P 更新則の差し替え（どちらも 0 なら本番の UpdateP）。
	incorrectScale float64 // 不正解 α の上限に掛ける倍率
	bayesGuess     float64 // >0 でベイズ更新。ヒント無しの想定推測率 g
	bayesSlip      float64 // ベイズ更新のうっかり率 s
	alphaRule      bool    // 旧 α 則（UpdatePAlpha）で回す
	legacyHintG    bool    // ヒント段の g を 2026-11 以前の値にする（hintsim_test.go）
	alphaUntilDay  int     // この日まで旧 α 則、翌日から新実装（移行の再現）
	totalDays      int     // 0 なら 90
	newP           float64 // >0 なら新語の初期 P をこの値にする（既定 NewWordP）
	cutoff         float64 // >0 なら EstimateVocab の打ち切り閾値（既定 0.42）
	dynCutoff      float64 // >0 なら今の推定式（EstimateVocabAt）の基準をこの値にする
	knownP         float64 // >0 なら knownMaxRank に数える P の下限（既定 0.5）

	// テーマ指定時に「テーマの場面に合う語」を優先する案（themesim_test.go）。
	themeRate     float64 // >0 なら rank のうちこの割合をテーマに合う語とする
	themePriority int     // 1日の生成のうち先頭この本数だけ、合う語を優先する
	themeBehind   bool    // 優先を est 以下（帯の後方）の語に限る
	themeDay      int
	themeGen      int

	// テーマに合う語だけを出題する案（themefiltersim_test.go）。eligible が nil なら絞らない。
	eligible    map[int]bool // テーマに合う rank
	eligSorted  []int        // eligible を rank 順に並べたもの（compressEst 用）
	compressEst bool         // 推定の窓をテーマに合う語だけで数える（合わない rank を飛ばす）

	// --- 世界側（ユーザーの実際の振る舞い）のつまみ ---
	worldSlip  float64   // 知っている語を落とす確率（誤タップ・読み違い）
	worldGuess float64   // >0 ならヒント無しの実際の推測率をこの値にする
	worldHintG []float64 // 非 nil ならヒント段ごとの実際の推測率（worldGuess より優先）
	learnRate  float64   // >0 なら語に触れるたびこの確率で覚える（真値が固定でなくなる）
	learned    map[int]bool
	lastAnswer bool // 直前の回答の正誤

	// 並び替え（word_order）をまとめクイズに混ぜる実験。wordOrder が nil なら混ぜない。
	wordOrder    *wordOrderSim
	curWordOrder bool // いま答えている問題が並び替えか

	drops   int // 例文生成で est が下がった回数
	dropSum int // その合計幅

	weightedSeen bool            // 帯に未出が無いとき旧来の 1-P 重み抽選で既出を選ぶ（2026-10-30 まで）
	lastSeen     map[int]float64 // rank -> last_seen（日。key_word にした日・クイズに答えた日）
	picks        int             // key_word を選んだ回数
	nearRepeats  int             // そのうち 7 日以内に last_seen がある既出語だった回数

	genGain int // 例文生成（確認クイズ込み）の sync で est が動いた合計
	sumGain int // まとめクイズの sync で est が動いた合計
}

// answers は正誤を引く。guess は知らないときに当たる確率で、ヒントを出すほど
// 上がる（4択の素の当てずっぽうが 0.25、訳を表示すればほぼ当たる）。
func (u *simUser) answers(rank int, guess float64) bool {
	if u.worldGuess > 0 && u.worldHintG == nil { // 素の 0.25 を worldGuess に置き換え、ヒントの比は保つ
		guess *= u.worldGuess / guessRate(0)
	}
	if u.learned[rank] || u.rnd.Float64() < pKnow(rank, u.truth) {
		return u.rnd.Float64() >= u.worldSlip // 知っていてもうっかり落とす
	}
	return u.rnd.Float64() < guess
}

// guessRate はヒント段階ごとの「知らなくても当たる確率」。
func guessRate(hintLevel int) float64 {
	switch hintLevel {
	case 0:
		return 0.25
	case 1:
		return 0.45
	default:
		return 0.75
	}
}

// sync は SyncEstimatedVocab の計算部分を再現する（premium・上限なし）。
func (u *simUser) sync() {
	low := u.floor // EstimateRange と同じく原点から
	high := u.est + 51 + VocabWindowRadius
	var entries []RankedP
	for r, w := range u.words {
		if r >= low && r < high {
			if u.answeredOnly && w.attempts == 0 {
				continue
			}
			p := w.p
			switch {
			case u.legacyUngraded: // 生の P をそのまま母数に入れる
			case u.binaryGraded: // graded の二値ゲート
				if !w.graded {
					continue
				}
			default: // 実装は「一度でも答えた語」だけを母数にする
				if w.evidence <= 0 {
					continue
				}
				if !w.graded && !u.learningInPool { // 確認クイズだけの語は入れない
					continue
				}
				if u.evidenceK > 0 { // 旧 ShrinkP の比較用
					wt := math.Min(1, w.evidence/u.evidenceK)
					p = wt*p + (1-wt)*UnknownWordP
				}
			}
			entries = append(entries, RankedP{Rank: r, P: p})
		}
	}
	cutoff, knownP := 0.42, 0.5
	if u.cutoff > 0 {
		cutoff = u.cutoff
	}
	if u.knownP > 0 {
		knownP = u.knownP
	}
	if u.cutoff > 0 || u.knownP > 0 { // 旧式の閾値を振る比較用
		u.est = max(0, estimateVocab(entries, u.est, u.floor, cutoff, knownP))
		return
	}
	if u.dynCutoff > 0 {
		u.est = max(0, EstimateVocabAt(entries, u.est, u.floor, u.dynCutoff))
		return
	}
	if u.compressEst {
		u.est = u.estimateCompressed(entries)
		return
	}
	u.est = max(0, EstimateVocab(entries, u.est, u.floor))
}

// generate は例文生成 1 回（key_word 選定 → 露出登録 → 確認クイズ → sync）。
func (u *simUser) generate(learningQuiz bool) {
	tested := u.floor
	var lo, hi int
	if u.aheadOverride > 0 || u.aheadScale > 0 || u.noCeilingScale {
		// 実験: 本番の上限到達者の拡幅（KeyWordBand）を外し、つまみで置き換える。
		lo, hi = ScanBand(max(u.est-tested, 0))
		if u.aheadOverride > 0 {
			hi = max(u.est-tested, 0) + u.aheadOverride
		}
		if u.aheadScale > 0 && (!u.ceilingOnly || u.floor >= TestStages[len(TestStages)-1].High) {
			hi = max(hi, max(u.est-tested, 0)+int(u.aheadScale*float64(u.est)))
		}
		lo, hi = lo+tested, hi+tested
	} else {
		lo, hi = KeyWordBand(u.est, tested)
	}
	var cands []Candidate
	for r := lo; r <= min(hi, simMaxRank); r++ {
		cands = append(cands, Candidate{Word: fmt.Sprintf("w%d", r), Rank: r})
	}
	if u.eligible != nil {
		// 合う語だけにする。帯に1語も無ければ前方へ広げて探す。
		var keep []Candidate
		for ext := 0; len(keep) == 0 && ext <= 300; ext += 20 {
			keep = keep[:0]
			for r := lo; r <= min(hi+ext, simMaxRank); r++ {
				if u.eligible[r] {
					keep = append(keep, Candidate{Word: fmt.Sprintf("w%d", r), Rank: r})
				}
			}
		}
		cands = keep
	}
	if len(cands) == 0 {
		return
	}
	var zero []Candidate
	for _, c := range cands {
		if _, ok := u.words[c.Rank]; !ok {
			zero = append(zero, c)
		}
	}
	if u.themeRate > 0 {
		if u.themeDay != u.day {
			u.themeDay, u.themeGen = u.day, 0
		}
		u.themeGen++
		if u.themeGen <= u.themePriority {
			var matched []Candidate
			for _, c := range zero {
				if themeMatched(c.Rank, u.themeRate) && (!u.themeBehind || c.Rank <= u.est) {
					matched = append(matched, c)
				}
			}
			if len(matched) > 0 {
				zero = matched
			}
		}
	}
	var picked []Candidate
	if len(zero) > 0 {
		picked = u.sel.SelectWeighted(zero, ZeroPWeights(zero), 1)
	} else {
		if u.weightedSeen {
			w := make([]float64, len(cands))
			for i, c := range cands {
				w[i] = math.Max(0, 1-u.words[c.Rank].p)
			}
			picked = u.sel.SelectWeighted(cands, w, 1)
		} else {
			seen := map[string]float64{}
			for _, c := range cands {
				seen[c.Word] = u.lastSeen[c.Rank]
			}
			picked = u.sel.selectUnknown(cands, seen, 1)
		}
	}
	if len(picked) == 0 {
		return
	}
	rank := picked[0].Rank
	u.picks++
	if last, ok := u.lastSeen[rank]; ok && float64(u.day)-last <= 7 {
		u.nearRepeats++
	}
	u.touch(rank)
	if _, ok := u.words[rank]; !ok {
		np := NewWordP
		if u.newP > 0 {
			np = u.newP
		}
		u.words[rank] = &simWord{p: np}
		u.seen = append(u.seen, rank)
		if u.bornDay != nil {
			u.bornDay[rank] = u.day
		}
	}
	if learningQuiz {
		u.answer(rank, true)
	}
	before := u.est
	u.sync()
	u.genGain += u.est - before
	if u.est < before {
		u.drops++
		u.dropSum += before - u.est
	}
}

// touch は last_seen を今日にする（露出・回答で本番も更新する）。
func (u *simUser) touch(rank int) {
	if u.lastSeen == nil {
		u.lastSeen = map[int]float64{}
	}
	u.lastSeen[rank] = float64(u.day)
	if u.learnRate > 0 && u.rnd.Float64() < u.learnRate {
		if u.learned == nil {
			u.learned = map[int]bool{}
		}
		u.learned[rank] = true
	}
}

// answer は 1 問ぶんの P 更新。learning は正解時 α ×0.1。
func (u *simUser) answer(rank int, learning bool) {
	seenToday := false
	if last, ok := u.lastSeen[rank]; ok && last == float64(u.day) {
		seenToday = true
	}
	u.touch(rank)
	w := u.words[rank]
	quizType := ""
	hint := u.summaryHint // 確認クイズにヒントは無い
	if u.hintMix != nil {
		hint = pickHint(u.rnd, u.hintMix)
	}
	if learning {
		quizType = "learning"
		hint = 0
	}
	res := Result{HintLevel: hint}

	if u.curWordOrder {
		u.answerWordOrder(w, rank, hint)
		return
	}
	g := guessRate(hint)
	if u.worldHintG != nil {
		g = u.worldHintG[hint]
	}
	correct := u.answers(rank, g)
	res.IsCorrect = correct
	u.lastAnswer = correct

	mult := HintMultiplier(hint)
	if learning && correct {
		mult *= LearningCorrectMultiplier
	}
	if !learning && correct && seenToday && u.recentCorrectScale > 0 {
		mult *= u.recentCorrectScale
	}
	w.p = u.updateP(w.p, correct, w.attempts, rank, hint, mult)
	w.attempts++
	w.evidence += ResultEvidence(quizType, res)
	if IsGradedResult(quizType, res) {
		w.graded = true
	}
}

// updateP は本番の UpdateP、またはつまみで差し替えた変種を呼ぶ。
// mult はヒント・学習クイズによる弱め係数（本番の UpdateP と同じ引数）。
func (u *simUser) updateP(p float64, correct bool, attempts, rank, hint int, mult float64) float64 {
	w := mult / HintMultiplier(hint) // 確認クイズの正解なら 0.1
	if u.alphaRule {
		if u.incorrectScale > 0 && !correct {
			return updatePIncorrect(p, attempts, rank, mult, u.incorrectScale)
		}
		r := rank
		return UpdatePAlpha(p, correct, attempts, &r, mult)
	}
	if u.bayesGuess > 0 { // g / s を振る比較用
		g := math.Min(MaxGuessRate, u.bayesGuess*guessRate(hint)/guessRate(0))
		return bayesUpdate(p, correct, g, u.bayesSlip, w)
	}
	if u.legacyHintG && hint > 0 {
		return legacyUpdateP(p, correct, hint, w)
	}
	return UpdateP(p, correct, hint, w) // 本番の実装
}

// updatePIncorrect は UpdateP の不正解側で alpha_max だけ scale 倍したもの。
func updatePIncorrect(p float64, attempts, rank int, mult, scale float64) float64 {
	s := RankScaleRef / (float64(rank) + RankScaleRef)
	alphaMax := (AlphaIncorrectMaxLow + (AlphaIncorrectMaxTop-AlphaIncorrectMaxLow)*s) * scale
	alpha := AlphaIncorrectMin + (alphaMax-AlphaIncorrectMin)*math.Exp(-AlphaDecayK*float64(attempts))
	return math.Max(PMin, math.Min(PMax, p-alpha*mult*p))
}

// bayesUpdate は 4 択の正誤を尤度比で反映する。
//
//	正解:   LR = (1-s)/g       不正解: LR = s/(1-g)
//	odds' = odds * LR^weight
//
// g は知らなくても当たる確率、s は知っていて落とす確率。weight は証拠の重み
// （確認クイズなど弱い経路で 1 未満）。rank も quiz_attempts も要らない
// （回数が増えれば odds が勝手に飽和する）。
func bayesUpdate(p float64, correct bool, g, s, weight float64) float64 {
	p = math.Max(1e-6, math.Min(1-1e-6, p))
	lr := s / (1 - g)
	if correct {
		lr = (1 - s) / g
	}
	odds := p / (1 - p) * math.Pow(lr, weight)
	return math.Max(PMin, math.Min(PMax, odds/(1+odds)))
}

// summaryQuiz はまとめクイズ n 問（SRS ＝ 出題済みを古い順に巡回）。
func (u *simUser) summaryQuiz(n int) {
	before := u.est
	defer func() { u.sumGain += u.est - before }()
	if u.prodSummary {
		for i, r := range u.prodSummaryPick(n) {
			u.curWordOrder = u.wordOrder != nil && i < u.wordOrder.perQuiz
			u.answer(r, false)
		}
		u.curWordOrder = false
		u.sync()
		return
	}
	var pool []int
	for _, r := range u.seen {
		if u.floor > 0 && r < u.floor { // premium × 受験者のフィルタ
			continue
		}
		pool = append(pool, r)
	}
	if len(pool) == 0 {
		return
	}
	for i := range n {
		u.curWordOrder = u.wordOrder != nil && i < u.wordOrder.perQuiz
		u.answer(pool[u.srsIdx%len(pool)], false)
		u.srsIdx++
	}
	u.curWordOrder = false
	u.sync()
}

// takeVocabTest は語彙テストを 1 回受ける（4択・推測25%）。
func takeVocabTest(rnd *rand.Rand, truth int) int {
	var history []StageResult
	stage := 0
	for {
		st := TestStages[stage]
		correct := 0
		for range TestItemsPerStage {
			rank := st.Low + rnd.Intn(st.High-st.Low+1)
			if rnd.Float64() < pKnow(rank, truth) || rnd.Float64() < 0.25 {
				correct++
			}
		}
		history = append(history, StageResult{Stage: stage, Correct: correct})
		next, done := NextStage(history)
		if done {
			break
		}
		stage = next
	}
	return ScoreVocab(history)
}

func runCell(seed, truth int, tested, summary bool) map[int]int {
	return runCellUntil(seed, truth, tested, summary, 90)
}

func runCellUntil(seed, truth int, tested, summary bool, stopDay int) map[int]int {
	return runCellTuned(seed, truth, tested, summary, stopDay, nil)
}

// runCellTuned は tune で simUser のつまみを差し替えてから 90 日回す。
func runCellTuned(seed, truth int, tested, summary bool, stopDay int,
	tune func(*simUser)) map[int]int {
	out, _ := runCellUser(seed, truth, tested, summary, stopDay, tune)
	return out
}

// runCellUser は runCellTuned と同じだが、終了時のユーザーも返す
// （P の中身＝誤って既知にした語を数えるため）。
func runCellUser(seed, truth int, tested, summary bool, stopDay int,
	tune func(*simUser)) (map[int]int, *simUser) {
	rnd := rand.New(rand.NewSource(int64(seed)))
	u := &simUser{rnd: rnd, truth: truth, words: map[int]*simWord{},
		sel: &SessionSelector{Rand: rnd}}
	if tune != nil {
		tune(u)
	}
	if tested {
		u.floor = takeVocabTest(rnd, truth)
		u.est = u.floor
		if u.startEst > 0 && u.floor >= TestStages[len(TestStages)-1].High {
			u.est = u.startEst
		}
	}
	total := u.totalDays
	if total <= 0 {
		total = 90
	}
	out := map[int]int{0: u.est}
	for day := 1; day <= total; day++ {
		u.day = day
		if u.alphaUntilDay > 0 {
			// 旧本番は α 則 + NewWordP=0.1 の組。切替日に両方まとめて変える。
			u.alphaRule = day <= u.alphaUntilDay
			u.newP = 0
			if u.alphaRule {
				u.newP = 0.1
			}
		}
		for range 5 { // 1日5例文（確認クイズつき）
			u.generate(true)
		}
		if summary && day <= stopDay {
			u.summaryQuiz(5)
		}
		u.sync() // 毎日配信ぶん
		switch day {
		case 1, 7, 30, 90, 91, 93, 97, 120, 180:
			out[day] = u.est
		}
	}
	return out, u
}

// 途中でまとめクイズをやめた場合。
func TestVocabStopMidway(t *testing.T) {
	trials := 20
	for _, truth := range []int{150, 350, 700} {
		for _, tested := range []bool{true, false} {
			sum := map[int]int{}
			for s := range trials {
				r := runCellUntil(s+1, truth, tested, true, 30)
				for _, d := range []int{30, 90} {
					sum[d] += r[d]
				}
			}
			label := "受験"
			if !tested {
				label = "未受験"
			}
			t.Logf("真値%d %s: d30(停止時)=%d d90=%d", truth, label, sum[30]/trials, sum[90]/trials)
		}
	}
}

func TestVocabMatrix(t *testing.T) {
	trials := 20
	days := []int{0, 1, 7, 30, 90}
	for _, truth := range []int{150, 350, 700} {
		t.Logf("=== 真値 %d ===", truth)
		t.Logf("%-26s %6s %6s %6s %6s %6s", "ケース", "測定", "d1", "d7", "d30", "d90")
		for _, c := range []struct {
			name            string
			tested, summary bool
		}{
			{"受験 + まとめクイズ", true, true},
			{"受験 + 放置", true, false},
			{"未受験 + まとめクイズ", false, true},
			{"未受験 + 放置", false, false},
		} {
			sum := map[int]int{}
			for s := range trials {
				r := runCell(s+1, truth, c.tested, c.summary)
				for _, d := range days {
					sum[d] += r[d]
				}
			}
			t.Logf("%-24s %6d %6d %6d %6d %6d", c.name,
				sum[0]/trials, sum[1]/trials, sum[7]/trials, sum[30]/trials, sum[90]/trials)
		}
	}
}

// EvidenceK と、ヒント常用ユーザーの見え方を比較する。
//
// 比較する母数の決め方:
//   - 実装(割引なし) : 一度でも答えた語の実測 P をそのまま使う。
//   - 二値graded : まとめクイズに1回答えたか否かで全か無か。
//   - K=… : 撤去した ShrinkP（証拠量で prior に寄せる）を K を振って再現。
//     UpdateP が尤度比になってからは二重の割引になり、ヒント常用ユーザーの
//     推定を下振れさせる（真値350・ヒント2段で K=1.0 が 129、割引なしが 167）。
//
// ヒント段は「まとめクイズで毎回そのヒントを使う」ユーザー。ヒントを出すほど
// 当てずっぽうが当たる（guessRate）ので、P が実力より上振れする側の圧力も入る。
func TestEvidenceKSweep(t *testing.T) {
	trials := 20
	modes := []struct {
		name string
		tune func(*simUser)
	}{
		{"実装(割引なし)", func(u *simUser) {}},
		{"二値graded", func(u *simUser) { u.binaryGraded = true }},
		{"K=1.0", func(u *simUser) { u.evidenceK = 1.0 }},
		{"K=1.5", func(u *simUser) { u.evidenceK = 1.5 }},
		{"K=0.5", func(u *simUser) { u.evidenceK = 0.5 }},
		{"K=0.01(実質無効)", func(u *simUser) { u.evidenceK = 0.01 }},
	}
	for _, hint := range []int{0, 1, 2} {
		t.Logf("=== まとめクイズのヒント段=%d ===", hint)
		t.Logf("%-12s %13s %13s %13s", "母数の決め方",
			"真150 d30/d90", "真350 d30/d90", "真700 d30/d90")
		for _, m := range modes {
			row := []any{m.name}
			for _, truth := range []int{150, 350, 700} {
				d30, d90 := 0, 0
				for s := range trials {
					r := runCellTuned(s+1, truth, false, true, 90, func(u *simUser) {
						u.summaryHint = hint
						m.tune(u)
					})
					d30 += r[30]
					d90 += r[90]
				}
				row = append(row, d30/trials, d90/trials)
			}
			t.Logf("%-12s %6d %6d %6d %6d %6d %6d", row...) // d30 d90 の3組
		}
	}
}

// themeMatched は rank がテーマに合う語かを rate の割合で決める。
// rank と相関しないよう Knuth 乗算ハッシュで散らす。
func themeMatched(rank int, rate float64) bool {
	h := uint32(rank) * 2654435761
	return float64(h)/float64(1<<32) < rate
}

// 帯に未出が無いときの既出の選び方。旧来の 1-P 重み抽選と、last_seen の古い順
// （現行）で、7 日以内に見た語をまた key_word にした割合と d90 を比べる。
func TestSeenOrder(t *testing.T) {
	trials := 20
	for _, truth := range []int{350, 700, 1500, 3000} {
		for _, weighted := range []bool{true, false} {
			var d90, picks, near int
			for s := range trials {
				r, u := runCellUser(s+1, truth, true, true, 90, func(u *simUser) {
					u.weightedSeen = weighted
				})
				d90 += r[90]
				picks += u.picks
				near += u.nearRepeats
			}
			label := "古い順"
			if weighted {
				label = "1-P抽選"
			}
			t.Logf("真値%d %s: 7日以内の再出 %.1f%% d90=%d",
				truth, label, 100*float64(near)/float64(picks), d90/trials)
		}
	}
}
