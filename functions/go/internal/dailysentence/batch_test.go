package dailysentence

import (
	"testing"

	"github.com/mnbst/thai-memo/functions/go/internal/lang"
)

// TestNotificationSetSize は5本セットの本数がタイトルに載ることを確かめる。
func TestNotificationSetSize(t *testing.T) {
	withWord := map[string]any{"key_word": "กิน", "key_word_meaning": "食べる"}
	noWord := map[string]any{"thai_text": "ฉันกินข้าว"}
	cases := []struct {
		sentence map[string]any
		size     int
		l        lang.Lang
		want     string
	}{
		{withWord, 1, lang.JA, "🇹🇭 กิน（食べる）"},
		{withWord, 5, lang.JA, "🇹🇭 กิน（食べる） ほか4本"},
		{withWord, 5, lang.EN, "🇹🇭 กิน (食べる) +4 more"},
		{withWord, 5, lang.KO, "🇹🇭 กิน (食べる) 외 4문장"},
		// key_word が無ければ「ほか」の起点が無いので総数を出す。
		{noWord, 5, lang.JA, "🇹🇭 タイ語の例文 · 5本"},
		{noWord, 5, lang.EN, "🇹🇭 Thai practice · 5 sentences"},
		{noWord, 5, lang.KO, "🇹🇭 태국어 예문 · 5문장"},
	}
	for _, c := range cases {
		got, _ := BuildNotificationText(c.sentence, c.size, c.l)
		if got != c.want {
			t.Errorf("size=%d lang=%s\n got: %q\nwant: %q", c.size, c.l, got, c.want)
		}
	}
}
