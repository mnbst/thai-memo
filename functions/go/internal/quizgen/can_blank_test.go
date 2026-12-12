package quizgen

import "testing"

// key_word が複合語の一部にしか無い文は確認クイズを作れない。ๆ の揺れは作れる。
func TestCanBlankKeyWord(t *testing.T) {
	cases := []struct {
		text, kw string
		words    []string
		want     bool
	}{
		{"ที่นี่มีคนพูดคุยกันเยอะ", "พูด", []string{"ที่นี่", "มี", "คน", "พูดคุย", "กัน", "เยอะ"}, false},
		{"เมื่อกี้พูดว่าไงครับ", "พูด", []string{"เมื่อกี้", "พูด", "ว่า", "ไง", "ครับ"}, true},
		{"ท้องฟ้าค่อยๆ มืดลงหลังฝน", "ค่อย", []string{"ท้องฟ้า", "ค่อยๆ", "มืด", "ลง", "หลัง", "ฝน"}, true},
	}
	for _, c := range cases {
		if got := CanBlankKeyWord(c.text, c.kw, c.words); got != c.want {
			t.Errorf("CanBlankKeyWord(%q, %q) = %v, want %v", c.text, c.kw, got, c.want)
		}
	}
}
