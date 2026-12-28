package function

import (
	"context"
	"fmt"
	"os"
	"reflect"
	"testing"

	"cloud.google.com/go/firestore"
)

// setRef は daily_sets に入るセットの形。
func setRef(setID string, ids ...any) map[string]any {
	return map[string]any{"set_id": setID, "sentence_ids": ids}
}

func updateMap(updates []firestore.Update) map[string]any {
	got := map[string]any{}
	for _, u := range updates {
		got[u.Path] = u.Value
	}
	return got
}

func TestDailySetsCleanup(t *testing.T) {
	isGone := func(id string) bool { return id[0] == 'x' }

	t.Run("消えた active と pending だけを外して完了にする", func(t *testing.T) {
		live := setRef("L", "l1", "x9") // 1本でも読めれば残す
		got := updateMap(dailySetsCleanup(map[string]any{
			"active":            setRef("X", "x1", "x2"),
			"pending":           []any{setRef("Y", "x3"), live},
			"completed_set_ids": []any{"old"},
		}, isGone))
		want := map[string]any{
			"active":             nil,
			"active_index":       0,
			"active_sentence_id": nil,
			"pending":            []any{live},
			"completed_set_ids":  []any{"old", "X", "Y"},
			"updated_at":         firestore.ServerTimestamp,
		}
		if !reflect.DeepEqual(got, want) {
			t.Errorf("got %v\nwant %v", got, want)
		}
	})

	t.Run("読んでいるセットの位置には触らない", func(t *testing.T) {
		got := updateMap(dailySetsCleanup(map[string]any{
			"active":  setRef("L", "l1", "l2"),
			"pending": []any{setRef("Y", "x3")},
		}, isGone))
		if _, ok := got["active"]; ok {
			t.Errorf("active を書き換えている: %v", got)
		}
		if !reflect.DeepEqual(got["completed_set_ids"], []any{"Y"}) {
			t.Errorf("completed = %v", got["completed_set_ids"])
		}
	})

	t.Run("外すものが無ければ書かない", func(t *testing.T) {
		for _, data := range []map[string]any{
			{},
			{"active": nil, "pending": []any{}},
			{"active": setRef("L", "l1")},
			{"active": setRef("空")},
		} {
			if got := dailySetsCleanup(data, isGone); got != nil {
				t.Errorf("%v: got %v, want nil", data, got)
			}
		}
	})

	t.Run("完了の記録は新しい64件だけ残す", func(t *testing.T) {
		var completed []any
		for i := range maxCompletedSetIDs {
			completed = append(completed, fmt.Sprint("c", i))
		}
		got := updateMap(dailySetsCleanup(map[string]any{
			"active": setRef("X", "x1"), "completed_set_ids": completed,
		}, isGone))["completed_set_ids"].([]any)
		if len(got) != maxCompletedSetIDs || got[0] != "c1" || got[len(got)-1] != "X" {
			t.Errorf("completed = %v", got)
		}
	})
}

// TestCleanGoneDailySetsEmulator は Firestore エミュレータで読み書きまで通す。
// 既定ではスキップする。実行するとき（functions/go で。Java 21 以上が要る）:
//
//	firebase emulators:exec --only firestore --project demo-thai-memo \
//	  'go test -run TestCleanGoneDailySetsEmulator -v .'
func TestCleanGoneDailySetsEmulator(t *testing.T) {
	if os.Getenv("FIRESTORE_EMULATOR_HOST") == "" {
		t.Skip("FIRESTORE_EMULATOR_HOST が未設定")
	}
	ctx := context.Background()
	db, err := firestore.NewClient(ctx, "demo-thai-memo")
	if err != nil {
		t.Fatal(err)
	}
	defer db.Close()

	const (
		marked  = "aaaaaaaaaaaaaaaaaaa1" // 削除印つき
		missing = "aaaaaaaaaaaaaaaaaaa2" // doc が無い
		alive   = "aaaaaaaaaaaaaaaaaaa3"
		local   = "0b8f1c1e-8a53-4a55-9a53-3f1f1f0c1a11" // 旧アプリが端末で振った ID
	)
	set := func(ref *firestore.DocumentRef, data map[string]any) {
		t.Helper()
		if _, err := ref.Set(ctx, data); err != nil {
			t.Fatal(err)
		}
	}
	userRef := db.Collection("users").Doc("cleanup")
	set(userRef.Collection("sentences").Doc(marked), map[string]any{"deleted": true})
	set(userRef.Collection("sentences").Doc(alive), map[string]any{"viewed": true})
	ref := userRef.Collection("learning_state").Doc("daily_sets")
	set(ref, map[string]any{
		"active":             setRef("X", marked, missing),
		"active_index":       1,
		"active_sentence_id": missing,
		"pending":            []any{setRef("M", missing), setRef("A", alive), setRef("U", local)},
		"completed_set_ids":  []any{"old"},
	})

	read := func() (map[string]any, *firestore.DocumentSnapshot) {
		t.Helper()
		snap, err := ref.Get(ctx)
		if err != nil {
			t.Fatal(err)
		}
		return snap.Data(), snap
	}
	cleanGoneDailySets(ctx, db, userRef)
	got, first := read()
	if got["active"] != nil || got["active_sentence_id"] != nil || intValue(got["active_index"]) != 0 {
		t.Errorf("active が残っている: %v", got)
	}
	if want := []any{setRef("A", alive), setRef("U", local)}; !reflect.DeepEqual(got["pending"], want) {
		t.Errorf("pending = %v, want %v", got["pending"], want)
	}
	if want := []any{"old", "X", "M"}; !reflect.DeepEqual(got["completed_set_ids"], want) {
		t.Errorf("completed = %v, want %v", got["completed_set_ids"], want)
	}

	// 片付けるものが無ければ書かない。
	cleanGoneDailySets(ctx, db, userRef)
	if _, second := read(); !second.UpdateTime.Equal(first.UpdateTime) {
		t.Error("2回目も書き込んでいる")
	}
	// daily_sets が無い人には作らない。
	other := db.Collection("users").Doc("none")
	cleanGoneDailySets(ctx, db, other)
	if snap, _ := other.Collection("learning_state").Doc("daily_sets").Get(ctx); snap.Exists() {
		t.Error("無かった doc を作っている")
	}
}
