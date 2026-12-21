package themeshots

import (
	"context"
	"encoding/json"
	"errors"
	"reflect"
	"sync"
	"sync/atomic"
	"testing"
	"time"

	"github.com/mnbst/thai-memo/functions/go/internal/sentence"
)

// blobs は名前 → 中身。無い名前はエラー。
type blobs map[string][]byte

func (f blobs) Blob(_ context.Context, name string) ([]byte, error) {
	if b, ok := f[name]; ok {
		return b, nil
	}
	return nil, errors.New("not found")
}

// 表を引いた結果は、その場で計算した結果と同じ。
func TestMatchTableSameAsLive(t *testing.T) {
	food := sentence.Topics[1]
	id := firstShot(t, food, "値段を聞く")
	live := &Builder{Scenes: zScenes{"値段を聞く": 3.2, "売り切れ": 2.6, "shot:" + id: 3.8}}
	raw, err := json.Marshal(live.BuildMatchTable([]string{"x"}))
	if err != nil {
		t.Fatal(err)
	}
	tab := &Builder{Scenes: live.Scenes, Tables: blobs{MatchTableBlob: raw}}
	for _, tc := range []struct {
		topics []string
		z      float64
	}{
		{[]string{food}, sentence.SceneZPinned},
		{sentence.Topics, sentence.SceneZOmakase},
		{[]string{sentence.OshiTopic}, sentence.SceneZPinned},
	} {
		want := live.matchScenes("x", tc.topics, tc.z)
		if got := tab.matchScenes("x", tc.topics, tc.z); !reflect.DeepEqual(got, want) {
			t.Errorf("topics=%v z=%v: 表 %+v, その場 %+v", tc.topics, tc.z, got, want)
		}
	}
	if tab.own.idx == nil {
		t.Fatal("表を使っていない")
	}
	if !tab.HasScene("x", []string{food}, sentence.SceneZPinned) {
		t.Error("表から場面合致が引けない")
	}
}

// 版の合わない表・読めない表は使わず、その場で計算する。
func TestMatchTableFallback(t *testing.T) {
	scenes := zScenes{"値段を聞く": 3.2, "shot:" + firstShot(t, sentence.Topics[1], "値段を聞く"): 3.8}
	stale, _ := json.Marshal(&MatchTable{Version: "old", Rows: map[string]TableRow{}})
	for name, src := range map[string]BlobSource{
		"版が古い": blobs{MatchTableBlob: stale},
		"無い":   blobs{},
	} {
		b := &Builder{Scenes: scenes, Tables: src}
		if !b.HasScene("x", []string{sentence.Topics[1]}, sentence.SceneZPinned) {
			t.Errorf("%s: その場の計算に戻っていない", name)
		}
		if b.own.idx != nil {
			t.Errorf("%s: 使えない表を使った", name)
		}
	}
}

// countBlobs は読んだ回数を数える BlobSource。
type countBlobs struct {
	blobs
	n atomic.Int32
}

func (c *countBlobs) Blob(ctx context.Context, name string) ([]byte, error) {
	c.n.Add(1)
	if err := ctx.Err(); err != nil {
		return nil, err
	}
	return c.blobs.Blob(ctx, name)
}

// 共有した表は、Builder を作り直しても同時に引いても1回しか読まない。
// 始めたリクエストが切れていても読み切る。
func TestTableCacheShared(t *testing.T) {
	scenes := zScenes{"値段を聞く": 3.2, "shot:" + firstShot(t, sentence.Topics[1], "値段を聞く"): 3.8}
	raw, err := json.Marshal((&Builder{Scenes: scenes}).BuildMatchTable([]string{"x"}))
	if err != nil {
		t.Fatal(err)
	}
	src := &countBlobs{blobs: blobs{MatchTableBlob: raw}}
	shared := &TableCache{}
	canceled, cancel := context.WithCancel(context.Background())
	cancel()
	var wg sync.WaitGroup
	for range 20 {
		wg.Add(1)
		go func() {
			defer wg.Done()
			b := &Builder{Ctx: canceled, Scenes: scenes, Tables: src, Table: shared}
			if !b.HasScene("x", []string{sentence.Topics[1]}, sentence.SceneZPinned) {
				t.Error("表から場面合致が引けない")
			}
		}()
	}
	wg.Wait()
	if shared.idx == nil || src.n.Load() != 1 {
		t.Errorf("読んだ回数 %d, want 1（表 %v）", src.n.Load(), shared.idx != nil)
	}
}

// 読めなかった表は覚え込まず、間を置いて読み直す。間の中では読みに行かない。
func TestTableCacheRetry(t *testing.T) {
	raw, err := json.Marshal((&Builder{Scenes: zScenes{}}).BuildMatchTable([]string{"x"}))
	if err != nil {
		t.Fatal(err)
	}
	src := &countBlobs{blobs: blobs{}}
	c := &TableCache{}
	for range 3 {
		if c.get(context.Background(), src) != nil {
			t.Fatal("無い表を返した")
		}
	}
	if n := src.n.Load(); n != 1 {
		t.Errorf("待つ間に読んだ回数 %d, want 1", n)
	}
	src.blobs[MatchTableBlob] = raw
	c.retryAt = time.Time{}
	if c.get(context.Background(), src) == nil {
		t.Error("読み直していない")
	}
}

// 表の下限はどのテーマの閾値より低い（下回ると表から当たりが落ちる）。
func TestMinShotZBelowThresholds(t *testing.T) {
	for _, topic := range append(sentence.Topics, "") {
		for _, z := range []float64{sentence.SceneZPinned, sentence.SceneZOmakase} {
			if _, shotMin := sentence.SceneThresholds(topic, z); shotMin < minShotZ {
				t.Errorf("%s: ショット z の閾値 %v が表の下限 %v より低い", topic, shotMin, minShotZ)
			}
		}
	}
}
