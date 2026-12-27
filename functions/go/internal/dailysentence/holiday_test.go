package dailysentence

import (
	"testing"
	"time"

	"github.com/mnbst/thai-memo/functions/go/internal/lang"
)

// TestHolidayTitleOnlyThatDay は祝日のタイトルが現地のその日（0:00〜23:59）だけ出ることを確かめる。
func TestHolidayTitleOnlyThatDay(t *testing.T) {
	for _, tc := range []struct {
		tz   string
		utc  string
		want string
	}{
		{"Asia/Tokyo", "2026-12-24T14:59:59Z", ""},                 // 東京 12/24 23:59
		{"Asia/Tokyo", "2026-12-24T15:00:00Z", "🎄 メリークリスマス"},       // 東京 12/25 0:00
		{"Asia/Tokyo", "2026-12-25T14:59:59Z", "🎄 メリークリスマス"},       // 東京 12/25 23:59
		{"Asia/Tokyo", "2026-12-25T15:00:00Z", ""},                 // 東京 12/26 0:00
		{"Asia/Tokyo", "2026-12-30T14:59:59Z", ""},                 // 東京 12/30 23:59
		{"Asia/Tokyo", "2026-12-30T15:00:00Z", "✨ 良いお年を"},          // 東京 12/31 0:00
		{"Asia/Tokyo", "2026-12-31T15:00:00Z", "🎍 あけましておめでとう"},     // 東京 1/1 0:00
		{"Asia/Tokyo", "2027-01-01T15:00:00Z", ""},                 // 東京 1/2 0:00
		{"America/New_York", "2026-12-25T04:59:59Z", ""},           // NY 12/24 23:59
		{"America/New_York", "2026-12-25T05:00:00Z", "🎄 メリークリスマス"}, // NY 12/25 0:00
		{"America/New_York", "2026-12-26T05:00:00Z", ""},           // NY 12/26 0:00
	} {
		now, _ := time.Parse(time.RFC3339, tc.utc)
		if got := HolidayTitle(LocalDate(tc.tz, now), lang.JA); got != tc.want {
			t.Errorf("%s %s: got %q, want %q", tc.tz, tc.utc, got, tc.want)
		}
	}
	for _, d := range []string{"2026-12-24", "2026-12-26", "2026-12-30", "2027-01-02", "", "bad"} {
		if got := HolidayTitle(d, lang.JA); got != "" {
			t.Errorf("%q: got %q, want empty", d, got)
		}
	}
}
