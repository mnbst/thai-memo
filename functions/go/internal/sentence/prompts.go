package sentence

import (
	"fmt"
	"math"
	"strings"

	"github.com/mnbst/thai-memo/functions/go/internal/lang"
	"github.com/mnbst/thai-memo/functions/go/internal/wordclass"
)

// functions/python/prompts.py の移植（ロジック部分）。
// 文字列データは prompts_data.go に自動生成してある。

// SystemPrompt は tier・語彙スコア・訳文言語に応じた固定システムプロンプトを返す。
//
// ja は毎回同じ文字列（生成済み定数）を返す。
// プロンプトキャッシュの prefix を壊さないため、組み立て直さないこと。
func SystemPrompt(isPremium bool, l lang.Lang) string {
	tier := "free"
	if isPremium {
		tier = "premium"
	}
	byLang := systemPrompts[tier]
	if s, ok := byLang[string(l)]; ok {
		return s
	}
	return byLang[string(lang.Default)]
}

// UsePremiumPromptForVocab は premium ユーザーなら常に premium プロンプトを使う。
//
// 語彙スコアによる出し分けは廃止済みで、引数は互換のために残っている。
func UsePremiumPromptForVocab(isPremium bool, estimatedVocab int) bool {
	return isPremium
}

// GateTopicsForVocab は estimated_vocab に応じて自動選択用テーマ候補を絞る。
// 全て落ちた場合は元のプールをそのまま返す。
func GateTopicsForVocab(pool []string, estimatedVocab int) []string {
	filtered := make([]string, 0, len(pool))
	for _, item := range pool {
		if estimatedVocab >= topicMinVocab[item] {
			filtered = append(filtered, item)
		}
	}
	if len(filtered) == 0 {
		return pool
	}
	return filtered
}

// lengthHintSlope は 100〜1499 の線形補間で 1400 語ぶんに伸ばす単語数。
const lengthHintSlope = 5

// computeLengthHint は estimated_vocab から文の長さヒントを返す。
//
//	100未満   : introLengthHints の段階指定
//	100-1499  : 7単語から12単語へ線形補間
//	1500以上  : 自然な長さ
//
// 傾きは 2026-12-04 に 9→5（1499 で〜16単語→〜12単語）。語彙テスト669語の人が
// 中級の〜11単語の文を難しいと問い合わせた。帯ごとの差は語の難しさではなく
// ほぼ長さだけで付いていた（周りの語の難しさは帯によらず一定）。1500以上の
// 「自然な長さ」の実測中央値は12単語で、そこへつながる。
func computeLengthHint(estimatedVocab int) string {
	if estimatedVocab >= 1500 {
		return "自然な長さ"
	}
	if estimatedVocab < 100 {
		for _, h := range introLengthHints {
			if estimatedVocab >= h.MinVocab {
				return h.Hint
			}
		}
	}
	words := max(minLengthHintWords,
		pyRound(7+float64(estimatedVocab-100)/1400*lengthHintSlope))
	return fmt.Sprintf("〜%d単語", words)
}

// pyRound は Python の round()（銀行家丸め＝偶数丸め）。
// Go の math.Round は 0 から遠い方へ丸めるので一致しない。
func pyRound(v float64) int {
	r := math.RoundToEven(v)
	return int(r)
}

// Difficulty は estimated_vocab から決まる難易度指定。
type Difficulty struct {
	Label     string
	VocabHint string
	Length    string
}

// GetDifficulty は estimated_vocab から難易度レベルを返す。
func GetDifficulty(estimatedVocab int) Difficulty {
	level := difficultyLevels[len(difficultyLevels)-1]
	for _, lv := range difficultyLevels {
		if estimatedVocab <= lv.MaxVocab {
			level = lv
			break
		}
	}
	return Difficulty{
		Label:     level.Label,
		VocabHint: level.VocabHint,
		Length:    computeLengthHint(estimatedVocab),
	}
}

// dropRulesBanningTargets はターゲット語を禁止しているルールを落とす。
func dropRulesBanningTargets(rules, targetWords []string) []string {
	if len(targetWords) == 0 {
		return rules
	}
	var markers []string
	for _, word := range targetWords {
		if marker, ok := ruleBannedWords[word]; ok {
			markers = append(markers, marker)
		}
	}
	if len(markers) == 0 {
		return rules
	}

	out := make([]string, 0, len(rules))
	for _, r := range rules {
		banned := false
		for _, m := range markers {
			if strings.Contains(r, m) {
				banned = true
				break
			}
		}
		if !banned {
			out = append(out, r)
		}
	}
	return out
}

// numberedRules は "1. …" の形に番号を振って連結する。
func numberedRules(rules []string) string {
	lines := make([]string, 0, len(rules))
	for i, r := range rules {
		lines = append(lines, fmt.Sprintf("%d. %s", i+1, r))
	}
	return strings.Join(lines, "\n")
}

func stepsFor(l lang.Lang) string {
	if s, ok := translationSteps[string(l)]; ok {
		return s
	}
	return translationSteps[string(lang.JA)]
}

// BuildRegisterConstraint はテーマで出し分けた【最後に確認】ブロックを返す。
//
// 残る条件分岐はテーマ由来の1つと、ターゲット語がルールの禁止語と衝突する場合の
// 除去（ruleBannedWords）だけ。
func BuildRegisterConstraint(topic string, targetWords []string, l lang.Lang) string {
	return buildRegisterConstraint(topic, targetWords, l, true)
}

// buildRegisterConstraint は spoken=false（相手が特定されない媒体）のとき、
// 話し言葉に限るルール（書き言葉の禁止・改まった敬称の禁止）を外す。
func buildRegisterConstraint(topic string, targetWords []string, l lang.Lang, spoken bool) string {
	var rules []string
	if spoken {
		rules = append(rules, spokenRegisterRules...)
	}
	rules = append(rules, translationRegisterRules[string(l)]...)
	rules = append(rules, alwaysRules...)

	// 恋愛 / タイBLドラマ
	if topic == Topics[14] || topic == Topics[15] {
		rules = append(rules, romanceTopicRules...)
	}

	// 宗教・信仰 / 伝統・祭り / 礼儀作法 は僧侶・王族・高位の公職が相手になり
	// ท่าน が正しい敬称になる。この3テーマだけ敬称の禁止を外す。
	if spoken && topic != Topics[11] && topic != Topics[12] && topic != Topics[13] {
		rules = append(rules, formalPronounRule)
	}
	rules = dropRulesBanningTargets(rules, targetWords)

	return "【最後に確認】\n" + numberedRules(rules) + "\n\n" + stepsFor(l)
}

// BuildFreeConstraint は free 用の【最後に確認】ブロックを返す。
//
// free は BuildRegisterConstraint を通らないため、末尾配置で効くと実証済みの
// 訳文の手順が丸ごと欠けていた（2026-08-21 に追加）。
func BuildFreeConstraint(targetWords []string, l lang.Lang) string {
	rules := dropRulesBanningTargets(
		append([]string(nil), freeAlwaysRules...), targetWords)
	steps := stepsFor(l)
	if len(rules) == 0 {
		return steps
	}
	return "【最後に確認】\n" + numberedRules(rules) + "\n\n" + steps
}

// BuildRelationConstraint は話し手と聞き手の関係ブロックを返す。
// relation が空なら空文字。
func BuildRelationConstraint(relation string) string {
	if relation == "" {
		return ""
	}
	status, rest, _ := strings.Cut(relation, "／")
	intimacy, speaker, _ := strings.Cut(rest, "／")
	// 性別は「地位／親密度／性別」の3つ目。2区切りの指定では行を出さない。
	if speaker != "" {
		speaker = "話し手は" + speaker + "。"
	}
	return strings.NewReplacer(
		"{status}", status, "{intimacy}", intimacy, "{speaker}", speaker,
	).Replace(relationBlock)
}

// keyWordNuances は、辞書の訳語のまま当てはめると誤用になる語の働き（ネイティブ確認で指摘された語）。
var keyWordNuances = map[string]string{
	"แฮะ":     "แฮะ は、その場でふと気づいたこと・予想外のことへの軽い驚き（「〜だなあ」）を表す文末詞。話し手が今気づいた内容の独り言にする。事情の説明・報告・提案・予定、ครับ／ค่ะ の丁寧な文には付けない",
	"จนตาย":   "จนตาย は「死ぬまで（一生ずっと）」の意味。一生続ける行為・気持ちの文にする（〜ไปจนตาย）。「死ぬほど〜」の程度の誇張には使わない（誇張は จะตาย で言う）",
	"ประหลาด": "ประหลาด は、説明のつかない不思議な出来事・現象・感覚を表す。物・課題・服・味・人の行動が単に変だ・おかしいなら แปลก で言うので、その意味には使わない",
	// プール確認（12-03・12-04）で3件、注記なし25文で約半数が誤用（ได้เป็นงาน・เป็นงานดี・物や道に使う）。
	"เป็นงาน": "เป็นงาน は、人が仕事・家事・作業に慣れていて手際がよいことを表す口語（人が主語の述語。程度は มาก で言う）。物・道具・道・天気には使わない。「〜できる」の ได้ の後ろ（〜ได้เป็นงาน）や、ดี を続けた形（เป็นงานดี）にはしない。動詞句のすぐ後ろに副詞のように置かない（何が上手かは別の節で言い、เป็นงาน は人の述語にする）",
}

// BuildKeyWordNuance はターゲット語に keyWordNuances があれば、その働きを末尾ブロックにする。
func BuildKeyWordNuance(targetWords []string) string {
	var lines []string
	for _, w := range targetWords {
		if n, ok := keyWordNuances[w]; ok {
			lines = append(lines, n)
		}
	}
	if len(lines) == 0 {
		return ""
	}
	return "【ターゲット語の働き】\n" + strings.Join(lines, "\n")
}

// BuildWordClassConstraint はターゲット語のクラスに応じた末尾ブロックを組み立てる。
// 未分類（内容語）だけなら空文字を返し、ブロック自体を付けない。
func BuildWordClassConstraint(targetWords []string) string {
	classIDs := wordclass.ClassifyAll(targetWords)
	if len(classIDs) == 0 {
		return ""
	}

	classes := make([]wordclass.Class, 0, len(classIDs))
	labels := make([]string, 0, len(classIDs))
	for _, cid := range classIDs {
		c, ok := wordclass.Get(cid)
		if !ok {
			continue
		}
		classes = append(classes, c)
		labels = append(labels, c.Label)
	}

	lines := []string{fmt.Sprintf("【ターゲット語は%s】", strings.Join(labels, "・"))}
	for _, c := range classes {
		if c.FunctionWord {
			lines = append(lines, functionWordSteps)
			break
		}
	}
	for _, c := range classes {
		if c.Rule != "" {
			lines = append(lines, c.Rule)
		}
	}
	return strings.Join(lines, "\n")
}
