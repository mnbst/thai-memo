package sentence

import (
	"context"
	"errors"
	"fmt"
	"log"
	"maps"
	"slices"
	"strings"
	"time"
	"unicode"

	"github.com/mnbst/thai-memo/functions/go/internal/lang"
	"github.com/mnbst/thai-memo/functions/go/internal/wordclass"
)

// 訳はどの言語もタイ語と別の呼び出しで作る。
//
// 1回でタイ語・訳・語義・場面をまとめて作らせると、訳がタイ語の語順や場面の説明に
// 引きずられる（直訳、thai_text に無い内容の付け足し）。指示もその言語だけで書ける。
//
// 訳は Request.Translator（gpt-6-luna、推論なし）で作り、使えなければ例文と同じ LLM で作る。
// 同じタイ語の比較（Codex 盲検、2026-12-20）で問題のあった訳は、luna / 1回で作る訳が
// ja 5 / 15（各20文）。en・ko（各10文）は luna / flash-lite（推論あり）で 1 / 1、2 / 6。

// translationSystemJA は日本語訳だけを作る呼び出しの固定の指示。
const translationSystemJA = `translation の作り方（日本語で書く）
1. thai_text 全体の意味をつかみ、同じ場面で日本語の母語話者が言う自然な一文に訳す。語を1つずつ置き換えない。複数語で1つの意味になる句は、句の意味で訳す。意味が複数ある語は、場面に合う意味で訳す
2. thai_text に対応する語が無い要素を translation に入れない。過去・完了の形、節と節を結ぶ理由・逆接、意志や勧誘の語尾、主語、頻度や習慣（いつも・毎回）、場所や所属の限定、推論（〜ということは）、thai_text に同意・念押しの文末詞が無いのに付ける終助詞（ね・よ）がこれに当たる。thai_text に時を表す語（今朝・昨日・さっき・明日 等）があれば、その時制で訳す。否定の範囲を thai_text と揃える
3. context.usage_scenarios と話し手と聞き手に書いてあっても、thai_text に無いものは足さない
4. 丁寧さは translation の文末で表す。thai_text に丁寧な文末詞（ครับ/ค่ะ/คะ 等）か丁寧な依頼・敬語があればです・ます体、無ければ常体で書く。話し手と聞き手の関係からは決めない。やわらげ・念押しの文末詞（นะ 等）があれば、その働きを「よ」「ね」など場面に合う日本語の文末で表し、言い切りにしない
5. translation にタイ文字とローマ字を残さない。人名・あだ名はカタカナで書く
6. thai_text に明示されていない性別・血縁を translation で確定しない。聞き手の呼称は、年齢差・親族を表す呼称も含めてカタカナで音を写さない。名前に付いた呼称は「〜先輩」「〜さん」のような日本語の呼び方にし、それ以外は省略する。第三者は中立表現にする
7. 日本語では大人が自分を名前で呼ぶと不自然になる。thai_text で話者が自分を指す名前・呼称（context.usage_scenarios に書いた話し手の名前、พี่・หมอ・ลุง 等）は、translation では「僕・私・俺」にする。名前のまま訳すのは誤訳。context.speaker_self_words に書いた語がこれに当たる
8. 「。」「？」「！」のどれかで終える`

// translationSystemEN は英訳だけを作る呼び出しの固定の指示。日本語を混ぜない。
const translationSystemEN = `How to write translation (write it in English)
1. Grasp the meaning of the whole thai_text and write one natural English sentence that a native English speaker would say in the same situation. Do not follow the Thai word order or parts of speech. Do not translate word by word and line the words up (×medicine pain-relieving →○painkiller / ×mother I →○my mother)
2. Express words for time, completion, progress, or plans with English tense and auxiliaries. If thai_text has no such word, use the present tense
3. Do not drop articles, prepositions, or connectives (when / than / that) that the English sentence needs. Always include them if dropping them changes the meaning. Supply subjects and objects omitted in thai_text so the English sentence is complete. Decide who they refer to from thai_text and the situation. If you cannot tell, do not bring in a person who does not appear in thai_text
4. Do not write part-of-speech names or grammar terms (particle / classifier / progressive / emphatic, etc.) in translation. Drop words with no English equivalent (polite sentence-final particles, classifiers) without translating them. Express the function of a request, invitation, or confirmation with the form of the English sentence (please, let's, right?, etc.). Make questions English question forms
5. Do not put anything into translation that has no corresponding word in thai_text: reason or contrast linking clauses, will or invitation forms, frequency (always/usually), limits of place or possession, and connectives of inference (except subjects and objects supplied in step 3)
6. Even if context.usage_scenarios says so, do not add what is not in thai_text
7. Do not leave Japanese, Thai script, or romanized pronunciation in translation. Write personal names and nicknames in Latin letters
8. Translate a third person as they/them/their when thai_text has no word showing gender. Do not write he, she, him, her, or slash forms (he/she, him/her)
9. Do not translate the relationship or age gap in a kinship term used for the listener. Translate it as you when it is a subject or object, and drop it when it is a form of address. Do not write it as a name (×Hia, can you help me? →○Can you help me? / ×my older brother →○you)
10. In English, a speaker does not refer to themselves by their own name. When a name or term in thai_text refers to the speaker (the speaker named in context.usage_scenarios, or พี่, หมอ, ลุง, etc.), translate it as I / me / my. Keeping the name is a mistranslation. The words written in context.speaker_self_words are these
11. End translation with ".", "?", or "!"`

// translationSystemKO は韓国語訳だけを作る呼び出しの固定の指示。日本語を混ぜない。
const translationSystemKO = `translation 작성법 (한국어로 쓴다)
1. thai_text 전체의 뜻을 파악해, 같은 장면에서 한국어 모어 화자가 말할 자연스러운 한 문장으로 쓴다. thai_text의 어순을 따라가지 않는다. 단어를 하나씩 번역해 늘어놓지 않는다
2. 시제·완료·진행·예정을 나타내는 말은 한국어의 시제·어미로 나타낸다. 그런 말이 thai_text에 없으면 현재형으로 쓴다
3. 문장의 공손함은 translation 문장 끝의 어미로 나타낸다. 공손한 문말 조사(ครับ/ค่ะ 등)가 있는 문장은 해요체, 그런 조사나 공손한 의뢰 표현이 없는 문장은, 상대가 손윗사람이거나 화자가 자신을 พี่로 불러도 반말로 쓴다. 다만 안내문·공지, 손님이나 모르는 사람에게 하는 말처럼 장면상 공손해야 하는 문장은 해요체나 합니다체로 쓴다. 문말 조사를 단어로 번역하지 않는다.
4. 품사명·문법 용어(조사·분류사 등)를 translation에 쓰지 않는다. 대응하는 한국어가 없는 말(어기의 문말 조사·분류사)은 번역하지 않고 뺀다. 의문은 한국어 의문문 형태로 쓴다
5. thai_text에 대응하는 말이 없는 요소를 translation에 넣지 않는다. 절과 절을 잇는 이유·역접, 의지나 권유의 어미, 빈도나 습관(항상·매번), 장소나 소속의 한정, 추론을 나타내는 접속이 이에 해당한다
6. context.usage_scenarios와 화자와 청자에 쓰여 있어도 thai_text에 없는 것은 더하지 않는다
7. translation에 일본어·한자·태국 문자·발음 로마자를 남기지 않는다. 인명·별명은 한글로 쓴다. 라틴 문자가 정식 표기인 고유명(BTS·Grab 등)은 그대로 쓴다
8. thai_text에 성별을 알 수 있는 말이 없는 3인칭은 그 사람 등 중립적인 표현으로 번역한다. 그녀는 쓰지 않는다
9. 청자에 대한 관계 호칭은 성별·혈연을 확정하는 호칭(형·오빠·누나·언니)으로 번역하지 않는다. 이름에 붙은 호칭은 '~ 씨', '~ 선배' 같은 한국어 호칭으로 하고, 그 밖에는 생략한다
10. 한국어에서 어른이 자신을 이름으로 부르면 부자연스럽다. thai_text에서 화자가 자신을 가리키는 이름·호칭(context.usage_scenarios에 쓴 화자의 이름, พี่, หมอ, ลุง 등)은 translation에서 나·저로 번역한다. 이름 그대로 번역하면 오역이다. context.speaker_self_words에 쓴 말이 이에 해당한다
11. ".", "?", "!" 중 하나로 끝낸다`

var translationSchema = map[string]any{
	"type":                 "object",
	"properties":           map[string]any{"translation": map[string]any{"type": "string"}},
	"required":             []any{"translation"},
	"additionalProperties": false,
}

// relationKO は関係の表記（relationStatuses・relationIntimacy・relationSpeakers）の韓国語。
var relationKO = map[string]string{
	"自分より目上":      "청자가 윗사람",
	"自分と対等":       "대등한 관계",
	"自分より目下":      "청자가 아랫사람",
	"家族や恋人のように近い": "가족이나 연인처럼 가까움",
	"顔見知り程度":      "얼굴을 아는 정도",
	"ほとんど面識がない":   "거의 모르는 사이",
	"男性":          "화자는 남성",
	"女性":          "화자는 여성",
}

// koreanRelation は「地位／親しさ／性別」を韓国語にする。表に無い部分は落とす。
func koreanRelation(relation string) string {
	var parts []string
	for _, part := range strings.Split(relation, "／") {
		if ko := relationKO[part]; ko != "" {
			parts = append(parts, ko)
		}
	}
	return strings.Join(parts, ", ")
}

// conjectureClass は推量の助動詞の語クラス（wordclass）。
const conjectureClass = "modality"

// translationText は訳の呼び出しに使う、その言語だけで書いた文言。
type translationText struct {
	system string
	// relation は話し手と聞き手の関係の行。空を返せば渡さない。
	relation func(string) string
	// name は登場人物の名前のその言語の表記。
	name       func(DramaName) string
	namesLabel string
	namesNote  string
	// conjecture は推量の語が本文かターゲットにある回だけ足す。%s は語。
	conjecture string
	// self は เอง がある回だけ足す。空なら足さない。
	self string
	// people は人を指す呼称と、話し手でないときの訳語。
	people map[string]string
	// peopleLabel は人物の行の見出し、peopleSep は人物の区切り。
	peopleLabel, peopleSep string
	// speaker は話し手自身の書き方（語、話し手の性別）。
	speaker func(word, gender string) string
	// other は話し手でない人の書き方。%s は語と訳語。
	other string
	// child は親が子に話す文の ลูก、parent はその文に足す親子の説明。
	child, parent string
	// gender は話し手の性別ごとの行。無ければ足さない。ja の男性に「私」を禁じないのは、
	// 面接・報告など改まった文では「私」が自然なため。
	gender map[string]string
	// notes は訳し分けの要る語の注意。その語が分解にある回だけ足す。
	notes map[string]string
}

var translationTexts = map[lang.Lang]translationText{
	lang.JA: {
		system: translationSystemJA,
		relation: func(r string) string {
			if r == "" {
				return ""
			}
			return "話し手と聞き手: 聞き手は" + r + "（末尾は話し手の性別）"
		},
		name:       func(n DramaName) string { return n.Ja },
		namesLabel: "登場人物の名前（タイ語 = 日本語）",
		namesNote:  "thai_text の人称代名詞・呼称をこの名前に置き換えない",
		conjecture: "thai_text の「%s」は推量を表す。translation でも推量のまま訳し、断定や完了にしない",
		self:       "thai_text の「เอง」が表す意味（自分で・本人自身・たった〜だけ・ついさっき 等）を translation で落とさない",
		people: map[string]string{
			"พ่อ": "お父さん", "แม่": "お母さん", "ลูก": "子ども",
			"ปู่": "おじいちゃん", "ย่า": "おばあちゃん", "ยาย": "おばあちゃん",
			"ลุง": "おじさん", "ป้า": "おばさん",
			"พี่": "年上の相手", "น้อง": "年下の相手", "หมอ": "医師", "ครู": "先生",
		},
		peopleLabel: "thai_text の人物: ",
		peopleSep:   "、",
		speaker: func(word, gender string) string {
			// 性別の分からない回（BL の大半）は、固定の指示と同じ3つから選ばせる。
			pronoun := "僕・私・俺"
			switch gender {
			case "女性":
				pronoun = "私"
			case "男性":
				pronoun = "僕か俺"
			}
			return "「" + word + "」＝話し手自身（" + pronoun + "）"
		},
		other:  "「%s」＝話し手ではない人（%s）",
		child:  "「ลูก」＝子どもの意味なら聞き手（あなた・君）",
		parent: "。話し手は親、聞き手はその子ども",
		gender: map[string]string{
			"女性": "話し手は女性。「僕」「俺」を使わない",
		},
		notes: map[string]string{
			"มิจฉาชีพ": "thai_text の「มิจฉาชีพ」は犯罪で稼ぐ者の総称。詐欺の話でなければ「詐欺師」と訳さない（犯人・犯罪者・ひったくり 等、場面の犯罪に合わせる）",
			"เหยื่อ":   "thai_text の「เหยื่อ」は、釣り・狩りでは餌か獲物、人なら被害者・騙される人。「ทำตัวเป็นเหยื่อ」「ตกเป็นเหยื่อ」は騙される側・被害を受ける側になることで、「被害者ぶる」と訳さない。「เหยื่อสด」は新鮮な生の餌で、生きた餌とは限らない",
		},
	},
	lang.EN: {
		system: translationSystemEN,
		// 関係は渡さない。記録が場面と合わない文で人の指し方がずれ（父に言う文が your dad）、
		// 「食い違えば本文と場面を優先」と添えても直らなかった（2026-12-25）。
		relation:   func(string) string { return "" },
		name:       func(n DramaName) string { return n.En },
		namesLabel: "Character names (Thai = English)",
		namesNote:  "Do not replace pronouns or forms of address in thai_text with these names",
		conjecture: "\"%s\" in thai_text expresses conjecture. Keep it as conjecture in translation. Do not turn it into an assertion or a completed event",
		people: map[string]string{
			"พ่อ": "Dad", "แม่": "Mom", "ลูก": "child",
			"ปู่": "Grandpa", "ย่า": "Grandma", "ยาย": "Grandma",
			"ลุง": "uncle", "ป้า": "aunt",
			"พี่": "you if the listener, otherwise an older person", "น้อง": "you if the listener, otherwise a younger person", "หมอ": "doctor", "ครู": "teacher",
		},
		peopleLabel: "People in thai_text: ",
		peopleSep:   ", ",
		speaker:     func(word, _ string) string { return "\"" + word + "\" = the speaker" },
		other:       "\"%s\" = not the speaker (%s)",
		child:       "\"ลูก\" = the listener (you) if it means child",
		parent:      ". The speaker is the parent and the listener is their child",
		notes: map[string]string{
			"มิจฉาชีพ": "\"มิจฉาชีพ\" in thai_text is a general word for people who make a living from crime. Unless the sentence is about fraud, do not translate it as scammer or con artist; use a word that fits the crime in the scene",
			"เหยื่อ":   "\"เหยื่อ\" in thai_text is bait or prey in fishing and hunting, and a victim or someone who gets fooled when it refers to a person. \"ทำตัวเป็นเหยื่อ\" and \"ตกเป็นเหยื่อ\" mean ending up as the victim, not playing the victim. \"เหยื่อสด\" is fresh natural bait, not necessarily live",
		},
	},
	lang.KO: {
		system: translationSystemKO,
		// 敬語とタメ口の選択に使う。
		relation: func(r string) string {
			if r = koreanRelation(r); r == "" {
				return ""
			}
			return "화자와 청자: " + r
		},
		name: func(n DramaName) string {
			if n.Ko != "" {
				return n.Ko
			}
			return n.En
		},
		namesLabel: "등장인물 이름 (태국어 = 한국어)",
		namesNote:  "thai_text의 인칭대명사·호칭을 이 이름으로 바꾸지 않는다",
		conjecture: "thai_text의 「%s」는 추측을 나타낸다. translation에서도 추측으로 옮기고, 단정이나 완료로 바꾸지 않는다",
		people: map[string]string{
			"พ่อ": "아버지", "แม่": "어머니", "ลูก": "자녀",
			"ปู่": "할아버지", "ย่า": "할머니", "ยาย": "할머니",
			"ลุง": "아저씨", "ป้า": "아주머니",
			"พี่": "청자면 생략, 제삼자면 손윗사람", "น้อง": "청자면 생략, 제삼자면 손아랫사람", "หมอ": "의사", "ครู": "선생님",
		},
		peopleLabel: "thai_text의 인물: ",
		peopleSep:   ", ",
		speaker:     func(word, _ string) string { return "\"" + word + "\"=화자 자신" },
		other:       "\"%s\"=화자가 아닌 사람(%s)",
		child:       "\"ลูก\"=자녀라는 뜻이면 청자(너)",
		parent:      ". 화자는 부모, 청자는 그 자녀",
		notes: map[string]string{
			"มิจฉาชีพ": "thai_text의 \"มิจฉาชีพ\"는 범죄로 먹고사는 사람을 두루 가리킨다. 사기 이야기가 아니면 사기꾼으로 번역하지 않고, 장면의 범죄에 맞는 말로 번역한다",
			"เหยื่อ":   "thai_text의 \"เหยื่อ\"는 낚시·사냥에서는 미끼나 사냥감, 사람이면 피해자나 속는 사람이다. \"ทำตัวเป็นเหยื่อ\"·\"ตกเป็นเหยื่อ\"는 당하는 쪽이 된다는 뜻이며, 피해자인 척한다고 번역하지 않는다. \"เหยื่อสด\"는 신선한 생미끼로, 살아 있는 미끼라고 단정하지 않는다",
		},
	},
}

// translationTextFor は l の文言を返す。未対応の言語は既定の言語。
func translationTextFor(l lang.Lang) translationText {
	if t, ok := translationTexts[l]; ok {
		return t
	}
	return translationTexts[lang.Default]
}

// buildTranslationPrompt は確定したタイ語と、誰が誰に言う文かを渡す。
func buildTranslationPrompt(s *Sentence, selfWords string, req *Request) string {
	text := translationTextFor(req.Lang)
	lines := []string{"thai_text: " + s.ThaiText}
	if usage, _ := s.Context["usage_scenarios"].(string); strings.TrimSpace(usage) != "" {
		lines = append(lines, "context.usage_scenarios: "+usage)
	}
	if strings.TrimSpace(selfWords) != "" {
		lines = append(lines, "context.speaker_self_words: "+selfWords)
	}
	relation, _ := s.Context["relation"].(string)
	if line := text.relation(relation); line != "" {
		lines = append(lines, line)
	}
	if len(req.Names) > 0 {
		pairs := make([]string, len(req.Names))
		for i, n := range req.Names {
			pairs[i] = n.Thai + " = " + text.name(n)
		}
		lines = append(lines, text.namesLabel+": "+strings.Join(pairs, ", "), text.namesNote)
	}
	lines = append(lines, wordLines(text, s.BreakdownWords(), req.TargetWords)...)
	lines = append(lines, speakerLines(text, s.BreakdownWords(), selfWords, relation, req.Names)...)
	return strings.Join(lines, "\n")
}

// personGender は語だけで性別が決まる呼称。
var personGender = map[string]string{
	"พ่อ": "男性", "ปู่": "男性", "ลุง": "男性",
	"แม่": "女性", "ย่า": "女性", "ยาย": "女性", "ป้า": "女性",
}

// speakerLines は誰が話し手か・話し手の性別・訳し分けの要る語（notes）の注意を返す。
//
// speaker_self_words を語のまま渡すだけでは「母親は」「プレムは」と他人の話に訳し、
// 話し手だけを示すと พ่อ と ปู่ が並ぶ文で祖父が落ちる。全員を1行で示すと
// 誤訳していた文が直った（2026-12-24、luna。ja 3文×5回、en・ko 各3文×3回）。
// ตา（祖父）は「目」と区別できないので people に入れない。
func speakerLines(text translationText, words []string, selfWords, relation string, names []DramaName) []string {
	people := maps.Clone(text.people)
	for _, n := range names {
		people[n.Thai] = text.name(n)
	}
	// 欄には代名詞や「なし」も混ざるので、本文にある呼称・人名だけを話し手とみなす。
	selfs := strings.FieldsFunc(selfWords, func(r rune) bool { return unicode.IsSpace(r) || strings.ContainsRune("、，,・/／", r) })
	var self string
	for _, w := range selfs {
		if people[w] != "" && slices.Contains(words, w) {
			self = w
			break
		}
	}
	if len(selfs) > 0 {
		log.Printf("translation speaker: self=%q speaker_self_words=%q", self, selfWords)
	}

	gender := personGender[self]
	if gender == "" {
		parts := strings.Split(relation, "／")
		gender = parts[len(parts)-1]
	}

	var lines []string
	if self != "" {
		isParent := self == "พ่อ" || self == "แม่"
		persons := []string{text.speaker(self, gender)}
		for i, w := range words {
			if slices.Contains(selfs, w) || people[w] == "" || slices.Contains(words[:i], w) {
				continue
			}
			// ลูก は果物などの類別詞でもあるので、親が話す文でだけ、条件つきで示す。
			if w == "ลูก" {
				if isParent {
					persons = append(persons, text.child)
				}
				continue
			}
			persons = append(persons, fmt.Sprintf(text.other, w, people[w]))
		}
		line := text.peopleLabel + strings.Join(persons, text.peopleSep)
		if isParent {
			line += text.parent
		}
		lines = append(lines, line)
	}
	if line := text.gender[gender]; line != "" {
		lines = append(lines, line)
	}
	for i, w := range words {
		if note := text.notes[w]; note != "" && !slices.Contains(words[:i], w) {
			lines = append(lines, note)
		}
	}
	return lines
}

// wordLines は訳で落ちやすい語が本文にある回だけ、その語の注意を返す。
// 本文の文字列でなく分解の語で見る（คงที่ の中の คง に当てない）。
//
// มา／ไป の向きの行も試したが入れていない（2026-12-23、luna で ja 6文）。
// มาหา は「会いに行く」のまま、มารับ は分解で1語になって当たらず、
// แน่นไป（〜すぎる）・ไปอยู่ใน（渡る）のような向きでない ไป に当たる。
func wordLines(text translationText, words, targets []string) []string {
	var lines []string
	for i, w := range append(append([]string{}, words...), targets...) {
		// ยัง＋คง は「まだ〜のまま」で推量ではない（分解で2語に分かれたとき）。
		if i > 0 && i < len(words) && words[i-1] == "ยัง" {
			continue
		}
		if wordclass.Classify(w) == conjectureClass {
			lines = append(lines, fmt.Sprintf(text.conjecture, w))
			break
		}
	}
	if text.self != "" && slices.Contains(words, "เอง") {
		lines = append(lines, text.self)
	}
	return lines
}

// translatorTimeout を過ぎたら例文と同じ LLM へ切り替える（実測の中央値は約1.2秒）。
var translatorTimeout = 10 * time.Second

// translateSentence は確定したタイ語に訳を付ける。
//
// req.Translator で訳し、失敗・空・別の言語なら例文と同じ LLM（gen）で訳し直す。
// Translator が無ければ gen だけを使う。gen は1回まで作り直し、直らなければエラー。
func translateSentence(
	ctx context.Context, gen Generator, s *Sentence, selfWords string, req *Request,
) error {
	system, prompt := translationTextFor(req.Lang).system, buildTranslationPrompt(s, selfWords, req)
	if req.Translator != nil {
		tctx, cancel := context.WithTimeout(ctx, translatorTimeout)
		text, err := requestTranslation(tctx, req.Translator, system, prompt, true, req)
		cancel()
		if err == nil {
			s.JapaneseTranslation = text
			return nil
		}
		if ctx.Err() != nil {
			return err
		}
		log.Printf("translator failed, fall back to sentence model: %v", err)
	}
	var err error
	for attempt := 0; attempt <= 1; attempt++ {
		var text string
		text, err = requestTranslation(ctx, gen, system, prompt, req.IsPremium, req)
		if err == nil {
			s.JapaneseTranslation = text
			return nil
		}
		if !errors.Is(err, errUnusableTranslation) {
			return err
		}
		log.Printf("attempt %d: %v", attempt+1, err)
	}
	return err
}

// errUnusableTranslation は訳が空か、別の言語で返ったこと。
var errUnusableTranslation = errors.New("LLM_API_ERROR: translation unusable")

func requestTranslation(
	ctx context.Context, gen Generator, system, prompt string, isPremium bool, req *Request,
) (string, error) {
	raw, err := gen.GenerateSentence(ctx, system, prompt, isPremium, req.TierLabel+"-trans", translationSchema)
	if err != nil {
		return "", err
	}
	text, _ := raw["translation"].(string)
	text = strings.TrimSpace(text)
	if text == "" || lang.IsWrongLanguage(text, req.Lang) {
		return "", fmt.Errorf("%w: %q", errUnusableTranslation, text)
	}
	return text, nil
}
