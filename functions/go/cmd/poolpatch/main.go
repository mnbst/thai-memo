// Command poolpatch は GCS の例文プールの文を直す・外す・足す。
//
// patch.json は
//
//	{"replace": {直す前の thai_text: プールの1件...}, "remove": [thai_text...], "add": [プールの1件...]}
//
// 直しは必ず replace に書く。直す前と後の対応を確認（poolreview）と同じ形で
// pool_review に残し、直す前の文を持つ人への出し直しで直した文を出せるようにする。
// remove と add に分けると対応が残らないので、同じ key_word の組はエラーにする。
// 外した文は rejected、足した文は approved で残す。
//
// 直した文・足す文は poolreview と同じ検査（CheckFixed）を通し、品詞をタガーの品詞に揃える。
// 既定は dry run。-write でバックアップを取ってから、読んだ版のまま書き戻す
// （間に別の書き込みがあれば失敗する）。
//
//	GCLOUD_PROJECT=thai-memo-prod go run ./cmd/poolpatch -patch patch.json [-write]
package main

import (
	"context"
	"encoding/json"
	"flag"
	"fmt"
	"log"
	"os"
	"time"

	"cloud.google.com/go/firestore"
	"cloud.google.com/go/storage"

	"github.com/mnbst/thai-memo/functions/go/internal/lang"
	"github.com/mnbst/thai-memo/functions/go/internal/poolreview"
	"github.com/mnbst/thai-memo/functions/go/internal/sentence"
	"github.com/mnbst/thai-memo/functions/go/internal/uvm"
)

type patch struct {
	Replace map[string]sentence.Sentence `json:"replace"`
	Remove  []string                     `json:"remove"`
	Add     []sentence.Sentence          `json:"add"`
	// Mark は残す文に付ける確認の印（thai_text → Reviewed の値）。
	Mark map[string]string `json:"mark"`
}

func main() {
	langCode := flag.String("lang", "ja", "プールの言語（ja / en）")
	tier := flag.String("tier", "premium", "プールのティア（premium / free）")
	patchPath := flag.String("patch", "", "外す文・足す文の JSON")
	write := flag.Bool("write", false, "GCS へ書き戻す（バックアップを取ってから）")
	flag.Parse()

	l, ok := lang.Parse(*langCode)
	if !ok {
		log.Fatalf("-lang %q は ja / en のどちらか", *langCode)
	}
	project := os.Getenv("GCLOUD_PROJECT")
	if project == "" || *patchPath == "" {
		log.Fatal("GCLOUD_PROJECT と -patch が要る")
	}
	raw, err := os.ReadFile(*patchPath)
	if err != nil {
		log.Fatal(err)
	}
	var p patch
	if err := json.Unmarshal(raw, &p); err != nil {
		log.Fatalf("%s の JSON 解析に失敗: %v", *patchPath, err)
	}
	labels := poolreview.PoolLabels(*tier, l)
	check := func(s *sentence.Sentence) {
		if _, err := sentence.NormalizePOS(s, labels); err != nil {
			log.Fatalf("%s: %v", s.ThaiText, err)
		}
		if err := poolreview.CheckFixed(*s); err != nil {
			log.Fatalf("%s: %v", s.ThaiText, err)
		}
	}
	for i := range p.Add {
		check(&p.Add[i])
	}
	for t, s := range p.Replace {
		check(&s)
		p.Replace[t] = s
	}

	ctx := context.Background()
	// 直した文・足す文の語数を、生成と同じ難易度の上限と比べて知らせる（止めない）。
	rank, err := uvm.GetFreqRank(ctx, project)
	if err != nil {
		log.Fatal(err)
	}
	for _, s := range p.Add {
		if w := poolreview.LengthWarning(rank, s); w != "" {
			log.Printf("warn: %s", w)
		}
	}
	for before, s := range p.Replace {
		if s.ThaiText != before {
			if w := poolreview.LengthWarning(rank, s); w != "" {
				log.Printf("warn: %s", w)
			}
		}
	}
	client, err := storage.NewClient(ctx)
	if err != nil {
		log.Fatal(err)
	}
	defer client.Close()
	bucket := client.Bucket(project + "-uvm-data")
	name := sentence.PoolObjectFor(*tier, l)
	obj := bucket.Object(name)
	attrs, err := obj.Attrs(ctx)
	if err != nil {
		log.Fatalf("%s を読めない: %v", name, err)
	}
	r, err := obj.Generation(attrs.Generation).NewReader(ctx)
	if err != nil {
		log.Fatal(err)
	}
	var pool []sentence.Sentence
	err = json.NewDecoder(r).Decode(&pool)
	r.Close()
	if err != nil {
		log.Fatalf("%s の JSON 解析に失敗: %v", name, err)
	}

	edit := poolreview.PoolEdit{Replace: p.Replace, Remove: map[string]bool{}}
	for _, t := range p.Remove {
		if _, ok := p.Replace[t]; ok {
			log.Fatalf("replace と remove の両方にある: %s", t)
		}
		edit.Remove[t] = true
	}
	added := map[string]string{}
	for _, s := range p.Add {
		added[s.KeyWord] = s.ThaiText
	}
	found := map[string]bool{}
	marked := 0
	for i := range pool {
		s := &pool[i]
		found[s.ThaiText] = true
		if t, ok := added[s.KeyWord]; ok && edit.Remove[s.ThaiText] {
			log.Fatalf("同じ key_word %q を外して足している。直しなら replace に書く（別の文なら2回に分ける）: %s / %s",
				s.KeyWord, s.ThaiText, t)
		}
		if v, ok := p.Mark[s.ThaiText]; ok && s.Reviewed != v {
			s.Reviewed = v
			marked++
		}
		if fixed, ok := edit.Replace[s.ThaiText]; ok {
			if fixed.KeyWord != s.KeyWord {
				log.Fatalf("replace で key_word が変わる（%s → %s）: %s", s.KeyWord, fixed.KeyWord, s.ThaiText)
			}
			if fixed.Reviewed == "" {
				fixed.Reviewed = s.Reviewed
				edit.Replace[s.ThaiText] = fixed
			}
		}
	}
	records := poolreview.PatchRecords(pool, edit, p.Add)
	kept, replaced, removed, _ := poolreview.ApplyPoolEdit(pool, edit)
	if len(p.Mark) > 0 {
		fmt.Printf("印を付けた %d本（指定 %d）\n", marked, len(p.Mark))
	}
	for _, t := range p.Remove {
		if !found[t] {
			log.Printf("プールに無い（飛ばす）: %s", t)
		}
	}
	for t := range p.Replace {
		if !found[t] {
			log.Printf("プールに無い（飛ばす）: %s", t)
		}
	}
	merged, nAdded := poolreview.MergePool(kept, p.Add)
	fmt.Printf("%s: %d本 → %d本（直す %d・外す %d・足す %d・記録 %d）\n",
		name, len(pool), len(merged), replaced, removed, nAdded, len(records))
	if !*write {
		fmt.Println("dry run（-write で書く）")
		return
	}

	// 記録を先に書く。プールを先に書くと、記録で落ちたとき流し直しても直す前の文が
	// もう無く、対応が残らない。記録だけ先にあっても、直した文がプールに無いあいだは
	// 出し直しは変わらない。
	db, err := firestore.NewClient(ctx, project)
	if err != nil {
		log.Fatal(err)
	}
	defer db.Close()
	if err := poolreview.SaveRecords(ctx, db, *tier, l, name, records, time.Now()); err != nil {
		log.Fatalf("記録に失敗（プールは書いていない。流し直す）: %v", err)
	}

	backup := fmt.Sprintf("%s.bak-%s-patch", name, time.Now().Format("20060102-150405"))
	if _, err := bucket.Object(backup).CopierFrom(obj.Generation(attrs.Generation)).Run(ctx); err != nil {
		log.Fatalf("バックアップに失敗（書き戻さない）: %v", err)
	}
	data, err := json.Marshal(merged)
	if err != nil {
		log.Fatal(err)
	}
	w := obj.If(storage.Conditions{GenerationMatch: attrs.Generation}).NewWriter(ctx)
	w.ContentType = "application/json"
	if _, err := w.Write(data); err != nil {
		w.Close()
		log.Fatal(err)
	}
	if err := w.Close(); err != nil {
		log.Fatal(err)
	}
	fmt.Printf("書き戻した（バックアップ: %s）\n", backup)
}
