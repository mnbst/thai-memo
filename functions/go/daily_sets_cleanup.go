package function

import (
	"context"
	"log"
	"regexp"
	"slices"

	"cloud.google.com/go/firestore"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"
)

// maxCompletedSetIDs は完了済みセットIDの保持数。アプリ
// （daily_set_progress_store.dart の maxCompletedSetIds）とそろえる。
const maxCompletedSetIDs = 64

// serverSentenceID は Firestore が振った doc ID の形。
//
// 旧アプリが端末で振った ID（UUID）の例文は、サーバーに無くても端末では読める。
// 「サーバーに無い＝消えた」と言えるのは、この形の ID だけ。
var serverSentenceID = regexp.MustCompile(`^[A-Za-z0-9]{20}$`)

// dailySetRef は daily_sets の active / pending に入るセットを読む。
func dailySetRef(v any) (setID string, sentenceIDs []string) {
	m, _ := v.(map[string]any)
	setID, _ = m["set_id"].(string)
	ids, _ := m["sentence_ids"].([]any)
	for _, id := range ids {
		if s, ok := id.(string); ok && s != "" {
			sentenceIDs = append(sentenceIDs, s)
		}
	}
	return setID, sentenceIDs
}

// dailySetsCleanup は、例文がすべて消えたセットを daily_sets から外す更新を返す。
// 外すものが無ければ nil。isGone は例文が消えたと言い切れるか。
//
// 外したセットは完了として記録する。記録しないと、端末に残った同じセットが次の
// 同期でまた積み直される。1本でも読めるセットには触らない。
func dailySetsCleanup(data map[string]any, isGone func(id string) bool) []firestore.Update {
	gone := func(v any) (string, bool) {
		setID, ids := dailySetRef(v)
		if setID == "" || len(ids) == 0 {
			return "", false
		}
		for _, id := range ids {
			if !isGone(id) {
				return "", false
			}
		}
		return setID, true
	}

	var updates []firestore.Update
	var removed []string
	if setID, ok := gone(data["active"]); ok {
		removed = append(removed, setID)
		updates = append(updates,
			firestore.Update{Path: "active", Value: nil},
			firestore.Update{Path: "active_index", Value: 0},
			firestore.Update{Path: "active_sentence_id", Value: nil})
	}
	pending, _ := data["pending"].([]any)
	kept := make([]any, 0, len(pending))
	for _, p := range pending {
		if setID, ok := gone(p); ok {
			removed = append(removed, setID)
			continue
		}
		kept = append(kept, p)
	}
	if len(kept) < len(pending) {
		updates = append(updates, firestore.Update{Path: "pending", Value: kept})
	}
	if len(removed) == 0 {
		return nil
	}

	raw, _ := data["completed_set_ids"].([]any)
	completed := slices.Clone(raw)
	for _, setID := range removed {
		if !slices.Contains(completed, any(setID)) {
			completed = append(completed, setID)
		}
	}
	if over := len(completed) - maxCompletedSetIDs; over > 0 {
		completed = completed[over:]
	}
	return append(updates,
		firestore.Update{Path: "completed_set_ids", Value: completed},
		firestore.Update{Path: "updated_at", Value: firestore.ServerTimestamp})
}

// cleanGoneDailySets は、例文がすべて消えたセットを端末間の進み具合
// （learning_state/daily_sets）から外す。
//
// 洗い替えで消えたセットが active に残ると、アプリは起動時の同期でそれに位置を
// 合わせて中身が空になり、読んでいるセットの位置まで失う。まとめクイズが飛び、
// 次のセットの生成へ進んでしまう（2026-12 prod で確認）。
//
// 失敗しても配信は成立しているのでログだけ残す。次回の配信で片付く。
func cleanGoneDailySets(
	ctx context.Context, db *firestore.Client, userRef *firestore.DocumentRef,
) {
	ref := userRef.Collection("learning_state").Doc("daily_sets")
	cleaned := false
	err := db.RunTransaction(ctx, func(ctx context.Context, tx *firestore.Transaction) error {
		cleaned = false
		snap, err := tx.Get(ref)
		if status.Code(err) == codes.NotFound {
			return nil
		}
		if err != nil {
			return err
		}
		data := snap.Data()

		pending, _ := data["pending"].([]any)
		seen := map[string]bool{}
		var refs []*firestore.DocumentRef
		for _, set := range append([]any{data["active"]}, pending...) {
			_, ids := dailySetRef(set)
			for _, id := range ids {
				if serverSentenceID.MatchString(id) && !seen[id] {
					seen[id] = true
					refs = append(refs, userRef.Collection("sentences").Doc(id))
				}
			}
		}
		if len(refs) == 0 {
			return nil
		}
		snaps, err := tx.GetAll(refs)
		if err != nil {
			return err
		}
		gone := map[string]bool{}
		for _, s := range snaps {
			gone[s.Ref.ID] = !s.Exists() || isSentenceDeleted(s.Data())
		}
		updates := dailySetsCleanup(data, func(id string) bool { return gone[id] })
		if len(updates) == 0 {
			return nil
		}
		cleaned = true
		return tx.Update(ref, updates)
	})
	if err != nil {
		log.Printf("daily_sentence: 消えたセットの片付けに失敗 %s: %v", userRef.ID, err)
		return
	}
	if cleaned {
		log.Printf("daily_sentence: cleaned gone daily sets uid=%s", userRef.ID)
	}
}
