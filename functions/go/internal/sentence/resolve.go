package sentence

import (
	"context"
	"log"
	"math/rand"
	"strings"
)

// SubThemeFinder はテーマのサブテーマを 1 つ選ぶ。
// 実装は internal/embeddings.Store。
type SubThemeFinder interface {
	FindBestSubTheme(ctx context.Context, word string, subThemes []string) (string, error)
}

// Resolver は生成パラメータのうち、抽選や embedding が要る部分を確定する。
//
// 確定した値だけを BuildPrompt へ渡すことで、組み立て側を決定的に保つ。
type Resolver struct {
	// Rand は抽選に使う。nil なら共有の乱数源。テストで固定する。
	Rand *rand.Rand
	// SubThemes は nil ならサブテーマを選ばない（プロンプトに行が出ない）。
	SubThemes SubThemeFinder
}

func (r *Resolver) choice(items []string) string {
	if len(items) == 0 {
		return ""
	}
	if r.Rand != nil {
		return items[r.Rand.Intn(len(items))]
	}
	return items[rand.Intn(len(items))]
}

// DrawRelation は地位×親密度×話し手の性別を1つずつ引いて
// 「地位／親密度／性別」の形で返す。
func (r *Resolver) DrawRelation() string {
	return r.choice(relationStatuses) + "／" + r.choice(relationIntimacy) +
		"／" + r.choice(relationSpeakers)
}

// genderedTargets は話し手の性別を決めるターゲット語。抽選の性別とぶつかると
// 「女性が ผม/ครับ を使う」文になる。
var genderedTargets = map[string]string{
	"ผม": "男性", "ครับ": "男性",
	"ดิฉัน": "女性", "ค่ะ": "女性", "คะ": "女性",
}

// speakerForTargets はターゲット語が決める話し手の性別を返す。決まらなければ空。
func speakerForTargets(targetWords []string) string {
	for _, w := range targetWords {
		if s := genderedTargets[strings.TrimSpace(w)]; s != "" {
			return s
		}
	}
	return ""
}

// writtenHeavyTopics は解説・紹介文を対面の会話と同じ重みで引くテーマ。
// 祭り・寺の専門語は会話の形だと連語が崩れやすい（2026-11-16、会話 8/33・解説文 1/17）。
var writtenHeavyTopics = map[string]bool{Topics[11]: true, Topics[12]: true}

// mediumWeight は topic での m の重み。
func mediumWeight(m Medium, topic string) int {
	if writtenHeavyTopics[topic] && m.Name != Media[0].Name {
		return Media[0].Weight
	}
	return m.Weight
}

// DrawMedium は Media を重み付きで1つ引く。
func (r *Resolver) DrawMedium(topic string) string {
	if r.Rand != nil {
		return drawMedium(topic, r.Rand.Intn)
	}
	return drawMedium(topic, rand.Intn)
}

// mediumFor は key_word が word の回の媒体を決める。書き言葉の語（IsWrittenWord）は
// 対面の会話だと硬く浮く（ดั่ง・ใด・ตราบใดที่、2026-12-02）ので解説・紹介文にする。
// BL は会話に固定。テーマに解説文の参考例文が無ければ、生成時に会話へ戻る（BuildShotSection）。
// それ以外は drawMedium で引く。
func mediumFor(word, topic string, intn func(int) int) string {
	if topic != BLTopic && IsWrittenWord(word) {
		return Media[1].Name
	}
	return drawMedium(topic, intn)
}

// drawMedium は topic の重みで Media を1つ引く（選定時にも使う。TargetWord.Medium）。
func drawMedium(topic string, intn func(int) int) string {
	total := 0
	for _, m := range Media {
		total += mediumWeight(m, topic)
	}
	n := intn(total)
	for _, m := range Media {
		w := mediumWeight(m, topic)
		if n < w {
			return m.Name
		}
		n -= w
	}
	return Media[0].Name
}

// Resolve は例文生成パラメータを確定する。
//
// クライアント指定値を優先し、未指定ならティアに応じた候補からランダム選択する。
// 自動選択時は estimatedVocab に応じて topic の候補プールを絞る。
//
// topic だけは未指定でも埋めず "" のまま返す。候補は TopicOptions に入るので、
// 呼び出し側がプロンプトに列挙して LLM に選ばせる（2026-08-06。find_best_topic が
// 閾値未達で諦めた場合もここを空で通し、レベル別ゲートは候補側で効かせる）。
// prompts.py:resolve_generation_params:916 の移植。
func (r *Resolver) Resolve(
	ctx context.Context, params map[string]any,
	targetWords []string, estimatedVocab int,
) ResolvedParams {
	resolved := ResolvedParams{
		// 2026-08-14: free 専用プール（FREE_TOPICS）は廃止。クライアントは
		// テーマを送らないので、tier でプールを分けても選択肢の差にならなかった。
		TopicOptions: OmakaseTopicPool(estimatedVocab),
		Topic:        strParam(params, "topic"),
	}

	// 2026-08-05 追加の軸。「いつのことを言うか」を決める。一様に引くと
	// key_word と衝突する（พรุ่งนี้ に過去の時点）ので、語が自然に置ける時点から引く。
	resolved.TimeFrame = strParam(params, "timeFrame")
	if resolved.TimeFrame == "" {
		resolved.TimeFrame = r.choice(TimeFrameCandidates(targetWords))
	}
	// 時点の種類（未来なら予定・意志・見通し・願望）を、語が自然に置けるものから引く。
	resolved.TimeKind = r.choice(TimeKindCandidates(resolved.TimeFrame, targetWords))

	// 話し手と聞き手の関係。key_word ともテーマとも衝突しない直交軸
	// （2026-08-22 追加）。
	resolved.Relation = strParam(params, "relation")
	resolved.RelationGiven = resolved.Relation != ""
	// 指定が無ければ、地位は抽選した値を既定にし、ターゲット語とぶつかるときだけ
	// LLM が変える（2026-11-13。抽選の固定だと มึง・ที่รัก 等と食い違い、全部任せると
	// 「対等」に寄る）。親しさは渡さない。性別は LLM に任せると男性に偏るので抽選。
	if resolved.Relation == "" {
		resolved.RelationStatus = r.choice(relationStatuses)
		resolved.RelationSpeaker = speakerForTargets(targetWords)
		if resolved.RelationSpeaker == "" {
			resolved.RelationSpeaker = r.choice(relationSpeakers)
		}
	}

	// 文が載る媒体（2026-10-07 追加）。書き言葉の文体はここからしか出ない。
	resolved.Medium = strParam(params, "medium")
	if resolved.Medium == "" {
		word := ""
		if len(targetWords) > 0 {
			word = targetWords[0]
		}
		intn := rand.Intn
		if r.Rand != nil {
			intn = r.Rand.Intn
		}
		resolved.Medium = mediumFor(word, resolved.Topic, intn)
	}

	// 場面合致の回（premium）は選定時に決めたショットを使い、サブテーマは引かない
	// （場面に一本化）。ショットが空なら雰囲気の数文で作る。
	if matched, _ := params[sceneMatchedParam].(bool); matched {
		resolved.SceneMatched = true
		resolved.ShotID = strParam(params, shotIDParam)
		return resolved
	}

	subThemes := topicSubThemes[resolved.Topic]
	if len(subThemes) > 0 && len(targetWords) > 0 && r.SubThemes != nil {
		sub, err := r.SubThemes.FindBestSubTheme(ctx, targetWords[0], subThemes)
		if err != nil {
			// サブテーマは無くても文は作れる。embedding の失敗で生成を止めない。
			log.Printf("sub_theme の選出に失敗: %v", err)
		} else {
			resolved.SubTheme = sub
		}
	}

	return resolved
}

// 選定から生成へショットを渡すパラメータ名。クライアントの params は
// effectiveGenerationParams が許可したキーしか通さないので、外からは入らない。
const (
	sceneMatchedParam = "sceneMatched"
	shotIDParam       = "shotID"
)

// strParam は params[key] を文字列で取り出す。Python の
// params.get(key) or "" と同じ。
//
// 前後の空白は落とさない（Python 版もそのままプロンプトへ入れる）。
// 文字列以外は空扱いにする。Python はそのまま通すが、クライアントは
// これらのパラメータを送らないので実入力には現れない。
func strParam(params map[string]any, key string) string {
	s, _ := params[key].(string)
	return s
}
