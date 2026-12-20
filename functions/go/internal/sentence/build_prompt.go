package sentence

import (
	"fmt"
	"strings"

	"github.com/mnbst/thai-memo/functions/go/internal/lang"
)

// ResolvedParams は抽選で確定した生成パラメータ。
//
// 抽選（時制・関係・サブテーマ）は ResolveGenerationParams が行い、
// 組み立て（BuildPrompt）は確定値だけを受け取る。こう分けておくと
// 組み立て側が決定的になり、プロンプト全文を差分テストで固定できる。
type ResolvedParams struct {
	Topic string
	// TopicOptions は Topic が空のとき LLM に提示する候補。
	TopicOptions []string
	SubTheme     string
	TimeFrame    string
	// TimeKind は TimeFrame の種類（TimeKinds）から引いた言い方。プロンプトの時点の行には
	// こちらを出す。空なら TimeFrame をそのまま出す。context.timeFrame は TimeFrame のまま。
	TimeKind string
	Relation string
	// RelationGiven は Relation を呼び出し側が指定した（抽選していない）回。
	// 指定があればショットの関係で上書きしない。
	RelationGiven bool
	// RelationStatus・RelationSpeaker は Relation を指定しなかった回に引いた
	// 相手の地位（LLM が変えうる既定値）と話し手の性別。Relation は空のまま。
	RelationStatus  string
	RelationSpeaker string
	// Medium は Media の Name。空なら対面の会話と同じ扱い。
	Medium string
	// LengthHint は文の長さ指定の上書き。空なら estimated_vocab から決める。
	// 静的コーパスの生成だけが使う。コーパスの長さはターゲット語の頻度ランクで
	// 決まり、配信時の estimated_vocab では決まらないため。
	LengthHint string
	// SceneMatched は選定時に場面合致でショットを決めた回（premium）。
	// ShotID が空ならショット無し。
	SceneMatched bool
	ShotID       string
}

// DramaSection は BL ドラマ回の専用ブロック。
// ドラマ回でなければゼロ値。
type DramaSection struct {
	Context  string
	Required string
	// Medium は付けた参考例文の媒体（Media の Name）。空なら媒体を変えない。
	Medium string
	// NameKana は登場人物の名前（タイ文字・英字）→ カタカナ。日本語の使い方・文化メモに
	// 残った名前を生成後に置き換える（Request.NameKana へ渡す）。
	NameKana map[string]string
	// NameHangul は NameKana の韓国語版（ko の使い方・文化メモで置き換える）。
	NameHangul map[string]string
	// Names は作品の登場人物の名前。訳の言語に合わせてタイ文字との対応を1行で渡す（dramaNamesLine）。
	// BL ドラマ回だけ。断片は言語を知らずに作るので、行はここで組む。
	Names []DramaName
	// Scene と ShotID は付けたショットの場面と ID。例文 doc に記録して分布を測る。
	Scene  string
	ShotID string
	// NoTime は付けたショットが時点の要らない文（依頼・質問・感想・あいさつ等）か、雰囲気の数文の回である印。
	// 時点の行を外す。付けると参考例文の種類を捨てて出来事を語る文に寄る
	// （時点の要らないショット184文で、依頼・質問の形が 時点あり 30 → 外す 77。合格率は同じ。2026-11-21）。
	NoTime bool
	// NoRelation は付けたショットが特定の相手に向けていない文（昔話の教訓・歴史の説明等）である印。
	// 関係のブロックを出さない。
	NoRelation bool
	// Relation は付けたショットの話し手から見た聞き手の地位・親しさ・話し手の性別。
	// 地位と親しさが決まるショットだけ。抽選した関係の代わりに使う（場面の行が
	// 人物の関係を決めていて、抽選とぶつかるため）。性別が空なら抽選のまま。
	Relation [3]string
}

// RelationAsk は context.relation を LLM に選ばせる回の印（値は BuildPrompt が入れる）。
type RelationAsk struct{ Speaker string }

// Options は context.relation の選択肢（「地位／性別」）。性別が空なら地位だけ。
func (a RelationAsk) Options() []any {
	opts := make([]any, 0, len(relationStatuses))
	for _, s := range relationStatuses {
		if a.Speaker != "" {
			s += "／" + a.Speaker
		}
		opts = append(opts, s)
	}
	return opts
}

// buildRelationPickBlock は関係を LLM に選ばせる回の関係ブロック。
func buildRelationPickBlock(status, speaker string) string {
	if speaker != "" {
		speaker = "話し手は" + speaker + "。"
	}
	return strings.NewReplacer("{speaker}", speaker, "{status}", status).Replace(relationPickBlock)
}

// ApplyShotRelation は付けたショットの関係を Relation に入れる。
// 呼び出し側が関係を指定した回とショットに関係が無い回は何もしない。
func (r *ResolvedParams) ApplyShotRelation(section DramaSection) {
	rel := section.Relation
	if r.RelationGiven || rel[0] == "" || rel[1] == "" {
		return
	}
	speaker := rel[2]
	if speaker == "" {
		if parts := strings.Split(r.Relation, "／"); len(parts) == 3 {
			speaker = parts[2]
		} else {
			speaker = r.RelationSpeaker
		}
	}
	r.Relation = rel[0] + "／" + rel[1]
	if speaker != "" {
		r.Relation += "／" + speaker
	}
}

// BuildPrompt はプロンプトを構築する（free/premium 共通）。
//
// 戻り値は プロンプト文字列 と、生成後に context へ注入する確定値。
// 文体・感情はサーバーで決めないので入らず、LLM が生成して返す。
func BuildPrompt(
	resolved ResolvedParams,
	targetWords []string,
	estimatedVocab int,
	isPremium bool,
	l lang.Lang,
	drama DramaSection,
) (string, map[string]any) {
	diff := GetDifficulty(estimatedVocab)
	if resolved.LengthHint != "" {
		diff.Length = resolved.LengthHint
	}
	promptIsPremium := UsePremiumPromptForVocab(isPremium, estimatedVocab)

	topic := resolved.Topic
	subTheme := resolved.SubTheme
	timeFrame := resolved.TimeFrame
	relation := resolved.Relation
	medium := findMedium(resolved.Medium)
	if !promptIsPremium {
		// free は関係ブロックを持たず、媒体の出し分けもしない。
		medium = Media[0]
	}
	// 相手のいない媒体では関係と時点を外す。時点（さっき・昨日…）が残ると
	// 出来事を語る文に寄り、解説文にならない（書き言葉判定 46% → 外して 78%）。
	if !medium.Addressed {
		relation = ""
		timeFrame = ""
	}
	if drama.NoTime {
		timeFrame = ""
	}
	if drama.NoRelation {
		relation = ""
	}

	// 過去の時点（さっき・昨日や以前）だけ、相手の行動を求める文（依頼・指示・禁止）と
	// 両立しない。【可能な限り反映】の逃げ道は「上位の指示と衝突する場合」に
	// 限られ、文型の選択は LLM の自由なのでこの衝突を拾えない。
	// 条件が確定している時点にだけ但し書きを付ける。
	timeFrameNote := ""
	if timeFrame == TimeFrames[1] || timeFrame == TimeFrames[4] {
		timeFrameNote = "（すでに起きた出来事を述べる文に付ける。" +
			"相手のこれからの行動を求める文にするなら、この時点は落とす）"
	}
	timeFrameLine := ""
	if timeFrame != "" {
		timeFrameLine = fmt.Sprintf("- 話している時点: %s%s\n", timeFrameShown(timeFrame, resolved.TimeKind), timeFrameNote)
	}
	subThemeLine := ""
	if subTheme != "" {
		subThemeLine = fmt.Sprintf("- サブテーマ: %s\n", subTheme)
	}

	// 場面合致で BL にショットが付かなかった回は、ドラマのブロックが無いので
	// ほかのテーマと同じくテーマ・時点・関係の行を出す。
	isDrama := topic == Topics[15] && !(resolved.SceneMatched && drama.Context == "")
	var topicLine string
	switch {
	case isDrama:
		// ドラマ回は場面をドラマ側のブロックが決めるため付けない。
		topicLine = ""
		subThemeLine = ""
		timeFrameLine = ""
		timeFrame = ""
		relation = ""
		medium = Media[0]
	case topic != "":
		topicLine = fmt.Sprintf("- テーマ: %s\n", TopicLabel(topic))
	default:
		// テーマ未確定。候補を列挙してターゲット単語に合うものを選ばせる。
		// 選択肢を閉じることで estimated_vocab のレベル別ゲートは維持される。
		// BLドラマだけは除く。専用ブロックがサーバー側の topic 確定を
		// 前提にしており、LLM が選んでも発火しない。
		// 返ってきた名前は canonicalizeTopic が正式名へ戻す。
		var opts []string
		for _, t := range resolved.TopicOptions {
			if t != Topics[15] {
				opts = append(opts, TopicLabel(t))
			}
		}
		topicLine = "- テーマ: 次から1つ選ぶ（ターゲット単語が最も自然に収まるもの）\n" +
			"  " + strings.Join(opts, "／") + "\n"
	}

	// 関係を指定しなかった回は、抽選した地位を既定に LLM に地位を選ばせ、
	// 「地位／性別」を context.relation に書かせる。RelationAsk は「LLM に生成させる」
	// の印で、SchemaFor が選択肢を enum にしてスキーマに足し、ApplyResponseCompat は上書きしない。
	pickRelation := promptIsPremium && medium.Addressed && !isDrama && !drama.NoRelation &&
		relation == "" && resolved.RelationStatus != ""

	// プロンプトで指定した値のみ確定値として記録する。
	// 欠けたキーは呼び出し側が LLM に生成させる（BuildResponseSchema）。
	context := map[string]any{}
	if topic != "" {
		context["topic"] = topic
	}
	if !isDrama {
		// 偏りを後から集計できるように、サーバーが決めた値は全て残す。
		if subTheme != "" {
			context["subTheme"] = subTheme
		}
		if timeFrame != "" {
			context["timeFrame"] = timeFrame
		}
		if relation != "" {
			context["relation"] = relation
		} else if pickRelation {
			context["relation"] = RelationAsk{Speaker: resolved.RelationSpeaker}
		}
		if promptIsPremium && resolved.Medium != "" {
			context["medium"] = medium.Name
		}
	}

	// ブロックは "\n\n" で連結する。drama 未適用時に空行だけが残らないよう、
	// 空のブロックは積まない。
	var sections []string
	if len(targetWords) > 0 {
		sections = append(sections,
			"【最優先】以下のタイ語単語を必ず含めてください:\n"+
				"<target_words>\n"+strings.Join(targetWords, ", ")+"\n</target_words>")
	}
	if drama.Context != "" {
		sections = append(sections, strings.TrimSpace(drama.Context)+dramaNamesLine(drama.Names, l))
	}
	// 「- 長さ」は難易度制御の実体。外すと帯の差が消える。消さないこと。
	length := diff.Length
	if strings.HasPrefix(length, "〜") {
		length += lengthOverrunNote
	}
	sections = append(sections, fmt.Sprintf(
		"【難易度】\n- 語彙レベル: %s（%s）\n- 長さ: %s",
		diff.Label, diff.VocabHint, length))
	if drama.Required != "" {
		sections = append(sections, strings.TrimSpace(drama.Required))
	}

	elements := topicLine + subThemeLine + timeFrameLine
	if strings.TrimSpace(elements) != "" {
		sections = append(sections,
			"【可能な限り反映】以下の要素を、自然なタイ語になる範囲で取り入れてください。"+
				"上位の指示と衝突する場合は、この要素を落としてください。\n"+
				strings.TrimRight(elements, " \t\n\v\f\r"))
	}

	// 語彙レジスタ制約は末尾に置く（system prompt では守られなかったため）。
	if promptIsPremium {
		sections = append(sections,
			buildRegisterConstraint(topic, targetWords, l, medium.Addressed))
	} else if block := BuildFreeConstraint(targetWords, l); block != "" {
		sections = append(sections, block)
	}

	// 話し手と聞き手の関係は premium のみ（free は入門帯で文が短く、
	// 人称・文末詞を足す余地が無い）。
	if promptIsPremium {
		block := buildMediumConstraint(medium, relation)
		if pickRelation {
			block = buildRelationPickBlock(resolved.RelationStatus, resolved.RelationSpeaker)
		}
		if block != "" {
			sections = append(sections, block)
		}
	}

	// 語クラス別の指示は最末尾（該当するクラスが無ければ付かない）。
	if block := BuildWordClassConstraint(targetWords); block != "" {
		sections = append(sections, block)
	}
	if block := BuildKeyWordNuance(targetWords); block != "" {
		sections = append(sections, block)
	}
	if block := BuildKeyWordOrder(targetWords); block != "" {
		sections = append(sections, block)
	}

	prompt := strings.Join(sections, "\n\n")
	if separateTranslation(l) {
		prompt = dropTranslationLines(prompt)
	}
	return prompt, context
}

// findMedium は名前から媒体を引く。未知・空なら対面の会話。
func findMedium(name string) Medium {
	for _, m := range Media {
		if m.Name == name {
			return m
		}
	}
	return Media[0]
}

// buildMediumConstraint は媒体に応じて末尾ブロックを返す。相手がいる媒体は
// 関係ブロック、いない媒体は mediumBlock。
func buildMediumConstraint(m Medium, relation string) string {
	if !m.Addressed {
		return strings.ReplaceAll(mediumBlock, "{medium}", m.Name)
	}
	return BuildRelationConstraint(relation)
}

// DramaName は登場人物1人の名前（タイ文字・日本語・英語の表記）。
type DramaName struct {
	Thai, Ja, En, Ko string
}

// dramaNamesLine は登場人物の名前を、訳の言語の表記とタイ文字の対応で1行にする。
// 対応を渡さないと、カタカナが揺れる（トト／トートー）、名前を普通の語として訳す
// （ซีอิ๊ว→醤油、เค้ก→ケーキ）。「本文に無い名前は訳に書かない」と禁止で書くと、
// 人称・呼称を名前に置き換える訳が増えた（2026-11-01）ので、訳し方だけを渡す。
func dramaNamesLine(names []DramaName, l lang.Lang) string {
	if len(names) == 0 {
		return ""
	}
	label := "英語"
	switch l {
	case lang.JA:
		label = "日本語"
	case lang.KO:
		label = "韓国語"
	}
	pairs := make([]string, len(names))
	for i, n := range names {
		v := n.En
		switch {
		case l == lang.JA:
			v = n.Ja
		case l == lang.KO && n.Ko != "":
			v = n.Ko
		}
		pairs[i] = n.Thai + "：" + v
	}
	return "\n- 登場人物の名前は次のように訳す（タイ文字：" + label + "）: " + strings.Join(pairs, "、") +
		"\n- japanese_translationはthai_textの文だけを訳す（場面の説明を書かない）。thai_textの人称代名詞・呼称を登場人物の名前に置き換えない"
}
