package wordorder

import "testing"

func TestEntriesAreUnique(t *testing.T) {
	seen := map[string]bool{}
	for _, e := range Entries {
		if e.Word == "" || e.Rule == "" {
			t.Errorf("語か指示が空: %+v", e)
		}
		if seen[e.Word] {
			t.Errorf("語が重複: %s", e.Word)
		}
		seen[e.Word] = true
	}
}

func TestRule(t *testing.T) {
	if Rule("ท่าทาง") == "" {
		t.Error("ท่าทาง の指示が無い")
	}
	if Rule("ไม่มี") != "" {
		t.Error("表に無い語で指示が返った")
	}
}
