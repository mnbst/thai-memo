package main

// プールに前からある文（確認待ちを通っていない文）を、Codex の判定どおりに直す・外す。
// ネイティブの表を通さない。
//
//	GCLOUD_PROJECT=thai-memo-prod go run ./cmd/poolreview sample -cands 20000 -out $S/cands.json
//	（Codex が cands.json を判定 → $S/judged.json）
//	GCLOUD_PROJECT=thai-memo-prod go run ./cmd/poolreview codex -in $S/cands.json -judged $S/judged.json [-skip $S/skip.json] [-write]
//
// OK はそのまま（確認済みの印だけ付ける）、FIX は直した文でプールを置き換え、NG はプールから外す。
// 確認待ちには reviewer=codex で approved / rejected として残す（同じ文を次の候補に出さない）。

import (
	"context"
	"encoding/json"
	"errors"
	"flag"
	"fmt"
	"log"
	"os"
	"time"

	"cloud.google.com/go/firestore"
	"cloud.google.com/go/storage"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"

	"github.com/mnbst/thai-memo/functions/go/internal/lang"
	"github.com/mnbst/thai-memo/functions/go/internal/poolreview"
	"github.com/mnbst/thai-memo/functions/go/internal/sentence"
	"github.com/mnbst/thai-memo/functions/go/internal/uvm"
)

func runCodex(ctx context.Context, project string, args []string) error {
	fs := flag.NewFlagSet("codex", flag.ExitOnError)
	in := fs.String("in", "", "候補の JSON（sample -cands の出力）")
	judgedPath := fs.String("judged", "", `Codex の判定 {"results":[{id,verdict,reason,fix}]}`)
	skipPath := fs.String("skip", "", `当てない id の JSON 配列（直しが崩れている等。未確認のまま残る）`)
	write := fs.Bool("write", false, "書く（既定は dry run）")
	fs.Parse(args)
	if *in == "" || *judgedPath == "" {
		return errors.New("-in と -judged が必要")
	}

	var cf candFile
	raw, err := os.ReadFile(*in)
	if err != nil {
		return err
	}
	if err := json.Unmarshal(raw, &cf); err != nil {
		return err
	}
	l, ok := lang.Parse(cf.Lang)
	if !ok {
		return fmt.Errorf("lang %q", cf.Lang)
	}
	name := sentence.PoolObjectFor(cf.Tier, l)
	judged, err := poolreview.ReadJudged(*judgedPath)
	if err != nil {
		return err
	}
	rank, err := uvm.GetFreqRank(ctx, project)
	if err != nil {
		return err
	}
	skip := map[string]bool{}
	if *skipPath != "" {
		b, err := os.ReadFile(*skipPath)
		if err != nil {
			return err
		}
		var ids []string
		if err := json.Unmarshal(b, &ids); err != nil {
			return err
		}
		for _, id := range ids {
			skip[id] = true
		}
	}

	type mark struct {
		id     string
		orig   sentence.Sentence
		j      poolreview.Judged
		status string
		fixed  map[string]any
	}
	var marks []mark
	e := poolreview.PoolEdit{Replace: map[string]sentence.Sentence{}, Remove: map[string]bool{}}
	var nOK, nFix, nSurface, nNG, nMissing, nSkip, nBroken int
	for _, c := range cf.Items {
		j, ok := judged[c.ID]
		if !ok {
			nMissing++
			continue
		}
		if skip[c.ID] {
			nSkip++
			continue
		}
		switch j.Verdict {
		case poolreview.VerdictOK:
			// 学習語が複合語の一部にしか無い文は、確認クイズを作れないので外す。
			if c.Sentence.KeyWord != "" && !poolreview.KeyWordBlankable(c.Sentence) {
				log.Printf("学習語が1語でない %s: key_word=%s", c.ID, c.Sentence.KeyWord)
				nNG++
				e.Remove[c.Sentence.ThaiText] = true
				marks = append(marks, mark{id: c.ID, orig: c.Sentence, j: j, status: poolreview.StatusRejected})
				continue
			}
			nOK++
			marks = append(marks, mark{id: c.ID, orig: c.Sentence, j: j, status: poolreview.StatusApproved})
		case poolreview.VerdictNG:
			nNG++
			e.Remove[c.Sentence.ThaiText] = true
			marks = append(marks, mark{id: c.ID, orig: c.Sentence, j: j, status: poolreview.StatusRejected})
		case poolreview.VerdictFix:
			fixed, err := poolreview.FixedSentence(c.Sentence, j.Fix)
			if err == nil {
				_, err = sentence.NormalizePOS(&fixed, poolreview.PoolLabels(cf.Tier, l))
			}
			if err != nil {
				log.Printf("崩れた直し %s: %v", c.ID, err)
				nBroken++
				continue
			}
			m, err := poolreview.SentenceMap(fixed)
			if err != nil {
				return err
			}
			nFix++
			if poolreview.SurfaceChanged(c.Sentence, j.Fix) {
				nSurface++
			}
			if _, ok := j.Fix["thai_text"]; ok {
				if w := poolreview.LengthWarning(rank, fixed); w != "" {
					log.Printf("warn %s: %s", c.ID, w)
				}
			}
			e.Replace[c.Sentence.ThaiText] = fixed
			marks = append(marks, mark{id: c.ID, orig: c.Sentence, j: j, status: poolreview.StatusApproved, fixed: m})
		}
	}
	log.Printf("%s: OK=%d FIX=%d（タイ語・訳を変える %d）NG=%d／判定なし %d・飛ばす %d・崩れた直し %d（未確認のまま残す）",
		name, nOK, nFix, nSurface, nNG, nMissing, nSkip, nBroken)
	if nBroken > 0 && *write {
		return fmt.Errorf("崩れた直しが %d 本（-skip で外すか judged を直す）", nBroken)
	}
	if !*write {
		log.Print("dry run（-write で書く）")
		return nil
	}

	gcs, err := storage.NewClient(ctx)
	if err != nil {
		return err
	}
	defer gcs.Close()
	now := time.Now()
	// プールを先に直す。状態を書く前に落ちても、流し直せば同じ結果になる。
	rep, rem, miss, err := poolreview.EditPool(ctx, gcs.Bucket(project+"-uvm-data"), name, e, now)
	if err != nil {
		return fmt.Errorf("%s: %w", name, err)
	}
	log.Printf("pool %s replaced=%d removed=%d missing=%d", name, rep, rem, miss)

	db, err := firestore.NewClient(ctx, project)
	if err != nil {
		return err
	}
	defer db.Close()
	col := db.Collection(poolreview.Collection)
	bw := db.BulkWriter(ctx)
	type job struct {
		id  string
		job *firestore.BulkWriterJob
	}
	jobs := make([]job, 0, len(marks))
	for _, m := range marks {
		sm, err := poolreview.SentenceMap(m.orig)
		if err != nil {
			return err
		}
		doc := map[string]any{
			"thai_text":     m.orig.ThaiText,
			"sentence":      sm,
			"tier":          cf.Tier,
			"lang":          cf.Lang,
			"source":        poolreview.NativeSource(name),
			"status":        m.status,
			"queued_at":     now,
			"reviewed_at":   now,
			"reviewer":      "codex",
			"codex_verdict": m.j.Verdict,
			"codex_reason":  m.j.Reason,
		}
		if len(m.j.Fix) > 0 {
			doc["codex_fix"] = m.j.Fix
		}
		if m.fixed != nil {
			doc["sentence_fixed"] = m.fixed
		}
		j, err := bw.Create(col.Doc(m.id), doc)
		if err != nil {
			return fmt.Errorf("%s: %w", m.id, err)
		}
		jobs = append(jobs, job{m.id, j})
	}
	bw.End()
	created, exists := 0, 0
	for _, j := range jobs {
		if _, err := j.job.Results(); err != nil {
			if status.Code(err) == codes.AlreadyExists {
				exists++
				continue
			}
			return fmt.Errorf("%s: %w", j.id, err)
		}
		created++
	}
	log.Printf("確認済みにした %d 本（既にあった %d 本）", created, exists)
	return nil
}
