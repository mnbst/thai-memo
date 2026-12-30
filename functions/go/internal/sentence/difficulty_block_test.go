package sentence

import (
	"fmt"
	"strings"
	"testing"

	"github.com/mnbst/thai-memo/functions/go/internal/lang"
)

func TestDifficultyBlockMatchesPrompt(t *testing.T) {
	for _, v := range []int{0, 60, 150, 800, 2000} {
		d := GetDifficulty(v)
		prompt, _ := BuildPrompt(ResolvedParams{Topic: "食べ物（注文、感想、屋台、辛さ調整、アレルギー）"}, []string{"กิน"}, v, true, lang.JA, DramaSection{})
		if !strings.Contains(prompt, d.Block()) {
			t.Fatalf("vocab=%d: 生成プロンプトに Block() がそのまま入っていない", v)
		}
	}
	if got := GetDifficulty(0).MaxWords(); got != 5+lengthOverrunWords {
		t.Fatalf("MaxWords(0) = %d", got)
	}
	if got := GetDifficulty(2000).MaxWords(); got != 0 {
		t.Fatalf("MaxWords(2000) = %d", got)
	}
	if !strings.Contains(lengthOverrunNote, fmt.Sprintf("+%d単語", lengthOverrunWords)) {
		t.Fatal("lengthOverrunNote と lengthOverrunWords が食い違う")
	}
}
