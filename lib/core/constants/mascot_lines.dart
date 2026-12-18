import 'dart:ui' show Locale;

/// マスコット「スースー」のセリフ。
///
/// いまは日本語だけ。英語・韓国語は作っていないので、アプリの言語が ja の
/// ときだけ出し、それ以外は絵だけにする（ARB に入れると全言語が要るため定数で持つ）。
abstract final class MascotLines {
  /// セリフを出す言語か。UI の言語＝アプリの言語なので、表示中のロケールで決める。
  static bool speaks(Locale locale) => locale.languageCode == 'ja';

  static const interviewIntro = 'サワッディー！\nタイの闘魚、スースーだよ。\nいっしょにがんばろ！';
  static const interviewOutro = 'スースー！\nここからが本番だよ';

  /// まとめクイズでスコアが [summaryBigGainAtLeast] 以上伸びたら大きく喜ぶ。
  /// 伸びた数は下のスコアの欄が出すので、セリフでは繰り返さない。
  static const summaryBigGainAtLeast = 10;
  static const summaryBigGain = 'ぐんと伸びたね！\nゲンマーク！';
  static const summaryGain = 'スコアが伸びたよ！\nいい調子';

  /// まとめクイズの結果（スコアが伸びなかったとき）。全問正解・半分以上・それ未満。
  static const summaryPerfect = '全問正解！\nゲンマーク！';
  static const summaryGood = 'スースー！\nいい感じだよ';
  static const summaryLow = 'マイペンライ！\n次はもっといけるよ';

  static const quizCorrect = 'スースー！\nこの調子でいこ';
  static const quizIncorrect = 'マイペンライ！ 次いこ';
}
