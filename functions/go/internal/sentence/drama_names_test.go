package sentence

import (
	"strings"
	"testing"

	"github.com/mnbst/thai-memo/functions/go/internal/lang"
)

// TestDramaNamesLineLang は登場人物の名前を訳の言語の表記で渡すことを確かめる。
// ko に英字を渡すと Cake を 케이크（ケーキ）と訳すので、ハングルを渡す。
func TestDramaNamesLineLang(t *testing.T) {
	names := []DramaName{{Thai: "เค้ก", Ja: "ケーク", En: "Cake", Ko: "켁"}, {Thai: "ภพ", Ja: "ポップ", En: "Phop"}}
	cases := map[lang.Lang][]string{
		lang.JA: {"（タイ文字：日本語）", "เค้ก：ケーク"},
		lang.EN: {"（タイ文字：英語）", "เค้ก：Cake"},
		lang.KO: {"（タイ文字：韓国語）", "เค้ก：켁", "ภพ：Phop"},
	}
	for l, wants := range cases {
		got := dramaNamesLine(names, l)
		for _, w := range wants {
			if !strings.Contains(got, w) {
				t.Errorf("%s: %q が無い: %s", l, w, got)
			}
		}
	}
}
