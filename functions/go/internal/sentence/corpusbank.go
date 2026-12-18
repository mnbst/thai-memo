package sentence

import (
	"context"
	"encoding/json"
	"fmt"
	"io"
	"log"
	"math/rand"
	"strings"
	"sync"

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

	mu sync.Mutex
	// index は言語ごとの key_word → 例文。読み込み時に1度だけ組む。
	// 13,000 本を毎回なめるより、インスタンスの寿命で見て安い。
	index map[lang.Lang]map[string][]Sentence
}

// Load は corpus_sentences_<lang>.json とプール（corpus_pool_<lang>.json）を
// 読んで key_word で索く形にする。
//
// 見つからなければ空を返し、それもキャッシュする（毎回 GCS を叩かない）。
// 空のときは呼び出し側が LLM 生成へ落ちるので、バンクを上げる前に
// デプロイしても止まらない。
func (b *CorpusBank) Load(ctx context.Context, l lang.Lang) (map[string][]Sentence, error) {
	b.mu.Lock()
	defer b.mu.Unlock()
	if cached, ok := b.index[l]; ok {
		return cached, nil
	}

	index := map[string][]Sentence{}

	client, err := storage.NewClient(ctx)
	if err != nil {
		return nil, fmt.Errorf("GCS クライアントの生成に失敗: %w", err)
	}
	defer client.Close()
	bucket := client.Bucket(b.ProjectID + "-uvm-data")

	for _, name := range []string{CorpusObject(l), PoolObject(l)} {
		sentences, err := ReadSentences(ctx, bucket, name)
		if err != nil {
			return nil, err
		}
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

	if b.index == nil {
		b.index = map[lang.Lang]map[string][]Sentence{}
	}
	b.index[l] = index
	return index, nil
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
	s.Context = LocalizeContext(s.Context, l)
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
