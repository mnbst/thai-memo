package dailysentence

import (
	"fmt"
	"strings"

	"github.com/mnbst/thai-memo/functions/go/internal/lang"
)

// 通知タイトルの言語別テンプレート。本文は例文そのもの（タイ文・発音・訳）なので
// 訳文の言語で決まるが、タイトルはサーバー側の文言なのでここで出し分ける。
//
// 「今日のタイ語」は1日1回を思わせ、1日に何度も届く premium の配信と
// 食い違うので使わない。キーワードがあればそれから始める。
var notificationTitle = map[lang.Lang]struct{ plain, wordOnly, withWord string }{
	lang.JA: {"🇹🇭 タイ語の例文", "🇹🇭 %s", "🇹🇭 %s（%s）"},
	lang.EN: {"🇹🇭 Thai practice", "🇹🇭 %s", "🇹🇭 %s (%s)"},
	lang.KO: {"🇹🇭 태국어 예문", "🇹🇭 %s", "🇹🇭 %s (%s)"},
}

// セット配信のときにタイトルへ添える本数。1本目の key_word しか本文に出ないので、
// 「今日は何本届いたか」はここでしか伝わらない。
// 残り本数（withWord）と総数（plain）で数え方が変わることに注意。
var notificationSetSuffix = map[lang.Lang]struct{ plain, withWord string }{
	lang.JA: {" · %d本", " ほか%d本"},
	lang.EN: {" · %d sentences", " +%d more"},
	lang.KO: {" · %d문장", " 외 %d문장"},
}

// BuildNotificationText は通知のタイトルと本文を組み立てる。
//
// タイ文字だけだと何の通知か判別しづらいので、タイトルにキーワードと
// その意味を載せて「新しい例文が届いた」と一目で分かるようにする。
// 本文は タイ文 / 発音 / 訳 の3行。3行は並列な項目ではなく1つの例文の3側面なので、
// 同じ記号を並べず、発音は括弧・訳は矢印で役割を書き分ける。
// 発音が無い例文もあるので行ごとに省く。
// setSize が2以上（5本セット配信）なら本数をタイトルに添える。
// daily_sentence_handlers.py:build_notification_text:219 の移植。
func BuildNotificationText(
	sentence map[string]any, setSize int, l lang.Lang,
) (title, body string) {
	return BuildNotificationTextForArm(sentence, setSize, l, "")
}

// BuildNotificationTextForArm は本文の3行目を A/B テストの群（notif_body_ab.go）で
// 出し分ける。arm が NotifBodyArmScene で使う場面があれば、訳の代わりに場面を出す。
// それ以外（空文字・meaning・場面が無い）は BuildNotificationText と同じ。
func BuildNotificationTextForArm(
	sentence map[string]any, setSize int, l lang.Lang, arm string,
) (title, body string) {
	tmpl, ok := notificationTitle[l]
	if !ok {
		tmpl = notificationTitle[lang.JA]
	}
	suffix, ok := notificationSetSuffix[l]
	if !ok {
		suffix = notificationSetSuffix[lang.JA]
	}

	keyWord := trimmedField(sentence, "key_word")
	meaning := trimmedField(sentence, "key_word_meaning")
	switch {
	case keyWord != "" && meaning != "":
		title = fmt.Sprintf(tmpl.withWord, keyWord, meaning)
	case keyWord != "":
		title = fmt.Sprintf(tmpl.wordOnly, keyWord)
	default:
		title = tmpl.plain
	}
	if setSize > 1 {
		if keyWord != "" {
			title += fmt.Sprintf(suffix.withWord, setSize-1)
		} else {
			title += fmt.Sprintf(suffix.plain, setSize)
		}
	}

	lines := make([]string, 0, 3)
	if thai := trimmedField(sentence, "thai_text"); thai != "" {
		lines = append(lines, thai)
	}
	if pron := trimmedField(sentence, "pronunciation"); pron != "" {
		lines = append(lines, "（"+pron+"）")
	}
	if scene := UsageScene(sentence); arm == NotifBodyArmScene && scene != "" {
		lines = append(lines, "💬 "+scene)
	} else if tr := trimmedField(sentence, "japanese_translation"); tr != "" {
		lines = append(lines, "→ "+tr)
	}
	return title, strings.Join(lines, "\n")
}

func trimmedField(m map[string]any, key string) string {
	s, _ := m[key].(string)
	return strings.TrimSpace(s)
}

// 通知タイトルを、届く時間帯のスースーのひとことにする。キーワードは本文の
// 例文で伝わるので、タイトルは「誰が何のために送ってきたか」に使う。
// 区切りは案内ダイアログの見本（lib/presentation/widgets/notification_coach_dialog.dart
// の notifyHourTone）と同じ。文言は lib/core/constants/mascot_lines.dart の
// notifTitle* と揃える。
var mascotTitle = map[lang.Lang]struct{ morning, noon, night string }{
	lang.JA: {"サワッディー！", "休憩ついでに", "おつかれ！"},
	lang.EN: {"Sawasdee!", "Quick break?", "Nice work today!"},
	lang.KO: {"싸왓디!", "쉬는 김에", "수고했어!"},
}

// mascotImageBase はスースーの絵の置き場所（各環境の Firebase Hosting の public/notif/）。
// 通知の画像は端末が取りに行くので、公開URLで置く。プロジェクトが分からなければ prod。
func mascotImageBase(projectID string) string {
	if projectID == "" {
		projectID = "thai-memo-prod"
	}
	return "https://" + projectID + ".web.app/notif/"
}

// MascotNotification は現地の時刻 hour に届く通知のタイトルと絵のURLを返す。
// 5〜10時は朝（応援）、11〜16時は昼（ふつう）、それ以外は夜（喜ぶ）。
func MascotNotification(hour int, l lang.Lang, projectID string) (title, imageURL string) {
	base := mascotImageBase(projectID)
	t, ok := mascotTitle[l]
	if !ok {
		t = mascotTitle[lang.JA]
	}
	switch {
	case hour >= 5 && hour <= 10:
		return t.morning, base + "betta_cheer.png"
	case hour >= 11 && hour <= 16:
		return t.noon, base + "betta_normal.png"
	default:
		return t.night, base + "betta_happy.png"
	}
}
