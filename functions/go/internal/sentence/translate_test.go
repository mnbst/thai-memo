package sentence

import (
	"context"
	"errors"
	"fmt"
	"regexp"
	"slices"
	"strings"
	"testing"
	"time"

	"github.com/mnbst/thai-memo/functions/go/internal/lang"
)

type genCall struct {
	system, prompt, tier string
	schema               map[string]any
}

// twoStageGenerator は訳の呼び出し（-trans）とそれ以外を分けて返す。
type twoStageGenerator struct {
	calls        []genCall
	translations []string
	transErr     error
}

func (g *twoStageGenerator) GenerateSentence(
	_ context.Context, system, prompt string, _ bool, tier string, schema map[string]any,
) (map[string]any, error) {
	g.calls = append(g.calls, genCall{system, prompt, tier, schema})
	if strings.HasSuffix(tier, "-trans") {
		if g.transErr != nil {
			return nil, g.transErr
		}
		text := g.translations[0]
		g.translations = g.translations[1:]
		return map[string]any{"translation": text}, nil
	}
	out := map[string]any{
		"thai_text": "เค้กกินข้าว",
		"word_breakdown": []any{
			// 語義は空にして、言語ずれの書き直しを起こさない。
			map[string]any{"word": "เค้ก", "meaning": ""},
			map[string]any{"word": "กิน", "meaning": ""},
			map[string]any{"word": "ข้าว", "meaning": ""},
		},
		"context": map[string]any{
			"usage_scenarios": "Cake tells Phop.", SpeakerSelfWordsField: "เค้ก",
		},
	}
	return out, nil
}

func runTwoStage(gen Generator, l lang.Lang) (*Sentence, error) {
	prompt, rc := BuildPrompt(
		ResolvedParams{Topic: Topics[3], Relation: "自分と対等／顔見知り程度"},
		[]string{"กิน"}, 300, true, l, DramaSection{})
	return GenerateSingle(context.Background(), gen, Request{
		SystemPrompt: SystemPrompt(true, l), Prompt: prompt, IsPremium: true, TierLabel: "premium",
		TargetWords: []string{"กิน"}, ResolvedContext: rc, Lang: l,
		Names: []DramaName{{Thai: "เค้ก", Ja: "ケーク", En: "Cake"}},
	})
}

func TestEnglishTranslatedSeparately(t *testing.T) {
	gen := &twoStageGenerator{translations: []string{"I'm eating."}}
	s, err := runTwoStage(gen, lang.EN)
	if err != nil {
		t.Fatal(err)
	}
	if s.JapaneseTranslation != "I'm eating." {
		t.Errorf("訳 = %q", s.JapaneseTranslation)
	}
	if _, left := s.Context[SpeakerSelfWordsField]; left {
		t.Error("自称の欄が残っている")
	}
	if len(gen.calls) != 2 || gen.calls[1].tier != "premium-trans" {
		t.Fatalf("呼び出し = %d 回", len(gen.calls))
	}

	first := gen.calls[0]
	props := first.schema["properties"].(map[string]any)
	if _, ok := props["translation"]; ok {
		t.Error("1段目の応答の形式に訳の欄が残っている")
	}
	for _, name := range first.schema["required"].([]any) {
		if name == "translation" || name == "japanese_translation" {
			t.Error("1段目の required に訳の欄が残っている")
		}
	}
	if strings.Contains(first.system+first.prompt, "translation") {
		t.Error("1段目の指示に訳の指示が残っている")
	}

	second := gen.calls[1]
	for _, want := range []string{
		"thai_text: เค้กกินข้าว", "context.usage_scenarios: Cake tells Phop.",
		"context.speaker_self_words: เค้ก", "เค้ก = Cake",
		"Speaker and listener: the listener is the speaker's equal, they are acquaintances",
	} {
		if !strings.Contains(second.prompt, want) {
			t.Errorf("訳の呼び出しに %q が無い:\n%s", want, second.prompt)
		}
	}
	if found := japaneseRe.FindString(second.system + second.prompt); found != "" {
		t.Errorf("訳の指示に日本語が混ざっている: %q", found)
	}
}

var japaneseRe = regexp.MustCompile(`[\x{3000}-\x{30FF}\x{4E00}-\x{9FFF}\x{FF00}-\x{FFEF}]`)

func TestEnglishTranslationRetry(t *testing.T) {
	gen := &twoStageGenerator{translations: []string{"ご飯を食べます。", "I'm eating."}}
	s, err := runTwoStage(gen, lang.EN)
	if err != nil || s.JapaneseTranslation != "I'm eating." || len(gen.calls) != 3 {
		t.Errorf("作り直していない: %v %d 回", err, len(gen.calls))
	}

	gen = &twoStageGenerator{translations: []string{"", ""}}
	if _, err := runTwoStage(gen, lang.EN); err == nil {
		t.Error("訳が無いのに成功した")
	}

	gen = &twoStageGenerator{transErr: errors.New("LLM_API_ERROR: x")}
	if _, err := runTwoStage(gen, lang.EN); err == nil || len(gen.calls) != 2 {
		t.Errorf("訳の失敗が伝わらない: %v", err)
	}
}

func TestJapaneseTranslatedSeparately(t *testing.T) {
	gen := &twoStageGenerator{translations: []string{"ご飯を食べます。"}}
	s, err := runTwoStage(gen, lang.JA)
	if err != nil || s.JapaneseTranslation != "ご飯を食べます。" || len(gen.calls) != 2 {
		t.Fatalf("err=%v 呼び出し=%d", err, len(gen.calls))
	}
	if first := gen.calls[0]; strings.Contains(first.system+first.prompt, "translation") {
		t.Error("1段目の指示に訳の指示が残っている")
	}
	for _, want := range []string{
		"thai_text: เค้กกินข้าว", "context.speaker_self_words: เค้ก",
		"話し手と聞き手: 聞き手は自分と対等／顔見知り程度", "เค้ก = ケーク",
	} {
		if !strings.Contains(gen.calls[1].prompt, want) {
			t.Errorf("訳の呼び出しに %q が無い:\n%s", want, gen.calls[1].prompt)
		}
	}
}

func TestConjectureRulePassedToTranslation(t *testing.T) {
	plain := &Sentence{ThaiText: "ฝนตก"}
	inText := &Sentence{ThaiText: "ฝนคงตก", WordBreakdown: []Word{{Word: "ฝน"}, {Word: "คง"}, {Word: "ตก"}}}
	for _, l := range []lang.Lang{lang.JA, lang.EN, lang.KO} {
		rule := fmt.Sprintf(translationTextFor(l).conjecture, "คง")
		if got := buildTranslationPrompt(plain, "", &Request{Lang: l, TargetWords: []string{"คง"}}); !strings.Contains(got, rule) {
			t.Errorf("%s: ターゲットの推量の語に注意が無い", l)
		}
		if got := buildTranslationPrompt(inText, "", &Request{Lang: l, TargetWords: []string{"ฝน"}}); !strings.Contains(got, rule) {
			t.Errorf("%s: 本文の推量の語に注意が無い", l)
		}
		if got := buildTranslationPrompt(plain, "", &Request{Lang: l, TargetWords: []string{"ฝน"}}); strings.Contains(got, "%!") || strings.Contains(got, rule) {
			t.Errorf("%s: 推量の語が無いのに注意が付いた", l)
		}
	}
}

func TestStillKhongIsNotConjecture(t *testing.T) {
	s := &Sentence{ThaiText: "เขายังคงสวย", WordBreakdown: []Word{{Word: "เขา"}, {Word: "ยัง"}, {Word: "คง"}, {Word: "สวย"}}}
	if got := buildTranslationPrompt(s, "", &Request{Lang: lang.JA}); strings.Contains(got, "推量") {
		t.Errorf("ยังคง に推量の注意が付いた:\n%s", got)
	}
}

func TestSelfRulePassedToTranslation(t *testing.T) {
	s := &Sentence{ThaiText: "ความผิดของฉันเอง", WordBreakdown: []Word{{Word: "ความผิด"}, {Word: "ของ"}, {Word: "ฉัน"}, {Word: "เอง"}}}
	if got := buildTranslationPrompt(s, "", &Request{Lang: lang.JA}); !strings.Contains(got, translationTextFor(lang.JA).self) {
		t.Errorf("ja に เอง の注意が無い:\n%s", got)
	}
	// en・ko には足していない。
	for _, l := range []lang.Lang{lang.EN, lang.KO} {
		if got := buildTranslationPrompt(s, "", &Request{Lang: l}); strings.Contains(got, "「เอง」") {
			t.Errorf("%s に เอง の注意が付いた", l)
		}
	}
}

func TestSpeakerLines(t *testing.T) {
	names := []DramaName{{Thai: "เปรม", Ja: "プレム"}, {Thai: "เท็น", Ja: "テン"}}
	const female = "話し手は女性。「僕」「俺」を使わない"
	for _, c := range []struct {
		name, words, self, relation string
		want                        []string
	}{
		{"父と祖父", "อาการ ของ ปู่ พ่อ เครียด ปู่", "พ่อ", "", []string{"thai_text の人物: 「พ่อ」＝話し手自身（僕か俺）、「ปู่」＝話し手ではない人（おじいちゃん）。話し手は親、聞き手はその子ども"}},
		{"母と子（語の性別を優先）", "แม่ ชอบ พา ลูก", "แม่", "自分より目下／男性", []string{"thai_text の人物: 「แม่」＝話し手自身（私）、「ลูก」＝子どもの意味なら聞き手（あなた・君）。話し手は親、聞き手はその子ども", female}},
		{"人名", "เท็น สนใจ กับ เปรม", "ผม・เปรม", "", []string{"thai_text の人物: 「เปรม」＝話し手自身（僕・私・俺）、「เท็น」＝話し手ではない人（テン）"}},
		{"性別は関係から", "พี่ ช่วย น้อง", "พี่", "自分より目下／女性", []string{"thai_text の人物: 「พี่」＝話し手自身（私）、「น้อง」＝話し手ではない人（年下の相手）", female}},
		{"自称が2語", "พี่ เปรม ช่วย", "พี่・เปรม", "自分より目下／顔見知り程度／男性", []string{"thai_text の人物: 「พี่」＝話し手自身（僕か俺）"}},
		{"自称が2語（逆順）", "พี่ เปรม ช่วย", "เปรม、พี่", "", []string{"thai_text の人物: 「เปรม」＝話し手自身（僕・私・俺）"}},
		{"代名詞・本文に無い語は使わない", "ผม รัก แม่", "ผม, なし、พ่อ", "自分と対等／男性", nil},
		{"性別の無い関係", "ฝน ตก", "", "自分と対等／顔見知り程度", nil},
		{"親でない話し手の ลูก", "พี่ ซื้อ มะม่วง สอง ลูก", "พี่", "", []string{"thai_text の人物: 「พี่」＝話し手自身（僕・私・俺）"}},
		{"犯罪者", "มิจฉาชีพ มา", "", "", []string{"thai_text の「มิจฉาชีพ」は犯罪で稼ぐ者の総称。詐欺の話でなければ「詐欺師」と訳さない（犯人・犯罪者・ひったくり 等、場面の犯罪に合わせる）"}},
	} {
		if got := speakerLines(translationTextFor(lang.JA), strings.Fields(c.words), c.self, c.relation, names); !slices.Equal(got, c.want) {
			t.Errorf("%s:\n got %q\nwant %q", c.name, got, c.want)
		}
	}
	// 英語・韓国語は人物と มิจฉาชีพ だけ（話し手の性別で訳が変わらない）。
	cake := []DramaName{{Thai: "เค้ก", En: "Cake", Ko: "케이크"}, {Thai: "เท็น", En: "Ten", Ko: "텐"}}
	for _, c := range []struct {
		l                 lang.Lang
		words, self, want string
	}{
		{lang.EN, "แม่ ปู่ ลูก", "แม่", `People in thai_text: "แม่" = the speaker, "ปู่" = not the speaker (Grandpa), "ลูก" = the listener (you) if it means child. The speaker is the parent and the listener is their child`},
		{lang.EN, "เค้ก รัก เท็น", "เค้ก", `People in thai_text: "เค้ก" = the speaker, "เท็น" = not the speaker (Ten)`},
		{lang.EN, "พี่ ช่วย น้อง", "พี่", `People in thai_text: "พี่" = the speaker, "น้อง" = not the speaker (you if the listener, otherwise a younger person)`},
		{lang.KO, "แม่ ปู่ ลูก", "แม่", `thai_text의 인물: "แม่"=화자 자신, "ปู่"=화자가 아닌 사람(할아버지), "ลูก"=자녀라는 뜻이면 청자(너). 화자는 부모, 청자는 그 자녀`},
		{lang.KO, "เค้ก รัก เท็น", "เค้ก", `thai_text의 인물: "เค้ก"=화자 자신, "เท็น"=화자가 아닌 사람(텐)`},
		{lang.KO, "พี่ ช่วย น้อง", "พี่", `thai_text의 인물: "พี่"=화자 자신, "น้อง"=화자가 아닌 사람(청자면 생략, 제삼자면 손아랫사람)`},
	} {
		text := translationTextFor(c.l)
		want := []string{c.want, text.crook}
		if got := speakerLines(text, strings.Fields(c.words+" มิจฉาชีพ"), c.self, "自分より目下／女性", cake); !slices.Equal(got, want) {
			t.Errorf("%s:\n got %q\nwant %q", c.l, got, want)
		}
	}
}

func TestKoreanTranslatedSeparately(t *testing.T) {
	gen := &twoStageGenerator{translations: []string{"밥을 먹어요."}}
	s, err := runTwoStage(gen, lang.KO)
	if err != nil || s.JapaneseTranslation != "밥을 먹어요." || len(gen.calls) != 2 {
		t.Fatalf("err=%v 呼び出し=%d", err, len(gen.calls))
	}
	if first := gen.calls[0]; strings.Contains(first.system+first.prompt, "translation") {
		t.Error("1段目の指示に訳の指示が残っている")
	}
	second := gen.calls[1]
	if !strings.Contains(second.prompt, "화자와 청자: 대등한 관계, 얼굴을 아는 정도") {
		t.Errorf("関係が渡っていない:\n%s", second.prompt)
	}
	if found := japaneseRe.FindString(second.system + second.prompt); found != "" {
		t.Errorf("韓国語の訳の指示に日本語が混ざっている: %q", found)
	}
}

func TestRelationCoversAllValues(t *testing.T) {
	for _, values := range [][]string{relationStatuses, relationIntimacy, relationSpeakers} {
		for _, v := range values {
			if relationKO[v] == "" {
				t.Errorf("%q の韓国語が無い", v)
			}
			if relationEN[v] == "" {
				t.Errorf("%q の英語が無い", v)
			}
		}
	}
}

func TestTranslatorFallsBackToSentenceModel(t *testing.T) {
	s := &Sentence{ThaiText: "เค้กกินข้าว"}
	req := &Request{Lang: lang.EN, TierLabel: "free"}

	translator := &twoStageGenerator{translations: []string{"I'm eating."}}
	gen := &twoStageGenerator{}
	req.Translator = translator
	if err := translateSentence(context.Background(), gen, s, "", req); err != nil || len(gen.calls) != 0 {
		t.Errorf("訳の担当だけで済んでいない: %v", err)
	}

	for name, broken := range map[string]*twoStageGenerator{
		"失敗":   {transErr: errors.New("401")},
		"空":    {translations: []string{""}},
		"別の言語": {translations: []string{"ご飯を食べます。"}},
	} {
		gen := &twoStageGenerator{translations: []string{"I'm having rice."}}
		req.Translator = broken
		err := translateSentence(context.Background(), gen, s, "", req)
		if err != nil || s.JapaneseTranslation != "I'm having rice." || len(broken.calls) != 1 {
			t.Errorf("%s: 例文の LLM で訳し直していない: %v", name, err)
		}
	}
}

// hangingGenerator は応答せず、ctx が切れるまで待つ。
type hangingGenerator struct{}

func (hangingGenerator) GenerateSentence(
	ctx context.Context, _, _ string, _ bool, _ string, _ map[string]any,
) (map[string]any, error) {
	<-ctx.Done()
	return nil, ctx.Err()
}

func TestTranslatorTimeoutFallsBack(t *testing.T) {
	old := translatorTimeout
	translatorTimeout = 10 * time.Millisecond
	defer func() { translatorTimeout = old }()
	s := &Sentence{ThaiText: "เค้กกินข้าว"}
	gen := &twoStageGenerator{translations: []string{"I'm having rice."}}
	req := &Request{Lang: lang.EN, TierLabel: "free", Translator: hangingGenerator{}}
	if err := translateSentence(context.Background(), gen, s, "", req); err != nil || s.JapaneseTranslation != "I'm having rice." {
		t.Errorf("時間切れで例文の LLM に切り替わっていない: %v", err)
	}
}

// ターゲットが คุณ の回は、所有・目的語でも使えるよう「คุณ を付けない」を外す。
func TestTargetKhunDropsOmitRule(t *testing.T) {
	const rule = "所有・目的語の คุณ を付けない"
	if got := BuildRegisterConstraint(Topics[3], []string{"คุณ"}); strings.Contains(got, rule) || !strings.Contains(got, "改まった敬称") {
		t.Errorf("คุณ がターゲットの回のルールが違う:\n%s", got)
	}
	if got := BuildRegisterConstraint(Topics[3], []string{"กิน"}); !strings.Contains(got, rule) {
		t.Errorf("ルールが載っていない:\n%s", got)
	}
}
