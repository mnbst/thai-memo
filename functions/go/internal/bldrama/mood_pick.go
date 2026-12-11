package bldrama

import (
	"context"
	"encoding/json"
	"log"
	"sort"
	"sync"
	"time"

	"github.com/mnbst/thai-memo/functions/go/internal/embeddings"
)

// 雰囲気回（MoodSection）の作品の選び方。
//
// 語に合う場面の無い回は、作品を一様に選んでいた。学習語と関係の無い設定が付くと、
// 生成は設定と語を無理につなぐ（หุ้น × 心霊物件 → 株を売ってお祓い、2026-12-11 の確認待ち）。
// 語彙順位 800〜3000 の40語で、選んだ作品を Codex が 0〜2 で採点した（2026-12-11）:
//
//	一様（従来）               1.05
//	設定文の embedding の近さ  1.35
//	セリフの平均の近さ         1.18
//	Gemini Decisions           1.73（2 が 33/40）
//
// 合う場面の無い語（場面合致の候補0）100語で、Decisions の最高点の作品 1.66・一様 0.98。
// 点ごとの Codex の 2 の割合: 0.9 以上 47/49、0.8〜0.9 23/32、0.6〜0.8 5/15、0.6 未満 1/4。
// 0.75 で切ると 14語で設定を外し（うち 2 だった作品 3語）、残す 86語の 85% が 2。
// 全80作品に聞くと1語80回になるので、セリフの平均の近さで上位 moodCandidates 作品に絞ってから聞く
// （上位20で、良い作品の残る語 39/40）。
const (
	moodCandidates = 20
	// MoodFitMin はこれ未満の作品しか無ければ設定を付けない点。
	MoodFitMin = 0.75
	// moodFitTimeout は Decisions の採点を待つ上限（embedding の読み込みは含めない）。
	// 時間切れ・失敗の候補が半分を超えたら従来どおり一様に選ぶ。
	moodFitTimeout = 1500 * time.Millisecond
	// moodFitConcurrency はインスタンス全体で同時に聞く数。毎日の配信は複数ユーザーを並列に
	// 作るので、雰囲気回が重なると 20候補ずつ一斉に聞くことになる。超えた分は待たせる。
	moodFitConcurrency = 20
)

// moodFitSem は moodFitConcurrency の枠。
var moodFitSem = make(chan struct{}, moodFitConcurrency)

// moodFitQuestion は「この作品の設定の中で key_word を自然に使えるか」の問い（40語で測った文面）。
const moodFitQuestion = "`key_word` を、その普通の意味のまま使う自然なセリフを、このドラマ（`drama_setting`）の登場人物が作品の本筋の中で言える。作品の本筋から外れた話題を足さないと `key_word` が出てこないものは当てはまらない"

// Asker は Decisions API に問いを聞く（quality.Gemini）。
type Asker interface {
	Ask(ctx context.Context, input string, questions map[string]string) (map[string]float64, error)
}

// SceneRanker は語と、セリフの束（場面）ごとの近さを返す（embeddings.Store）。
type SceneRanker interface {
	SceneSimilarities(ctx context.Context, word string, scenes []embeddings.Scene) ([]float64, error)
}

// pickMoodDrama は word に合う作品を dramas から選ぶ。
//
//	decided=false : 採点できない（採点器・embedding が無い、失敗、時間切れ）。呼び出し側は一様に選ぶ
//	drama=""      : どの作品も MoodFitMin に届かない。設定を付けない
func (b *Builder) pickMoodDrama(word string, dramas []string, byDrama map[string][]string) (drama string, decided bool) {
	if b.Fit == nil || b.Ranker == nil || word == "" {
		return "", false
	}
	scenes := make([]embeddings.Scene, len(dramas))
	for i, d := range dramas {
		texts := make([]string, len(byDrama[d]))
		for j, id := range byDrama[d] {
			texts[j] = shots[id]
		}
		scenes[i] = embeddings.Scene{Name: d, Texts: texts}
	}
	// embedding の読み込み（初回は GCS から）は時間切れに含めない。
	sims, err := b.Ranker.SceneSimilarities(b.ctx(), word, scenes)
	if err != nil || len(sims) != len(dramas) {
		log.Printf("雰囲気回の作品: 近さを引けない。一様に選ぶ word=%s: %v", word, err)
		return "", false
	}
	order := make([]int, len(dramas))
	for i := range order {
		order[i] = i
	}
	sort.SliceStable(order, func(a, c int) bool { return sims[order[a]] > sims[order[c]] })
	cands := order[:min(moodCandidates, len(order))]

	ctx, cancel := context.WithTimeout(b.ctx(), moodFitTimeout)
	defer cancel()

	scores := make([]float64, len(cands))
	errs := make([]error, len(cands))
	var wg sync.WaitGroup
	for i, di := range cands {
		wg.Add(1)
		go func() {
			defer wg.Done()
			select {
			case moodFitSem <- struct{}{}:
				defer func() { <-moodFitSem }()
			case <-ctx.Done():
				errs[i] = ctx.Err()
				return
			}
			input, _ := json.Marshal(struct {
				KeyWord      string `json:"key_word"`
				DramaSetting string `json:"drama_setting"`
			}{word, shotContext[byDrama[dramas[di]][0]].Context})
			ans, err := b.Fit.Ask(ctx, string(input), map[string]string{"fit": moodFitQuestion})
			if err != nil {
				errs[i] = err
				return
			}
			scores[i] = ans["fit"]
		}()
	}
	wg.Wait()
	failed := 0
	var lastErr error
	for _, err := range errs {
		if err != nil {
			failed++
			lastErr = err
		}
	}
	if failed*2 > len(cands) {
		log.Printf("雰囲気回の作品: 採点に失敗（%d/%d）。一様に選ぶ word=%s: %v", failed, len(cands), word, lastErr)
		return "", false
	}
	best := -1
	for i := range scores {
		if errs[i] == nil && (best < 0 || scores[i] > scores[best]) {
			best = i
		}
	}
	if scores[best] < MoodFitMin {
		log.Printf("雰囲気回の作品: 合う作品なし。設定を付けない word=%s best=%s(%.2f)", word, dramas[cands[best]], scores[best])
		return "", true
	}
	log.Printf("雰囲気回の作品 word=%s chose=%s(%.2f)", word, dramas[cands[best]], scores[best])
	return dramas[cands[best]], true
}
