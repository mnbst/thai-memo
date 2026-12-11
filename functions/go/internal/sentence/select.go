package sentence

import (
	"context"
	"errors"
	"fmt"
	"log"
	"math"
	"math/rand"
	"slices"
	"sync"
	"time"

	"cloud.google.com/go/firestore"

	"github.com/mnbst/thai-memo/functions/go/internal/appver"
	"github.com/mnbst/thai-memo/functions/go/internal/themefit"
	"github.com/mnbst/thai-memo/functions/go/internal/uvm"
)

// TopicChoice はターゲット語の選定前に決まるテーマの扱い。
type TopicChoice struct {
	// Topic は確定したテーマ。空なら key_word から自動選択する。
	Topic string
	// Pool は自動選択の候補。nil なら全テーマから選ぶ。
	Pool []string
	// Slots は premium おまかせの枠ごとのテーマ（Pool から一様に選んだもの）。
	// i 番目の語はテーマ指定 Slots[i] と同じ扱いで選ぶ。
	Slots []string
}

// GreetingStopMinVersion はあいさつの新規生成を止める最初のアプリ版。テーマ選択と
// ヒアリングからあいさつを外した版で、これより前のアプリには従来どおり生成する。
var GreetingStopMinVersion = [3]int{1, 4, 29}

// GreetingGenerationStopped は topic があいさつで、その新規生成を止めるユーザーか。
// 止めたときはテーマ未指定として扱う（プール・バンクから出るのは止めない）。
func GreetingGenerationStopped(userData map[string]any, topic string) bool {
	return topic != "" && CanonicalTopic(topic) == Topics[0] && appver.AtLeast(userData, GreetingStopMinVersion)
}

// omakaseGreetingMaxVocab 以上の語彙では、おまかせの候補からあいさつを外す。
const omakaseGreetingMaxVocab = 100

// OmakaseTopicPool はテーマ未指定（おまかせ）で選ぶテーマの候補を語彙でゲートして返す。
//
// あいさつ（Topics[0]）は語彙 omakaseGreetingMaxVocab 未満の入門者にだけ残す。それ以上では
// あいさつに関係の無い学習語と組むと「こんにちは。昨日のことは秘密です。」のような文に
// なりやすい（2026-11-06）。テーマとして指定されたときは語彙によらず従来どおり生成する。
func OmakaseTopicPool(estimatedVocab int) []string {
	pool := slices.Clone(Topics)
	if estimatedVocab >= omakaseGreetingMaxVocab {
		pool = slices.DeleteFunc(pool, func(t string) bool { return t == Topics[0] })
	}
	return GateTopicsForVocab(pool, estimatedVocab)
}

// ChooseTopic は語彙レベルに応じたテーマ候補を作り、free では 1 つに決める
// （sentence_service.py:select_uvm_target_words:294 の前半）。
//
// 候補プールは free / premium 共通（TOPICS を TOPIC_MIN_VOCAB でゲート）。
// 違うのは選び方だけで、free はここで一様抽選、premium は選定時に枠ごとに一様抽選
// する（SelectTargetWords。場面合致が無ければ embedding で key_word に最も近いテーマ）。
//
// 2026-08-14 実測: free の旧プール4件で find_best_topic を使うと BLドラマが
// 82.7%。テーマ embedding は語彙全体への平均類似度に差があり、重心の高い BL が
// 全語で argmax になる。BL は刺さる層には強いが大半には刺さらないので、
// free は分布を均等にする。
//
// 推し活は premium だけのテーマなので、free の抽選からは外す。
func ChooseTopic(
	topic string, isPremium bool, estimatedVocab int,
	randFloat func() float64, randIntn func(int) int,
) TopicChoice {
	if topic != "" {
		return TopicChoice{Topic: topic}
	}
	pool := OmakaseTopicPool(estimatedVocab)
	if isPremium {
		return TopicChoice{Pool: pool}
	}
	if randFloat() < FreeBLTopicRate {
		// BL は語彙ゲートの対象で free（vocab は 100 でキャップ）には
		// ほぼ出ない。刺さる層向けにレベルと無関係で一定確率だけ混ぜる。
		return TopicChoice{Topic: BLTopic}
	}
	var rest []string
	for _, t := range pool {
		if t != BLTopic && t != OshiTopic {
			rest = append(rest, t)
		}
	}
	if len(rest) == 0 {
		// ゲートで BL しか残らないレベルはテーマ無しで LLM に委ねる。
		return TopicChoice{}
	}
	return TopicChoice{Topic: rest[randIntn(len(rest))]}
}

// ResolveInterviewTopic はヒアリングの goal からテーマを 1 つ選ぶ
// （sentence_service.py:resolve_interview_topic:281）。
//
// 未回答（旧クライアント）や未知の goal では空を返し、従来どおり
// key_word 起点の自動選出に任せる。候補が複数あるものは毎回引き直す。
func ResolveInterviewTopic(userData map[string]any, randIntn func(int) int) string {
	// Python は isinstance(interview, dict) を見る。Go では型アサーションが
	// 失敗しても nil map になり、そこからの読み出しはゼロ値になるので、
	// この分岐を外しても結果は変わらない（残しているのは意図を示すため）。
	interview, ok := userData["interview"].(map[string]any)
	if !ok {
		return ""
	}
	goal, _ := interview["goal"].(string)
	// INTERVIEW_GOAL_TOPICS の値は必ず 1 件以上あるので、len(...) == 0 に
	// なるのは goal が未知（map ミス）のときだけ。
	candidates := InterviewGoalTopics[goal]
	if appver.AtLeast(userData, GreetingStopMinVersion) {
		candidates = slices.DeleteFunc(slices.Clone(candidates), func(t string) bool { return t == Topics[0] })
	}
	if len(candidates) == 0 {
		return ""
	}
	return candidates[randIntn(len(candidates))]
}

// InterviewGoalTopicSet はヒアリングの goal に当たる個別テーマの集合を返す。
// まとめたテーマ（タイ旅行・タイ暮らし）は中身へ広げる。free バンクで用途に
// 合う文を先に出すのに使う。未回答・未知の goal では nil。
// freeGoalTopicExcludes の個別テーマは外す。
func InterviewGoalTopicSet(userData map[string]any) map[string]bool {
	interview, _ := userData["interview"].(map[string]any)
	goal, _ := interview["goal"].(string)
	candidates := InterviewGoalTopics[goal]
	if len(candidates) == 0 {
		return nil
	}
	set := map[string]bool{}
	for _, t := range candidates {
		if members, ok := TopicGroups[t]; ok {
			for _, m := range members {
				set[m] = true
			}
			continue
		}
		set[t] = true
	}
	for _, t := range freeGoalTopicExcludes[goal] {
		delete(set, t)
	}
	return set
}

// freeGoalTopicExcludes は free の用途テーマから外す個別テーマ（goal ごと）。
// タイ旅行の天気は premium の場面判定のため TopicGroups に残すが、free バンクでは
// 「毎朝空を見ます」のような旅先で使わない文が1本目に並んでいた（2026-11-17）。
var freeGoalTopicExcludes = map[string][]string{
	"travel": {Topics[8]},
}

// GroupResolver はまとめたテーマ（TopicGroups）を、語に合う中身の個別テーマへ
// 解決する。実装は themeshots.Builder（語に近い参考例文の場面から決める）。
// 決められなければ "" を返す。
type GroupResolver interface {
	ResolveGroup(group, word string) string
}

// TargetWordSelector はターゲット語の選定に必要な依存をまとめる。
type TargetWordSelector struct {
	// Session は uvm 側の選定。Rand と Emb はここで注入する。
	Session *uvm.SessionSelector
	// Rand はテーマ抽選に使う。nil なら共有の乱数源。
	Rand *rand.Rand
	// Groups はまとめたテーマの解決に使う。nil か "" なら中身から一様に選ぶ。
	Groups GroupResolver
	// Scenes は premium の場面合致（SceneMatch）。nil なら premium も free と同じ
	// 従来の選び方（FindBestTopic・ResolveGroup）になる。
	Scenes SceneMatcher
	// Fit は場面の候補に点を付ける。nil か Scenes が SceneCandidates でなければ
	// 点を付けず、PickScene で一様に選ぶ。
	Fit SceneFitter
	// FitMin は場面を使う点の下限。0 なら SceneFitMin（cmd/sample で比べる用）。
	FitMin float64
}

// 場面合致の閾値。z は、語と場面（またはショット）の類似度を、語彙全体との
// 類似度の平均・標準偏差で標準化した値。prod の埋め込み・rank 3464 までの語で
// 7パターンを比べて決めた（2026-10-20）。
const (
	// SceneZOmakase は旧おまかせ（全テーマの場面からテーマも決めた）の場面 z。
	// おまかせは枠ごとにテーマを先に決めるようにしたので、今は照合表の検査だけで使う。
	SceneZOmakase = 3.0
	// SceneZPinned はテーマ指定の場面 z（テーマごとの値は sceneZPinnedByTopic）。
	// テーマは決まっているので合う語の数を優先する。
	SceneZPinned = 2.0
	// ShotZ はショット単体の z。場面の重心だけだと、雰囲気は近いのに参考になる
	// 文が1つも無い場面が残る。ショット単位だけで選ぶと綴りの一致による誤爆が
	// 半分ほど混ざった（มีด→値段を聞く）。
	ShotZ = 3.5
	// ShotZShotFirst は ShotFirstTopics をテーマ指定したときのショット z。場面では絞らない。
	// 場面 z は場面ごとに上位数%しか通らないので、合う語の数は場面の数に比例し、場面の
	// 少ないテーマは語彙の数%しか合わなかった（推し活 12場面で 1〜3000位の145語）。
	// 場面 z の下限（1.0）を残しても、落ちる語の7割は良い語で誤爆を選んで落とせて
	// いなかったので、ショットだけで比べる（推し活 145→611語、2026-10-27）。
	ShotZShotFirst = 4.0
)

// ShotFirstTopics は場面が少なく、テーマ指定では場面で絞らずショットだけで比べるテーマ。
// 推し活・天気・伝統（8〜12場面）と家族（15場面。ショットだけで 183→623語）。
// 場面の多いテーマ（仕事・食べ物・BL）は増える語が少なく、誤爆（BL の性的な語など）が
// 目立つので入れない。おまかせはテーマを場面で決めるので対象外。
// 趣味・推し活は物語のショットで場面が増えたので外した。ショットだけだと綴りの一致
// （พัด→ฟาด、หลุมศพ→หลุม）が混ざった（趣味は半分ほど 2026-10-29、推し活は
// ショットだけで増える語の合わない率 10%、2026-10-30）。伝統も物語のショットで
// 場面で絞るほうが多く付くようになったので外した（46.8% 対 44.9%、2026-10-30）。
var ShotFirstTopics = map[string]bool{
	Topics[4]: true, Topics[8]: true,
}

// sceneZPinnedByTopic はテーマ指定の場面 z を SceneZPinned から変えるテーマ。
// 場面 z 1.5〜2.0 の帯で付くショットを Codex に判定させ、合わない率が 2.5 以上
// （8〜15%）と同じくらいのテーマはゆるめ、高いテーマは残した（恋愛・趣味・仕事 13〜17%、
// 推し活 7%、BL 35%）。合わないショットでも例文はほぼ崩れなかった（12語中1語が誤用、2026-10-30）。
var sceneZPinnedByTopic = map[string]float64{
	Topics[14]: 1.5, Topics[9]: 1.5, Topics[3]: 1.5, OshiTopic: 1.5, Topics[12]: 1.5,
	BLTopic: 2.5,
}

// SceneThresholds は topic の場面 z とショット z の閾値を返す。
// テーマ指定（minSceneZ == SceneZPinned）は ShotFirstTopics なら場面で絞らず（-Inf）、
// ほかは sceneZPinnedByTopic の値にする。
func SceneThresholds(topic string, minSceneZ float64) (sceneZ, shotZ float64) {
	if minSceneZ != SceneZPinned {
		return minSceneZ, ShotZ
	}
	if ShotFirstTopics[topic] {
		return math.Inf(-1), ShotZShotFirst
	}
	if z, ok := sceneZPinnedByTopic[topic]; ok {
		return z, ShotZ
	}
	return minSceneZ, ShotZ
}

// ScenePick は場面合致で選んだテーマ・場面・ショット。
type ScenePick struct {
	Topic  string
	Scene  string
	ShotID string
}

// SceneMatcher は語に合う場面を選ぶ。実装は themeshots.Builder。
type SceneMatcher interface {
	// PickScene は topics の場面のうち、場面 z ≥ minSceneZ で、場面内に
	// ショット z ≥ ShotZ の文があるものから、テーマ → 場面 → ショットの順に
	// 一様に選ぶ（閾値はテーマごとに SceneThresholds で決める）。合う場面が無ければ false。
	PickScene(word string, topics []string, minSceneZ float64) (ScenePick, bool)
	// HasScene は PickScene が選べる場面があるかだけを返す（抽選しない）。
	HasScene(word string, topics []string, minSceneZ float64) bool
}

// SceneCandidates は場面合致を通った候補を複数返せる SceneMatcher（themeshots.Builder）。
// 候補は PickScene と同じ選び方で、場面を戻さずに引いた順。
type SceneCandidates interface {
	PickScenes(word string, topics []string, minSceneZ float64, n int) []ScenePick
	PickScenesExcept(
		word string, topics []string, minSceneZ float64, used map[string]bool, unknown, n int,
	) []ScenePick
	// UsesScene は topic の回を medium で作るとき、場面のショットを使うか。
	// 媒体の例文がある媒体では場面を使わない（ShotSection が先に媒体の例文を返す）。
	UsesScene(topic, medium string) bool
}

// SceneFitter は場面の候補ごとに、語がその場面で自然に使えるかの点（0〜1）を返す。
// 実装は themeshots.FitScorer（Gemini Decisions）。
type SceneFitter interface {
	SceneFit(ctx context.Context, word string, picks []ScenePick) ([]float64, error)
}

// 場面の候補の採点（Fit）の決まり。
//
// 埋め込みの足切りを通っても、学習語がその場面に合わない回がショット付きの 11% あり、
// 生成はその 7割で場面に残ったまま語を押し込んだ（確認待ち731件、2026-11-28）。
// 候補を数個引いて点を付け、いちばん高い場面を使う。閾値で切るだけだと合う組も
// 巻き込む（0.2 未満で合う組の 16%）が、別の合う場面が選ばれるだけなので害が小さい。
const (
	// SceneFitCandidates は点を付ける候補の数（並列に聞く）。
	// 3 → 6（2026-12-05）。prod の語×テーマ 300組で、グレーの帯（0.2〜0.4）で選ぶ回 21.7%→19.3%・
	// 場面なし 21.3%→19.0%、場面の偏りは変わらず、待ち p95 475ms、1語 約$0.00014。
	// 足切りを通る場面が3つ以下の語が 63% あり、効くのは残りの語だけ。
	SceneFitCandidates = 6
	// SceneFitMin はこれ未満の場面を使わない点。全候補が下回ればショットを付けない
	// （雰囲気の数文で作る）。891組で、合わない組の 74%・合う組の 16% が下回る。
	SceneFitMin = 0.2
	// SceneFitTimeout は採点を待つ上限。1回 0.35〜0.52秒（並列6つで p95 0.48秒）。
	// 超えたら従来どおり1つ目の候補（PickScene と同じ分布）を使う。
	SceneFitTimeout = 1500 * time.Millisecond
)

// SceneExcluder は使った場面を除いて選べる SceneMatcher（themeshots.Builder）。
type SceneExcluder interface {
	// PickSceneExcept は used の場面を除いて PickScene と同じく選ぶ。unknown は
	// 場面の記録が無い既存の文の数で、残る場面がそれより多いときだけ選ぶ。
	PickSceneExcept(
		word string, topics []string, minSceneZ float64, used map[string]bool, unknown int,
	) (ScenePick, bool)
}

// freshSceneSelector は作り直し（RegenerateAppearances）の語と場面を決められる選定。
type freshSceneSelector interface {
	FreshSceneTarget(word, topic string, used map[string]bool, unknown int) (TargetWord, bool)
}

// FreshSceneTarget は指定テーマで、その語の例文がまだ使っていない場面の
// TargetWord を返す。場面合致が無い・使っていない場面が無いなら false。
func (s *TargetWordSelector) FreshSceneTarget(
	word, topic string, used map[string]bool, unknown int,
) (TargetWord, bool) {
	ex, ok := s.Scenes.(SceneExcluder)
	if !ok || topic == "" {
		return TargetWord{}, false
	}
	var pick ScenePick
	medium := ""
	if c, ok := s.fitter(); ok {
		cands := c.PickScenesExcept(word, pinnedTopics(topic), SceneZPinned, used, unknown, SceneFitCandidates)
		var keep []ScenePick
		keep, medium = s.sceneMedium(c, cands, word, "")
		// 合う場面が残らなければ作り直さない（使っていない場面の無い語と同じ扱い）。
		// 媒体の例文で作る回も、場面を変えて作り直す意味が無いので作り直さない。
		pick = s.chooseScenes(context.Background(), [][]ScenePick{keep}, []string{word})[0]
		if pick.ShotID == "" {
			return TargetWord{}, false
		}
	} else {
		var ok bool
		pick, ok = ex.PickSceneExcept(word, pinnedTopics(topic), SceneZPinned, used, unknown)
		if !ok {
			return TargetWord{}, false
		}
	}
	tw := TargetWord{Word: word, Topic: pick.Topic, Matched: true, ShotID: pick.ShotID, Medium: medium}
	if len(TopicGroups[topic]) > 0 {
		tw.Group = topic
	}
	return tw, true
}

// ErrNoTargetWords は UVM から 1 語も選べなかったとき
// （sentence_service.py:require_target_words:346 の RuntimeError）。
var ErrNoTargetWords = errors.New("No target words selected from UVM")

// TargetWord は選定した key_word と、その語に割り当てるテーマ。
//
// テーマを語ごとに持たせるのは、1回の選定で複数本まとめて作る（5本セット）
// ときに、セット全部が1テーマに揃わないようにするため。
type TargetWord struct {
	Word  string
	Topic string
	// Group は頼まれたのがまとめたテーマのときその値。Topic は中身の1つに
	// 解決済み。キャッシュを引くとき、Topic に無ければ Group の他の中身も見る。
	Group string
	// Matched は場面合致で選んだ語（premium）。ShotID が空ならショットを付けない。
	Matched bool
	ShotID  string
	// Medium は選定時に決めた媒体。空なら生成時に引く。場面の候補を採点する回は、
	// 場面を使う媒体かを先に見るため選定時に決め、生成でも同じ媒体を使う。
	Medium string

	// sceneLinked は場面合致でショット（または媒体の例文）が付いた語。keepThemeWords が見る。
	sceneLinked bool
	// sceneCands はまだ採点していない場面の候補。在庫から出す語は採点しないよう、
	// LLM で作ると決まってから ScoreScenes で採点して ShotID を決める。
	sceneCands []ScenePick
}

// ThemeSpareWords はテーマ指定の回に、差し替え用に多めに引く語の数。
// 場面に結び付かずテーマにも合わない語（themefit）を落とした穴をこれで埋める。
const ThemeSpareWords = 3

// keepThemeWords は場面合致のあと、テーマに合わない語を外す。
//
//	テーマ指定 : 場面に結び付いた語と、テーマに合う語（themefit）を先頭から count 本。
//	             足りなければ外した語で埋める（例文が欠けるよりよい）。まとめたテーマで
//	             場面の無い語は、中身のうち合うテーマに付け替える
//	おまかせ   : 枠のテーマに合わない語はテーマを外し、LLM に任せる（語は落とさない）
//
// テーマ指定の回で、語を無理にテーマへ入れた文が出た（เล่นงาน × 買い物 →
// 財布を擬人化した文、2026-12-02）。場面に結び付いた語は場面で自然に作れるので見ない。
func keepThemeWords(out []TargetWord, choice TopicChoice, count int) []TargetWord {
	if choice.Topic == "" {
		for i := range out {
			tw := &out[i]
			if tw.sceneLinked || tw.Topic == "" || themefit.Fits(tw.Word, []string{tw.Topic}) {
				continue
			}
			log.Printf("テーマに合わない語のテーマを外す word=%s topic=%s", tw.Word, tw.Topic)
			tw.Topic = ""
		}
		return out
	}
	allowed := pinnedTopics(choice.Topic)
	var keep, drop []TargetWord
	for _, tw := range out {
		if tw.sceneLinked {
			keep = append(keep, tw)
			continue
		}
		if tw.Group != "" {
			// 場面の無い語は中身から一様に引いたテーマなので、合うテーマへ付け替える。
			if !themefit.Fits(tw.Word, []string{tw.Topic}) {
				for _, m := range allowed {
					if themefit.Fits(tw.Word, []string{m}) {
						tw.Topic = m
						break
					}
				}
			}
		}
		if themefit.Fits(tw.Word, []string{tw.Topic}) {
			keep = append(keep, tw)
		} else {
			drop = append(drop, tw)
		}
	}
	for _, tw := range drop {
		log.Printf("テーマに合わない語を外す word=%s topic=%s", tw.Word, tw.Topic)
	}
	if len(keep) < count {
		log.Printf("テーマに合う語が足りない。合わない語で埋める keep=%d count=%d", len(keep), count)
		keep = append(keep, drop[:min(len(drop), count-len(keep))]...)
	}
	return keep[:min(len(keep), count)]
}

// SelectTargetWords はテーマを決めたうえで UVM からターゲット語を選ぶ
// （sentence_service.py:select_uvm_target_words + require_target_words）。
//
// count 本まとめて引ける。GetSessionWords はプールから外しながら引くので、
// 1回の呼び出しで返る語は重複しない。逆に呼び出しをまたぐ排他は無いので、
// セットを作るときは分けずにここで count 本を引くこと。
//
// テーマの決め方は ChooseTopic に従う。
//
//	テーマ指定あり : 指定値。全部の語が同じテーマ
//	free おまかせ  : 一様抽選で1つ。全部の語が同じテーマ
//	premium おまかせ: 枠ごとに一様抽選（重ならないように）。枠ごとにテーマ指定と同じ選び方
//
// premium（場面合致あり）はテーマに合う語を先に選ぶ。free は語をテーマで絞らない。
// premium おまかせは以前、語を先に選んで全テーマの場面からテーマを決めていたが、
// 参考文の多いテーマへ偏った（頻度上位5000語で BL 29%・テーマ無し 18%、
// 宗教・礼儀・学校・あいさつは各1%未満）。枠ごとにテーマを先に決めると、帯の未出
// 15語でも無作為テーマに合う語がある枠が 94%（旧の合う語 82%）だった（2026-10-30）。
func (s *TargetWordSelector) SelectTargetWords(
	ctx context.Context, db *firestore.Client, freqRank uvm.FreqRank,
	uid string, params map[string]any,
	maxVocab *int, count int, isPremium bool, estimatedVocab *int,
	testedVocab int,
) ([]TargetWord, error) {
	return s.selectTargetWords(ctx, db, freqRank, uid, params,
		maxVocab, count, isPremium, estimatedVocab, testedVocab, false)
}

// SelectUnseenTargetWords は SelectTargetWords の未出語だけ版。帯に未出語が無ければ
// ErrNoTargetWords を返す。
func (s *TargetWordSelector) SelectUnseenTargetWords(
	ctx context.Context, db *firestore.Client, freqRank uvm.FreqRank,
	uid string, params map[string]any,
	maxVocab *int, count int, isPremium bool, estimatedVocab *int,
	testedVocab int,
) ([]TargetWord, error) {
	return s.selectTargetWords(ctx, db, freqRank, uid, params,
		maxVocab, count, isPremium, estimatedVocab, testedVocab, true)
}

func (s *TargetWordSelector) selectTargetWords(
	ctx context.Context, db *firestore.Client, freqRank uvm.FreqRank,
	uid string, params map[string]any,
	maxVocab *int, count int, isPremium bool, estimatedVocab *int,
	testedVocab int, unseenOnly bool,
) ([]TargetWord, error) {
	vocab := 0
	if estimatedVocab != nil {
		vocab = *estimatedVocab
	}
	choice := ChooseTopic(strParam(params, "topic"), isPremium, vocab, s.float64n, s.intn)

	req := uvm.SessionRequest{
		UID:            uid,
		Topic:          choice.Topic,
		Count:          count,
		MaxVocab:       maxVocab,
		TopicsPool:     choice.Pool,
		EstimatedVocab: estimatedVocab,
		TestedVocab:    testedVocab,
		UnseenOnly:     unseenOnly,
	}
	// free は従来どおり（テーマは一様抽選、場面は themeshots の z 重み）。
	matched := isPremium && s.Scenes != nil
	if matched {
		if choice.Topic != "" {
			allowed := pinnedTopics(choice.Topic)
			req.Prefer = func(w string) bool {
				return s.Scenes.HasScene(w, allowed, SceneZPinned) || themefit.Fits(w, allowed)
			}
			// 場面に結び付かずテーマにも合わない語は使わない（keepThemeWords）。差し替え用に多めに引く。
			req.Count = count + ThemeSpareWords
		} else {
			choice.Slots = s.omakaseTopics(choice.Pool, count)
			req.PreferEach = make([]func(string) bool, len(choice.Slots))
			for i, topic := range choice.Slots {
				allowed := []string{topic}
				req.PreferEach[i] = func(w string) bool {
					return s.Scenes.HasScene(w, allowed, SceneZPinned) || themefit.Fits(w, allowed)
				}
			}
			req.SkipTopicMatch = true
		}
	}

	words, topic, err := s.Session.GetSessionWords(ctx, db, freqRank, req)
	if err != nil {
		return nil, err
	}
	if len(words) == 0 {
		return nil, ErrNoTargetWords
	}
	if matched {
		return keepThemeWords(s.assignScenes(ctx, words, choice, strParam(params, "medium")), choice, count), nil
	}

	out, err := assignTopics(ctx, words, topic, choice, s.Session.Emb)
	if err != nil {
		return nil, err
	}
	for i := range out {
		s.resolveGroup(&out[i])
	}
	return out, nil
}

// resolveGroup はまとめたテーマを、語に合う中身の個別テーマへ置き換える。
// まとめたテーマでなければ何もしない。
func (s *TargetWordSelector) resolveGroup(tw *TargetWord) {
	members := TopicGroups[tw.Topic]
	if len(members) == 0 {
		return
	}
	tw.Group = tw.Topic
	if s.Groups != nil {
		if t := s.Groups.ResolveGroup(tw.Group, tw.Word); t != "" {
			tw.Topic = t
			return
		}
	}
	tw.Topic = members[s.intn(len(members))]
}

// pinnedTopics は指定テーマの場面を探す範囲。まとめたテーマは中身すべて。
func pinnedTopics(topic string) []string {
	if members := TopicGroups[topic]; len(members) > 0 {
		return members
	}
	return []string{topic}
}

// assignScenes は premium の語ごとに場面合致でテーマとショットを決める。
//
//	テーマ指定 : 指定テーマ（まとめたテーマは中身）の場面から。合わなければ
//	             ショット無しで指定テーマのまま（まとめたテーマは中身から一様）。
//	             生成時にテーマのショットを雰囲気として付ける（BL を除く）
//	おまかせ   : 枠ごとのテーマ（choice.Slots）をテーマ指定と同じ扱いにする。
//	             枠の無い語（Slots が足りない）は Pool の場面から選び、合わなければ
//	             テーマも空にして LLM に候補から選ばせる
//
// Fit があれば語ごとに候補を SceneFitCandidates 個引き、点のいちばん高い場面にする
// （chooseScenes）。抽選は語の順に先に済ませ、採点だけを全語まとめて並列に聞く。
// 媒体もここで決め（medium が空なら抽選）、場面を使わない媒体の回は採点しない。
//
// 採点はここでは、結果で語の扱いが変わる語（needsFitNow）だけにする。残りは候補を
// sceneCands に持たせ、在庫に無く LLM で作ると決まってから ScoreScenes で採点する
// （在庫から出す語の採点は使われず、費用だけかかっていた。2026-12-09）。
func (s *TargetWordSelector) assignScenes(
	ctx context.Context, words []string, choice TopicChoice, medium string,
) []TargetWord {
	out := make([]TargetWord, len(words))
	cands, fit := s.fitter()
	var all [][]ScenePick
	if fit {
		all = make([][]ScenePick, len(words))
	}
	for i, w := range words {
		tw := TargetWord{Word: w, Topic: choice.Topic, Matched: true}
		topics, minZ := choice.Pool, SceneZOmakase
		if choice.Topic == "" && i < len(choice.Slots) {
			tw.Topic = choice.Slots[i]
			topics, minZ = []string{tw.Topic}, SceneZPinned
		} else if choice.Topic != "" {
			topics, minZ = pinnedTopics(choice.Topic), SceneZPinned
			if members := TopicGroups[choice.Topic]; len(members) > 0 {
				tw.Group = choice.Topic
				tw.Topic = members[s.intn(len(members))]
			}
		}
		if fit {
			cs := cands.PickScenes(w, topics, minZ, SceneFitCandidates)
			all[i], tw.Medium = s.sceneMedium(cands, cs, w, medium)
			if len(cs) > 0 && len(all[i]) == 0 {
				// 媒体の例文で作る。場面は使わないので採点せず、テーマだけ従来の1つ目に揃える。
				tw.Topic = cs[0].Topic
			}
		} else if pick, ok := s.Scenes.PickScene(w, topics, minZ); ok {
			tw.Topic, tw.ShotID = pick.Topic, pick.ShotID
			tw.sceneLinked = true
		}
		out[i] = tw
	}
	if fit {
		now := make([][]ScenePick, len(words))
		for i, cs := range all {
			if needsFitNow(words[i], i, choice) {
				now[i] = cs
			} else {
				out[i].sceneCands = cs
			}
		}
		s.applyScenes(ctx, out, now)
	}
	return out
}

// needsFitNow は採点の結果が在庫を引く前に要る語か。keepThemeWords は場面の付かない語を
// テーマ（themefit）で見て外す・テーマを外すので、テーマに合わない語は先に採点する。
// 枠の無いおまかせの語は採点した場面でテーマが決まり、在庫もそのテーマで引くので先に採点する。
func needsFitNow(word string, i int, choice TopicChoice) bool {
	switch {
	case choice.Topic != "":
		return !themefit.Fits(word, pinnedTopics(choice.Topic))
	case i < len(choice.Slots):
		return !themefit.Fits(word, []string{choice.Slots[i]})
	default:
		return true
	}
}

// ScoreScenes は採点を後回しにした語（sceneCands）の場面を採点して決める。
// LLM で作る語だけに呼ぶ。在庫から出す語は採点しない。
func (s *TargetWordSelector) ScoreScenes(ctx context.Context, tws []TargetWord) {
	if s.Fit == nil {
		return
	}
	cands := make([][]ScenePick, len(tws))
	for i := range tws {
		cands[i], tws[i].sceneCands = tws[i].sceneCands, nil
	}
	s.applyScenes(ctx, tws, cands)
}

// applyScenes は cands[i]（tws[i] の候補）を採点し、選んだ場面を tws[i] に付ける。
func (s *TargetWordSelector) applyScenes(ctx context.Context, tws []TargetWord, cands [][]ScenePick) {
	if !slices.ContainsFunc(cands, func(cs []ScenePick) bool { return len(cs) > 0 }) {
		return
	}
	words := make([]string, len(tws))
	for i := range tws {
		words[i] = tws[i].Word
	}
	for i, pick := range s.chooseScenes(ctx, cands, words) {
		if pick.ShotID != "" {
			tws[i].Topic, tws[i].ShotID = pick.Topic, pick.ShotID
			tws[i].sceneLinked = true
		}
	}
}

// sceneMedium は語 word の候補の回の媒体を決め（medium が空なら1つ目の候補のテーマで
// mediumFor）、その媒体で場面を使う候補だけを返す。候補が無ければ媒体も決めない（生成時に引く）。
func (s *TargetWordSelector) sceneMedium(c SceneCandidates, cs []ScenePick, word, medium string) ([]ScenePick, string) {
	if len(cs) == 0 {
		return nil, medium
	}
	if medium == "" {
		medium = mediumFor(word, cs[0].Topic, s.intn)
	}
	var keep []ScenePick
	for _, p := range cs {
		if c.UsesScene(p.Topic, medium) {
			keep = append(keep, p)
		}
	}
	return keep, medium
}

// fitter は場面の候補に点を付けられるときの候補の出し手を返す。
func (s *TargetWordSelector) fitter() (SceneCandidates, bool) {
	if s.Fit == nil {
		return nil, false
	}
	c, ok := s.Scenes.(SceneCandidates)
	return c, ok
}

// chooseScenes は語ごとの候補（cands[i] は words[i] の候補）に点を付け、語ごとに
// 使う場面を返す。点は全語まとめて並列に聞き、SceneFitTimeout で打ち切る。
//
//	採点できた   : 点のいちばん高い候補。SceneFitMin 未満しか無ければゼロ値（ショットなし）
//	採点に失敗   : 1つ目の候補（PickScene と同じ分布の従来の選び方）
//	候補が無い   : ゼロ値
func (s *TargetWordSelector) chooseScenes(ctx context.Context, cands [][]ScenePick, words []string) []ScenePick {
	ctx, cancel := context.WithTimeout(ctx, SceneFitTimeout)
	defer cancel()
	out := make([]ScenePick, len(cands))
	var wg sync.WaitGroup
	for i, cs := range cands {
		if len(cs) == 0 {
			continue
		}
		wg.Add(1)
		go func() {
			defer wg.Done()
			scores, err := s.Fit.SceneFit(ctx, words[i], cs)
			if err != nil || len(scores) != len(cs) {
				log.Printf("場面の採点に失敗。1つ目の候補を使う word=%s: %v", words[i], err)
				out[i] = cs[0]
				return
			}
			best := -1
			for j, v := range scores {
				if v >= s.fitMin() && (best < 0 || v > scores[best]) {
					best = j
				}
			}
			if best >= 0 {
				out[i] = cs[best]
			}
			log.Printf("場面の採点 word=%s scores=%v chose=%q", words[i], fmtScores(cs, scores), out[i].ShotID)
		}()
	}
	wg.Wait()
	return out
}

func (s *TargetWordSelector) fitMin() float64 {
	if s.FitMin > 0 {
		return s.FitMin
	}
	return SceneFitMin
}

// fmtScores はログ用に「ショットID=点」を並べる。
func fmtScores(cs []ScenePick, scores []float64) []string {
	out := make([]string, len(cs))
	for i, c := range cs {
		out[i] = fmt.Sprintf("%s=%.2f", c.ShotID, scores[i])
	}
	return out
}

// assignTopics は選定した語にテーマを割り当てる。
//
// テーマが選定前に確定していれば（テーマ指定あり / free おまかせ）全部そのテーマ。
// 確定していなければ（premium おまかせ）語ごとに embedding で決める。
// GetSessionWords が決めるのは 1 本目ぶんだけなので、2 本目以降をここで埋める。
func assignTopics(
	ctx context.Context, words []string, firstTopic string,
	choice TopicChoice, emb uvm.TopicEmbedder,
) ([]TargetWord, error) {
	out := make([]TargetWord, len(words))
	for i, w := range words {
		out[i] = TargetWord{Word: w, Topic: firstTopic}
	}
	if choice.Topic != "" || emb == nil {
		return out, nil
	}
	for i := 1; i < len(out); i++ {
		topic, err := emb.FindBestTopic(
			ctx, out[i].Word, choice.Pool, uvm.TopicMatchTopK, uvm.TopicMatchThreshold)
		if err != nil {
			return nil, err
		}
		// 閾値未達は "" のまま。LLM にテーマを委ねる（1 本目と同じ扱い）。
		out[i].Topic = topic
	}
	return out, nil
}

func (s *TargetWordSelector) float64n() float64 {
	if s.Rand != nil {
		return s.Rand.Float64()
	}
	return rand.Float64()
}

// omakaseTopics は premium おまかせの枠ごとのテーマ。pool から一様に、重ならない
// ように count 個選ぶ（pool より多ければ一巡してから重ねる）。
func (s *TargetWordSelector) omakaseTopics(pool []string, count int) []string {
	if len(pool) == 0 {
		pool = Topics
	}
	out := make([]string, 0, count)
	for len(out) < count {
		rest := append([]string(nil), pool...)
		for len(rest) > 0 && len(out) < count {
			i := s.intn(len(rest))
			out = append(out, rest[i])
			rest = append(rest[:i], rest[i+1:]...)
		}
	}
	return out
}

func (s *TargetWordSelector) intn(n int) int {
	if s.Rand != nil {
		return s.Rand.Intn(n)
	}
	return rand.Intn(n)
}
