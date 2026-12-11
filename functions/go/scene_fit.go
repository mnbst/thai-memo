package function

import (
	"context"
	"log"

	"github.com/mnbst/thai-memo/functions/go/internal/quality"
	"github.com/mnbst/thai-memo/functions/go/internal/secrets"
	"github.com/mnbst/thai-memo/functions/go/internal/sentence"
	"github.com/mnbst/thai-memo/functions/go/internal/themeshots"
)

// newDecisionsAsker は場面・BL の雰囲気回の作品・解説文の例文の採点に使う Gemini Decisions を組み立てる。
// SCENE_FIT_CHECK=0 か、キーが読めなければ nil を返し、どれも従来どおり一様に選ぶ。
func newDecisionsAsker(ctx context.Context) themeshots.Asker {
	if envOr("SCENE_FIT_CHECK", "1") == "0" {
		return nil
	}
	key, err := secrets.Get(ctx, "gemini-api-key")
	if err != nil {
		log.Printf("sceneFit: disabled (key unavailable): %v", err)
		return nil
	}
	return &quality.Gemini{APIKey: key, Label: "decisions-scene"}
}

// newSceneFitter は場面の候補の採点器。asker が nil なら nil（場面は従来どおり一様に選ぶ）。
func newSceneFitter(asker themeshots.Asker) sentence.SceneFitter {
	if asker == nil {
		return nil
	}
	return &themeshots.FitScorer{Asker: asker}
}
