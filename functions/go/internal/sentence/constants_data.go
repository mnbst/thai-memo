// 旧Python実装（constants.py）から写した定数データ。Python 実装は削除済みで
// 再生成元は無く、ここが現在の正本。直接編集してよい。
// 変更後は各 golden test の期待値の更新が要る。

package sentence

import "github.com/mnbst/thai-memo/functions/go/internal/lang"

// Styles は生成する例文の文体バリエーション（constants.STYLES）。
var Styles = []string{
	"ニュース記事体（客観的・フォーマルな報道文体）",
	"口語体（友達同士のカジュアルな話し言葉）",
	"丁寧語（フォーマルな敬語・丁寧な表現）",
	"SNS・テキストメッセージ（略語・絵文字・短い表現）",
	"物語・文学体（描写的・書き言葉的な表現）",
}

// Topics は例文のテーマ（constants.TOPICS）。
var Topics = []string{
	"あいさつ（朝・昼・夜、初対面、再会、別れ、電話）",
	"食べ物（注文、感想、屋台、辛さ調整、アレルギー）",
	"旅行（ホテル、道案内、観光地、空港、ツアー）",
	"仕事（報告・連絡・相談、打ち合わせ、残業申請、同僚雑談）",
	"家族（家族紹介、子育て、親への感謝、兄弟、家族行事）",
	"買い物（値段交渉、サイズ・色の確認、返品、ナイトマーケット）",
	"交通（Grab、BTS、バイタク、ソンテウ、渋滞）",
	"健康（症状説明、薬局、マッサージ、健康診断）",
	"天気（暑さ、雨季、台風、日焼け対策）",
	"趣味（ムエタイ、音楽、映画、ゴルフ、SNS、ゲーム）",
	"学校（授業中、宿題、試験、放課後、語学学校）",
	"宗教・信仰（寺院マナー、托鉢、お守り、僧侶への話し方、仏教行事）",
	"伝統・祭り（ソンクラーン、ロイクラトン、王室行事、地域の伝統料理）",
	"礼儀作法（ワイの使い分け、敬語、タブー、食事マナー、贈り物）",
	"恋愛・男女関係（告白、デート、甘い言葉、遠距離、別れ、仲直り）",
	"タイBLドラマ（告白、すれ違い、再会、嫉妬、裏切り、仲直り、壁ドン、あだ名呼び）",
	"推し活（ライブ、チケット、グッズ、握手会、出待ち）",
}

// LifeTopic と TravelTopic は、ヒアリングの用途（タイで暮らす／旅行）に合わせて
// 個別テーマをまとめたテーマ。テーマ選択の画面にはこちらだけを出す。
//
// まとめたテーマは選定の入口だけで、例文は中身の個別テーマで作る
// （TargetWordSelector が語ごとに中身の1つへ解決する）。キャッシュ・保存される
// context.topic・参考例文は個別テーマのまま使う。
const (
	LifeTopic   = "タイ暮らし（買い物、交通、健康、家族、天気、食べ物）"
	TravelTopic = "タイ旅行（観光、ホテル、交通、買い物、食べ物）"
)

// TopicGroups はまとめたテーマと、その中身の個別テーマ。
// タイ旅行の天気・健康は名前に出さない（識別子は端末と共有のため変えない）。
// 入れると場面の付く語（頻度上位5000語）が 49% → 58% になる（2026-10-29）。
var TopicGroups = map[string][]string{
	LifeTopic:   {Topics[5], Topics[6], Topics[7], Topics[4], Topics[8], Topics[1]},
	TravelTopic: {Topics[2], Topics[6], Topics[5], Topics[1], Topics[8], Topics[7]},
}

// GrammarFocuses は文法の焦点（constants.GRAMMAR_FOCUSES）。
var GrammarFocuses = []string{
	"平叙文（基本の肯定文）",
	"疑問文（〜ไหม？〜มั้ย？など）",
	"否定文（ไม่〜、ไม่ได้〜など）",
	"条件文（ถ้า〜、หาก〜など）",
	"比較表現（กว่า、เหมือนなど）",
	"命令・依頼（〜นะ、〜ด้วยなど）",
	"可能表現（ได้、เป็นなど）",
	"過去・完了（แล้ว、เคยなど）",
	"助詞・接続詞（แต่、และ、หรือなど）",
}

// TimeFrames は時制の枠（constants.TIME_FRAMES）。
var TimeFrames = []string{
	"今まさに起きていること",
	"さっき起きた出来事",
	"これからの予定",
	"いつもの習慣",
	"昨日や以前の出来事",
}

// topicLabelsEN はテーマの英語ラベル（constants.TOPIC_LABELS_EN）。
var topicLabelsEN = map[string]string{
	"あいさつ（朝・昼・夜、初対面、再会、別れ、電話）":                 "Greetings (morning, noon, night, first meeting, reunion, farewell, phone)",
	"食べ物（注文、感想、屋台、辛さ調整、アレルギー）":                 "Food (ordering, impressions, street stalls, spice level, allergies)",
	"旅行（ホテル、道案内、観光地、空港、ツアー）":                   "Travel (hotels, directions, sights, airport, tours)",
	"仕事（報告・連絡・相談、打ち合わせ、残業申請、同僚雑談）":             "Work (reporting, meetings, overtime requests, chatting with coworkers)",
	"家族（家族紹介、子育て、親への感謝、兄弟、家族行事）":               "Family (introductions, parenting, thanking parents, siblings, family events)",
	"買い物（値段交渉、サイズ・色の確認、返品、ナイトマーケット）":           "Shopping (haggling, size and color, returns, night markets)",
	"交通（Grab、BTS、バイタク、ソンテウ、渋滞）":                "Getting around (Grab, BTS, motorbike taxi, songthaew, traffic)",
	"健康（症状説明、薬局、マッサージ、健康診断）":                   "Health (describing symptoms, pharmacy, massage, checkups)",
	"天気（暑さ、雨季、台風、日焼け対策）":                       "Weather (heat, rainy season, storms, sun protection)",
	"趣味（ムエタイ、音楽、映画、ゴルフ、SNS、ゲーム）":               "Hobbies (Muay Thai, music, movies, golf, social media, games)",
	"学校（授業中、宿題、試験、放課後、語学学校）":                   "School (in class, homework, exams, after school, language school)",
	"宗教・信仰（寺院マナー、托鉢、お守り、僧侶への話し方、仏教行事）":         "Religion and faith (temple etiquette, alms giving, amulets, speaking to monks, Buddhist holidays)",
	"伝統・祭り（ソンクラーン、ロイクラトン、王室行事、地域の伝統料理）":        "Traditions and festivals (Songkran, Loi Krathong, royal ceremonies, regional dishes)",
	"礼儀作法（ワイの使い分け、敬語、タブー、食事マナー、贈り物）":           "Etiquette (the wai, honorifics, taboos, table manners, gifts)",
	"恋愛・男女関係（告白、デート、甘い言葉、遠距離、別れ、仲直り）":          "Romance (confessions, dates, sweet talk, long distance, breakups, making up)",
	"タイBLドラマ（告白、すれ違い、再会、嫉妬、裏切り、仲直り、壁ドン、あだ名呼び）": "Thai BL drama (confessions, misunderstandings, reunions, jealousy, betrayal, making up, kabedon, nicknames)",
	"推し活（ライブ、チケット、グッズ、握手会、出待ち）":                "Fan life (concerts, tickets, merch, handshake events, waiting for idols)",
}

// styleLabelsEN は文体の英語ラベル（constants.STYLE_LABELS_EN）。
var styleLabelsEN = map[string]string{
	"ニュース記事体（客観的・フォーマルな報道文体）":    "News article style (objective, formal reporting)",
	"口語体（友達同士のカジュアルな話し言葉）":       "Casual spoken style (how friends talk)",
	"丁寧語（フォーマルな敬語・丁寧な表現）":        "Polite style (formal, respectful expressions)",
	"SNS・テキストメッセージ（略語・絵文字・短い表現）": "Social media / text message style (abbreviations, emoji, short phrases)",
	"物語・文学体（描写的・書き言葉的な表現）":       "Narrative / literary style (descriptive, written language)",
}

// timeFrameLabelsEN は時制の英語ラベル（constants.TIME_FRAME_LABELS_EN）。
var timeFrameLabelsEN = map[string]string{
	"今まさに起きていること": "Happening right now",
	"さっき起きた出来事":   "Something that just happened",
	"これからの予定":     "An upcoming plan",
	"いつもの習慣":      "A regular habit",
	"昨日や以前の出来事":   "Something from yesterday or earlier",
}

// subThemeLabelsEN はサブテーマの英語ラベル（constants.SUB_THEME_LABELS_EN）。
// 外側のキーはテーマ。
var subThemeLabelsEN = map[string]map[string]string{
	"あいさつ（朝・昼・夜、初対面、再会、別れ、電話）": {
		"朝":   "morning",
		"昼":   "midday",
		"夜":   "evening",
		"初対面": "meeting for the first time",
		"再会":  "meeting again",
		"別れ":  "saying goodbye",
		"電話":  "on the phone",
	},
	"食べ物（注文、感想、屋台、辛さ調整、アレルギー）": {
		"注文":     "ordering",
		"感想":     "giving impressions",
		"屋台":     "street stalls",
		"辛さ調整":   "adjusting spice level",
		"アレルギー":  "allergies",
		"コラボカフェ": "a collab cafe",
	},
	"旅行（ホテル、道案内、観光地、空港、ツアー）": {
		"ホテル":    "hotels",
		"道案内":    "directions",
		"観光地":    "sights",
		"空港":     "the airport",
		"ツアー":    "tours",
		"ロケ地めぐり": "visiting filming locations",
	},
	"仕事（報告・連絡・相談、打ち合わせ、残業申請、同僚雑談）": {
		"報告・連絡・相談": "reporting and consulting",
		"打ち合わせ":    "meetings",
		"残業申請":     "requesting overtime",
		"同僚雑談":     "small talk with coworkers",
	},
	"家族（家族紹介、子育て、親への感謝、兄弟、家族行事）": {
		"家族を紹介する":    "introducing your family",
		"子どもに言い聞かせる": "telling a child what to do",
		"親に礼を言う":     "thanking a parent",
		"兄弟に頼みごとをする": "asking a sibling for a favor",
		"家族の集まりに誘う":  "inviting family to a gathering",
	},
	"買い物（値段交渉、サイズ・色の確認、返品、ナイトマーケット）": {
		"値段交渉":     "haggling",
		"サイズ・色の確認": "checking size and color",
		"返品":       "returns",
		"ナイトマーケット": "night markets",
		"推しのコラボ商品": "merch featuring a favorite star",
	},
	"交通（Grab、BTS、バイタク、ソンテウ、渋滞）": {
		"Grab": "Grab",
		"BTS":  "the BTS",
		"バイタク": "motorbike taxis",
		"ソンテウ": "songthaew",
		"渋滞":   "traffic jams",
	},
	"健康（症状説明、薬局、マッサージ、健康診断）": {
		"症状説明":  "describing symptoms",
		"薬局":    "the pharmacy",
		"マッサージ": "massage",
		"健康診断":  "health checkups",
	},
	"天気（暑さ、雨季、台風、日焼け対策）": {
		"暑さ":    "the heat",
		"雨季":    "the rainy season",
		"台風":    "storms",
		"日焼け対策": "sun protection",
	},
	"趣味（ムエタイ、音楽、映画、ゴルフ、SNS、ゲーム）": {
		"ムエタイ":      "Muay Thai",
		"音楽":        "music",
		"映画":        "movies",
		"ゴルフ":       "golf",
		"SNS":       "social media",
		"ゲーム":       "games",
		"ライブ遠征":     "concert trips",
		"推しの配信":     "a favorite star's livestream",
		"推しに伝えたい言葉": "words for a favorite star",
		"ファン同士の交流":  "chatting with other fans",
	},
	"学校（授業中、宿題、試験、放課後、語学学校）": {
		"授業中":  "during class",
		"宿題":   "homework",
		"試験":   "exams",
		"放課後":  "after school",
		"語学学校": "language school",
	},
	"宗教・信仰（寺院マナー、托鉢、お守り、僧侶への話し方、仏教行事）": {
		"寺院マナー":       "temple etiquette",
		"托鉢":          "alms giving",
		"お守り":         "amulets",
		"僧侶への話し方":     "speaking to monks",
		"仏教行事":        "Buddhist holidays",
		"推しの誕生日のタンブン": "making merit for a favorite star's birthday",
	},
	"伝統・祭り（ソンクラーン、ロイクラトン、王室行事、地域の伝統料理）": {
		"ソンクラーン":  "Songkran",
		"ロイクラトン":  "Loi Krathong",
		"王室行事":    "royal ceremonies",
		"地域の伝統料理": "regional dishes",
	},
	"礼儀作法（ワイの使い分け、敬語、タブー、食事マナー、贈り物）": {
		"目上の人に挨拶する":  "greeting someone senior",
		"改まった言い方で頼む": "making a polite request",
		"誘いを断る":      "declining an invitation",
		"食事に招かれる":    "being invited to a meal",
		"贈り物を渡す":     "handing over a gift",
		"冠婚葬祭のあいさつ":  "words for weddings, funerals and other ceremonies",
	},
	"恋愛・男女関係（告白、デート、甘い言葉、遠距離、別れ、仲直り）": {
		"告白":   "confessing feelings",
		"デート":  "dates",
		"甘い言葉": "sweet talk",
		"遠距離":  "long distance",
		"別れ":   "breaking up",
		"仲直り":  "making up",
	},
	"タイBLドラマ（告白、すれ違い、再会、嫉妬、裏切り、仲直り、壁ドン、あだ名呼び）": {
		"告白":    "confessing feelings",
		"すれ違い":  "misunderstandings",
		"再会":    "reuniting",
		"嫉妬":    "jealousy",
		"裏切り":   "betrayal",
		"仲直り":   "making up",
		"壁ドン":   "kabedon",
		"あだ名呼び": "nicknames",
		"同棲":    "living together",
		"片想い":   "unrequited love",
	},
}

// InterviewGoalTopics はヒアリングの goal ごとのテーマ候補
// （constants.INTERVIEW_GOAL_TOPICS）。値は TOPICS の要素。
var InterviewGoalTopics = map[string][]string{
	"travel": {TravelTopic},
	"work": {
		"仕事（報告・連絡・相談、打ち合わせ、残業申請、同僚雑談）",
		"あいさつ（朝・昼・夜、初対面、再会、別れ、電話）",
	},
	"live": {LifeTopic},
	"culture": {
		"タイBLドラマ（告白、すれ違い、再会、嫉妬、裏切り、仲直り、壁ドン、あだ名呼び）",
		"伝統・祭り（ソンクラーン、ロイクラトン、王室行事、地域の伝統料理）",
		"趣味（ムエタイ、音楽、映画、ゴルフ、SNS、ゲーム）",
		"恋愛・男女関係（告白、デート、甘い言葉、遠距離、別れ、仲直り）",
	},
}

// BLTopic は BL ドラマ回のテーマ（constants.BL_TOPIC = TOPICS[15]）。
const BLTopic = "タイBLドラマ（告白、すれ違い、再会、嫉妬、裏切り、仲直り、壁ドン、あだ名呼び）"

// FreeBLTopicRate は free ティアで BL テーマを引く確率
// （constants.FREE_BL_TOPIC_RATE）。
const FreeBLTopicRate = 0.1

// OshiTopic は推し活のテーマ（Topics[16]）。premium だけに出す。free の自動選択の
// 候補には入れない（ChooseTopic）。
const OshiTopic = "推し活（ライブ、チケット、グッズ、握手会、出待ち）"

// responseJSONSchemaJSON は constants.RESPONSE_JSON_SCHEMA。
// 構造が深いので JSON のまま持ち、必要なときにデコードして組み立てる。
const responseJSONSchemaJSON = `{"type": "object", "additionalProperties": false, "properties": {"thai_text": {"type": "string", "description": "タイ語の例文テキスト（例: สวัสดีครับ）"}, "japanese_translation": {"type": "string", "description": "例文の日本語訳"}, "word_breakdown": {"type": "array", "description": "例文を構成する各単語と日本語の意味。最大20件。", "items": {"type": "object", "additionalProperties": false, "properties": {"word": {"type": "string", "description": "タイ語の単語（例: สวัสดี）"}, "meaning": {"type": "string", "description": "単語の意味を必ず日本語で記述すること（英語不可）"}}, "required": ["word", "meaning"]}}, "target_notes": {"type": "array", "description": "ターゲット単語のみの補足。ターゲット単語が無ければ空配列。", "items": {"type": "object", "additionalProperties": false, "properties": {"word": {"type": "string", "description": "対象のタイ語単語（word_breakdown の word と一致させる）"}, "note": {"type": "string", "description": "用法・ニュアンス・類語との違い（日本語、50文字以内）"}}, "required": ["word", "note"]}}, "context": {"type": "object", "additionalProperties": false, "properties": {"usage_scenarios": {"type": "string", "description": "使用場面の説明。日本語で、50文字以内（タイ語・英語不可）。"}, "speaker_self_words": {"type": "string", "description": "thai_text の中で話し手自身を指す語（名前・พี่ 等の呼称）。人称代名詞は含めない。無ければ空文字"}, "cultural_notes": {"type": "string", "description": "文化的な補足情報。日本語で、50文字以内（タイ語・英語不可）。"}}, "required": ["usage_scenarios", "speaker_self_words", "cultural_notes"]}}, "required": ["thai_text", "context", "japanese_translation", "word_breakdown", "target_notes"]}`

// contextGeneratableFieldsJSON は constants._CONTEXT_GENERATABLE_FIELDS。
const contextGeneratableFieldsJSON = `{"topic": {"type": "string", "description": "テーマ（例: あいさつ）"}, "style": {"type": "string", "description": "実際に書いた thai_text の文体を短く書く"}, "emotion": {"type": "string", "description": "感情・トーン"}, "relation": {"type": "string", "description": "選んだ相手の地位（選択肢から1つ）"}}`

// schemaDescriptions は ja 以外の言語のスキーマ description（constants._SCHEMA_DESCRIPTIONS_EN）。
// ja はスキーマ本体（responseJSONSchemaJSON）の description をそのまま使う。
var schemaDescriptions = map[lang.Lang]map[string]string{
	lang.EN: {
		"japanese_translation": "English translation of the sentence. Always write it in English (no Japanese).",
		"word_breakdown":       "Each word in the sentence with its English meaning. Up to 20 items.",
		"meaning":              "Meaning of the word. Always write it in English (no Japanese).",
		"note":                 "Usage, nuance, and difference from similar words (in English, up to 50 words).",
		"usage_scenarios":      "When to use it. In English, up to 25 words (no Thai or Japanese).",
		"speaker_self_words":   "Words in thai_text that refer to the speaker (a name, or a term such as พี่). Not pronouns. Empty string if none.",
		"cultural_notes":       "Cultural background. In English, up to 25 words (no Thai or Japanese).",
	},
	lang.KO: {
		"japanese_translation": "예문의 한국어 번역. 반드시 한국어(한글)로 쓴다(일본어·영어 불가).",
		"word_breakdown":       "예문을 이루는 각 단어와 한국어 뜻. 최대 20개.",
		"meaning":              "단어의 뜻. 반드시 한국어(한글)로 쓴다(일본어·영어·한자 불가).",
		"note":                 "용법·뉘앙스·유의어와의 차이(한국어, 50자 이내).",
		"usage_scenarios":      "사용 장면 설명. 한국어로, 50자 이내(태국어·일본어·영어 불가).",
		"speaker_self_words":   "thai_text 안에서 화자 자신을 가리키는 말(이름·พี่ 등의 호칭). 인칭대명사는 넣지 않는다. 없으면 빈 문자열.",
		"cultural_notes":       "문화적 보충 정보. 한국어로, 50자 이내(태국어·일본어·영어 불가).",
	},
}

// contextDescriptions は ja 以外の言語の context フィールドの description（constants._CONTEXT_DESCRIPTIONS_EN）。
var contextDescriptions = map[lang.Lang]map[string]string{
	lang.EN: {
		"style":   "Style (in English; briefly describe the style of the thai_text you actually wrote).",
		"emotion": "Emotion and tone (in English).",
	},
	lang.KO: {
		"style":   "문체(한국어로. 실제로 쓴 thai_text의 문체를 짧게).",
		"emotion": "감정·톤(한국어로).",
	},
}
