//go:build sim

package uvm

import (
	"encoding/json"
	"os"
	"sort"
	"testing"
)

// estimateCompressed はテーマに合う語だけを並べた順位で EstimateVocab を回し、rank に戻す。
// 合わない語（出題しない語）を窓の母数に入れない案 A。
func (u *simUser) estimateCompressed(entries []RankedP) int {
	comp := func(r int) int { return sort.SearchInts(u.eligSorted, r) } // r より小さい合う語の数
	back := func(c int) int {
		if c <= 0 {
			return 0
		}
		if c-1 < len(u.eligSorted) {
			return u.eligSorted[c-1]
		}
		return simMaxRank
	}
	var ce []RankedP
	for _, e := range entries {
		if u.eligible[e.Rank] {
			ce = append(ce, RankedP{Rank: comp(e.Rank) + 1, P: e.P})
		}
	}
	return max(0, back(EstimateVocab(ce, comp(u.est+1), comp(u.floor+1))))
}

// TestThemeFilter はテーマ選択の回に合わない語を出さないときの語彙数の伸びを比べる。
// テーマに合う語は Gemini Decisions の採点（閾値 0.4）を THEME_ELIGIBLE（JSON: テーマ → rank の配列）から読む。
//
//	THEME_ELIGIBLE=theme_eligible.json go test -tags sim ./internal/uvm -run TestThemeFilter -v
func TestThemeFilter(t *testing.T) {
	path := os.Getenv("THEME_ELIGIBLE")
	if path == "" {
		t.Skip("THEME_ELIGIBLE が要る")
	}
	raw, err := os.ReadFile(path)
	if err != nil {
		t.Fatal(err)
	}
	var themes map[string][]int
	if err := json.Unmarshal(raw, &themes); err != nil {
		t.Fatal(err)
	}
	names := make([]string, 0, len(themes))
	for n := range themes {
		names = append(names, n)
	}
	sort.Strings(names)
	trials := 10
	type cond struct {
		label            string
		filter, compress bool
	}
	conds := []cond{{"絞らない（今）", false, false}, {"絞る", true, false}, {"絞る＋A", true, true}}
	for _, tested := range []bool{true, false} {
		for _, truth := range []int{350, 1000, 2000, 3000} {
			t.Logf("--- 受験=%v 真値=%d（d30 / d90 / 真値までの合う語のうち P>0.5 の割合）", tested, truth)
			for _, n := range names {
				ranks := themes[n]
				set := make(map[int]bool, len(ranks))
				for _, r := range ranks {
					set[r] = true
				}
				for _, c := range conds {
					if !c.filter && n != names[0] {
						continue // 絞らない場合はテーマで変わらないので1回だけ
					}
					var d30, d90 int
					var known, total int
					for s := range trials {
						r, u := runCellUser(s+1, truth, tested, true, 90, func(u *simUser) {
							if c.filter {
								u.eligible, u.eligSorted, u.compressEst = set, ranks, c.compress
							}
						})
						d30 += r[30]
						d90 += r[90]
						for rk := 1; rk <= truth; rk++ {
							if set[rk] {
								total++
								if w, ok := u.words[rk]; ok && w.p > 0.5 {
									known++
								}
							}
						}
					}
					label := n + " " + c.label
					if !c.filter {
						label = "（全テーマ共通）" + c.label
					}
					t.Logf("%-28s d30=%5d d90=%5d  覚えた合う語 %4.1f%%", label, d30/trials, d90/trials,
						100*float64(known)/float64(max(1, total)))
				}
			}
		}
	}
}
