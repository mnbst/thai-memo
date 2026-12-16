package function

import (
	"log"
	"strings"

	"github.com/mnbst/thai-memo/functions/go/internal/quizgen"
	"github.com/mnbst/thai-memo/functions/go/internal/uvm"
)

// buildQuizSources は選出した例文をランダム順に並べ、最大 limit 件を返す。
func buildQuizSources(selected []selectedSentence, limit int) []quizSeedSource {
	shuffled := append([]selectedSentence(nil), selected...)
	shuffleN(len(shuffled), func(i, j int) {
		shuffled[i], shuffled[j] = shuffled[j], shuffled[i]
	})
	if len(shuffled) > limit {
		shuffled = shuffled[:limit]
	}

	out := make([]quizSeedSource, 0, len(shuffled))
	for _, s := range shuffled {
		out = append(out, toQuizSeedSourceFromSelected(s))
	}
	return out
}

func toQuizSeedSourceFromSelected(sentence selectedSentence) quizSeedSource {
	data := sentence.Data
	str := func(key string) string {
		s, _ := data[key].(string)
		return s
	}

	seed := quizgen.QuizSentenceSeed{
		QuizFormat:           quizgen.FormatClozeChoice,
		ThaiText:             str("thai_text"),
		Words:                seedWords(data),
		Pronunciation:        str("pronunciation"),
		JapaneseTranslation:  str("japanese_translation"),
		KeyWord:              str("key_word"),
		KeyWordPronunciation: str("key_word_pronunciation"),
		KeyWordMeaning:       resolveKeyWordMeaning(data),
	}
	return quizSeedSource{
		Seed:                  seed,
		SentenceID:            sentence.ID,
		SrsInterval:           sentence.SrsInterval,
		JapaneseTranslation:   str("japanese_translation"),
		SentencePronunciation: str("pronunciation"),
		SentenceDetail:        buildSentenceDetail(data, sentence.ID, nil),
	}
}

// meaningChoicesFromSentence は同じ例文の word_breakdown から意味の選択肢を作る。
// 対象語の意味を正解として先頭に置き、後段の Sanitizer で順序を混ぜる。
//
// 4件に足りなければ**選択肢を減らして**返す（3択・2択）。確認クイズは意味当てに
// 統一したいので、揃わないことを理由に穴埋めへ落とさない。実測（prod の例文
// 800件）では 4択 93.1% / 3択 6.2% / 2択 0.6% で、1件も作れない例文は無かった。
// ダミーが1件も無いときだけ nil（穴埋めへ）。
func meaningChoicesFromSentence(data map[string]any, correctMeaning string) []string {
	correct := strings.TrimSpace(correctMeaning)
	if correct == "" {
		return nil
	}

	seen := map[string]bool{correct: true}
	var dummies []string
	wordBreakdown, _ := data["word_breakdown"].([]any)
	for _, raw := range wordBreakdown {
		item, ok := raw.(map[string]any)
		if !ok {
			continue
		}
		meaning := strings.TrimSpace(quizgen.NormalizeTextValue(item["meaning"]))
		if meaning == "" || seen[meaning] {
			continue
		}
		seen[meaning] = true
		dummies = append(dummies, meaning)
	}
	if len(dummies) == 0 {
		return nil
	}
	shuffleN(len(dummies), func(i, j int) { dummies[i], dummies[j] = dummies[j], dummies[i] })
	if len(dummies) > 3 {
		dummies = dummies[:3]
	}
	return append([]string{correct}, dummies...)
}

// buildLearningQuizSource は学習フローから渡された例文を生成元にする。
func buildLearningQuizSource(payload map[string]any) (quizSeedSource, bool) {
	if payload == nil {
		return quizSeedSource{}, false
	}

	sentenceID := quizgen.NormalizeTextValue(payload["sentence_id"])
	thaiText := quizgen.NormalizeTextValue(payload["thai_text"])
	pronunciation := quizgen.NormalizeTextValue(payload["pronunciation"])
	japaneseTranslation := quizgen.NormalizeTextValue(payload["japanese_translation"])
	keyWord := quizgen.NormalizeTextValue(payload["key_word"])

	sentenceDetail := buildSentenceDetail(payload, sentenceID, &sentenceFallback{
		ThaiText:            thaiText,
		Pronunciation:       pronunciation,
		JapaneseTranslation: japaneseTranslation,
	})

	if sentenceID == "" || thaiText == "" || keyWord == "" {
		return quizSeedSource{}, false
	}

	return quizSeedSource{
		Seed: quizgen.QuizSentenceSeed{
			QuizFormat:           quizgen.FormatClozeChoice,
			ThaiText:             thaiText,
			Words:                seedWords(payload),
			Pronunciation:        pronunciation,
			JapaneseTranslation:  japaneseTranslation,
			KeyWord:              keyWord,
			KeyWordPronunciation: quizgen.NormalizeTextValue(payload["key_word_pronunciation"]),
			KeyWordMeaning:       quizgen.NormalizeTextValue(payload["key_word_meaning"]),
		},
		SentenceID:            sentenceID,
		SrsInterval:           0,
		JapaneseTranslation:   japaneseTranslation,
		SentencePronunciation: pronunciation,
		SentenceDetail:        sentenceDetail,
	}, true
}

// buildLearningQuizSourceForClient は対応を明示した新クライアントの確認クイズを
// 意味当てにする。未宣言の1.4.8以前と、ダミーを1件も作れない例文は穴埋めのまま。
//
// topUp は例文だけで4件に届かないときに呼ぶ、外から借りる訳の供給元
// （語彙テストの出題語）。呼ぶのは足りないときだけで、足りていれば触らない。
func buildLearningQuizSourceForClient(
	payload map[string]any, supportsMeaningChoice, allowFewerChoices bool,
	topUp func() []uvm.TestItem,
) (quizSeedSource, bool) {
	source, ok := buildLearningQuizSource(payload)
	if !ok || !supportsMeaningChoice {
		return source, ok
	}
	choices := meaningChoicesFromSentence(payload, source.Seed.KeyWordMeaning)
	if len(choices) < 4 && topUp != nil {
		choices = topUpMeaningChoices(choices, payload, source.Seed.KeyWord, topUp())
	}
	// 4件に満たない意味当ては、択を減らして出せるクライアントにだけ返す。
	// 古いクライアントは「選択肢が4つでなければ不正」で問題ごと弾くので、
	// 4件揃わなければ従来どおり穴埋めに落とす（サーバーを先に出しても
	// 公開済みのアプリが壊れないようにするための分岐）。
	min := 4
	if allowFewerChoices {
		min = 2
	}
	if len(choices) < min {
		return source, ok
	}
	source.Seed.QuizFormat = quizgen.FormatMeaningChoice
	source.Seed.MeaningChoices = choices
	return source, ok
}

// topUpMeaningChoices は例文の語だけで足りない選択肢を、語彙テストの出題語の
// 訳で埋める。
//
// 同じ例文の語から作るのが基本（既習語で紛らわしいダミーになる）で、これは
// 2語・3語の短い例文のための補充。実測では確認クイズの 6.8% がこれに当たる。
//
// 同じ訳を二度出さないのはもちろん、**例文に出てくる語と同じ語は使わない**。
// 訳し方が違うだけの同義語（ไม่ の「いいえ」と「〜ない（否定）」）が並ぶと、
// 正解が2つある問題になってしまう。
func topUpMeaningChoices(
	choices []string, payload map[string]any, keyWord string, pool []uvm.TestItem,
) []string {
	if len(choices) == 0 || len(pool) == 0 {
		return choices
	}

	used := map[string]bool{}
	for _, choice := range choices {
		used[choice] = true
	}
	skipWord := map[string]bool{keyWord: true}
	wordBreakdown, _ := payload["word_breakdown"].([]any)
	for _, raw := range wordBreakdown {
		item, ok := raw.(map[string]any)
		if !ok {
			continue
		}
		skipWord[quizgen.NormalizeTextValue(item["word"])] = true
		used[strings.TrimSpace(quizgen.NormalizeTextValue(item["meaning"]))] = true
	}

	order := make([]int, len(pool))
	for i := range order {
		order[i] = i
	}
	shuffleN(len(order), func(i, j int) { order[i], order[j] = order[j], order[i] })

	for _, i := range order {
		if len(choices) >= 4 {
			break
		}
		item := pool[i]
		gloss := strings.TrimSpace(item.Gloss)
		if gloss == "" || used[gloss] || skipWord[strings.TrimSpace(item.Word)] {
			continue
		}
		used[gloss] = true
		choices = append(choices, gloss)
	}
	return choices
}

type sentenceFallback struct {
	ThaiText            string
	Pronunciation       string
	JapaneseTranslation string
}

// buildSentenceDetail は問題に添える例文の詳細。
// 単語分解も文脈も無ければ nil（クライアントへ送らない）。
func buildSentenceDetail(
	data map[string]any, sentenceID string, fallback *sentenceFallback,
) map[string]any {
	wordBreakdown, _ := data["word_breakdown"].([]any)

	context, hasContext := data["context"].(map[string]any)

	if len(wordBreakdown) == 0 && !hasContext {
		return nil
	}
	if wordBreakdown == nil {
		wordBreakdown = []any{}
	}

	pick := func(key string, fb string) string {
		if v := quizgen.NormalizeTextValue(data[key]); v != "" {
			return v
		}
		return fb
	}
	var fbThai, fbPron, fbTranslation string
	if fallback != nil {
		fbThai, fbPron, fbTranslation =
			fallback.ThaiText, fallback.Pronunciation, fallback.JapaneseTranslation
	}

	detail := map[string]any{
		"id":                   sentenceID,
		"thai_text":            pick("thai_text", fbThai),
		"pronunciation":        pick("pronunciation", fbPron),
		"japanese_translation": pick("japanese_translation", fbTranslation),
		"word_breakdown":       wordBreakdown,
	}
	if hasContext {
		detail["context"] = context
	}
	if tier, ok := data["generation_tier"].(string); ok {
		detail["generation_tier"] = tier
	}
	if keyWord, ok := data["key_word"].(string); ok {
		detail["target_words"] = []any{keyWord}
	}
	return detail
}

// seedWords は word_breakdown の語を出現順に返す。
// 空欄を語の境界に合わせるために使う。
func seedWords(data map[string]any) []string {
	wordBreakdown, _ := data["word_breakdown"].([]any)
	words := make([]string, 0, len(wordBreakdown))
	for _, raw := range wordBreakdown {
		item, ok := raw.(map[string]any)
		if !ok {
			continue
		}
		if word := quizgen.NormalizeTextValue(item["word"]); word != "" {
			words = append(words, word)
		}
	}
	return words
}

// resolveKeyWordMeaning は key_word の意味を決める。
// 保存済みの key_word_meaning が空なら word_breakdown から探す。
//
// ๆ（繰り返し記号）の有無で表記が揺れるため、付いている・いない両方を見る。
func resolveKeyWordMeaning(data map[string]any) string {
	keyWord := quizgen.NormalizeTextValue(data["key_word"])
	if stored := quizgen.NormalizeTextValue(data["key_word_meaning"]); stored != "" {
		return stored
	}

	wordBreakdown, _ := data["word_breakdown"].([]any)
	for _, raw := range wordBreakdown {
		item, ok := raw.(map[string]any)
		if !ok {
			continue
		}
		word := quizgen.NormalizeTextValue(item["word"])
		if word == keyWord || word == keyWord+"ๆ" || word+"ๆ" == keyWord {
			return quizgen.NormalizeTextValue(item["meaning"])
		}
	}
	return ""
}

// toQuizQuestion はモデル出力と生成元を合わせてクライアント向けの1問にする。
func toQuizQuestion(
	question quizgen.GeneratedQuizQuestion, source quizSeedSource,
) quizQuestion {
	choicePronunciations := question.ChoicePronunciations
	if choicePronunciations == nil {
		choicePronunciations = []string{}
	}

	return quizQuestion{
		SentenceID:            source.SentenceID,
		ThaiText:              question.ThaiText,
		BlankText:             question.BlankText,
		CorrectAnswer:         question.CorrectAnswer,
		CorrectAnswerMeaning:  question.CorrectAnswerMeaning,
		Choices:               question.Choices,
		ChoicePronunciations:  choicePronunciations,
		Pronunciation:         question.Pronunciation,
		Explanation:           question.Explanation,
		SrsInterval:           source.SrsInterval,
		JapaneseTranslation:   source.JapaneseTranslation,
		SentencePronunciation: source.SentencePronunciation,
		BlankSentencePronunciation: quizgen.BuildBlankSentencePronunciation(
			source.SentencePronunciation, source.Seed.KeyWordPronunciation),
		DummyReasons:   question.DummyReasons,
		SentenceDetail: source.SentenceDetail,
		QuizFormat:     question.QuizFormat,
	}
}

// isQuizSeedSourceReady は生成元として使えるか。使えなければ理由をログに残す。
func isQuizSeedSourceReady(source quizSeedSource) bool {
	if quizgen.IsSeedReady(source.Seed) {
		return true
	}
	log.Printf("quiz_seed_skipped_unresolved_key_word sentenceId=%s keyWord=%q",
		source.SentenceID, source.Seed.KeyWord)
	return false
}

// matchesKeyWord はモデルが返した正解が、こちらの指定した key_word と一致するか。
// 本文が ๆ を付けて書いているときは正解もその表記になるので、ๆ の有無は許す。
func matchesKeyWord(question quizgen.GeneratedQuizQuestion, seed quizgen.QuizSentenceSeed) bool {
	return seed.KeyWord == "" ||
		quizgen.MatchesKeyWord(question.CorrectAnswer, seed.KeyWord)
}

// quoteMarks は分解の語に付いてくる引用符（“เสือ” のように作品名を囲む）。
const quoteMarks = "“”\"'‘’「」『』"

// rescueUnblankableKeyWord は key_word を空欄にできない確認クイズの例文を、
// 分解にある「key_word を含む語」を正解にした例文へ置き換える。
//
// key_word が複合語の一部にしか無い文（พูด に対して分解が พูดคุย）は、
// 学習語のままでは穴埋めも意味当ても作れない。端末に届いた例文は変わらない
// ので、そのままだと利用者はその例文から先へ進めない。本文で実際に読んだ
// 語で出題し、訳と読みもその語の分解から取る。
//
//   - 引用符だけが違う語（“เสือ”）は、引用符を外した語を分解に戻す。
//   - key_word で始まるか終わる語だけを候補にする。途中に文字列として
//     出てくるだけの語（อก に対する เมื่อกี้）は無関係なので使わない。
//   - 逆向き（key_word に含まれる短い語）は無関係な語を拾うので使わない。
//
// 返す payload は複製で、元の map は変えない。見つからなければ found=false。
func rescueUnblankableKeyWord(payload map[string]any) (rescued map[string]any, word string, found bool) {
	keyWord := quizgen.NormalizeTextValue(payload["key_word"])
	wordBreakdown, _ := payload["word_breakdown"].([]any)
	if keyWord == "" || len(wordBreakdown) == 0 {
		return nil, "", false
	}

	pick := -1
	for i, raw := range wordBreakdown {
		item, ok := raw.(map[string]any)
		if !ok {
			continue
		}
		w := strings.Trim(quizgen.NormalizeTextValue(item["word"]), quoteMarks)
		if w == keyWord {
			pick = i // 引用符だけの違い。これが最優先。
			break
		}
		if pick < 0 && w != "" &&
			(strings.HasPrefix(w, keyWord) || strings.HasSuffix(w, keyWord)) {
			pick = i
		}
	}
	if pick < 0 {
		return nil, "", false
	}

	chosen, _ := wordBreakdown[pick].(map[string]any)
	word = strings.Trim(quizgen.NormalizeTextValue(chosen["word"]), quoteMarks)

	rescued = make(map[string]any, len(payload))
	for k, v := range payload {
		rescued[k] = v
	}
	breakdown := make([]any, len(wordBreakdown))
	copy(breakdown, wordBreakdown)
	item := make(map[string]any, len(chosen))
	for k, v := range chosen {
		item[k] = v
	}
	item["word"] = word
	breakdown[pick] = item
	rescued["word_breakdown"] = breakdown
	rescued["key_word"] = word
	rescued["key_word_meaning"] = quizgen.NormalizeTextValue(chosen["meaning"])
	rescued["key_word_pronunciation"] = quizgen.NormalizeTextValue(chosen["pronunciation"])
	return rescued, word, true
}
