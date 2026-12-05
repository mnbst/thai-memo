package wordnuance

import "testing"

// 全語が働きと判定の問いの両方を持つ。場面採点は SceneFit の語だけ。
func TestEntries(t *testing.T) {
	for _, e := range Entries {
		if e.Nuance == "" || e.Usage == nil {
			t.Errorf("%s: 働きか判定の問いが無い", e.Word)
		}
		if got := SceneNuance(e.Word); (got != "") != e.SceneFit {
			t.Errorf("%s: SceneNuance=%q SceneFit=%v", e.Word, got, e.SceneFit)
		}
	}
}
