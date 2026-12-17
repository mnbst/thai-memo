package quizgen

import (
	"fmt"
	"strings"

	"github.com/mnbst/thai-memo/functions/go/internal/lang"
)

// プロンプトは JS 版（quizGenerationService.ts）と1バイトも変えないこと。
// 生成物の質が直接変わるうえ、dummy_reasons の書式は
// extractDummyPronunciation が依存している。
// internal/quizgen/prompt_golden_test.go が JS 側の文字列と突き合わせている。

// dummyReasonFormat はダミー理由の書式。
//
// 「語（ローマ字 / 意味）：理由」の形は変えられない。extractDummyPronunciation が
// この括弧とスラッシュから選択肢の発音を切り出しており、崩すと4択の発音表示が空になる。
// en 版も同じ形（半角括弧とスラッシュ）を保つこと。
var dummyReasonFormat = map[lang.Lang]string{
	lang.JA: `dummy_reasons: 各ダミーを「単語（ローマ字 / 日本語）：不正解理由」の形式で1行ずつ書く`,
	lang.EN: `dummy_reasons: 各ダミーを "word (romaji / English meaning): reason" の形式で1行ずつ書く`,
	lang.KO: `dummy_reasons: 各ダミーを "단어 (romaji / 한국어 뜻): 이유" の形式で1行ずつ書く`,
}

var explanationRule = map[lang.Lang]string{
	lang.JA: `explanation: correct_answer が入る理由だけを日本語で簡潔に書く。ダミーには触れない`,
	lang.EN: `explanation: correct_answer が入る理由だけを英語で簡潔に書く。ダミーには触れない`,
	lang.KO: `explanation: correct_answer が入る理由だけを韓国語で簡潔に書く。ダミーには触れない`,
}

// visibilityRule は「訳文を見なくても解ける問題にする」という制約。
// 日本語版の文言は変えない。
var visibilityRule = map[lang.Lang]string{
	lang.JA: `【最重要ルール】
ヒント表示前に見えるのは blank_text と「correct_answer + dummies」のタイ語だけ。
日本語訳・語句・発音・解説なしでも、周辺タイ語だけで3ダミーを除外できる必要がある。`,
	lang.EN: `【最重要ルール】
ヒント表示前に見えるのは blank_text と「correct_answer + dummies」のタイ語だけ。
訳文・語句・発音・解説なしでも、周辺タイ語だけで3ダミーを除外できる必要がある。`,
	lang.KO: `【最重要ルール】
ヒント表示前に見えるのは blank_text と「correct_answer + dummies」のタイ語だけ。
訳文・語句・発音・解説なしでも、周辺タイ語だけで3ダミーを除外できる必要がある。`,
}

var translationOnlyRule = map[lang.Lang]string{
	lang.JA: `- 日本語訳、話者性別、敬意、人称だけで区別する語は不可`,
	lang.EN: `- 訳文、話者性別、敬意、人称だけで区別する語は不可`,
	lang.KO: `- 訳文、話者性別、敬意、人称だけで区別する語は不可`,
}

// bannedReasonPhrases は禁止表現。出力言語の文字列でないと機能しない
// （生成物に対する検査語なので）。日本語ルールの英訳移植ではなく、
// 同じ「逃げ道」を英語で塞いだもの。
var bannedReasonPhrases = map[lang.Lang]string{
	lang.JA: `【理由の禁止表現】
dummy_reasons に「元の文」「文脈」「質問文」「合わない」「意味が異なる」「別の意味になる」「より一般的」は書かない。
「〜を示す文脈には合わない」「こちらの方が自然」と説明したくなる候補は、意味上入りうるため不可。`,
	lang.EN: `【理由の禁止表現】
dummy_reasons に "the original sentence" / "context" / "the question" / "does not fit" /
"a different meaning" / "means something else" / "more common" / "more natural" は書かない。
"does not fit the context of ..." や "this one is more natural" と説明したくなる候補は、意味上入りうるため不可。`,
	lang.KO: `【理由の禁止表現】
dummy_reasons に "원문" / "문맥" / "질문" / "맞지 않는다" / "어울리지 않는다" /
"뜻이 다르다" / "다른 뜻이 된다" / "더 일반적이다" / "더 자연스럽다" は書かない。
"~을 나타내는 문맥에는 맞지 않는다" や "이쪽이 더 자연스럽다" と説明したくなる候補は、意味上入りうるため不可。`,
}

var goodReasonExamples = map[lang.Lang]string{
	lang.JA: `【良い理由例】
- แกง（kɛɛng / カレー）：動詞の位置に名詞が入り文法上不自然
- เบื่อ（bʉ̀a / 飽きる）：目的語の位置に動詞が入り文法上不自然
- เสื้อ（sʉ̂a / 服）：移動動詞の目的語に衣類名詞が入り不自然
- ช้า（cháa / 遅い）：目的語に形容詞が入り不自然
- สอง（sɔ̌ɔng / 二）：場所を示す前置詞句に数詞が入り不自然`,
	lang.EN: `【良い理由例】
- แกง (kɛɛng / curry): a noun in a verb slot is ungrammatical
- เบื่อ (bʉ̀a / to be bored): a verb in an object slot is ungrammatical
- เสื้อ (sʉ̂a / shirt): a clothing noun cannot be the object of a motion verb
- ช้า (cháa / slow): an adjective cannot fill an object slot
- สอง (sɔ̌ɔng / two): a numeral cannot fill a locative prepositional phrase`,
	lang.KO: `【良い理由例】
- แกง (kɛɛng / 카레): 동사가 올 자리에 명사가 와서 문법적으로 어색함
- เบื่อ (bʉ̀a / 지겹다): 목적어 자리에 동사가 와서 문법적으로 어색함
- เสื้อ (sʉ̂a / 옷): 이동 동사의 목적어로 의류 명사가 올 수 없음
- ช้า (cháa / 느리다): 목적어 자리에 형용사가 올 수 없음
- สอง (sɔ̌ɔng / 둘): 장소를 나타내는 전치사구에 수사가 올 수 없음`,
}

const systemPromptTemplate = `確定済みのタイ語穴埋め問題1問について、ダミー選択肢・理由・解説だけを作成してください。
blank_text と correct_answer は変更しません。

【出力】
dummies / explanation / dummy_reasons の3項目のみ。
- dummies: correct_answer 以外のタイ語3件
- {{EXPLANATION_RULE}}
- {{DUMMY_REASON_FORMAT}}

{{VISIBILITY_RULE}}

【ダミー条件】
- 品詞不一致、項構造不一致、対象カテゴリ不一致など、局所的に破綻する語を選ぶ
- 代入して文法上/意味上入りうる語、意味違いだけの語、同カテゴリ置換は不可
{{TRANSLATION_ONLY_RULE}}
- 類別詞・指示詞・代名詞・語気助詞・前置詞など、複数候補が成立しやすい機能語同士をダミーにしない
- 正解が類別詞の場合、他の類別詞ではなく、動詞・形容詞・場所名詞など別品詞を優先する
- dummy_reasons の3行は互いに異なる理由にする。同じ理由になる候補は差し替える

{{BANNED_REASON_PHRASES}}

【NG例】
- กิน___ → ข้าว/ผัก/เนื้อ は全て目的語として成立
- อยู่___กล่อง → ใน/บน/ใต้/ข้าง は全て位置関係として成立
- ___ไปตลาด → ผม/ฉัน/เรา/เขา は話者情報なしでは一意に選べない
- โรงแรม___ดีนะ → นี้/นั้น/นั่น は指示詞として複数成立
- ___นี้แพงไปไหม → ลูก/อัน/ตัว は類別詞として複数成立
- ฉันมีแมวสอง___ → ตัว/ตน は分類だけで落とす問題として曖昧

{{GOOD_REASON_EXAMPLES}}

【最終確認】
dummies 3件、correct_answer 不含、dummy_reasons 3件。
3ダミーすべて、周辺タイ語だけで除外できること。`

// fixedDummySystemPrompt はダミーを渡して理由と解説だけ書かせる版。
//
// ダミーは PickDistractors が「正解の前後ランク × 正解と違う品詞 ×
// 機能語でない」で選んでいる。SystemPrompt が長い NG 例で塞いでいた
// 「複数正解になる候補」は選定側で機械的に落ちるので、ここには残さない。
// 残すのは dummy_reasons の書式（extractDummyPronunciation が依存）と、
// 訳文を見ずに解けること。
var fixedDummySystemPrompt = map[lang.Lang]string{
	lang.JA: `確定済みのタイ語穴埋め問題1問について、ダミーの不正解理由と解説だけを作成してください。
blank_text / correct_answer / dummies は変更しません。

【出力】
explanation / dummy_reasons の2項目のみ。
- {{EXPLANATION_RULE}}
- {{DUMMY_REASON_FORMAT}}

{{VISIBILITY_RULE}}

【理由の書き方】
- 渡された dummies 3件それぞれについて、その語がその位置に入らない理由を書く
- 品詞と位置で説明する（動詞の位置に名詞、目的語に形容詞、など）
- dummies の語を書き換えない。3行は互いに異なる理由にする

{{BANNED_REASON_PHRASES}}

{{GOOD_REASON_EXAMPLES}}

【最終確認】
dummy_reasons 3件、dummies と同じ語・同じ順。`,
	lang.EN: `確定済みのタイ語穴埋め問題1問について、ダミーの不正解理由と解説だけを作成してください。
blank_text / correct_answer / dummies は変更しません。

【出力】
explanation / dummy_reasons の2項目のみ。
- {{EXPLANATION_RULE}}
- {{DUMMY_REASON_FORMAT}}

{{VISIBILITY_RULE}}

【理由の書き方】
- 渡された dummies 3件それぞれについて、その語がその位置に入らない理由を書く
- 品詞と位置で説明する（動詞の位置に名詞、目的語に形容詞、など）
- dummies の語を書き換えない。3行は互いに異なる理由にする

{{BANNED_REASON_PHRASES}}

{{GOOD_REASON_EXAMPLES}}

【最終確認】
dummy_reasons 3件、dummies と同じ語・同じ順。`,
	lang.KO: `確定済みのタイ語穴埋め問題1問について、ダミーの不正解理由と解説だけを作成してください。
blank_text / correct_answer / dummies は変更しません。

【出力】
explanation / dummy_reasons の2項目のみ。
- {{EXPLANATION_RULE}}
- {{DUMMY_REASON_FORMAT}}

{{VISIBILITY_RULE}}

【理由の書き方】
- 渡された dummies 3件それぞれについて、その語がその位置に入らない理由を書く
- 品詞と位置で説明する（動詞の位置に名詞、目的語に形容詞、など）
- dummies の語を書き換えない。3行は互いに異なる理由にする

{{BANNED_REASON_PHRASES}}

{{GOOD_REASON_EXAMPLES}}

【最終確認】
dummy_reasons 3件、dummies と同じ語・同じ順。`,
}

// 確認クイズの正解後に出す単語の解説。字数に余裕を持たせて「意味・ニュアンス・使い方」を
// 書かせると、別の意味や語順で埋めて誤った（2026-12-17、頻度100位以内の1,098件中166件）。
// 正解の意味だけに絞り、間違えやすい項目は書かせない。
var meaningSystemPrompt = map[lang.Lang]string{
	lang.JA: `確定済みのタイ語単語の意味4択問題1問について、対象単語そのものの解説だけを作成してください。
正解と選択肢は変更しません。

【書く範囲】
- correct_meaning の意味で使うときのことだけを書く。それ以外の意味・用法は、知っていても書かない
- 書くのは「どんな意味・働きを表すか」と「どんな時に使うか」
- 相手（親しい人・目下など）、丁寧さ、会話か書き言葉かは、その語に決まった制限があるときだけ書く。無ければ触れない
- 次は書かない: 置く位置・語順（動詞の前／後ろ、文末など）、品詞名、発音・声調、語源・語の成り立ち、ほかのタイ語の語
- 言い切れるほど確かでないことは書かず、短く終える

【出力】
- explanation: 日本語で1〜2文、40〜80文字
- 出題に使った例文の解説、不正解候補の理由、新しい例文は書かない`,
	lang.EN: `For one finalized multiple-choice Thai word meaning question, explain only the target word itself.
Do not change the correct answer or choices.

【Scope】
- Cover only the use that matches correct_meaning. Leave out every other sense or use, even if you know it
- Write what meaning or function the word expresses and when it is used
- Mention the listener (close friends, juniors), politeness, or spoken/written style only when the word itself has that restriction. Otherwise do not bring it up
- Leave out: position and word order (before/after a verb, end of sentence), part of speech, pronunciation and tone, etymology, and any other Thai word
- If you are not certain of a point, leave it out and keep the explanation short

【Output】
- explanation: 1-2 sentences in English, 15-40 words
- do not explain the source sentence, discuss wrong choices, or create a new example sentence`,
	lang.KO: `確定済みのタイ語単語の意味4択問題1問について、対象単語そのものの解説だけを作成してください。
正解と選択肢は変更しません。

【書く範囲】
- correct_meaning の意味で使うときのことだけを書く。それ以外の意味・用法は、知っていても書かない
- 書くのは「どんな意味・働きを表すか」と「どんな時に使うか」
- 相手（親しい人・目下など）、丁寧さ、会話か書き言葉かは、その語に決まった制限があるときだけ書く。無ければ触れない
- 次は書かない: 置く位置・語順（動詞の前／後ろ、文末など）、品詞名、発音・声調、語源・語の成り立ち、ほかのタイ語の語
- 言い切れるほど確かでないことは書かず、短く終える

【出力】
- explanation: 韓国語で1〜2文、30〜70文字
- 出題に使った例文の解説、不正解候補の理由、新しい例文は書かない`,
}

// supported はプロンプトを持たない言語を ja に倒す。
func supported(l lang.Lang) lang.Lang {
	if _, ok := explanationRule[l]; ok {
		return l
	}
	return lang.JA
}

// SystemPrompt は言語ごとのシステムプロンプト。
func SystemPrompt(l lang.Lang) string {
	l = supported(l)
	return strings.NewReplacer(
		"{{EXPLANATION_RULE}}", explanationRule[l],
		"{{DUMMY_REASON_FORMAT}}", dummyReasonFormat[l],
		"{{VISIBILITY_RULE}}", visibilityRule[l],
		"{{TRANSLATION_ONLY_RULE}}", translationOnlyRule[l],
		"{{BANNED_REASON_PHRASES}}", bannedReasonPhrases[l],
		"{{GOOD_REASON_EXAMPLES}}", goodReasonExamples[l],
	).Replace(systemPromptTemplate)
}

// SystemPromptFor は問題形式に合う指示を返す。SystemPrompt はJS版との
// golden互換を保つため穴埋め専用のまま残す。
func SystemPromptFor(sentences []QuizSentenceSeed, l lang.Lang) string {
	if len(sentences) == 1 && quizFormatOf(sentences[0]) == FormatMeaningChoice {
		return meaningSystemPrompt[supported(l)]
	}
	if AllHaveFixedDummies(sentences) {
		return fixedDummyPrompt(l)
	}
	return SystemPrompt(l)
}

// AllHaveFixedDummies は全問のダミーが確定しているか。1問でも欠けていれば
// 従来のプロンプト（モデルがダミーも作る）に倒す。1回の呼び出しに
// 指示は1つしか付けられないので、混在は指示とデータが食い違う。
// レスポンススキーマ（internal/gemini）も同じ判定で dummies を落とす。
func AllHaveFixedDummies(sentences []QuizSentenceSeed) bool {
	if len(sentences) == 0 {
		return false
	}
	for _, s := range sentences {
		if len(uniqueTexts(s.FixedDummies)) != DistractorCount {
			return false
		}
	}
	return true
}

func fixedDummyPrompt(l lang.Lang) string {
	l = supported(l)
	return strings.NewReplacer(
		"{{EXPLANATION_RULE}}", explanationRule[l],
		"{{DUMMY_REASON_FORMAT}}", dummyReasonFormat[l],
		"{{VISIBILITY_RULE}}", visibilityRule[l],
		"{{BANNED_REASON_PHRASES}}", bannedReasonPhrases[l],
		"{{GOOD_REASON_EXAMPLES}}", goodReasonExamples[l],
	).Replace(fixedDummySystemPrompt[l])
}

// BuildPrompt はユーザープロンプト（問題データの並び）を組み立てる。
func BuildPrompt(sentences []QuizSentenceSeed, l lang.Lang) string {
	if len(sentences) == 1 && quizFormatOf(sentences[0]) == FormatMeaningChoice {
		return buildMeaningPrompt(sentences[0], l)
	}
	return "以下のタイ語穴埋め問題について、システム指示に従って出力してください。\n\n" +
		buildPreparedSentenceList(sentences, l)
}

func buildMeaningPrompt(sentence QuizSentenceSeed, l lang.Lang) string {
	prepared := PrepareInputs([]QuizSentenceSeed{sentence})[0]
	return fmt.Sprintf(
		"以下の意味4択問題について、システム指示に従って出力してください。\n\n"+
			"target_word: %s\ncorrect_meaning: %s",
		prepared.CorrectAnswer, prepared.CorrectAnswerMeaning)
}

func buildPreparedSentenceList(sentences []QuizSentenceSeed, l lang.Lang) string {
	prepared := PrepareInputs(sentences)

	// japanese_translation の中身は lang に従った訳文（フィールド名だけが据え置き）。
	// ラベルまで「日本語訳」のままだと、英訳を日本語だと言って渡すことになる。
	translationLabel := "日本語訳"
	switch l {
	case lang.EN:
		translationLabel = "translation"
	case lang.KO:
		translationLabel = "韓国語訳"
	}

	entries := make([]string, 0, len(prepared))
	for i, s := range prepared {
		meaning := s.CorrectAnswerMeaning
		if meaning == "" {
			meaning = "未指定"
		}
		entry := fmt.Sprintf(
			"%d. thai_text: %s\n   blank_text: %s\n   correct_answer: %s\n"+
				"   correct_answer_pronunciation: %s\n   correct_answer_meaning: %s\n   %s: %s",
			i+1, s.ThaiText, s.BlankText, s.CorrectAnswer,
			s.Pronunciation, meaning, translationLabel, s.JapaneseTranslation)
		if len(s.FixedDummies) > 0 {
			entry += "\n   dummies: " + strings.Join(s.FixedDummies, " / ")
		}
		entries = append(entries, entry)
	}
	return strings.Join(entries, "\n\n")
}
