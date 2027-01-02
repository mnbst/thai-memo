import 'dart:ui' show Locale;

/// スースーのセリフ 1 本分。アプリの言語（ja / en / ko）ごとに持つ。
///
/// ARB に入れると全言語が要るので、マスコットのセリフだけ定数で持つ。
/// タイ語の決まり文句（サワッディー・マイペンライ・ゲンマーク・スースー）は
/// どの言語でもタイ語の音のまま言わせる。
class MascotLine {
  const MascotLine({required this.ja, required this.en, required this.ko});

  final String ja;
  final String en;
  final String ko;

  String of(Locale locale) => switch (locale.languageCode) {
        'ja' => ja,
        'ko' => ko,
        _ => en,
      };
}

/// マスコット「スースー」のセリフ。
abstract final class MascotLines {
  static const interviewIntro = MascotLine(
    ja: 'サワッディー！\nタイの闘魚、スースーだよ。\nいっしょにがんばろ！',
    en: "Sawasdee!\nI'm Su-Su, a Thai fighting fish.\nLet's do this together!",
    ko: '싸왓디!\n난 태국의 베타, 쑤쑤야.\n같이 힘내자!',
  );
  static const interviewOutro = MascotLine(
    ja: 'スースー！\nここからが本番だよ',
    en: "Su-su!\nNow the real fun begins",
    ko: '쑤쑤!\n이제부터가 진짜야',
  );

  /// まとめクイズでスコアが [summaryBigGainAtLeast] 以上伸びたら大きく喜ぶ。
  /// 伸びた数は下のスコアの欄が出すので、セリフでは繰り返さない。
  static const summaryBigGainAtLeast = 10;
  static const summaryBigGain = MascotLine(
    ja: 'ぐんと伸びたね！\nゲンマーク！',
    en: 'That was a big jump!\nGeng mak!',
    ko: '쑥 올랐네!\n껭막!',
  );
  static const summaryGain = MascotLine(
    ja: 'スコアが伸びたよ！\nいい調子',
    en: 'Your score went up!\nKeep it going',
    ko: '점수가 올랐어!\n잘하고 있어!',
  );

  /// まとめクイズの結果（スコアが伸びなかったとき）。全問正解・半分以上・それ未満。
  static const summaryPerfect = MascotLine(
    ja: '全問正解！\nゲンマーク！',
    en: 'You got them all right!\nGeng mak!',
    ko: '다 맞았어!\n껭막!',
  );
  static const summaryGood = MascotLine(
    ja: 'スースー！\nいい感じだよ',
    en: 'Su-su!\nLooking good',
    ko: '쑤쑤!\n좋은데!',
  );
  static const summaryLow = MascotLine(
    ja: 'マイペンライ！\n次はもっといけるよ',
    en: "Mai pen rai!\nYou'll do even better next time",
    ko: '마이뻰라이!\n다음엔 더 잘할 수 있어',
  );

  /// 確認クイズの出題。意味を選ぶ問題と、穴埋め。
  static const quizAskMeaning = MascotLine(
    ja: 'この単語の意味は？',
    en: 'What does this word mean?',
    ko: '이 단어의 뜻은?',
  );
  static const quizAskBlank = MascotLine(
    ja: '空欄に入るのは？',
    en: 'Which word fits the blank?',
    ko: '빈칸에 들어갈 말은?',
  );

  static const quizCorrect = MascotLine(
    ja: 'スースー！\nこの調子でいこ',
    en: 'Su-su!\nKeep it up',
    ko: '쑤쑤!\n이대로 가자',
  );
  static const quizIncorrect = MascotLine(
    ja: 'マイペンライ！ 次いこ',
    en: 'Mai pen rai! On to the next',
    ko: '마이뻰라이! 다음으로 가자',
  );

  /// 毎日例文の通知タイトル（届く時間帯ごと）。案内ダイアログの見本で使う。
  static const notifTitleMorning = MascotLine(
    ja: 'サワッディー！',
    en: 'Sawasdee!',
    ko: '싸왓디!',
  );
  static const notifTitleNoon = MascotLine(
    ja: '休憩ついでにタイ語をどうぞ！',
    en: 'A little Thai for your break!',
    ko: '쉬는 김에 태국어 한 문장!',
  );
  static const notifTitleNight = MascotLine(
    ja: 'おつかれ！',
    en: 'Nice work today!',
    ko: '수고했어!',
  );

  /// 通知をオンにする案内（NotificationCoachDialog）。吹き出しは1行10字ほどで
  /// 折り返すので、行が途中で切れないよう改行を入れておく。
  static const notifCoach = MascotLine(
    ja: '通知設定してみない？\n自動で1例文届くよ',
    en: 'Want to turn on notifications?\nA new sentence arrives on its own',
    ko: '알림 설정해 볼래?\n자동으로 예문 1개가 와',
  );
}
