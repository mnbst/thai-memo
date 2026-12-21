package sentence

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"log"
	"maps"
	"math/rand"
	"strings"
	"sync"
	"time"

	"cloud.google.com/go/storage"

	"github.com/mnbst/thai-memo/functions/go/internal/lang"
	"github.com/mnbst/thai-memo/functions/go/internal/quizgen"
	"github.com/mnbst/thai-memo/functions/go/internal/thainlp"
)

// CorpusBank は静的コーパス（GCS）。全ティア共通の例文の出どころ。
//
// FreeBank と同じ「事前に作った文を key_word とテーマで引く」仕組みだが、
// 範囲が違う。FreeBank は free ユーザーぶんだけの穴埋めで、当たらなければ
// LLM 生成へ落ちるのが前提だった。こちらはランク 3464 までの全語を持ち、
// 通常の学習帯はまず当たる。当たらないのは帯がコーパスの外へ出たときで、
// そのときだけ LLM 生成へ落ちる。
//
// ファイルは言語ごと（corpus_sentences_ja.json / _en.json）。一文二訳なので
// タイ語本文は両方に同じものが入り、訳と語義だけが違う。
// scripts/export_corpus_bank.py が書き出す。
//
// これに加えて、運用中に LLM 生成された例文のうち judge を通ったものを
// 貯めたプール（corpus_pool_<lang>.json、dailyBatch が毎日書き出す）も
// 同じ索引へ重ねる。静的コーパスは語×テーマで1本しか持たないので、
// 同じ key_word が再選出された人に同じ文が出る。プールはその穴を
// 埋める在庫で、出どころが違うだけで扱いは静的コーパスと同じ。
type CorpusBank struct {
	// ProjectID は GCS バケット名 {ProjectID}-uvm-data に使う。
	ProjectID string
	// Rand は抽選に使う。nil なら共有の乱数源。テストで固定する。
	Rand *rand.Rand

	// CheckEvery は GCS の版（generation）を確かめる間隔。変わっていれば読み直す。
	// 0 なら1度読んだものを使い続ける（cmd・テスト）。
	CheckEvery time.Duration

	// source はテストで差し替える。nil なら GCS。
	source bankSource

	mu sync.Mutex
	// index は言語ごとの key_word → 例文。読み込んだあとは書き換えない
	// （リクエストをまたいで共有する。引いた文は localizeBanked がコピーする）。
	index map[lang.Lang]map[string][]Sentence
	// loaded は index を読んだときの版と、最後に版を確かめた時刻。
	loaded map[lang.Lang]bankState
	// loading は読み込み・版の確認の途中。言語ごとに1件だけ走らせる。
	loading map[lang.Lang]*bankLoad
}

// bankLoad は走っている読み込み1件。done が閉じたら index・err を読める。
type bankLoad struct {
	done  chan struct{}
	index map[string][]Sentence
	err   error
}

type bankState struct {
	generations []int64
	checkedAt   time.Time
}

// bankSource はバンクのファイルを読む。無いファイルは版 0・nil。
type bankSource interface {
	Generation(ctx context.Context, name string) (int64, error)
	Read(ctx context.Context, name string) ([]Sentence, int64, error)
}

// bankLoadTimeout は共有のバンクを読む時間の上限。読み込みは他のリクエストも待つので、
// 始めたリクエストが切れても続ける。
const bankLoadTimeout = 10 * time.Second

// Load は corpus_sentences_<lang>.json とプール（corpus_pool_<lang>.json）を
// 読んで key_word で索く形にする。
//
// 見つからなければ空を返し、それもキャッシュする（毎回 GCS を叩かない）。
// 空のときは呼び出し側が LLM 生成へ落ちるので、バンクを上げる前に
// デプロイしても止まらない。開けなかった（一時的な失敗）ときも空で返すが、
// 覚えずに次の呼び出しで読み直す。
//
// 読み込みは言語ごとに1件だけ走り、その間ロックは持たない。読み込み済みなら
// ほかの呼び出しは古い在庫をすぐ受け取り、初回だけ自分の ctx の間待つ。
func (b *CorpusBank) Load(ctx context.Context, l lang.Lang) (map[string][]Sentence, error) {
	b.mu.Lock()
	cached, ok := b.index[l]
	state := b.loaded[l]
	if ok && (b.CheckEvery <= 0 || time.Since(state.checkedAt) < b.CheckEvery) {
		b.mu.Unlock()
		return cached, nil
	}
	if running := b.loading[l]; running != nil {
		b.mu.Unlock()
		if ok {
			return cached, nil
		}
		select {
		case <-running.done:
			return running.index, running.err
		case <-ctx.Done():
			return nil, ctx.Err()
		}
	}
	load := &bankLoad{done: make(chan struct{}), err: errors.New("corpus bank: 読み込みが途中で止まった")}
	if b.loading == nil {
		b.loading = map[lang.Lang]*bankLoad{}
	}
	b.loading[l] = load
	b.mu.Unlock()

	var next *bankState
	defer func() {
		b.mu.Lock()
		if next != nil {
			if b.index == nil {
				b.index = map[lang.Lang]map[string][]Sentence{}
			}
			if b.loaded == nil {
				b.loaded = map[lang.Lang]bankState{}
			}
			b.index[l], b.loaded[l] = load.index, *next
		}
		delete(b.loading, l)
		b.mu.Unlock()
		close(load.done)
	}()

	ctx, cancel := context.WithTimeout(context.WithoutCancel(ctx), bankLoadTimeout)
	defer cancel()
	if !ok {
		load.index, next, load.err = b.read(ctx, l)
		return load.index, load.err
	}
	// 失敗しても次の間隔までは確かめ直さず、読み込み済みを使う。
	load.index, load.err = cached, nil
	next = &bankState{generations: state.generations, checkedAt: time.Now()}
	index, fresh, err := b.reread(ctx, l, state.generations)
	if err != nil {
		log.Printf("corpus bank: 更新の確認に失敗、読み込み済みを使う lang=%s: %v", l, err)
	} else if fresh != nil {
		load.index, next = index, fresh
	}
	return load.index, nil
}

// reread は版が変わっていれば読み直す。変わっていないか、読み切れなければ状態は nil。
func (b *CorpusBank) reread(
	ctx context.Context, l lang.Lang, generations []int64,
) (map[string][]Sentence, *bankState, error) {
	source, closeSource, err := b.open(ctx)
	if err != nil {
		return nil, nil, err
	}
	defer closeSource()
	changed, err := changed(ctx, source, bankObjects(l), generations)
	if err != nil || !changed {
		return nil, nil, err
	}
	return b.read(ctx, l)
}

// read はファイルを読んで索引を組む。開けないファイルがあれば状態は nil（覚えない）。
func (b *CorpusBank) read(
	ctx context.Context, l lang.Lang,
) (map[string][]Sentence, *bankState, error) {
	source, closeSource, err := b.open(ctx)
	if err != nil {
		return nil, nil, err
	}
	defer closeSource()
	index := map[string][]Sentence{}
	state := &bankState{checkedAt: time.Now()}
	complete := true
	for _, name := range bankObjects(l) {
		sentences, generation, err := source.Read(ctx, name)
		var open *openError
		if errors.As(err, &open) {
			log.Printf("corpus bank: %v", err)
			complete = false
			continue
		}
		if err != nil {
			return nil, nil, err
		}
		state.generations = append(state.generations, generation)
		if sentences == nil {
			// 静的コーパス・プールのどちらも、無ければ無いまま進む。
			// プールは運用が始まるまで存在しない。
			log.Printf("corpus bank: %s missing for lang=%s", name, l)
			continue
		}
		skipped := addToIndex(index, sentences)
		log.Printf("corpus bank loaded: object=%s lang=%s sentences=%d words=%d skipped_unblankable=%d",
			name, l, len(sentences), len(index), skipped)
	}
	if !complete {
		return index, nil, nil
	}
	return index, state, nil
}

// open は読み込み元を開く。GCS のクライアントは読み込みのたびに作って閉じる
// （多くても CheckEvery に1回）。
func (b *CorpusBank) open(ctx context.Context) (bankSource, func(), error) {
	if b.source != nil {
		return b.source, func() {}, nil
	}
	client, err := storage.NewClient(ctx)
	if err != nil {
		return nil, nil, fmt.Errorf("GCS クライアントの生成に失敗: %w", err)
	}
	return gcsBank{client.Bucket(b.ProjectID + "-uvm-data")}, func() { client.Close() }, nil
}

func bankObjects(l lang.Lang) []string { return []string{CorpusObject(l), PoolObject(l)} }

// changed は names のどれかの版が、読み込んだときと違うか。
func changed(ctx context.Context, source bankSource, names []string, generations []int64) (bool, error) {
	for i, name := range names {
		g, err := source.Generation(ctx, name)
		if err != nil {
			return false, err
		}
		if i >= len(generations) || g != generations[i] {
			return true, nil
		}
	}
	return false, nil
}

// openError はファイルを開けなかった（無いのではなく、権限・通信の失敗）。
type openError struct {
	name string
	err  error
}

func (e *openError) Error() string { return fmt.Sprintf("%s を開けない: %v", e.name, e.err) }
func (e *openError) Unwrap() error { return e.err }

// gcsBank は GCS のバケットから読む bankSource。
type gcsBank struct{ bucket *storage.BucketHandle }

func (g gcsBank) Generation(ctx context.Context, name string) (int64, error) {
	attrs, err := g.bucket.Object(name).Attrs(ctx)
	if errors.Is(err, storage.ErrObjectNotExist) {
		return 0, nil
	}
	if err != nil {
		return 0, err
	}
	return attrs.Generation, nil
}

func (g gcsBank) Read(ctx context.Context, name string) ([]Sentence, int64, error) {
	r, err := g.bucket.Object(name).NewReader(ctx)
	if errors.Is(err, storage.ErrObjectNotExist) {
		return nil, 0, nil
	}
	if err != nil {
		return nil, 0, &openError{name, err}
	}
	sentences, err := decodeSentences(r, name)
	return sentences, r.Attrs.Generation, err
}

// addToIndex は例文を key_word で索引に足し、確認クイズを作れずに外した件数を返す。
func addToIndex(index map[string][]Sentence, sentences []Sentence) (skipped int) {
	for _, s := range sentences {
		if !quizBlankable(s) {
			skipped++
			continue
		}
		index[s.KeyWord] = append(index[s.KeyWord], s)
	}
	return skipped
}

// quizBlankable は key_word が word_breakdown の語として本文にあるか
// （確認クイズを作れるか）を返す。key_word が複合語の一部にしか無い文
// （พูด に対して พูดคุย）を配ると、その文の確認クイズが必ず失敗する。
func quizBlankable(s Sentence) bool {
	words := make([]string, 0, len(s.WordBreakdown))
	for _, w := range s.WordBreakdown {
		words = append(words, w.Word)
	}
	return quizgen.CanBlankKeyWord(s.ThaiText, s.KeyWord, words)
}

// Pick は target_word の例文を1件返す。無ければ nil（LLM 生成へ落ちる）。
//
// topic を渡すとそのテーマの文を優先する。無いときの扱いは strictTopic で分ける。
//
//   - strictTopic（ユーザーがテーマを指定）: nil を返す。頼まれたテーマと
//     違う文を黙って出さない。指定率は 0.2%（GA4 30日・1,460件中3件）で
//     LLM へ落ちる増分は無視できる
//   - おまかせ: テーマを捨てて在庫から選ぶ。おまかせのテーマは embedding
//     上位5テーマからの抽選で、語×テーマの 67% は在庫を持たない。
//     ここで諦めると premium のヒット率が 75%→46% に落ちた（prod 2026-09-20〜24）
func (b *CorpusBank) Pick(
	ctx context.Context, targetWord string, l lang.Lang, topic string, strictTopic bool,
) (*Sentence, error) {
	index, err := b.Load(ctx, l)
	if err != nil {
		return nil, err
	}
	candidates := index[targetWord]
	if len(candidates) == 0 {
		return nil, nil
	}
	if topic != "" {
		var sameTopic []Sentence
		for _, s := range candidates {
			if t, _ := s.Context["topic"].(string); t == topic {
				sameTopic = append(sameTopic, s)
			}
		}
		if len(sameTopic) > 0 {
			candidates = sameTopic
		} else if strictTopic {
			// 指定されたテーマの在庫が無い。別テーマの文で埋めずに LLM へ渡す。
			return nil, nil
		}
	}

	picked := candidates[b.intn(len(candidates))]
	localizeBanked(&picked, l)
	return &picked, nil
}

// PickUnseen は target_word の未出（seen に無い）の文を1件返す。free はこちらで引く。
// preferred（ヒアリングの用途から広げたテーマ）に当たる未出の文から一様に選び、
// 無ければ別テーマの未出から選ぶ。全部既出か、語の文が無ければ nil
// （呼び出し側が LLM で作るか、毎日配信なら語を引き直す）。
//
// FreeBank.PickUnseen は並び順の先頭から出していたので、同じ語を引いた人の
// 1本目がみな同じ文になっていた。プールは語あたりの本数が多いので抽選にする。
// コーパスのテーマは言語によらず日本語ラベルなので、preferred をそのまま当てる。
func (b *CorpusBank) PickUnseen(
	ctx context.Context, targetWord string, l lang.Lang, seen map[string]bool,
	preferred map[string]bool,
) (*Sentence, string, error) {
	index, err := b.Load(ctx, l)
	if err != nil {
		return nil, "", err
	}
	var want, other []Sentence
	for _, s := range index[targetWord] {
		if seen[s.ThaiText] {
			continue
		}
		if t, _ := s.Context["topic"].(string); preferred[t] {
			want = append(want, s)
		} else {
			other = append(other, s)
		}
	}
	candidates := want
	if len(candidates) == 0 {
		candidates = other
	}
	if len(candidates) == 0 {
		return nil, "", nil
	}
	picked := candidates[b.intn(len(candidates))]
	topic, _ := picked.Context["topic"].(string)
	localizeBanked(&picked, l)
	return &picked, topic, nil
}

// FindText は word の在庫から本文が thaiText の文を返す。無ければ nil。
func (b *CorpusBank) FindText(
	ctx context.Context, word string, l lang.Lang, thaiText string,
) (*Sentence, error) {
	index, err := b.Load(ctx, l)
	if err != nil {
		return nil, err
	}
	for _, s := range index[word] {
		if strings.TrimSpace(s.ThaiText) == thaiText {
			localizeBanked(&s, l)
			return &s, nil
		}
	}
	return nil, nil
}

// localizeBanked はバンクから引いた文をコピーし、軸ラベルと品詞を訳文の言語に合わせる。
//
// バンクの文は言語によらず日本語のラベル（topic・style・grammatical_role）で
// 保存してある。品詞を差し替えないと en / ko のユーザーに「代名詞」と出る。
// バンクはプロセス内でキャッシュしているので、書き換える前に必ずコピーする
// （呼び出し側が generation_tier 等を足してもバンクを汚さない）。
func localizeBanked(s *Sentence, l lang.Lang) {
	words := make([]Word, len(s.WordBreakdown))
	for i, w := range s.WordBreakdown {
		w.GrammaticalRole = thainlp.LocalizePOS(w.GrammaticalRole, l)
		words[i] = w
	}
	s.WordBreakdown = words
	// 日本語は LocalizeContext が元の map をそのまま返すので、ここでコピーする。
	s.Context = maps.Clone(LocalizeContext(s.Context, l))
}

// CorpusObject / PoolObject / FreePoolObject は静的コーパスとプールの GCS オブジェクト名。
// dailyBatch の書き出し側と読み込み側で名前がずれないよう、ここで一元化する。
// プールはティアごとに分ける（premium は CorpusBank、free は FreeBank が重ねる）。
func CorpusObject(l lang.Lang) string   { return fmt.Sprintf("corpus_sentences_%s.json", l) }
func PoolObject(l lang.Lang) string     { return fmt.Sprintf("corpus_pool_%s.json", l) }
func FreePoolObject(l lang.Lang) string { return fmt.Sprintf("free_pool_%s.json", l) }

// PoolObjectFor はティア（generation_tier の値）のプールのオブジェクト名。
// free 以外は premium のプールにする。
func PoolObjectFor(tier string, l lang.Lang) string {
	if tier == GenerationTier(false) {
		return FreePoolObject(l)
	}
	return PoolObject(l)
}

// ReadSentences は GCS の JSON 配列を読む。オブジェクトが無ければ nil, nil。
// プールを読み書きする dailyBatch 側（sentence_pool.go）も同じ入口を使う。
func ReadSentences(
	ctx context.Context, bucket *storage.BucketHandle, name string,
) ([]Sentence, error) {
	r, err := bucket.Object(name).NewReader(ctx)
	if err != nil {
		// Python は blob.exists() で分岐する。開けない理由は問わない。
		return nil, nil
	}
	return decodeSentences(r, name)
}

// decodeSentences は r の JSON 配列を読んで閉じる。
func decodeSentences(r io.ReadCloser, name string) ([]Sentence, error) {
	data, err := io.ReadAll(r)
	r.Close()
	if err != nil {
		return nil, fmt.Errorf("%s の読み出しに失敗: %w", name, err)
	}
	var sentences []Sentence
	if err := json.Unmarshal(data, &sentences); err != nil {
		return nil, fmt.Errorf("%s の JSON 解析に失敗: %w", name, err)
	}
	if sentences == nil {
		sentences = []Sentence{}
	}
	return sentences, nil
}

func (b *CorpusBank) intn(n int) int {
	if b.Rand != nil {
		return b.Rand.Intn(n)
	}
	return rand.Intn(n)
}
