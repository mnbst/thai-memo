package bldrama

import (
	"context"
	"encoding/json"
	"errors"
	"math/rand"
	"strings"
	"testing"

	"github.com/mnbst/thai-memo/functions/go/internal/embeddings"
)

// fakeRanker は作品名に want を含む場面をいちばん近くする。
type fakeRanker struct{ want string }

func (f fakeRanker) SceneSimilarities(_ context.Context, _ string, scenes []embeddings.Scene) ([]float64, error) {
	out := make([]float64, len(scenes))
	for i, s := range scenes {
		if strings.Contains(s.Name, f.want) {
			out[i] = 1
		}
	}
	return out, nil
}

// fakeAsker は設定に want を含む作品へ hit、ほかへ miss を返す。
type fakeAsker struct {
	want      string
	hit, miss float64
	err       error
}

func (f fakeAsker) Ask(_ context.Context, input string, _ map[string]string) (map[string]float64, error) {
	if f.err != nil {
		return nil, f.err
	}
	var in struct {
		DramaSetting string `json:"drama_setting"`
	}
	_ = json.Unmarshal([]byte(input), &in)
	if strings.Contains(in.DramaSetting, f.want) {
		return map[string]float64{"fit": f.hit}, nil
	}
	return map[string]float64{"fit": f.miss}, nil
}

func TestMoodSectionPicksFittingDrama(t *testing.T) {
	b := &Builder{Rand: rand.New(rand.NewSource(1)),
		Ranker: fakeRanker{want: "Peaceful Property"},
		Fit:    fakeAsker{want: "お化け付き不動産", hit: 0.9, miss: 0.1}}
	s := b.MoodSection([]string{"ผี"})
	if !strings.Contains(s.Context, "お化け付き不動産") {
		t.Fatalf("合う作品の設定が付いていない: %s", s.Context)
	}
}

func TestMoodSectionNoFittingDrama(t *testing.T) {
	b := &Builder{Rand: rand.New(rand.NewSource(1)),
		Ranker: fakeRanker{want: "Peaceful Property"},
		Fit:    fakeAsker{want: "該当なし", hit: 0.9, miss: 0.3}}
	if s := b.MoodSection([]string{"หุ้น"}); s.Context != "" {
		t.Fatalf("合う作品が無いのに設定が付いた: %s", s.Context)
	}
}

func TestMoodSectionFallsBackToUniform(t *testing.T) {
	for name, b := range map[string]*Builder{
		"採点器なし": {Rand: rand.New(rand.NewSource(1))},
		"採点の失敗": {Rand: rand.New(rand.NewSource(1)), Ranker: fakeRanker{}, Fit: fakeAsker{err: errors.New("x")}},
	} {
		if s := b.MoodSection([]string{"หุ้น"}); !strings.Contains(s.Context, "ドラマの設定") {
			t.Errorf("%s: 一様に選んだ作品が付いていない", name)
		}
	}
}
