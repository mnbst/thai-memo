package wordnuance

import "testing"

// 全語が働きを持つ。場面採点は SceneFit の語だけ。
func TestEntries(t *testing.T) {
	for _, e := range Entries {
		if e.Nuance == "" {
			t.Errorf("%s: 働きが無い", e.Word)
		}
		if got := SceneNuance(e.Word); (got != "") != e.SceneFit {
			t.Errorf("%s: SceneNuance=%q SceneFit=%v", e.Word, got, e.SceneFit)
		}
		if e.NoScene && e.SceneFit {
			t.Errorf("%s: 場面を使わない語に SceneFit が付いている", e.Word)
		}
	}
}
