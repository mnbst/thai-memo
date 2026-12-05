package sentence

import "github.com/mnbst/thai-memo/functions/go/internal/wordclass"

// IsWrittenWord は友人・家族・同僚の普段の会話では硬く浮く書き言葉の語か。
// 語クラスの「書き言葉・改まった場の語」（formal）と writtenWords。
// key_word がこの語の回は解説・紹介文で作る（mediumFor）。
func IsWrittenWord(word string) bool {
	return wordclass.Classify(word) == "formal" || writtenWords[word]
}

// writtenWords はテーマを選ばない語（themefit の neutralWords）のうち、書き言葉とした64語。
// 372語を Codex に見せ、普段の会話では硬く浮くとされた語（2026-12-02）。会話でも使うが
// 改まった響きの語（ถึงแม้・สามารถ 等の70語）は入れていない。
var writtenWords = map[string]bool{
	"กระทั่ง":        true,
	"ก็ต่อเมื่อ":     true,
	"ค่าที่":         true,
	"จนถึงที่สุด":    true,
	"จึง":            true,
	"ฉะนั้น":         true,
	"ดังนั้น":        true,
	"ดั่ง":           true,
	"ดูก่อน":         true,
	"ตราบ":           true,
	"ตราบที่":        true,
	"ตราบเท่าที่":    true,
	"ตราบใดที่":      true,
	"ตามลำดับ":       true,
	"ตามแต่":         true,
	"ต่อจากนั้น":     true,
	"ถึงที่สุด":      true,
	"ถ้วน":           true,
	"ทว่า":           true,
	"ทั้งสิ้น":       true,
	"ทั้งหลาย":       true,
	"นอกจากนั้น":     true,
	"นอกจากนี้":      true,
	"นอกเหนือ":       true,
	"นอกเหนือจาก":    true,
	"นับว่า":         true,
	"นับแต่":         true,
	"ปาน":            true,
	"ภายใต้":         true,
	"ยิ่งกว่านั้น":   true,
	"ยิ่งไปกว่านั้น": true,
	"ย่อม":           true,
	"ราว":            true,
	"ล้วน":           true,
	"ล้วนแต่":        true,
	"หมดสิ้น":        true,
	"หาก":            true,
	"หากว่า":         true,
	"อย่างยิ่ง":      true,
	"อย่างไรก็ดี":    true,
	"อย่างไรก็ตาม":   true,
	"อีกด้วย":        true,
	"เชิง":           true,
	"เช่นนั้น":       true,
	"เป็นต้น":        true,
	"เป็นอย่างมาก":   true,
	"เป็นเหตุให้":    true,
	"เพราะเหตุนี้":   true,
	"เพียงนี้":       true,
	"เพียงใด":        true,
	"เมื่อนั้น":      true,
	"เหล่านั้น":      true,
	"เหล่านี้":       true,
	"แต่ทว่า":        true,
	"แต่เพียง":       true,
	"ใด":             true,
	"ใดๆ":            true,
	"ในขณะนั้น":      true,
	"ในความเป็นจริง": true,
	"ในเวลานั้น":     true,
	"ใย":             true,
	"ได้แก่":         true,
	"ไม่เช่นนั้น":    true,
	"ไม่เพียงแต่":    true,
	// 2026-12-05: プール確認の NG 2件（เติมเต็มมื้ออาหาร が硬い・ทุกอย่างเติมเต็ม）。会話では浮く。
	"เติมเต็ม": true,
}
