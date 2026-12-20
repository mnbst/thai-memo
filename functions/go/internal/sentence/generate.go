package sentence

import (
	"context"
	"encoding/json"
	"fmt"
	"log"
	"regexp"
	"sort"
	"strings"
	"unicode/utf8"

	"github.com/mnbst/thai-memo/functions/go/internal/lang"
	"github.com/mnbst/thai-memo/functions/go/internal/quizgen"
	"github.com/mnbst/thai-memo/functions/go/internal/thainlp"
	"github.com/mnbst/thai-memo/functions/go/internal/wordgap"
)

// Generator は LLM を呼んで例文を組み立てる。
type Generator interface {
	// GenerateSentence は system/user プロンプトから構造化レスポンスを得る。
	GenerateSentence(ctx context.Context, systemPrompt, userPrompt string,
		isPremium bool, tierLabel string, schema map[string]any) (map[string]any, error)
}

// ApplyResponseCompat は LLM の省トークン形式を、保存・クライアント互換の形に戻す。
//
//   - target_notes を word_breakdown[].notes に展開する（非対象は空文字）
//   - context.topic / style / emotion にサーバー確定値を注入する
//
// sentence_service.py:_apply_response_compat:404 の移植。
func ApplyResponseCompat(s *Sentence, resolvedContext map[string]any) {
	// 同じ語が複数回 target_notes に出た場合は後勝ち（Python の dict 内包表記）。
	notesByWord := make(map[string]string, len(s.TargetNotes))
	order := make([]string, 0, len(s.TargetNotes))
	for _, item := range s.TargetNotes {
		word := strings.TrimSpace(item.Word)
		if _, seen := notesByWord[word]; !seen {
			order = append(order, word)
		}
		notesByWord[word] = item.Note
	}
	s.TargetNotes = nil

	for i := range s.WordBreakdown {
		word := strings.TrimSpace(s.WordBreakdown[i].Word)
		note := notesByWord[word]
		if note == "" {
			// 完全一致しない場合だけ ๆ の表記ゆれを吸収して探す。
			// 先に見つかったものを採るので、走査順を保つ必要がある。
			for _, key := range order {
				if MatchWord(word, key) {
					note = notesByWord[key]
					break
				}
			}
		}
		s.WordBreakdown[i].Notes = note
	}

	if len(resolvedContext) > 0 {
		merged := make(map[string]any, len(s.Context)+len(resolvedContext))
		for k, v := range s.Context {
			merged[k] = v
		}
		for k, v := range resolvedContext {
			if _, ask := v.(RelationAsk); ask {
				// LLM に選ばせたキー（SchemaFor）。生成値を残す。
				continue
			}
			merged[k] = v
		}
		s.Context = merged
	}
}

// canonicalizeTopic は LLM が候補から選んだテーマ（カッコを外した名前で渡して
// いる）を正式名へ戻す。在庫はテーマを正式名の完全一致で引くため。候補に無い
// テーマを作った場合（「人生・哲学」）は捨てる。サーバーで確定したテーマは触らない。
func canonicalizeTopic(s *Sentence, resolvedContext map[string]any) {
	if _, fixed := resolvedContext["topic"]; !fixed {
		if t, ok := s.Context["topic"].(string); ok {
			if full := CanonicalTopic(t); full != "" {
				s.Context["topic"] = full
			} else {
				delete(s.Context, "topic")
			}
		}
	}
}

// TopicLabel はテーマのカッコ内（下位項目）を外した名前。LLM にはこれを渡す。
// カッコ内を出すと、先頭の項目（趣味ならムエタイ）や場面より下位項目へ寄った。
func TopicLabel(topic string) string {
	label, _, _ := strings.Cut(topic, "（")
	return label
}

// CanonicalTopic は LLM が返したテーマ名を正式名（Topics の値）に戻す。
// カッコを外した名前・正式名・各言語のラベルのどれでも引ける。該当が無ければ ""。
func CanonicalTopic(name string) string {
	name = strings.TrimSpace(name)
	for _, t := range Topics {
		label := TopicLabel(t)
		if name == t || name == label || strings.HasPrefix(name, label+"（") {
			return t
		}
		for _, labels := range contextLabelsByLang {
			head, _, _ := strings.Cut(labels.topics[t], " (")
			if head != "" && strings.EqualFold(name, head) {
				return t
			}
		}
	}
	return ""
}

// EnrichWithNLP は音節分割・発音・品詞を word_breakdown に足し、
// 文全体の発音を組み立てる。
func EnrichWithNLP(s *Sentence, l lang.Lang) {
	enriched, pronunciation, converted := thainlp.Enrich(s.BreakdownWords(), l)
	for i := range s.WordBreakdown {
		s.WordBreakdown[i].Syllables = enriched[i].Syllables
		s.WordBreakdown[i].Pronunciation = enriched[i].Pronunciation
		s.WordBreakdown[i].GrammaticalRole = enriched[i].GrammaticalRole
	}
	// 1語も変換できなかったときだけ既存の発音を残す。
	if converted {
		s.Pronunciation = pronunciation
	}
}

// RepairWordBreakdown は word_breakdown の欠落を、欠落分だけの補完クエリ
// 1 回で埋める。
//
// 文全体は作り直さない（コスト・レイテンシが見合わないため）。補完できなかった
// 場合は文全体の発音だけ thai_text から作り直し、発音が欠けたままにしない。
// sentence_service.py:_repair_word_breakdown:520 の移植。
func RepairWordBreakdown(ctx context.Context, gen Generator, s *Sentence, req *Request) {
	gaps := wordgap.FindGaps(s.ThaiText, s.gapWords())
	if len(gaps) == 0 {
		return
	}

	segments := make([]string, 0, len(gaps))
	for _, g := range gaps {
		segments = append(segments, g.Segment)
	}
	log.Printf("word_breakdown gap detected: %v in %s", segments, s.ThaiText)

	if repairable(gaps) {
		if filled, err := fillGaps(ctx, gen, s, gaps, req); err != nil {
			// 補完の失敗で生成全体を落とさない。
			log.Printf("word_breakdown gap fill failed: %v", err)
		} else if merged, ok := wordgap.ApplyGapWords(
			s.ThaiText, s.gapWords(), gaps, filled); ok {
			applyMerged(s, merged)
			req.enrich(s)
			return
		}
	}

	// RepairPronunciation は「thai_text が空」「変換に失敗」のどちらでも "" を返し、
	// Python 側もその2つでは pronunciation を書き換えない。空を弾いても弾かなくても
	// 差が出るのは「非空の thai_text が空の発音に変換される」場合だけで、これは起きない。
	if pron := wordgap.RepairPronunciation(s.ThaiText); pron != "" {
		s.Pronunciation = pron
	}
}

// repairable は全ての欠落が補完可能か（綴り不一致が混じっていないか）。
func repairable(gaps []wordgap.Gap) bool {
	for _, g := range gaps {
		if g.Index < 0 {
			return false
		}
	}
	return true
}

func fillGaps(
	ctx context.Context, gen Generator, s *Sentence, gaps []wordgap.Gap, req *Request,
) ([]wordgap.Word, error) {
	raw, err := gen.GenerateSentence(ctx,
		wordgap.GapSystemPrompt,
		wordgap.BuildGapPrompt(s.ThaiText, gaps),
		req.IsPremium,
		req.TierLabel+"-gap",
		wordgap.GapResponseSchema())
	if err != nil {
		return nil, err
	}

	var filled struct {
		Words []wordgap.Word `json:"words"`
	}
	if err := remarshal(raw, &filled); err != nil {
		return nil, err
	}
	return filled.Words, nil
}

// applyMerged は補完後の語列を word_breakdown へ戻す。
//
// ApplyGapWords は既存の語を並び順そのままに残して欠落分を挿し込むだけなので、
// 前から突き合わせれば既存の語を特定できる。既存の語は notes を持っている
// （target_notes から展開済み）ので、作り直さずそのまま引き継ぐ。
// NLP の情報はこの直後に付け直すため引き継がなくてよい。
func applyMerged(s *Sentence, merged []wordgap.Word) {
	out := make([]Word, len(merged))
	next := 0
	for i, m := range merged {
		if next < len(s.WordBreakdown) &&
			s.WordBreakdown[next].Word == m.Word &&
			s.WordBreakdown[next].Meaning == m.Meaning {
			out[i] = s.WordBreakdown[next]
			next++
			continue
		}
		out[i] = Word{Word: m.Word, Meaning: m.Meaning}
	}
	s.WordBreakdown = out
}

// Request は 1 文ぶんの生成条件。
type Request struct {
	SystemPrompt string
	Prompt       string
	IsPremium    bool
	TierLabel    string
	// TargetWords は文中に独立した語として出すべき単語。空なら検証しない。
	TargetWords []string
	// ResolvedContext はサーバー側で確定済みのテーマ・文体など。
	// ここに入っているフィールドは LLM に生成させない。
	ResolvedContext map[string]any
	Lang            lang.Lang

	// Enrich は NLP 後処理の差し替え用。nil なら EnrichWithNLP。
	Enrich func(*Sentence, lang.Lang)
	// NameKana は日本語の使い方・文化メモで置き換える名前（DramaSection.NameKana）。
	NameKana map[string]string
	// NameHangul は韓国語の使い方・文化メモで置き換える名前（DramaSection.NameHangul）。
	NameHangul map[string]string
	// Names は登場人物の名前。訳を別に作る言語で、訳の呼び出しへ渡す（DramaSection.Names）。
	Names []DramaName
	// Translator は訳を別に作る言語の訳の担当。nil なら例文と同じ LLM で訳す。
	Translator Generator
}

func (r *Request) enrich(s *Sentence) {
	if r.Enrich != nil {
		r.Enrich(s, r.Lang)
		return
	}
	EnrichWithNLP(s, r.Lang)
}

// GenerateSingle は LLM で 1 文を生成し NLP 後処理を適用する。
//
// ターゲット語が欠けていれば指摘して 1 回だけ作り直す。綴り不一致
// （word_breakdown に thai_text へ無い語がある）も欠落補完では直せないので
// 同じ枠で作り直す。どちらも直らなければエラー。
// sentence_service.py:_generate_single:561 の移植。
func GenerateSingle(ctx context.Context, gen Generator, req Request) (*Sentence, error) {
	currentPrompt := req.Prompt
	var missing []string

	for attempt := 0; attempt <= MaxRetry; attempt++ {
		sys, prompt, schema := req.SystemPrompt, currentPrompt, SchemaFor(req.ResolvedContext, req.Lang)
		if separateTranslation(req.Lang) {
			dropTranslationField(schema)
		}
		if req.Lang != lang.JA {
			sys, prompt, schema = neutralTranslationField(sys), neutralTranslationField(prompt), neutralSchema(schema)
		}
		raw, err := gen.GenerateSentence(ctx, sys, prompt, req.IsPremium, req.TierLabel, schema)
		if err != nil {
			return nil, err
		}
		restoreTranslationField(raw)
		s, err := FromMap(raw)
		if err != nil {
			return nil, fmt.Errorf("LLM_API_ERROR: unexpected structured output: %w", err)
		}

		// 自称の欄は訳を一人称にするための下書き。保存しない。
		selfWords, _ := s.Context[SpeakerSelfWordsField].(string)
		delete(s.Context, SpeakerSelfWordsField)
		ApplyResponseCompat(s, req.ResolvedContext)
		canonicalizeTopic(s, req.ResolvedContext)
		// 軸ラベル（テーマ・文体など）はサーバー側の日本語定数なので、en は英語へ。
		s.Context = LocalizeContext(s.Context, req.Lang)
		switch req.Lang {
		case lang.JA:
			replaceNames(s.Context, req.NameKana)
		case lang.KO:
			replaceNames(s.Context, req.NameHangul)
		}

		compacted := CompactYamok(s.ThaiText)
		text, words := NormalizeThaiSpacing(s.ThaiText, s.BreakdownWords())
		if text != compacted {
			log.Printf("thai_text word-split collapsed: %s -> %s", compacted, text)
		}
		s.ThaiText = text
		for i := range s.WordBreakdown {
			s.WordBreakdown[i].Word = words[i]
		}
		s.WordBreakdown = MergeLoneYamok(s.WordBreakdown)
		req.enrich(s)

		missing = ValidateTargetWords(s.BreakdownWords(), req.TargetWords)
		if len(missing) > 0 {
			log.Printf("Target word validation failed (attempt %d): missing=%v",
				attempt+1, missing)
			currentPrompt = BuildRetryPrompt(req.Prompt, missing)
			continue
		}

		// 綴り不一致は欠落補完では直せないため、1 回だけ作り直す。
		if attempt < MaxRetry && HasUnrepairableBreakdown(s.ThaiText, s.gapWords()) {
			log.Printf("thai_text/word_breakdown mismatch (attempt %d): %s",
				attempt+1, s.ThaiText)
			currentPrompt = BuildMismatchRetryPrompt(req.Prompt, s.ThaiText)
			continue
		}

		RepairWordBreakdown(ctx, gen, s, &req)

		// 訳文・語義の言語が直らなければ文ごと作り直す。やり直しの枠が
		// 残っていなければ、生成を落とすよりは出す（ログには残る）。
		if !RepairLanguage(ctx, gen, s, &req) && attempt < MaxRetry {
			currentPrompt = req.Prompt
			continue
		}
		alignTargetSpelling(s, req.TargetWords)

		// 最後の確認: 確認クイズは先頭のターゲット語（アプリの key_word）を
		// 空欄にして作る。後処理（分かち書きの詰め・欠落補完）で語の切れ目が
		// 変わり、複合語の一部にしか残らなかった文は、配ると確認クイズが
		// 作れず利用者がその例文から進めなくなる。作り直し、直らなければ落とす。
		if kw := firstTarget(req.TargetWords); kw != "" &&
			!quizgen.CanBlankKeyWord(s.ThaiText, kw, s.BreakdownWords()) {
			log.Printf("key word not blankable (attempt %d): key_word=%s text=%s",
				attempt+1, kw, s.ThaiText)
			missing = []string{kw}
			currentPrompt = BuildRetryPrompt(req.Prompt, missing)
			continue
		}
		// タイ語が確定してから訳す。作り直しになる文の訳に費用をかけない。
		if separateTranslation(req.Lang) {
			if err := translateSentence(ctx, gen, s, selfWords, &req); err != nil {
				return nil, err
			}
		}
		return s, nil
	}

	return nil, fmt.Errorf("LLM_API_ERROR: target words missing after retries: %s",
		strings.Join(missing, ", "))
}

// firstTarget は空でない最初のターゲット語を返す。
func firstTarget(targets []string) string {
	for _, t := range targets {
		if t = strings.TrimSpace(t); t != "" {
			return t
		}
	}
	return ""
}

// alignTargetSpelling は ๆ の前の空白だけが違う語を、単語リストの表記
// （ターゲット語）にそろえる。NormalizeThaiSpacing が語の「เร็ว ๆ」を
// 「เร็วๆ」に詰めるため、単語リストに空白入りで載っている語は分解の表記が
// ずれる。本文は詰めたまま（語の突き合わせは空白を無視する）。
func alignTargetSpelling(s *Sentence, targets []string) {
	for _, t := range targets {
		t = strings.TrimSpace(t)
		for i := range s.WordBreakdown {
			w := strings.TrimSpace(s.WordBreakdown[i].Word)
			if w != t && CompactYamok(w) == CompactYamok(t) {
				s.WordBreakdown[i].Word = t
			}
		}
	}
}

// DramaBuilder は BL ドラマ回の専用ブロックを組み立てる。
// 実装は themes/bl_drama.py の移植。nil ならドラマ回でもブロックを付けない。
type DramaBuilder interface {
	BuildDramaSection(targetWords []string) DramaSection
}

// ShotBuilder は BL 以外のテーマ回の参考例文ブロックを組み立てる。
// 実装は internal/themeshots。ショットの無いテーマにはゼロ値を返す。
type ShotBuilder interface {
	// medium は抽選した媒体。その媒体のショットが無ければ会話のショットを返す。
	BuildShotSection(topic string, targetWords []string, medium string) DramaSection
}

// shotSectioner は選定時に決めたショット ID から参考例文ブロックを作る
// （場面合致の回）。themeshots.Builder が実装する。
type shotSectioner interface {
	// shotID が空なら媒体の例文、無ければテーマのショットを雰囲気として返す。
	ShotSectionFor(topic, shotID, medium string, targetWords []string) DramaSection
}

// dramaSectioner は BL のショット ID からドラマのブロックを作る。bldrama.Builder が実装する。
type dramaSectioner interface {
	SectionFor(shotID string) DramaSection
}

// dramaMooder は BL で語に近いセリフが無い回に、語に合う作品の数文と設定のブロックを作る。
// bldrama.Builder が実装する。実装しなければ従来どおりブロックを付けない。
type dramaMooder interface {
	MoodSection(targetWords []string) DramaSection
}

// Service は例文生成の入口。
type Service struct {
	Gen Generator
	// Translator は英語・韓国語の訳の担当（nil なら Gen）。translate.go を参照。
	Translator Generator
	Resolver   *Resolver
	Drama      DramaBuilder
	// Shots は nil ならテーマ回の参考例文を付けない。
	Shots ShotBuilder
}

// SceneSection はテーマ回の場面ブロック（BL ドラマ回・参考例文の回）を返す。
// 該当しなければゼロ値。参考例文の場面はサブテーマの代わりなので、付けたときは
// resolved のサブテーマを空にする。関係の指定は残す。
//
// プロンプトを自前で組む cmd/pilot・cmd/gencorpus もこれを通す。
func (s *Service) SceneSection(resolved *ResolvedParams, targetWords []string) DramaSection {
	if resolved.SceneMatched {
		return s.matchedSection(resolved, targetWords)
	}
	if resolved.Topic == Topics[15] {
		resolved.Medium = Media[0].Name
		if s.Drama == nil {
			return DramaSection{}
		}
		return s.Drama.BuildDramaSection(targetWords)
	}
	if s.Shots == nil || resolved.Topic == "" {
		// 相手のいない媒体は参考例文とセットでしか使わない。付かないなら会話へ戻す。
		resolved.Medium = Media[0].Name
		return DramaSection{}
	}
	section := s.Shots.BuildShotSection(resolved.Topic, targetWords, resolved.Medium)
	if section.Context != "" {
		resolved.SubTheme = ""
	}
	resolved.ApplyShotRelation(section)
	// 文体は参考例文が決める。付けた例文の媒体に揃え、関係ブロック等の出し分けを合わせる。
	if section.Medium != "" {
		resolved.Medium = section.Medium
	} else {
		resolved.Medium = Media[0].Name
	}
	return section
}

// matchedSection は場面合致の回（premium）のブロック。選定時に決めたショットを
// そのまま使い、ここでは引き直さない。ショットが無ければ語と合わない1文は付けず、
// テーマのショットを雰囲気として数文付ける（BL はドラマの場面が大事なので付けない）。会話以外の媒体の例文は従来どおり媒体で付ける。
func (s *Service) matchedSection(resolved *ResolvedParams, targetWords []string) DramaSection {
	resolved.SubTheme = ""
	if resolved.Topic == Topics[15] {
		resolved.Medium = Media[0].Name
		if resolved.ShotID == "" {
			if m, ok := s.Drama.(dramaMooder); ok {
				return m.MoodSection(targetWords)
			}
			return DramaSection{}
		}
		d, ok := s.Drama.(dramaSectioner)
		if !ok {
			return DramaSection{}
		}
		return d.SectionFor(resolved.ShotID)
	}
	sh, ok := s.Shots.(shotSectioner)
	if !ok || resolved.Topic == "" {
		resolved.Medium = Media[0].Name
		return DramaSection{}
	}
	section := sh.ShotSectionFor(resolved.Topic, resolved.ShotID, resolved.Medium, targetWords)
	resolved.ApplyShotRelation(section)
	if section.Medium != "" {
		resolved.Medium = section.Medium
	} else {
		resolved.Medium = Media[0].Name
	}
	return section
}

// GenerateSentence は LLM で例文を生成し、NLP 後処理を適用する。
// sentence_service.py:generate_sentence:667 の移植。
func (s *Service) GenerateSentence(
	ctx context.Context, params map[string]any, isPremium bool,
	targetWords []string, estimatedVocab int, l lang.Lang,
) (*Sentence, error) {
	return s.GenerateSentenceWithNotes(ctx, params, isPremium, targetWords, estimatedVocab, l, nil)
}

// GenerateSentenceWithNotes は GenerateSentence に差し戻しの指摘を足して生成する。
// notes は BuildRetryConstraint でプロンプト末尾へ置く。空なら GenerateSentence と同じ。
func (s *Service) GenerateSentenceWithNotes(
	ctx context.Context, params map[string]any, isPremium bool,
	targetWords []string, estimatedVocab int, l lang.Lang, notes []string,
) (*Sentence, error) {
	// ラベルはログと費用集計用なので、実際のティアのまま残す。
	tierLabel := "free"
	if isPremium {
		tierLabel = "premium"
	}

	resolved := s.Resolver.Resolve(ctx, params, targetWords, estimatedVocab)

	// ドラマ回は場面をドラマ側のブロックが決めるので、テーマ・サブテーマ・
	// 時点・関係の行を出さない（BuildPrompt 側で落とす）。
	drama := s.SceneSection(&resolved, targetWords)

	// 例文の作り（プロンプト・モデル・thinking）は free も premium と同じにする。
	// free と premium の差は語の選び方（語彙上限）とテーマの決め方だけで、
	// 長さ・難易度は estimatedVocab が決める。free のリアルタイム生成は週十数回で、
	// 揃えても費用はほぼ変わらない（2026-10-05 実測 $0.00224 → $0.00255/回）。
	prompt, resolvedContext := BuildPrompt(
		resolved, targetWords, estimatedVocab, true, l, drama)
	if block := BuildRetryConstraint(notes); block != "" {
		prompt += "\n\n" + block
	}

	out, err := GenerateSingle(ctx, s.Gen, Request{
		SystemPrompt:    SystemPrompt(true, l),
		Prompt:          prompt,
		IsPremium:       true,
		TierLabel:       tierLabel,
		TargetWords:     targetWords,
		ResolvedContext: resolvedContext,
		Lang:            l,
		NameKana:        drama.NameKana,
		NameHangul:      drama.NameHangul,
		Names:           drama.Names,
		Translator:      s.Translator,
	})
	if out != nil {
		out.Scene, out.ShotID = drama.Scene, drama.ShotID
	}
	return out, err
}

// replaceNames は使い方・文化メモに出た names のキー（タイ文字・英字の名前）を値に置き換える。
// 長い名前から置き換え、短い名前が長い名前の一部（โก๋หนึ่ง の中の หนึ่ง 等）を壊さないようにする。
// 英字は単語の途中（Er が Error の一部になる等）では置き換えない。
func replaceNames(ctx map[string]any, names map[string]string) {
	if len(names) == 0 {
		return
	}
	keys := make([]string, 0, len(names))
	for k := range names {
		keys = append(keys, k)
	}
	sort.Slice(keys, func(i, j int) bool { return len(keys[i]) > len(keys[j]) })
	for _, field := range []string{"usage_scenarios", "cultural_notes"} {
		text, ok := ctx[field].(string)
		if !ok || text == "" {
			continue
		}
		for _, k := range keys {
			if k[0] < utf8.RuneSelf {
				text = regexp.MustCompile(`\b`+regexp.QuoteMeta(k)+`\b`).ReplaceAllString(text, names[k])
			} else {
				text = strings.ReplaceAll(text, k, names[k])
			}
		}
		ctx[field] = text
	}
}

// neutralTranslationField は LLM に見せる訳の欄の名前を translation にする（ja 以外）。
// 英訳・韓国語訳に japanese という名前の欄を書かせない（以前は「フィールド名は japanese
// だが英語で書く」と断り書きを付けていた）。保存・アプリの名前（japanese_translation）は
// 変えず、応答を受けたら restoreTranslationField で戻す。
// 2026-11-20 に英訳の手順を英語にしたのと合わせて測り、英訳の意味のずれ 11→7/50（Codex の
// 判定の揺れ ±3 の内側）。悪化した指標は無い。
func neutralTranslationField(s string) string {
	return strings.ReplaceAll(s, "japanese_translation", "translation")
}

// restoreTranslationField は応答の translation を保存用の japanese_translation へ戻す。
func restoreTranslationField(raw map[string]any) {
	if v, ok := raw["translation"]; ok {
		raw["japanese_translation"] = v
		delete(raw, "translation")
	}
}

// neutralSchema は応答の形式の japanese_translation を translation にした写しを返す。
func neutralSchema(schema map[string]any) map[string]any {
	b, err := json.Marshal(schema)
	if err != nil {
		return schema
	}
	var out map[string]any
	if err := json.Unmarshal([]byte(neutralTranslationField(string(b))), &out); err != nil {
		return schema
	}
	return out
}
