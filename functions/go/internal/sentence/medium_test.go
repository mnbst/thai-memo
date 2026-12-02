package sentence

import (
	"math/rand"
	"testing"
)

func TestDrawMediumWrittenHeavyTopics(t *testing.T) {
	r := &Resolver{Rand: rand.New(rand.NewSource(1))}
	count := func(topic string) float64 {
		written := 0
		for i := 0; i < 4000; i++ {
			if r.DrawMedium(topic) != Media[0].Name {
				written++
			}
		}
		return float64(written) / 4000
	}
	if got := count(Topics[12]); got < 0.45 || got > 0.55 {
		t.Errorf("伝統・祭りの解説文の割合 = %.2f, want 約0.5", got)
	}
	if got := count(Topics[1]); got < 0.2 || got > 0.3 {
		t.Errorf("食べ物の解説文の割合 = %.2f, want 約0.25", got)
	}
}

func TestMediumForWrittenWords(t *testing.T) {
	r := rand.New(rand.NewSource(1))
	for i := 0; i < 50; i++ {
		if got := mediumFor("ดั่ง", Topics[10], r.Intn); got != Media[1].Name {
			t.Fatalf("書き言葉の語の媒体 = %s, want %s", got, Media[1].Name)
		}
		if got := mediumFor("โปรด", Topics[1], r.Intn); got != Media[1].Name {
			t.Fatalf("formal クラスの語の媒体 = %s, want %s", got, Media[1].Name)
		}
	}
	// BL は書き言葉でも強制しない（従来の抽選。会話への固定は生成時）。
	bl := 0
	for i := 0; i < 400; i++ {
		if mediumFor("ดั่ง", BLTopic, r.Intn) == Media[0].Name {
			bl++
		}
	}
	if bl == 0 {
		t.Errorf("BL で書き言葉の語を解説文に固定している")
	}
	conv := 0
	for i := 0; i < 400; i++ {
		if mediumFor("กิน", Topics[1], r.Intn) == Media[0].Name {
			conv++
		}
	}
	if conv < 250 || conv > 350 {
		t.Errorf("書き言葉でない語は従来どおり抽選（会話 約3/4）: %d/400", conv)
	}
}
