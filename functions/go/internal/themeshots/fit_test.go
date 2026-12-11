package themeshots

import (
	"context"
	"strings"
	"testing"

	"github.com/mnbst/thai-memo/functions/go/internal/sentence"
)

type fakeAsker struct{ inputs []string }

func (f *fakeAsker) Ask(_ context.Context, input string, q map[string]string) (map[string]float64, error) {
	f.inputs = append(f.inputs, input)
	return map[string]float64{"fit": 0.5}, nil
}

// 入力は測ったときと同じキー順。場面名の出どころの印は外し、BL はドラマの場面名を使う。
func TestFitInput(t *testing.T) {
	got := fitInput("แว่น", "", sentence.ScenePick{Topic: sentence.Topics[5], ShotID: "shop_389"})
	if !strings.HasPrefix(got, `{"key_word":"แว่น","scene":"スマホ用品を探す","situation":"平日の夕方`) {
		t.Errorf("theme: %s", got)
	}
	got = fitInput("บุก", "", sentence.ScenePick{Topic: sentence.Topics[15], ShotID: "ob_39"})
	if !strings.Contains(got, `"scene":"市場からの帰りが遅いと叱る","situation":"市場からの帰りが遅いと叱る","example":"รีบเอาผักไปล้างเลย`) {
		t.Errorf("BL: %s", got)
	}
}

// 働きのある語は入力の末尾に key_word_nuance を足し、働きを見る問いで聞く。
func TestSceneFitNuance(t *testing.T) {
	a := &qAsker{}
	f := &FitScorer{Asker: a}
	if _, err := f.SceneFit(context.Background(), "ใจเย็น", []sentence.ScenePick{{Topic: sentence.Topics[5], ShotID: "shop_389"}}); err != nil {
		t.Fatal(err)
	}
	if !strings.Contains(a.input, `"key_word_nuance":"ใจเย็น は`) || a.q != sceneFitNuanceQuestion {
		t.Errorf("input=%s q=%s", a.input, a.q)
	}
	f.NoNuance = true
	if _, err := f.SceneFit(context.Background(), "ใจเย็น", []sentence.ScenePick{{Topic: sentence.Topics[5], ShotID: "shop_389"}}); err != nil {
		t.Fatal(err)
	}
	if strings.Contains(a.input, "key_word_nuance") || a.q != sceneFitQuestion {
		t.Errorf("NoNuance: input=%s q=%s", a.input, a.q)
	}
}

type qAsker struct{ input, q string }

func (f *qAsker) Ask(_ context.Context, input string, q map[string]string) (map[string]float64, error) {
	f.input, f.q = input, q["fit"]
	return map[string]float64{"fit": 0.5}, nil
}

func TestSceneFit(t *testing.T) {
	a := &fakeAsker{}
	f := &FitScorer{Asker: a}
	got, err := f.SceneFit(context.Background(), "แว่น", []sentence.ScenePick{
		{Topic: sentence.Topics[5], ShotID: "shop_389"}, {Topic: sentence.Topics[5], ShotID: "shop_260"},
	})
	if err != nil || len(got) != 2 || len(a.inputs) != 2 {
		t.Fatalf("got=%v err=%v inputs=%d", got, err, len(a.inputs))
	}
}

// 媒体の例文があるテーマ・媒体では場面を使わない。会話と BL は使う。
func TestUsesScene(t *testing.T) {
	b := &Builder{}
	conv, written := sentence.Media[0].Name, sentence.Media[1].Name
	if !b.UsesScene(sentence.Topics[1], conv) {
		t.Error("会話は場面を使う")
	}
	if b.UsesScene(sentence.Topics[1], written) {
		t.Error("食べ物の解説・紹介文は媒体の例文を使う")
	}
	if !b.UsesScene(sentence.Topics[15], written) {
		t.Error("BL は常に場面を使う")
	}
}
