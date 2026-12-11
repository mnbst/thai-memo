// Command poolrepron は GCS の例文プールの読み（pronunciation）を今の読み変換で付け直す。
// プールの文は入ったときの読みのまま保存されるので、読み変換を直しても既存の文は変わらない。
//
// -syllables を付けると音節（syllables）も今の音節分割で付け直す。-exact は -match と語全体が一致するときだけ。
//
// 付け直すのは -match の文字列を含む語だけ。語の読みと、文の読みのうちその語にあたる
// 区切り（空白区切りで語と同じ位置）を書き換える。位置が合わない文は飛ばして報告する。
//
// 既定は dry run。-write で <name>.bak-YYYYMMDD-HHMMSS-repron に写してから、読んだ版のまま
// 変わっていないときだけ書き戻す。
//
//	GCLOUD_PROJECT=thai-memo-prod go run ./cmd/poolrepron -object corpus_pool_ja.json -match ภูมิ
//	GCLOUD_PROJECT=thai-memo-prod go run ./cmd/poolrepron -object corpus_pool_ja.json -match ภูมิ -write
package main

import (
	"context"
	"encoding/json"
	"flag"
	"fmt"
	"io"
	"log"
	"os"
	"reflect"
	"strings"
	"time"

	"cloud.google.com/go/storage"

	"github.com/mnbst/thai-memo/functions/go/internal/sentence"
	"github.com/mnbst/thai-memo/functions/go/internal/thainlp"
)

type change struct {
	ThaiText string `json:"thai_text"`
	Word     string `json:"word"`
	Old      string `json:"old"`
	New      string `json:"new"`
}

// resyl は match にあたる語の音節を付け直し、変えた語を返す。音節は語ごとなので文の位置合わせは要らない。
func resyl(pool []sentence.Sentence, match []string, exact bool) ([]change, error) {
	changes := []change{}
	for n := range pool {
		s := &pool[n]
		for i := range s.WordBreakdown {
			w := &s.WordBreakdown[i]
			if !matches(w.Word, match, exact) {
				continue
			}
			syl, err := thainlp.SegmentSyllables(w.Word)
			if err != nil {
				return nil, fmt.Errorf("%s: %w", w.Word, err)
			}
			if len(syl) == 0 || reflect.DeepEqual(syl, w.Syllables) {
				continue
			}
			changes = append(changes, change{s.ThaiText, w.Word, strings.Join(w.Syllables, "|"), strings.Join(syl, "|")})
			w.Syllables = syl
		}
	}
	return changes, nil
}

func matches(word string, match []string, exact bool) bool {
	if !exact {
		return containsAny(word, match)
	}
	for _, m := range match {
		if word == m {
			return true
		}
	}
	return false
}

// repron は match を含む語の読みを付け直し、変えた語と、文の読みの位置が合わず飛ばした文を返す。
func repron(pool []sentence.Sentence, match []string, exact bool) ([]change, []string, error) {
	changes := []change{}
	skipped := []string{}
	for n := range pool {
		s := &pool[n]
		tokens := strings.Split(s.Pronunciation, " ")
		aligned := len(tokens) == len(s.WordBreakdown)
		var pending []change
		newTokens := append([]string{}, tokens...)
		ok := true
		for i := range s.WordBreakdown {
			w := &s.WordBreakdown[i]
			if !matches(w.Word, match, exact) {
				continue
			}
			p, err := thainlp.ThaiToPronunciation(w.Word)
			if err != nil {
				return nil, nil, fmt.Errorf("%s: %w", w.Word, err)
			}
			if p == "" || p == w.Pronunciation {
				continue
			}
			if !aligned || tokens[i] != w.Pronunciation {
				ok = false
				break
			}
			newTokens[i] = p
			pending = append(pending, change{s.ThaiText, w.Word, w.Pronunciation, p})
		}
		if !ok {
			skipped = append(skipped, s.ThaiText)
			continue
		}
		if len(pending) == 0 {
			continue
		}
		for _, c := range pending {
			for i := range s.WordBreakdown {
				if s.WordBreakdown[i].Word == c.Word && s.WordBreakdown[i].Pronunciation == c.Old {
					s.WordBreakdown[i].Pronunciation = c.New
				}
			}
		}
		s.Pronunciation = strings.Join(newTokens, " ")
		changes = append(changes, pending...)
	}
	return changes, skipped, nil
}

func containsAny(s string, subs []string) bool {
	for _, x := range subs {
		if strings.Contains(s, x) {
			return true
		}
	}
	return false
}

// sameJSON は 2 つの JSON が同じ内容か。型に無い項目が書き戻しで落ちないことを確かめる。
func sameJSON(a, b []byte) (bool, error) {
	var x, y any
	if err := json.Unmarshal(a, &x); err != nil {
		return false, err
	}
	if err := json.Unmarshal(b, &y); err != nil {
		return false, err
	}
	return reflect.DeepEqual(x, y), nil
}

func main() {
	objName := flag.String("object", "", "GCS のプール（例: corpus_pool_ja.json）")
	matchFlag := flag.String("match", "", "付け直す語に含まれる文字列（カンマ区切り。例: ภูมิ）")
	out := flag.String("out", "", "変える語を書き出す JSON")
	write := flag.Bool("write", false, "GCS へ書き戻す（バックアップを取ってから）")
	syllables := flag.Bool("syllables", false, "音節も付け直す")
	exact := flag.Bool("exact", false, "-match と語全体が一致するときだけ付け直す")
	flag.Parse()

	var match []string
	for _, m := range strings.Split(*matchFlag, ",") {
		if m != "" {
			match = append(match, m)
		}
	}
	if *objName == "" || len(match) == 0 {
		log.Fatal("-object と -match が必要")
	}
	project := os.Getenv("GCLOUD_PROJECT")
	if project == "" {
		log.Fatal("GCLOUD_PROJECT が未設定")
	}

	ctx := context.Background()
	client, err := storage.NewClient(ctx)
	if err != nil {
		log.Fatal(err)
	}
	defer client.Close()
	bucket := client.Bucket(project + "-uvm-data")
	obj := bucket.Object(*objName)
	attrs, err := obj.Attrs(ctx)
	if err != nil {
		log.Fatal(err)
	}
	r, err := obj.Generation(attrs.Generation).NewReader(ctx)
	if err != nil {
		log.Fatal(err)
	}
	raw, err := io.ReadAll(r)
	r.Close()
	if err != nil {
		log.Fatal(err)
	}
	var pool []sentence.Sentence
	if err := json.Unmarshal(raw, &pool); err != nil {
		log.Fatal(err)
	}
	// 付け直す前に、読み書きだけで内容が変わらないことを確かめる。
	before, err := json.Marshal(pool)
	if err != nil {
		log.Fatal(err)
	}
	if same, err := sameJSON(raw, before); err != nil || !same {
		log.Fatalf("%s は読み書きで内容が変わる（書き戻さない）: %v", *objName, err)
	}

	changes, skipped, err := repron(pool, match, *exact)
	if err != nil {
		log.Fatal(err)
	}
	if *syllables {
		sc, err := resyl(pool, match, *exact)
		if err != nil {
			log.Fatal(err)
		}
		for i := range sc {
			sc[i].Word += "（音節）"
		}
		changes = append(changes, sc...)
	}
	counts := map[string]int{}
	for _, c := range changes {
		counts[c.Word+" "+c.Old+" → "+c.New]++
	}
	fmt.Printf("%s: %d文のうち %d語を変える（位置が合わず飛ばした文 %d）\n", *objName, len(pool), len(changes), len(skipped))
	for k, n := range counts {
		fmt.Printf("%6d  %s\n", n, k)
	}
	for _, t := range skipped {
		fmt.Printf("  飛ばした: %s\n", t)
	}
	if *out != "" {
		b, err := json.MarshalIndent(changes, "", " ")
		if err != nil {
			log.Fatal(err)
		}
		if err := os.WriteFile(*out, b, 0o644); err != nil {
			log.Fatal(err)
		}
	}
	if !*write || len(changes) == 0 {
		return
	}

	backup := fmt.Sprintf("%s.bak-%s-repron", *objName, time.Now().Format("20060102-150405"))
	if _, err := bucket.Object(backup).CopierFrom(obj.Generation(attrs.Generation)).Run(ctx); err != nil {
		log.Fatalf("バックアップに失敗（書き戻さない）: %v", err)
	}
	data, err := json.Marshal(pool)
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
		log.Fatalf("書き戻しに失敗（読んだ後に別の処理が書いた可能性）: %v", err)
	}
	fmt.Printf("書き戻した（バックアップ: %s）\n", backup)
}
