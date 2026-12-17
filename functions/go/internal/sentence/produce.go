package sentence

import (
	"context"
	"errors"
	"fmt"
	"github.com/mnbst/thai-memo/functions/go/internal/themefit"
	"log"
	"math/rand"
	"sync"

	"cloud.google.com/go/firestore"

	"github.com/mnbst/thai-memo/functions/go/internal/lang"
	"github.com/mnbst/thai-memo/functions/go/internal/uvm"
)

// GenerationTier は保存・レスポンスに載せるティア表記。
func GenerationTier(usePremiumSpec bool) string {
	if usePremiumSpec {
		return "premium"
	}
	return "free"
}

// sceneScorer は選定で後回しにした場面の採点を、LLM で作る語にだけ行える選定（TargetWordSelector）。
type sceneScorer interface {
	ScoreScenes(ctx context.Context, tws []TargetWord)
}

// WordSelector はターゲット語を選ぶ。実装は TargetWordSelector。
type WordSelector interface {
	SelectTargetWords(
		ctx context.Context, db *firestore.Client, freqRank uvm.FreqRank,
		uid string, params map[string]any,
		maxVocab *int, count int, isPremium bool, estimatedVocab *int,
		testedVocab int,
	) ([]TargetWord, error)
}

// CachedSentences は事前生成した例文の出どころ。
// 実装は FreeBank（free 例文バンク）と CorpusBank（premium の静的コーパス）。
//
// strictTopic はユーザーがテーマを指定したとき true。そのテーマの在庫が
// 無ければ別テーマの文で埋めずに nil を返してよい（LLM がそのテーマで作る）。
type CachedSentences interface {
	Pick(
		ctx context.Context, targetWord string, l lang.Lang, topic string, strictTopic bool,
	) (*Sentence, error)
}

// unseenSentences は語に紐づく文を未出のものから返すバンク（CorpusBank・FreeBank）。
// free はこちらで引く。preferred のテーマを先に出すが、在庫は絞らない。
type unseenSentences interface {
	PickUnseen(
		ctx context.Context, targetWord string, l lang.Lang, seen map[string]bool,
		preferred map[string]bool,
	) (*Sentence, string, error)
}

// SentenceGenerator は LLM 生成。実装は Service。
type SentenceGenerator interface {
	GenerateSentence(
		ctx context.Context, params map[string]any, isPremium bool,
		targetWords []string, estimatedVocab int, l lang.Lang,
	) (*Sentence, error)
}

// CheckInput は判定1回ぶんの入力。UID・Topic・Tier は記録用。
type CheckInput struct {
	UID      string
	Sentence *Sentence
	KeyWord  string
	Topic    string
	Tier     string
	Lang     lang.Lang
}

// CheckResult は判定1回ぶんの結果。Notes が空なら合格。
type CheckResult struct {
	// Notes は引っかかった観点の指摘。
	Notes []string
	// Reason は閾値を超えた観点と確率（例: "共起 0.62"）。
	Reason string
	// Scores は全観点の確率。
	Scores map[string]float64
	Model  string
}

// Passed は合格かどうか。
func (r CheckResult) Passed() bool { return len(r.Notes) == 0 }

// Checker は LLM 生成直後の品質判定。実装は quality.Judge の包み（qualityChecker）。
type Checker interface {
	// Check は判定に失敗したら err を返す。呼び出し側は生成を止めない。
	Check(ctx context.Context, in CheckInput) (CheckResult, error)
}

// Quality は保存する文の最終的な判定結果（例文 doc の quality フィールド）。
// nil は「判定していない／判定に失敗した」で、プールには入れない。
type Quality struct {
	Passed bool
	Reason string
	Scores map[string]float64
	Model  string
}

func qualityFrom(r CheckResult) *Quality {
	return &Quality{Passed: r.Passed(), Reason: r.Reason, Scores: r.Scores, Model: r.Model}
}

// Producer は単語選定からキャッシュ／LLM 生成までをまとめた生成コア。
//
// 通常生成（generateThaiSentence）と毎日配信（deliverDailySentence）の共通経路。
type Producer struct {
	Selector WordSelector
	// Bank は Corpus が無いときだけ引く在庫（テスト用。本番は Corpus のみ）。
	Bank CachedSentences
	// Corpus は静的コーパス＋プール（GCS）。free・premium とも引く。
	// 当たらない語＝コーパスのランク上限より先へ進んだ人は LLM 生成へ落ちる。
	Corpus CachedSentences
	// History は既出例文の取得。nil なら既出を見ない（同じ文が再び出うる）。
	History History
	// Fixes は確認で直した文の記録。出し直しで直した後の文を出すのに使う。nil なら見ない。
	Fixes   FixedTexts
	Service SentenceGenerator
	// Checker は LLM 生成直後の判定。nil、または ProduceRequest.QualityCheck が
	// 偽なら判定しない。バンク・コーパス由来の文は判定済みなので見ない。
	Checker Checker
}

// ProduceRequest は Produce の条件。
type ProduceRequest struct {
	UID    string
	Params map[string]any
	// UsePremiumSpec が真なら premium 相当の生成（テーマ採用・語彙上限なし）。
	UsePremiumSpec bool
	EstimatedVocab int
	// TestedVocab は語彙テストの測定値（原点）。key_word 帯の下端はここより
	// 下へ行かない。未受験は 0。
	TestedVocab int
	// CacheOnly が真なら LLM を呼ばない（配信の free 経路）。
	CacheOnly bool
	// SelectRetry は CacheOnly でキャッシュミスしたときの引き直し回数。
	SelectRetry int
	Lang        lang.Lang
	// QualityCheck が真なら LLM 生成した文を Checker に1回だけかけ、不合格の文は
	// 作り直さずセットから外す（ErrQualityRejected）。この判定が表示とプールの
	// 共通の基準で、Jev は1文につきここでしか呼ばない。セットが n 本に満たなく
	// なるのは許容する。
	// 判定そのものに失敗したときは元の文で続ける（Quality=nil、プールに入らない）。
	QualityCheck bool
	// PreferredTopics は free バンクで先に出すテーマ（日本語ラベル）。free は
	// テーマ指定を受けないので、ヒアリングの用途から決める（InterviewGoalTopicSet）。
	PreferredTopics map[string]bool
	// UnseenOnly が真なら例文は帯の未出語だけで作り、最低本数（MinSetSize）に
	// 足りないぶんを既出例文で埋める（UsesUnseenOnly）。
	UnseenOnly bool
	// excludeWords はこの呼び出しで選ばない key_word（同じセットに既に入った語）。
	excludeWords map[string]bool
	// latest は出し直す文のプールにある最新版を返す（latestPooled）。ProduceBatch が入れる。
	latest func(ctx context.Context, word string, old *Sentence) *Sentence
	// LLMBudget はこの呼び出しで LLM に作らせてよい残りの本数（premium の1日上限の
	// 残り）。nil なら数えない。今は作り直し（RegenerateAppearances）だけが見る。
	LLMBudget *int
	// RegenerateRepeated が真なら、同じ文が RegenerateAppearances 回出たあとを
	// LLM で別の場面の文に作り直す。ユーザーがテーマを指定した premium だけ真にする
	// （配信がヒアリングから補ったテーマは指定に数えない）。
	RegenerateRepeated bool
}

// ErrQualityRejected は品質判定に通らず、文をセットから外したこと。
// セットの全部が外れたときだけ ProduceBatch のエラーとして返る。
var ErrQualityRejected = errors.New("sentence rejected by quality check")

// Produced は Produce の結果。
type Produced struct {
	Sentence    *Sentence
	TargetWords []string
	// ChosenTopic は選定に使われた（あるいは自動選択された）テーマ。
	ChosenTopic string
	// FromCache は free 例文バンク由来かどうか。
	FromCache bool
	// Quality は判定結果。判定していなければ nil。
	Quality *Quality
	// Reuse は本人の既出例文を出し直したときの、置き換える元の doc。
	// それ以外は nil。
	Reuse *Reuse
}

// Produce は単語選定 → キャッシュ/LLM → generation_tier 付与までを行う
// （sentence_handlers.py:produce_sentence:181）。
//
// free はキャッシュ優先。CacheOnly ではキャッシュミス時に SelectRetry 回まで
// ターゲット語を引き直し、LLM は呼ばない。キャッシュに当たらなければ nil を返す。
func (p *Producer) Produce(
	ctx context.Context, db *firestore.Client, freqRank uvm.FreqRank, req ProduceRequest,
) (*Produced, error) {
	produced, err := p.ProduceBatch(ctx, db, freqRank, req, 1)
	if err != nil || len(produced) == 0 {
		return nil, err
	}
	return produced[0], nil
}

// ProduceBatch は n 本まとめて作る（毎日配信の5本セット）。
//
// 単語選定は1回にまとめる。GetSessionWords はプールから外しながら引くので、
// 1回の呼び出しで返る n 語は重複しない。呼び出しをまたぐ排他は無いため、
// 分けて引くと同じ key_word が同じセットに2本入りうる。
// そのあとの LLM 生成だけ語ごとに並列で回す（同時50本まで劣化しないことを
// 実測済み。設計 docs/design_daily_sentence_batch.md §3.1）。
//
// テーマは語ごと（TargetWord.Topic）。premium のおまかせだけセット内で散り、
// テーマ指定あり・free おまかせは全部同じテーマになる（SelectTargetWords 参照）。
//
// 戻り値は選定順。n 本に満たなくても揃ったぶんを返し、1本も作れなければ
// 空スライスを返す（CacheOnly の全ミス）。生成が全滅したときだけエラーを返す。
//
// UnseenOnly では、未出語の生成が足りない・失敗したぶんを既出例文で埋める。
// 既出例文も無ければ、生成の失敗はそのまま返し、失敗でなければ従来の選び方に戻す。
func (p *Producer) ProduceBatch(
	ctx context.Context, db *firestore.Client, freqRank uvm.FreqRank,
	req ProduceRequest, n int,
) ([]*Produced, error) {
	if n < 1 {
		n = 1
	}
	unseen, ok := p.Selector.(unseenWordSelector)
	if !req.UnseenOnly || !ok {
		req.UnseenOnly = false
		return p.produceBatch(ctx, db, freqRank, req, n)
	}

	results, genErr := p.produceBatch(ctx, db, freqRank, req, n)
	if want := min(n, MinSetSize); len(results) < want {
		skip := map[string]bool{}
		for _, r := range results {
			skip[r.TargetWords[0]] = true
		}
		reuseReq := req
		reuseReq.latest = func(ctx context.Context, word string, old *Sentence) *Sentence {
			return p.latestPooled(ctx, db, req.Lang, word, old)
		}
		reused, err := unseen.PickReused(ctx, db, freqRank, reuseReq, want-len(results), skip)
		if err != nil {
			log.Printf("produce: 既出例文の取得に失敗 uid=%s: %v", req.UID, err)
		}
		reused = p.regenerateRepeated(ctx, req, reused, llmCount(results))
		results = append(results, reused...)
		// テーマ指定では出し直しをそのテーマの文に絞るので（PickReused）、足りない
		// ことがある。別テーマの文で埋めず、既出語も使う従来の選び方でテーマどおりに作る。
		if strParam(req.Params, "topic") != "" && len(results) < want {
			fill := req
			fill.UnseenOnly = false
			fill.excludeWords = map[string]bool{}
			for _, r := range results {
				fill.excludeWords[r.TargetWords[0]] = true
			}
			more, err := p.produceBatch(ctx, db, freqRank, fill, want-len(results))
			if err != nil {
				log.Printf("produce: テーマどおりの補充に失敗 uid=%s: %v", req.UID, err)
			}
			results = append(results, more...)
		}
	}
	if len(results) > 0 {
		return results, nil
	}
	if genErr != nil {
		return nil, genErr
	}
	log.Printf("produce: 未出語も既出例文も無い uid=%s。従来の選び方に戻す", req.UID)
	req.UnseenOnly = false
	return p.produceBatch(ctx, db, freqRank, req, n)
}

// RegenerateAppearances は、テーマ指定の premium で同じ文がこの回数出たあと、
// 次に出し直す代わりに LLM で別の場面の文を作るしきい値（4回目を作り直す）。
//
// テーマ指定の人は、コーパスの別の文で埋めると同じ語・同じテーマで場面も
// 言い回しも似た文が続く。毎回 LLM で作ると費用がかさむので、同じ文が
// 続いたときだけ作る。
const RegenerateAppearances = 3

// regenerateRepeated は出し直す文のうち、登場回数が RegenerateAppearances 以上の
// ものを、まだ使っていない場面で LLM に作り直させる。
//
// 対象はテーマ指定の premium だけ。場面が無い・LLM の残りが無い・生成に
// 失敗したときは元の出し直しのまま返す（セットを欠かさない）。作り直した文は
// 置き換えではないので Reuse を付けず、元の doc に削除印も付かない。
// usedLLM はこの呼び出しで既に LLM が作った本数。
func (p *Producer) regenerateRepeated(
	ctx context.Context, req ProduceRequest, reused []*Produced, usedLLM int,
) []*Produced {
	topic := strParam(req.Params, "topic")
	if !req.RegenerateRepeated || !req.UsePremiumSpec || req.CacheOnly || topic == "" || len(reused) == 0 {
		return reused
	}
	fresh, ok := p.Selector.(freshSceneSelector)
	if !ok {
		return reused
	}
	remaining := -1
	if req.LLMBudget != nil {
		remaining = max(*req.LLMBudget-usedLLM, 0)
	}
	for i, r := range reused {
		if r.Reuse == nil || r.Reuse.Appearances < RegenerateAppearances {
			continue
		}
		if remaining == 0 {
			break
		}
		word := r.TargetWords[0]
		if uvm.IsPoolOnlyTargetWord(word) {
			continue // 在庫しか出さない語は LLM で作り直さない。
		}
		tw, ok := fresh.FreshSceneTarget(word, topic, r.Reuse.UsedScenes, r.Reuse.UnknownScenes)
		if !ok {
			continue
		}
		generated, err := p.generate(ctx, req, []TargetWord{tw})
		if len(generated) == 0 {
			log.Printf("produce: 作り直しに失敗、出し直しのまま uid=%s key_word=%s: %v", req.UID, word, err)
			continue
		}
		log.Printf("produce: regenerated_repeated uid=%s key_word=%s appearances=%d shot=%s",
			req.UID, word, r.Reuse.Appearances, tw.ShotID)
		reused[i] = generated[0]
		if remaining > 0 {
			remaining--
		}
	}
	return reused
}

// llmCount は LLM で新しく作った本数（キャッシュ・出し直しは数えない）。
func llmCount(produced []*Produced) int {
	n := 0
	for _, p := range produced {
		if !p.FromCache && p.Reuse == nil {
			n++
		}
	}
	return n
}

func (p *Producer) produceBatch(
	ctx context.Context, db *firestore.Client, freqRank uvm.FreqRank,
	req ProduceRequest, n int,
) ([]*Produced, error) {
	// UsePremiumPromptForVocab は今は req.UsePremiumSpec をそのまま返すので、
	// この呼び出しを外しても結果は変わらない（語彙による出し分けは廃止済み）。
	// Python 側も同じ形で呼び続けているので、対応を追えるよう残す。
	usePremiumPrompt := UsePremiumPromptForVocab(req.UsePremiumSpec, req.EstimatedVocab)

	var maxVocab *int
	if !usePremiumPrompt {
		v := uvm.FreeTierMaxVocab
		maxVocab = &v
	}

	// 事前生成した例文はティアによらずコーパス（静的コーパス＋プール）から引く。
	// free も 2026-11-17 に free 例文バンクからこちらへ移した。free バンクは
	// 下の帯の語に旅行の文が多い代わりに、並び順で同じ文が1本目に並び、
	// 用途と関係の無い文（天気・家族）も多かった。プールは語あたりの旅行の文が
	// 2本前後で、free の帯（rank 1〜110）でも足りる。
	// Corpus が無い構成（テスト）だけ Bank を使う。言語ごとのファイルで、
	// まだ無ければ空で返るので下の LLM 生成へ落ちる。
	// CacheOnly（毎日配信の free 経路）でバンクが無ければ配信しない。
	bank := p.Corpus
	if bank == nil && !req.UsePremiumSpec {
		bank = p.Bank
	}
	useBank := bank != nil
	// おまかせのテーマは語に近い上位5テーマからの抽選で、コーパスの
	// ラベルと一致しないことが多い（9/20〜 実測でヒット率が 75%→46%）。
	// テーマで在庫を諦めるのはユーザーが指定したときだけにする。
	strictTopic := strParam(req.Params, "topic") != ""

	// 既出の本文。バンクを引くときだけ要る（LLM 生成は毎回新しい文を作る）。
	// 読めなくてもバンクは引く。重複の可能性より、配信や生成が落ちるほうが重い。
	seen := map[string]bool{}
	if useBank && p.History != nil {
		if texts, err := p.History.SeenTexts(ctx, db, req.UID); err != nil {
			log.Printf("produce: 既出例文の取得に失敗 uid=%s: %v", req.UID, err)
		} else if texts != nil {
			// 以降このセットで出した文も足していくので、nil なら空の map のまま使う。
			seen = texts
		}
	}

	results := make([]*Produced, 0, n)
	// setTexts はこの呼び出しで出した本文。既出を無視して引き直すとき
	// （下の CacheOnly の最後の1周）でも、セット内の重複だけは避ける。
	setTexts := map[string]bool{}
	used := map[string]bool{}
	for w := range req.excludeWords {
		used[w] = true
	}
	retries := max(1, req.SelectRetry)
	// 在庫しか出さない語（uvm.IsPoolOnlyTargetWord）を在庫切れで外した周は、
	// そのぶんを次の周で引き直す。引き直しは poolOnlyExtraRounds 周まで。
	extra := 0
	poolOnlyDropped := 0
	for round := 0; round < retries+extra; round++ {
		want := n - len(results)
		if want <= 0 {
			break
		}
		selectWords := p.Selector.SelectTargetWords
		if unseen, ok := p.Selector.(unseenWordSelector); ok && req.UnseenOnly {
			selectWords = unseen.SelectUnseenTargetWords
		}
		// 外す語のぶん多めに引き、重複を除いたあと want 本に切る。
		selected, err := selectWords(
			ctx, db, freqRank, req.UID, req.Params,
			maxVocab, want+len(req.excludeWords)+poolOnlyDropped, usePremiumPrompt, &req.EstimatedVocab, req.TestedVocab,
		)
		if req.UnseenOnly && errors.Is(err, ErrNoTargetWords) {
			break // 帯の未出語が尽きた。埋めるのは ProduceBatch の既出例文。
		}
		if err != nil {
			return nil, err
		}
		// 引き直し（CacheOnly）は前の周と別の呼び出しなので、そこだけ重複しうる。
		fresh := make([]TargetWord, 0, len(selected))
		for _, tw := range selected {
			if len(fresh) >= want {
				break
			}
			if used[tw.Word] {
				continue
			}
			used[tw.Word] = true
			fresh = append(fresh, tw)
		}

		missed := fresh
		if useBank {
			missed = missed[:0:0]
			for _, tw := range fresh {
				var cached *Sentence
				var topic string
				if ub, ok := bank.(unseenSentences); ok && !req.UsePremiumSpec {
					cached, topic, err = ub.PickUnseen(ctx, tw.Word, req.Lang, seen, req.PreferredTopics)
				} else {
					cached, topic, err = pickCached(ctx, bank, tw, req.Lang, strictTopic, seen)
				}
				if err != nil {
					return nil, err
				}
				if cached == nil {
					missed = append(missed, tw)
					continue
				}
				if seen[cached.ThaiText] {
					// 既に出した文。バンクは語×テーマで1本しか持たないので、
					// 同じ key_word が再選出されるとそのまま同じ文が返る。
					// ここで在庫の別の文へ逃がさないのは、テーマ指定のときに
					// 頼まれたテーマから外れるため。指定どおりの新しい文を
					// 作れる LLM へ落とす（free は次の周で語を引き直す）。
					missed = append(missed, tw)
					continue
				}
				// 同じセットの中で二度出さない（語が違っても在庫が重なりうる）。
				seen[cached.ThaiText] = true
				setTexts[cached.ThaiText] = true
				cached.GenerationTier = GenerationTier(req.UsePremiumSpec)
				results = append(results, &Produced{
					Sentence:    cached,
					TargetWords: []string{tw.Word},
					ChosenTopic: topic,
					FromCache:   true,
				})
			}
		}
		if req.CacheOnly {
			// LLM は呼ばない。埋まらなかったぶんは次の周で語を引き直す。
			continue
		}

		missed, dropped := dropPoolOnly(missed)
		poolOnlyDropped += dropped
		generated, err := p.generate(ctx, req, missed)
		results = append(results, generated...)
		if dropped > 0 && extra < poolOnlyExtraRounds {
			extra++
			continue
		}
		if len(results) == 0 && err != nil {
			return nil, err
		}
		break
	}

	// free の配信（CacheOnly）は LLM へ落とせないので、既出を避けきると
	// 1本も作れないことがある。free バンクは 112 語 × 4 本（＋free プール）しかなく、
	// 続けている人はいずれ全部見る。配信を落とすより既出をもう一度出す
	// ほうがましなので、最後に既出を無視して引き直す。
	// premium は LLM 生成へ落ちるので、ここには来ない。
	if req.CacheOnly && useBank && len(results) == 0 && len(seen) > 0 && !req.UnseenOnly {
		log.Printf("produce: 未出の在庫が尽きた uid=%s。既出を許して引き直す", req.UID)
		selected, err := p.Selector.SelectTargetWords(
			ctx, db, freqRank, req.UID, req.Params,
			maxVocab, n, usePremiumPrompt, &req.EstimatedVocab, req.TestedVocab,
		)
		if err != nil {
			return nil, err
		}
		for _, tw := range selected {
			cached, topic, err := pickCached(ctx, bank, tw, req.Lang, strictTopic, setTexts)
			if err != nil {
				return nil, err
			}
			// この周だけ既出（seen）を見ない。セット内の重複だけ避ける。
			if cached == nil || setTexts[cached.ThaiText] {
				continue
			}
			setTexts[cached.ThaiText] = true
			cached.GenerationTier = GenerationTier(req.UsePremiumSpec)
			results = append(results, &Produced{
				Sentence:    cached,
				TargetWords: []string{tw.Word},
				ChosenTopic: topic,
				FromCache:   true,
			})
		}
	}
	return results, nil
}

// pickCached は語の在庫を引き、文と、その文のテーマを返す。
//
// まとめたテーマ（tw.Group）のときは、解決した個別テーマを使わず、中身のうち
// その語の在庫があるテーマから一様に選ぶ。中身の割合はコーパスの構成で
// 均す（場面で解決したテーマを優先すると、汎用的な場面の多いテーマに偏る）。
// 解決した個別テーマは在庫が無く LLM で生成するときだけ使う。
//
// skip（既出の本文）に当たる文は、まとめたテーマなら別の中身の在庫から選び直す。
// どれも既出なら既出の1本を返し、呼び出し側が LLM へ落とす。個別テーマは
// 頼まれたテーマから外れないよう、選び直さない。
func pickCached(
	ctx context.Context, bank CachedSentences, tw TargetWord, l lang.Lang, strictTopic bool,
	skip map[string]bool,
) (*Sentence, string, error) {
	// premium（場面合致）は、語がテーマに合わない組の在庫を使わない。在庫には語を
	// 無理にテーマへ入れた文がある（เล่นงาน × 買い物 → 財布を擬人化した文）。
	// LLM で場面つきに作り直させる。free は在庫が無いと生成が増えるので従来どおり。
	unfit := func(topic string) bool { return tw.Matched && !themefit.Fits(tw.Word, []string{topic}) }
	if tw.Group == "" {
		if strictTopic && unfit(tw.Topic) {
			return nil, tw.Topic, nil
		}
		cached, err := bank.Pick(ctx, tw.Word, l, tw.Topic, strictTopic)
		return cached, tw.Topic, err
	}
	var picks, fresh []int
	var sentences []*Sentence
	var topics []string
	for _, t := range TopicGroups[tw.Group] {
		if unfit(t) {
			continue
		}
		cached, err := bank.Pick(ctx, tw.Word, l, t, true)
		if err != nil {
			return nil, tw.Topic, err
		}
		if cached == nil {
			continue
		}
		picks = append(picks, len(sentences))
		if !skip[cached.ThaiText] {
			fresh = append(fresh, len(sentences))
		}
		sentences = append(sentences, cached)
		topics = append(topics, t)
	}
	if len(fresh) > 0 {
		picks = fresh
	}
	if len(picks) == 0 {
		return nil, tw.Topic, nil
	}
	i := picks[rand.Intn(len(picks))]
	return sentences[i], topics[i], nil
}

// poolOnlyExtraRounds は在庫しか出さない語を外したあとに引き直す周の上限。
const poolOnlyExtraRounds = 2

// dropPoolOnly は在庫しか出さない語（uvm.IsPoolOnlyTargetWord）を LLM 生成の対象から外す。
func dropPoolOnly(picks []TargetWord) ([]TargetWord, int) {
	out := picks[:0:0]
	for _, tw := range picks {
		if uvm.IsPoolOnlyTargetWord(tw.Word) {
			log.Printf("produce: pool_only_skip key_word=%s（在庫切れ・LLM で作らない）", tw.Word)
			continue
		}
		out = append(out, tw)
	}
	return out, len(picks) - len(out)
}

// generate は語ごとに LLM 生成を並列で回す。戻り値は選定順。
//
// テーマは語ごと（TargetWord.Topic）。
// 一部が失敗しても成功したぶんを返す（配信は揃った本数で行う）。
// エラーは最初の1件だけ返し、呼び出し側は全滅のときだけエラーとして扱う。
func (p *Producer) generate(
	ctx context.Context, req ProduceRequest, picks []TargetWord,
) ([]*Produced, error) {
	if len(picks) == 0 {
		return nil, nil
	}
	// 場面の採点は LLM で作る語だけ（在庫から出した語は採点しない）。
	if sc, ok := p.Selector.(sceneScorer); ok {
		sc.ScoreScenes(ctx, picks)
	}
	produced := make([]*Produced, len(picks))
	errs := make([]error, len(picks))
	var wg sync.WaitGroup
	for i, pk := range picks {
		wg.Add(1)
		go func(i int, pk TargetWord) {
			defer wg.Done()
			callParams := map[string]any{}
			for k, v := range req.Params {
				callParams[k] = v
			}
			callParams["topic"] = pk.Topic
			if pk.Matched {
				// 選定時に場面合致で決めたショットをそのまま使う（L4 で引き直さない）。
				callParams[sceneMatchedParam] = true
				callParams[shotIDParam] = pk.ShotID
				if pk.Medium != "" {
					// 選定時に決めた媒体（場面を使うかを見て採点したので、引き直さない）。
					callParams["medium"] = pk.Medium
				}
			}

			s, err := p.Service.GenerateSentence(
				ctx, callParams, req.UsePremiumSpec, []string{pk.Word}, req.EstimatedVocab, req.Lang)
			if err != nil {
				errs[i] = err
				return
			}
			var q *Quality
			if req.QualityCheck {
				q = p.check(ctx, req, pk, s)
				if q != nil && !q.Passed {
					log.Printf("produce: dropped by quality check key_word=%s reason=%s", pk.Word, q.Reason)
					errs[i] = fmt.Errorf("%w: key_word=%s", ErrQualityRejected, pk.Word)
					return
				}
			}
			s.GenerationTier = GenerationTier(req.UsePremiumSpec)
			produced[i] = &Produced{
				Sentence:    s,
				TargetWords: []string{pk.Word},
				ChosenTopic: pk.Topic,
				Quality:     q,
			}
		}(i, pk)
	}
	wg.Wait()

	out := make([]*Produced, 0, len(picks))
	var firstErr error
	for i, pr := range produced {
		if pr != nil {
			out = append(out, pr)
			continue
		}
		if firstErr == nil {
			firstErr = errs[i]
		}
	}
	return out, firstErr
}

// check は s を1回だけ判定する。
//
// 返す Quality が nil なのは、判定器が無い・判定に失敗したとき（プールに入れない）。
// どの失敗でも生成・配信は止めない。
func (p *Producer) check(ctx context.Context, req ProduceRequest, pk TargetWord, s *Sentence) *Quality {
	if p.Checker == nil {
		return nil
	}
	r, err := p.Checker.Check(ctx, CheckInput{
		UID: req.UID, Sentence: s, KeyWord: pk.Word, Topic: pk.Topic,
		Tier: GenerationTier(req.UsePremiumSpec), Lang: req.Lang,
	})
	if err != nil {
		log.Printf("produce: quality check failed key_word=%s: %v", pk.Word, err)
		return nil
	}
	return qualityFrom(r)
}
