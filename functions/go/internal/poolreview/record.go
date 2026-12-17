package poolreview

import (
	"context"
	"encoding/json"
	"fmt"
	"time"

	"cloud.google.com/go/firestore"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"

	"github.com/mnbst/thai-memo/functions/go/internal/lang"
	"github.com/mnbst/thai-memo/functions/go/internal/sentence"
)

// ReviewerPatch は cmd/poolpatch で直した・外した・足した記録の reviewer。
const ReviewerPatch = "poolpatch"

// Record はプールの文1本への直し。確認（cmd/poolreview）と同じ形で残す。
type Record struct {
	Orig sentence.Sentence
	// Fixed は直した文。外した・足しただけなら nil。
	Fixed  *sentence.Sentence
	Status string
}

// PatchRecords はプール pool への直し e と、足す文 add の記録を作る。
// プールに無い本文の直し・削除と、既にプールにある文の追加は記録しない（プールが変わらないため）。
func PatchRecords(pool []sentence.Sentence, e PoolEdit, add []sentence.Sentence) []Record {
	var out []Record
	exists := make(map[string]bool, len(pool))
	for _, s := range pool {
		exists[s.ThaiText] = true
		if e.Remove[s.ThaiText] {
			out = append(out, Record{Orig: s, Status: StatusRejected})
		} else if fixed, ok := e.Replace[s.ThaiText]; ok {
			out = append(out, Record{Orig: s, Fixed: &fixed, Status: StatusApproved})
		}
	}
	for _, s := range add {
		if !exists[s.ThaiText] {
			out = append(out, Record{Orig: s, Status: StatusApproved})
		}
	}
	return out
}

// SaveRecords は直しの記録を確認待ちのコレクションへ書く。name はプールのオブジェクト名。
//
// 既に doc があれば、生成元（source）や元の文は残して結果だけを更新する。
// 同じ記録を書き直しても結果は変わらないので、途中で落ちたら流し直せばよい。
func SaveRecords(
	ctx context.Context, db *firestore.Client, tier string, l lang.Lang, name string,
	records []Record, now time.Time,
) error {
	for _, r := range records {
		ref := db.Collection(Collection).Doc(ID(tier, l, r.Orig.ThaiText))
		result, err := r.result(now)
		if err != nil {
			return err
		}
		updates := make([]firestore.Update, 0, len(result)+1)
		for k, v := range result {
			updates = append(updates, firestore.Update{Path: k, Value: v})
		}
		if r.Fixed == nil && r.Status == StatusApproved {
			// 足した文そのものが正。前に別の文へ直した記録が残っていれば消す。
			updates = append(updates, firestore.Update{Path: "sentence_fixed", Value: firestore.Delete})
		}
		_, err = ref.Update(ctx, updates)
		if status.Code(err) == codes.NotFound {
			orig, merr := SentenceMap(r.Orig)
			if merr != nil {
				return merr
			}
			result["thai_text"] = r.Orig.ThaiText
			result["sentence"] = orig
			result["tier"] = tier
			result["lang"] = string(l)
			result["source"] = NativeSource(name)
			result["queued_at"] = now
			_, err = ref.Create(ctx, result)
		}
		if err != nil {
			return fmt.Errorf("%s: %w", r.Orig.ThaiText, err)
		}
	}
	return nil
}

// result は確認の結果として書く項目。
func (r Record) result(now time.Time) (map[string]any, error) {
	out := map[string]any{
		"status":      r.Status,
		"reviewed_at": now,
		"reviewer":    ReviewerPatch,
	}
	if r.Fixed != nil {
		fixed, err := SentenceMap(*r.Fixed)
		if err != nil {
			return nil, err
		}
		out["sentence_fixed"] = fixed
	}
	return out, nil
}

// SentenceMap は文を Firestore に書く map にする。
func SentenceMap(s sentence.Sentence) (map[string]any, error) {
	b, err := json.Marshal(s)
	if err != nil {
		return nil, err
	}
	var m map[string]any
	return m, json.Unmarshal(b, &m)
}
