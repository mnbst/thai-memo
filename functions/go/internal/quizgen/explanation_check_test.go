package quizgen

import (
	"testing"

	"github.com/mnbst/thai-memo/functions/go/internal/lang"
)

func TestWordExplanationProblem(t *testing.T) {
	cases := []struct {
		l    lang.Lang
		text string
		want string
	}{
		{lang.JA, "動詞の前に置いて「～している」と進行を表します。", "word_order"},
		{lang.JA, "形容詞の後ろに付けて、様子を表します。", "word_order"},
		{lang.JA, "文末に「ก็」を添えて使います。", "word_order"},
		{lang.JA, "名詞と名詞の間に置き、所有を表します。", "word_order"},
		{lang.JA, "「ໃຫ້（ハイ）」は「与える」という意味です。", "foreign_script"},
		{lang.EN, "It marks a continuous action when placed before a verb.", "word_order"},
		{lang.EN, "It comes at the end of a question sentence.", "word_order"},
		{lang.KO, "동사 앞에 붙여 사용합니다.", "word_order"},
		// 位置の説明ではないもの。
		{lang.JA, "物がどこに置かれているかを伝える時に使います。", ""},
		{lang.JA, "間を置かずにそのまま行う感じを表します。", ""},
		{lang.JA, "何かを行う前に、先にやっておきたい時に使います。", ""},
		{lang.JA, "直前に述べた事柄を受けて、結果につなげます。", ""},
		{lang.EN, "It describes something that happened before another event.", ""},
		{lang.KO, "미래의 의지나 계획을 나타냅니다.", ""},
	}
	for _, c := range cases {
		if got := WordExplanationProblem(c.text, c.l); got != c.want {
			t.Errorf("%s %q = %q, want %q", c.l, c.text, got, c.want)
		}
	}
}
