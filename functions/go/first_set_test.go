package function

import (
	"testing"
	"time"

	"github.com/mnbst/thai-memo/functions/go/internal/sentence"
)

func TestIsFirstSet(t *testing.T) {
	flag := map[string]any{firstSetParam: "true"}
	cases := []struct {
		name         string
		params, user map[string]any
		want         bool
	}{
		{"初めての生成", flag, map[string]any{"remaining_sentences": int64(2)}, true},
		{"旧アプリは目印を送らない", map[string]any{"count": 5}, map[string]any{}, false},
		{"生成したことがある（再インストール）", flag, map[string]any{"first_generated_at": time.Now()}, false},
		{"first_generated_at が無い古いユーザー", flag, map[string]any{"sentence_generated_count": int64(8)}, false},
		{"配信だけ受け取ったユーザー", flag, map[string]any{sentence.LastSetSizeField: int64(5)}, false},
		{"学習をリセットした人", flag, map[string]any{
			"first_generated_at": time.Now(), "sentence_generated_count": int64(0)}, false},
	}
	for _, c := range cases {
		if got := isFirstSet(c.params, c.user); got != c.want {
			t.Errorf("%s: = %v, want %v", c.name, got, c.want)
		}
	}
}

func TestNeedsFirstSetResend(t *testing.T) {
	flag := map[string]any{firstSetParam: "true"}
	user := func(generated, quizzes int64) map[string]any {
		return map[string]any{
			sentence.FirstSetSizeField: int64(1),
			"sentence_generated_count": generated,
			"quiz_generated_count":     quizzes,
		}
	}
	cases := []struct {
		name         string
		params, user map[string]any
		want         bool
	}{
		{"応答が届かなかった", flag, user(1, 0), true},
		{"旧アプリは目印を送らない", map[string]any{}, user(1, 0), false},
		{"まとめクイズまで進んだ", flag, user(1, 1), false},
		{"2セット目を作った", flag, user(3, 0), false},
		{"まだ作っていない", flag, map[string]any{}, false},
	}
	for _, c := range cases {
		if got := needsFirstSetResend(c.params, c.user); got != c.want {
			t.Errorf("%s: = %v, want %v", c.name, got, c.want)
		}
	}
}
