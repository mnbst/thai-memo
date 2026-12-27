package function

import (
	"context"
	"errors"
	"fmt"
	"strings"
	"testing"
	"time"

	"cloud.google.com/go/firestore"

	"github.com/mnbst/thai-memo/functions/go/internal/dailysentence"
	"github.com/mnbst/thai-memo/functions/go/internal/lang"
	"github.com/mnbst/thai-memo/functions/go/internal/sentence"
)

// batchUserData は配信条件を満たす user doc（golden の「配信する」ケースと同じ形）。
func batchUserData(now time.Time) map[string]any {
	return map[string]any{
		"fcm_token":                  "tok",
		"daily_reminder_enabled":     true,
		"timezone":                   "UTC",
		"remaining_sentences":        int64(20),
		"daily_sentence_generated":   false,
		"preferred_generation_hour":  int64(now.UTC().Hour()),
		"last_sentence_generated_at": now.Add(-24 * time.Hour),
		"app_version":                "1.4.8",
	}
}

func TestBuildSentencesBatch(t *testing.T) {
	now := time.Date(2026, 8, 27, 1, 0, 0, 0, time.UTC)
	for _, c := range []struct {
		name string
		tier string
		want bool // premium 経路で返るか
	}{
		{"premium は LLM で5本", "premium", true},
		{"free はキャッシュで5本", "free", false},
	} {
		userData := batchUserData(now)
		userData["tier"] = c.tier
		stub := &stubProducer{}
		d := &deliverer{Producer: stub}

		got := d.buildSentences(context.Background(), "uid", userData, now, dailysentence.DailyBatchSize)
		if got == nil {
			t.Fatalf("%s: 例文が返らなかった", c.name)
		}
		if len(got.Produced) != dailysentence.DailyBatchSize {
			t.Errorf("%s: 本数 %d, want %d", c.name, len(got.Produced), dailysentence.DailyBatchSize)
		}
		if got.UsePremiumSpec != c.want {
			t.Errorf("%s: use_premium_spec %v, want %v", c.name, got.UsePremiumSpec, c.want)
		}
		// 選定はセットで1回。本数は n としてまとめて渡す。
		if len(stub.counts) == 0 || stub.counts[len(stub.counts)-1] != dailysentence.DailyBatchSize {
			t.Errorf("%s: ProduceBatch の本数 %v, want 末尾が %d",
				c.name, stub.counts, dailysentence.DailyBatchSize)
		}
		// key_word はセット内で重複しない。
		seen := map[string]bool{}
		for _, p := range got.Produced {
			w := p.TargetWords[0]
			if seen[w] {
				t.Errorf("%s: key_word %q が重複", c.name, w)
			}
			seen[w] = true
		}
	}
}

// TestDailyCommitPlanConsumesSet は配信本数によらずクォータが1セットぶん減ることを
// 確かめる。remaining_sentences は本数ではなく残りセット数。
func TestDailyCommitPlanConsumesSet(t *testing.T) {
	now := time.Date(2026, 8, 27, 1, 0, 0, 0, time.UTC)
	_, _, update, err := dailyCommitPlan(batchUserData(now), now, true)
	if err != nil {
		t.Fatalf("配信できるはずが %v", err)
	}
	assertUpdates(t, "commit/1セット", update, map[string]any{
		"remaining_sentences":      "@increment:-1",
		"daily_sentence_generated": true,
		"last_notified_at":         "@server_timestamp",
		"notify_tier":              0,
		"notify_tier_misses":       0,
	})
}

// TestRollbackUpdateRestoresSet は通知失敗時に1セットぶん戻すことを確かめる。
func TestRollbackUpdateRestoresSet(t *testing.T) {
	restore := []firestore.Update{
		{Path: "notify_tier", Value: 0},
		{Path: "notify_tier_misses", Value: 0},
		{Path: "last_notified_at", Value: firestore.Delete},
	}
	got := rollbackUpdate(restore, false, 1)
	assertUpdates(t, "rollback/1セット", got, map[string]any{
		"remaining_sentences":      "@increment:1",
		"daily_sentence_generated": false,
		"notify_tier":              0,
		"notify_tier_misses":       0,
		"last_notified_at":         "@delete",
	})
}

func TestConsumedSentenceQuotaCountsSets(t *testing.T) {
	if got := consumedSentenceQuota(true); got != 1 {
		t.Fatalf("free の消費 = %d, want 1セット", got)
	}
	if got := consumedSentenceQuota(false); got != 0 {
		t.Fatalf("premium・トライアルの消費 = %d, want 0", got)
	}
}

// TestBuildNotificationSetData は通知の Data にセット情報が載ることを確かめる。
// sentence_id は5本セットを知らない旧版が見るので、1本目の doc ID を残す。
func TestBuildNotificationSetData(t *testing.T) {
	msg := buildNotification("tok", "set1", 5,
		map[string]any{"key_word": "กิน", "thai_text": "ฉันกินข้าว"}, "ja", "", 7, 0, "2026-12-01", false)
	want := map[string]string{
		"type":           "daily_sentence",
		"sentence_id":    "set1",
		"daily_set_id":   "set1",
		"daily_set_size": "5",
	}
	if fmt.Sprint(msg.Data) != fmt.Sprint(want) {
		t.Errorf("Data = %v, want %v", msg.Data, want)
	}
}

// TestBuildNotificationMascot はタイトルが時間帯のひとことになり、絵が付くことを確かめる。
// iOS は Notification Service Extension が絵を付けるので mutable-content を立てる。
func TestBuildNotificationMascot(t *testing.T) {
	msg := buildNotification("tok", "set1", 5,
		map[string]any{"key_word": "กิน", "thai_text": "ฉันกินข้าว"}, "ja", "", 21, 0, "2026-12-01", false)
	if msg.Notification.Title != "おつかれ！" {
		t.Fatalf("title = %q", msg.Notification.Title)
	}
	if !strings.HasSuffix(msg.Notification.ImageURL, "/notif/betta_happy.png") ||
		msg.APNS.FCMOptions.ImageURL != msg.Notification.ImageURL ||
		!msg.APNS.Payload.Aps.MutableContent {
		t.Fatalf("image/apns = %+v %+v", msg.Notification, msg.APNS)
	}
}

// TestDailyCommitPlanPremiumKeepsQuota は premium 配信で
// remaining_sentences に触らないことを確かめる（consumeQuota=false）。
func TestDailyCommitPlanPremiumKeepsQuota(t *testing.T) {
	now := time.Date(2026, 8, 27, 1, 0, 0, 0, time.UTC)
	_, _, update, err := dailyCommitPlan(batchUserData(now), now, false)
	if err != nil {
		t.Fatalf("配信できるはずが %v", err)
	}
	assertUpdates(t, "commit/premium", update, map[string]any{
		"daily_sentence_generated": true,
		"last_notified_at":         "@server_timestamp",
		"notify_tier":              0,
		"notify_tier_misses":       0,
	})
}

func TestDailyCommitPlanRejectsTierChangeDuringGeneration(t *testing.T) {
	now := time.Date(2026, 8, 27, 1, 0, 0, 0, time.UTC)
	userData := batchUserData(now)
	userData["tier"] = "premium"

	_, _, _, err := dailyCommitPlanForEntitlement(userData, now, true, false)
	if !errors.Is(err, errEntitlementChanged) {
		t.Fatalf("free生成中にpremiumへ変わったら拒否するべき: %v", err)
	}

	userData["tier"] = "free"
	_, _, _, err = dailyCommitPlanForEntitlement(userData, now, false, true)
	if !errors.Is(err, errEntitlementChanged) {
		t.Fatalf("premium生成中にfreeへ変わったら拒否するべき: %v", err)
	}
}

// TestRollbackUpdatePremiumKeepsQuota は消費していない配信の巻き戻しで
// remaining_sentences を増やさないことを確かめる。
func TestRollbackUpdatePremiumKeepsQuota(t *testing.T) {
	got := rollbackUpdate([]firestore.Update{{Path: "notify_tier", Value: 0}}, false, 0)
	assertUpdates(t, "rollback/premium", got, map[string]any{
		"daily_sentence_generated": false,
		"notify_tier":              0,
	})
}

// TestBuildNotificationHoliday は12月25日・31日・1月1日だけ、呼び戻しのときも含めて
// タイトルが祝日の挨拶になることを確かめる。
func TestBuildNotificationHoliday(t *testing.T) {
	sentence := map[string]any{"key_word": "กิน", "thai_text": "ฉันกินข้าว"}
	for _, tc := range []struct {
		l      lang.Lang
		date   string
		misses int
		want   string
	}{
		{"ja", "2026-12-25", 0, "🎄 メリークリスマス"},
		{"en", "2026-12-25", 2, "🎄 Merry Christmas"},
		{"ko", "2026-12-25", 0, "🎄 메리 크리스마스"},
		{"ja", "2026-12-31", 0, "✨ 良いお年を"},
		{"en", "2027-01-01", 0, "🎉 Happy New Year"},
		{"ja", "2026-12-26", 0, "おつかれ！"},
	} {
		msg := buildNotification("tok", "set1", 5, sentence, tc.l, "", 21, tc.misses, tc.date, false)
		if msg.Notification.Title != tc.want {
			t.Errorf("%s %s: title = %q, want %q", tc.l, tc.date, msg.Notification.Title, tc.want)
		}
	}
}

// TestBuildNotificationReview は初見の文が無い日の通知が復習の形になることを確かめる。
// 訳は伏せ、呼び戻しより優先し、祝日のタイトルには譲る。Data に印を載せる。
func TestBuildNotificationReview(t *testing.T) {
	sentence := map[string]any{
		"key_word": "กิน", "thai_text": "ฉันกินข้าว", "pronunciation": "chǎn kin khâaw",
		"japanese_translation": "私はご飯を食べる",
	}
	msg := buildNotification("tok", "set1", 5, sentence, "ja", "", 21, 2, "2026-12-01", true)
	if msg.Notification.Title != "これ、覚えてる？" {
		t.Fatalf("title = %q", msg.Notification.Title)
	}
	wantBody := "ฉันกินข้าว\n（chǎn kin khâaw）\n→ 意味、思い出せる？"
	if msg.Notification.Body != wantBody || msg.Android.Notification.Body != wantBody {
		t.Fatalf("body = %q", msg.Notification.Body)
	}
	if !strings.HasSuffix(msg.Notification.ImageURL, "/notif/betta_surprised.png") {
		t.Fatalf("image = %q", msg.Notification.ImageURL)
	}
	if msg.Data["notif_format"] != "review" {
		t.Fatalf("data = %v", msg.Data)
	}
	if got := buildNotification("tok", "set1", 5, sentence, "en", "", 21, 0, "2026-12-25", true); got.Notification.Title != "🎄 Merry Christmas" {
		t.Fatalf("holiday title = %q", got.Notification.Title)
	}
}

// TestIsReviewSet は1本目が出し直しで、未出語だけで作る版のときだけ復習の形にすることを確かめる。
func TestIsReviewSet(t *testing.T) {
	newer := map[string]any{"app_version": "1.4.29"}
	older := map[string]any{"app_version": "1.4.28"}
	fresh := &sentence.Produced{}
	reused := &sentence.Produced{Reuse: &sentence.Reuse{}}
	for _, tc := range []struct {
		name     string
		user     map[string]any
		produced []*sentence.Produced
		want     bool
	}{
		{"全部既出", newer, []*sentence.Produced{reused, reused}, true},
		{"初見あり", newer, []*sentence.Produced{fresh, reused}, false},
		{"旧版", older, []*sentence.Produced{reused}, false},
		{"空", newer, nil, false},
	} {
		if got := isReviewSet(tc.user, tc.produced); got != tc.want {
			t.Errorf("%s: got %v, want %v", tc.name, got, tc.want)
		}
	}
}
