package dailysentence

import (
	"hash/fnv"
	"strings"
	"time"
)

// 通知本文の3行目を「訳」と「使う場面」で出し分け、開封率を比べる A/B テスト。
//
// 群は uid のハッシュで決めるので、同じ人にはいつも同じ形が届く。
// 開封は「次の配信までにアプリを開いた・例文を進めた」で測る（通知タップの記録は無い）。
// 配信のたびに、前回の配信の群と反応を1行ログに残す（scripts/notif_body_experiment.py が集計）。
const (
	NotifBodyExperimentID = "notif_body_2026-12"

	NotifBodyArmMeaning = "meaning" // 従来どおり訳
	NotifBodyArmScene   = "scene"   // 訳の代わりに使う場面

	// NotifBodyABField は直近の配信で実験に入った群を残す users/{uid} のフィールド。
	// 次の配信で反応をログに出したら書き換える（実験に入らなければ消す）。
	NotifBodyABField = "notif_body_ab"

	// 場面は50字まで書かれるが、通知では長いと切れるので詰める。
	sceneMaxRunes = 40
)

// NotifBodyExperimentEnd 以降は全員を従来の訳に戻す（2週間。2027-01-07 0:00 JST）。
var NotifBodyExperimentEnd = time.Date(2027, 1, 6, 15, 0, 0, 0, time.UTC)

// NotifBodyArm は uid の群を返す。実験期間外は空文字。
// FNV-1a 32bit の偶奇で分ける（scripts/notif_body_experiment.py と同じ計算）。
func NotifBodyArm(uid string, now time.Time) string {
	if !now.Before(NotifBodyExperimentEnd) {
		return ""
	}
	h := fnv.New32a()
	h.Write([]byte(uid + ":" + NotifBodyExperimentID))
	if h.Sum32()%2 == 0 {
		return NotifBodyArmMeaning
	}
	return NotifBodyArmScene
}

// UsageScene は例文の使う場面（context.usage_scenarios）を通知用に詰めて返す。
// 無ければ空文字。改行は1行に畳む。
func UsageScene(sentence map[string]any) string {
	ctx, _ := sentence["context"].(map[string]any)
	s, _ := ctx["usage_scenarios"].(string)
	s = strings.Join(strings.Fields(s), " ")
	if r := []rune(s); len(r) > sceneMaxRunes {
		s = string(r[:sceneMaxRunes-1]) + "…"
	}
	return s
}

// NotifBodyRecord は前回の配信で実験に入った記録。
type NotifBodyRecord struct {
	Exp string
	Arm string
	At  time.Time
}

// PrevNotifBodyRecord は users/{uid} に残る前回の記録を返す。
func PrevNotifBodyRecord(userData map[string]any) (NotifBodyRecord, bool) {
	m, _ := userData[NotifBodyABField].(map[string]any)
	exp, _ := m["exp"].(string)
	arm, _ := m["arm"].(string)
	at, ok := asDatetime(m["at"])
	if exp == "" || arm == "" || !ok {
		return NotifBodyRecord{}, false
	}
	return NotifBodyRecord{Exp: exp, Arm: arm, At: at}, true
}

// RespondedSince は at のあとにアプリを開いたか例文を進めたか。
// 配信の段階（EvaluateResponse）が「反応あり」とみなすのと同じ条件。
func RespondedSince(userData map[string]any, at time.Time) bool {
	for _, key := range []string{"last_opened_at", "last_sentence_generated_at"} {
		if t, ok := asDatetime(userData[key]); ok && t.After(at) {
			return true
		}
	}
	return false
}
