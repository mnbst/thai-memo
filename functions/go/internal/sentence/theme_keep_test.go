package sentence

import (
	"context"
	"testing"

	"github.com/mnbst/thai-memo/functions/go/internal/lang"
)

func TestKeepThemeWordsPinned(t *testing.T) {
	shop := Topics[5]
	out := []TargetWord{
		{Word: "เล่นงาน", Topic: shop},                    // 場面なし・テーマに合わない → 外す
		{Word: "ลดราคา", Topic: shop},                     // 場面なし・テーマに合う
		{Word: "เล่นงาน", Topic: shop, sceneLinked: true}, // 場面に結び付いた語は見ない
		{Word: "ช่วงนี้", Topic: shop},
	}
	got := keepThemeWords(out, TopicChoice{Topic: shop}, 3)
	if len(got) != 3 || got[0].Word != "ลดราคา" || !got[1].sceneLinked || got[2].Word != "ช่วงนี้" {
		t.Fatalf("got %+v", got)
	}
}

func TestKeepThemeWordsFillsWhenShort(t *testing.T) {
	shop := Topics[5]
	out := []TargetWord{{Word: "ลดราคา", Topic: shop}, {Word: "เล่นงาน", Topic: shop}}
	got := keepThemeWords(out, TopicChoice{Topic: shop}, 2)
	if len(got) != 2 || got[1].Word != "เล่นงาน" {
		t.Fatalf("足りないときは外した語で埋める: %+v", got)
	}
}

func TestKeepThemeWordsGroupRetopic(t *testing.T) {
	// まとめたテーマで場面の無い語は、中身のうち合うテーマへ付け替える。
	got := keepThemeWords([]TargetWord{{Word: "พายุ", Topic: Topics[5], Group: LifeTopic}},
		TopicChoice{Topic: LifeTopic}, 1)
	if len(got) != 1 || got[0].Topic != Topics[8] {
		t.Fatalf("付け替わらない: %+v", got)
	}
}

func TestKeepThemeWordsOmakase(t *testing.T) {
	shop := Topics[5]
	got := keepThemeWords([]TargetWord{{Word: "เล่นงาน", Topic: shop}, {Word: "ลดราคา", Topic: shop}},
		TopicChoice{Pool: Topics}, 2)
	if len(got) != 2 || got[0].Topic != "" || got[1].Topic != shop {
		t.Fatalf("おまかせは語を落とさずテーマだけ外す: %+v", got)
	}
}

// premium は語がテーマに合わない組の在庫を使わない（LLM で場面つきに作り直す）。free は使う。
func TestPickCachedSkipsUnfitPool(t *testing.T) {
	shop := Topics[5]
	bank := &topicBank{stock: map[[2]string]bool{{"เล่นงาน", shop}: true, {"พายุ", Topics[5]}: true, {"พายุ", Topics[8]}: true}}
	if got, _, _ := pickCached(context.Background(), bank, TargetWord{Word: "เล่นงาน", Topic: shop, Matched: true}, lang.JA, true, nil); got != nil {
		t.Errorf("合わない組の在庫を使った: %v", got)
	}
	if got, _, _ := pickCached(context.Background(), bank, TargetWord{Word: "เล่นงาน", Topic: shop}, lang.JA, true, nil); got == nil {
		t.Error("free は在庫を使う")
	}
	// まとめたテーマは合う中身（天気）の在庫だけから引く。
	for range 20 {
		_, topic, _ := pickCached(context.Background(), bank,
			TargetWord{Word: "พายุ", Topic: Topics[5], Group: LifeTopic, Matched: true}, lang.JA, true, nil)
		if topic != Topics[8] {
			t.Fatalf("合わない中身の在庫から引いた: %s", topic)
		}
	}
}
