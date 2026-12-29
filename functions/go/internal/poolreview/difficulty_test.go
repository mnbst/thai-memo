package poolreview

import (
	"strings"
	"testing"

	"github.com/mnbst/thai-memo/functions/go/internal/sentence"
)

func TestDifficultyForUsesKeyWordRankAsScore(t *testing.T) {
	rank := map[string]int{"หรือ": 40, "ทีไร": 2000}
	d := DifficultyFor(rank, "หรือ")
	if d.Score != 40 {
		t.Fatalf("score = %d, want 40", d.Score)
	}
	// 生成プロンプトと同じブロック
	if d.Prompt != sentence.GetDifficulty(40).Block() {
		t.Fatalf("prompt が生成と違う: %q", d.Prompt)
	}
	if !strings.Contains(d.Prompt, "入門") || !strings.Contains(d.Prompt, "〜5単語") {
		t.Fatalf("入門の指定が無い: %q", d.Prompt)
	}
	if d.MaxWords != 8 {
		t.Fatalf("max words = %d, want 8（〜5単語 + 3）", d.MaxWords)
	}
	if d := DifficultyFor(rank, "ทีไร"); d.MaxWords != 0 {
		t.Fatalf("自然な長さの帯に上限がある: %d", d.MaxWords)
	}
	if d := DifficultyFor(rank, "ไม่มี"); d.Score != len(rank)+1 {
		t.Fatalf("順位表に無い語の score = %d", d.Score)
	}
}

func TestLengthWarning(t *testing.T) {
	rank := map[string]int{"ออก": 60}
	words := func(ws ...string) []sentence.Word {
		out := make([]sentence.Word, len(ws))
		for i, w := range ws {
			out[i] = sentence.Word{Word: w}
		}
		return out
	}
	short := sentence.Sentence{ThaiText: "ฉันชอบออกตอนเช้า", KeyWord: "ออก",
		WordBreakdown: words("ฉัน", "ชอบ", "ออก", "ตอน", "เช้า")}
	if w := LengthWarning(rank, short); w != "" {
		t.Fatalf("短い文に警告: %s", w)
	}
	// 〜6単語 + 3 = 9 を超える
	long := sentence.Sentence{ThaiText: "x", KeyWord: "ออก",
		WordBreakdown: words("ไป", "เที่ยว", "ที", "ไร", "ชอบ", "ออก", "แต่", "เช้า", "มาก", "เลย")}
	if w := LengthWarning(rank, long); w == "" {
		t.Fatal("長い文に警告が無い")
	}
	// 句読点・空白は数えない
	punct := sentence.Sentence{ThaiText: "x", KeyWord: "ออก",
		WordBreakdown: append(words("a", "b", "c", "d", "e", "f", "g", "h", "i"), sentence.Word{Word: " "}, sentence.Word{Word: "!", GrammaticalRole: "句読点"})}
	if w := LengthWarning(rank, punct); w != "" {
		t.Fatalf("句読点を数えた: %s", w)
	}
}
