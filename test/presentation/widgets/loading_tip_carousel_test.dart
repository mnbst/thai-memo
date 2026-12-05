// 読み込み中の Tips の表示だけの整形（文言は X と同じまま）。
import 'package:flutter_test/flutter_test.dart';
import 'package:thai_memo/presentation/widgets/loading_tip_carousel.dart';

void main() {
  group('headChunks', () {
    test('「」とタイ語・読みの途中では切らない', () {
      expect(headChunks('ขอโทษ khɔ̌ɔ thôot は「ごめんなさい」だけじゃない'),
          ['ขอโทษ khɔ̌ɔ thôot は', '「ごめんなさい」だけじゃない']);
      expect(headChunks('タイ文字の子音は44字あるのに、語末の音は8つだけ'),
          ['タイ文字の子音は44字あるのに、', '語末の音は8つだけ']);
    });
    test('助詞の後で切れる。ひらがなの続きでは切らない', () {
      expect(headChunks('トゥクトゥクやバイタクは乗る前に値段を確認'),
          ['トゥクトゥクや', 'バイタクは', '乗る前に', '値段を', '確認']);
      expect(headChunks('タイ人はほぼ全員ニックネームがある'),
          ['タイ人はほぼ全員ニックネームがある']);
    });
  });

  test('splitMeaning は最後の読みの後で意味を分ける', () {
    expect(splitMeaning('ทำอาหารเป็น tham aahǎan pen 料理ができる'),
        ['ทำอาหารเป็น tham aahǎan pen', '料理ができる']);
    expect(splitMeaning('ไป...เท่าไหร่ pai ... thâorài ～までいくら？'),
        ['ไป...เท่าไหร่ pai ... thâorài', '～までいくら？']);
    expect(splitMeaning('จ้า jâa はーい（くだけた）'), ['จ้า jâa', 'はーい（くだけた）']);
  });

  test('joinSentences は文の終わりの改行だけ外す', () {
    expect(joinSentences('箸は麺だけ。\nフォークは口に入れない。'), '箸は麺だけ。フォークは口に入れない。');
    expect(joinSentences('Use it.\nIt is fine.'), 'Use it. It is fine.');
    expect(joinSentences('กุ้ง kûng Shrimp\nมด mót Ant'),
        'กุ้ง kûng Shrimp\nมด mót Ant');
  });
}
