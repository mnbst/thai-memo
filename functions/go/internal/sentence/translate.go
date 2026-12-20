package sentence

import (
	"context"
	"errors"
	"fmt"
	"log"
	"strings"
	"time"

	"github.com/mnbst/thai-memo/functions/go/internal/lang"
	"github.com/mnbst/thai-memo/functions/go/internal/wordclass"
)

// 英語・韓国語の訳はタイ語と別の呼び出しで作る。
//
// 1回でタイ語・訳・語義・場面をまとめて作らせると、訳がタイ語の語順や場面の説明に
// 引きずられる（直訳、thai_text に無い内容の付け足し）。生成の指示文は日本語なので、
// 訳の指示だけを英語で書けるようにする狙いもある。20文の盲検で英訳の問題が 10 → 5
// （2026-10-19）。ja は1回で作る。
//
// 訳は Request.Translator（gpt-6-luna、推論なし）で作り、使えなければ例文と同じ LLM で作る。
// 同じタイ語の比較（各10文、Codex 盲検、2026-12-20）で問題のあった訳は、
// luna / flash-lite（推論あり）が en 1 / 1、ko 2 / 6、ja 4 / 3。ja は差が無いので変えない。

// separateTranslation は訳を別の呼び出しで作る言語か。
func separateTranslation(l lang.Lang) bool { return l == lang.EN || l == lang.KO }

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
3. 문장의 공손함은 translation 문장 끝의 어미로 나타낸다. 공손한 문말 조사(ครับ/ค่ะ 등)가 있는 문장은 해요체, 반말 문장은 반말로 쓴다. 문말 조사를 단어로 번역하지 않는다.
4. 품사명·문법 용어(조사·분류사 등)를 translation에 쓰지 않는다. 대응하는 한국어가 없는 말(어기의 문말 조사·분류사)은 번역하지 않고 뺀다. 의문은 한국어 의문문 형태로 쓴다
5. thai_text에 대응하는 말이 없는 요소를 translation에 넣지 않는다. 절과 절을 잇는 이유·역접, 의지나 권유의 어미, 빈도나 습관(항상·매번), 장소나 소속의 한정, 추론을 나타내는 접속이 이에 해당한다
6. context.usage_scenarios와 화자와 청자에 쓰여 있어도 thai_text에 없는 것은 더하지 않는다
7. translation에 일본어·한자·태국 문자·발음 로마자를 남기지 않는다. 인명·별명은 한글로 쓴다. 라틴 문자가 정식 표기인 고유명(BTS·Grab 등)은 그대로 쓴다
8. thai_text에 성별을 알 수 있는 말이 없는 3인칭은 그 사람 등 중립적인 표현으로 번역한다. 그녀는 쓰지 않는다
9. 청자에 대한 관계 호칭은 성별·혈연을 확정하는 호칭(형·오빠·누나·언니)으로 번역하지 않는다. 이름에 붙은 호칭은 '~ 씨', '~ 선배' 같은 한국어 호칭으로 하고, 그 밖에는 생략한다
10. 한국어에서 어른이 자신을 이름으로 부르면 부자연스럽다. thai_text에서 화자가 자신을 가리키는 이름·호칭(context.usage_scenarios에 쓴 화자의 이름, พี่, หมอ, ลุง 등)은 translation에서 나·저로 번역한다. 이름 그대로 번역하면 오역이다. context.speaker_self_words에 쓴 말이 이에 해당한다
11. ".", "?", "!" 중 하나로 끝낸다`

// conjectureClass は推量の助動詞の語クラス（wordclass）。
const conjectureClass = "modality"

// conjectureRuleEN は推量の語がターゲットの回だけ足す（wordclass の同じクラスの Rule の英訳）。
const conjectureRuleKO = "학습 단어는 추측을 나타낸다. translation에서도 추측으로 옮기고, 단정이나 완료로 바꾸지 않는다"

const conjectureRuleEN = "The target word expresses conjecture. Keep it as conjecture in translation. Do not turn it into an assertion or a completed event"

// dropTranslationLines は訳の欄に触れる行を落とす（訳を別に作る言語の1段目で使う）。
func dropTranslationLines(prompt string) string {
	lines := strings.Split(prompt, "\n")
	out := lines[:0]
	for _, line := range lines {
		if !strings.Contains(line, "japanese_translation") {
			out = append(out, line)
		}
	}
	return strings.Join(out, "\n")
}

// dropTranslationField は応答の形式から訳の欄を外す。
func dropTranslationField(schema map[string]any) {
	delete(schema["properties"].(map[string]any), "japanese_translation")
	required := schema["required"].([]any)
	out := make([]any, 0, len(required))
	for _, name := range required {
		if name != "japanese_translation" {
			out = append(out, name)
		}
	}
	schema["required"] = out
}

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

// translationSystem は訳の呼び出しの固定の指示。separateTranslation の言語だけ。
func translationSystem(l lang.Lang) string {
	if l == lang.KO {
		return translationSystemKO
	}
	return translationSystemEN
}

// buildTranslationPrompt は確定したタイ語と、誰が誰に言う文かを渡す。
func buildTranslationPrompt(s *Sentence, selfWords string, req *Request) string {
	ko := req.Lang == lang.KO
	var b strings.Builder
	fmt.Fprintf(&b, "thai_text: %s", s.ThaiText)
	if usage, _ := s.Context["usage_scenarios"].(string); strings.TrimSpace(usage) != "" {
		fmt.Fprintf(&b, "\ncontext.usage_scenarios: %s", usage)
	}
	if strings.TrimSpace(selfWords) != "" {
		fmt.Fprintf(&b, "\ncontext.speaker_self_words: %s", selfWords)
	}
	// 敬語とタメ口の選択に使う。英語は関係で訳が変わらないので渡さない。
	if relation, _ := s.Context["relation"].(string); ko && koreanRelation(relation) != "" {
		b.WriteString("\n화자와 청자: " + koreanRelation(relation))
	}
	if len(req.Names) > 0 {
		pairs := make([]string, len(req.Names))
		for i, n := range req.Names {
			name := n.En
			if ko && n.Ko != "" {
				name = n.Ko
			}
			pairs[i] = n.Thai + " = " + name
		}
		if ko {
			b.WriteString("\n등장인물 이름 (태국어 = 한국어): " + strings.Join(pairs, ", "))
			b.WriteString("\nthai_text의 인칭대명사·호칭을 이 이름으로 바꾸지 않는다")
		} else {
			b.WriteString("\nCharacter names (Thai = English): " + strings.Join(pairs, ", "))
			b.WriteString("\nDo not replace pronouns or forms of address in thai_text with these names")
		}
	}
	for _, w := range req.TargetWords {
		if wordclass.Classify(w) == conjectureClass {
			if ko {
				b.WriteString("\n" + conjectureRuleKO)
			} else {
				b.WriteString("\n" + conjectureRuleEN)
			}
			break
		}
	}
	return b.String()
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
	system, prompt := translationSystem(req.Lang), buildTranslationPrompt(s, selfWords, req)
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
