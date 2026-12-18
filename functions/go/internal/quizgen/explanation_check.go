package quizgen

import (
	"regexp"

	"github.com/mnbst/thai-memo/functions/go/internal/lang"
)

// 単語の解説に混ざる誤りのうち、文字だけで見分けられるもの。
// 意味やニュアンスの誤りは見分けられない（プロンプトで範囲を絞って減らす）。

// wordOrderPattern は置く位置・語順の説明。指示で書かせていないのに出たものは誤りが多い
// （可能の ได้ を「動詞の前」とする等）。2026-12-17 の誤り47件中46件に当たる。
var wordOrderPattern = map[lang.Lang]*regexp.Regexp{
	lang.JA: regexp.MustCompile(
		`文末|文頭|文の(最後|最初|終わり|先頭)|語順` +
			`|([前後]ろ?|間|末尾)に(置|付|つけ|つい|続|添|来|くる)` +
			`|(詞|語|句|節|文|言葉|数字|数量|主語)(など)?の(直前|直後|前|後ろ?|あと)`),
	lang.EN: regexp.MustCompile(
		`(?i)\b(word order|placed` +
			`|(before|after|precedes?|follows?|following|preceding) (the |a |an |another |main |other )*` +
			`(verb|noun|adjective|adverb|pronoun|word|number|classifier|clause|subject|sentence|statement)s?` +
			`|(end|beginning|start) of (a |the )?(\w+ )?(sentence|clause|question|phrase)s?)\b`),
	lang.KO: regexp.MustCompile(
		`어순|문장 ?(끝|앞|처음|맨)|문두|문말|(사|어|절|문장|단어|말) ?(바로 )?(앞|뒤)에`),
}

// foreignScriptPattern はタイ文字と取り違えやすい文字（ラオ・ビルマ・クメール）。
// ให้ をラオ文字の ໃຫ້ と書いた例がある。
var foreignScriptPattern = regexp.MustCompile(`[\x{0E80}-\x{0EFF}\x{1000}-\x{109F}\x{1780}-\x{17FF}]`)

// WordExplanationProblem は単語の解説を出せない理由。問題なければ空。
func WordExplanationProblem(text string, l lang.Lang) string {
	if foreignScriptPattern.MatchString(text) {
		return "foreign_script"
	}
	if wordOrderPattern[supported(l)].MatchString(text) {
		return "word_order"
	}
	return ""
}
