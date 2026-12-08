package thainlp

import (
	"bufio"
	"compress/gzip"
	"encoding/json"
	"fmt"
	"math"
	"regexp"
	"slices"
	"sort"
	"strings"
	"sync"
)

// 語の組み立てと音素列の確定（tltk/th2ipa.py:wordparse:498）の移植。
//
// sylparse が作った音節列と候補音素表（PRONUN）を受け取り、
//   1. TDICT に載る音節連結を語の候補としてチャートに入れる
//   2. 相互情報量（compute_colloc "mi"）の合計が最大になる語分割を選ぶ
//   3. 各語について SelectPhones が ProbPhone 最大の音素列を選ぶ
//
// 重要: Python の compute_colloc は未知バイグラムに対して BiCount / Count /
// TotalWord を破壊的に加算する（th2ipa.py:893-897）。これが th2ipa の
// 非決定性の発生源で、golden は状態リセット下で生成している。
// したがってここでは加算をローカルに閉じ、共有状態を書き換えない。

// ---------------------------------------------------------------------------
// ProbPhone 用テーブル
// ---------------------------------------------------------------------------

type phoneStats struct {
	tdict map[string]bool

	phSTrigram  map[[4]string]float64
	frmSTrigram map[[3]string]float64
	phSBigram   map[[3]string]float64
	frmSBigram  map[[2]string]float64
	phSUnigram  map[[2]string]float64
	frmSUnigram map[string]float64
	absUnigram  map[[2]string]float64
	absFrmSUni  map[string]float64
}

var (
	phoneOnce sync.Once
	phoneData *phoneStats
	phoneErr  error
)

func loadPhoneStats() (*phoneStats, error) {
	phoneOnce.Do(func() { phoneData, phoneErr = doLoadPhoneStats() })
	return phoneData, phoneErr
}

// eachGzLine は gzip 圧縮された JSONL を1行ずつ渡す。
func eachGzLine(name string, fn func([]byte) error) error {
	f, err := dataFS.Open(name)
	if err != nil {
		return err
	}
	defer f.Close()
	gz, err := gzip.NewReader(f)
	if err != nil {
		return err
	}
	defer gz.Close()

	sc := bufio.NewScanner(gz)
	sc.Buffer(make([]byte, 0, 64*1024), 4*1024*1024)
	for sc.Scan() {
		if len(sc.Bytes()) == 0 {
			continue
		}
		if err := fn(sc.Bytes()); err != nil {
			return fmt.Errorf("%s: %w", name, err)
		}
	}
	return sc.Err()
}

// decodeRow は ["k1",...,"kN", value] を分解する。
func decodeRow(line []byte, arity int) ([]string, float64, error) {
	var raw []json.RawMessage
	if err := json.Unmarshal(line, &raw); err != nil {
		return nil, 0, err
	}
	if len(raw) != arity+1 {
		return nil, 0, fmt.Errorf("要素数 %d、想定 %d", len(raw), arity+1)
	}
	keys := make([]string, arity)
	for i := range arity {
		if err := json.Unmarshal(raw[i], &keys[i]); err != nil {
			return nil, 0, err
		}
	}
	var v float64
	if err := json.Unmarshal(raw[arity], &v); err != nil {
		return nil, 0, err
	}
	return keys, v, nil
}

func doLoadPhoneStats() (*phoneStats, error) {
	p := &phoneStats{
		tdict:       map[string]bool{},
		phSTrigram:  map[[4]string]float64{},
		frmSTrigram: map[[3]string]float64{},
		phSBigram:   map[[3]string]float64{},
		frmSBigram:  map[[2]string]float64{},
		phSUnigram:  map[[2]string]float64{},
		frmSUnigram: map[string]float64{},
		absUnigram:  map[[2]string]float64{},
		absFrmSUni:  map[string]float64{},
	}

	if err := eachGzLine("data/tdict.txt.gz", func(b []byte) error {
		p.tdict[string(b)] = true
		return nil
	}); err != nil {
		return nil, err
	}

	loaders := []struct {
		file  string
		arity int
		put   func([]string, float64)
	}{
		{"PhSTrigram", 4, func(k []string, v float64) { p.phSTrigram[[4]string{k[0], k[1], k[2], k[3]}] = v }},
		{"FrmSTrigram", 3, func(k []string, v float64) { p.frmSTrigram[[3]string{k[0], k[1], k[2]}] = v }},
		{"PhSBigram", 3, func(k []string, v float64) { p.phSBigram[[3]string{k[0], k[1], k[2]}] = v }},
		{"FrmSBigram", 2, func(k []string, v float64) { p.frmSBigram[[2]string{k[0], k[1]}] = v }},
		{"PhSUnigram", 2, func(k []string, v float64) { p.phSUnigram[[2]string{k[0], k[1]}] = v }},
		{"FrmSUnigram", 1, func(k []string, v float64) { p.frmSUnigram[k[0]] = v }},
		{"AbsUnigram", 2, func(k []string, v float64) { p.absUnigram[[2]string{k[0], k[1]}] = v }},
		{"AbsFrmSUnigram", 1, func(k []string, v float64) { p.absFrmSUni[k[0]] = v }},
	}
	for _, l := range loaders {
		if err := eachGzLine("data/"+l.file+".jsonl.gz", func(b []byte) error {
			k, v, err := decodeRow(b, l.arity)
			if err != nil {
				return err
			}
			l.put(k, v)
			return nil
		}); err != nil {
			return nil, err
		}
	}
	return p, nil
}

// ---------------------------------------------------------------------------
// ProbPhone (th2ipa.py:593)
// ---------------------------------------------------------------------------

var (
	reToneMarks   = regexp.MustCompile("[่้๊๋]")
	reThaiConso   = regexp.MustCompile("[ก-ฮ]")
	reDigitsAll   = regexp.MustCompile(`[0-9]`)
	reNonVowelSet = regexp.MustCompile(`[^aeio@OuxU]`)
)

// probPhone は ProbPhone:593。
//
// 加算順序は Python の式をそのまま保つ。順序を変えると丸めが変わり、
// 僅差の候補で argmax が反転しうる。
func probPhone(s *phoneStats, p, pw, w, nw string) float64 {
	var p3, p2, p1, p0 float64

	if c := s.phSTrigram[[4]string{pw, w, nw, p}]; c > 0 {
		p3 = (1. + math.Log(c)) / (1. + math.Log(s.frmSTrigram[[3]string{pw, w, nw}]))
	}
	if c := s.phSBigram[[3]string{pw, w, p}]; c > 0 {
		p2 = (1. + math.Log(c)) / (1. + math.Log(s.frmSBigram[[2]string{pw, w}])) * 0.25
	}
	if c := s.phSBigram[[3]string{w, nw, p}]; c > 0 {
		p2 = p2 + (1.+math.Log(c))/(1.+math.Log(s.frmSBigram[[2]string{w, nw}]))*0.75
	}
	if c := s.phSUnigram[[2]string{w, p}]; c > 0 {
		p1 = (1 + math.Log(c)) / (1. + math.Log(s.frmSUnigram[w]))
	}

	// 抽象化した形（声調記号を落とし子音を C に、音素の数字を落とし非母音を C に）
	absW := reToneMarks.ReplaceAllString(w, "")
	absW = reThaiConso.ReplaceAllString(absW, "C")
	absP := reDigitsAll.ReplaceAllString(p, "")
	absP = reNonVowelSet.ReplaceAllString(absP, "C")
	if c := s.absUnigram[[2]string{absW, absP}]; c > 0 {
		p0 = (1 + math.Log(c)) / (1. + math.Log(s.absFrmSUni[absW]))
	}

	return 0.8*p3 + 0.16*p2 + 0.03*p1 + 0.00001*p0 + 0.00000000001
}

// sylPhoneFix は selectPhones の統計選択を上書きする音節。
//
// tltk の統計は候補の並びからではなく学習コーパスの頻度から選ぶため、
// コーパスに現れない綴りでは正しい候補があっても負ける。แผล は
// 「先行母音 แ + 子音結合 ผล + 末子音なし」で、ล を末子音と読む候補
// （phxxn4 = phɛ̌ɛn）が結合の候補（phlxx4 = phlɛ̌ɛ）に勝ってしまう。
// 同型の綴り（เพล/แปล/แกล/เปล など）は正しく結合が残るので、規則ではなく
// この綴りだけのデータ欠落。vocab_words.json 78,773 語を走査して
// 該当したのは แผล のみ（2026-09-11）。
//
// 上書きは候補に含まれている音素列にだけ効く。候補に無い読みは作れないので、
// 誤った読みを新しく持ち込むことはない。
var sylPhoneFix = map[string]string{
	"แผล": "phlxx4", // phlɛ̌ɛ（傷）。誤: phxxn4
}

// sylPhoneRewrite は selectPhones が選んだ音素列を書き換える音節。
//
// tltk の音節辞書は ฆาต に khaat2'ka1 を与えており、末子音 ต をもう一度
// 頭子音として読むつなぎの音節が ก になっていた（ฆาตกร -> khâat-kà-kɔɔn）。
// 統計（PhS*gram）もこの誤った音素列で数えてあるため、辞書を直すと統計に
// 当たらず連結なしの khaat2 が選ばれてしまう。そこで選択は元の音素列のまま
// 行い、選ばれた後で正しい音素列に置き換える。
var sylPhoneRewrite = map[string]map[string]string{
	"ฆาต": {"khaat2'ka1": "khaat2'ta1"}, // khâat-tà（ฆาตกร 殺人者）
}

// reShortESyl は声調記号で ็ が省かれた เ-C + 鼻音の末子音（ง・น・ม）の音節。
// 綴りの決まりで ็ と声調記号は並べないため、เก่ง・เส้น・เจ๋ง・เน้น は短母音でも
// 長母音の เ- と同じ形になる。tltk の統計は語によって長母音の候補を選んでしまう
// （เส้น→sêen・เด่น→dèen・เจ๋ง→jěeng）。syllables_th.txt のこの形 50 語余りで、
// 長母音に読むのが正しいものは無かった（2026-12-08）。ก・ด・ท 等で終わる音節は
// เค้ก（khéek）のような長母音の外来語があるので対象にしない。
var reShortESyl = regexp.MustCompile(`^เ[ก-ฮ][รลว]?[่้๊๋][งนม]$`)

// reLongENasal は reShortESyl の音節に選ばれた長母音の音素列（ceeN4 等）。
var reLongENasal = regexp.MustCompile(`^([^e']+)ee([Nnm][0-4])$`)

var reQuote = regexp.MustCompile(`'`)

// selectPhones は SelectPhones:558。音節ごとに最尤の音素列を選ぶ。
func selectPhones(s *phoneStats, pronun map[string][]string, slst []string) string {
	padded := make([]string, 0, len(slst)+2)
	padded = append(padded, "|")
	padded = append(padded, slst...)
	padded = append(padded, "|")

	out := make([]string, 0, len(slst))
	for i := 1; i < len(padded)-1; i++ {
		cands := pronun[padded[i]]
		if len(cands) == 1 {
			out = append(out, cands[0])
			continue
		}
		if fix, ok := sylPhoneFix[padded[i]]; ok && slices.Contains(cands, fix) {
			out = append(out, fix)
			continue
		}
		outp := ""
		prmax := 0.
		for _, p := range cands {
			pr := probPhone(s, p, padded[i-1], padded[i], padded[i+1])
			if pr > prmax {
				prmax = pr
				outp = p
			} else if pr == prmax {
				// 同点なら、連結記号 ' を含みより長い候補を優先する
				if reQuote.MatchString(p) && len(p) > len(outp) {
					prmax = pr
					outp = p
				}
			}
		}
		out = append(out, outp)
	}
	for i, syl := range slst {
		if fix, ok := sylPhoneRewrite[syl][out[i]]; ok {
			out[i] = fix
		}
		if reShortESyl.MatchString(syl) {
			out[i] = reLongENasal.ReplaceAllString(out[i], "${1}e${2}")
		}
	}
	for i := 0; i < len(slst)-1; i++ {
		if lk, ok := samasLink(slst[i], out[i], pronun[slst[i]], slst[i+1:]); ok {
			out[i] = lk
		}
	}
	return strings.Join(out, sylSep)
}

// samasLink は合成語（สมาส）の前要素の末尾に書かれた ิ/ุ を連結母音として読む
// （ภูมิศาสตร์ phuum-sàat -> phuu-mí-sàat）。TLTK は ชาติ・วัติ など一部の音節に
// だけ連結形の候補を持ち、統計で選ぶ。ภูมิ には候補が無く、学習コーパスでも
// 全て phuum と数えてあるため、統計では直せない。
//
// 連結形の候補を持たない「子音＋長母音（า ู ี）＋子音＋ิ/ุ」の音節で、同じ語の
// 続く2音節がサンスクリット系の綴り（ศ ษ ภ ธ ฤ รร）を含むときだけ連結形にする。
// ั の音節（บัญญัติศัพท์ ban-yàt-sàp）と、遠くの印（ภูติผีปีศาจ）は外す。
// ภูมิใจ・ภูมิคุ้มกัน・ภูมิปัญญา・ภูมิลำเนา・ภูมิฐาน のようなタイ語式の
// 合成は印の文字が無いので phuum のまま残る。ภูมิพล・ภูมิบาล 等は印が無く
// 取りこぼす（2026-11-29、辞書の ภูมิ〜 43語で確認）。
//
// 連結の音節は末子音の文字＋母音を1音節として読んだ音素。末子音が鳴音
// （m n N w j）なら前の音節からは落とし（พู-มิ）、閉鎖音なら残す（ชาด-ติ）。
func samasLink(syl, phone string, cands, rest []string) (string, bool) {
	if len(rest) > 2 {
		rest = rest[:2]
	}
	if !reSamasSyl.MatchString(syl) || !reSamasMark.MatchString(strings.Join(rest, "")) {
		return "", false
	}
	for _, c := range cands {
		if strings.Contains(c, "'") {
			return "", false
		}
	}
	m := reSamasPhone.FindStringSubmatch(phone)
	if m == nil {
		return "", false
	}
	r := []rune(syl)
	link, err := sylParse(string(r[len(r)-2:]))
	if err != nil || link.Failed || len(link.Syllables) != 1 {
		return "", false
	}
	lp := link.Pronun[link.Syllables[0]]
	if len(lp) == 0 {
		return "", false
	}
	head := phone
	if strings.ContainsAny(m[2], "mnNwj") {
		head = m[1] + m[3]
	}
	return head + "'" + lp[0], true
}

var (
	reSamasSyl   = regexp.MustCompile(`^[ก-ฮ]{1,2}[าูี][ก-ฮ][ิุ]$`)
	reSamasMark  = regexp.MustCompile(`[ศษภธฤ]|รร`)
	reSamasPhone = regexp.MustCompile(`^(.*[aeiouxOU@])([^aeiouxOU@0-9]+)([0-4])$`)
)

// ---------------------------------------------------------------------------
// compute_colloc (th2ipa.py:883) — 相互情報量
// ---------------------------------------------------------------------------

// collocState は compute_colloc の加算スムージングを1回の wordparse 呼び出しの
// 中だけで累積させるための重ね書き。
//
// Python の compute_colloc は未知バイグラムに対して BiCount / Count / TotalWord
// を破壊的に加算する（th2ipa.py:893-897）。この加算は**同じ wordparse の中で
// 後続の MI 計算に影響する**。例: ส.ว.ท. では ส.ว. の MI を求めた副作用で
// Count["ว."] が増え、続く ว.ท. の MI が変わる。その結果どちらの語区切りが
// 勝つかが決まる。
//
// 一方、この加算がプロセス全体に残ることが th2ipa の非決定性の原因だった。
// そこで呼び出しごとに使い捨てる重ね書きに閉じ込める。呼び出し内の挙動は
// Python と同一で、呼び出しをまたぐ汚染だけが消える（golden も状態リセット下で
// 生成しているので、これが一致する形）。
type collocState struct {
	base  *Stats
	bi    map[biKey]int
	cnt   map[string]int
	total int
}

func newCollocState(st *Stats) *collocState {
	return &collocState{base: st, bi: map[biKey]int{}, cnt: map[string]int{}, total: st.TotalWord}
}

func (c *collocState) biCount(k biKey) int {
	if v, ok := c.bi[k]; ok {
		return v
	}
	return c.base.BiCount[k]
}

func (c *collocState) count(w string) int {
	if v, ok := c.cnt[w]; ok {
		return v
	}
	return c.base.Count[w]
}

// mi は compute_colloc(stat="mi")。
func (c *collocState) mi(w1, w2 string) float64 {
	k := biKey{w1, w2}
	bi := c.biCount(k)
	c1 := c.count(w1)
	c2 := c.count(w2)

	if bi < 1 || c1 < 1 || c2 < 1 {
		c.bi[k] = bi + 1
		c.cnt[w1] = c1 + 1
		// w1 と w2 が同じ語なら Python も同じキーを2回増やす
		c.cnt[w2] = c.count(w2) + 1
		c.total += 2
		bi = c.biCount(k)
		c1 = c.count(w1)
		c2 = c.count(w2)
	}
	mi := float64(bi) * float64(c.total) / (float64(c1) * float64(c2))
	return math.Abs(math.Log2(mi))
}

// ---------------------------------------------------------------------------
// wordparse 本体
// ---------------------------------------------------------------------------

var (
	reMaiyamokFind = regexp.MustCompile(`(<tr/>|\|)([?a-zENOU0-9~'@^]+?)[|~]ๆ`)
)

// WordParse は th2ipa.py:wordparse:498。"タイ文字<tr/>音素列" を返す。
//
// Python は wordparse(sylparse(x)) と文字列を渡す。sylparse が失敗して
// "<Fail>...</Fail>" を返した場合もそのまま次段へ流れ、その文字列全体が
// 1音節として扱われる。PRONUN に候補が無いので音素列は空になり、
// 結果は "<Fail>...</Fail><tr/>" になる。その挙動に合わせる。
func WordParse(text string) (string, error) {
	r, err := sylParse(text)
	if err != nil {
		return "", err
	}
	syls := r.Syllables
	if r.Failed {
		syls = []string{"<Fail>" + r.Input + "</Fail>"}
	}
	return wordParse(syls, r.Pronun)
}

func wordParse(sylLst []string, pronun map[string][]string) (string, error) {
	ps, err := loadPhoneStats()
	if err != nil {
		return "", err
	}
	d, err := Load()
	if err != nil {
		return "", err
	}
	cs := newCollocState(d.Stats)

	end := len(sylLst)

	chart := map[int]map[int][]string{}
	collocSt := map[[2]int]float64{}
	getC := func(i int) map[int][]string {
		if chart[i] == nil {
			chart[i] = map[int][]string{}
		}
		return chart[i]
	}

	for i := range end {
		getC(i)[i+1] = []string{sylLst[i]}
	}
	for i := range end {
		for j := i; j <= end; j++ {
			wrd := strings.Join(sylLst[i:j], "")
			if !ps.tdict[wrd] {
				continue
			}
			getC(i)[j] = []string{strings.Join(sylLst[i:j], sylSep)}
			if j > i+1 {
				stv := 0.0
				for ii := i; ii < j-1; ii++ {
					stv += cs.mi(sylLst[ii], sylLst[ii+1])
				}
				collocSt[[2]int{i, j}] = stv
			} else {
				collocSt[[2]int{i, j}] = 0.0
			}
		}
	}

	// chart_parse (th2ipa.py:989)
	for j := range end {
		chartx := deepCopyChart(chart)
		if s1, ok := getC(0)[j]; ok {
			// Python は dict を挿入順に走査する。chart[i] のキーは
			//   chart[i][i+1] を先に入れ、その後 TDICT ヒットを j 昇順で入れる
			// ので、結果として**昇順**になる。Go の map 反復順はランダムなので
			// 明示的に昇順へ並べないと、同点時にどちらが残るかが変わる。
			ks := make([]int, 0, len(getC(j)))
			for k := range getC(j) {
				ks = append(ks, k)
			}
			sort.Ints(ks)
			for _, k := range ks {
				s2 := getC(j)[k]
				merged := append(append([]string{}, s1...), s2...)
				sum := collocSt[[2]int{0, j}] + collocSt[[2]int{j, k}]
				if _, exists := getC(0)[k]; !exists {
					if chartx[0] == nil {
						chartx[0] = map[int][]string{}
					}
					chartx[0][k] = merged
					collocSt[[2]int{0, k}] = sum
				} else if sum > collocSt[[2]int{0, k}] {
					if chartx[0] == nil {
						chartx[0] = map[int][]string{}
					}
					chartx[0][k] = merged
					collocSt[[2]int{0, k}] = sum
				}
			}
		}
		chart = chartx
	}

	words, ok := getC(0)[end]
	if !ok {
		return "<Fail>" + strings.Join(sylLst, sylSep) + "</Fail>", nil
	}

	outp := make([]string, 0, len(words))
	for _, wx := range words {
		outp = append(outp, selectPhones(ps, pronun, strings.Split(wx, sylSep)))
	}
	words, outp = mergeStrayFinals(words, outp)
	words, outp = splitYamokCompounds(words, outp)

	outx := strings.Join(words, wordSep)
	outx = strings.ReplaceAll(outx, "~ๆ", "|ๆ")
	outx += "<tr/>"
	outx += strings.Join(outp, wordSep)

	// ๆ の直前語を複製する
	outx = reMaiyamokFind.ReplaceAllString(outx, "$1$2"+wordSep+"$2")
	return outx, nil
}

// splitYamokCompounds は ๆ の直前の語が「名詞＋形容詞」の複合語（ใจเย็น・น้ำเย็น）なら、
// 形容詞の音節を別の語に切り出す。ๆ は直前の語を丸ごと複製するので、切らないと
// ใจเย็นๆ が jai-yen-jai-yen になる（正しくは jai-yen-yen）。
//
// 1語の名詞・形容詞（ธรรมดา・ปกติ・ธรรมชาติ・อะไร・เรียบร้อย）は丸ごと繰り返すのが正しく、
// 後ろの音節が形容詞でない・前が名詞でないので切られない。
// words と phones は同じ長さで、phones の各要素は音節を sylSep でつないだもの。
func splitYamokCompounds(words, phones []string) ([]string, []string) {
	if !strings.Contains(strings.Join(words, ""), "ๆ") {
		return words, phones
	}
	var ow, op []string
	for i, w := range words {
		syls := strings.Split(w, sylSep)
		ph := strings.Split(phones[i], sylSep)
		base, bph := syls, ph
		trail := ""
		switch {
		case len(syls) > 1 && syls[len(syls)-1] == "ๆ":
			base, bph, trail = syls[:len(syls)-1], ph[:len(ph)-1], sylSep+"ๆ"
		case i+1 < len(words) && strings.HasPrefix(words[i+1], "ๆ"):
		default:
			ow, op = append(ow, w), append(op, phones[i])
			continue
		}
		if len(base) < 2 || len(ph) != len(syls) || !isNounAdjCompound(base) {
			ow, op = append(ow, w), append(op, phones[i])
			continue
		}
		n := len(base) - 1
		ow = append(ow, strings.Join(base[:n], sylSep), base[n]+trail)
		op = append(op, strings.Join(bph[:n], sylSep), bph[n]+strings.Replace(trail, "ๆ", ph[len(ph)-1], 1))
	}
	return ow, op
}

// isNounAdjCompound は音節列が「名詞（代名詞）＋形容詞1音節」に分かれるかを返す。
func isNounAdjCompound(syls []string) bool {
	head := strings.Join(syls[:len(syls)-1], "")
	last := syls[len(syls)-1]
	hp, err := POSJapanese(head)
	if err != nil || (hp != "名詞" && hp != "代名詞") {
		return false
	}
	lp, err := POSJapanese(last)
	return err == nil && lp == "形容詞"
}

// reStrayFinal は子音字1つ（後ろに ์ で黙字にした子音が続いてもよい）だけの音節。
// 辞書に無い外来語（ทิป・ลีค・แคช・สคริปต์）を区切ると、語末の子音が独立した
// 音節になり、子音字の名前と同じ「子音＋ɔɔ」で読まれる（ทิป→thí-pɔɔ）。
// อ は母音字にもなる（ฮอล์・มอร์）ので含めない。
var reStrayFinal = regexp.MustCompile(`^([ก-ฬฮ])(?:[ก-ฬฮ]+์)?$`)

// reOpenPhone は末子音の無い1音節の音素列（声調番号の直前が母音）。
var reOpenPhone = regexp.MustCompile(`^([^'~|]*[aeiouUxO@])([0-4])$`)

// strayFinalCode は末子音として読んだときの音素（tltk の表記）。
var strayFinalCode = func() map[rune]string {
	m := map[rune]string{}
	for code, cs := range map[string]string{
		"k": "กขฃคฅฆ", "N": "ง", "t": "จฉชซฌฎฏฐฑฒดตถทธศษส",
		"n": "ญณนรลฬ", "p": "บปผฝพฟภ", "m": "ม", "j": "ย", "w": "ว",
	} {
		for _, r := range cs {
			m[r] = code
		}
	}
	return m
}()

// mergeStrayFinals は reStrayFinal の音節を前の開音節の末子音にまとめる
// （ทิ+ป→thíp・ลี+ค→líik・ทรอ+ย→thrɔɔi）。前の音節が語をまたいでいてもまとめる
// （分かち書きが ชิ|ค と切ることがある）。p・t・k で終わる音節は、外来語の実際の
// 発音に合わせて高声にする（ลีค líik・โฮป hóop）。前の音節に ่ ้ があればその声調を残す。
// 鼻音・半母音で終わる音節は前の音節の声調のまま。
func mergeStrayFinals(words, phones []string) ([]string, []string) {
	type syl struct {
		th, ph string
		word   int
	}
	var all []syl
	for i := range words {
		ts, ps := strings.Split(words[i], sylSep), strings.Split(phones[i], sylSep)
		if len(ts) != len(ps) {
			return words, phones
		}
		for j := range ts {
			all = append(all, syl{ts[j], ps[j], i})
		}
	}
	merged := false
	for k := 1; k < len(all); k++ {
		m := reStrayFinal.FindStringSubmatch(all[k].th)
		// 語の途中の子音1字（บริษัท の บ = bɔɔ）は本当に音節なので、語の最後に限る
		last := k == len(all)-1 || all[k+1].word != all[k].word
		if m == nil || !last || !strings.HasSuffix(all[k].ph, "OO0") {
			continue
		}
		prev := &all[k-1]
		pm := reOpenPhone.FindStringSubmatch(prev.ph)
		// เ-ย は母音（เลย ləəi）なので、เ の音節に ย をつけない
		if pm == nil || strings.ContainsAny(prev.th, "ะำ") || m[1] == "ย" && strings.HasPrefix(prev.th, "เ") {
			continue
		}
		code := strayFinalCode[[]rune(m[1])[0]]
		tone := pm[2]
		if strings.ContainsAny(code, "ptk") && !strings.ContainsAny(prev.th, "่้") {
			tone = "3"
		}
		prev.th += all[k].th
		prev.ph = pm[1] + code + tone
		all = append(all[:k], all[k+1:]...)
		k--
		merged = true
	}
	if !merged {
		return words, phones
	}
	var ws, ps []string
	for k, x := range all {
		if k == 0 || x.word != all[k-1].word {
			ws, ps = append(ws, x.th), append(ps, x.ph)
			continue
		}
		ws[len(ws)-1] += sylSep + x.th
		ps[len(ps)-1] += sylSep + x.ph
	}
	return ws, ps
}
