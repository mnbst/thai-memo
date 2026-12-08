package llm

import (
	"context"
	"fmt"
	"log"
	"sync"
)

// DecisionsTally は1回の応答（生成リクエスト・1ユーザーへの配信）の中で呼んだ
// Gemini Decisions の使用量を足し合わせる。呼ぶたびにログを出さず、応答の終わりに1行だけ出す。
type DecisionsTally struct {
	mu    sync.Mutex
	model string
	calls int
	input int
	total int
}

type decisionsTallyKey struct{}

// WithDecisionsTally は ctx に集計先を付ける。
func WithDecisionsTally(ctx context.Context) (context.Context, *DecisionsTally) {
	t := &DecisionsTally{}
	return context.WithValue(ctx, decisionsTallyKey{}, t), t
}

// AddDecisions は ctx に集計先があれば使用量を足して true を返す。無ければ false
// （呼び側がそのつどログを出す。cmd/ のツール等）。
func AddDecisions(ctx context.Context, model string, input, total int) bool {
	t, ok := ctx.Value(decisionsTallyKey{}).(*DecisionsTally)
	if !ok || t == nil {
		return false
	}
	t.mu.Lock()
	defer t.mu.Unlock()
	t.model = model
	t.calls++
	t.input += input
	t.total += total
	return true
}

// Log は足し合わせた使用量を例文生成と同じ形で1行出す（tier は decisions）。呼んでいなければ出さない。
func (t *DecisionsTally) Log() {
	t.mu.Lock()
	defer t.mu.Unlock()
	if t.calls == 0 {
		return
	}
	log.Print(GeminiUsageLog(GeminiUsage{
		PromptTokenCount: t.input,
		TotalTokenCount:  t.total,
	}, "decisions", t.model) + fmt.Sprintf(", calls=%d", t.calls))
}
