package poolreview

import "testing"

func TestFixedText(t *testing.T) {
	fixed := map[string]any{"thai_text": "new"}
	for _, c := range []struct {
		data map[string]any
		want string
	}{
		{map[string]any{"status": StatusApproved, "sentence_fixed": fixed}, "new"},
		{map[string]any{"status": StatusApproved}, ""},
		{map[string]any{"status": StatusRejected, "sentence_fixed": fixed}, ""},
		{map[string]any{"status": StatusPending, "sentence_fixed": fixed}, ""},
	} {
		if got := fixedText(c.data); got != c.want {
			t.Errorf("%v: %q, want %q", c.data, got, c.want)
		}
	}
}
