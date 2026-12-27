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

// 初見の文が無い日（セットの1本目が本人の既出例文の出し直し）の通知の文言。
// 同じ文がまた届いたと見えないよう、復習の問いかけにして訳を伏せる。
// タップでクイズから始まることもあるので、タップ後のことには触れない。
var reviewTitle = map[lang.Lang]string{
	lang.JA: "これ、覚えてる？",
	lang.EN: "Remember this one?",
	lang.KO: "이거 기억나?",
}

var reviewPrompt = map[lang.Lang]string{
	lang.JA: "意味、思い出せる？",
	lang.EN: "Can you recall the meaning?",
	lang.KO: "뜻이 생각나?",
}

// ReviewNotification は復習の形の通知のタイトル・本文・絵のURLを返す。
// 本文は タイ文 / 発音 / 問いかけ の3行（訳の行を問いかけに置き換える）。
func ReviewNotification(
	sentence map[string]any, l lang.Lang, projectID string,
) (title, body, imageURL string) {
	title, ok := reviewTitle[l]
	if !ok {
		title = reviewTitle[lang.JA]
	}
	prompt, ok := reviewPrompt[l]
	if !ok {
		prompt = reviewPrompt[lang.JA]
	}
	lines := make([]string, 0, 3)
	if thai := trimmedField(sentence, "thai_text"); thai != "" {
		lines = append(lines, thai)
	}
	if pron := trimmedField(sentence, "pronunciation"); pron != "" {
		lines = append(lines, "（"+pron+"）")
	}
	lines = append(lines, "→ "+prompt)
	return title, strings.Join(lines, "\n"), mascotImageBase(projectID) + "betta_surprised.png"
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
	lang.JA: {"サワッディー！", "休憩ついでにタイ語をどうぞ！", "おつかれ！"},
	lang.EN: {"Sawasdee!", "A little Thai for your break!", "Nice work today!"},
	lang.KO: {"싸왓디!", "쉬는 김에 태국어 한 문장!", "수고했어!"},
}

// mascotImageBase はスースーの絵の置き場所（各環境の Firebase Hosting の public/notif/）。
// 通知の画像は端末が取りに行くので、公開URLで置く。プロジェクトが分からなければ prod。
func mascotImageBase(projectID string) string {
	if projectID == "" {
		projectID = "thai-memo-prod"
	}
	return "https://" + projectID + ".web.app/notif/"
}

// 前の通知を開かなかった人への呼び戻しのひとこと（1回・2回・3回以上）。
var mascotComeback = map[lang.Lang][3]string{
	lang.JA: {"今日はどんな文かな？", "ちょっとのぞいてみない？", "ひさしぶり！"},
	lang.EN: {"What's today's sentence?", "Want to take a peek?", "Long time no see!"},
	lang.KO: {"오늘은 어떤 문장일까?", "잠깐 들여다볼래?", "오랜만이야!"},
}

// comebackImage は呼び戻しの回数ごとの表情（ふつう・応援・驚く）。
var comebackImage = [3]string{"betta_normal.png", "betta_cheer.png", "betta_surprised.png"}

// NotifyMisses は前の通知を続けて開かなかった回数（0・1・2・3以上は3）。
// notify_tier_misses は3回で0に戻って間隔の段（notify_tier）が上がるので、
// 段が1以上なら3回以上開いていない。
func NotifyMisses(userData map[string]any) int {
	if numField(userData["notify_tier"], 0) >= 1 {
		return 3
	}
	return min(max(numField(userData["notify_tier_misses"], 0), 0), 3)
}

// MascotNotification は通知のタイトルと絵のURLを返す。
// 前の通知を開かなかった人（misses 1〜3）には呼び戻しのひとこと。
// それ以外は現地の時刻 hour で、5〜10時は朝（応援）、11〜16時は昼（ふつう）、
// それ以外は夜（喜ぶ）。
func MascotNotification(hour int, l lang.Lang, projectID string, misses int) (title, imageURL string) {
	base := mascotImageBase(projectID)
	if misses >= 1 {
		c, ok := mascotComeback[l]
		if !ok {
			c = mascotComeback[lang.JA]
		}
		i := min(misses, 3) - 1
		return c[i], base + comebackImage[i]
	}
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

// 祝日のタイトル（現地の "MM-DD" → 言語別）。その日はスースーのひとことや
// 呼び戻しの代わりにこれを出す。絵はそのまま。
var holidayTitle = map[string]map[lang.Lang]string{
	"12-25": {
		lang.JA: "🎄 メリークリスマス",
		lang.EN: "🎄 Merry Christmas",
		lang.KO: "🎄 메리 크리스마스",
	},
	"12-31": {
		lang.JA: "✨ 良いお年を",
		lang.EN: "✨ Have a happy New Year",
		lang.KO: "✨ 좋은 한 해 마무리하세요",
	},
	"01-01": {
		lang.JA: "🎍 あけましておめでとう",
		lang.EN: "🎉 Happy New Year",
		lang.KO: "🎉 새해 복 많이 받으세요",
	},
}

// HolidayTitle は現地の日付 localDate（"YYYY-MM-DD"）が祝日ならそのタイトルを返す。
// 祝日でなければ空文字。
func HolidayTitle(localDate string, l lang.Lang) string {
	if len(localDate) < 10 {
		return ""
	}
	titles, ok := holidayTitle[localDate[5:10]]
	if !ok {
		return ""
	}
	if t, ok := titles[l]; ok {
		return t
	}
	return titles[lang.JA]
}
