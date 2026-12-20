package quality

import (
	"context"
	"encoding/json"
	"fmt"
	"io"
	"net/http"
	"net/http/httptest"
	"slices"
	"strings"
	"sync/atomic"
	"testing"
	"time"

	"github.com/mnbst/thai-memo/functions/go/internal/lang"
)

func sample(n int) []Candidate {
	out := make([]Candidate, n)
	for i := range out {
		out[i] = Candidate{
			UID:                 "u1",
			SentenceID:          string(rune('a' + i)),
			ThaiText:            "ผมกินข้าว",
			Pronunciation:       "phom kin khao",
			JapaneseTranslation: "ご飯を食べます",
			KeyWord:             "กิน",
			Lang:                lang.JA,
		}
	}
	return out
}

// jevServer は thai_text ごとに決めた確率を返す Jev のスタブ。
// 指定の無い観点は 0.1 を返す。
type jevServer struct {
	scores map[string]map[string]float64 // thai_text → 観点 → 確率
	status int                           // 0 なら 200
	calls  atomic.Int32
	last   atomic.Value // 最後に受け取った本文
}

func (s *jevServer) handler(w http.ResponseWriter, r *http.Request) {
	s.calls.Add(1)
	if s.status != 0 {
		w.WriteHeader(s.status)
		return
	}
	raw, _ := io.ReadAll(r.Body)
	s.last.Store(raw)
	var body struct {
		State     map[string]string `json:"state"`
		Questions map[string]any    `json:"questions"`
	}
	_ = json.Unmarshal(raw, &body)
	answers := map[string]any{}
	for id := range body.Questions {
		p := 0.1
		if v, ok := s.scores[body.State["thai_text"]][id]; ok {
			p = v
		}
		answers[id] = map[string]any{"type": "noul", "noul": p}
	}
	_ = json.NewEncoder(w).Encode(map[string]any{"answers": answers})
}

func newJudge(t *testing.T, s *jevServer) *Judge {
	t.Helper()
	srv := httptest.NewServer(http.HandlerFunc(s.handler))
	t.Cleanup(srv.Close)
	return &Judge{APIKey: "k", Endpoint: srv.URL, HTTP: srv.Client()}
}

func TestReviewSplitsFlaggedAndAccepted(t *testing.T) {
	batch := sample(3)
	batch[1].ThaiText = "BAD"
	batch[1].SentenceID = "target"
	s := &jevServer{scores: map[string]map[string]float64{
		"BAD": {"collocation": 0.62, "grammar": 0.55},
	}}

	res, err := newJudge(t, s).Review(context.Background(), batch)
	if err != nil {
		t.Fatal(err)
	}
	if len(res.Flagged) != 1 || res.Flagged[0].SentenceID != "target" {
		t.Fatalf("不合格の対応がずれている: %+v", res.Flagged)
	}
	if len(res.Accepted) != 2 {
		t.Fatalf("合格は2件のはず: %+v", res.Accepted)
	}
	v := res.Verdicts[0]
	// 確率の高い順に、閾値を超えた観点だけが理由になる。
	if v.Index != 1 || v.Reason != "共起 0.62・文法 0.55" {
		t.Errorf("verdict = %+v", v)
	}
	// 閾値未満の観点も scores に残す（語の用法・訳の接続・呼称の音写・接続語の論理・
	// 王室僧侶用語・語の高さの混在は、語・接続語・カタカナが無い文には聞かない）。
	if len(v.Scores) != len(Aspects)-len(wordUsages)-5 {
		t.Errorf("scores は全観点を持つ: %v", v.Scores)
	}
	if s.calls.Load() != 3 {
		t.Errorf("1文1リクエストのはず: %d", s.calls.Load())
	}
}

// trans_add だけは閾値が高い。0.4〜0.65 は細かい揺れで立つ。
func TestTransAddUsesHigherThreshold(t *testing.T) {
	batch := sample(2)
	batch[0].ThaiText = "MID"
	batch[1].ThaiText = "HIGH"
	s := &jevServer{scores: map[string]map[string]float64{
		"MID":  {"trans_add": 0.55},
		"HIGH": {"trans_add": 0.7},
	}}
	res, err := newJudge(t, s).Review(context.Background(), batch)
	if err != nil {
		t.Fatal(err)
	}
	if len(res.Flagged) != 1 || res.Flagged[0].ThaiText != "HIGH" {
		t.Fatalf("trans_add 0.55 は合格・0.7 は不合格のはず: %+v", res.Flagged)
	}
}

// 英訳の文には日本語訳の観点を聞かない（Aspect.Langs）。
func TestEnglishSkipsTranslationAspects(t *testing.T) {
	batch := sample(1)
	batch[0].Lang = lang.EN
	batch[0].JapaneseTranslation = "I eat rice"
	s := &jevServer{scores: map[string]map[string]float64{
		"ผมกินข้าว": {"trans_add": 0.9, "trans_wrong": 0.9},
	}}
	res, err := newJudge(t, s).Review(context.Background(), batch)
	if err != nil {
		t.Fatal(err)
	}
	if len(res.Flagged) != 0 {
		t.Fatalf("英訳で訳の観点が効いている: %+v", res.Verdicts)
	}
	var body struct {
		Questions map[string]any `json:"questions"`
	}
	_ = json.Unmarshal(s.last.Load().([]byte), &body)
	want := 0
	for _, a := range Aspects {
		if !a.appliesTo(lang.EN) || a.Check != nil || a.Trigger != nil {
			if _, ok := body.Questions[a.ID]; ok {
				t.Errorf("英訳の文に %s を送っている", a.ID)
			}
			continue
		}
		want++
	}
	if len(body.Questions) != want {
		t.Errorf("質問数 = %d, want %d", len(body.Questions), want)
	}
}

// 呼び出しに失敗した文は合格にも不合格にもしない。判定できた分は返す。
func TestReviewKeepsJudgedOnError(t *testing.T) {
	good := &jevServer{}
	j := newJudge(t, good)
	fail := &jevServer{status: http.StatusBadRequest}
	failSrv := httptest.NewServer(http.HandlerFunc(fail.handler))
	t.Cleanup(failSrv.Close)

	res, err := j.Review(context.Background(), sample(2))
	if err != nil || len(res.Accepted) != 2 {
		t.Fatalf("正常系: %+v %v", res, err)
	}
	j.Endpoint = failSrv.URL
	res, err = j.Review(context.Background(), sample(2))
	if err == nil {
		t.Fatal("エラーを返していない")
	}
	if len(res.Accepted)+len(res.Flagged) != 0 {
		t.Errorf("判定できなかった文を振り分けている: %+v", res)
	}
}

func TestScoreRetriesOnRateLimit(t *testing.T) {
	var n atomic.Int32
	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if n.Add(1) == 1 {
			w.WriteHeader(http.StatusTooManyRequests)
			return
		}
		answers := map[string]any{}
		for _, a := range Aspects {
			answers[a.ID] = map[string]any{"noul": 0.1}
		}
		_ = json.NewEncoder(w).Encode(map[string]any{"answers": answers})
	}))
	t.Cleanup(srv.Close)
	j := &Judge{APIKey: "k", Endpoint: srv.URL, HTTP: srv.Client()}
	res, err := j.Review(context.Background(), sample(1))
	if err != nil || len(res.Accepted) != 1 {
		t.Fatalf("429 の後に再試行していない: %+v %v", res, err)
	}
}

// 観点が欠けたレスポンスは判定不能（欠けた観点を合格にしない）。
func TestParseScoresRejectsMissingAspect(t *testing.T) {
	raw := []byte(`{"answers":{"collocation":{"noul":0.1}}}`)
	if _, err := ParseScores(raw, Aspects); err == nil {
		t.Error("観点の欠落を通している")
	}
	if _, err := ParseScores([]byte(`not json`), Aspects); err == nil {
		t.Error("壊れた JSON を通している")
	}
}

func TestRequestBodyState(t *testing.T) {
	c := sample(1)[0]
	raw, err := json.Marshal(RequestBody("jev-latest", c))
	if err != nil {
		t.Fatal(err)
	}
	body := string(raw)
	// thai_text を先頭に固定する。Jev は state のキー順で確率が動き、閾値は
	// この順で測っている（map だと辞書順で japanese_translation が先に来る）。
	i := strings.Index(body, `"state":`)
	if i < 0 || !strings.HasPrefix(body[i:], `"state":{"thai_text":`) {
		t.Errorf("state が thai_text から始まっていない: %s", body)
	}
	// 発音は渡さない（読ませる情報を増やすほど注意が散る）。
	if strings.Contains(body, "pronunciation") || strings.Contains(body, "phom") {
		t.Error("発音まで渡している")
	}
	if !strings.Contains(body, `"key_word":"กิน"`) {
		t.Errorf("key_word を渡していない: %s", body)
	}
	c.KeyWord = ""
	raw, _ = json.Marshal(RequestBody("m", c))
	if strings.Contains(string(raw), "key_word\":") || strings.Contains(string(raw), `"key_word":`) {
		t.Error("空の key_word を渡している")
	}
	// 観点は並列に評価され互いを見ないので、各問が state の説明を持つ。
	for id, q := range RequestBody("m", c)["questions"].(map[string]any) {
		ins := q.(map[string]any)["instructions"].(string)
		if !strings.HasPrefix(ins, aspectPreamble) {
			t.Errorf("%s に state の説明が無い", id)
		}
	}
}

// 差し戻しの指摘にタイ語を入れない（生成側が写す）。Note を持つ観点は Note を使う。
func TestRetryNotesHaveNoThai(t *testing.T) {
	var ids []string
	for _, a := range slices.Concat(Aspects, PoolAspects) {
		ids = append(ids, a.ID)
	}
	for _, n := range (Verdict{Hits: ids}).RetryNotes() {
		for _, r := range n {
			if r >= 0x0E00 && r <= 0x0E7F {
				t.Errorf("差し戻しの指摘にタイ文字がある: %s", n)
				break
			}
		}
	}
}

// どの観点で落ちても指摘が1つ付く。指摘が空だと不合格の文が合格扱いで出る。
func TestRetryNotesCoverAllAspects(t *testing.T) {
	for _, a := range slices.Concat(Aspects, PoolAspects) {
		if n := (Verdict{Hits: []string{a.ID}}).RetryNotes(); len(n) != 1 {
			t.Errorf("%s（%s）: 指摘が %d 件", a.ID, a.Label, len(n))
		}
	}
}

// 文字種・記号はコードで判定し、Jev には送らない。
func TestCodeChecks(t *testing.T) {
	batch := sample(3)
	batch[0].JapaneseTranslation = "พี่と一緒に行きたい"
	batch[1].JapaneseTranslation = "兄（姉）が助けてくれなかった。"
	s := &jevServer{}
	res, err := newJudge(t, s).Review(context.Background(), batch)
	if err != nil {
		t.Fatal(err)
	}
	// 括弧の補足は許容する（2026-10-19）。
	if len(res.Flagged) != 1 || len(res.Accepted) != 2 {
		t.Fatalf("タイ文字の文だけ不合格のはず: %+v", res)
	}
	if res.Verdicts[0].Reason != "訳にタイ文字 1.00" {
		t.Errorf("reason = %q", res.Verdicts[0].Reason)
	}
	var body struct {
		Questions map[string]any `json:"questions"`
	}
	_ = json.Unmarshal(s.last.Load().([]byte), &body)
	for _, id := range []string{"trans_thai"} {
		if _, ok := body.Questions[id]; ok {
			t.Errorf("コード判定の %s を Jev に送っている", id)
		}
	}

	// 英訳でもタイ文字は判定する。
	en := sample(2)
	en[0].Lang, en[0].JapaneseTranslation = lang.EN, "I go with พี่"
	en[1].Lang, en[1].JapaneseTranslation = lang.EN, "I (really) like it"
	res, _ = newJudge(t, &jevServer{}).Review(context.Background(), en)
	if len(res.Flagged) != 1 || res.Flagged[0].JapaneseTranslation != "I go with พี่" {
		t.Errorf("英訳の判定が違う: %+v", res.Flagged)
	}
}

// 訳の形のルール（rules.go）。例は prod プールと ablation で実際に出た訳。
func TestTranslationRules(t *testing.T) {
	cases := []struct {
		l          lang.Lang
		thai, tr   string
		want       bool
		check      func(Candidate) bool
		checkLabel string
	}{
		{lang.EN, "", "I progressive go buy stuff work.", true, gramTerm, "gramTerm"},
		{lang.EN, "", "Go order spicy less for [me] please.", true, gramTerm, "gramTerm"},
		{lang.EN, "", "Is this a question?", false, gramTerm, "gramTerm"},
		{lang.EN, "", "Now I not ache.", true, bareNot, "bareNot"},
		{lang.EN, "", "If I not go you will sad?", true, bareNot, "bareNot"},
		{lang.EN, "", "Do you not like it?", false, bareNot, "bareNot"},
		{lang.EN, "", "I do not work tomorrow.", false, bareNot, "bareNot"},
		{lang.JA, "", "私 not 行く。", false, bareNot, "bareNot"},
		{lang.JA, "เย็นนี้จะไปซื้อเสื้อที่ตลาดนัด", "今晩ナイトマーケットでシャツを買う。", false, knownMistrans, "knownMistrans"},
		{lang.JA, "ผมซื้อเสื้อที่ตลาดนัดบ่อย", "ナイトマーケットでよくシャツを買う。", true, knownMistrans, "knownMistrans"},
		{lang.JA, "ผมซื้อเสื้อที่ตลาดนัดบ่อย", "市場でよくシャツを買う。", false, knownMistrans, "knownMistrans"},
		{lang.EN, "ผมซื้อเสื้อที่ตลาดนัดบ่อย", "I often buy shirts at the night market.", true, knownMistrans, "knownMistrans"},
		{lang.JA, "ผมจะขึ้นรถไฟฟ้า", "私はBTSに乗る。", true, knownMistrans, "knownMistrans"},
		{lang.JA, "ผมจะขึ้นรถไฟฟ้าบีทีเอส", "私はBTSに乗る。", false, knownMistrans, "knownMistrans"},
		// สบายดี は 2026-12-13 に外した（物・場所の心地よさに使うのも自然）。
		{lang.JA, "เสื้อตัวนี้ใส่แล้วสบายดีผมชอบครับ", "", false, wordMisuse, "wordMisuse"},
		{lang.JA, "มึงดูบนยอดชั้นนี้", "", true, wordMisuse, "wordMisuse"},
		{lang.JA, "ทัวร์นี้ไปที่ยอดเขาประจำ", "", false, wordMisuse, "wordMisuse"},
		{lang.JA, "บางทีคุณลดราคาให้ได้ไหมครับ", "", true, wordMisuse, "wordMisuse"},
		{lang.JA, "บางทีผมก็ลืมขอบคุณครับ", "", false, wordMisuse, "wordMisuse"},
		{lang.JA, "พี่อย่าขยับบนวินครับ", "", true, wordMisuse, "wordMisuse"},
		{lang.JA, "พรุ่งนี้ทัวร์จะเลื่อนก็ตาม ผมก็ต้องไปที่นั่นครับ", "", true, concessiveNoHead, "concessiveNoHead"},
		{lang.JA, "ถึงรู้ว่าอาหารนี้มีถั่ว ผมก็ยังทานไปก็ตาม", "", true, concessiveNoHead, "concessiveNoHead"},
		{lang.JA, "ถึงพรุ่งนี้ทัวร์จะเลื่อนก็ตาม ผมก็ต้องไป", "", false, concessiveNoHead, "concessiveNoHead"},
		{lang.JA, "เหนื่อยแค่ไหนก็ตามต้องสู้ต่อ", "", false, concessiveNoHead, "concessiveNoHead"},
		{lang.JA, "มึงจะเชื่อหรือไม่ก็ตาม ดวงมึงแม่นนะ", "", false, concessiveNoHead, "concessiveNoHead"},
		{lang.JA, "แผนงานนี้ชัดเจน อย่างไรก็ตามงบมีจำกัด", "", false, concessiveNoHead, "concessiveNoHead"},
		{lang.JA, "มึงทายว่ากูชอบมึง งั้นก็ตามนั้นเลย", "", false, concessiveNoHead, "concessiveNoHead"},
		{lang.JA, "ตั้งแต่เริ่มชอบ ก็ตามดูผลงานเขาเรื่อยๆ ค่ะ", "", false, concessiveNoHead, "concessiveNoHead"},
	}
	for _, c := range cases {
		got := c.check(Candidate{Lang: c.l, ThaiText: c.thai, JapaneseTranslation: c.tr})
		if got != c.want {
			t.Errorf("%s(%q) = %v, want %v", c.checkLabel, c.tr, got, c.want)
		}
	}
}

// 訳の接続は接続語がある文に、呼称の音写はカタカナがある訳にだけ聞く。
func TestConjVocativeTriggers(t *testing.T) {
	cases := []struct {
		thai, tr  string
		conj, voc bool
	}{
		{"คดีนี้ร้ายแรงกว่าที่เราคิดไว้มาก", "この事件は思っていたよりずっと深刻だ。", false, false},
		{"ไปไม่ทันเพราะตื่นสาย", "寝坊したので間に合わなかった。", true, false},
		{"เฮีย ช่วยหน่อย", "ヘイ、手伝って。", false, true},
	}
	for _, c := range cases {
		body := RequestBody("m", Candidate{ThaiText: c.thai, JapaneseTranslation: c.tr, Lang: lang.JA})["questions"].(map[string]any)
		_, conj := body["trans_conj"]
		_, voc := body["trans_vocative"]
		if conj != c.conj || voc != c.voc {
			t.Errorf("%s: trans_conj=%v trans_vocative=%v", c.thai, conj, voc)
		}
	}
}

// 語の用法の観点は、その語がある文にだけ聞く。
func TestWordUsageAspectsAreTriggered(t *testing.T) {
	batch := sample(3)
	batch[1].ThaiText = "มองเห็นยอดตึกจากตรงนี้"
	batch[2].ThaiText = "รอแป๊บ ห้าวินาที"
	s := &jevServer{scores: map[string]map[string]float64{
		"มองเห็นยอดตึกจากตรงนี้": {"usage_yod": 0.9},
	}}
	j := newJudge(t, s)
	res, err := j.Review(context.Background(), batch)
	if err != nil {
		t.Fatal(err)
	}
	if len(res.Flagged) != 1 || res.Flagged[0].ThaiText != "มองเห็นยอดตึกจากตรงนี้" {
		t.Fatalf("ยอด の文だけ不合格のはず: %+v", res.Verdicts)
	}
	for _, c := range batch {
		body := RequestBody("m", c)["questions"].(map[string]any)
		_, yod := body["usage_yod"]
		_, win := body["usage_win"]
		if yod != strings.Contains(c.ThaiText, "ยอด") || win {
			t.Errorf("%s: usage_yod=%v usage_win=%v", c.ThaiText, yod, win)
		}
	}
	if notes := res.Verdicts[0].RetryNotes(); len(notes) != 1 || !strings.Contains(notes[0], "頂上") {
		t.Errorf("notes = %v", notes)
	}
}

func TestFlagIDIsStable(t *testing.T) {
	c := Candidate{UID: "u1", SentenceID: "s1"}
	if FlagID(c) != "u1_s1" {
		t.Errorf("doc ID が固定でない: %s", FlagID(c))
	}
}

func TestFlagDocCarriesSentenceBody(t *testing.T) {
	created := time.Date(2026, 9, 1, 0, 0, 0, 0, time.UTC)
	judged := created.Add(24 * time.Hour)
	c := Candidate{
		UID: "u1", SentenceID: "s1",
		ThaiText: "ผมกินข้าว", JapaneseTranslation: "ご飯を食べます",
		KeyWord: "กิน", Topic: "食べ物", Emotion: "neutral",
		GenerationTier: "premium", CreatedAt: created,
	}
	v := Verdict{Reason: "共起 0.62", Scores: map[string]float64{"collocation": 0.62}}

	doc := FlagDoc(c, v, "jev-latest", judged)

	// 30日後に例文が消えても台帳が読めること＝本文の複製が要る。
	for k, want := range map[string]any{
		"thai_text":            "ผมกินข้าว",
		"japanese_translation": "ご飯を食べます",
		"key_word":             "กิน",
		"topic":                "食べ物",
		"uid":                  "u1",
		"sentence_id":          "s1",
		"reason":               "共起 0.62",
		"judge_model":          "jev-latest",
		"created_at":           created,
		"judged_at":            judged,
	} {
		if doc[k] != want {
			t.Errorf("%s = %v, want %v", k, doc[k], want)
		}
	}
	if fmt.Sprint(doc["scores"]) != fmt.Sprint(v.Scores) {
		t.Errorf("scores = %v", doc["scores"])
	}
}

func TestLatinName(t *testing.T) {
	for text, want := range map[string]bool{
		"กฎที่ร้านของ Lynx มีแค่นี้":     true,
		"ข้าวแกงนี่อร่อยมากนะพี่Kang":    true,
		"หมอดู TK มาแรงที่สุดแล้วตอนนี้": false,
		"เรียก Grab ไปสถานีดีกว่า":       false,
		"มาวินชอบเพลงร็อค":               false,
	} {
		if got := latinName(Candidate{ThaiText: text}); got != want {
			t.Errorf("latinName(%q) = %v, want %v", text, got, want)
		}
	}
}

func TestForeignScript(t *testing.T) {
	for text, want := range map[string]bool{
		"พี่มูนファーครับ": true,
		"ผมชอบ寿司":       true,
		"오빠ครับ":        true,
		"พี่หมื่นฟ้าครับ ไปดูบอร์ดกัน": false,
		"เรียก Grab ไปสถานีดีกว่า":     false,
	} {
		if got := foreignScript(Candidate{ThaiText: text}); got != want {
			t.Errorf("foreignScript(%q) = %v, want %v", text, got, want)
		}
	}
}

func TestCasualPronoun(t *testing.T) {
	cases := []struct {
		w    Word
		want bool
	}{
		{Word{"เค้า", "彼"}, true},
		{Word{"เค้า", "私（親しい間柄で使う一人称）"}, true},
		{Word{"ชั้น", "私（カジュアル）"}, true},
		{Word{"ชั้น", "I (female, informal)"}, true},
		{Word{"ชั้น", "나(여성 1인칭)"}, true},
		{Word{"ชั้น", "階"}, false},
		{Word{"ชั้น", "shelf"}, false},
		{Word{"ชั้น", "level"}, false},
		{Word{"ฉัน", "私"}, false},
		{Word{"เขา", "彼"}, false},
	}
	for _, c := range cases {
		if got := casualPronoun(Candidate{Words: []Word{c.w}}); got != c.want {
			t.Errorf("casualPronoun(%v) = %v, want %v", c.w, got, c.want)
		}
	}
}
