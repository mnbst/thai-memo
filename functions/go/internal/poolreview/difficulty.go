package poolreview

import (
	"fmt"
	"strings"

	"github.com/mnbst/thai-memo/functions/go/internal/sentence"
)

// Difficulty はプールの1文に求める難易度。直す文（Codex の修正案・poolpatch）を、
// 生成と同じ sentence.GetDifficulty で揃えるために使う。
//
// プールの文は key_word だけで引かれ、key_word は語彙スコアの近くの頻度順位から選ばれる
// （uvm の帯）。なので key_word の頻度順位を、その文が出る人の語彙スコアとみなす。
// 2026-12-30、短い入門の文を「自然にする」直しで上級の語・構文に書き換え、
// 語彙スコア100未満の人に出ていた（ฟ้ามืดหรือจะใสครับ → ท้องฟ้าจะมืดครึ้มหรือจะปลอดโปร่งครับ 等）。
type Difficulty struct {
	Score    int    `json:"score"`               // 語彙スコアの目安（key_word の頻度順位）
	Prompt   string `json:"prompt"`              // 生成プロンプトと同じ【難易度】ブロック
	MaxWords int    `json:"max_words,omitempty"` // 語数の上限（例外込み）。0 は指定なし
}

// DifficultyFor は key_word の頻度順位から難易度を決める。順位表に無い語は表の外（上級）とする。
func DifficultyFor(rank map[string]int, keyWord string) Difficulty {
	score, ok := rank[keyWord]
	if !ok {
		score = len(rank) + 1
	}
	d := sentence.GetDifficulty(score)
	return Difficulty{Score: score, Prompt: d.Block(), MaxWords: d.MaxWords()}
}

// WordCount は分解の語数（句読点・空白を除く）。生成の語数指定と同じく分解の1語を1と数える。
func WordCount(s sentence.Sentence) int {
	n := 0
	for _, w := range s.WordBreakdown {
		if strings.TrimSpace(w.Word) == "" || w.GrammaticalRole == "句読点" {
			continue
		}
		n++
	}
	return n
}

// LengthWarning は直した文が難易度の語数の上限を超えていれば理由を返す（超えていなければ空）。
// 止めずに知らせるだけ。上限は生成の指定と同じで、生成も超えることがあるため。
func LengthWarning(rank map[string]int, s sentence.Sentence) string {
	d := DifficultyFor(rank, s.KeyWord)
	if d.MaxWords == 0 {
		return ""
	}
	if n := WordCount(s); n > d.MaxWords {
		return fmt.Sprintf("語数 %d が上限 %d を超える（語彙スコア %d 相当）: %s", n, d.MaxWords, d.Score, s.ThaiText)
	}
	return ""
}
