package themeshots

import (
	"context"
	"encoding/json"
	"log"
	"sync"
	"time"
)

// 会話以外の媒体（解説・紹介文）の例文の選び方。
//
// 例文はテーマごとに5〜10文しか無く、一様に選ぶと学習語と関係の無い例文が付き、
// 生成がその内容を借りて語を押し込む（ระบุ × 大学の2学期制 → ระบุให้ผู้เรียน…、2026-12-11 の確認待ち）。
// テーマに合う語（themefit）100組で、選んだ例文を Codex が 0〜2 で採点した（2026-12-11）:
// 一様 1.44 → Decisions の最高点 1.57。足切りは使わない。点の低い組でも Codex は半分近くを 2 とした
// （0.3 未満 28組のうち 13組）。0.55 で切ると 58組を会話に戻し、そのうち 32組は合う例文があった。
const (
	// writtenFitMax は1テーマ・1媒体の例文の上限。採点は全例文に聞く（1回 5〜10回、約 $0.0001〜0.0002）ので、
	// 例文を増やすと費用が比例して増える。超えるなら候補を絞ってから聞く形に変える（テストで止める）。
	writtenFitMax = 10
	// writtenFitTimeout は採点を待つ上限。時間切れ・失敗の例文が半分を超えたら従来どおり一様に選ぶ。
	writtenFitTimeout = 1500 * time.Millisecond
)

// writtenFitQuestion は「この例文と同じ話題の解説文で key_word を自然に使えるか」の問い（100組で測った文面）。
const writtenFitQuestion = "`key_word` を、その普通の意味のまま使う一文を、`example` と同じ話題の解説文（`topic` のテーマ）の中で自然に書ける。`example` の話題から外れた内容を足さないと `key_word` が出てこないものは当てはまらない"

// pickWritten は texts から学習語にいちばん合う例文を選ぶ。
// 採点できない（採点器が無い、語が無い、失敗、時間切れ）ときは一様に選ぶ。
func (b *Builder) pickWritten(topic, medium string, texts, targetWords []string) string {
	if b.Fit == nil || len(targetWords) == 0 || targetWords[0] == "" {
		return texts[b.intn(len(texts))]
	}
	word := targetWords[0]
	ctx, cancel := context.WithTimeout(b.ctx(), writtenFitTimeout)
	defer cancel()
	scores := make([]float64, len(texts))
	errs := make([]error, len(texts))
	var wg sync.WaitGroup
	for i, text := range texts {
		wg.Add(1)
		go func() {
			defer wg.Done()
			input, _ := json.Marshal(struct {
				KeyWord string `json:"key_word"`
				Topic   string `json:"topic"`
				Example string `json:"example"`
			}{word, topic, text})
			ans, err := b.Fit.Ask(ctx, string(input), map[string]string{"fit": writtenFitQuestion})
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
	if failed*2 > len(texts) {
		log.Printf("媒体の例文: 採点に失敗（%d/%d）。一様に選ぶ word=%s: %v", failed, len(texts), word, lastErr)
		return texts[b.intn(len(texts))]
	}
	best := -1
	for i := range scores {
		if errs[i] == nil && (best < 0 || scores[i] > scores[best]) {
			best = i
		}
	}
	log.Printf("媒体の例文 word=%s medium=%s chose=%q(%.2f)", word, medium, texts[best], scores[best])
	return texts[best]
}
