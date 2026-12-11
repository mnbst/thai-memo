// Command usageeval は cmd/sample の出力（JSON）を本番の judge にかけ、文ごとの
// 閾値超えの観点と全観点の確率を書き出す。語ごとの用法の観点（quality.wordUsages）を
// 足す前後で同じ文を判定し、検出の差を見るのに使う。
//
//	go run ./cmd/usageeval -in sample.json -out scores.json
package main

import (
	"context"
	"encoding/json"
	"flag"
	"fmt"
	"log"
	"os"
	"strings"
	"sync"

	"github.com/mnbst/thai-memo/functions/go/internal/lang"
	"github.com/mnbst/thai-memo/functions/go/internal/quality"
	"github.com/mnbst/thai-memo/functions/go/internal/secrets"
	"github.com/mnbst/thai-memo/functions/go/internal/sentence"
)

type item struct {
	KeyWord string `json:"key_word"`
	*sentence.Sentence
}

type result struct {
	Index   int                `json:"index"`
	KeyWord string             `json:"key_word"`
	Thai    string             `json:"thai_text"`
	Hits    []string           `json:"hits"`
	Scores  map[string]float64 `json:"scores"`
	Err     string             `json:"error,omitempty"`
}

func main() {
	in := flag.String("in", "", "cmd/sample の出力 JSON")
	out := flag.String("out", "", "結果の JSON")
	conc := flag.Int("c", 5, "同時実行数")
	qPath := flag.String("questions", "", "語ごとの問いの JSON（{\"ID\": {\"word\", \"question\"}}）。指定時は judge の代わりに、その語を含む文へ問いだけを聞いて確率を出す")
	flag.Parse()
	if *in == "" || *out == "" {
		log.Fatal("-in と -out が要る")
	}
	raw, err := os.ReadFile(*in)
	if err != nil {
		log.Fatal(err)
	}
	var items []item
	if err := json.Unmarshal(raw, &items); err != nil {
		log.Fatal(err)
	}
	ctx := context.Background()
	if *qPath != "" {
		askAll(ctx, items, *qPath, *out, *conc)
		return
	}
	j, err := quality.NewJudge(ctx)
	if err != nil {
		log.Fatalf("judge を作れない: %v", err)
	}
	res := make([]result, len(items))
	sem := make(chan struct{}, *conc)
	var wg sync.WaitGroup
	for i, it := range items {
		res[i] = result{Index: i, KeyWord: it.KeyWord}
		if it.Sentence == nil || it.ThaiText == "" {
			res[i].Err = "文が無い"
			continue
		}
		res[i].Thai = it.ThaiText
		wg.Add(1)
		go func(i int, s *sentence.Sentence, kw string) {
			defer wg.Done()
			sem <- struct{}{}
			defer func() { <-sem }()
			words := make([]quality.Word, len(s.WordBreakdown))
			for k, w := range s.WordBreakdown {
				words[k] = quality.Word{Word: w.Word, Meaning: w.Meaning}
			}
			r, err := j.Review(ctx, []quality.Candidate{{
				SentenceID: fmt.Sprint(i), ThaiText: s.ThaiText, Pronunciation: s.Pronunciation,
				JapaneseTranslation: s.JapaneseTranslation, KeyWord: kw,
				UsageScenarios: str(s.Context, "usage_scenarios"), Topic: str(s.Context, "topic"),
				GenerationTier: "premium", Lang: lang.JA, Words: words,
			}})
			if err != nil {
				res[i].Err = err.Error()
				return
			}
			if len(r.Verdicts) > 0 {
				res[i].Hits = r.Verdicts[0].Hits
				res[i].Scores = r.Verdicts[0].Scores
			}
		}(i, it.Sentence, it.KeyWord)
	}
	wg.Wait()
	b, _ := json.MarshalIndent(res, "", " ")
	if err := os.WriteFile(*out, b, 0o644); err != nil {
		log.Fatal(err)
	}
	flagged := 0
	for _, r := range res {
		if len(r.Hits) > 0 {
			flagged++
		}
	}
	log.Printf("%d 文中 %d 文が不合格 → %s", len(res), flagged, *out)
}

func str(m map[string]any, k string) string {
	v, _ := m[k].(string)
	return v
}

// askAll は語ごとの問いを、その語を含む文にだけ聞く。閾値を選ぶために、合否でなく確率を残す。
func askAll(ctx context.Context, items []item, qPath, out string, conc int) {
	raw, err := os.ReadFile(qPath)
	if err != nil {
		log.Fatal(err)
	}
	// qs は 問いの ID（英数字）→ {word, question}。
	var qs map[string]struct {
		Word     string `json:"word"`
		Question string `json:"question"`
	}
	if err := json.Unmarshal(raw, &qs); err != nil {
		log.Fatal(err)
	}
	key, err := secrets.Get(ctx, "gemini-api-key")
	if err != nil {
		log.Fatal(err)
	}
	g := &quality.Gemini{APIKey: key}
	res := make([]result, len(items))
	sem := make(chan struct{}, conc)
	var wg sync.WaitGroup
	for i, it := range items {
		res[i] = result{Index: i, KeyWord: it.KeyWord}
		if it.Sentence == nil || it.ThaiText == "" {
			res[i].Err = "文が無い"
			continue
		}
		res[i].Thai = it.ThaiText
		ask := map[string]string{}
		for id, q := range qs {
			if strings.Contains(it.ThaiText, q.Word) {
				ask[id] = q.Question
			}
		}
		if len(ask) == 0 {
			continue
		}
		input, _ := json.Marshal(map[string]string{
			"thai_text": it.ThaiText, "japanese_translation": it.JapaneseTranslation,
			"key_word": it.KeyWord, "usage_scenarios": str(it.Context, "usage_scenarios"),
		})
		wg.Add(1)
		go func(i int, input string, ask map[string]string) {
			defer wg.Done()
			sem <- struct{}{}
			defer func() { <-sem }()
			p, err := g.Ask(ctx, "タイ語学習アプリの例文。`usage_scenarios` はその文を使う場面。\n"+input, ask)
			if err != nil {
				res[i].Err = err.Error()
				return
			}
			res[i].Scores = p
		}(i, string(input), ask)
	}
	wg.Wait()
	b, _ := json.MarshalIndent(res, "", " ")
	if err := os.WriteFile(out, b, 0o644); err != nil {
		log.Fatal(err)
	}
	log.Printf("%d 文の確率 → %s", len(res), out)
}
