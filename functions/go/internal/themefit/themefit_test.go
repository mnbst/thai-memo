package themefit

import "testing"

const (
	shopping = "買い物（値段交渉、サイズ・色の確認、返品、ナイトマーケット）"
	weather  = "天気（暑さ、雨季、台風、日焼け対策）"
	romanceT = "恋愛・男女関係（告白、デート、甘い言葉、遠距離、別れ、仲直り）"
	bl       = "タイBLドラマ（告白、すれ違い、再会、嫉妬、裏切り、仲直り、壁ドン、あだ名呼び）"
)

func TestFits(t *testing.T) {
	cases := []struct {
		word   string
		topics []string
		want   bool
	}{
		{"เล่นงาน", []string{shopping}, false}, // 財布を擬人化した文になった語
		{"หนาว", []string{weather}, true},
		{"ช่วงนี้", []string{weather}, true},
		{"เข้าเรียน", []string{bl}, true}, // ドラマの中のセリフとして聞く
		{"เล่นงาน", []string{shopping, "礼儀作法（ワイの使い分け、敬語、タブー、食事マナー、贈り物）"}, false},
		{"หุ้น", []string{romanceT}, false},        // 58点。恋愛は 0.6 未満を外す
		{"อันตราย", []string{romanceT}, true},      // 58点だが許可リストで残す
		{"พิซซ่า", []string{romanceT}, true},       // 95点
		{"ไม่มีในตาราง", []string{shopping}, true}, // 表に無い語は落とさない
		{"มัน", []string{shopping}, true},          // 33点だが機能語は表を見ない
		{"คง", []string{romanceT}, true},           // 53点（恋愛は 0.6 未満を外す）だが機能語
		{"เสียที", []string{shopping}, true},       // 機能語の一覧に無いが、テーマを選ばない語
		{"คุก", []string{shopping}, false},         // 点は平らだが名詞なのでテーマを選ばない語にしない
		{"เล่นงาน", []string{"無いテーマ"}, true},       // 表に無いテーマも同じ
	}
	for _, c := range cases {
		if got := Fits(c.word, c.topics); got != c.want {
			t.Errorf("Fits(%s, %v) = %v, want %v", c.word, c.topics, got, c.want)
		}
	}
}

func TestTableCoversTopics(t *testing.T) {
	tb := load()
	if len(tb.topic) != 17 || len(tb.scores) < 9000 {
		t.Fatalf("表が小さい: topics=%d words=%d", len(tb.topic), len(tb.scores))
	}
	for w, row := range tb.scores {
		if len(row) != len(tb.topic) {
			t.Fatalf("%s の列数 %d", w, len(row))
		}
	}
}
