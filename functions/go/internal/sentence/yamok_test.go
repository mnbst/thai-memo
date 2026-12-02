package sentence

import "testing"

func TestMergeLoneYamok(t *testing.T) {
	in := []Word{
		{Word: "ทำ"},
		{Word: "แปลก", Meaning: "おかしい"},
		{Word: "ๆ", Meaning: "（繰り返し）"},
		{Word: "ไป"},
	}
	got := MergeLoneYamok(in)
	if len(got) != 3 {
		t.Fatalf("len = %d, want 3", len(got))
	}
	if got[1].Word != "แปลกๆ" || got[1].Meaning != "おかしい" {
		t.Errorf("got[1] = %+v", got[1])
	}
	if !MatchWord(got[1].Word, "แปลก") {
		t.Errorf("key_word แปลก should still match %q", got[1].Word)
	}

	// 先頭の ๆ はつなぐ先がないので残す。
	if got := MergeLoneYamok([]Word{{Word: "ๆ"}}); len(got) != 1 {
		t.Errorf("leading ๆ dropped: %+v", got)
	}
}
