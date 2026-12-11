// Package themefit は語がテーマの会話で普通に使えるかの表（語 × 個別テーマ）を引く。
//
// テーマ指定の回で、場面（ショット）に結び付かなかった語をそのテーマで作ると、
// 語を無理に入れた不自然な文になる（เล่นงาน × 買い物 → กระเป๋าเงินโดนเล่นงาน、
// 2026-12-02）。場面に結び付かない語は、この表でテーマに合うものだけを使う。
//
// 表は Gemini Decisions（gemini-decision-1）で頻度上位の語ごとに事前に採点した
// （cmd/themefit）。問いは「その話題で話すときにタイ語話者が普通の意味で言うか」。
// BL は「ドラマの中のセリフ」、恋愛は「恋人・好きな人との会話」として別の問いで聞く
// （「BL ドラマについて話す」と読まれて日常語が落ちた。เข้าเรียน 0.21 → 0.98）。
// 30語×5テーマの目視ラベルで AUC 0.88、閾値 0.4 で合う語の 71% が残り、合わない語の
// 通過は 11%（2026-12-02）。
package themefit

import (
	_ "embed"
	"encoding/json"
	"log"
	"sync"

	"github.com/mnbst/thai-memo/functions/go/internal/wordclass"
)

//go:embed theme_fit.json
var tableJSON []byte

// DefaultThreshold 以上（0〜1）の語を、そのテーマに合う語とする。
const DefaultThreshold = 0.4

const romance = "恋愛・男女関係（告白、デート、甘い言葉、遠距離、別れ、仲直り）"

// thresholds は DefaultThreshold から変えるテーマ。礼儀作法は目視で合う語の4割を
// 落としていたので下げる（11語中4語、2026-12-02）。恋愛は 0.4〜0.59 の語の大半が
// 恋愛の会話に合わない（วิทยาศาสตร์・หุ้น・วัว・ไต・อุโมงค์ 等）ので上げる。3000位までで
// 場面に結び付かない語のうち約320語が恋愛から外れる（2026-12-02）。
var thresholds = map[string]float64{
	"礼儀作法（ワイの使い分け、敬語、タブー、食事マナー、贈り物）": 0.3,
	romance: 0.6,
}

// allowed は閾値に届かなくても、そのテーマに合うとする語（目視で合うとした語）。
var allowed = map[string]map[string]bool{
	romance: {
		"อันตราย": true, "ฐานะ": true, "อุปสรรค": true, // อันตรายต่อใจ・身分違い・恋の障害
		"ดวงจันทร์": true, "ซากุระ": true, "เปียโน": true,
	},
}

type table struct {
	topic  map[string]int     // テーマ → scores の列
	scores map[string][]uint8 // 語 → テーマごとの点（0〜100）
}

var (
	loadOnce sync.Once
	loaded   *table
)

func load() *table {
	loadOnce.Do(func() {
		var raw struct {
			Topics []string           `json:"topics"`
			Scores map[string][]uint8 `json:"scores"`
		}
		if err := json.Unmarshal(tableJSON, &raw); err != nil {
			log.Printf("themefit: 表を読めない: %v", err)
			loaded = &table{}
			return
		}
		t := &table{topic: make(map[string]int, len(raw.Topics)), scores: raw.Scores}
		for i, name := range raw.Topics {
			t.topic[name] = i
		}
		loaded = t
	})
	return loaded
}

// Known は word が表にあり、topics のどれかが表の列にあるか。
// false のときは Fits で判断できないので、呼び出し側は従来どおりに扱う。
func Known(word string, topics []string) bool {
	t := load()
	if _, ok := t.scores[word]; !ok {
		return false
	}
	for _, topic := range topics {
		if _, ok := t.topic[topic]; ok {
			return true
		}
	}
	return false
}

// Fits は word が topics（まとめたテーマなら中身の個別テーマ）のどれかに合うか。
// 表に無い語・テーマは合うとする（判断できない語を落とさない）。
//
// 機能語（wordclass.IsFunctionWord）は表を見ずに合うとする。話題を持たない語は
// 「その話題で言うか」の問いで点がぶれ、どのテーマでも使える มัน・เลย・คง・อาจ が
// 0.2〜0.4 で落ちていた。機能語は全て頻度300位前後までで、プロンプトの機能語の手順
// （テーマの文を先に作って入れる）で作る（2026-12-02）。
//
// 機能語の一覧に無い文法語（ตอนที่・แห่ง・อยู่แล้ว 等）も、テーマを選ばない語
// （neutralWords、基準は cmd/themefit/neutral.go）なら同じく通す。
func Fits(word string, topics []string) bool {
	if wordclass.IsFunctionWord(word) || neutralWords[word] {
		return true
	}
	if !Known(word, topics) {
		return true
	}
	t := load()
	row := t.scores[word]
	for _, topic := range topics {
		i, ok := t.topic[topic]
		if !ok || i >= len(row) {
			continue
		}
		if allowed[topic][word] {
			return true
		}
		th := DefaultThreshold
		if v, ok := thresholds[topic]; ok {
			th = v
		}
		if float64(row[i])/100 >= th {
			return true
		}
	}
	return false
}
