package sentence

import (
	"context"
	"log"
	"math/rand"
	"strings"
	"time"

	"cloud.google.com/go/firestore"
	"google.golang.org/api/iterator"

	"github.com/mnbst/thai-memo/functions/go/internal/lang"
	"github.com/mnbst/thai-memo/functions/go/internal/uvm"
)

const (
	// MinSetSize はセットの最低本数。1本だとまとめクイズが出ない（BeginnerMinSetSize）。
	MinSetSize = BeginnerMinSetSize
	// reuseWordLimit は既出例文を探す語数の上限。例文が見つからない語が続いても
	// 読み取りが増えすぎないようにする。
	reuseWordLimit = 10
	// reuseSentenceLimit は 1 語あたりに読む例文の上限。置き換え済み（削除印つき）の
	// doc も猶予のあいだ同じ語に残るので、そのぶん多めに読む。
	reuseSentenceLimit = 50
	// RetiredSentenceRetention は削除印を付けた doc を物理削除するまでの猶予。
	//
	// 端末は updated_at の差分で例文を取り込むので、doc をいきなり消すと削除が
	// 伝わらず、別端末の履歴・待機列に残り続ける。印を付けて updated_at を進め、
	// 端末が読みに来る時間を置いてから消す。
	RetiredSentenceRetention = 14 * 24 * time.Hour
)

// Reuse は出し直した既出例文が置き換える元の doc。
//
// 出し直しは新しい doc を作る（端末は doc ID を主キーにしていて、同じ ID を
// 更新しても取り込み直さない）。そのままだと同じ文の doc が増え続けるので、
// 元の doc に削除印を付けて 1 文 1 doc に保つ。
type Reuse struct {
	// Replaces は同じ本文の生きている doc（削除印を付ける対象）。
	// 未読の配信 doc は含めない（待機列に載っているセットを欠けさせない）。
	Replaces []string
	// Expired は削除印を付けてから猶予を過ぎた doc（物理削除する対象）。
	Expired []string
	// Favorite は Replaces のどれかがお気に入りか。新しい doc へ引き継ぐ。
	Favorite bool
	// Appearances は出し直す文がこれまでに出た回数（同じ本文の doc の
	// appearance_count の最大。削除印つきも含む）。新しい doc は +1 して書く。
	Appearances int
	// UsedScenes はその語の例文が使った場面（削除印つきも含む）。
	// 作り直し（RegenerateAppearances）で同じ場面を避けるのに使う。
	UsedScenes map[string]bool
	// UnknownScenes はその語の例文のうち、場面の記録が無い文の数（本文で数える）。
	UnknownScenes int
}

// AppearanceCountField は例文 doc の登場回数。出し直すたびに同じ本文の最大値 +1、
// それ以外で作った doc は 1。項目の無い既存の doc は 1 として扱う。
const AppearanceCountField = "appearance_count"

// AppearanceCount は新しい doc に書く登場回数。
func (p *Produced) AppearanceCount() int {
	if p.Reuse != nil {
		return max(p.Reuse.Appearances, 1) + 1
	}
	return 1
}

// appearanceOf は doc の登場回数。項目が無ければ 1。
func appearanceOf(data map[string]any) int {
	switch n := data[AppearanceCountField].(type) {
	case int64:
		return max(int(n), 1)
	case int:
		return max(n, 1)
	case float64:
		return max(int(n), 1)
	}
	return 1
}

// usedScenes はその語の例文が使った場面と、場面の記録が無い文の数を返す。
// 同じ本文の doc（出し直しの新旧）は1文として数える。
func usedScenes(docs []sentenceDoc) (map[string]bool, int) {
	used := map[string]bool{}
	sceneOf := map[string]string{}
	for _, doc := range docs {
		text, _ := doc.Data["thai_text"].(string)
		text = strings.TrimSpace(text)
		if text == "" {
			continue
		}
		scene, _ := doc.Data["scene"].(string)
		if _, seen := sceneOf[text]; !seen || scene != "" {
			sceneOf[text] = scene
		}
	}
	unknown := 0
	for _, scene := range sceneOf {
		if scene == "" {
			unknown++
			continue
		}
		used[scene] = true
	}
	return used, unknown
}

// sentenceDoc は例文 doc と、その ID。
type sentenceDoc struct {
	ID   string
	Data map[string]any
}

// unseenWordSelector は未出語だけの選定と既出例文の取り出しができる WordSelector。
// 実装は TargetWordSelector。
type unseenWordSelector interface {
	WordSelector
	SelectUnseenTargetWords(
		ctx context.Context, db *firestore.Client, freqRank uvm.FreqRank,
		uid string, params map[string]any,
		maxVocab *int, count int, isPremium bool, estimatedVocab *int,
		testedVocab int,
	) ([]TargetWord, error)
	PickReused(
		ctx context.Context, db *firestore.Client, freqRank uvm.FreqRank,
		req ProduceRequest, count int, skip map[string]bool,
	) ([]*Produced, error)
}

// PickReused は帯の既出語から count 本ぶん、本人の過去の例文を選ぶ。skip の語は使わない。
// LLM は呼ばないので生成の失敗に左右されない。
// テーマ指定（req.Params の topic）があれば、そのテーマ（まとめたテーマは中身）で
// 作った例文だけを出し直す。おまかせや前のテーマの文で埋めると、頼まれたテーマと
// 違う文が出る。足りないぶんは呼び出し側がテーマどおりに作る。
func (s *TargetWordSelector) PickReused(
	ctx context.Context, db *firestore.Client, freqRank uvm.FreqRank,
	req ProduceRequest, count int, skip map[string]bool,
) ([]*Produced, error) {
	var maxVocab *int
	if !req.UsePremiumSpec {
		v := uvm.FreeTierMaxVocab
		maxVocab = &v
	}
	words, err := s.Session.ReusableWords(ctx, db, freqRank, uvm.SessionRequest{
		UID:            req.UID,
		MaxVocab:       maxVocab,
		EstimatedVocab: &req.EstimatedVocab,
		TestedVocab:    req.TestedVocab,
	})
	if err != nil {
		return nil, err
	}

	topics := reuseTopicSet(strParam(req.Params, "topic"))
	var out []*Produced
	tried := 0
	for _, word := range words {
		if len(out) >= count || tried >= reuseWordLimit {
			break
		}
		if skip[word] {
			continue
		}
		tried++
		docs, err := keyWordSentenceDocs(ctx, db, req.UID, word)
		if err != nil {
			return out, err
		}
		cached, reuse := pickReusableDoc(docs, req.Lang, topics, s.intn, time.Now())
		if cached == nil {
			continue
		}
		if req.latest != nil {
			if latest := req.latest(ctx, word, cached); latest != nil {
				// 直した文を既に別の doc で受け取っていれば、それも置き換える。
				if strings.TrimSpace(latest.ThaiText) != strings.TrimSpace(cached.ThaiText) {
					reuse.addReplaced(docs, latest.ThaiText)
				}
				cached = latest
			}
		}
		cached.KeyWord = word
		cached.GenerationTier = GenerationTier(req.UsePremiumSpec)
		out = append(out, &Produced{
			Sentence:    cached,
			TargetWords: []string{word},
			FromCache:   true,
			Reuse:       reuse,
		})
	}
	return out, nil
}

// reuseTopicSet は出し直してよい例文のテーマ（正式名）の集合。テーマ指定が無ければ nil。
// まとめたテーマ（TopicGroups）は中身のどれでもよい。
func reuseTopicSet(topic string) map[string]bool {
	if topic == "" {
		return nil
	}
	set := map[string]bool{}
	for _, t := range pinnedTopics(topic) {
		if c := CanonicalTopic(t); c != "" {
			set[c] = true
		} else {
			set[t] = true
		}
	}
	return set
}

// docTopic は例文 doc の context.topic を正式名に戻して返す。訳文の言語の
// ラベルで保存してあっても引ける。記録が無ければ ""。
func docTopic(data map[string]any) string {
	ctx, _ := data["context"].(map[string]any)
	t, _ := ctx["topic"].(string)
	if c := CanonicalTopic(t); c != "" {
		return c
	}
	return strings.TrimSpace(t)
}

func keyWordSentenceDocs(
	ctx context.Context, db *firestore.Client, uid, word string,
) ([]sentenceDoc, error) {
	it := db.Collection("users").Doc(uid).Collection("sentences").
		Where("key_word", "==", word).Limit(reuseSentenceLimit).Documents(ctx)
	defer it.Stop()
	var out []sentenceDoc
	for {
		doc, err := it.Next()
		if err == iterator.Done {
			return out, nil
		}
		if err != nil {
			return nil, err
		}
		out = append(out, sentenceDoc{ID: doc.Ref.ID, Data: doc.Data()})
	}
}

// pickReusableDoc は例文 doc から出し直せるものをランダムに 1 つ選び、それが
// 置き換える元の doc（Reuse）と合わせて返す。
// 消した例文・訳の言語が違う例文は出さない。topics が nil でなければ、
// そのテーマで作った例文だけを候補にする（reuseTopicSet）。
func pickReusableDoc(
	docs []sentenceDoc, l lang.Lang, topics map[string]bool, intn func(int) int, now time.Time,
) (*Sentence, *Reuse) {
	var ok []*Sentence
	reuse := &Reuse{}
	for _, doc := range docs {
		data := doc.Data
		if deleted, _ := data["deleted"].(bool); deleted {
			// 本人が消した例文（purged_at 無し）は端末の削除記録と突き合わせる
			// 材料なので残す。
			if at, has := data["purged_at"].(time.Time); has && now.Sub(at) >= RetiredSentenceRetention {
				reuse.Expired = append(reuse.Expired, doc.ID)
			}
			continue
		}
		if docLang, _ := data["lang"].(string); docLang != "" && docLang != string(l) {
			continue
		}
		if topics != nil && !topics[docTopic(data)] {
			continue
		}
		s, err := FromMap(reusableFields(data))
		if err != nil || strings.TrimSpace(s.ThaiText) == "" || len(s.WordBreakdown) == 0 {
			continue
		}
		s.ID = doc.ID
		ok = append(ok, s)
	}
	if len(ok) == 0 {
		return nil, nil
	}
	if intn == nil {
		intn = rand.Intn
	}
	picked := ok[intn(len(ok))]
	reuse.Appearances = 1
	reuse.UsedScenes, reuse.UnknownScenes = usedScenes(docs)
	reuse.addReplaced(docs, picked.ThaiText)
	// 新しい doc として保存するので、元の ID は持ち越さない。
	picked.ID = ""
	return picked, reuse
}

// addReplaced は本文が thaiText の doc を、出し直しで置き換える対象に加える。
func (reuse *Reuse) addReplaced(docs []sentenceDoc, thaiText string) {
	for _, doc := range docs {
		data := doc.Data
		if text, _ := data["thai_text"].(string); strings.TrimSpace(text) != strings.TrimSpace(thaiText) {
			continue
		}
		// 回数は削除印つきの旧 doc も見る（出し直した直後の新 doc が未読のまま
		// 残っていても、最大値は落ちない）。
		reuse.Appearances = max(reuse.Appearances, appearanceOf(data))
		if deleted, _ := data["deleted"].(bool); deleted {
			continue
		}
		if isUnreadDelivery(data) {
			continue
		}
		reuse.Replaces = append(reuse.Replaces, doc.ID)
		if favorite, _ := data["favorite"].(bool); favorite {
			reuse.Favorite = true
		}
	}
}

// FixedTexts は確認で直した文の記録。実装は poolreview.FixedTexts。
type FixedTexts interface {
	// FixedText は thaiText を直した後の本文を返す。直した記録が無ければ ""。
	FixedText(ctx context.Context, db *firestore.Client, l lang.Lang, thaiText string) (string, error)
}

// pooledTexts は語と本文が一致する文を返す在庫（CorpusBank）。
type pooledTexts interface {
	FindText(ctx context.Context, word string, l lang.Lang, thaiText string) (*Sentence, error)
}

// maxFixHops は直した記録をたどる回数の上限（記録が輪になっても止まる）。
const maxFixHops = 5

// latestPooled は出し直す文 old の、プールにある最新版を返す。無ければ nil（old のまま出す）。
//
// 履歴の doc は生成時の写しなので、プールで直した文も直す前のまま出続ける。
// 同じ本文の在庫（訳・語義だけ直した文）を見て、無ければ確認の記録から直した
// 本文を引く。語・テーマ・場面の一致では探さない（同じ組に別の文があり、
// 無関係の文に差し替わる。2026-12-17 に prod のプールで23組）。
func (p *Producer) latestPooled(
	ctx context.Context, db *firestore.Client, l lang.Lang, word string, old *Sentence,
) *Sentence {
	bank, ok := p.Corpus.(pooledTexts)
	if !ok {
		return nil
	}
	text := strings.TrimSpace(old.ThaiText)
	latest, err := bank.FindText(ctx, word, l, text)
	// 直した文がさらに直されていることがあるので、記録を順にたどる。
	from := old.ThaiText
	for hop := 0; hop < maxFixHops && err == nil && latest == nil && p.Fixes != nil; hop++ {
		var fixed string
		fixed, err = p.Fixes.FixedText(ctx, db, l, from)
		if err != nil || strings.TrimSpace(fixed) == "" || fixed == from {
			break
		}
		latest, err = bank.FindText(ctx, word, l, strings.TrimSpace(fixed))
		from = fixed
	}
	if err != nil {
		log.Printf("produce: 直した文の取得に失敗、履歴の文で出し直す key_word=%s: %v", word, err)
		return nil
	}
	// 頼まれたテーマで選んだ文なので、テーマが変わる差し替えはしない。
	if latest == nil || docTopic(map[string]any{"context": latest.Context}) !=
		docTopic(map[string]any{"context": old.Context}) {
		return nil
	}
	if latest.ShotID == "" {
		// 場面の記録は作り直し（RegenerateAppearances）で使うので落とさない。
		latest.Scene, latest.ShotID = old.Scene, old.ShotID
	}
	if strings.TrimSpace(latest.ThaiText) != text {
		log.Printf("produce: reuse_fixed key_word=%s", word)
	}
	return latest
}

// isUnreadDelivery は配信したがまだ読まれていない doc か。viewed を持たない doc は
// 既読として扱う（既読を書けない版へ配信したぶん）。
func isUnreadDelivery(data map[string]any) bool {
	daily, _ := data["daily"].(bool)
	viewed, has := data["viewed"].(bool)
	return daily && has && !viewed
}

// reusableFields は例文の本文だけを取り出す（既読・お気に入り・セットの情報は持ち越さない）。
func reusableFields(data map[string]any) map[string]any {
	out := map[string]any{}
	for _, key := range []string{
		"thai_text", "pronunciation", "japanese_translation",
		"word_breakdown", "context", "scene", "shot_id",
	} {
		if v, ok := data[key]; ok {
			out[key] = v
		}
	}
	return out
}

// FromDoc は保存済みの例文 doc を、生成直後と同じ形のレスポンスに戻す。
func FromDoc(id string, data map[string]any) (*Sentence, error) {
	s, err := FromMap(reusableFields(data))
	if err != nil {
		return nil, err
	}
	s.ID = id
	s.GenerationTier, _ = data["generation_tier"].(string)
	if keyWord, _ := data["key_word"].(string); keyWord != "" {
		s.TargetWords = []string{keyWord}
	}
	return s, nil
}
