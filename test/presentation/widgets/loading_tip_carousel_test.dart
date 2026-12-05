// 読み込み中の Tips の表示だけの整形（文言は X と同じまま）。
import 'package:flutter_test/flutter_test.dart';
import 'package:thai_memo/presentation/widgets/loading_tip_carousel.dart';

void main() {
  group('breakBeforeMeaning', () {
    test('「＝」の前で読みと意味を分ける', () {
      expect(breakBeforeMeaning('สวย sǔai（上がる）＝美しい', japanese: true),
          'สวย sǔai（上がる）\n＝美しい');
    });
    test('日本語は読みの直後の空白で分ける', () {
      expect(breakBeforeMeaning('คน khon 人', japanese: true), 'คน khon\n人');
      expect(breakBeforeMeaning('คน khon people', japanese: false),
          'คน khon people');
    });
    test('意味の側にもタイ語がある行・タイ語の無い行はそのまま', () {
      expect(breakBeforeMeaning('ดี dii 良い・ตา taa 目', japanese: true),
          'ดี dii 良い・ตา taa 目');
      expect(
          breakBeforeMeaning('1＝หนึ่ง nʉ̀ng', japanese: true), '1＝หนึ่ง nʉ̀ng');
      expect(breakBeforeMeaning('同年代 → 胸の高さ', japanese: true), '同年代 → 胸の高さ');
    });
  });

  group('headChunks', () {
    test('「」とタイ語・読みの途中では切らない', () {
      expect(headChunks('ขอโทษ khɔ̌ɔ thôot は「ごめんなさい」だけじゃない'),
          ['ขอโทษ khɔ̌ɔ thôot は', '「ごめんなさい」だけじゃない']);
      expect(headChunks('タイ文字の子音は44字あるのに、語末の音は8つだけ'),
          ['タイ文字の子音は44字あるのに、', '語末の音は8つだけ']);
    });
  });

  test('joinSentences は文の終わりの改行だけ外す', () {
    expect(joinSentences('箸は麺だけ。\nフォークは口に入れない。'), '箸は麺だけ。フォークは口に入れない。');
    expect(joinSentences('Use it.\nIt is fine.'), 'Use it. It is fine.');
    expect(joinSentences('กุ้ง kûng Shrimp\nมด mót Ant'),
        'กุ้ง kûng Shrimp\nมด mót Ant');
  });
}
