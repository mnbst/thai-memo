// Command poolreview は例文プールの確認待ち（Firestore の pool_review）を扱う。
// pool-review スキルから使う。設計は docs/design_listening_playback.md「プールへの追加」。
//
//	list   直近の生成例文を確認待ちへ回してから（生成直後に入れ損ねた文を拾う）、
//	       確認待ち（pending）を JSON で書き出す。Artifact ページの元データ
//	apply  OK / NG の結果を反映する。OK は本番プールへ足し、NG は rejected
//
//	sample プールの未確認の文から無作為に選び、ネイティブ確認の表（CSV）を書き出す（native.go）
//	native 記入済みの表をプールへ反映する。OK は残す・FIX は置き換える・NG は外す
//	sheet  記入待ち（status=native）の表を書き出し直す
//
// apply・native は既定で dry run。-write で書く。
// お手本の音声は先に作らない。再生されたときに getSentenceAudio が作る（2026-10-21）。
//
//	GCLOUD_PROJECT=thai-memo-67139 go run ./cmd/poolreview list -out /tmp/pending.json
//	GCLOUD_PROJECT=thai-memo-67139 go run ./cmd/poolreview apply -in /tmp/decisions.json -write
//
// decisions.json は {"ok": [doc ID...], "ng": [doc ID...], "fix": {doc ID: {...}}}。
// fix は OK の文の直し（sentence と同じ形の一部。書いたキーだけ差し替える）。
// 直した文をプールへ入れ、元の文は sentence に、直した文は sentence_fixed に残す。
package main

import (
	"context"
	"encoding/json"
	"errors"
	"flag"
	"fmt"
	"log"
	"os"
	"sort"
	"time"

	"cloud.google.com/go/firestore"
	"cloud.google.com/go/storage"

	function "github.com/mnbst/thai-memo/functions/go"
	"github.com/mnbst/thai-memo/functions/go/internal/lang"
	"github.com/mnbst/thai-memo/functions/go/internal/poolreview"
	"github.com/mnbst/thai-memo/functions/go/internal/sentence"
	"github.com/mnbst/thai-memo/functions/go/internal/uvm"
)

func main() {
	if len(os.Args) < 2 {
		log.Fatal("usage: poolreview list|apply|sample|native|sheet|codex [flags]")
	}
	project := os.Getenv("GCLOUD_PROJECT")
	if project == "" {
		log.Fatal("GCLOUD_PROJECT が未設定")
	}
	ctx := context.Background()
	cmd, args := os.Args[1], os.Args[2:]
	var err error
	switch cmd {
	case "list":
		err = runList(ctx, project, args)
	case "apply":
		err = runApply(ctx, project, args)
	case "sample":
		err = runSample(ctx, project, args)
	case "native":
		err = runNative(ctx, project, args)
	case "sheet":
		err = runSheet(ctx, project, args)
	case "codex":
		err = runCodex(ctx, project, args)
	default:
		err = fmt.Errorf("不明なサブコマンド %q", cmd)
	}
	if err != nil {
		log.Fatal(err)
	}
}

// item は確認待ちの1件（list の出力）。
type item struct {
	ID       string         `json:"id" firestore:"-"`
	Tier     string         `json:"tier" firestore:"tier"`
	Lang     string         `json:"lang" firestore:"lang"`
	Source   string         `json:"source" firestore:"source"`
	QueuedAt time.Time      `json:"queued_at" firestore:"queued_at"`
	Judge    string         `json:"judge" firestore:"judge"` // 生成時の判定: ok / ng / none
	Quality  map[string]any `json:"quality,omitempty" firestore:"quality"`
	Sentence map[string]any `json:"sentence" firestore:"sentence"`
	// Difficulty はこの文が出る人に向けた、生成と同じ難易度指定（書き出し時に付ける）。
	Difficulty *poolreview.Difficulty `json:"difficulty,omitempty" firestore:"-"`
}

// codexInput は Codex に渡す1件（codex_native_prompt.txt の INPUT）。
// 場面（scene・context）は丸ごと渡し、表示しない抽選値の timeFrame と shot_id、judge の所見は外す。
type codexInput struct {
	ID         string                `json:"id"`
	Lang       string                `json:"lang"`
	Sentence   map[string]any        `json:"sentence"`
	Difficulty poolreview.Difficulty `json:"difficulty"`
}

func newCodexInput(it item) codexInput {
	s := make(map[string]any, len(it.Sentence))
	for k, v := range it.Sentence {
		if k != "shot_id" {
			s[k] = v
		}
	}
	if c, ok := s["context"].(map[string]any); ok {
		cc := make(map[string]any, len(c))
		for k, v := range c {
			if k != "timeFrame" {
				cc[k] = v
			}
		}
		s["context"] = cc
	}
	return codexInput{ID: it.ID, Lang: it.Lang, Sentence: s, Difficulty: *it.Difficulty}
}

// keyWordOf は sentence の map から key_word を取り出す。
func keyWordOf(s map[string]any) string {
	kw, _ := s["key_word"].(string)
	return kw
}

func runList(ctx context.Context, project string, args []string) error {
	fs := flag.NewFlagSet("list", flag.ExitOnError)
	out := fs.String("out", "", "書き出す JSON のパス")
	codexIn := fs.String("codex-in", "", "Codex に渡す INPUT（{items:[{id,lang,sentence,difficulty}]}）の書き出し先")
	window := fs.Duration("window", 48*time.Hour, "先に確認待ちへ回す生成例文の範囲（0 で回さない）")
	fs.Parse(args)
	if *out == "" {
		return errors.New("-out が必要")
	}
	db, err := firestore.NewClient(ctx, project)
	if err != nil {
		return err
	}
	defer db.Close()
	if *window > 0 {
		if err := function.QueueRecentForReview(ctx, db, *window); err != nil {
			return fmt.Errorf("確認待ちへ回せない: %w", err)
		}
	}
	docs, err := db.Collection(poolreview.Collection).
		Where("status", "==", poolreview.StatusPending).Documents(ctx).GetAll()
	if err != nil {
		return err
	}
	rank, err := uvm.GetFreqRank(ctx, project)
	if err != nil {
		return err
	}
	items := make([]item, 0, len(docs))
	for _, d := range docs {
		var it item
		if err := d.DataTo(&it); err != nil {
			return fmt.Errorf("%s: %w", d.Ref.ID, err)
		}
		it.ID = d.Ref.ID
		diff := poolreview.DifficultyFor(rank, keyWordOf(it.Sentence))
		it.Difficulty = &diff
		items = append(items, it)
	}
	sort.Slice(items, func(i, j int) bool { return items[i].QueuedAt.Before(items[j].QueuedAt) })
	data, err := json.MarshalIndent(items, "", " ")
	if err != nil {
		return err
	}
	log.Printf("pending=%d → %s", len(items), *out)
	if err := os.WriteFile(*out, data, 0o644); err != nil {
		return err
	}
	if *codexIn == "" {
		return nil
	}
	in := struct {
		Items []codexInput `json:"items"`
	}{Items: make([]codexInput, 0, len(items))}
	for _, it := range items {
		in.Items = append(in.Items, newCodexInput(it))
	}
	b, err := json.MarshalIndent(in, "", " ")
	if err != nil {
		return err
	}
	log.Printf("codex input=%d → %s", len(in.Items), *codexIn)
	return os.WriteFile(*codexIn, b, 0o644)
}

func runApply(ctx context.Context, project string, args []string) error {
	fs := flag.NewFlagSet("apply", flag.ExitOnError)
	in := fs.String("in", "", `{"ok": [...], "ng": [...]} の JSON`)
	write := fs.Bool("write", false, "書く（既定は dry run）")
	fs.Parse(args)
	raw, err := os.ReadFile(*in)
	if err != nil {
		return err
	}
	var dec struct {
		OK  []string                  `json:"ok"`
		NG  []string                  `json:"ng"`
		Fix map[string]map[string]any `json:"fix"`
	}
	if err := json.Unmarshal(raw, &dec); err != nil {
		return err
	}
	okSet := map[string]bool{}
	for _, id := range dec.OK {
		okSet[id] = true
	}
	for _, id := range dec.NG {
		if okSet[id] {
			return fmt.Errorf("%s が OK と NG の両方にある", id)
		}
	}
	for id := range dec.Fix {
		if !okSet[id] {
			return fmt.Errorf("%s は fix があるのに OK にない", id)
		}
	}

	db, err := firestore.NewClient(ctx, project)
	if err != nil {
		return err
	}
	defer db.Close()
	col := db.Collection(poolreview.Collection)

	// 確認待ちのものだけを読む。確認済み（古い結果の流し直し）は飛ばす。
	pending := func(id string) (*firestore.DocumentSnapshot, error) {
		snap, err := col.Doc(id).Get(ctx)
		if err != nil {
			return nil, fmt.Errorf("%s: %w", id, err)
		}
		if st, _ := snap.Data()["status"].(string); st != poolreview.StatusPending {
			log.Printf("skip %s: status=%s", id, st)
			return nil, nil
		}
		return snap, nil
	}

	// OK の文をプールごとに束ねる。
	byPool := map[string][]sentence.Sentence{}
	var okSnaps, ngSnaps []*firestore.DocumentSnapshot
	fixed := map[string]map[string]any{}
	normalized := 0
	var rank uvm.FreqRank // 直しでタイ語を変えた文があるときだけ読む
	for _, id := range dec.OK {
		snap, err := pending(id)
		if err != nil {
			return err
		}
		if snap == nil {
			continue
		}
		var it item
		if err := snap.DataTo(&it); err != nil {
			return fmt.Errorf("%s: %w", id, err)
		}
		l, ok := lang.Parse(it.Lang)
		if !ok {
			return fmt.Errorf("%s: lang %q", id, it.Lang)
		}
		s, err := poolreview.ApplyFix(it.Sentence, dec.Fix[id])
		if err != nil {
			return fmt.Errorf("%s: %w", id, err)
		}
		// 直しに混じったタガーに無い品詞（文末詞・受益標識 等）はタガーの品詞に揃える。
		n, err := sentence.NormalizePOS(&s, poolreview.PoolLabels(it.Tier, l))
		if err != nil {
			return fmt.Errorf("%s: %w", id, err)
		}
		normalized += n
		if _, ok := dec.Fix[id]["thai_text"]; ok {
			if rank == nil {
				if rank, err = uvm.GetFreqRank(ctx, project); err != nil {
					return err
				}
			}
			if w := poolreview.LengthWarning(rank, s); w != "" {
				log.Printf("warn %s: %s", id, w)
			}
		}
		if dec.Fix[id] != nil {
			// Sentence は json タグしか持たないので、Firestore へは JSON の形の map で書く。
			b, _ := json.Marshal(s)
			var m map[string]any
			if err := json.Unmarshal(b, &m); err != nil {
				return fmt.Errorf("%s: %w", id, err)
			}
			fixed[snap.Ref.ID] = m
		}
		name := sentence.PoolObjectFor(it.Tier, l)
		byPool[name] = append(byPool[name], s)
		okSnaps = append(okSnaps, snap)
	}
	for _, id := range dec.NG {
		snap, err := pending(id)
		if err != nil {
			return err
		}
		if snap != nil {
			ngSnaps = append(ngSnaps, snap)
		}
	}
	for name, ss := range byPool {
		log.Printf("ok: %s +%d", name, len(ss))
	}
	log.Printf("fixed: %d", len(fixed))
	log.Printf("pos normalized: %d 語", normalized)
	log.Printf("ng: %d", len(ngSnaps))
	if !*write {
		log.Print("dry run（-write で書く）")
		return nil
	}

	gcs, err := storage.NewClient(ctx)
	if err != nil {
		return err
	}
	defer gcs.Close()
	poolBucket := gcs.Bucket(project + "-uvm-data")

	// プールへ足してから状態を書く。途中で落ちても OK の文は pending のまま残り、
	// やり直せば重複なく足される（MergePool が thai_text で重複を飛ばす）。
	for name, ss := range byPool {
		added, err := poolreview.AppendPool(ctx, poolBucket, name, ss)
		if err != nil {
			return fmt.Errorf("%s: %w", name, err)
		}
		log.Printf("pool %s added=%d", name, added)
	}
	// 読んだときから変わっていない doc だけを書き換える（並行して流した apply と食い違わない）。
	now := time.Now()
	mark := func(snaps []*firestore.DocumentSnapshot, st string) error {
		for _, snap := range snaps {
			ups := []firestore.Update{
				{Path: "status", Value: st},
				{Path: "reviewed_at", Value: now},
			}
			if s, ok := fixed[snap.Ref.ID]; ok {
				ups = append(ups, firestore.Update{Path: "sentence_fixed", Value: s})
			}
			if _, err := snap.Ref.Update(ctx, ups, firestore.LastUpdateTime(snap.UpdateTime)); err != nil {
				return fmt.Errorf("%s: %w", snap.Ref.ID, err)
			}
		}
		return nil
	}
	if err := mark(okSnaps, poolreview.StatusApproved); err != nil {
		return err
	}
	if err := mark(ngSnaps, poolreview.StatusRejected); err != nil {
		return err
	}
	log.Printf("approved=%d rejected=%d", len(okSnaps), len(ngSnaps))
	return nil
}
