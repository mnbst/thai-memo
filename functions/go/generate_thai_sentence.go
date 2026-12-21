package function

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"log"
	"os"
	"slices"
	"strconv"
	"strings"
	"sync"
	"time"

	"cloud.google.com/go/firestore"

	"github.com/mnbst/thai-memo/functions/go/internal/bldrama"
	"github.com/mnbst/thai-memo/functions/go/internal/callable"
	"github.com/mnbst/thai-memo/functions/go/internal/embeddings"
	"github.com/mnbst/thai-memo/functions/go/internal/fbapp"
	"github.com/mnbst/thai-memo/functions/go/internal/lang"
	"github.com/mnbst/thai-memo/functions/go/internal/llm"
	"github.com/mnbst/thai-memo/functions/go/internal/poolreview"
	"github.com/mnbst/thai-memo/functions/go/internal/premium"
	"github.com/mnbst/thai-memo/functions/go/internal/quota"
	"github.com/mnbst/thai-memo/functions/go/internal/secrets"
	"github.com/mnbst/thai-memo/functions/go/internal/sentence"
	"github.com/mnbst/thai-memo/functions/go/internal/themeshots"
	"github.com/mnbst/thai-memo/functions/go/internal/uvm"
)

// generateThaiSentence は functions/python/sentence_handlers.py:generateThaiSentence
// の移植。
//
// このハンドラは callable のエラー機構を使わない。失敗も HTTP 200 で
// {"success": false, "error": {"code", "message"}} を返す（クライアントが
// この形だけを見ているため）。
func generateThaiSentence(ctx context.Context, req *callable.Request) (any, error) {
	start := time.Now()
	response := map[string]any{"success": false}

	var params map[string]any
	if err := req.Bind(&params); err != nil {
		// data が JSON として壊れている場合。Python は req.data が dict でなければ
		// {} 相当で進むので、ここでも空として続ける。
		params = nil
	}
	if params == nil {
		params = map[string]any{}
	}

	requestedTopic := "random"
	if t, ok := params["topic"].(string); ok {
		requestedTopic = t
	}
	l := lang.Resolve(params["lang"])

	logData := map[string]any{
		"timestamp":      start.UTC().Format(time.RFC3339Nano),
		"userId":         "anonymous",
		"requestedTopic": requestedTopic,
		// 訳文の言語。旧クライアントは送ってこないので ja に落ちる。
		"lang": string(l),
		// App Check は検証するが弾かない（callable.HTTP 参照）。
		"appCheck": req.AppCheck == callable.AppCheckValid,
	}

	if req.Auth == nil || req.Auth.UID == "" {
		logData["error"] = "UNAUTHENTICATED"
		log.Printf("Authentication failed: %s", logJSON(logData))
		response["error"] = map[string]any{
			"code":    "UNAUTHENTICATED",
			"message": "User must be authenticated",
		}
		return response, nil
	}
	uid := req.Auth.UID
	logData["userId"] = uid
	log.Printf("Request started: %s", logJSON(logData))

	// 場面の採点・品質判定（Gemini Decisions）の費用は、この応答の分をまとめて1行で出す。
	ctx, decisions := llm.WithDecisionsTally(ctx)
	defer decisions.Log()
	result, err := runGenerateThaiSentence(ctx, req.Auth, params, l, logData, start)
	if err != nil {
		logData["success"] = false
		logData["processingTimeMs"] = int(time.Since(start).Milliseconds())
		logData["errorMessage"] = err.Error()
		response["error"] = generationErrorPayload(err)
		log.Printf("Request failed: %s", logJSON(logData))
		return response, nil
	}

	response["success"] = true
	// data は1本目。セットを知らない旧クライアントはこれだけを見る。
	// sentences には作れた全部を入れる（1本のときも配列で返す）。
	response["data"] = result[0]
	response["sentences"] = result
	log.Printf("Request completed successfully: %s", logJSON(logData))
	return response, nil
}

// generationErrorPayload は例外メッセージからクライアントへ返すコードを決める
// （sentence_handlers.py の except 節）。
func generationErrorPayload(err error) map[string]any {
	msg := err.Error()
	switch {
	case strings.Contains(msg, premiumDailyLimitReason):
		// code は旧クライアントが上限画面を出せるよう QUOTA_EXCEEDED のまま。
		// 新クライアントは reason を見て premium 向けの文言に切り替える。
		return map[string]any{
			"code":    "QUOTA_EXCEEDED",
			"reason":  premiumDailyLimitReason,
			"message": "本日の新しい例文の作成上限に達しました",
		}
	case strings.Contains(msg, "QUOTA_EXCEEDED"):
		return map[string]any{
			"code":    "QUOTA_EXCEEDED",
			"message": "この時間帯の例文生成上限に達しました",
		}
	case strings.Contains(msg, "GENERATION_IN_PROGRESS"):
		return map[string]any{
			"code":    "RESOURCE_BUSY",
			"message": "例文を生成中です。しばらくしてから再度お試しください",
		}
	case strings.Contains(msg, "SECRET_MANAGER_ERROR"):
		return map[string]any{
			"code":    "INTERNAL",
			"message": "Failed to retrieve API configuration",
		}
	case strings.Contains(msg, "LLM_API_ERROR"):
		return map[string]any{
			"code":    "API_ERROR",
			"message": "Failed to generate sentence",
		}
	default:
		return map[string]any{
			"code":    "UNKNOWN",
			"message": "An unexpected error occurred",
		}
	}
}

var errQuotaExceeded = errors.New("QUOTA_EXCEEDED")

// premiumDailyLimitReason は premium が1日の LLM 生成本数
// （quota.PremiumDailyLLMSentences）に達したときの理由コード。
const premiumDailyLimitReason = "PREMIUM_DAILY_LIMIT"

var errPremiumDailyLimit = errors.New("QUOTA_EXCEEDED: " + premiumDailyLimitReason)

// premiumLLMSentencesTodayField は premium が今日 LLM で作った例文の本数。
const premiumLLMSentencesTodayField = "premium_llm_sentences_today"

// topicParam は生成パラメータで指定されたテーマ（空白は除く）。
func topicParam(params map[string]any) string {
	topic, _ := params["topic"].(string)
	return strings.TrimSpace(topic)
}

// premiumLLMBudget は premium が今日あと LLM で作れる本数。free は nil（LLM の
// 作り直しをしないので数えない）。
func premiumLLMBudget(userData map[string]any, usePremiumSpec bool) *int {
	if !usePremiumSpec {
		return nil
	}
	left := max(quota.PremiumDailyLLMSentences-intValue(userData[premiumLLMSentencesTodayField]), 0)
	return &left
}

var errGenerationInProgress = errors.New("GENERATION_IN_PROGRESS")

// generationLeaseDuration は例文生成 lease の有効期限。
//
// インスタンスが落ちて defer の解放が走らなかった場合、次に生成できるまでの
// ロックアウト時間がそのままこの値になる。守る処理より十分長く、かつ無駄に
// 長くない値にする。現在の関数タイムアウトは generateThaiSentence が 120 秒、
// 同じ lease を取る resetLearningData が 60 秒なので、余裕を 60 秒足して 3 分。
// 関数タイムアウトを伸ばすときはここも一緒に見直すこと。
const generationLeaseDuration = 3 * time.Minute

// requestedSetSize はクライアントが求める本数。
//
// 旧クライアントは count を送らないので1本（従来どおり）。上限は
// そのユーザーのセット本数（sentence.SetSizeFor）で、これを超える値を
// 送られても増やさない。入門者はここで2〜4本に縮む。
//
// 数を読むのに callable.Int を使うこと。Flutter の Firebase SDK は Dart の
// int を protobuf の Int64 ラッパー
// （{"@type":".../google.protobuf.Int64Value","value":5}）に包んで送るので、
// Firestore 用の intValue では map のまま読めず、常に既定値へ落ちる
// （vocabtest.go の Answers と同じ理由）。
func requestedSetSize(params, userData map[string]any) int {
	count, ok := callable.Int(params["count"])
	if !ok || count < 1 {
		return 1
	}
	return min(count, sentence.SetSizeFor(userData))
}

// firstSetParam は「端末に例文が1つも無い」ときだけアプリが付ける目印。
const firstSetParam = "first_set"

// isFirstSet は初めて使う人の最初の1セットか。
//
// 目印だけでは決めない。再インストールや別端末でも端末は空になるので、
// サーバー側でもまだ一度も生成していないことを確かめる。
func isFirstSet(params, userData map[string]any) bool {
	// 生成パラメータはアプリ側で文字列の map なので "true" で届く。
	flag, _ := params[firstSetParam].(string)
	return flag == "true" && sentence.NeverGenerated(userData)
}

// needsFirstSetResend は、最初の1セットを保存したのにアプリが持っていないか。
// まとめクイズまで進んだ人には届いているので、終えたセットを出し直さない。
func needsFirstSetResend(params, userData map[string]any) bool {
	flag, _ := params[firstSetParam].(string)
	return flag == "true" && sentence.InFirstSet(userData) &&
		intValue(userData["quiz_generated_count"]) == 0
}

// committedFirstSet は、保存まで済んだのにアプリへ届かなかった最初の1セットを返す。
//
// 応答の途中で通信が切れると、アプリの端末は空のままなので、もう一度目印を付けて
// 頼んでくる。新しく作ると最初の1セットを飛ばして無料枠も減るため、同じ例文を返す。
// 当てはまらない・読めないときは nil（いつもどおり作る）。
func committedFirstSet(
	ctx context.Context, userRef *firestore.DocumentRef, params, userData map[string]any,
) []*sentence.Sentence {
	if !needsFirstSetResend(params, userData) {
		return nil
	}
	docs, err := userRef.Collection("sentences").Documents(ctx).GetAll()
	if err != nil {
		log.Printf("committed_first_set_unavailable uid=%s error=%v", userRef.ID, err)
		return nil
	}
	for _, doc := range docs {
		data := doc.Data()
		// 配信の例文と、消した例文は除く。
		if daily, _ := data["daily"].(bool); daily {
			continue
		}
		if deleted, _ := data["deleted"].(bool); deleted {
			continue
		}
		s, err := sentence.FromDoc(doc.Ref.ID, data)
		if err != nil {
			log.Printf("committed_first_set_unreadable uid=%s error=%v", userRef.ID, err)
			return nil
		}
		s.FirstSet = true
		return []*sentence.Sentence{s}
	}
	return nil
}

func runGenerateThaiSentence(
	ctx context.Context, auth *callable.Auth, params map[string]any, l lang.Lang,
	logData map[string]any, start time.Time,
) ([]*sentence.Sentence, error) {
	uid := auth.UID
	db, err := fbapp.Firestore(ctx)
	if err != nil {
		return nil, err
	}
	userRef := db.Collection("users").Doc(uid)

	userData := map[string]any{}
	if snap, err := userRef.Get(ctx); err == nil && snap.Exists() {
		userData = snap.Data()
	}

	// 主経路は onUserCreate トリガーだが、doc 欠損（トリガー失敗・削除済み・
	// トリガー導入前ユーザー）のまま生成されると remaining_sentences=0 で
	// QUOTA_EXCEEDED になる。ここで冪等に初期クォータを付与して自己回復する。
	//
	// doc の有無ではなくクォータフィールドの有無で判定すること。孤児doc掃除
	// （dailyBatch）で doc が消えた後、updateUvm 等が merge=True でクイズ系
	// フィールドだけの部分docを作り直すケースがあり、doc は存在するのに
	// クォータだけ無い状態で永久に QUOTA_EXCEEDED になる。
	if _, ok := userData["remaining_sentences"]; !ok {
		initial, err := ensureUserQuota(ctx, db, userRef)
		if err != nil {
			return nil, err
		}
		for k, v := range initial {
			userData[k] = v
		}
	}

	// 旧アプリの新規ユーザーにだけ、これまでのプレミアム体験を配る
	// （legacyTrialGrant のコメント）。
	clientUsesStoreTrial, _ := params["store_trial_paywall"].(bool)
	if needsLegacyTrial(userData, clientUsesStoreTrial) {
		granted, err := grantLegacyTrial(
			ctx, db, userRef, time.Now(), clientUsesStoreTrial,
		)
		if err != nil {
			return nil, err
		}
		for k, v := range granted {
			userData[k] = v
		}
	}

	// 実効プレミアム（課金 premium・体験トライアル・猶予期間・反映待ちの購入）
	// なら premium ロジック（テーマ選択・premiumプロンプト・語彙上限なし）で出す。
	// 判定は premium.IsEffectivePremium に集約する。配信（deliverDailySentence）・
	// クイズ・語彙テストと同じ関数を通し、経路ごとに権利の解釈がずれないようにする。
	// クライアントの申告（premium_trial）は見ない。
	usePremiumSpec := premium.IsEffectivePremium(userData, time.Now())

	// premium（トライアル含む）は回数を消費しない。例文は静的コーパスから出す
	// ようになり 1 本あたりの限界コストがほぼ 0 なので、残数を見る意味が無い。
	// free だけが remaining_sentences（残りセット数）で絞られる。
	if resent := committedFirstSet(ctx, userRef, params, userData); resent != nil {
		logData["source"] = "first_set_resent"
		logData["success"] = true
		return resent, nil
	}

	// 初めて使う人の最初の1セット（1本）は、free の枠に数えない。
	firstSet := isFirstSet(params, userData)
	remaining := intValue(userData["remaining_sentences"])
	if !usePremiumSpec && !firstSet && remaining <= 0 {
		logData["error"] = "QUOTA_EXCEEDED"
		logData["remainingSentences"] = remaining
		log.Printf("Quota exceeded: %s", logJSON(logData))
		return nil, errQuotaExceeded
	}
	// premium は LLM で作った本数だけを数え、1日の上限で止める。セット1回で
	// 数本ぶん越えることはあるが、費用の上限としてはそれで足りる。
	if llmToday := intValue(userData[premiumLLMSentencesTodayField]); usePremiumSpec &&
		llmToday >= quota.PremiumDailyLLMSentences {
		logData["error"] = premiumDailyLimitReason
		logData["llmSentencesToday"] = llmToday
		log.Printf("Premium daily limit: %s", logJSON(logData))
		return nil, errPremiumDailyLimit
	}

	// クォータ消費前の LLM 呼び出しを同一ユーザーが並行実行できないよう、
	// Firestore 上の期限付き lease でインスタンスをまたいで直列化する。
	leaseToken, err := acquireGenerationLease(ctx, db, userRef)
	if err != nil {
		return nil, err
	}
	defer releaseGenerationLease(ctx, db, userRef, leaseToken)

	estimatedVocab := intValue(userData["estimated_vocab"])
	if !usePremiumSpec {
		estimatedVocab = min(estimatedVocab, uvm.FreeTierMaxVocab)
	}

	freqRank, err := uvm.GetFreqRank(ctx, fbapp.ProjectID())
	if err != nil {
		return nil, err
	}

	producer, err := newProducer(ctx)
	if err != nil {
		return nil, err
	}

	// free の枠はセット数で数えるので、本数は残りに関係なく1セットぶん作る。
	count := requestedSetSize(params, userData)
	if firstSet {
		count = sentence.FirstSetSize
	}

	// free はテーマ指定を受けないので、ヒアリングの用途に合うテーマの在庫を先に出す。
	var preferredTopics map[string]bool
	if !usePremiumSpec {
		preferredTopics = sentence.InterviewGoalTopicSet(userData)
	}

	generationParams := effectiveGenerationParams(params, usePremiumSpec)
	if topic, _ := generationParams["topic"].(string); sentence.GreetingGenerationStopped(userData, topic) {
		delete(generationParams, "topic")
	}

	produced, err := producer.ProduceBatch(ctx, db, freqRank, sentence.ProduceRequest{
		UID:             uid,
		PreferredTopics: preferredTopics,
		Params:          generationParams,
		UsePremiumSpec:  usePremiumSpec,
		EstimatedVocab:  estimatedVocab,
		TestedVocab:     intValue(userData["vocab_test_vocab"]),
		Lang:            l,
		// LLM 生成分を1回判定し、不合格の文はセットから外す（待ち時間 +0.5 秒前後）。
		QualityCheck: generationQualityCheck(),
		UnseenOnly:   sentence.UsesUnseenOnly(userData),
		LLMBudget:    premiumLLMBudget(userData, usePremiumSpec),
		// テーマを指定した premium だけ、同じ文が続いたら別の場面で作り直す。
		RegenerateRepeated: usePremiumSpec && topicParam(generationParams) != "",
	}, count)
	if err != nil {
		return nil, err
	}
	if len(produced) == 0 { // CacheOnly=false では起きない
		return nil, errors.New("sentence generation returned nothing")
	}

	logData["requestedCount"] = count
	logData["firstSet"] = firstSet
	logData["generatedCount"] = len(produced)
	logData["uvmWords"] = len(produced[0].TargetWords)
	logData["chosenTopic"] = produced[0].ChosenTopic
	if produced[0].FromCache {
		logData["source"] = "cached"
	}
	logData["success"] = true
	logData["processingTimeMs"] = int(time.Since(start).Milliseconds())

	// 語彙スコアの同期はレスポンスを待たせない。ただし返す前に必ず合流する
	// （Python 版のスレッドと同じ）。露出の P 微増（KeyWordExposureStep）が
	// この同期に入らず次の同期へずれることはあるが、答えた証拠（evidence）は
	// 露出では動かないので、スコアへの影響はその幅に収まる。
	var wg sync.WaitGroup
	wg.Add(1)
	go func() {
		defer wg.Done()
		// 最新の実効権利を読み、真のfreeだけを従来どおり100語上限にする。
		uvm.SyncEstimatedVocab(ctx, db, uid, freqRank)
	}()

	if err := commitSentences(ctx, db, userRef, produced, usePremiumSpec, l,
		sentence.SupportsViewTracking(userData), firstSet); err != nil {
		log.Printf("Failed to save sentence to Firestore: %v", err)
		wg.Wait()
		return nil, err
	}
	// 露出は保存できてから記録する。保存に失敗した語まで既出にすると、例文が
	// 無いのに新しい例文の対象から外れる（出し直しにもまとめクイズにも出ない）。
	for _, p := range produced {
		registerSentenceExposure(ctx, db, uid, p)
	}

	sentences := make([]*sentence.Sentence, len(produced))
	for i, p := range produced {
		p.Sentence.TargetWords = p.TargetWords
		sentences[i] = p.Sentence
	}

	wg.Wait()
	return sentences, nil
}

// registerSentenceExposure は例文の key_word の露出を UVM に記録する
// （sentence_handlers.py:_register_sentence_exposure:151）。
//
// 記録するのは key_word だけ。例文にたまたま含まれた語は P も last_seen も
// 動かさない（last_seen は key_word にした日とクイズに答えた日）。
func registerSentenceExposure(
	ctx context.Context, db *firestore.Client, uid string, produced *sentence.Produced,
) {
	exposed := uvm.ExposedWords(produced.Sentence.BreakdownWords(), produced.TargetWords)
	if len(exposed) == 0 {
		return
	}
	if err := uvm.RegisterExposure(ctx, db, uid, exposed, produced.TargetWords); err != nil {
		log.Printf("register_sentence_exposure failed: %v", err)
	}
}

// commitSentences はセット全部の保存とクォータ消費を 1 トランザクションで行う
// （sentence_handlers.py:_commit_sentences_transaction:296）。
//
// クォータは本数ぶん消費する。トランザクション内で残りが足りなければ
// 全部やめる（部分的に書いて部分的に課金する状態を作らない）。
func commitSentences(
	ctx context.Context, db *firestore.Client, userRef *firestore.DocumentRef,
	produced []*sentence.Produced, usePremiumSpec bool, l lang.Lang,
	trackViewed, firstSet bool,
) error {
	refs := make([]*firestore.DocumentRef, len(produced))
	docs := make([]map[string]any, len(produced))
	for i, p := range produced {
		refs[i] = userRef.Collection("sentences").NewDoc()
		docs[i] = p.Sentence.BuildSentenceDoc(sentence.DocMeta{
			KeyWord:        p.TargetWords[0],
			UsePremiumSpec: usePremiumSpec,
			Lang:           l,
			FromCache:      p.FromCache,
			TrackViewed:    trackViewed,
			Quality:        p.Quality,
			// 出し直しは元の登場回数 +1、それ以外は 1。
			AppearanceCount: p.AppearanceCount(),
		})
		if p.Reuse != nil && p.Reuse.Favorite {
			docs[i]["favorite"] = true
		}
	}

	committedAsFirstSet := false
	if err := db.RunTransaction(ctx, func(ctx context.Context, tx *firestore.Transaction) error {
		snap, err := tx.Get(userRef)
		userData := map[string]any{}
		if err == nil && snap.Exists() {
			userData = snap.Data()
		}
		// 最新の doc で確かめ直す。同時に2回頼まれても、枠に数えないのは1回だけ。
		firstSet := firstSet && sentence.NeverGenerated(userData)
		committedAsFirstSet = firstSet
		consumeQuota := !usePremiumSpec && !firstSet
		if consumeQuota && intValue(userData["remaining_sentences"]) < 1 {
			return errQuotaExceeded
		}
		for i, ref := range refs {
			if err := tx.Set(ref, docs[i]); err != nil {
				return err
			}
		}
		updates := sentenceCommitUpdate(userData, len(refs), consumeQuota)
		if firstSet {
			updates = append(updates, firestore.Update{
				Path: sentence.FirstSetSizeField, Value: sentence.FirstSetSize})
		}
		if n := llmProducedCount(produced); usePremiumSpec && n > 0 {
			updates = append(updates, firestore.Update{
				Path: premiumLLMSentencesTodayField, Value: firestore.Increment(n)})
		}
		return tx.Update(userRef, updates)
	}); err != nil {
		return err
	}

	// 保存できた doc ID をレスポンスへ載せる。クライアントはこれをローカルの
	// 主キーにし、読んだ例文へ既読（viewed）を書き戻す宛先にする。
	for i, p := range produced {
		p.Sentence.ID = refs[i].ID
		p.Sentence.FirstSet = committedAsFirstSet
	}
	queueSavedSentences(ctx, db, refs, docs)

	// 出し直した既出例文は、元の doc を新しい doc で置き換える。
	for _, p := range produced {
		if p.Reuse != nil {
			retireSentences(ctx, db, userRef, p.Reuse.Replaces, p.Reuse.Expired)
		}
	}
	return nil
}

// retireSentences は置き換えられた例文 doc に削除印を付け、猶予を過ぎた doc を消す。
//
// 削除印は洗い替え（purgeUnreadDeliveredSets）と同じ形で、端末は差分同期で
// 手元の例文を消す。失敗しても新しい例文は保存済みなのでログだけ残す
// （同じ文の doc が残るだけで、次に出し直すときにまた対象になる）。
func retireSentences(
	ctx context.Context, db *firestore.Client, userRef *firestore.DocumentRef,
	replaces, expired []string,
) {
	if len(replaces) == 0 && len(expired) == 0 {
		return
	}
	col := userRef.Collection("sentences")
	bw := db.BulkWriter(ctx)
	for _, id := range replaces {
		if _, err := bw.Update(col.Doc(id), []firestore.Update{
			{Path: "deleted", Value: true},
			{Path: "purged_at", Value: firestore.ServerTimestamp},
			{Path: "updated_at", Value: firestore.ServerTimestamp},
		}); err != nil {
			log.Printf("retire_sentences: 削除印に失敗 uid=%s: %v", userRef.ID, err)
		}
	}
	for _, id := range expired {
		if _, err := bw.Delete(col.Doc(id)); err != nil {
			log.Printf("retire_sentences: 削除に失敗 uid=%s: %v", userRef.ID, err)
		}
	}
	bw.End()
	log.Printf("retire_sentences: uid=%s marked=%d removed=%d", userRef.ID, len(replaces), len(expired))
}

// llmProducedCount はセットのうち LLM で新しく作った本数。キャッシュから出した文と
// 既出例文の出し直しは費用がかからないので数えない。
func llmProducedCount(produced []*sentence.Produced) int {
	n := 0
	for _, p := range produced {
		if !p.FromCache && p.Reuse == nil {
			n++
		}
	}
	return n
}

// sentenceCommitUpdate は例文コミット時の users ドキュメント更新内容
// （sentence_handlers.py:_build_sentence_commit_update:277）。
//
// consumeQuota が false（premium・トライアル・最初の1セット）のときは remaining_sentences を
// 触らない。free は本数によらず1セットで1減らす（remaining_sentences はセット数）。
// 生成本数の記録（sentence_generated_count）は tier によらず残す。
func sentenceCommitUpdate(
	userData map[string]any, count int, consumeQuota bool,
) []firestore.Update {
	updates := []firestore.Update{
		{Path: "daily_sentence_generated", Value: true},
		{Path: "last_active_at", Value: firestore.ServerTimestamp},
		{Path: "last_sentence_generated_at", Value: firestore.ServerTimestamp},
		{Path: "sentence_generated_count", Value: firestore.Increment(count)},
	}
	if consumeQuota {
		updates = append(updates,
			firestore.Update{Path: "remaining_sentences", Value: firestore.Increment(-1)})
	}
	if _, ok := userData["first_generated_at"]; !ok {
		updates = append(updates,
			firestore.Update{Path: "first_generated_at", Value: firestore.ServerTimestamp})
	}
	if sentence.UsesUnseenOnly(userData) {
		updates = append(updates, firestore.Update{Path: sentence.LastSetSizeField, Value: count})
	}
	return updates
}

// ensureUserQuota は users/{uid} に初期クォータを冪等に付与し、その内容を返す
// （sentence_handlers.py:_ensure_user_quota:317）。
//
// onUserCreate トリガー（JS）と同じ初期値を使う。merge なので、万一トリガーと
// 競合しても既存フィールドを壊さない。値は quota パッケージで一元管理。
//
// 新規は free で始まる。プレミアム体験はストアの無料トライアルへ移した
// （1.4.13〜）。旧アプリ向けの体験は初回生成で grantLegacyTrial が配る。
func ensureUserQuota(
	ctx context.Context, db *firestore.Client, userRef *firestore.DocumentRef,
) (map[string]any, error) {
	initial := map[string]any{
		"remaining_sentences":      quota.FreeDailySentences,
		"remaining_quizzes":        quota.FreeDailyQuizzes,
		"daily_sentence_generated": false,
	}
	result := initial
	created := false
	err := db.RunTransaction(ctx, func(ctx context.Context, tx *firestore.Transaction) error {
		created = false
		result = initial
		snap, err := tx.Get(userRef)
		if err == nil && snap.Exists() {
			if _, ok := snap.Data()["remaining_sentences"]; ok {
				result = snap.Data()
				return nil
			}
		} else if err != nil && !isNotFoundErr(err) {
			return err
		}
		created = true
		return tx.Set(userRef, initial, firestore.MergeAll)
	})
	if err != nil {
		return nil, err
	}
	if created {
		log.Printf("Initial quota set (fallback) for user %s", userRef.ID)
	}
	return result, nil
}

// storeTrialAppVersion はストアの無料トライアルへ移った最初の版。
// これより前の版はオンボーディングの末尾で「プレミアムを2日間おためし」と
// 案内するので、その人にはサーバーの体験を配らないと案内が嘘になる。
var storeTrialAppVersion = [3]int{1, 4, 13}

// needsLegacyTrial は旧アプリの新規ユーザーで、まだ体験を配っていないか。
//
// 体験はもともと onUserCreate で配っていたが、その時点ではまだ版が分からない
// （app_version はアプリの起動時に書かれる）。旧アプリはオンボーディングの
// 直後に必ず例文を生成するので、初回生成で配れば案内と中身が一致する。
//
//   - 体験を一度も持っていない（premium_trial_expires_at が無い）
//   - まだ一度も生成していない（体験導入前からの既存ユーザーを除く）
//   - 新クライアントの store_trial_paywall 申告が無い
//   - 保存済みの版が 1.4.13 未満か、記録が無い（旧アプリ）
//
// app_version の書き込みは起動時の非同期処理なので、それだけで判定すると
// 新アプリの初回生成が先に着いたときに旧2日体験を誤付与する。
func needsLegacyTrial(userData map[string]any, clientUsesStoreTrial bool) bool {
	if clientUsesStoreTrial {
		return false
	}
	if _, ok := userData["premium_trial_expires_at"]; ok {
		return false
	}
	if _, ok := userData["first_generated_at"]; ok {
		return false
	}
	version, _ := userData["app_version"].(string)
	return appVersionBefore(version, storeTrialAppVersion)
}

// appVersionBefore は version（"1.4.12" 形式）が min より前か。
// 読めない値は前（旧アプリ）とみなす。
func appVersionBefore(version string, min [3]int) bool {
	parts := strings.Split(strings.TrimSpace(version), ".")
	if len(parts) != 3 {
		return true
	}
	for i, part := range parts {
		n, err := strconv.Atoi(part)
		if err != nil {
			return true
		}
		if n != min[i] {
			return n < min[i]
		}
	}
	return false
}

// grantLegacyTrial は旧アプリの新規ユーザーにプレミアム体験を配る。
// 以前 onUserCreate が入れていたのと同じ値。同時に呼ばれても二重に延ばさない。
func grantLegacyTrial(
	ctx context.Context, db *firestore.Client, userRef *firestore.DocumentRef, now time.Time,
	clientUsesStoreTrial bool,
) (map[string]any, error) {
	grant := map[string]any{
		// 体験中は premium と同じ回数を出す。
		"remaining_sentences": quota.PremiumDailySentences,
		"remaining_quizzes":   quota.PremiumDailyQuizzes,
		// 期限はクォータのリセット境界（JST 0:00）に揃える。premium パッケージと同じ規則。
		"premium_trial_expires_at": time.UnixMilli(
			premium.TrialExpiresAtMsFrom(now.UnixMilli(), quota.PremiumTrialDays)).UTC(),
		// 旧クライアント（〜1.3.15）がテーマを消さないための凍結値。減らさない。
		"premium_trial_remaining": quota.PremiumTrialSentences,
	}
	result := map[string]any{}
	err := db.RunTransaction(ctx, func(ctx context.Context, tx *firestore.Transaction) error {
		result = map[string]any{}
		snap, err := tx.Get(userRef)
		if err != nil && !isNotFoundErr(err) {
			return err
		}
		if err == nil && snap.Exists() &&
			!needsLegacyTrial(snap.Data(), clientUsesStoreTrial) {
			return nil
		}
		result = grant
		return tx.Set(userRef, grant, firestore.MergeAll)
	})
	if err != nil {
		return nil, err
	}
	if len(result) > 0 {
		log.Printf("Legacy premium trial granted for user %s", userRef.ID)
	}
	return result, nil
}

func acquireGenerationLease(
	ctx context.Context, db *firestore.Client, userRef *firestore.DocumentRef,
) (string, error) {
	return acquireOperationLease(ctx, db, userRef, "sentence", generationLeaseDuration)
}

func acquireOperationLease(
	ctx context.Context, db *firestore.Client, userRef *firestore.DocumentRef,
	operation string, duration time.Duration,
) (string, error) {
	lockRef := userRef.Collection("generation_locks").Doc(operation)
	token := userRef.Collection("generation_locks").NewDoc().ID
	now := time.Now().UTC()
	err := db.RunTransaction(ctx, func(ctx context.Context, tx *firestore.Transaction) error {
		snap, err := tx.Get(lockRef)
		if err == nil && snap.Exists() {
			expiresAt, _ := snap.Data()["expires_at"].(time.Time)
			if expiresAt.After(now) {
				return errGenerationInProgress
			}
		} else if err != nil && !isNotFoundErr(err) {
			return err
		}
		return tx.Set(lockRef, map[string]any{
			"token": token, "expires_at": now.Add(duration),
		})
	})
	return token, err
}

func releaseGenerationLease(
	ctx context.Context, db *firestore.Client, userRef *firestore.DocumentRef, token string,
) {
	releaseOperationLease(ctx, db, userRef, "sentence", token)
}

func releaseOperationLease(
	ctx context.Context, db *firestore.Client, userRef *firestore.DocumentRef,
	operation, token string,
) {
	cleanupCtx, cancel := context.WithTimeout(context.WithoutCancel(ctx), 5*time.Second)
	defer cancel()
	lockRef := userRef.Collection("generation_locks").Doc(operation)
	if err := db.RunTransaction(cleanupCtx, func(ctx context.Context, tx *firestore.Transaction) error {
		snap, err := tx.Get(lockRef)
		if isNotFoundErr(err) {
			return nil
		}
		if err != nil {
			return err
		}
		if current, _ := snap.Data()["token"].(string); current != token {
			return nil
		}
		return tx.Delete(lockRef)
	}); err != nil {
		log.Printf("generation lease release failed uid=%s: %v", userRef.ID, err)
	}
}

// effectiveGenerationParams は生成条件として LLM へ渡すパラメータを整える
// （sentence_handlers.py:_effective_generation_params:131）。
//
// テーマはクライアントの指定をそのまま使う。ヒアリング（interview.goal）
// からの決定も端末側で行う。free は自動選択に固定する。
func effectiveGenerationParams(params map[string]any, isPremium bool) map[string]any {
	out := map[string]any{}
	// プロンプトへ入る値はサーバー定義の選択肢だけを通す。未知キーや自由入力を
	// そのままコピーすると、premium の topic 経由で指示を注入できる。
	if isPremium {
		if topic, ok := params["topic"].(string); ok && generationTopicAllowed(topic) {
			out["topic"] = topic
		}
	}
	if frame, ok := params["timeFrame"].(string); ok &&
		slices.Contains(sentence.TimeFrames, frame) {
		out["timeFrame"] = frame
	}
	// 旧クライアント互換。現在の生成コアはこの2項目をプロンプトに使わないが、
	// 整形結果の契約は維持する。制御文字を含む自由入力は落とす。
	for _, key := range []string{"style", "emotion"} {
		if value, ok := params[key].(string); ok && len(value) <= 64 &&
			!strings.ContainsAny(value, "\r\n") {
			out[key] = value
		}
	}
	return out
}

func generationTopicAllowed(topic string) bool {
	if topic == "" || slices.Contains(sentence.Topics, topic) {
		return true
	}
	// まとめたテーマ（タイ暮らし・タイ旅行）。中身への解決は選定側で行う。
	if _, ok := sentence.TopicGroups[topic]; ok {
		return true
	}
	for _, configured := range sentence.Topics {
		if head, _, ok := strings.Cut(configured, "（"); ok && topic == head {
			return true
		}
	}
	return false
}

// translationAPIKeySecret は訳の専用キー。判定用の openai-api-key は権限を
// Decisions に絞ったまま使うので分ける。
const translationAPIKeySecret = "openai-translation-api-key"

// newTranslator は訳を作るクライアント（gpt-6-luna、推論なし）。
// キーが無い環境では nil を返し、訳も例文と同じ Gemini で作る。
func newTranslator(ctx context.Context) sentence.Generator {
	key, err := secrets.Get(ctx, translationAPIKeySecret)
	if err != nil {
		log.Printf("訳の専用キーが無いので Gemini で訳す: %v", err)
		return nil
	}
	return &llm.Client{
		OpenAIKey:          strings.TrimSpace(key),
		Provider:           "openai",
		MaxTokens:          1024,
		OpenAIModelPremium: envOr("TRANSLATION_MODEL", "gpt-6-luna"),
	}
}

// sharedCorpus と sharedTable は例文のバンクと場面合致の表。newProducer はリクエストごとに
// 呼ばれるので、インスタンスで1つを使い回す（以前は毎回読み直していた。2026-12-21）。
var sharedCorpus = sync.OnceValue(func() *sentence.CorpusBank {
	return &sentence.CorpusBank{ProjectID: fbapp.ProjectID(), CheckEvery: corpusCheckEvery}
})

var sharedTable = &themeshots.TableCache{}

// corpusCheckEvery はプールの更新（dailyBatch・cmd/poolreview）が届くまでの最長の間。
const corpusCheckEvery = time.Minute

// newProducer は生成コアに必要な依存を組み立てる。
func newProducer(ctx context.Context) (*sentence.Producer, error) {
	provider := strings.ToLower(envOr("SENTENCE_PROVIDER", "gemini"))

	// Python は使うプロバイダーのキーだけを遅延取得する。両方まとめて取ると、
	// openai を使っていない環境で openai-api-key シークレットが無いだけで
	// 生成が落ちる。
	geminiKey, err := secrets.Get(ctx, "gemini-api-key")
	if err != nil {
		return nil, fmt.Errorf("SECRET_MANAGER_ERROR: %w", err)
	}
	openAIKey := ""
	if provider == "openai" {
		openAIKey, err = secrets.Get(ctx, "openai-api-key")
		if err != nil {
			return nil, fmt.Errorf("SECRET_MANAGER_ERROR: %w", err)
		}
	}

	client := &llm.Client{
		OpenAIKey:          openAIKey,
		GeminiKey:          geminiKey,
		Provider:           provider,
		MaxTokens:          apiMaxTokens,
		OpenAIModel:        envOr("OPENAI_MODEL", "gpt-5.6-luna"),
		OpenAIModelPremium: envOr("OPENAI_MODEL_PREMIUM", "gpt-5.6-luna"),
		GeminiModel:        envOr("GEMINI_MODEL", "gemini-3.1-flash-lite"),
		GeminiModelPremium: envOr("GEMINI_MODEL_PREMIUM", "gemini-3.1-flash-lite"),
	}

	store := embeddings.Default
	// 参考例文はプロンプトの断片、まとめたテーマの解決（free）、premium の
	// 場面合致（テーマ・場面・ショットを選定時に決める）に使う。
	// 場面・BL の雰囲気回の作品・解説文の例文を、学習語に合うかで選ぶ（nil なら一様）。
	asker := newDecisionsAsker(ctx)
	shots := &themeshots.Builder{Ctx: ctx, Scenes: store, Tables: store, Table: sharedTable, Fit: asker}
	return &sentence.Producer{
		// 判定器が作れなくても生成は止めない（判定なしで動く）。
		Checker: newQualityChecker(ctx),
		Selector: &sentence.TargetWordSelector{
			Session: &uvm.SessionSelector{Emb: store},
			Groups:  shots,
			Scenes:  shots,
			// 場面合致の候補に、学習語がその場面で自然に使えるかの点を付けて選ぶ。
			Fit: newSceneFitter(asker),
		},
		// free・premium とも静的コーパス＋プールから出す。無い語だけ Service（LLM）へ落ちる。
		// free 例文バンク（FreeBank）は 2026-11-17 に使うのをやめた。
		Corpus: sharedCorpus(),
		// バンクの在庫が既出だった語も LLM 生成へ落とす（同じ文を二度出さない）。
		History: &sentence.FirestoreHistory{},
		// 既出例文の出し直しは、確認で直した文があればそちらを出す。
		Fixes: poolreview.FixedTexts{},
		Service: &sentence.Service{
			Gen:        client,
			Translator: newTranslator(ctx),
			Resolver:   &sentence.Resolver{SubThemes: store},
			Drama:      &bldrama.Builder{Ctx: ctx, Shots: store, Fit: asker, Ranker: store},
			Shots:      shots,
		},
	}, nil
}

// apiMaxTokens は constants.API_MAX_TOKENS。
const apiMaxTokens = 8192

func envOr(key, fallback string) string {
	if v := strings.TrimSpace(os.Getenv(key)); v != "" {
		return v
	}
	return fallback
}

// intValue は Firestore から返る数値（int64 / float64）を int に落とす。
func intValue(v any) int {
	switch n := v.(type) {
	case int64:
		return int(n)
	case int:
		return n
	case float64:
		return int(n)
	case string:
		if i, err := strconv.Atoi(n); err == nil {
			return i
		}
	}
	return 0
}

// logJSON は Python の print(f"...: {log_data}") 相当。dict の repr ではなく
// JSON にする（Cloud Logging で構造化して読めるように）。
func logJSON(data map[string]any) string {
	b, err := json.Marshal(data)
	if err != nil {
		return fmt.Sprintf("%v", data)
	}
	return string(b)
}

// generationQualityCheck は通常生成で生成直後の品質判定を行うか。
// SENTENCE_QUALITY_CHECK=0 で止められる（Jev 障害時・待ち時間が問題になったときの逃げ道）。
func generationQualityCheck() bool {
	return envOr("SENTENCE_QUALITY_CHECK", "1") != "0"
}
