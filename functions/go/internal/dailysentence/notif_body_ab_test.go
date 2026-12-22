package dailysentence

import (
	"strings"
	"testing"
	"time"

	"github.com/mnbst/thai-memo/functions/go/internal/lang"
)

func TestNotifBodyArm(t *testing.T) {
	now := NotifBodyExperimentEnd.Add(-time.Hour)
	counts := map[string]int{}
	for i := 0; i < 1000; i++ {
		uid := "user" + strings.Repeat("x", i%7) + string(rune('a'+i%26)) + time.Duration(i).String()
		arm := NotifBodyArm(uid, now)
		if arm != NotifBodyArm(uid, now.Add(-24*time.Hour)) {
			t.Fatalf("同じ uid で群が変わった: %s", uid)
		}
		counts[arm]++
	}
	if counts[NotifBodyArmMeaning] < 400 || counts[NotifBodyArmScene] < 400 {
		t.Fatalf("群が偏っている: %v", counts)
	}
	if got := NotifBodyArm("u1", NotifBodyExperimentEnd); got != "" {
		t.Fatalf("期間後も群が付いた: %q", got)
	}
}

// Python（scripts/notif_body_experiment.py）と同じ計算であることを固定値で確かめる。
func TestNotifBodyArmMatchesScript(t *testing.T) {
	now := NotifBodyExperimentEnd.Add(-time.Hour)
	cases := map[string]string{
		"abc":   NotifBodyArmScene,
		"uid-1": NotifBodyArmScene,
		"uid-2": NotifBodyArmMeaning,
		"Zx9":   NotifBodyArmMeaning,
	}
	for uid, want := range cases {
		if got := NotifBodyArm(uid, now); got != want {
			t.Errorf("%s: got %s want %s", uid, got, want)
		}
	}
}

func TestBuildNotificationTextForArm(t *testing.T) {
	sentence := map[string]any{
		"thai_text":            "ฉันกินข้าวแล้ว",
		"pronunciation":        "chǎn kin khâaw lɛ́ɛw",
		"japanese_translation": "もうご飯を食べた",
		"context":              map[string]any{"usage_scenarios": "食事に誘われて、\nもう食べたと伝えるとき"},
	}
	_, meaning := BuildNotificationTextForArm(sentence, 1, lang.JA, NotifBodyArmMeaning)
	_, plain := BuildNotificationText(sentence, 1, lang.JA)
	if meaning != plain {
		t.Fatalf("meaning 群が従来と違う:\n%s\n%s", meaning, plain)
	}
	_, scene := BuildNotificationTextForArm(sentence, 1, lang.JA, NotifBodyArmScene)
	want := "ฉันกินข้าวแล้ว\n（chǎn kin khâaw lɛ́ɛw）\n💬 食事に誘われて、 もう食べたと伝えるとき"
	if scene != want {
		t.Fatalf("scene 群の本文:\n got %q\nwant %q", scene, want)
	}
	delete(sentence, "context")
	if _, noScene := BuildNotificationTextForArm(sentence, 1, lang.JA, NotifBodyArmScene); noScene != plain {
		t.Fatalf("場面が無いときは訳に戻すはず: %q", noScene)
	}
}

func TestUsageSceneTruncates(t *testing.T) {
	long := strings.Repeat("あ", 50)
	got := UsageScene(map[string]any{"context": map[string]any{"usage_scenarios": long}})
	if r := []rune(got); len(r) != sceneMaxRunes || !strings.HasSuffix(got, "…") {
		t.Fatalf("詰め方がおかしい: %q (%d)", got, len(r))
	}
}

func TestPrevNotifBodyRecordAndResponded(t *testing.T) {
	at := time.Date(2026, 12, 25, 1, 0, 0, 0, time.UTC)
	user := map[string]any{
		NotifBodyABField: map[string]any{"exp": NotifBodyExperimentID, "arm": NotifBodyArmScene, "at": at},
		"last_opened_at": at.Add(-time.Hour),
	}
	rec, ok := PrevNotifBodyRecord(user)
	if !ok || rec.Arm != NotifBodyArmScene || !rec.At.Equal(at) {
		t.Fatalf("記録を読めない: %+v %v", rec, ok)
	}
	if RespondedSince(user, rec.At) {
		t.Fatal("配信前に開いただけで反応ありになった")
	}
	user["last_sentence_generated_at"] = at.Add(time.Hour)
	if !RespondedSince(user, rec.At) {
		t.Fatal("配信後に例文を進めたのに反応なしになった")
	}
	if _, ok := PrevNotifBodyRecord(map[string]any{}); ok {
		t.Fatal("記録が無いのに読めた")
	}
}

func TestMascotNotificationComeback(t *testing.T) {
	cases := []struct {
		misses int
		l      lang.Lang
		title  string
		image  string
	}{
		{1, lang.JA, "今日はどんな文かな？", "betta_normal.png"},
		{2, lang.EN, "Want to take a peek?", "betta_cheer.png"},
		{3, lang.KO, "오랜만이야!", "betta_surprised.png"},
		{5, lang.JA, "ひさしぶり！", "betta_surprised.png"},
	}
	for _, c := range cases {
		title, image := MascotNotification(8, c.l, "thai-memo-67139", c.misses)
		if title != c.title || image != "https://thai-memo-67139.web.app/notif/"+c.image {
			t.Errorf("misses=%d %s: got %q %q", c.misses, c.l, title, image)
		}
	}
}

func TestNotifyMisses(t *testing.T) {
	cases := []struct {
		data map[string]any
		want int
	}{
		{map[string]any{}, 0},
		{map[string]any{"notify_tier_misses": int64(2)}, 2},
		{map[string]any{"notify_tier": int64(1), "notify_tier_misses": int64(0)}, 3},
	}
	for _, c := range cases {
		if got := NotifyMisses(c.data); got != c.want {
			t.Errorf("%v: got %d want %d", c.data, got, c.want)
		}
	}
}

func TestMascotNotification(t *testing.T) {
	cases := []struct {
		hour  int
		l     lang.Lang
		title string
		image string
	}{
		{5, lang.JA, "サワッディー！", "betta_cheer.png"},
		{10, lang.JA, "サワッディー！", "betta_cheer.png"},
		{11, lang.JA, "休憩ついでにのぞいてみない？", "betta_normal.png"},
		{16, lang.EN, "Take a quick peek on your break?", "betta_normal.png"},
		{17, lang.KO, "수고했어!", "betta_happy.png"},
		{4, lang.JA, "おつかれ！", "betta_happy.png"},
	}
	for _, c := range cases {
		title, image := MascotNotification(c.hour, c.l, "thai-memo-67139", 0)
		if title != c.title || image != "https://thai-memo-67139.web.app/notif/"+c.image {
			t.Errorf("%d時 %s: got %q %q", c.hour, c.l, title, image)
		}
	}
}
