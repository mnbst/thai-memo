package sentence

import "github.com/mnbst/thai-memo/functions/go/internal/appver"

// 入門者のセットの本数。
//
// ヒアリングで「まったく初めて」と答えた層は、1セット5本の途中で離れやすい
// （2026-10 prod: まとめクイズ到達 26%、7日後も利用 10%。他の層は 47〜69% / 22〜30%）。
// 1サイクルを短くして早くまとめクイズまで届かせ、語彙スコアが伸びるにつれて
// SetSize へ近づける。まとめクイズ1回で語彙スコアはおよそ +8 なので、
// 0→50 はまとめクイズ8〜10回ぶん。
const (
	// BeginnerMinSetSize は入門者の最初のセットの本数。1本だとまとめクイズが
	// 出ない（クライアントの isLast は2本以上）ので2が下限。
	BeginnerMinSetSize = 2

	// BeginnerRampVocab はこの語彙スコアに届いたら SetSize に戻す境目。
	BeginnerRampVocab = 50
)

// beginnerStartSizes はヒアリング（interview.level）ごとの最初のセットの本数。
// 載っていない回答（chars / conv / 未回答）は最初から SetSize。
//
// 最初の5本セットの消化（2026-10 prod）で決めた。none は5本読了 40%・平均 2.8本、
// words は 50%・3.4本で途中で止まる。chars は 9人全員が読み切っていて縮めない。
var beginnerStartSizes = map[string]int{
	"none":  BeginnerMinSetSize, // まったく初めて
	"words": 3,                  // 単語や挨拶はわかる
}

// SetSizeFor はそのユーザーの1セットの本数。例文生成・毎日配信・まとめクイズの
// 問題数はすべてこれにそろえる。
//
// 入門者は beginnerStartSizes の本数から始め、語彙スコア BeginnerRampVocab で
// SetSize に届くよう等間隔に増やす。
//   - none:  0〜16 → 2本、17〜33 → 3本、34〜49 → 4本、50以上 → SetSize
//   - words: 0〜24 → 3本、25〜49 → 4本、50以上 → SetSize
//
// それ以外は SetSize。
func SetSizeFor(userData map[string]any) int {
	interview, _ := userData["interview"].(map[string]any)
	level, _ := interview["level"].(string)
	start, ok := beginnerStartSizes[level]
	if !ok {
		return SetSize
	}
	vocab := max(numberToInt(userData["estimated_vocab"]), 0)
	if vocab >= BeginnerRampVocab {
		return SetSize
	}
	return start + vocab*(SetSize-start)/BeginnerRampVocab
}

// numberToInt は Firestore が返す数値（int64 / float64）を int にする。
func numberToInt(v any) int {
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

// UnseenOnlyMinVersion は例文を未出語だけで作る最初のアプリ版。これより前の版には
// 従来どおり帯の前方や既出語で本数を埋める。
var UnseenOnlyMinVersion = [3]int{1, 4, 29}

// UsesUnseenOnly は例文を未出語だけで作るユーザーか（free も同じ）。
func UsesUnseenOnly(userData map[string]any) bool {
	return appver.AtLeast(userData, UnseenOnlyMinVersion)
}

// LastSetSizeField は直近のセットの本数（users/{uid}）。
const LastSetSizeField = "last_set_size"

// FirstSetSize は初めて使う人の、最初の1セットの本数。
//
// 例文1つ → 確認クイズ → まとめクイズで流れを一度つかんでもらう（2026-12）。
// 1本でもまとめクイズへ進めるアプリだけが目印（first_set）を送ってくる。
// 旧アプリは送らないので、従来の本数のまま。
const FirstSetSize = 1

// FirstSetSizeField は最初の1セットを FirstSetSize 本で出した印（users/{uid}）。
const FirstSetSizeField = "first_set_size"

// NeverGenerated はまだ一度も例文を受け取っていないユーザーか。
// 学習のリセットでは sentence_generated_count が 0 に戻るが、first_generated_at は
// 残るので、リセットした人は当てはまらない。
func NeverGenerated(userData map[string]any) bool {
	if _, ok := userData["first_generated_at"]; ok {
		return false
	}
	return numberToInt(userData["sentence_generated_count"]) == 0 &&
		numberToInt(userData[LastSetSizeField]) == 0
}

// InFirstSet は最初の1セットを FirstSetSize 本で受け取り、次のセットをまだ
// 作っていないユーザーか。配信は sentence_generated_count を動かさないので、
// 翌日に配信が届いていても、読みかけの最初のセットとして扱える。
func InFirstSet(userData map[string]any) bool {
	return numberToInt(userData[FirstSetSizeField]) == FirstSetSize &&
		numberToInt(userData["sentence_generated_count"]) == FirstSetSize
}

// QuizSizeFor はまとめクイズの問題数。
//
// 最初の1セットは読んだ1本だけを問う。
//
// 通常はセット本数（SetSizeFor）。入門者は本数が SetSize に戻るまで、未出語が
// 尽きて縮んだ実際の本数に合わせる。戻ったあとは例文が2本でも SetSize 問出す。
func QuizSizeFor(userData map[string]any) int {
	if InFirstSet(userData) {
		return FirstSetSize
	}
	size := SetSizeFor(userData)
	if size >= SetSize || !UsesUnseenOnly(userData) {
		return size
	}
	if last := numberToInt(userData[LastSetSizeField]); last >= BeginnerMinSetSize {
		return min(size, last)
	}
	return size
}
