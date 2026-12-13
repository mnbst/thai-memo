package sentence

import (
	"strings"
	"testing"
)

func TestBuildKeyWordOrder(t *testing.T) {
	got := BuildKeyWordOrder([]string{"กิน", "ท่าทาง"})
	if !strings.HasPrefix(got, "【ターゲット語の語順】\n") || !strings.Contains(got, "ท่าทาง＋主語＋ดู") {
		t.Errorf("語順のブロックが無い: %q", got)
	}
	if BuildKeyWordOrder([]string{"กิน"}) != "" {
		t.Error("語順の指示が無い語でブロックが付いた")
	}
}
