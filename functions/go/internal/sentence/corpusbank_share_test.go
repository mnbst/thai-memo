package sentence

import (
	"context"
	"errors"
	"sync"
	"testing"
	"time"

	"github.com/mnbst/thai-memo/functions/go/internal/lang"
)

// fakeBank はプールだけを持つ bankSource。
type fakeBank struct {
	mu         sync.Mutex
	pool       []Sentence
	generation int64
	readErr    error
	genErr     error
	reads      int
	checks     int
	// entered・release があれば、版の確認とプールの読み込みを release まで止める。
	entered chan struct{}
	release chan struct{}
}

func (f *fakeBank) hold() {
	if f.release != nil {
		f.entered <- struct{}{}
		<-f.release
	}
}

func (f *fakeBank) Generation(ctx context.Context, name string) (int64, error) {
	if name == PoolObject(lang.JA) {
		f.hold()
	}
	f.mu.Lock()
	defer f.mu.Unlock()
	f.checks++
	if f.genErr != nil || name != PoolObject(lang.JA) {
		return 0, f.genErr
	}
	return f.generation, ctx.Err()
}

func (f *fakeBank) Read(ctx context.Context, name string) ([]Sentence, int64, error) {
	if name != PoolObject(lang.JA) {
		return nil, 0, nil
	}
	f.hold()
	f.mu.Lock()
	defer f.mu.Unlock()
	f.reads++
	if f.readErr != nil {
		return nil, 0, f.readErr
	}
	return f.pool, f.generation, ctx.Err()
}

func pickText(t *testing.T, b *CorpusBank) string {
	t.Helper()
	got, err := b.Pick(context.Background(), "ฉัน", lang.JA, "", false)
	if err != nil {
		t.Fatal(err)
	}
	if got == nil {
		return ""
	}
	return got.ThaiText
}

func fakePool(text string) []Sentence {
	return []Sentence{corpusSentence("ฉัน", "旅行", text)}
}

// expire は次の Load で版を確かめさせる。
func expire(b *CorpusBank) {
	s := b.loaded[lang.JA]
	s.checkedAt = time.Time{}
	b.loaded[lang.JA] = s
}

func TestCorpusBankReloadsOnlyWhenChanged(t *testing.T) {
	src := &fakeBank{pool: fakePool("ฉัน a"), generation: 1}
	b := &CorpusBank{CheckEvery: time.Hour, source: src}
	for range 3 {
		if got := pickText(t, b); got != "ฉัน a" {
			t.Fatalf("got %q", got)
		}
	}
	if src.reads != 1 || src.checks != 0 {
		t.Errorf("間隔の中: 読み %d・確認 %d, want 1・0", src.reads, src.checks)
	}
	expire(b)
	pickText(t, b)
	if src.reads != 1 || src.checks == 0 {
		t.Errorf("版が同じ: 読み %d・確認 %d, want 1・1以上", src.reads, src.checks)
	}
	src.pool, src.generation = fakePool("ฉัน b"), 2
	expire(b)
	if got := pickText(t, b); got != "ฉัน b" || src.reads != 2 {
		t.Errorf("版が変わった: %q 読み %d, want ฉัน b・2", got, src.reads)
	}
}

// 開けなかったプールは空で返すが覚えない。次の呼び出しで読み直す。
func TestCorpusBankDoesNotCacheOpenFailure(t *testing.T) {
	src := &fakeBank{pool: fakePool("ฉัน a"), generation: 1, readErr: &openError{"x", errors.New("503")}}
	b := &CorpusBank{CheckEvery: time.Hour, source: src}
	if got := pickText(t, b); got != "" {
		t.Fatalf("got %q, want 空", got)
	}
	src.readErr = nil
	if got := pickText(t, b); got != "ฉัน a" {
		t.Errorf("読み直していない: %q", got)
	}
}

// 読み込み済みなら、版の確認や読み直しに失敗しても古い在庫で返す。
func TestCorpusBankKeepsOldOnFailure(t *testing.T) {
	src := &fakeBank{pool: fakePool("ฉัน a"), generation: 1}
	b := &CorpusBank{CheckEvery: time.Hour, source: src}
	pickText(t, b)
	for name, breakIt := range map[string]func(){
		"版の確認": func() { src.genErr, src.readErr = errors.New("503"), nil },
		"読み直し": func() { src.genErr, src.readErr, src.generation = nil, errors.New("壊れた JSON"), 2 },
	} {
		breakIt()
		expire(b)
		if got := pickText(t, b); got != "ฉัน a" {
			t.Errorf("%s: got %q, want ฉัน a", name, got)
		}
	}
	// 失敗のあとに直れば新しい在庫になる。
	src.genErr, src.readErr, src.pool, src.generation = nil, nil, fakePool("ฉัน b"), 3
	expire(b)
	if got := pickText(t, b); got != "ฉัน b" {
		t.Errorf("直ったあと: got %q, want ฉัน b", got)
	}
}

// 始めたリクエストが切れていても読み切る。引いた文を書き換えても在庫は変わらない。
func TestCorpusBankSharedAcrossRequests(t *testing.T) {
	src := &fakeBank{pool: fakePool("ฉัน a"), generation: 1}
	b := &CorpusBank{CheckEvery: time.Nanosecond, source: src}
	canceled, cancel := context.WithCancel(context.Background())
	cancel()
	if got, err := b.Pick(canceled, "ฉัน", lang.JA, "", false); err != nil || got == nil {
		t.Fatalf("始めたリクエストが切れると読み切らない: %v %v", got, err)
	}
	var wg sync.WaitGroup
	for range 20 {
		wg.Add(1)
		go func() {
			defer wg.Done()
			got, err := b.Pick(context.Background(), "ฉัน", lang.JA, "", false)
			if err != nil || got == nil {
				t.Errorf("got %v err %v", got, err)
				return
			}
			got.Context["topic"] = "書き換え"
			got.WordBreakdown[0].Meaning = "書き換え"
		}()
	}
	wg.Wait()
	if src.reads != 1 {
		t.Errorf("読んだ回数 %d, want 1", src.reads)
	}
	got, _ := b.Pick(context.Background(), "ฉัน", lang.JA, "", false)
	if got.Context["topic"] != "旅行" || got.WordBreakdown[0].Meaning != "意味" {
		t.Errorf("在庫が書き換わった: %+v", got)
	}
}

// 初回の読み込みを待つ側は、自分の ctx が切れたら抜ける。
func TestCorpusBankWaiterLeavesOnCancel(t *testing.T) {
	src := &fakeBank{pool: fakePool("ฉัน a"), generation: 1, entered: make(chan struct{}), release: make(chan struct{})}
	b := &CorpusBank{CheckEvery: time.Hour, source: src}
	first := make(chan string)
	go func() {
		got, _ := b.Pick(context.Background(), "ฉัน", lang.JA, "", false)
		first <- got.ThaiText
	}()
	<-src.entered
	canceled, cancel := context.WithCancel(context.Background())
	cancel()
	if _, err := b.Load(canceled, lang.JA); !errors.Is(err, context.Canceled) {
		t.Errorf("err = %v, want canceled", err)
	}
	close(src.release)
	if got := <-first; got != "ฉัน a" {
		t.Errorf("読み込んだ側: %q", got)
	}
}

// 版の確認が遅くても、ほかの呼び出しは読み込み済みの在庫をすぐ受け取る。
func TestCorpusBankServesOldWhileChecking(t *testing.T) {
	src := &fakeBank{pool: fakePool("ฉัน a"), generation: 1}
	b := &CorpusBank{CheckEvery: time.Hour, source: src}
	pickText(t, b)
	expire(b)
	src.entered, src.release = make(chan struct{}), make(chan struct{})
	checked := make(chan struct{})
	go func() {
		defer close(checked)
		_, _ = b.Load(context.Background(), lang.JA)
	}()
	<-src.entered
	if got := pickText(t, b); got != "ฉัน a" {
		t.Errorf("got %q, want ฉัน a", got)
	}
	close(src.release)
	<-checked
}
