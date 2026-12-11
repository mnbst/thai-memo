// Command themefit は語 × テーマの適合表（internal/themefit/theme_fit.json）を作る。
//
// 頻度上位の語ごとに Gemini Decisions で「その話題で話すときにタイ語話者が普通の意味で
// 言うか」を 17 テーマぶん聞く。BL と恋愛は話題ではなく会話の場（ドラマの中のセリフ・
// 恋人との会話）として別に聞く。費用は 9,300 語で約 $1.8（入力 $0.10/100万トークン、
// 出力なし、2026-12-02）。語彙リストやテーマを変えたら流し直す。
//
//	GEMINI_API_KEY=... go run ./cmd/themefit [-out internal/themefit/theme_fit.json]
package main

import (
	"context"
	"encoding/json"
	"flag"
	"fmt"
	"log"
	"math"
	"os"
	"sort"
	"sync"

	"github.com/mnbst/thai-memo/functions/go/internal/quality"
	"github.com/mnbst/thai-memo/functions/go/internal/secrets"
	"github.com/mnbst/thai-memo/functions/go/internal/sentence"
)

// topicQuestion は一般のテーマの問い。短い英語の1文がいちばん当たった
// （30語×5テーマの目視ラベルで AUC 0.88。日本語・例つき・長い説明は 0.82〜0.87）。
const topicQuestion = "Would a Thai speaker naturally say `key_word` (ordinary meaning, not as a metaphor) while talking about `topics.%s`?"

// sceneQuestions は話題でなく会話の場として聞くテーマ。
var sceneQuestions = map[string]string{
	sentence.BLTopic:    "Could a character in a Thai Boys' Love (BL) drama naturally say the Thai word `key_word` (ordinary meaning, not as a metaphor) in one of their lines? Judge it as a line spoken inside the drama, not as a conversation about the drama. These dramas take place in everyday settings such as university, high school, the office, home, cafes and hospitals, and the lines cover daily life, friends, family, study and work as well as love between the two male leads.",
	sentence.Topics[14]: "Would a Thai speaker naturally say the Thai word `key_word` (ordinary meaning, not as a metaphor) in a conversation with their partner, a date, or someone they have feelings for? Couples talk about daily life, plans, food, work and feelings.",
}

func main() {
	out := flag.String("out", "internal/themefit/theme_fit.json", "出力先")
	rankPath := flag.String("rank", "../../scripts/corpus/freq_rank_top10000.json", "freq_rank_top10000.json")
	conc := flag.Int("c", 12, "同時実行数")
	neutral := flag.String("neutral", "", "API を呼ばず、表からテーマを選ばない語の一覧（Go ファイル）をここへ書き出す")
	flag.Parse()

	if *neutral != "" {
		if err := writeNeutral(*out, *neutral); err != nil {
			log.Fatal(err)
		}
		return
	}

	raw, err := os.ReadFile(*rankPath)
	if err != nil {
		log.Fatal(err)
	}
	var rank map[string]int
	if err := json.Unmarshal(raw, &rank); err != nil {
		log.Fatal(err)
	}
	words := make([]string, 0, len(rank))
	for w := range rank {
		words = append(words, w)
	}
	sort.Slice(words, func(i, j int) bool { return rank[words[i]] < rank[words[j]] })

	ctx := context.Background()
	key, err := secrets.Get(ctx, "gemini-api-key")
	if err != nil {
		log.Fatal(err)
	}
	g := &quality.Gemini{APIKey: key}

	// 一般のテーマは state に英語ラベルを並べ、問いから `topics.tN` で指す。
	topics := sentence.Topics
	labels := map[string]string{}
	general := map[string]string{}
	for i, t := range topics {
		if _, ok := sceneQuestions[t]; ok {
			continue
		}
		id := fmt.Sprintf("t%d", i)
		labels[id] = sentence.TopicLabelEN(t)
		general[id] = fmt.Sprintf(topicQuestion, id)
	}
	scene := map[string]string{}
	for i, t := range topics {
		if q, ok := sceneQuestions[t]; ok {
			scene[fmt.Sprintf("t%d", i)] = q
		}
	}

	scores := make(map[string][]int, len(words)) // []uint8 だと JSON が base64 になる
	var mu sync.Mutex
	sem := make(chan struct{}, *conc)
	var wg sync.WaitGroup
	failed := 0
	for n, w := range words {
		wg.Add(1)
		sem <- struct{}{}
		go func() {
			defer wg.Done()
			defer func() { <-sem }()
			in1, _ := json.Marshal(map[string]any{"key_word": w, "topics": labels})
			in2, _ := json.Marshal(map[string]any{"key_word": w})
			a, err1 := g.Ask(ctx, string(in1), general)
			b, err2 := g.Ask(ctx, string(in2), scene)
			mu.Lock()
			defer mu.Unlock()
			if err1 != nil || err2 != nil {
				failed++
				log.Printf("%s: %v %v", w, err1, err2)
				return
			}
			row := make([]int, len(topics))
			for i := range topics {
				id := fmt.Sprintf("t%d", i)
				p, ok := a[id]
				if !ok {
					p = b[id]
				}
				row[i] = int(math.Round(100 * p))
			}
			scores[w] = row
		}()
		if (n+1)%1000 == 0 {
			log.Printf("%d / %d", n+1, len(words))
		}
	}
	wg.Wait()
	if failed > 0 {
		log.Fatalf("%d 語で失敗。書き出さない", failed)
	}
	enc, err := json.Marshal(map[string]any{"topics": topics, "scores": scores})
	if err != nil {
		log.Fatal(err)
	}
	if err := os.WriteFile(*out, enc, 0o644); err != nil {
		log.Fatal(err)
	}
	log.Printf("wrote %s (%d 語)", *out, len(scores))
}
