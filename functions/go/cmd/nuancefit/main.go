// Command nuancefit は、語の働き（wordnuance）を持つ語ごとに、場面合致の足切りを通った
// 全テーマの場面を、働きを渡す・渡さないの両方で採点し、どんなショットが紐づくかを比べる。
// 働きは SceneFit でない語にも渡す（良くなった語を SceneFit にする判断に使う）。
// 例文は生成しない（Decisions に場面の採点を聞くだけ）。
//
//	GCLOUD_PROJECT=thai-memo-prod go run ./cmd/nuancefit -out /tmp/nuancefit.json
//	GCLOUD_PROJECT=thai-memo-prod go run ./cmd/nuancefit -words ใจเย็น
//	GCLOUD_PROJECT=thai-memo-prod go run ./cmd/nuancefit -words ราย -dir ../../scripts/corpus  # 足したショットを上げる前に
package main

import (
	"context"
	"encoding/json"
	"flag"
	"fmt"
	"log"
	"math/rand"
	"os"
	"sort"
	"strings"

	"github.com/mnbst/thai-memo/functions/go/internal/embeddings"
	"github.com/mnbst/thai-memo/functions/go/internal/quality"
	"github.com/mnbst/thai-memo/functions/go/internal/secrets"
	"github.com/mnbst/thai-memo/functions/go/internal/sentence"
	"github.com/mnbst/thai-memo/functions/go/internal/themeshots"
	"github.com/mnbst/thai-memo/functions/go/internal/wordnuance"
)

type row struct {
	Word    string  `json:"word"`
	Topic   string  `json:"topic"`
	Scene   string  `json:"scene"`
	ShotID  string  `json:"shot_id"`
	Shot    string  `json:"shot"`
	Without float64 `json:"without"`
	With    float64 `json:"with"`
}

func main() {
	words := flag.String("words", "", "見る語（カンマ区切り）。空なら働きのある全語")
	out := flag.String("out", "", "全行の JSON の出力先")
	dir := flag.String("dir", "", "語・ショットの embedding を GCS でなくこのディレクトリから読む（ショットを足して上げる前に試す。例: ../../scripts/corpus）")
	flag.Parse()
	ctx := context.Background()
	key, err := secrets.Get(ctx, "gemini-api-key")
	if err != nil {
		log.Fatal(err)
	}
	asker := &quality.Gemini{APIKey: key}
	with := &themeshots.FitScorer{Asker: asker, AllNuance: true}
	without := &themeshots.FitScorer{Asker: asker, NoNuance: true}
	store := embeddings.Default
	if *dir != "" {
		if store, err = embeddings.LoadLocalShots(*dir); err != nil {
			log.Fatal(err)
		}
	}
	b := &themeshots.Builder{Ctx: ctx, Scenes: store, Tables: store, Rand: rand.New(rand.NewSource(1))}

	var targets []string
	if *words != "" {
		targets = strings.Split(*words, ",")
	} else {
		for _, e := range wordnuance.Entries {
			if e.Nuance != "" {
				targets = append(targets, e.Word)
			}
		}
	}
	var all []row
	for _, w := range targets {
		picks := b.PickScenes(w, sentence.Topics, sentence.SceneZPinned, 1000)
		if len(picks) == 0 {
			fmt.Printf("\n== %s: 足切りを通る場面なし\n", w)
			continue
		}
		s0, err := without.SceneFit(ctx, w, picks)
		if err != nil {
			log.Fatal(err)
		}
		s1, err := with.SceneFit(ctx, w, picks)
		if err != nil {
			log.Fatal(err)
		}
		rows := make([]row, len(picks))
		for i, p := range picks {
			rows[i] = row{w, p.Topic, p.Scene, p.ShotID, themeshots.ShotText(p), s0[i], s1[i]}
		}
		sort.Slice(rows, func(i, j int) bool { return rows[i].With > rows[j].With })
		n0, n1 := 0, 0
		for _, r := range rows {
			if r.Without >= sentence.SceneFitMin {
				n0++
			}
			if r.With >= sentence.SceneFitMin {
				n1++
			}
		}
		fmt.Printf("\n== %s: 候補 %d 場面、%.1f 以上 働きなし %d → 働きあり %d\n", w, len(rows), sentence.SceneFitMin, n0, n1)
		for _, r := range rows {
			mark := " "
			if (r.Without >= sentence.SceneFitMin) != (r.With >= sentence.SceneFitMin) {
				mark = "*"
			}
			fmt.Printf("%s %.2f→%.2f %s｜%s｜%s\n", mark, r.Without, r.With, r.ShotID, r.Scene, r.Shot)
		}
		all = append(all, rows...)
	}
	if *out != "" {
		raw, _ := json.MarshalIndent(all, "", "  ")
		if err := os.WriteFile(*out, raw, 0o644); err != nil {
			log.Fatal(err)
		}
	}
}
