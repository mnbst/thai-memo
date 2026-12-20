package thainlp

import "testing"

// TestShortVowelIsNotLengthened は、tltk/thaisyl.dict が短母音の綴りに
// 長母音の読みを与えていた音節を見る。いずれも ไม้โท（้）付きの
// ไ-/ใ-/เ-า 音節で、下降声・高声として現れていた。
//
//	ได้ -> daaj2（"dâai"）／正しくは daj2（"dâi"）
//
// 修正は Python 側 pronunciation.py:_SYLDICT_VOWEL_FIXES にあり、
// data/sylrule_pron.json は export_tltk_data.py 経由でそれを取り込む。
// Python の tests/test_nlp.py::test_short_vowel_is_not_lengthened と同じ表。
func TestShortVowelIsNotLengthened(t *testing.T) {
	cases := []struct{ in, want string }{
		{"ได้", "dâi"},
		{"ใต้", "tâi"},
		{"ไม้", "mái"},
		{"มั้ย", "mái"},
		{"เจ้า", "jâw"},
		{"เกล้า", "klâw"},
		{"เท้า", "tháw"},
		{"ข้าพเจ้า", "khâa-phá-jâw"},
		{"ต้นไม้", "tôn-mái"},
		{"ได้ไหม", "dâi-mǎi"},
		// ็ を省いた เ-่/้/๋ + ง・น・ม は短母音（2026-12-08）
		{"เจ๋ง", "jěng"},
		{"เส้น", "sên"},
		{"เด่น", "dèn"},
		{"ยกเว้น", "yók-wén"},
		{"เค้ก", "khéek"},
		{"เลานจ์", "law"},
		// 語末の子音を前の音節にまとめる・外来語の読み（2026-12-08）
		{"ทิป", "thíp"},
		{"ลีค", "líik"},
		{"วีน", "wiin"},
		{"ปาย", "paai"},
		{"ที่บริษัท", "thîi-bɔɔ-rí-sàt"},
		{"แอลกอฮอล์", "ɛɛn-kɔɔ-hɔɔ"},
		{"สคริปต์", "sà-khríp"},
		{"ช่างภาพ", "châang-phâap"},
		{"ก็อปปี้", "kɔ́p-pîi"},
		{"ฟิล์ม", "fim"},
		// 外来語の語末 s・l・f は t・n・p（2026-12-08）
		{"เอส", "éet"},
		{"บัส", "bát"},
		{"เซลล์", "seen"},
		{"อัฟกานิสถาน", "áp-kaa-ní-sà-thǎan"},
		// 本来の長母音は縮めない
		{"สาย", "sǎai"},
		{"สุดท้าย", "sùt-tháai"},
	}
	for _, c := range cases {
		got, err := ThaiToPronunciation(c.in)
		if err != nil {
			t.Errorf("ThaiToPronunciation(%q): %v", c.in, err)
			continue
		}
		if got != c.want {
			t.Errorf("ThaiToPronunciation(%q) = %q, want %q", c.in, got, c.want)
		}
	}
}

// TestClusterIsNotSplitIntoFinal は、先行母音 + 子音結合の綴りで結合が
// 末子音に解けてしまう音節を見る。tltk の統計はコーパス頻度で候補を選ぶため、
// 綴りが学習コーパスに無いと正しい候補があっても負ける。
//
//	แผล -> phxxn4（"phɛ̌ɛn"）／正しくは phlxx4（"phlɛ̌ɛ"）
//
// 修正は wordparse.go:sylPhoneFix。同型の綴りを巻き込んでいないことも見る。
func TestClusterIsNotSplitIntoFinal(t *testing.T) {
	cases := []struct{ in, want string }{
		{"แผล", "phlɛ̌ɛ"},
		{"แผลนี้เจ็บมาก", "phlɛ̌ɛ-níi-jèp-mâak"},
		// ล が本当に末子音の綴りは変えない
		{"แผน", "phɛ̌ɛn"},
		{"ผล", "phǒn"},
		{"เจล", "jeen"},
		// 同型で元から結合が残る綴り（เพล は綴りどおりに読まない語なので pronunciationOverrides で pheen）
		{"แปล", "plɛɛ"},
		{"เผลอ", "phlə̌ə"},
	}
	for _, c := range cases {
		got, err := ThaiToPronunciation(c.in)
		if err != nil {
			t.Errorf("ThaiToPronunciation(%q): %v", c.in, err)
			continue
		}
		if got != c.want {
			t.Errorf("ThaiToPronunciation(%q) = %q, want %q", c.in, got, c.want)
		}
	}
}

// TestLinkingSyllableTakesFinalConsonant は、末子音をもう一度頭子音として
// 読む音節（ฆาต|ตะ）を見る。tltk の音節辞書が ฆาต に khaat2'ka1 を
// 与えており、つなぎの音節が ต ではなく ก で読まれていた。
//
//	ฆาตกร -> "khâat-kà-kɔɔn"／正しくは "khâat-tà-kɔɔn"
//
// 修正は wordparse.go:sylPhoneRewrite。
func TestLinkingSyllableTakesFinalConsonant(t *testing.T) {
	cases := []struct{ in, want string }{
		{"ฆาตกร", "khâat-tà-kɔɔn"},
		{"ฆาตกรรม", "khâat-tà-kam"},
		{"ราชการ", "râat-chá-kaan"},
		{"ผลไม้", "phǒn-lá-mái"},
	}
	for _, c := range cases {
		got, err := ThaiToPronunciation(c.in)
		if err != nil {
			t.Errorf("ThaiToPronunciation(%q): %v", c.in, err)
			continue
		}
		if got != c.want {
			t.Errorf("ThaiToPronunciation(%q) = %q, want %q", c.in, got, c.want)
		}
	}
}

// TestSamasLinkingVowel は合成語の前要素 ภูมิ の ิ を連結母音として読むか
// （wordparse.go:samasLink）。タイ語式の合成（ภูมิใจ 等）は phuum のまま。
func TestSamasLinkingVowel(t *testing.T) {
	cases := []struct{ in, want string }{
		{"ภูมิศาสตร์", "phuu-mí-sàat"},
		{"ภูมิภาค", "phuu-mí-phâak"},
		{"ภูมิประเทศ", "phuu-mí-prà-thêet"},
		{"ภูมิอากาศ", "phuu-mí-aa-kàat"},
		{"ภูมิ", "phuum"},
		{"ภูมิใจ", "phuum-jai"},
		{"ภูมิคุ้มกัน", "phuum-khúm-kan"},
		{"ภูมิปัญญา", "phuum-pan-yaa"},
		{"ภูมิลำเนา", "phuum-lam-naw"},
		{"ภูมิฐาน", "phuum-thǎan"},
		{"บัญญัติศัพท์", "ban-yàt-sàp"},
		{"ภูติผีปีศาจ", "phûut-phǐi-pii-sàat"},
		{"ประวัติศาสตร์", "prà-wàt-tì-sàat"},
	}
	for _, c := range cases {
		got, err := ThaiToPronunciation(c.in)
		if err != nil {
			t.Errorf("ThaiToPronunciation(%q): %v", c.in, err)
			continue
		}
		if got != c.want {
			t.Errorf("ThaiToPronunciation(%q) = %q, want %q", c.in, got, c.want)
		}
	}
}

// TestPronunciationOverrides は綴りどおりに読まない語（pronunciationOverrides）を見る。
func TestPronunciationOverrides(t *testing.T) {
	cases := []struct{ in, want string }{
		{"เพล", "pheen"},
		{"คลิป", "khlíp"},
		{"สมาธิ", "sà-maa-thí"},
		{"สเปรย์", "sà-pree"},
		// 語頭の ส を sà と読む綴り（reSaCluster）
		{"สตรีม", "sà-triim"},
		{"สตรี", "sà-trii"},
		{"สตอรี่", "sà-tɔɔ-rîi"},
		{"สกอร์", "sà-kɔɔ"},
		{"สปอนเซอร์", "sà-pɔɔn-sə̂ə"},
		{"เหอะน่า", "hə̀-nâa"},
		{"พีช", "phíit"},
		{"ทริป", "thríp"},
		// 短母音の開音節＋「子音＋前置母音」は子音を末子音にする（strandedConsonant）
		{"วินเทจ", "win-thêet"},
		{"วินโดวส์", "win-doow"},
		{"วิดเจ็ต", "wít-jèt"},
		{"ทีมเวิร์ก", "thiim-wə̂ək"},
		{"ฟรีสไตล์", "frii-sà-tai"},      // 長母音＋ส は当てない
		{"มีมโนธรรม", "mii-má-noo-tham"}, // strandedExempt
		// เCอร์ は1音節（hasSplitSaraOe・addSaraOeKaran）。เก|อร์ と切らない
		{"ล็อกเกอร์", "lɔ́k-kəə"},
		{"ตู้ล็อกเกอร์", "tûu-lɔ́k-kəə"},
		{"เบอร์เกอร์", "bəə-kəə"},
		{"เกอร์คิน", "kəə-khin"},
		{"แอนอเมอร์", "ɛɛn-à-məə"},
		{"เดอร์", "dəə"}, // 規則表にある綴りは変えない
		{"ลิขสิทธิ์", "lík-khà-sìt"},
		// 語の一部（pronunciationParts）
		{"ไลฟ์สตรีม", "lái-sà-triim"},
		{"เทศกาลสงกรานต์", "thêet-sà-kaan-sǒng-kraan"},
		{"คลิปนี้", "khlíp-níi"},
		{"มีตติ้ง", "mîit-tîng"},
		{"งานมีตติ้ง", "ngaan-mîit-tîng"},
		{"งานแฟนมีตติ้ง", "ngaan-fɛɛn-mîit-tîng"},
		{"ภรรยา", "phan-rá-yaa"},
		{"ภรรยาของเขา", "phan-rá-yaa-khɔ̌ɔng-khǎw"},
		{"พลาสติก", "phlâat-sà-tìk"},
		{"ถุงพลาสติก", "thǔng-phlâat-sà-tìk"},
		// 他の語の中で読みが変わる綴りは変えない
		{"เขมร", "khà-měen"},
		// 数字
		{"2", "sɔ̌ɔng"},
		{"21", "yîi-sìp-èt"},
		{"5,000", "hâa-phan"},
		{"๒๕", "yîi-sìp-hâa"},
		{"1.5", "nʉ̀ng-jùt-hâa"},
		{"ชั้น2", "chán-sɔ̌ɔng"},
		{"สัก 1 จาน", "sàk nʉ̀ng jaan"},
		// 閉じた音節の ส は変えない
		{"สบอารมณ์", "sòp-aa-rom"},
		{"สด", "sòt"},
	}
	for _, c := range cases {
		got, err := ThaiToPronunciation(c.in)
		if err != nil {
			t.Fatal(err)
		}
		if got != c.want {
			t.Errorf("ThaiToPronunciation(%q) = %q, want %q", c.in, got, c.want)
		}
	}
}

// ๆ は直前の語を繰り返すが、「名詞＋形容詞」の複合語では形容詞だけを繰り返す。
func TestMaiYamokCompound(t *testing.T) {
	cases := map[string]string{
		"ใจเย็นๆ":       "jai-yen-yen",
		"น้ำเย็นๆ":      "náam-yen-yen",
		"ใจเย็น ๆ ครับ": "jai-yen-yen khráp",
		"ธรรมดาๆ":       "tham-má-daa-tham-má-daa",
		"อะไรๆ":         "à-rai-à-rai",
		"สบายๆ":         "sà-baai-sà-baai",
		"คนอื่นๆ":       "khon-ʉ̀ʉn-ʉ̀ʉn",
	}
	for in, want := range cases {
		got, err := ThaiToPronunciation(in)
		if err != nil || got != want {
			t.Errorf("%s = %q (%v), want %q", in, got, err, want)
		}
	}
}

// TestLoanClusterIsNotSplit は二重子音を割っていた外来語と、音節を切り違えていた語を見る
// （2026-12-16 プール確認）。
func TestLoanClusterIsNotSplit(t *testing.T) {
	cases := []struct{ in, want string }{
		// ๊ の付いた二重子音はつなぐ
		{"กรุ๊ป", "krúp"},
		{"กรุ๊ปทัวร์", "krúp-thuua"},
		{"ปริ๊นซ์", "prín"},
		// ๊ の無い語は割ったまま
		{"กรินทร์", "kà-rin"},
		{"ปริมาณ", "pà-rí-maan"},
		{"ตลาด", "tà-làat"},
		{"พลัง", "phá-lang"},
		// 例外表
		{"อาหารคลีน", "aa-hǎan-khliin"},
		{"คลีนิก", "khlii-ník"},
		{"แบรนด์", "brɛɛn"},
		{"ดราม่า", "draa-mâa"},
		{"แปรปรวน", "prɛɛ-pruuan"},
		{"ทริค", "thrík"},
		{"ทริป", "thríp"},
		{"ไกด์", "kái"},
		{"โฮสเทล", "hôot-theen"},
		{"เรอะ", "rə́"},
		{"ซีรีส์", "sii-rîi"},
		{"ซีรีส์วาย", "sii-rîi-waai"},
		{"คณินทร์", "khá-nin"},
		{"SNS", "S-N-S"},
	}
	for _, c := range cases {
		got, err := ThaiToPronunciation(c.in)
		if err != nil || got != c.want {
			t.Errorf("%s: got %q (%v), want %q", c.in, got, err, c.want)
		}
	}
}
