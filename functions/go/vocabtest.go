package function

import (
	"context"
	"errors"
	"fmt"
	"log"
	"math"
	"math/rand"
	"time"

	"cloud.google.com/go/firestore"

	"github.com/mnbst/thai-memo/functions/go/internal/callable"
	"github.com/mnbst/thai-memo/functions/go/internal/fbapp"
	"github.com/mnbst/thai-memo/functions/go/internal/lang"
	"github.com/mnbst/thai-memo/functions/go/internal/premium"
	"github.com/mnbst/thai-memo/functions/go/internal/uvm"
)

// 語彙テスト（startVocabTest / submitVocabTest）。
//
// estimated_vocab はクイズの正誤でしか動かないが、この 2 本だけは測定値を
// 直接書く。推定を迂回できる唯一の経路なので、
//
//   - 初回はだれでも、測り直しはプレミアム（トライアル含む）限定
//   - 正解はセッション doc（クライアントから読めない）に置き、採点はサーバー
//
//   - 1 か月（vocabTestInterval）に 1 回まで
//
// の 3 つで抑える。サーバー採点は「正解を知って満点を取る」ことしか防がない
// ので、機械的な受け直しは間隔で止める。
//
// セッションは 1 ユーザー 1 つ。users/{uid}/vocab_test/current を上書きする
// （中断は上書きで捨てられる。rules で未定義のサブコレクションなので
// クライアントからは読めない）。

const (
	// vocabTestInterval は次に受け直せるまでの間隔。
	//
	// 無制限だと 4 択の上振れを機械的に釣れる（1 段の通過確率は当てずっぽうで
	// 約 5%）。測定値は estimated_vocab を直接書く唯一の経路で、推定を
	// 迂回するので、間隔で止める。
	// 語彙は月単位で動くものなので、月 1 回で足りる。
	vocabTestInterval = 30 * 24 * time.Hour

	// vocabTestStartsPerWindow は 1 つの間隔の中で開始できる回数。
	//
	// 締めるのは「測り直し」で、通信断や誤タップからの復帰は通したい。
	// 締めた回（done）が 1 度でもあればその時点で打ち切るので、この回数を
	// 使えるのは中断した受験だけ。段の通過には 4 択 3 問が要るため、3 回の
	// やり直しでは上振れを釣れない。
	vocabTestStartsPerWindow = 3
)

// canStartVocabTest は語彙テストを始めてよいか。
//
// 初回（まだ測定を終えていない）はだれでも受けられる。オンボーディングの
// 必須手順で、新規ユーザーはサーバーのプレミアム体験を持たない（ストアの
// 無料トライアルへ移行した）ので、プレミアム限定にすると最初で止まる。
// 測り直しはプレミアム限定のまま。途中で切れた初回は vocab_test_at が
// まだ無いので、開始回数の上限の範囲でやり直せる。
func canStartVocabTest(data map[string]any, now time.Time) bool {
	if premium.IsEffectivePremium(data, now) {
		return true
	}
	_, tested := data["vocab_test_at"]
	return !tested
}

// vocabTestSessionDoc はセッション doc への参照。
func vocabTestSessionDoc(db *firestore.Client, uid string) *firestore.DocumentRef {
	return db.Collection("users").Doc(uid).Collection("vocab_test").Doc("current")
}

// vocabTestItemStore は出題語のキャッシュ（インスタンス内で使い回す）。
var vocabTestItemStore = &uvm.TestItemStore{}

type startVocabTestRequest struct {
	Lang string `json:"lang"`

	// Ladder はクライアントが扱える階段の版（uvm.TestLadderV2 なら 2）。
	// 旧クライアントは送らないので V1（11 段・飛ばしなし）のまま出す。
	// V2 は段が飛んだり戻ったりするので、旧クライアントの進捗表示
	// （段の添字 × 6 で何問目かを出す）が崩れる。
	Ladder any `json:"ladder"`
}

type vocabTestQuestionOut struct {
	Word    string   `json:"word"`
	Choices []string `json:"choices"`
}

// startVocabTest は語彙テストを開始し、最初の 1 段ぶんの設問を返す。
func startVocabTest(ctx context.Context, req *callable.Request) (any, error) {
	uid, err := req.RequireAuth()
	if err != nil {
		return nil, err
	}
	var in startVocabTestRequest
	if err := req.Bind(&in); err != nil {
		return nil, err
	}
	l := lang.Resolve(in.Lang)

	db, err := fbapp.Firestore(ctx)
	if err != nil {
		return nil, err
	}

	now := time.Now()
	userRef := db.Collection("users").Doc(uid)
	data := map[string]any{}
	if snap, err := userRef.Get(ctx); err == nil && snap.Exists() {
		data = snap.Data()
	} else if err != nil && !isNotFoundErr(err) {
		log.Printf("startVocabTest: ユーザー doc を読めない: uid=%s error=%v", uid, err)
		return nil, callable.Errorf(callable.Internal, "語彙テストを準備できませんでした")
	}

	// クォータが無い doc は onUserCreate トリガーが当たっていない（トリガー
	// 失敗・削除済み・導入前ユーザー・部分doc）。トライアルの期限も無いので
	// 「プレミアム限定」で弾かれる。オンボーディングは例文生成より先に語彙
	// テストへ来るため、生成側の自己回復（runGenerateThaiSentence）だけでは
	// 間に合わない。ここでも冪等に初期クォータを付与する。
	//
	// 判定はクォータフィールドの有無で行う。doc の有無で見ると、クイズ系だけの
	// 部分doc が残っているユーザーが直らない（生成側と同じ理由）。
	if _, ok := data["remaining_sentences"]; !ok {
		initial, err := ensureUserQuota(ctx, db, userRef)
		if err != nil {
			log.Printf("startVocabTest: 初期クォータの付与に失敗: uid=%s error=%v", uid, err)
			return nil, callable.Errorf(callable.Internal, "語彙テストを準備できませんでした")
		}
		for k, v := range initial {
			data[k] = v
		}
	}

	if !canStartVocabTest(data, now) {
		return nil, callable.Errorf(callable.PermissionDenied,
			"語彙テストはプレミアム限定です")
	}

	items, err := vocabTestItems(ctx, l)
	if err != nil {
		log.Printf("startVocabTest: 出題語を読めない: uid=%s lang=%s error=%v", uid, l, err)
		return nil, callable.Errorf(callable.Internal, "語彙テストを準備できませんでした")
	}

	ladder := uvm.TestLadderV1
	if v, ok := callable.Int(in.Ladder); ok && v == uvm.TestLadderV2.Version {
		// 出題語が新しい段をまだ埋めていない（GCS の更新前）なら旧い階段で出す。
		// 途中の段で「出題語が足りません」と止まるより、測れるほうがよい。
		if uvm.LadderHasItems(items, uvm.TestLadderV2) {
			ladder = uvm.TestLadderV2
		} else {
			log.Printf("startVocabTest: V2 の出題語が足りないので V1 で出す: uid=%s lang=%s", uid, l)
		}
	}

	// 開始段は常に 1 段目。自己申告で下の段を飛ばさない（uvm/vocabtest.go の
	// 冒頭コメント）。初心者はそこで落ちれば 6 問で終わる。
	const stage = 0
	questions, err := buildVocabTestStage(items, ladder, stage)
	if err != nil {
		return nil, err
	}

	// 回数判定とセッションの上書きを原子的に行い、同時開始による回数制限の
	// すり抜けを防ぐ。
	sessionRef := vocabTestSessionDoc(db, uid)
	if err := db.RunTransaction(ctx, func(ctx context.Context, tx *firestore.Transaction) error {
		userSnap, err := tx.Get(userRef)
		if err != nil {
			return err
		}
		fresh := userSnap.Data()
		if !canStartVocabTest(fresh, now) {
			return callable.Errorf(callable.PermissionDenied, "語彙テストはプレミアム限定です")
		}
		windowAt, hasWindow := fresh["vocab_test_window_at"].(time.Time)
		inWindow := hasWindow && now.Sub(windowAt) < vocabTestInterval
		measured := false
		if inWindow {
			sessionSnap, sessionErr := tx.Get(sessionRef)
			switch {
			case isNotFoundErr(sessionErr):
				measured = true
			case sessionErr != nil:
				return sessionErr
			default:
				measured, _ = sessionSnap.Data()["done"].(bool)
			}
		}
		count, newWindow, err := vocabTestStartCount(
			now, windowAt, inWindow, measured, intOf(fresh["vocab_test_count"]))
		if err != nil {
			return err
		}
		progress := map[string]any{
			"vocab_test_count":      count,
			"vocab_test_count_date": firestore.Delete,
		}
		if newWindow {
			progress["vocab_test_window_at"] = now
		}
		if err := tx.Set(userRef, progress, firestore.MergeAll); err != nil {
			return err
		}
		return tx.Set(sessionRef, map[string]any{
			"lang": string(l), "ladder": ladder.Version,
			"stage": stage, "history": []any{}, "seeds": []any{},
			"questions": questionsToStore(questions), "started_at": firestore.ServerTimestamp,
		})
	}); err != nil {
		log.Printf("startVocabTest: セッション保存に失敗: uid=%s error=%v", uid, err)
		var callableErr *callable.Error
		if errors.As(err, &callableErr) {
			return nil, callableErr
		}
		return nil, callable.Errorf(callable.Internal, "語彙テストを開始できませんでした")
	}

	return vocabTestStageResponse(ladder, stage, 0, questions), nil
}

type submitVocabTestRequest struct {
	// Answers は出題順の選択肢 index。未回答は -1。
	//
	// any で受けるのは、Flutter の Firebase SDK が Dart の int を
	// Int64 ラッパーに包んで送るため（callable.Int が両方を解く）。
	Answers []any `json:"answers"`

	// Stage はこの回答がどの段のものか。サーバーの段と食い違えば採点しない。
	// 古いクライアントは送らないので、欠けていたら照合を省く。
	Stage any `json:"stage"`

	// Quit は「ここで終える」。Answers は採点せず、それまでに通過した段だけで
	// 測る（uvm.TestLadder.QuitScore）。
	Quit bool `json:"quit"`
}

// submitVocabTest は 1 段ぶんの回答を採点し、次の段か最終結果を返す。
func submitVocabTest(ctx context.Context, req *callable.Request) (any, error) {
	uid, err := req.RequireAuth()
	if err != nil {
		return nil, err
	}
	var in submitVocabTestRequest
	if err := req.Bind(&in); err != nil {
		return nil, err
	}

	db, err := fbapp.Firestore(ctx)
	if err != nil {
		return nil, err
	}

	sessionRef := vocabTestSessionDoc(db, uid)
	snap, err := sessionRef.Get(ctx)
	if err != nil || !snap.Exists() {
		return nil, callable.Errorf(callable.FailedPrecondition,
			"語彙テストが開始されていません")
	}
	session := snap.Data()

	// 既に締めた回。応答が届かずクライアントが送り直すと、ここに来る。
	// もう一度採点すると 2 段目以降を空回しすることになるので、保存した結果を
	// そのまま返す（callable にリトライは無いが、タイムアウトした送信を
	// 画面から再試行できるようにしてある）。
	if done, _ := session["done"].(bool); done {
		measured, ok := session["measured"].(bool)
		if !ok {
			measured = true // measured を書く前に締めた回
		}
		return vocabTestDoneResponse(intOf(session["vocab"]), intOf(session["asked"]), measured), nil
	}

	ladder := uvm.TestLadderFor(intOf(session["ladder"]))
	stage := intOf(session["stage"])
	stored := storedQuestions(session["questions"])
	if len(stored) == 0 {
		return nil, callable.Errorf(callable.FailedPrecondition, "出題が見つかりません")
	}

	// 段の食い違い＝この回答は採点済みの段のもの。採点し直さず、いま出すべき
	// 段をもう一度返す。二重送信（同時タップ・送信のやり直し）がここで止まる。
	if n, ok := callable.Int(in.Stage); ok && n != stage {
		log.Printf("submitVocabTest: 段が食い違うので再送: uid=%s client=%d server=%d",
			uid, n, stage)
		return storedStageResponse(ladder, stage, len(seedsOf(session["seeds"])), stored), nil
	}

	if in.Quit {
		history := historyOf(session["history"])
		seeds := seedsOf(session["seeds"])
		vocab, measured, err := finishVocabTest(ctx, db, uid, stage, ladder.QuitScore(history), len(seeds), true)
		if err != nil {
			log.Printf("submitVocabTest: 中断の保存に失敗: uid=%s error=%v", uid, err)
			var callableErr *callable.Error
			if errors.As(err, &callableErr) {
				return nil, callableErr
			}
			return nil, callable.Errorf(callable.Internal, "結果を保存できませんでした")
		}
		log.Printf("submitVocabTest quit: uid=%s ladder=%d vocab=%d measured=%t stages=%d",
			uid, ladder.Version, vocab, measured, len(history))
		return vocabTestDoneResponse(vocab, len(seeds), measured), nil
	}

	// 採点。回答が足りない分は誤答として数える（中断された段をそのまま締める）。
	answers := parseAnswers(in.Answers)
	correct := 0
	seeds := seedsOf(session["seeds"])
	for i, q := range stored {
		ok := i < len(answers) && answers[i] == q.answer
		if ok {
			correct++
		}
		seeds = append(seeds, vocabTestSeed{word: q.word, rank: q.rank, correct: ok})
	}

	history := append(historyOf(session["history"]),
		uvm.StageResult{Stage: stage, Correct: correct})
	next, done := ladder.Next(history)

	if !done {
		items, err := vocabTestItems(ctx, lang.Resolve(session["lang"]))
		if err != nil {
			return nil, callable.Errorf(callable.Internal, "語彙テストを続けられませんでした")
		}
		questions, err := buildVocabTestStage(items, ladder, next)
		if err != nil {
			return nil, err
		}
		if _, err := sessionRef.Update(ctx, []firestore.Update{
			{Path: "stage", Value: next},
			{Path: "history", Value: historyToStore(history)},
			{Path: "seeds", Value: seedsToStore(seeds)},
			{Path: "questions", Value: questionsToStore(questions)},
		}, firestore.LastUpdateTime(snap.UpdateTime)); err != nil {
			log.Printf("submitVocabTest: セッション更新に失敗: uid=%s error=%v", uid, err)
			return nil, callable.Errorf(callable.Aborted, "回答が重複しました。再送してください")
		}
		return vocabTestStageResponse(ladder, next, len(seeds), questions), nil
	}

	vocab, _, err := finishVocabTest(ctx, db, uid, stage, ladder.Score(history), len(seeds), false)
	if err != nil {
		log.Printf("submitVocabTest: 結果の保存に失敗: uid=%s error=%v", uid, err)
		// 段の食い違い（二重送信）は Aborted で「再送してください」を返す。
		// ここで潰すと理由が消え、クライアントの再試行導線にも乗らない。
		var callableErr *callable.Error
		if errors.As(err, &callableErr) {
			return nil, callableErr
		}
		return nil, callable.Errorf(callable.Internal, "結果を保存できませんでした")
	}
	log.Printf("submitVocabTest completed: uid=%s ladder=%d vocab=%d stages=%d",
		uid, ladder.Version, vocab, len(history))
	return vocabTestDoneResponse(vocab, len(seeds), true), nil
}

// vocabTestDoneResponse は締めた回の返し。measured が偽なら測れていない
// （1 段も通過せずに終えた）ので、クライアントは結果を出さずに閉じる。
func vocabTestDoneResponse(vocab, asked int, measured bool) map[string]any {
	return map[string]any{
		"done":        true,
		"vocab":       vocab,
		"asked":       asked,
		"measured":    measured,
		"free_capped": measured && vocab > uvm.FreeTierMaxVocab,
	}
}

// finishVocabTest は測定結果を反映し、書いた語彙数と、測れたかを返す。
//
// estimated_vocab は測定値そのもの（＝出発点）。下限は作らない。推定は
// 上振れることがあるので、その後のクイズの正誤で下方修正できる余地を残す。
// 自己申告レベルもここには入れない（SyncEstimatedVocab のコメント）。
//
// quit（途中で終えた）の測定値は「少なくともここまでは通った」という下限
// でしかない。いまの estimated_vocab より低ければ下げない（測り直しを途中で
// やめただけで語彙スコアが落ちると、受けた人が損をする）。1 段も通過して
// いなければ（vocab=0）何も書かず、受けた印（done）だけ残す。
//
// 語ごとの P には触らない（uvm/vocabtest.go の冒頭コメント）。
func finishVocabTest(
	ctx context.Context, db *firestore.Client, uid string, expectedStage, vocab, asked int, quit bool,
) (int, bool, error) {
	userRef := db.Collection("users").Doc(uid)
	sessionRef := vocabTestSessionDoc(db, uid)
	measured := !quit || vocab > 0
	if err := db.RunTransaction(ctx, func(ctx context.Context, tx *firestore.Transaction) error {
		snap, err := tx.Get(sessionRef)
		if err != nil {
			return err
		}
		if done, _ := snap.Data()["done"].(bool); done {
			vocab = intOf(snap.Data()["vocab"])
			if m, ok := snap.Data()["measured"].(bool); ok {
				measured = m
			}
			return nil
		}
		if intOf(snap.Data()["stage"]) != expectedStage {
			return callable.Errorf(callable.Aborted, "回答が重複しました。再送してください")
		}
		if quit && measured {
			userSnap, err := tx.Get(userRef)
			if err != nil && !isNotFoundErr(err) {
				return err
			}
			if err == nil && userSnap.Exists() {
				vocab = max(vocab, intOf(userSnap.Data()["estimated_vocab"]))
			}
		}
		if measured {
			if err := tx.Set(userRef, map[string]any{
				"estimated_vocab": vocab, "vocab_test_at": firestore.ServerTimestamp,
				"vocab_test_vocab": vocab,
			}, firestore.MergeAll); err != nil {
				return err
			}
		}
		// セッションは消さず完了印を残し、通信断後の再送を冪等にする。
		return tx.Set(sessionRef, map[string]any{
			"done": true, "vocab": vocab, "asked": asked, "measured": measured,
			"quit": quit, "questions": []any{},
		}, firestore.MergeAll)
	}); err != nil {
		return 0, false, err
	}

	if measured {
		uvm.PublishLeaderboardVocab(ctx, db, uid, vocab)
	}
	return vocab, measured, nil
}

// vocabTestSeed は出題1語ぶんの結果。
type vocabTestSeed struct {
	word    string
	rank    int
	correct bool
}

func seedsToStore(seeds []vocabTestSeed) []any {
	out := make([]any, 0, len(seeds))
	for _, s := range seeds {
		out = append(out, map[string]any{
			"word": s.word, "rank": s.rank, "correct": s.correct,
		})
	}
	return out
}

func seedsOf(v any) []vocabTestSeed {
	raw, ok := v.([]any)
	if !ok {
		return nil
	}
	out := make([]vocabTestSeed, 0, len(raw))
	for _, e := range raw {
		m, ok := e.(map[string]any)
		if !ok {
			continue
		}
		word, _ := m["word"].(string)
		if word == "" {
			continue
		}
		correct, _ := m["correct"].(bool)
		out = append(out, vocabTestSeed{
			word: word, rank: intOf(m["rank"]), correct: correct,
		})
	}
	return out
}

// vocabTestItems は出題語を読む。ProjectID は init 時に決まらないのでここで入れる。
func vocabTestItems(ctx context.Context, l lang.Lang) ([]uvm.TestItem, error) {
	vocabTestItemStore.ProjectID = fbapp.ProjectID()
	return vocabTestItemStore.Items(ctx, l)
}

// buildVocabTestStage は 1 段ぶんの設問を作る。
// 出題語が足りない段はテストとして成立しないので落とす。
func buildVocabTestStage(items []uvm.TestItem, ladder uvm.TestLadder, stage int) ([]uvm.TestQuestion, error) {
	if stage < 0 || stage >= len(ladder.Stages) {
		return nil, callable.Errorf(callable.Internal, "出題段が不正です")
	}
	questions := uvm.BuildStageQuestions(
		items, ladder.Stages[stage], uvm.TestItemsPerStage, rand.New(rand.NewSource(time.Now().UnixNano())))
	if len(questions) < uvm.TestItemsPerStage {
		return nil, callable.Errorf(callable.Internal, "出題語が足りません")
	}
	return questions, nil
}

// vocabTestStageResponse は 1 段ぶんの返し。正解は含めない。
//
// answered はこの段より前に答えた問題数。V2 は段が飛ぶので、段の添字から
// 何問目かを出せない（新しいクライアントはこれを使う）。
func vocabTestStageResponse(
	ladder uvm.TestLadder, stage, answered int, questions []uvm.TestQuestion,
) map[string]any {
	out := make([]vocabTestQuestionOut, 0, len(questions))
	for _, q := range questions {
		out = append(out, vocabTestQuestionOut{Word: q.Word, Choices: q.Choices})
	}
	return map[string]any{
		"done":         false,
		"stage":        stage,
		"total_stages": len(ladder.Stages),
		"answered":     answered,
		"questions":    out,
	}
}

// parseAnswers は回答の index を読む。読めない要素は未回答（-1）扱いにする。
// 正常なクライアントは必ず整数を送るので、ここで落とさず段を締める。
func parseAnswers(raw []any) []int {
	out := make([]int, 0, len(raw))
	for _, v := range raw {
		n, ok := callable.Int(v)
		if !ok {
			n = -1
		}
		out = append(out, n)
	}
	return out
}

// storedQuestion はセッション doc に置く出題（正解つき）。
//
// 選択肢も残す。同じ段をもう一度返せないと、送信が届いたのに応答が返らなかった
// 場合（タイムアウト・回線断）に、クライアントが何を出せばいいか分からなくなる。
type storedQuestion struct {
	word    string
	rank    int
	choices []string
	answer  int
}

func questionsToStore(questions []uvm.TestQuestion) []any {
	out := make([]any, 0, len(questions))
	for _, q := range questions {
		choices := make([]any, 0, len(q.Choices))
		for _, c := range q.Choices {
			choices = append(choices, c)
		}
		out = append(out, map[string]any{
			"word": q.Word, "rank": q.Rank,
			"choices": choices, "answer": q.AnswerIndex,
		})
	}
	return out
}

func storedQuestions(v any) []storedQuestion {
	raw, ok := v.([]any)
	if !ok {
		return nil
	}
	out := make([]storedQuestion, 0, len(raw))
	for _, e := range raw {
		m, ok := e.(map[string]any)
		if !ok {
			continue
		}
		word, _ := m["word"].(string)
		if word == "" {
			continue
		}
		var choices []string
		if raw, ok := m["choices"].([]any); ok {
			for _, c := range raw {
				if s, ok := c.(string); ok {
					choices = append(choices, s)
				}
			}
		}
		out = append(out, storedQuestion{
			word: word, rank: intOf(m["rank"]),
			choices: choices, answer: intOf(m["answer"]),
		})
	}
	return out
}

// storedStageResponse は保存済みの出題をそのまま返す（同じ段の再送）。
func storedStageResponse(
	ladder uvm.TestLadder, stage, answered int, stored []storedQuestion,
) map[string]any {
	out := make([]vocabTestQuestionOut, 0, len(stored))
	for _, q := range stored {
		out = append(out, vocabTestQuestionOut{Word: q.word, Choices: q.choices})
	}
	return map[string]any{
		"done":         false,
		"stage":        stage,
		"total_stages": len(ladder.Stages),
		"answered":     answered,
		"questions":    out,
	}
}

func historyToStore(history []uvm.StageResult) []any {
	out := make([]any, 0, len(history))
	for _, r := range history {
		out = append(out, map[string]any{"stage": r.Stage, "correct": r.Correct})
	}
	return out
}

func historyOf(v any) []uvm.StageResult {
	raw, ok := v.([]any)
	if !ok {
		return nil
	}
	out := make([]uvm.StageResult, 0, len(raw))
	for _, e := range raw {
		m, ok := e.(map[string]any)
		if !ok {
			continue
		}
		out = append(out, uvm.StageResult{
			Stage:   intOf(m["stage"]),
			Correct: intOf(m["correct"]),
		})
	}
	return out
}

// vocabTestStartCount は開始時の制限判定（IO なし）。
//
//   - inWindow: 直前の開始から vocabTestInterval が経っていない
//   - measured: その期間に測り終えている（vocabTestMeasured を参照）
//   - count:    その期間で開始した回数
//
// 返す count はこの開始を数えた後の値。newWindow なら起点を now に置き直す
// （やり直しでは据え置く。延ばせると「6日目にやり直し」で間隔が伸びていく）。
func vocabTestStartCount(
	now, windowAt time.Time, inWindow, measured bool, count int,
) (next int, newWindow bool, err error) {
	if !inWindow {
		return 1, true, nil
	}
	if measured {
		return 0, false, callable.Errorf(callable.ResourceExhausted,
			"語彙テストは月1回までです。%s", vocabTestNextAt(now, windowAt))
	}
	if count >= vocabTestStartsPerWindow {
		return 0, false, callable.Errorf(callable.ResourceExhausted,
			"語彙テストのやり直しは%d回までです。%s",
			vocabTestStartsPerWindow, vocabTestNextAt(now, windowAt))
	}
	return count + 1, false, nil
}

// vocabTestMeasured はその期間に測り終えているか。
//
// 締めた回はセッション doc に done の印が残る。セッションが残っていなければ
// 測った扱いにする（消えた・回数制限より前の実装で測った）。測ったのに
// 測っていない扱いにするほうが緩いので、そちらへは倒さない。
func vocabTestMeasured(ctx context.Context, db *firestore.Client, uid string) (bool, error) {
	snap, err := vocabTestSessionDoc(db, uid).Get(ctx)
	if isNotFoundErr(err) {
		return true, nil
	}
	if err != nil {
		// 読めないだけで受験権を消費させない（通信エラーで月1回が飛ぶ）。
		log.Printf("startVocabTest: セッションを読めない: uid=%s error=%v", uid, err)
		return false, callable.Errorf(callable.Internal, "語彙テストを開始できませんでした")
	}
	if !snap.Exists() {
		return true, nil
	}
	done, _ := snap.Data()["done"].(bool)
	return done, nil
}

// vocabTestNextAt は次に受けられるまでの案内文。
func vocabTestNextAt(now, windowAt time.Time) string {
	wait := vocabTestInterval - now.Sub(windowAt)
	if wait <= 0 {
		return "またすぐ受けられます"
	}
	if wait < 24*time.Hour {
		return fmt.Sprintf("あと%d時間で受けられます", int(math.Ceil(wait.Hours())))
	}
	return fmt.Sprintf("あと%d日で受けられます", int(math.Ceil(wait.Hours()/24)))
}

// intOf は Firestore が int64 で返す数値を int にする。
func intOf(v any) int {
	switch n := v.(type) {
	case int64:
		return int(n)
	case int:
		return n
	case float64:
		return int(n)
	}
	return 0
}
