package themeshots

import (
	"context"
	"encoding/json"
	"errors"
	"math/rand"
	"strings"
	"testing"

	"github.com/mnbst/thai-memo/functions/go/internal/sentence"
)

// exampleAsker は例文に want を含むものへ hit、ほかへ miss を返す。
type exampleAsker struct {
	want      string
	hit, miss float64
	err       error
}

func (f exampleAsker) Ask(_ context.Context, input string, _ map[string]string) (map[string]float64, error) {
	if f.err != nil {
		return nil, f.err
	}
	var in struct {
		Example string `json:"example"`
	}
	_ = json.Unmarshal([]byte(input), &in)
	if strings.Contains(in.Example, f.want) {
		return map[string]float64{"fit": f.hit}, nil
	}
	return map[string]float64{"fit": f.miss}, nil
}

const writtenMedium = "解説・紹介文"

func TestWrittenSectionPicksBestExample(t *testing.T) {
	topic := sentence.Topics[10]
	want := writtenShots[topic][writtenMedium][3]
	// 最高点が低くても足切りせず、いちばん高い例文を使う。
	b := &Builder{Rand: rand.New(rand.NewSource(1)), Fit: exampleAsker{want: want, hit: 0.2, miss: 0.1}}
	s, ok := b.writtenSection(topic, writtenMedium, []string{"การบ้าน"})
	if !ok || !strings.Contains(s.Context, want) {
		t.Fatalf("いちばん高い例文が付いていない ok=%v: %s", ok, s.Context)
	}
}

func TestWrittenSectionUniformWithoutScores(t *testing.T) {
	topic := sentence.Topics[10]
	for name, b := range map[string]*Builder{
		"採点器なし": {Rand: rand.New(rand.NewSource(1))},
		"採点の失敗": {Rand: rand.New(rand.NewSource(1)), Fit: exampleAsker{err: errors.New("x")}},
	} {
		if _, ok := b.writtenSection(topic, writtenMedium, []string{"หุ้น"}); !ok {
			t.Errorf("%s: 一様に選んでいない", name)
		}
	}
}

// 採点は全例文に聞くので、例文が増えて費用が膨らまないよう上限を超えたら止める。
func TestWrittenShotsWithinFitMax(t *testing.T) {
	for topic, media := range writtenShots {
		for medium, texts := range media {
			if len(texts) > writtenFitMax {
				t.Errorf("%s %s: 例文 %d 文が上限 %d を超える。候補を絞ってから採点する形に変える", topic, medium, len(texts), writtenFitMax)
			}
		}
	}
}
