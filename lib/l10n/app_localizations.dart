import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of L10n
/// returned by `L10n.of(context)`.
///
/// Applications need to include `L10n.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: L10n.localizationsDelegates,
///   supportedLocales: L10n.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the L10n.supportedLocales
/// property.
abstract class L10n {
  L10n(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static L10n of(BuildContext context) {
    return Localizations.of<L10n>(context, L10n)!;
  }

  static const LocalizationsDelegate<L10n> delegate = _L10nDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ja'),
    Locale('ko')
  ];

  /// アプリ名。タスクスイッチャーとタイトルバーに出る
  ///
  /// In ja, this message translates to:
  /// **'まいにちタイ語'**
  String get appTitle;

  /// No description provided for @settingsDisplay.
  ///
  /// In ja, this message translates to:
  /// **'表示'**
  String get settingsDisplay;

  /// No description provided for @settingsFont.
  ///
  /// In ja, this message translates to:
  /// **'フォント'**
  String get settingsFont;

  /// No description provided for @settingsFontPickerTitle.
  ///
  /// In ja, this message translates to:
  /// **'フォントを選択'**
  String get settingsFontPickerTitle;

  /// No description provided for @settingsLanguage.
  ///
  /// In ja, this message translates to:
  /// **'言語'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguagePickerTitle.
  ///
  /// In ja, this message translates to:
  /// **'言語を選択'**
  String get settingsLanguagePickerTitle;

  /// No description provided for @settingsLanguageSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'訳と解説の言語が変わります'**
  String get settingsLanguageSubtitle;

  /// 言語切替ダイアログの補足。履歴が書き換わらないことを伝える
  ///
  /// In ja, this message translates to:
  /// **'訳と解説の言語が変わります。すでに作った例文の訳は作成時の言語のまま残ります。'**
  String get settingsLanguageNote;

  /// No description provided for @navLearn.
  ///
  /// In ja, this message translates to:
  /// **'学習'**
  String get navLearn;

  /// No description provided for @navHistory.
  ///
  /// In ja, this message translates to:
  /// **'復習'**
  String get navHistory;

  /// No description provided for @navSettings.
  ///
  /// In ja, this message translates to:
  /// **'設定'**
  String get navSettings;

  /// No description provided for @learnOpenDetail.
  ///
  /// In ja, this message translates to:
  /// **'詳細'**
  String get learnOpenDetail;

  /// No description provided for @learnSentenceTitle.
  ///
  /// In ja, this message translates to:
  /// **'例文'**
  String get learnSentenceTitle;

  /// No description provided for @learnQuizTitle.
  ///
  /// In ja, this message translates to:
  /// **'確認クイズ'**
  String get learnQuizTitle;

  /// No description provided for @learnSummaryQuizTitle.
  ///
  /// In ja, this message translates to:
  /// **'まとめクイズ'**
  String get learnSummaryQuizTitle;

  /// No description provided for @learnNextSentence.
  ///
  /// In ja, this message translates to:
  /// **'次の例文へ'**
  String get learnNextSentence;

  /// まとめクイズを終えて、新しいセット（最大5本）を始めるボタン
  ///
  /// In ja, this message translates to:
  /// **'次のセットへ'**
  String get learnNextSet;

  /// No description provided for @feedExplain.
  ///
  /// In ja, this message translates to:
  /// **'解説'**
  String get feedExplain;

  /// No description provided for @feedSave.
  ///
  /// In ja, this message translates to:
  /// **'保存'**
  String get feedSave;

  /// No description provided for @feedSpeak.
  ///
  /// In ja, this message translates to:
  /// **'発音'**
  String get feedSpeak;

  /// No description provided for @feedListen.
  ///
  /// In ja, this message translates to:
  /// **'聞く'**
  String get feedListen;

  /// No description provided for @feedCheck.
  ///
  /// In ja, this message translates to:
  /// **'確認'**
  String get feedCheck;

  /// No description provided for @feedCheckAgain.
  ///
  /// In ja, this message translates to:
  /// **'もう一度'**
  String get feedCheckAgain;

  /// No description provided for @feedCheckLabel.
  ///
  /// In ja, this message translates to:
  /// **'確認クイズを解く'**
  String get feedCheckLabel;

  /// No description provided for @feedCheckAgainLabel.
  ///
  /// In ja, this message translates to:
  /// **'確認クイズをもう一度解く'**
  String get feedCheckAgainLabel;

  /// No description provided for @feedSwipeNext.
  ///
  /// In ja, this message translates to:
  /// **'上にスワイプで次の例文'**
  String get feedSwipeNext;

  /// No description provided for @feedSwipeSummary.
  ///
  /// In ja, this message translates to:
  /// **'上にスワイプでまとめクイズ'**
  String get feedSwipeSummary;

  /// No description provided for @feedSwipeNextSet.
  ///
  /// In ja, this message translates to:
  /// **'上にスワイプで次のセット'**
  String get feedSwipeNextSet;

  /// No description provided for @feedLast.
  ///
  /// In ja, this message translates to:
  /// **'これで最後です'**
  String get feedLast;

  /// No description provided for @feedStepExplain.
  ///
  /// In ja, this message translates to:
  /// **'「解説」で単語の意味を見る'**
  String get feedStepExplain;

  /// No description provided for @feedStepCheck.
  ///
  /// In ja, this message translates to:
  /// **'「確認」で1問だけ解く'**
  String get feedStepCheck;

  /// No description provided for @feedReturnLearning.
  ///
  /// In ja, this message translates to:
  /// **'学習に戻る'**
  String get feedReturnLearning;

  /// No description provided for @feedReturnQuiz.
  ///
  /// In ja, this message translates to:
  /// **'まとめクイズに戻る'**
  String get feedReturnQuiz;

  /// No description provided for @feedStart.
  ///
  /// In ja, this message translates to:
  /// **'はじめる'**
  String get feedStart;

  /// No description provided for @feedAudioLoading.
  ///
  /// In ja, this message translates to:
  /// **'音声を読み込み中'**
  String get feedAudioLoading;

  /// セットの最後の確認クイズの後、まとめクイズへ進むボタン
  ///
  /// In ja, this message translates to:
  /// **'まとめクイズへ'**
  String get learnGoToSummaryQuiz;

  /// まとめクイズの前に、復習タブへ切り替えて過去の例文の語を見直すリンク
  ///
  /// In ja, this message translates to:
  /// **'先に復習する'**
  String get learnReviewQuizRange;

  /// セットの残り本数。セット（最大5本）を学び終えるとまとめクイズへ進む
  ///
  /// In ja, this message translates to:
  /// **'あと{count}本でまとめクイズ'**
  String learnDailySetRemaining(int count);

  /// セットの最後の1本を表示しているとき（残り0本）の見出し
  ///
  /// In ja, this message translates to:
  /// **'次はまとめクイズ'**
  String get learnDailySetLast;

  /// 配信セットの何本目か
  ///
  /// In ja, this message translates to:
  /// **'{position} / {total}'**
  String learnDailySetProgress(int position, int total);

  /// No description provided for @commonOk.
  ///
  /// In ja, this message translates to:
  /// **'OK'**
  String get commonOk;

  /// No description provided for @commonRetry.
  ///
  /// In ja, this message translates to:
  /// **'再試行'**
  String get commonRetry;

  /// No description provided for @sentencePreparing.
  ///
  /// In ja, this message translates to:
  /// **'例文を準備中...'**
  String get sentencePreparing;

  /// 学習単語セクションの見出し。英語は語数で単複が変わる
  ///
  /// In ja, this message translates to:
  /// **'{count, plural, other{学習単語}}'**
  String todaysWords(int count);

  /// No description provided for @playPronunciation.
  ///
  /// In ja, this message translates to:
  /// **'発音を再生'**
  String get playPronunciation;

  /// 例文カード下のボタン。お手本音声の再生を開く
  ///
  /// In ja, this message translates to:
  /// **'お手本を聞く'**
  String get sentenceListenModel;

  /// 例文カード下のボタン。発音練習UIを開く
  ///
  /// In ja, this message translates to:
  /// **'発音練習'**
  String get sentencePractice;

  /// No description provided for @sentenceUsingWord.
  ///
  /// In ja, this message translates to:
  /// **'この単語を使った例文'**
  String get sentenceUsingWord;

  /// No description provided for @badgePremiumSentence.
  ///
  /// In ja, this message translates to:
  /// **'Premium例文'**
  String get badgePremiumSentence;

  /// No description provided for @badgeFreeSentence.
  ///
  /// In ja, this message translates to:
  /// **'Free例文'**
  String get badgeFreeSentence;

  /// No description provided for @sampleSentenceNotice.
  ///
  /// In ja, this message translates to:
  /// **'サンプル例文（保存されません）'**
  String get sampleSentenceNotice;

  /// No description provided for @sampleReload.
  ///
  /// In ja, this message translates to:
  /// **'今日の例文を読み込む'**
  String get sampleReload;

  /// No description provided for @sampleGreetingTranslation.
  ///
  /// In ja, this message translates to:
  /// **'こんにちは（男性の場合）'**
  String get sampleGreetingTranslation;

  /// No description provided for @sampleGreetingWord1Meaning.
  ///
  /// In ja, this message translates to:
  /// **'こんにちは、さようなら'**
  String get sampleGreetingWord1Meaning;

  /// No description provided for @sampleGreetingWord1Role.
  ///
  /// In ja, this message translates to:
  /// **'挨拶語'**
  String get sampleGreetingWord1Role;

  /// No description provided for @sampleGreetingWord2Meaning.
  ///
  /// In ja, this message translates to:
  /// **'〜です（男性の丁寧な語尾）'**
  String get sampleGreetingWord2Meaning;

  /// No description provided for @sampleGreetingWord2Role.
  ///
  /// In ja, this message translates to:
  /// **'語尾詞'**
  String get sampleGreetingWord2Role;

  /// No description provided for @sampleGreetingTopic.
  ///
  /// In ja, this message translates to:
  /// **'日常的な挨拶'**
  String get sampleGreetingTopic;

  /// No description provided for @sampleGreetingStyle.
  ///
  /// In ja, this message translates to:
  /// **'口語体'**
  String get sampleGreetingStyle;

  /// No description provided for @sampleGreetingEmotion.
  ///
  /// In ja, this message translates to:
  /// **'丁寧、フォーマル'**
  String get sampleGreetingEmotion;

  /// No description provided for @sampleGreetingUsage.
  ///
  /// In ja, this message translates to:
  /// **'朝昼晩いつでも使える基本的な挨拶。女性の場合は「ค่ะ」を使います。'**
  String get sampleGreetingUsage;

  /// No description provided for @quizTodayTitle.
  ///
  /// In ja, this message translates to:
  /// **'クイズ'**
  String get quizTodayTitle;

  /// No description provided for @quizGenerating.
  ///
  /// In ja, this message translates to:
  /// **'クイズを生成中...'**
  String get quizGenerating;

  /// No description provided for @quizOpenSentenceFirst.
  ///
  /// In ja, this message translates to:
  /// **'まず例文を開きましょう'**
  String get quizOpenSentenceFirst;

  /// No description provided for @quizFromLearningSentence.
  ///
  /// In ja, this message translates to:
  /// **'クイズは学習中の例文から出題されます'**
  String get quizFromLearningSentence;

  /// No description provided for @quizBackToSentence.
  ///
  /// In ja, this message translates to:
  /// **'例文に戻る'**
  String get quizBackToSentence;

  /// No description provided for @quizCorrect.
  ///
  /// In ja, this message translates to:
  /// **'正解！'**
  String get quizCorrect;

  /// No description provided for @quizIncorrect.
  ///
  /// In ja, this message translates to:
  /// **'不正解'**
  String get quizIncorrect;

  /// No description provided for @quizCorrectAnswer.
  ///
  /// In ja, this message translates to:
  /// **'正解: {answer}'**
  String quizCorrectAnswer(String answer);

  /// No description provided for @quizPrompt.
  ///
  /// In ja, this message translates to:
  /// **'下線部に入るタイ語を選んでください'**
  String get quizPrompt;

  /// No description provided for @quizMeaningPrompt.
  ///
  /// In ja, this message translates to:
  /// **'この単語の意味を選んでください'**
  String get quizMeaningPrompt;

  /// No description provided for @quizSpellingPrompt.
  ///
  /// In ja, this message translates to:
  /// **'この読みの綴りを選んでください'**
  String get quizSpellingPrompt;

  /// No description provided for @quizWordOrderPrompt.
  ///
  /// In ja, this message translates to:
  /// **'正しい順に並べてください'**
  String get quizWordOrderPrompt;

  /// No description provided for @quizWordOrderCheck.
  ///
  /// In ja, this message translates to:
  /// **'答え合わせ'**
  String get quizWordOrderCheck;

  /// No description provided for @quizWordOrderYourAnswer.
  ///
  /// In ja, this message translates to:
  /// **'あなたの並び: {order}'**
  String quizWordOrderYourAnswer(String order);

  /// No description provided for @quizWordExplanation.
  ///
  /// In ja, this message translates to:
  /// **'単語の解説'**
  String get quizWordExplanation;

  /// No description provided for @quizProgress.
  ///
  /// In ja, this message translates to:
  /// **'問題 {index} / {total}'**
  String quizProgress(int index, int total);

  /// No description provided for @quizSentenceReviewed.
  ///
  /// In ja, this message translates to:
  /// **'例文を復習済み'**
  String get quizSentenceReviewed;

  /// No description provided for @quizReviewSentence.
  ///
  /// In ja, this message translates to:
  /// **'例文を復習する'**
  String get quizReviewSentence;

  /// No description provided for @quizOpenSentenceDetail.
  ///
  /// In ja, this message translates to:
  /// **'解説を見る'**
  String get quizOpenSentenceDetail;

  /// No description provided for @quizHint.
  ///
  /// In ja, this message translates to:
  /// **'ヒント'**
  String get quizHint;

  /// No description provided for @quizHintPronunciation.
  ///
  /// In ja, this message translates to:
  /// **'ヒント1: 発音を見る'**
  String get quizHintPronunciation;

  /// No description provided for @quizHintTranslation.
  ///
  /// In ja, this message translates to:
  /// **'ヒント2: 日本語訳を見る'**
  String get quizHintTranslation;

  /// No description provided for @quizHintShown.
  ///
  /// In ja, this message translates to:
  /// **'ヒントは表示済み'**
  String get quizHintShown;

  /// No description provided for @quizCheckSentence.
  ///
  /// In ja, this message translates to:
  /// **'例文を確認'**
  String get quizCheckSentence;

  /// No description provided for @quizPlaySentence.
  ///
  /// In ja, this message translates to:
  /// **'例文を再生'**
  String get quizPlaySentence;

  /// No description provided for @quizPlayWord.
  ///
  /// In ja, this message translates to:
  /// **'単語を再生'**
  String get quizPlayWord;

  /// No description provided for @quizWhyCorrect.
  ///
  /// In ja, this message translates to:
  /// **'正解理由'**
  String get quizWhyCorrect;

  /// No description provided for @quizSpellingBreakdown.
  ///
  /// In ja, this message translates to:
  /// **'綴りの分解'**
  String get quizSpellingBreakdown;

  /// No description provided for @quizToneRuleFor.
  ///
  /// In ja, this message translates to:
  /// **'{consonantClass}の声調規則'**
  String quizToneRuleFor(String consonantClass);

  /// No description provided for @quizPartOnset.
  ///
  /// In ja, this message translates to:
  /// **'頭子音'**
  String get quizPartOnset;

  /// No description provided for @quizPartVowel.
  ///
  /// In ja, this message translates to:
  /// **'母音'**
  String get quizPartVowel;

  /// No description provided for @quizPartCoda.
  ///
  /// In ja, this message translates to:
  /// **'末子音'**
  String get quizPartCoda;

  /// No description provided for @quizPartVowelCoda.
  ///
  /// In ja, this message translates to:
  /// **'母音＋末子音'**
  String get quizPartVowelCoda;

  /// No description provided for @quizPartToneLabel.
  ///
  /// In ja, this message translates to:
  /// **'声調'**
  String get quizPartToneLabel;

  /// No description provided for @quizPartKaran.
  ///
  /// In ja, this message translates to:
  /// **'ガーラン'**
  String get quizPartKaran;

  /// No description provided for @quizPartSilent.
  ///
  /// In ja, this message translates to:
  /// **'黙字'**
  String get quizPartSilent;

  /// No description provided for @quizPartSilentValue.
  ///
  /// In ja, this message translates to:
  /// **'読まない'**
  String get quizPartSilentValue;

  /// No description provided for @quizPartNone.
  ///
  /// In ja, this message translates to:
  /// **'なし'**
  String get quizPartNone;

  /// No description provided for @quizWhyIncorrect.
  ///
  /// In ja, this message translates to:
  /// **'不正解理由'**
  String get quizWhyIncorrect;

  /// No description provided for @quizSeeResults.
  ///
  /// In ja, this message translates to:
  /// **'結果を見る'**
  String get quizSeeResults;

  /// No description provided for @quizNextQuestion.
  ///
  /// In ja, this message translates to:
  /// **'次の問題へ'**
  String get quizNextQuestion;

  /// No description provided for @commonTryAgain.
  ///
  /// In ja, this message translates to:
  /// **'もう一度試す'**
  String get commonTryAgain;

  /// No description provided for @vocabScore.
  ///
  /// In ja, this message translates to:
  /// **'語彙スコア'**
  String get vocabScore;

  /// No description provided for @vocabScoreCalculating.
  ///
  /// In ja, this message translates to:
  /// **'語彙スコアを計算中...'**
  String get vocabScoreCalculating;

  /// No description provided for @vocabScoreUp.
  ///
  /// In ja, this message translates to:
  /// **'語彙スコアアップ！'**
  String get vocabScoreUp;

  /// No description provided for @vocabScoreCapped.
  ///
  /// In ja, this message translates to:
  /// **'語彙スコアが上限に達しました'**
  String get vocabScoreCapped;

  /// No description provided for @vocabScorePremiumPitch.
  ///
  /// In ja, this message translates to:
  /// **'Premiumで続きの成長を記録しよう'**
  String get vocabScorePremiumPitch;

  /// No description provided for @vocabWordsRange.
  ///
  /// In ja, this message translates to:
  /// **'{min}〜{max}語'**
  String vocabWordsRange(int min, int max);

  /// No description provided for @vocabWordsOver.
  ///
  /// In ja, this message translates to:
  /// **'{min}語〜'**
  String vocabWordsOver(int min);

  /// No description provided for @vocabCapSheetTitle.
  ///
  /// In ja, this message translates to:
  /// **'無料プランの上限に到達！'**
  String get vocabCapSheetTitle;

  /// No description provided for @vocabCapSheetBody.
  ///
  /// In ja, this message translates to:
  /// **'プレミアムなら、この先も伸ばせます。'**
  String get vocabCapSheetBody;

  /// No description provided for @vocabCapSheetHere.
  ///
  /// In ja, this message translates to:
  /// **'いまここ'**
  String get vocabCapSheetHere;

  /// No description provided for @vocabCapSheetPremium.
  ///
  /// In ja, this message translates to:
  /// **'プレミアム'**
  String get vocabCapSheetPremium;

  /// No description provided for @vocabCapSheetFeatureCap.
  ///
  /// In ja, this message translates to:
  /// **'100語を超えて語彙スコアが伸びる'**
  String get vocabCapSheetFeatureCap;

  /// No description provided for @vocabCapSheetFeatureTopic.
  ///
  /// In ja, this message translates to:
  /// **'例文のテーマを自分で選べる'**
  String get vocabCapSheetFeatureTopic;

  /// No description provided for @vocabCapSheetFeatureUnlimited.
  ///
  /// In ja, this message translates to:
  /// **'例文は無制限、発音採点も何度でも'**
  String get vocabCapSheetFeatureUnlimited;

  /// No description provided for @vocabCapSheetCta.
  ///
  /// In ja, this message translates to:
  /// **'プレミアムで続ける'**
  String get vocabCapSheetCta;

  /// No description provided for @vocabCapSheetLater.
  ///
  /// In ja, this message translates to:
  /// **'あとで'**
  String get vocabCapSheetLater;

  /// No description provided for @vocabCapTestedTitle.
  ///
  /// In ja, this message translates to:
  /// **'語彙テストでは{count}語でした'**
  String vocabCapTestedTitle(int count);

  /// No description provided for @vocabCapTestedBody.
  ///
  /// In ja, this message translates to:
  /// **'無料プランの語彙スコアは{limit}語が上限です。プレミアムなら{count}語から、レベルに合った単語で続けられます。'**
  String vocabCapTestedBody(int count, int limit);

  /// No description provided for @vocabCapTestedNow.
  ///
  /// In ja, this message translates to:
  /// **'無料プランの上限'**
  String get vocabCapTestedNow;

  /// No description provided for @vocabCapTestedResult.
  ///
  /// In ja, this message translates to:
  /// **'テストの結果'**
  String get vocabCapTestedResult;

  /// No description provided for @vocabCapTestedFeatureGrow.
  ///
  /// In ja, this message translates to:
  /// **'語彙スコアが{count}語から伸びる'**
  String vocabCapTestedFeatureGrow(int count);

  /// No description provided for @vocabCapTestedFeatureLevel.
  ///
  /// In ja, this message translates to:
  /// **'あなたのレベルの単語で例文が作られる'**
  String get vocabCapTestedFeatureLevel;

  /// No description provided for @vocabCapTestedCta.
  ///
  /// In ja, this message translates to:
  /// **'プレミアムで{count}語から続ける'**
  String vocabCapTestedCta(int count);

  /// 語彙スコアの語数表示
  ///
  /// In ja, this message translates to:
  /// **'{count}語'**
  String vocabWords(int count);

  /// 増減つきの語数。delta は符号込みの文字列
  ///
  /// In ja, this message translates to:
  /// **'{delta}語'**
  String vocabWordsDelta(String delta);

  /// No description provided for @historyTitle.
  ///
  /// In ja, this message translates to:
  /// **'復習'**
  String get historyTitle;

  /// No description provided for @historyFavoritesOnly.
  ///
  /// In ja, this message translates to:
  /// **'お気に入りのみ表示'**
  String get historyFavoritesOnly;

  /// No description provided for @historyFilterAll.
  ///
  /// In ja, this message translates to:
  /// **'すべて'**
  String get historyFilterAll;

  /// No description provided for @historyFilterFavorites.
  ///
  /// In ja, this message translates to:
  /// **'お気に入り'**
  String get historyFilterFavorites;

  /// No description provided for @historyDateWithYear.
  ///
  /// In ja, this message translates to:
  /// **'{year}年{month}月{day}日'**
  String historyDateWithYear(int year, int month, int day);

  /// No description provided for @historyDate.
  ///
  /// In ja, this message translates to:
  /// **'{month}月{day}日'**
  String historyDate(int month, int day);

  /// No description provided for @historySearchHint.
  ///
  /// In ja, this message translates to:
  /// **'タイ語または日本語で検索'**
  String get historySearchHint;

  /// No description provided for @historyEmptyFavorites.
  ///
  /// In ja, this message translates to:
  /// **'お気に入りの例文がありません'**
  String get historyEmptyFavorites;

  /// No description provided for @historyEmptySearch.
  ///
  /// In ja, this message translates to:
  /// **'検索結果が見つかりませんでした'**
  String get historyEmptySearch;

  /// No description provided for @historyEmpty.
  ///
  /// In ja, this message translates to:
  /// **'まだ例文がありません'**
  String get historyEmpty;

  /// No description provided for @historyEmptyFavoritesHint.
  ///
  /// In ja, this message translates to:
  /// **'例文のハートアイコンをタップしてお気に入りに追加できます'**
  String get historyEmptyFavoritesHint;

  /// No description provided for @historyEmptySearchHint.
  ///
  /// In ja, this message translates to:
  /// **'別のキーワードで検索してみてください'**
  String get historyEmptySearchHint;

  /// No description provided for @historyEmptyHint.
  ///
  /// In ja, this message translates to:
  /// **'新しい例文を生成してみましょう'**
  String get historyEmptyHint;

  /// No description provided for @historyDeleteFailed.
  ///
  /// In ja, this message translates to:
  /// **'削除に失敗しました'**
  String get historyDeleteFailed;

  /// No description provided for @historyDeleteConfirmTitle.
  ///
  /// In ja, this message translates to:
  /// **'削除の確認'**
  String get historyDeleteConfirmTitle;

  /// No description provided for @historyDeleteConfirm.
  ///
  /// In ja, this message translates to:
  /// **'この例文を削除しますか？'**
  String get historyDeleteConfirm;

  /// No description provided for @historyDeletedOne.
  ///
  /// In ja, this message translates to:
  /// **'例文を削除しました'**
  String get historyDeletedOne;

  /// No description provided for @historySelectToDelete.
  ///
  /// In ja, this message translates to:
  /// **'選択して削除'**
  String get historySelectToDelete;

  /// No description provided for @historySelectedCount.
  ///
  /// In ja, this message translates to:
  /// **'{count}件選択'**
  String historySelectedCount(int count);

  /// No description provided for @historySelectAll.
  ///
  /// In ja, this message translates to:
  /// **'すべて選択'**
  String get historySelectAll;

  /// No description provided for @historyDeselectAll.
  ///
  /// In ja, this message translates to:
  /// **'選択を解除'**
  String get historyDeselectAll;

  /// No description provided for @historyDeleteSelected.
  ///
  /// In ja, this message translates to:
  /// **'{count}件を削除'**
  String historyDeleteSelected(int count);

  /// No description provided for @historyDeleteSelectedConfirm.
  ///
  /// In ja, this message translates to:
  /// **'選んだ{count}件の例文を削除しますか？この操作は取り消せません。'**
  String historyDeleteSelectedConfirm(int count);

  /// No description provided for @historyDeletedCount.
  ///
  /// In ja, this message translates to:
  /// **'{count}件の例文を削除しました'**
  String historyDeletedCount(int count);

  /// No description provided for @historyWordCount.
  ///
  /// In ja, this message translates to:
  /// **'{count} 単語'**
  String historyWordCount(int count);

  /// No description provided for @commonError.
  ///
  /// In ja, this message translates to:
  /// **'エラーが発生しました'**
  String get commonError;

  /// No description provided for @commonCancel.
  ///
  /// In ja, this message translates to:
  /// **'キャンセル'**
  String get commonCancel;

  /// No description provided for @commonDelete.
  ///
  /// In ja, this message translates to:
  /// **'削除'**
  String get commonDelete;

  /// No description provided for @commonUnknown.
  ///
  /// In ja, this message translates to:
  /// **'不明'**
  String get commonUnknown;

  /// No description provided for @detailTitle.
  ///
  /// In ja, this message translates to:
  /// **'例文の詳細'**
  String get detailTitle;

  /// No description provided for @detailShare.
  ///
  /// In ja, this message translates to:
  /// **'共有'**
  String get detailShare;

  /// No description provided for @detailWordBreakdown.
  ///
  /// In ja, this message translates to:
  /// **'単語の分解 ({count})'**
  String detailWordBreakdown(int count);

  /// No description provided for @detailQuizTarget.
  ///
  /// In ja, this message translates to:
  /// **'→ クイズで出題'**
  String get detailQuizTarget;

  /// No description provided for @detailTapForTone.
  ///
  /// In ja, this message translates to:
  /// **'タップして声調を確認'**
  String get detailTapForTone;

  /// No description provided for @detailUsageSection.
  ///
  /// In ja, this message translates to:
  /// **'使い方'**
  String get detailUsageSection;

  /// No description provided for @detailWordsSection.
  ///
  /// In ja, this message translates to:
  /// **'単語'**
  String get detailWordsSection;

  /// No description provided for @detailFavoriteAdd.
  ///
  /// In ja, this message translates to:
  /// **'お気に入りに追加'**
  String get detailFavoriteAdd;

  /// No description provided for @detailFavoriteRemove.
  ///
  /// In ja, this message translates to:
  /// **'お気に入りから外す'**
  String get detailFavoriteRemove;

  /// No description provided for @detailContextSection.
  ///
  /// In ja, this message translates to:
  /// **'文脈・使い方'**
  String get detailContextSection;

  /// No description provided for @detailContextTopic.
  ///
  /// In ja, this message translates to:
  /// **'場面'**
  String get detailContextTopic;

  /// No description provided for @detailContextStyle.
  ///
  /// In ja, this message translates to:
  /// **'文体'**
  String get detailContextStyle;

  /// No description provided for @detailContextEmotion.
  ///
  /// In ja, this message translates to:
  /// **'感情・トーン'**
  String get detailContextEmotion;

  /// No description provided for @detailContextUsage.
  ///
  /// In ja, this message translates to:
  /// **'使用シーン'**
  String get detailContextUsage;

  /// No description provided for @detailContextCulture.
  ///
  /// In ja, this message translates to:
  /// **'文化的背景'**
  String get detailContextCulture;

  /// No description provided for @detailCreatedAt.
  ///
  /// In ja, this message translates to:
  /// **'作成日: {date}'**
  String detailCreatedAt(String date);

  /// No description provided for @detailCopied.
  ///
  /// In ja, this message translates to:
  /// **'クリップボードにコピーしました'**
  String get detailCopied;

  /// No description provided for @settingsTitle.
  ///
  /// In ja, this message translates to:
  /// **'設定'**
  String get settingsTitle;

  /// No description provided for @settingsAccount.
  ///
  /// In ja, this message translates to:
  /// **'アカウント'**
  String get settingsAccount;

  /// No description provided for @settingsUser.
  ///
  /// In ja, this message translates to:
  /// **'ユーザー'**
  String get settingsUser;

  /// No description provided for @settingsGuest.
  ///
  /// In ja, this message translates to:
  /// **'ゲスト'**
  String get settingsGuest;

  /// No description provided for @settingsRankingName.
  ///
  /// In ja, this message translates to:
  /// **'ランキングでの表示名'**
  String get settingsRankingName;

  /// No description provided for @settingsNotSignedIn.
  ///
  /// In ja, this message translates to:
  /// **'サインインしていません'**
  String get settingsNotSignedIn;

  /// No description provided for @settingsPlan.
  ///
  /// In ja, this message translates to:
  /// **'プラン'**
  String get settingsPlan;

  /// No description provided for @settingsPlanTrial.
  ///
  /// In ja, this message translates to:
  /// **'無料体験中'**
  String get settingsPlanTrial;

  /// No description provided for @settingsPlanTrialNoCharge.
  ///
  /// In ja, this message translates to:
  /// **'自動課金なし'**
  String get settingsPlanTrialNoCharge;

  /// No description provided for @settingsManageSubscription.
  ///
  /// In ja, this message translates to:
  /// **'サブスクリプションを管理'**
  String get settingsManageSubscription;

  /// No description provided for @settingsDeleteAccount.
  ///
  /// In ja, this message translates to:
  /// **'アカウントを削除'**
  String get settingsDeleteAccount;

  /// No description provided for @settingsSignOut.
  ///
  /// In ja, this message translates to:
  /// **'サインアウト'**
  String get settingsSignOut;

  /// No description provided for @settingsSignInToSave.
  ///
  /// In ja, this message translates to:
  /// **'サインインして進捗を保存'**
  String get settingsSignInToSave;

  /// No description provided for @settingsSignOutConfirm.
  ///
  /// In ja, this message translates to:
  /// **'サインアウトしますか？'**
  String get settingsSignOutConfirm;

  /// No description provided for @settingsDeleteAccountTitle.
  ///
  /// In ja, this message translates to:
  /// **'アカウント削除'**
  String get settingsDeleteAccountTitle;

  /// No description provided for @settingsDeleteAccountConfirm.
  ///
  /// In ja, this message translates to:
  /// **'アカウントを削除すると、サーバーおよび端末のすべての学習データが完全に削除されます。この操作は元に戻せません。'**
  String get settingsDeleteAccountConfirm;

  /// No description provided for @settingsAccountDeleted.
  ///
  /// In ja, this message translates to:
  /// **'アカウントとすべてのデータを削除しました'**
  String get settingsAccountDeleted;

  /// No description provided for @settingsFontSample.
  ///
  /// In ja, this message translates to:
  /// **'例文'**
  String get settingsFontSample;

  /// No description provided for @settingsLearningStatus.
  ///
  /// In ja, this message translates to:
  /// **'学習状況'**
  String get settingsLearningStatus;

  /// No description provided for @settingsGuideSection.
  ///
  /// In ja, this message translates to:
  /// **'ガイド'**
  String get settingsGuideSection;

  /// No description provided for @settingsLearningSection.
  ///
  /// In ja, this message translates to:
  /// **'学習設定'**
  String get settingsLearningSection;

  /// No description provided for @settingsToneGuide.
  ///
  /// In ja, this message translates to:
  /// **'声調ガイド'**
  String get settingsToneGuide;

  /// No description provided for @settingsToneGuideSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'タイ語の声調ルールを学ぶ'**
  String get settingsToneGuideSubtitle;

  /// No description provided for @settingsPronGuide.
  ///
  /// In ja, this message translates to:
  /// **'発音ガイド'**
  String get settingsPronGuide;

  /// No description provided for @settingsPronGuideSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'読みの記号と、区別しにくい音を学ぶ'**
  String get settingsPronGuideSubtitle;

  /// No description provided for @settingsThaiScriptGuide.
  ///
  /// In ja, this message translates to:
  /// **'タイ文字ガイド'**
  String get settingsThaiScriptGuide;

  /// No description provided for @settingsThaiScriptGuideSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'よく使う文字と、綴りの読み方を学ぶ'**
  String get settingsThaiScriptGuideSubtitle;

  /// No description provided for @settingsResetLearningData.
  ///
  /// In ja, this message translates to:
  /// **'学習データをリセット'**
  String get settingsResetLearningData;

  /// No description provided for @settingsResetLearningDataSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'端末の例文・クイズ履歴を削除'**
  String get settingsResetLearningDataSubtitle;

  /// No description provided for @settingsResetTitle.
  ///
  /// In ja, this message translates to:
  /// **'学習データのリセット'**
  String get settingsResetTitle;

  /// No description provided for @settingsResetConfirm.
  ///
  /// In ja, this message translates to:
  /// **'端末に保存されている例文・クイズ履歴・学習進捗がすべて削除されます。アカウントは維持されます。'**
  String get settingsResetConfirm;

  /// No description provided for @settingsResetDone.
  ///
  /// In ja, this message translates to:
  /// **'学習データをリセットしました'**
  String get settingsResetDone;

  /// No description provided for @settingsResetFailed.
  ///
  /// In ja, this message translates to:
  /// **'リセットに失敗しました'**
  String get settingsResetFailed;

  /// No description provided for @commonReset.
  ///
  /// In ja, this message translates to:
  /// **'リセット'**
  String get commonReset;

  /// No description provided for @settingsDailyNotification.
  ///
  /// In ja, this message translates to:
  /// **'毎日の例文通知'**
  String get settingsDailyNotification;

  /// No description provided for @settingsDailyNotificationSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'例文をお知らせします'**
  String get settingsDailyNotificationSubtitle;

  /// No description provided for @settingsAllowNotificationInOsSettings.
  ///
  /// In ja, this message translates to:
  /// **'端末の設定で通知を許可してください'**
  String get settingsAllowNotificationInOsSettings;

  /// No description provided for @settingsNotificationTime.
  ///
  /// In ja, this message translates to:
  /// **'通知する時刻'**
  String get settingsNotificationTime;

  /// No description provided for @notifyScheduleOff.
  ///
  /// In ja, this message translates to:
  /// **'オフ'**
  String get notifyScheduleOff;

  /// No description provided for @notifySchedulePremiumUpsell.
  ///
  /// In ja, this message translates to:
  /// **'プレミアムでは、例文通知を1日{count}回まで設定できます'**
  String notifySchedulePremiumUpsell(int count);

  /// No description provided for @notifyScheduleReplaceNote.
  ///
  /// In ja, this message translates to:
  /// **'通知ごとに新しい例文セットが届きます。次の通知までに1本も読まなかった例文セットは、新しいものに入れ替わります。'**
  String get notifyScheduleReplaceNote;

  /// No description provided for @notifyScheduleChangeTime.
  ///
  /// In ja, this message translates to:
  /// **'時刻を変更'**
  String get notifyScheduleChangeTime;

  /// No description provided for @notifyScheduleTimeTaken.
  ///
  /// In ja, this message translates to:
  /// **'その時刻はもう設定されています'**
  String get notifyScheduleTimeTaken;

  /// No description provided for @notifyScheduleSave.
  ///
  /// In ja, this message translates to:
  /// **'保存'**
  String get notifyScheduleSave;

  /// No description provided for @settingsTopic.
  ///
  /// In ja, this message translates to:
  /// **'テーマ'**
  String get settingsTopic;

  /// No description provided for @settingsTopicRandom.
  ///
  /// In ja, this message translates to:
  /// **'おまかせ'**
  String get settingsTopicRandom;

  /// No description provided for @settingsNextLevelIn.
  ///
  /// In ja, this message translates to:
  /// **'次のレベルまで あと{count}語'**
  String settingsNextLevelIn(int count);

  /// No description provided for @settingsFreeVocabLimit.
  ///
  /// In ja, this message translates to:
  /// **'Freeプランは{limit}語が上限です'**
  String settingsFreeVocabLimit(int limit);

  /// No description provided for @settingsCouldNotOpenUrl.
  ///
  /// In ja, this message translates to:
  /// **'URLを開けませんでした'**
  String get settingsCouldNotOpenUrl;

  /// No description provided for @settingsAbout.
  ///
  /// In ja, this message translates to:
  /// **'アプリについて'**
  String get settingsAbout;

  /// No description provided for @settingsTagline.
  ///
  /// In ja, this message translates to:
  /// **'タイ語に、たっぷりふれよう'**
  String get settingsTagline;

  /// No description provided for @settingsPrivacyPolicy.
  ///
  /// In ja, this message translates to:
  /// **'プライバシーポリシー'**
  String get settingsPrivacyPolicy;

  /// No description provided for @settingsTerms.
  ///
  /// In ja, this message translates to:
  /// **'利用規約'**
  String get settingsTerms;

  /// No description provided for @settingsContact.
  ///
  /// In ja, this message translates to:
  /// **'ご意見・お問い合わせ'**
  String get settingsContact;

  /// No description provided for @settingsWriteReview.
  ///
  /// In ja, this message translates to:
  /// **'レビューを書く'**
  String get settingsWriteReview;

  /// No description provided for @settingsLifetimeMigration.
  ///
  /// In ja, this message translates to:
  /// **'買い切りプランへ移行'**
  String get settingsLifetimeMigration;

  /// No description provided for @settingsLifetimeMigrationSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'追加のお支払いはありません'**
  String get settingsLifetimeMigrationSubtitle;

  /// No description provided for @lifetimeMigrationTitle.
  ///
  /// In ja, this message translates to:
  /// **'買い切りプランを新設しました'**
  String get lifetimeMigrationTitle;

  /// No description provided for @lifetimeMigrationBody.
  ///
  /// In ja, this message translates to:
  /// **'いつもご利用ありがとうございます。継続してくださっている方へ、いまなら無料で買い切りプランへ移行いただけます。'**
  String get lifetimeMigrationBody;

  /// No description provided for @lifetimeMigrationNoCharge.
  ///
  /// In ja, this message translates to:
  /// **'追加のお支払いはありません'**
  String get lifetimeMigrationNoCharge;

  /// No description provided for @lifetimeMigrationCancelNote.
  ///
  /// In ja, this message translates to:
  /// **'{store, select, android{移行後、月額の自動更新はお客様ご自身で停止してください（Google Playの定期購入の設定）。停止しないと月額の請求が続きます。} other{移行後、月額の自動更新はお客様ご自身で停止してください（App Storeのアカウント設定）。停止しないと月額の請求が続きます。}}'**
  String lifetimeMigrationCancelNote(String store);

  /// No description provided for @lifetimeMigrationProgress.
  ///
  /// In ja, this message translates to:
  /// **'移行しています…'**
  String get lifetimeMigrationProgress;

  /// No description provided for @lifetimeMigrationDoneTitle.
  ///
  /// In ja, this message translates to:
  /// **'買い切りプランに移行しました'**
  String get lifetimeMigrationDoneTitle;

  /// No description provided for @lifetimeMigrationDoneBody.
  ///
  /// In ja, this message translates to:
  /// **'これ以降ずっとプレミアムをご利用いただけます。月額の自動更新の停止をお忘れなく。'**
  String get lifetimeMigrationDoneBody;

  /// No description provided for @lifetimeMigrationFailedTitle.
  ///
  /// In ja, this message translates to:
  /// **'移行できませんでした'**
  String get lifetimeMigrationFailedTitle;

  /// No description provided for @lifetimeMigrationFailedBody.
  ///
  /// In ja, this message translates to:
  /// **'時間をおいて、もう一度お試しください。プレミアムのご利用はこれまでどおり続きます。'**
  String get lifetimeMigrationFailedBody;

  /// No description provided for @lifetimeMigrationConfirm.
  ///
  /// In ja, this message translates to:
  /// **'買い切りに移行する'**
  String get lifetimeMigrationConfirm;

  /// No description provided for @lifetimeMigrationLater.
  ///
  /// In ja, this message translates to:
  /// **'あとで'**
  String get lifetimeMigrationLater;

  /// No description provided for @trialEndedTitle.
  ///
  /// In ja, this message translates to:
  /// **'プレミアム体験が終了しました'**
  String get trialEndedTitle;

  /// No description provided for @trialEndedBody.
  ///
  /// In ja, this message translates to:
  /// **'今日から無料プランになります。'**
  String get trialEndedBody;

  /// No description provided for @trialEndedKeepPremium.
  ///
  /// In ja, this message translates to:
  /// **'プレミアムプランを見る'**
  String get trialEndedKeepPremium;

  /// No description provided for @trialEndedKeepFree.
  ///
  /// In ja, this message translates to:
  /// **'あとで'**
  String get trialEndedKeepFree;

  /// No description provided for @trialEndedChangeQuotaLabel.
  ///
  /// In ja, this message translates to:
  /// **'例文'**
  String get trialEndedChangeQuotaLabel;

  /// No description provided for @trialEndedChangeQuotaPremium.
  ///
  /// In ja, this message translates to:
  /// **'無制限'**
  String get trialEndedChangeQuotaPremium;

  /// No description provided for @trialEndedChangeQuotaFree.
  ///
  /// In ja, this message translates to:
  /// **'1日{free}セット'**
  String trialEndedChangeQuotaFree(int free);

  /// No description provided for @trialEndedChangeVocabLabel.
  ///
  /// In ja, this message translates to:
  /// **'語彙スコア'**
  String get trialEndedChangeVocabLabel;

  /// No description provided for @trialEndedChangePronunciationLabel.
  ///
  /// In ja, this message translates to:
  /// **'発音採点'**
  String get trialEndedChangePronunciationLabel;

  /// No description provided for @trialEndedChangePronunciationPremium.
  ///
  /// In ja, this message translates to:
  /// **'無制限'**
  String get trialEndedChangePronunciationPremium;

  /// No description provided for @trialEndedChangePronunciationFree.
  ///
  /// In ja, this message translates to:
  /// **'1日{free}回'**
  String trialEndedChangePronunciationFree(int free);

  /// No description provided for @trialEndedChangeVocabPremium.
  ///
  /// In ja, this message translates to:
  /// **'上限なし'**
  String get trialEndedChangeVocabPremium;

  /// No description provided for @trialEndedChangeVocabFree.
  ///
  /// In ja, this message translates to:
  /// **'{free}語まで'**
  String trialEndedChangeVocabFree(int free);

  /// No description provided for @trialStartedTitle.
  ///
  /// In ja, this message translates to:
  /// **'プレミアムを{days}日間おためしできます'**
  String trialStartedTitle(int days);

  /// No description provided for @trialStartedBody.
  ///
  /// In ja, this message translates to:
  /// **'free版では使えない機能を、この期間だけ開放しました。'**
  String get trialStartedBody;

  /// No description provided for @trialStartedChangeQuotaLabel.
  ///
  /// In ja, this message translates to:
  /// **'例文'**
  String get trialStartedChangeQuotaLabel;

  /// No description provided for @trialStartedChangeQuota.
  ///
  /// In ja, this message translates to:
  /// **'無制限'**
  String get trialStartedChangeQuota;

  /// No description provided for @trialStartedChangeTopicLabel.
  ///
  /// In ja, this message translates to:
  /// **'テーマ選択'**
  String get trialStartedChangeTopicLabel;

  /// No description provided for @trialStartedChangeTopic.
  ///
  /// In ja, this message translates to:
  /// **'例文のテーマを自分で選べます'**
  String get trialStartedChangeTopic;

  /// No description provided for @trialStartedStart.
  ///
  /// In ja, this message translates to:
  /// **'わかった'**
  String get trialStartedStart;

  /// No description provided for @topicPickerTitle.
  ///
  /// In ja, this message translates to:
  /// **'テーマを選択'**
  String get topicPickerTitle;

  /// No description provided for @nextTopicPrefix.
  ///
  /// In ja, this message translates to:
  /// **'次のテーマ'**
  String get nextTopicPrefix;

  /// No description provided for @nextTopicChoose.
  ///
  /// In ja, this message translates to:
  /// **'選ぶ'**
  String get nextTopicChoose;

  /// No description provided for @topicName_blDrama.
  ///
  /// In ja, this message translates to:
  /// **'タイBLドラマ'**
  String get topicName_blDrama;

  /// No description provided for @topicSub_blDrama.
  ///
  /// In ja, this message translates to:
  /// **'告白、すれ違い、再会、嫉妬、裏切り、仲直り、壁ドン、あだ名呼び'**
  String get topicSub_blDrama;

  /// No description provided for @topicName_romance.
  ///
  /// In ja, this message translates to:
  /// **'恋愛・男女関係'**
  String get topicName_romance;

  /// No description provided for @topicSub_romance.
  ///
  /// In ja, this message translates to:
  /// **'告白、デート、甘い言葉、遠距離、別れ、仲直り'**
  String get topicSub_romance;

  /// No description provided for @topicName_work.
  ///
  /// In ja, this message translates to:
  /// **'仕事'**
  String get topicName_work;

  /// No description provided for @topicSub_work.
  ///
  /// In ja, this message translates to:
  /// **'報告・連絡・相談、打ち合わせ、残業申請、同僚雑談'**
  String get topicSub_work;

  /// No description provided for @topicName_greetings.
  ///
  /// In ja, this message translates to:
  /// **'あいさつ'**
  String get topicName_greetings;

  /// No description provided for @topicSub_greetings.
  ///
  /// In ja, this message translates to:
  /// **'朝・昼・夜、初対面、再会、別れ、電話'**
  String get topicSub_greetings;

  /// No description provided for @topicName_food.
  ///
  /// In ja, this message translates to:
  /// **'食べ物'**
  String get topicName_food;

  /// No description provided for @topicSub_food.
  ///
  /// In ja, this message translates to:
  /// **'コラボカフェ、注文、感想、屋台、辛さ調整、アレルギー'**
  String get topicSub_food;

  /// No description provided for @topicName_travel.
  ///
  /// In ja, this message translates to:
  /// **'旅行'**
  String get topicName_travel;

  /// No description provided for @topicSub_travel.
  ///
  /// In ja, this message translates to:
  /// **'ロケ地めぐり、ホテル、道案内、観光地、空港、ツアー'**
  String get topicSub_travel;

  /// No description provided for @topicName_family.
  ///
  /// In ja, this message translates to:
  /// **'家族'**
  String get topicName_family;

  /// No description provided for @topicSub_family.
  ///
  /// In ja, this message translates to:
  /// **'家族紹介、子育て、親への感謝、兄弟、家族行事'**
  String get topicSub_family;

  /// No description provided for @topicName_shopping.
  ///
  /// In ja, this message translates to:
  /// **'買い物'**
  String get topicName_shopping;

  /// No description provided for @topicSub_shopping.
  ///
  /// In ja, this message translates to:
  /// **'値段交渉、サイズ・色の確認、返品、ナイトマーケット'**
  String get topicSub_shopping;

  /// No description provided for @topicName_transport.
  ///
  /// In ja, this message translates to:
  /// **'交通'**
  String get topicName_transport;

  /// No description provided for @topicSub_transport.
  ///
  /// In ja, this message translates to:
  /// **'Grab、BTS、バイタク、ソンテウ、渋滞'**
  String get topicSub_transport;

  /// No description provided for @topicName_health.
  ///
  /// In ja, this message translates to:
  /// **'健康'**
  String get topicName_health;

  /// No description provided for @topicSub_health.
  ///
  /// In ja, this message translates to:
  /// **'症状説明、薬局、マッサージ、健康診断'**
  String get topicSub_health;

  /// No description provided for @topicName_weather.
  ///
  /// In ja, this message translates to:
  /// **'天気'**
  String get topicName_weather;

  /// No description provided for @topicSub_weather.
  ///
  /// In ja, this message translates to:
  /// **'暑さ、雨季、台風、日焼け対策'**
  String get topicSub_weather;

  /// No description provided for @topicName_hobbies.
  ///
  /// In ja, this message translates to:
  /// **'趣味'**
  String get topicName_hobbies;

  /// No description provided for @topicSub_hobbies.
  ///
  /// In ja, this message translates to:
  /// **'ムエタイ、音楽、映画、ゴルフ、SNS、ゲーム'**
  String get topicSub_hobbies;

  /// No description provided for @topicName_school.
  ///
  /// In ja, this message translates to:
  /// **'学校'**
  String get topicName_school;

  /// No description provided for @topicSub_school.
  ///
  /// In ja, this message translates to:
  /// **'授業中、宿題、試験、放課後、語学学校'**
  String get topicSub_school;

  /// No description provided for @topicName_religion.
  ///
  /// In ja, this message translates to:
  /// **'宗教・信仰'**
  String get topicName_religion;

  /// No description provided for @topicSub_religion.
  ///
  /// In ja, this message translates to:
  /// **'推しの誕生日のタンブン、寺院マナー、托鉢、お守り、僧侶への話し方、仏教行事'**
  String get topicSub_religion;

  /// No description provided for @topicName_festivals.
  ///
  /// In ja, this message translates to:
  /// **'伝統・祭り'**
  String get topicName_festivals;

  /// No description provided for @topicSub_festivals.
  ///
  /// In ja, this message translates to:
  /// **'ソンクラーン、ロイクラトン、王室行事、地域の伝統料理'**
  String get topicSub_festivals;

  /// No description provided for @topicName_etiquette.
  ///
  /// In ja, this message translates to:
  /// **'礼儀作法'**
  String get topicName_etiquette;

  /// No description provided for @topicSub_etiquette.
  ///
  /// In ja, this message translates to:
  /// **'ワイの使い分け、敬語、タブー、食事マナー、贈り物'**
  String get topicSub_etiquette;

  /// No description provided for @topicName_life.
  ///
  /// In ja, this message translates to:
  /// **'タイ暮らし'**
  String get topicName_life;

  /// No description provided for @topicSub_life.
  ///
  /// In ja, this message translates to:
  /// **'買い物、交通、健康、家族、天気、食べ物'**
  String get topicSub_life;

  /// No description provided for @topicName_thaiTravel.
  ///
  /// In ja, this message translates to:
  /// **'タイ旅行'**
  String get topicName_thaiTravel;

  /// No description provided for @topicSub_thaiTravel.
  ///
  /// In ja, this message translates to:
  /// **'観光、ホテル、交通、買い物、食べ物'**
  String get topicSub_thaiTravel;

  /// No description provided for @topicName_oshi.
  ///
  /// In ja, this message translates to:
  /// **'推し活'**
  String get topicName_oshi;

  /// No description provided for @topicSub_oshi.
  ///
  /// In ja, this message translates to:
  /// **'ライブ、チケット、グッズ、握手会、出待ち'**
  String get topicSub_oshi;

  /// 文体ラベル。値は constants.STYLES の識別子で、表示だけ差し替える
  ///
  /// In ja, this message translates to:
  /// **'ニュース記事体'**
  String get styleName_news;

  /// No description provided for @styleName_spoken.
  ///
  /// In ja, this message translates to:
  /// **'口語体'**
  String get styleName_spoken;

  /// No description provided for @styleName_polite.
  ///
  /// In ja, this message translates to:
  /// **'丁寧語'**
  String get styleName_polite;

  /// No description provided for @styleName_sns.
  ///
  /// In ja, this message translates to:
  /// **'SNS・テキストメッセージ'**
  String get styleName_sns;

  /// No description provided for @styleName_narrative.
  ///
  /// In ja, this message translates to:
  /// **'物語・文学体'**
  String get styleName_narrative;

  /// No description provided for @vocabLevelIntro.
  ///
  /// In ja, this message translates to:
  /// **'入門'**
  String get vocabLevelIntro;

  /// No description provided for @vocabLevelBeginner.
  ///
  /// In ja, this message translates to:
  /// **'初級'**
  String get vocabLevelBeginner;

  /// No description provided for @vocabLevelUpperBeginner.
  ///
  /// In ja, this message translates to:
  /// **'初中級'**
  String get vocabLevelUpperBeginner;

  /// No description provided for @vocabLevelIntermediate.
  ///
  /// In ja, this message translates to:
  /// **'中級'**
  String get vocabLevelIntermediate;

  /// No description provided for @vocabLevelAdvanced.
  ///
  /// In ja, this message translates to:
  /// **'上級'**
  String get vocabLevelAdvanced;

  /// No description provided for @vocabSeePremium.
  ///
  /// In ja, this message translates to:
  /// **'Premiumを見る'**
  String get vocabSeePremium;

  /// No description provided for @commonClose.
  ///
  /// In ja, this message translates to:
  /// **'閉じる'**
  String get commonClose;

  /// No description provided for @paywallTitle.
  ///
  /// In ja, this message translates to:
  /// **'プレミアムプラン'**
  String get paywallTitle;

  /// No description provided for @paywallSignInRequired.
  ///
  /// In ja, this message translates to:
  /// **'サインインが必要です'**
  String get paywallSignInRequired;

  /// No description provided for @paywallSignInForPurchase.
  ///
  /// In ja, this message translates to:
  /// **'購入を機種変更後も引き継ぐため、サインインしてください。'**
  String get paywallSignInForPurchase;

  /// No description provided for @paywallSignInForRestore.
  ///
  /// In ja, this message translates to:
  /// **'購入を復元するには、購入時のアカウントでサインインしてください。'**
  String get paywallSignInForRestore;

  /// No description provided for @paywallActive.
  ///
  /// In ja, this message translates to:
  /// **'プレミアムプランに加入中です'**
  String get paywallActive;

  /// No description provided for @paywallSubscribe.
  ///
  /// In ja, this message translates to:
  /// **'プレミアムに登録'**
  String get paywallSubscribe;

  /// No description provided for @paywallPlanMonthlyTitle.
  ///
  /// In ja, this message translates to:
  /// **'月額'**
  String get paywallPlanMonthlyTitle;

  /// プラン選択の月額側。price はストアの表示価格（¥600 など）
  ///
  /// In ja, this message translates to:
  /// **'{price} / 月'**
  String paywallPlanMonthlyPrice(String price);

  /// No description provided for @paywallPlanYearlyTitle.
  ///
  /// In ja, this message translates to:
  /// **'年額'**
  String get paywallPlanYearlyTitle;

  /// プラン選択の年額側。price はストアの表示価格（¥4,800 など）
  ///
  /// In ja, this message translates to:
  /// **'{price} / 年'**
  String paywallPlanYearlyPrice(String price);

  /// 年額カードの割引ラベル。月額12か月ぶんとの差（切り捨て）
  ///
  /// In ja, this message translates to:
  /// **'{percent}%お得'**
  String paywallPlanYearlySave(int percent);

  /// No description provided for @paywallPlanLifetimeTitle.
  ///
  /// In ja, this message translates to:
  /// **'買い切り'**
  String get paywallPlanLifetimeTitle;

  /// No description provided for @paywallPlanLifetimeNote.
  ///
  /// In ja, this message translates to:
  /// **'支払いは1回だけ・更新なし'**
  String get paywallPlanLifetimeNote;

  /// No description provided for @paywallPurchaseCta.
  ///
  /// In ja, this message translates to:
  /// **'このプランで始める'**
  String get paywallPurchaseCta;

  /// No description provided for @paywallChangeToLifetimeCta.
  ///
  /// In ja, this message translates to:
  /// **'買い切りへ変更する'**
  String get paywallChangeToLifetimeCta;

  /// No description provided for @paywallMonthlyToLifetimeNote.
  ///
  /// In ja, this message translates to:
  /// **'{store, select, android{買い切りの購入後も、現在のサブスクリプションは自動では解約されません。Google Playの定期購入の設定から解約してください。} other{買い切りの購入後も、現在のサブスクリプションは自動では解約されません。App Storeのアカウント設定から解約してください。}}'**
  String paywallMonthlyToLifetimeNote(String store);

  /// No description provided for @paywallLegal.
  ///
  /// In ja, this message translates to:
  /// **'{store, select, android{サブスクリプションは自動更新です。次の更新日の前までにキャンセルしない限り、同じ料金で自動的に更新されます。管理・キャンセルはGoogle Playの定期購入の設定から行えます。} other{サブスクリプションは自動更新です。期間終了24時間前までにキャンセルできます。更新料金は終了24時間以内に請求され、管理・キャンセルはApp Storeのアカウント設定から行えます。}}'**
  String paywallLegal(String store);

  /// 初回のまとめクイズでスコアが上がった人に、ペイウォールの見出しの上に出す一言。
  ///
  /// In ja, this message translates to:
  /// **'語彙スコアが{diff}語アップ！'**
  String paywallLeadScoreUp(int diff);

  /// 初回のまとめクイズでスコアが上がらなかった人に、ペイウォールの見出しの上に出す一言。count は今日の無料枠の残り。
  ///
  /// In ja, this message translates to:
  /// **'今日はあと{count}セット無料'**
  String paywallLeadSetsLeft(int count);

  /// ストアの無料トライアル（初回特典）の対象者にだけ出すバッジ。特典は1アカウント1回なので事実として書ける。期限を偽る「今だけ」は使わない。
  ///
  /// In ja, this message translates to:
  /// **'初回限定'**
  String get paywallTrialBadge;

  /// No description provided for @paywallTrialHeadline.
  ///
  /// In ja, this message translates to:
  /// **'プレミアムを{days}日間無料で体験'**
  String paywallTrialHeadline(int days);

  /// No description provided for @paywallTrialCta.
  ///
  /// In ja, this message translates to:
  /// **'{days}日間無料で試す'**
  String paywallTrialCta(int days);

  /// 月額・年額を選んでいるとき、購入ボタンの下に1回だけ出す。
  ///
  /// In ja, this message translates to:
  /// **'いつでも解約できます'**
  String get paywallCancelAnytime;

  /// No description provided for @paywallTrialTermsMonthly.
  ///
  /// In ja, this message translates to:
  /// **'{days}日間無料、その後月額{price}で自動更新'**
  String paywallTrialTermsMonthly(int days, String price);

  /// No description provided for @paywallTrialTermsYearly.
  ///
  /// In ja, this message translates to:
  /// **'{days}日間無料、その後年額{price}で自動更新'**
  String paywallTrialTermsYearly(int days, String price);

  /// No description provided for @paywallPlanCurrent.
  ///
  /// In ja, this message translates to:
  /// **'ご利用中'**
  String get paywallPlanCurrent;

  /// No description provided for @paywallChangeToYearlyCta.
  ///
  /// In ja, this message translates to:
  /// **'年額プランに変更する'**
  String get paywallChangeToYearlyCta;

  /// No description provided for @paywallChangeToMonthlyCta.
  ///
  /// In ja, this message translates to:
  /// **'月額プランに変更する'**
  String get paywallChangeToMonthlyCta;

  /// No description provided for @paywallChangeToYearlyNote.
  ///
  /// In ja, this message translates to:
  /// **'{store, select, android{すぐに年額プランへ切り替わり、年額の料金が請求されます。月額の残り期間ぶんは、年額プランの期間に上乗せされます。} other{すぐに年額プランへ切り替わります。月額の残り期間の料金は、Appleが日割りで返金します。}}'**
  String paywallChangeToYearlyNote(String store);

  /// No description provided for @paywallChangeToMonthlyNote.
  ///
  /// In ja, this message translates to:
  /// **'{store, select, android{すぐに月額プランへ切り替わります。お支払い済みの年額の期間が終わるまでは請求されず、そのあと月額で更新されます。} other{今の年額プランの期限が来たら、月額プランへ切り替わります。それまでは年額プランのままご利用いただけます。}}'**
  String paywallChangeToMonthlyNote(String store);

  /// No description provided for @paywallCancelSubscriptionNote.
  ///
  /// In ja, this message translates to:
  /// **'買い切りプランをご購入済みです。サブスクリプションの自動更新が続いているため、解約しないと料金がかかり続けます。'**
  String get paywallCancelSubscriptionNote;

  /// No description provided for @paywallManageSubscriptions.
  ///
  /// In ja, this message translates to:
  /// **'サブスクリプションを解約する'**
  String get paywallManageSubscriptions;

  /// No description provided for @paywallFairUseNote.
  ///
  /// In ja, this message translates to:
  /// **'※ご利用が非常に多い日は、新しい例文の作成を翌日までお待ちいただくことがあります。'**
  String get paywallFairUseNote;

  /// No description provided for @paywallRestore.
  ///
  /// In ja, this message translates to:
  /// **'購入を復元'**
  String get paywallRestore;

  /// No description provided for @paywallPriceYen.
  ///
  /// In ja, this message translates to:
  /// **'¥{amount} / 月'**
  String paywallPriceYen(String amount);

  /// No description provided for @paywallPrice.
  ///
  /// In ja, this message translates to:
  /// **'{currency} {amount} / 月'**
  String paywallPrice(String currency, String amount);

  /// No description provided for @interviewIntroTitle.
  ///
  /// In ja, this message translates to:
  /// **'3つ質問させてください'**
  String get interviewIntroTitle;

  /// No description provided for @interviewIntroBody.
  ///
  /// In ja, this message translates to:
  /// **'答えに合わせて、このアプリの学び方をお伝えします。すぐ終わります。'**
  String get interviewIntroBody;

  /// No description provided for @interviewHaveAccount.
  ///
  /// In ja, this message translates to:
  /// **'アカウントをお持ちの方はこちら'**
  String get interviewHaveAccount;

  /// No description provided for @interviewNoExistingAccount.
  ///
  /// In ja, this message translates to:
  /// **'このアカウントでの利用記録が見つかりませんでした。初めての方は「はじめる」から進めてください（サインインはあとから設定でもできます）'**
  String get interviewNoExistingAccount;

  /// No description provided for @interviewIntroStart.
  ///
  /// In ja, this message translates to:
  /// **'はじめる'**
  String get interviewIntroStart;

  /// No description provided for @interviewStepLabel.
  ///
  /// In ja, this message translates to:
  /// **'{current} / {total}'**
  String interviewStepLabel(int current, int total);

  /// No description provided for @interviewLevelQuestion.
  ///
  /// In ja, this message translates to:
  /// **'タイ語はどのくらい学んでいますか？'**
  String get interviewLevelQuestion;

  /// No description provided for @interviewLevelNone.
  ///
  /// In ja, this message translates to:
  /// **'まったく初めて'**
  String get interviewLevelNone;

  /// No description provided for @interviewLevelChars.
  ///
  /// In ja, this message translates to:
  /// **'文字を少し読める'**
  String get interviewLevelChars;

  /// No description provided for @interviewLevelWords.
  ///
  /// In ja, this message translates to:
  /// **'単語や挨拶はわかる'**
  String get interviewLevelWords;

  /// No description provided for @interviewLevelConv.
  ///
  /// In ja, this message translates to:
  /// **'日常会話はできる'**
  String get interviewLevelConv;

  /// No description provided for @interviewGoalQuestion.
  ///
  /// In ja, this message translates to:
  /// **'タイ語を使いたいのはどんな場面ですか？'**
  String get interviewGoalQuestion;

  /// No description provided for @interviewGoalTravel.
  ///
  /// In ja, this message translates to:
  /// **'旅行で使いたい'**
  String get interviewGoalTravel;

  /// No description provided for @interviewGoalWork.
  ///
  /// In ja, this message translates to:
  /// **'仕事で必要'**
  String get interviewGoalWork;

  /// No description provided for @interviewGoalLive.
  ///
  /// In ja, this message translates to:
  /// **'タイで暮らす・暮らしたい'**
  String get interviewGoalLive;

  /// No description provided for @interviewGoalCulture.
  ///
  /// In ja, this message translates to:
  /// **'ドラマ・音楽を楽しみたい'**
  String get interviewGoalCulture;

  /// No description provided for @interviewStruggleQuestion.
  ///
  /// In ja, this message translates to:
  /// **'タイ語で不安なことはありますか？'**
  String get interviewStruggleQuestion;

  /// No description provided for @interviewStruggleNone.
  ///
  /// In ja, this message translates to:
  /// **'まだわからない'**
  String get interviewStruggleNone;

  /// No description provided for @interviewStruggleScript.
  ///
  /// In ja, this message translates to:
  /// **'文字が読めない'**
  String get interviewStruggleScript;

  /// No description provided for @interviewStruggleTone.
  ///
  /// In ja, this message translates to:
  /// **'声調が難しい'**
  String get interviewStruggleTone;

  /// No description provided for @interviewStruggleVocab.
  ///
  /// In ja, this message translates to:
  /// **'単語が覚えられない'**
  String get interviewStruggleVocab;

  /// No description provided for @philosophyHeading.
  ///
  /// In ja, this message translates to:
  /// **'このアプリの考え方'**
  String get philosophyHeading;

  /// No description provided for @philosophy1None.
  ///
  /// In ja, this message translates to:
  /// **'まずは例文の**音と意味**から覚えます。タイ文字は少しずつ慣れていきます。'**
  String get philosophy1None;

  /// No description provided for @philosophy1Chars.
  ///
  /// In ja, this message translates to:
  /// **'例文は**1単語ずつ分解**して、意味と発音を表示します。'**
  String get philosophy1Chars;

  /// No description provided for @philosophy1Words.
  ///
  /// In ja, this message translates to:
  /// **'例文は**語彙スコア**に合わせて作ります。'**
  String get philosophy1Words;

  /// No description provided for @philosophy1Conv.
  ///
  /// In ja, this message translates to:
  /// **'例文の難しさは**語彙テストとまとめクイズの結果**で決まります。'**
  String get philosophy1Conv;

  /// No description provided for @philosophyGoalTravel.
  ///
  /// In ja, this message translates to:
  /// **'**旅行の場面**の例文を優先して届けます。プレミアムでは**テーマ選択**で旅行に絞れます。'**
  String get philosophyGoalTravel;

  /// No description provided for @philosophyGoalWork.
  ///
  /// In ja, this message translates to:
  /// **'**仕事の場面**の例文を優先して届けます。プレミアムでは**テーマ選択**で仕事に絞れます。'**
  String get philosophyGoalWork;

  /// No description provided for @philosophyGoalLive.
  ///
  /// In ja, this message translates to:
  /// **'**暮らしの場面**の例文を優先して届けます。プレミアムでは**テーマ選択**で暮らしに絞れます。'**
  String get philosophyGoalLive;

  /// No description provided for @philosophyGoalCulture.
  ///
  /// In ja, this message translates to:
  /// **'**ドラマや文化の場面**の例文を優先して届けます。プレミアムでは**テーマ選択**で好きなテーマに絞れます。'**
  String get philosophyGoalCulture;

  /// No description provided for @philosophyKeyWord.
  ///
  /// In ja, this message translates to:
  /// **'例文には毎回**学習単語が1つ**入っています。'**
  String get philosophyKeyWord;

  /// No description provided for @philosophy2None.
  ///
  /// In ja, this message translates to:
  /// **'タイ文字が読めなくても大丈夫です。発音に迷ったら、設定の**発音ガイド**を見てください。'**
  String get philosophy2None;

  /// No description provided for @philosophy2Script.
  ///
  /// In ja, this message translates to:
  /// **'設定の**タイ文字ガイド**で、よく使う文字と綴りの読み方を学べます。'**
  String get philosophy2Script;

  /// No description provided for @philosophy2Tone.
  ///
  /// In ja, this message translates to:
  /// **'**発音練習**で録音すると、どの単語の声調がズレているかがわかります。声調のきまりは設定の**声調ガイド**にあります。'**
  String get philosophy2Tone;

  /// No description provided for @philosophy2Vocab.
  ///
  /// In ja, this message translates to:
  /// **'**まとめクイズ**で単語ごとの覚え具合を測り、苦手な単語も復習します。'**
  String get philosophy2Vocab;

  /// No description provided for @philosophyFirstSet.
  ///
  /// In ja, this message translates to:
  /// **'最初は**例文1つ**だけ。読んでクイズに答えたら1セット終わりです。'**
  String get philosophyFirstSet;

  /// No description provided for @philosophyStart.
  ///
  /// In ja, this message translates to:
  /// **'使い方を見る'**
  String get philosophyStart;

  /// No description provided for @notifCoachNow.
  ///
  /// In ja, this message translates to:
  /// **'今'**
  String get notifCoachNow;

  /// No description provided for @notifCoachSampleBody.
  ///
  /// In ja, this message translates to:
  /// **'→ コーヒーをありがとうございます'**
  String get notifCoachSampleBody;

  /// No description provided for @notifCoachEvery.
  ///
  /// In ja, this message translates to:
  /// **'毎日'**
  String get notifCoachEvery;

  /// 通知の案内ダイアログの主ボタン。押すと選んだ時刻を保存し、OSの通知許可を求める。
  ///
  /// In ja, this message translates to:
  /// **'毎日 {time} に届けて'**
  String notifCoachEnableAt(String time);

  /// No description provided for @notifCoachChangeLater.
  ///
  /// In ja, this message translates to:
  /// **'時間はあとから設定で変えられます。'**
  String get notifCoachChangeLater;

  /// No description provided for @notifCoachLater.
  ///
  /// In ja, this message translates to:
  /// **'今はしない'**
  String get notifCoachLater;

  /// No description provided for @notifCoachEnabled.
  ///
  /// In ja, this message translates to:
  /// **'毎日、決まった時間に例文をお届けします。時刻は設定で変更できます。'**
  String get notifCoachEnabled;

  /// No description provided for @notifCoachStillQuiet.
  ///
  /// In ja, this message translates to:
  /// **'通知はこれまでどおり、通知センターに静かに届きます。'**
  String get notifCoachStillQuiet;

  /// No description provided for @commonGotIt.
  ///
  /// In ja, this message translates to:
  /// **'わかった'**
  String get commonGotIt;

  /// No description provided for @premiumHint1Title.
  ///
  /// In ja, this message translates to:
  /// **'発音も、語彙も、好きなだけ'**
  String get premiumHint1Title;

  /// No description provided for @premiumHint1Body.
  ///
  /// In ja, this message translates to:
  /// **'例文・発音採点・語彙スコアは上限なし。テーマも選べます'**
  String get premiumHint1Body;

  /// No description provided for @signInReminderTitle.
  ///
  /// In ja, this message translates to:
  /// **'学習の進捗を保護'**
  String get signInReminderTitle;

  /// No description provided for @signInReminderMessage.
  ///
  /// In ja, this message translates to:
  /// **'サインインすると進捗が保存され、機種変更後も学習を続けられます。サインインしない場合、3日間ご利用がないと学習の進捗は削除されます。'**
  String get signInReminderMessage;

  /// No description provided for @signInReminderBanner.
  ///
  /// In ja, this message translates to:
  /// **'学習データを保護しましょう\nサインインしないと、3日間ご利用がない場合に学習の進捗が削除されます。'**
  String get signInReminderBanner;

  /// No description provided for @commonLater.
  ///
  /// In ja, this message translates to:
  /// **'あとで'**
  String get commonLater;

  /// No description provided for @signIn.
  ///
  /// In ja, this message translates to:
  /// **'サインイン'**
  String get signIn;

  /// No description provided for @signInSheetMessage.
  ///
  /// In ja, this message translates to:
  /// **'進捗を保存し、機種変更後も学習を続けられます。'**
  String get signInSheetMessage;

  /// No description provided for @signInWithApple.
  ///
  /// In ja, this message translates to:
  /// **'Appleでサインイン'**
  String get signInWithApple;

  /// No description provided for @signInWithGoogle.
  ///
  /// In ja, this message translates to:
  /// **'Googleでサインイン'**
  String get signInWithGoogle;

  /// No description provided for @quizOfferToQuiz.
  ///
  /// In ja, this message translates to:
  /// **'確認クイズへ'**
  String get quizOfferToQuiz;

  /// No description provided for @quizOfferOneQuestion.
  ///
  /// In ja, this message translates to:
  /// **'確認クイズを解く'**
  String get quizOfferOneQuestion;

  /// No description provided for @quizOfferTryOne.
  ///
  /// In ja, this message translates to:
  /// **'確認する'**
  String get quizOfferTryOne;

  /// No description provided for @audioRepeat.
  ///
  /// In ja, this message translates to:
  /// **'リピート'**
  String get audioRepeat;

  /// No description provided for @audioOnce.
  ///
  /// In ja, this message translates to:
  /// **'1回だけ'**
  String get audioOnce;

  /// No description provided for @audioSpeed.
  ///
  /// In ja, this message translates to:
  /// **'再生速度'**
  String get audioSpeed;

  /// No description provided for @audioPause.
  ///
  /// In ja, this message translates to:
  /// **'一時停止'**
  String get audioPause;

  /// No description provided for @audioPlay.
  ///
  /// In ja, this message translates to:
  /// **'再生'**
  String get audioPlay;

  /// No description provided for @audioModeHint.
  ///
  /// In ja, this message translates to:
  /// **'現在は{mode}。長押しで再生モードを変更'**
  String audioModeHint(String mode);

  /// No description provided for @audioModeRepeat.
  ///
  /// In ja, this message translates to:
  /// **'リピート再生'**
  String get audioModeRepeat;

  /// No description provided for @audioModeOnce.
  ///
  /// In ja, this message translates to:
  /// **'1回だけ再生'**
  String get audioModeOnce;

  /// No description provided for @audioPosition.
  ///
  /// In ja, this message translates to:
  /// **'再生位置'**
  String get audioPosition;

  /// No description provided for @pronunciationTitle.
  ///
  /// In ja, this message translates to:
  /// **'発音してみる'**
  String get pronunciationTitle;

  /// No description provided for @pronunciationHoldToSpeak.
  ///
  /// In ja, this message translates to:
  /// **'押したまま話す'**
  String get pronunciationHoldToSpeak;

  /// No description provided for @pronunciationRecording.
  ///
  /// In ja, this message translates to:
  /// **'録音中… 指を離すと判定'**
  String get pronunciationRecording;

  /// No description provided for @pronunciationAnalyzing.
  ///
  /// In ja, this message translates to:
  /// **'判定中…'**
  String get pronunciationAnalyzing;

  /// No description provided for @pronunciationRetry.
  ///
  /// In ja, this message translates to:
  /// **'もう一度'**
  String get pronunciationRetry;

  /// No description provided for @pronunciationCapTitle.
  ///
  /// In ja, this message translates to:
  /// **'今日の発音採点は{count}回まで'**
  String pronunciationCapTitle(int count);

  /// No description provided for @pronunciationCapBody.
  ///
  /// In ja, this message translates to:
  /// **'明日また{count}回できます。\nプレミアムなら回数は無制限です。'**
  String pronunciationCapBody(int count);

  /// No description provided for @pronunciationCapCta.
  ///
  /// In ja, this message translates to:
  /// **'プレミアムで続ける'**
  String get pronunciationCapCta;

  /// No description provided for @pronunciationRemainingToday.
  ///
  /// In ja, this message translates to:
  /// **'今日の採点 あと{count}回'**
  String pronunciationRemainingToday(int count);

  /// No description provided for @pronunciationReference.
  ///
  /// In ja, this message translates to:
  /// **'お手本'**
  String get pronunciationReference;

  /// No description provided for @pronunciationYours.
  ///
  /// In ja, this message translates to:
  /// **'あなた'**
  String get pronunciationYours;

  /// No description provided for @pronunciationScore.
  ///
  /// In ja, this message translates to:
  /// **'{score}点'**
  String pronunciationScore(int score);

  /// No description provided for @pronunciationVerdictCorrect.
  ///
  /// In ja, this message translates to:
  /// **'合っています'**
  String get pronunciationVerdictCorrect;

  /// No description provided for @pronunciationVerdictClose.
  ///
  /// In ja, this message translates to:
  /// **'惜しい'**
  String get pronunciationVerdictClose;

  /// No description provided for @pronunciationVerdictWrong.
  ///
  /// In ja, this message translates to:
  /// **'ずれています'**
  String get pronunciationVerdictWrong;

  /// No description provided for @pronunciationVerdictUnscored.
  ///
  /// In ja, this message translates to:
  /// **'判定できず'**
  String get pronunciationVerdictUnscored;

  /// No description provided for @pronunciationTooQuiet.
  ///
  /// In ja, this message translates to:
  /// **'声が拾えませんでした。静かな場所でもう一度お試しください'**
  String get pronunciationTooQuiet;

  /// No description provided for @pronunciationNoSpeakerRange.
  ///
  /// In ja, this message translates to:
  /// **'声の高さが読み取れませんでした。もう一度お試しください'**
  String get pronunciationNoSpeakerRange;

  /// No description provided for @pronunciationNoSyllables.
  ///
  /// In ja, this message translates to:
  /// **'この例文は発音練習に対応していません'**
  String get pronunciationNoSyllables;

  /// No description provided for @pronunciationMonotone.
  ///
  /// In ja, this message translates to:
  /// **'声の高さがほとんど動いていません。お手本を聞いて、上げ下げを付けてもう一度'**
  String get pronunciationMonotone;

  /// No description provided for @pronunciationCaptureFailed.
  ///
  /// In ja, this message translates to:
  /// **'マイクから音声を取得できませんでした。もう一度お試しください'**
  String get pronunciationCaptureFailed;

  /// No description provided for @pronunciationPermissionTitle.
  ///
  /// In ja, this message translates to:
  /// **'マイクの使用を許可してください'**
  String get pronunciationPermissionTitle;

  /// No description provided for @pronunciationPermissionBody.
  ///
  /// In ja, this message translates to:
  /// **'発音を判定するためにマイクを使います。録音した音声は端末の中で処理され、まいにちタイ語のサーバーには送信されません。'**
  String get pronunciationPermissionBody;

  /// No description provided for @pronunciationPermissionOpenSettings.
  ///
  /// In ja, this message translates to:
  /// **'設定を開く'**
  String get pronunciationPermissionOpenSettings;

  /// No description provided for @ttsThaiVoiceMissing.
  ///
  /// In ja, this message translates to:
  /// **'読み上げにタイ語の音声が入っていません。音声データをダウンロードすると、お手本を聞けるようになります。'**
  String get ttsThaiVoiceMissing;

  /// No description provided for @ttsThaiVoiceInstall.
  ///
  /// In ja, this message translates to:
  /// **'ダウンロード'**
  String get ttsThaiVoiceInstall;

  /// No description provided for @pronunciationSpeechMissing.
  ///
  /// In ja, this message translates to:
  /// **'発音が通じませんでした'**
  String get pronunciationSpeechMissing;

  /// No description provided for @pronunciationServerOffer.
  ///
  /// In ja, this message translates to:
  /// **'ダウンロードが終わらないときは'**
  String get pronunciationServerOffer;

  /// No description provided for @pronunciationServerUse.
  ///
  /// In ja, this message translates to:
  /// **'Apple のサーバーで判定する'**
  String get pronunciationServerUse;

  /// No description provided for @pronunciationServerConsentTitle.
  ///
  /// In ja, this message translates to:
  /// **'Apple のサーバーで判定しますか？'**
  String get pronunciationServerConsentTitle;

  /// No description provided for @pronunciationServerConsentSend.
  ///
  /// In ja, this message translates to:
  /// **'録音した声を Apple の音声認識に送り、子音・母音を判定します'**
  String get pronunciationServerConsentSend;

  /// No description provided for @pronunciationServerConsentNotOurs.
  ///
  /// In ja, this message translates to:
  /// **'まいにちタイ語のサーバーには送りません。保存もしません'**
  String get pronunciationServerConsentNotOurs;

  /// No description provided for @pronunciationServerConsentOnline.
  ///
  /// In ja, this message translates to:
  /// **'インターネットにつながっているときだけ使えます'**
  String get pronunciationServerConsentOnline;

  /// No description provided for @pronunciationServerConsentRevoke.
  ///
  /// In ja, this message translates to:
  /// **'「設定」からいつでもやめられます。端末にタイ語のデータが入れば、自動で端末内の判定に戻ります'**
  String get pronunciationServerConsentRevoke;

  /// No description provided for @pronunciationServerConsentLater.
  ///
  /// In ja, this message translates to:
  /// **'今はしない'**
  String get pronunciationServerConsentLater;

  /// No description provided for @pronunciationServerEnabled.
  ///
  /// In ja, this message translates to:
  /// **'次の録音から Apple のサーバーで判定します'**
  String get pronunciationServerEnabled;

  /// No description provided for @pronunciationServerBadge.
  ///
  /// In ja, this message translates to:
  /// **'Apple のサーバーで判定しました'**
  String get pronunciationServerBadge;

  /// No description provided for @pronunciationServerFailed.
  ///
  /// In ja, this message translates to:
  /// **'Apple のサーバーで判定できなかったため、発音（子音・母音）は判定していません。声調だけを見ています。電波のよいところでもう一度録音してください'**
  String get pronunciationServerFailed;

  /// No description provided for @settingsServerRecognition.
  ///
  /// In ja, this message translates to:
  /// **'Apple のサーバーで発音を判定'**
  String get settingsServerRecognition;

  /// No description provided for @settingsServerRecognitionSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'端末にタイ語の音声入力データがないときだけ、録音した声を Apple に送って子音・母音を判定します。まいにちタイ語のサーバーには送りません'**
  String get settingsServerRecognitionSubtitle;

  /// No description provided for @pronunciationSpeechUnavailable.
  ///
  /// In ja, this message translates to:
  /// **'いまは発音（子音・母音）を判定できません。声調だけを見ています'**
  String get pronunciationSpeechUnavailable;

  /// No description provided for @pronunciationSpeechNoAsset.
  ///
  /// In ja, this message translates to:
  /// **'この端末にタイ語の音声入力が入っていないため、発音（子音・母音）は判定できません。声調だけを見ています'**
  String get pronunciationSpeechNoAsset;

  /// No description provided for @pronunciationSpeechNoAssetHow.
  ///
  /// In ja, this message translates to:
  /// **'{store, select, android{下のボタンからタイ語の音声認識をダウンロードすると使えるようになります。} other{「設定」→「一般」→「キーボード」でタイ語のキーボードを追加し、同じ画面の一番下にある「音声入力」をオンにすると使えるようになります。オンにしたら Wi‑Fi につないで数分待ってから、もう一度録音してください。}}'**
  String pronunciationSpeechNoAssetHow(String store);

  /// No description provided for @pronunciationSpeechAuthDenied.
  ///
  /// In ja, this message translates to:
  /// **'音声認識が許可されていないため、発音（子音・母音）は判定できません。声調だけを見ています'**
  String get pronunciationSpeechAuthDenied;

  /// No description provided for @pronunciationSpeechAuthDeniedHow.
  ///
  /// In ja, this message translates to:
  /// **'「設定」アプリの「まいにちタイ語」で「音声認識」をオンにすると使えるようになります。'**
  String get pronunciationSpeechAuthDeniedHow;

  /// No description provided for @pronunciationSpeechDownload.
  ///
  /// In ja, this message translates to:
  /// **'タイ語の音声認識をダウンロード'**
  String get pronunciationSpeechDownload;

  /// No description provided for @pronunciationSpeechDownloadStarted.
  ///
  /// In ja, this message translates to:
  /// **'ダウンロードを始めました。終わったら、もう一度録音してください'**
  String get pronunciationSpeechDownloadStarted;

  /// No description provided for @pronunciationSpeechDownloadFailed.
  ///
  /// In ja, this message translates to:
  /// **'ダウンロードできませんでした。時間をおいて、もう一度お試しください'**
  String get pronunciationSpeechDownloadFailed;

  /// No description provided for @pronunciationSpeechThaiUnsupported.
  ///
  /// In ja, this message translates to:
  /// **'この端末ではタイ語の発音（子音・母音）を判定できません。声調だけを見ています'**
  String get pronunciationSpeechThaiUnsupported;

  /// No description provided for @pronunciationSpeechDownloadPending.
  ///
  /// In ja, this message translates to:
  /// **'タイ語の音声認識をダウンロードしています。終わったら、もう一度録音してください'**
  String get pronunciationSpeechDownloadPending;

  /// No description provided for @pronunciationSpeechReady.
  ///
  /// In ja, this message translates to:
  /// **'タイ語の音声認識が入りました。もう一度録音してください'**
  String get pronunciationSpeechReady;

  /// No description provided for @pronunciationSpeechDownloadDone.
  ///
  /// In ja, this message translates to:
  /// **'ダウンロードが終わりました。もう一度録音してください'**
  String get pronunciationSpeechDownloadDone;

  /// No description provided for @pronunciationSpeechDownloadScheduled.
  ///
  /// In ja, this message translates to:
  /// **'ダウンロードを予約しました。終わったら、もう一度録音してください'**
  String get pronunciationSpeechDownloadScheduled;

  /// No description provided for @pronunciationSpeechAndroid.
  ///
  /// In ja, this message translates to:
  /// **'Android 13 より前のバージョンでは発音（子音・母音）を判定できません。声調だけを見ています'**
  String get pronunciationSpeechAndroid;

  /// No description provided for @pronunciationCoachShapeMid.
  ///
  /// In ja, this message translates to:
  /// **'高さを変えずに平らに伸ばす'**
  String get pronunciationCoachShapeMid;

  /// No description provided for @pronunciationCoachShapeLow.
  ///
  /// In ja, this message translates to:
  /// **'低いところで下げ気味のまま保つ'**
  String get pronunciationCoachShapeLow;

  /// No description provided for @pronunciationCoachShapeFalling.
  ///
  /// In ja, this message translates to:
  /// **'高いところから始めて最後まで下げ切る'**
  String get pronunciationCoachShapeFalling;

  /// No description provided for @pronunciationCoachShapeHigh.
  ///
  /// In ja, this message translates to:
  /// **'真ん中より高いところから、さらに上げていく'**
  String get pronunciationCoachShapeHigh;

  /// No description provided for @pronunciationCoachShapeRising.
  ///
  /// In ja, this message translates to:
  /// **'一度低く下げてから上げる'**
  String get pronunciationCoachShapeRising;

  /// No description provided for @pronunciationCoachStepRising.
  ///
  /// In ja, this message translates to:
  /// **'低いところから出して上げる'**
  String get pronunciationCoachStepRising;

  /// No description provided for @pronunciationCoachStepUp.
  ///
  /// In ja, this message translates to:
  /// **'直前の音節より高く出す'**
  String get pronunciationCoachStepUp;

  /// No description provided for @pronunciationCoachStepSame.
  ///
  /// In ja, this message translates to:
  /// **'直前の音節と同じくらいの高さで出す'**
  String get pronunciationCoachStepSame;

  /// No description provided for @pronunciationCoachStepDown.
  ///
  /// In ja, this message translates to:
  /// **'直前の音節より低く出す'**
  String get pronunciationCoachStepDown;

  /// No description provided for @pronunciationCoachNotRecognized.
  ///
  /// In ja, this message translates to:
  /// **'「{word}」が聞き取れませんでした。もう少しはっきり言ってみる'**
  String pronunciationCoachNotRecognized(String word);

  /// No description provided for @pronunciationSegmentUnaspirated.
  ///
  /// In ja, this message translates to:
  /// **'「{word}」の {label} は息を出さずに出す。息が漏れると {aspirated} に聞こえる'**
  String pronunciationSegmentUnaspirated(
      String word, String label, String aspirated);

  /// No description provided for @pronunciationSegmentFinalP.
  ///
  /// In ja, this message translates to:
  /// **'「{word}」の終わりは唇を閉じたまま止める。「プ」と母音を足さない'**
  String pronunciationSegmentFinalP(String word);

  /// No description provided for @pronunciationSegmentFinalT.
  ///
  /// In ja, this message translates to:
  /// **'「{word}」の終わりは舌先を離さず止める。「ト」と母音を足さない'**
  String pronunciationSegmentFinalT(String word);

  /// No description provided for @pronunciationSegmentFinalK.
  ///
  /// In ja, this message translates to:
  /// **'「{word}」の終わりは喉の奥で止める。「ク」と母音を足さない'**
  String pronunciationSegmentFinalK(String word);

  /// No description provided for @pronunciationSegmentNgInitial.
  ///
  /// In ja, this message translates to:
  /// **'「{word}」の頭の ง は、口を開けたまま鼻へ抜く。「ン」を前に付けない'**
  String pronunciationSegmentNgInitial(String word);

  /// No description provided for @pronunciationSegmentFinalNg.
  ///
  /// In ja, this message translates to:
  /// **'「{word}」の終わりは口を開けたまま鼻へ抜く（-ng）。口を閉じると別の語になる'**
  String pronunciationSegmentFinalNg(String word);

  /// No description provided for @pronunciationSegmentFinalN.
  ///
  /// In ja, this message translates to:
  /// **'「{word}」の終わりは舌先を歯の裏に付ける（-n）。鼻に抜くと -ng になる'**
  String pronunciationSegmentFinalN(String word);

  /// No description provided for @pronunciationSegmentFinalM.
  ///
  /// In ja, this message translates to:
  /// **'「{word}」の終わりは唇を閉じる（-m）'**
  String pronunciationSegmentFinalM(String word);

  /// No description provided for @pronunciationSegmentVowelAe.
  ///
  /// In ja, this message translates to:
  /// **'「{word}」の母音は「エ」より口を横に大きく開く（ɛ）'**
  String pronunciationSegmentVowelAe(String word);

  /// No description provided for @pronunciationSegmentVowelOe.
  ///
  /// In ja, this message translates to:
  /// **'「{word}」の母音は口をあまり動かさず、こもった音で出す（ə）'**
  String pronunciationSegmentVowelOe(String word);

  /// No description provided for @pronunciationSegmentVowelAw.
  ///
  /// In ja, this message translates to:
  /// **'「{word}」の母音は「オ」より口を丸く大きく開く（ɔ）'**
  String pronunciationSegmentVowelAw(String word);

  /// No description provided for @pronunciationSegmentVowelUe.
  ///
  /// In ja, this message translates to:
  /// **'「{word}」の母音は口を「イ」の形にして「ウ」と出す（ʉ）'**
  String pronunciationSegmentVowelUe(String word);

  /// No description provided for @pronunciationTierPass.
  ///
  /// In ja, this message translates to:
  /// **'合格'**
  String get pronunciationTierPass;

  /// No description provided for @pronunciationTierNative.
  ///
  /// In ja, this message translates to:
  /// **'タイ人レベル'**
  String get pronunciationTierNative;

  /// No description provided for @pronunciationToPass.
  ///
  /// In ja, this message translates to:
  /// **'あと{points}点で合格'**
  String pronunciationToPass(int points);

  /// No description provided for @pronunciationListenModelWord.
  ///
  /// In ja, this message translates to:
  /// **'お手本を聞く'**
  String get pronunciationListenModelWord;

  /// No description provided for @errQuizGenerationFailed.
  ///
  /// In ja, this message translates to:
  /// **'クイズの生成に失敗しました。もう一度お試しください。'**
  String get errQuizGenerationFailed;

  /// No description provided for @quotaQuizReached.
  ///
  /// In ja, this message translates to:
  /// **'今日の新しいクイズはここまでです。'**
  String get quotaQuizReached;

  /// No description provided for @quotaSentencePremiumDailyReached.
  ///
  /// In ja, this message translates to:
  /// **'今日はたくさん学びましたね。新しい例文の作成は今日はここまでです。\n復習タブの右上から、これまでの例文を読み返せます。'**
  String get quotaSentencePremiumDailyReached;

  /// 上限は tier で異なる（free 2セット / premium 無制限）ため文言に数字を含めない
  ///
  /// In ja, this message translates to:
  /// **'今日の新しい例文はここまでです。\n復習タブの右上から、これまでの例文を読み返せます。'**
  String get quotaSentenceReached;

  /// No description provided for @errAuth.
  ///
  /// In ja, this message translates to:
  /// **'認証エラーが発生しました。アプリを再起動してください。'**
  String get errAuth;

  /// No description provided for @errNetwork.
  ///
  /// In ja, this message translates to:
  /// **'ネットワーク接続エラーが発生しました。インターネット接続を確認してください。'**
  String get errNetwork;

  /// No description provided for @errTimeout.
  ///
  /// In ja, this message translates to:
  /// **'リクエストがタイムアウトしました。もう一度お試しください。'**
  String get errTimeout;

  /// No description provided for @errServer.
  ///
  /// In ja, this message translates to:
  /// **'サーバーエラーが発生しました。しばらく待ってから再試行してください。'**
  String get errServer;

  /// No description provided for @errSentenceGenerationFailed.
  ///
  /// In ja, this message translates to:
  /// **'例文の生成に失敗しました。もう一度お試しください。'**
  String get errSentenceGenerationFailed;

  /// No description provided for @errLoadFailed.
  ///
  /// In ja, this message translates to:
  /// **'データの読み込みに失敗しました'**
  String get errLoadFailed;

  /// No description provided for @errLoadFailedRetry.
  ///
  /// In ja, this message translates to:
  /// **'データの読み込みに失敗しました。もう一度お試しください。'**
  String get errLoadFailedRetry;

  /// No description provided for @errUnexpected.
  ///
  /// In ja, this message translates to:
  /// **'予期しないエラーが発生しました: {error}'**
  String errUnexpected(String error);

  /// No description provided for @errSignInRequiredForPremium.
  ///
  /// In ja, this message translates to:
  /// **'プレミアムのご利用にはサインインが必要です'**
  String get errSignInRequiredForPremium;

  /// No description provided for @errProductLoadFailed.
  ///
  /// In ja, this message translates to:
  /// **'課金商品を取得できませんでした'**
  String get errProductLoadFailed;

  /// No description provided for @errPurchaseStartFailed.
  ///
  /// In ja, this message translates to:
  /// **'購入を開始できませんでした'**
  String get errPurchaseStartFailed;

  /// No description provided for @errStoreUnavailable.
  ///
  /// In ja, this message translates to:
  /// **'{store, select, android{Google Playに接続できませんでした} other{App Storeに接続できませんでした}}'**
  String errStoreUnavailable(String store);

  /// No description provided for @errNothingToRestore.
  ///
  /// In ja, this message translates to:
  /// **'復元できる購入が見つかりませんでした'**
  String get errNothingToRestore;

  /// No description provided for @errRestoreFailed.
  ///
  /// In ja, this message translates to:
  /// **'復元に失敗しました'**
  String get errRestoreFailed;

  /// No description provided for @errGoogleSignInFailed.
  ///
  /// In ja, this message translates to:
  /// **'Googleサインインに失敗しました'**
  String get errGoogleSignInFailed;

  /// No description provided for @errAppleSignInFailed.
  ///
  /// In ja, this message translates to:
  /// **'Appleサインインに失敗しました'**
  String get errAppleSignInFailed;

  /// No description provided for @errSignOutFailed.
  ///
  /// In ja, this message translates to:
  /// **'サインアウトに失敗しました'**
  String get errSignOutFailed;

  /// No description provided for @errDeleteAccountFailed.
  ///
  /// In ja, this message translates to:
  /// **'アカウント削除に失敗しました'**
  String get errDeleteAccountFailed;

  /// No description provided for @quotaResetInHours.
  ///
  /// In ja, this message translates to:
  /// **'次のリセットまで {hours}時間{minutes}分'**
  String quotaResetInHours(int hours, int minutes);

  /// 上限に当たった free 向け。{sets} は free の1日のセット数
  ///
  /// In ja, this message translates to:
  /// **'今日の{sets}セット完了！'**
  String quotaUpsellTitle(int sets);

  /// セットの途中で上限に当たったとき。「完了」と言うと上の進捗と食い違う
  ///
  /// In ja, this message translates to:
  /// **'今日の無料枠を使い切りました'**
  String get quotaUpsellTitleMidSet;

  /// No description provided for @quotaUpsellBody.
  ///
  /// In ja, this message translates to:
  /// **'プレミアムなら、苦手な単語を\n覚えるまで繰り返し復習できます。'**
  String get quotaUpsellBody;

  /// No description provided for @quotaUpsellCta.
  ///
  /// In ja, this message translates to:
  /// **'Premiumで無制限に学ぶ'**
  String get quotaUpsellCta;

  /// No description provided for @quotaUpsellResetHours.
  ///
  /// In ja, this message translates to:
  /// **'あと{hours}時間{minutes}分でリセット'**
  String quotaUpsellResetHours(int hours, int minutes);

  /// No description provided for @quotaUpsellResetMinutes.
  ///
  /// In ja, this message translates to:
  /// **'あと{minutes}分でリセット'**
  String quotaUpsellResetMinutes(int minutes);

  /// No description provided for @quotaResetInMinutes.
  ///
  /// In ja, this message translates to:
  /// **'次のリセットまで {minutes}分'**
  String quotaResetInMinutes(int minutes);

  /// No description provided for @shareTopic.
  ///
  /// In ja, this message translates to:
  /// **'【場面】{value}'**
  String shareTopic(String value);

  /// No description provided for @shareStyle.
  ///
  /// In ja, this message translates to:
  /// **'【文体】{value}'**
  String shareStyle(String value);

  /// No description provided for @shareEmotion.
  ///
  /// In ja, this message translates to:
  /// **'【トーン】{value}'**
  String shareEmotion(String value);

  /// No description provided for @shareUsage.
  ///
  /// In ja, this message translates to:
  /// **'【使用シーン】{value}'**
  String shareUsage(String value);

  /// No description provided for @shareCulture.
  ///
  /// In ja, this message translates to:
  /// **'【文化的背景】{value}'**
  String shareCulture(String value);

  /// No description provided for @contactSent.
  ///
  /// In ja, this message translates to:
  /// **'送信しました。ありがとうございます。'**
  String get contactSent;

  /// No description provided for @contactFailed.
  ///
  /// In ja, this message translates to:
  /// **'送信に失敗しました。しばらくしてから再度お試しください。'**
  String get contactFailed;

  /// No description provided for @contactName.
  ///
  /// In ja, this message translates to:
  /// **'お名前（任意）'**
  String get contactName;

  /// No description provided for @contactEmail.
  ///
  /// In ja, this message translates to:
  /// **'メールアドレス（任意）'**
  String get contactEmail;

  /// No description provided for @contactEmailInvalid.
  ///
  /// In ja, this message translates to:
  /// **'正しいメールアドレスを入力してください'**
  String get contactEmailInvalid;

  /// No description provided for @contactBody.
  ///
  /// In ja, this message translates to:
  /// **'ご意見・お問い合わせ内容'**
  String get contactBody;

  /// No description provided for @contactBodyRequired.
  ///
  /// In ja, this message translates to:
  /// **'内容を入力してください'**
  String get contactBodyRequired;

  /// No description provided for @contactSubmit.
  ///
  /// In ja, this message translates to:
  /// **'送信する'**
  String get contactSubmit;

  /// No description provided for @contactAnonymousHint.
  ///
  /// In ja, this message translates to:
  /// **'メールアドレスを入れずに送ると匿名で届きます。その場合は返信できません。'**
  String get contactAnonymousHint;

  /// No description provided for @contactSurveyTitle.
  ///
  /// In ja, this message translates to:
  /// **'アンケートに答える（1分）'**
  String get contactSurveyTitle;

  /// No description provided for @contactSurveySubtitle.
  ///
  /// In ja, this message translates to:
  /// **'アプリの改善にご協力ください'**
  String get contactSurveySubtitle;

  /// No description provided for @consonantClassHigh.
  ///
  /// In ja, this message translates to:
  /// **'高子音'**
  String get consonantClassHigh;

  /// No description provided for @consonantClassMiddle.
  ///
  /// In ja, this message translates to:
  /// **'中子音'**
  String get consonantClassMiddle;

  /// No description provided for @consonantClassLow.
  ///
  /// In ja, this message translates to:
  /// **'低子音'**
  String get consonantClassLow;

  /// No description provided for @commonUnknownShort.
  ///
  /// In ja, this message translates to:
  /// **'不明'**
  String get commonUnknownShort;

  /// No description provided for @toneMarkNone.
  ///
  /// In ja, this message translates to:
  /// **'声調記号なし'**
  String get toneMarkNone;

  /// No description provided for @toneMarkMaiEk.
  ///
  /// In ja, this message translates to:
  /// **'マイエーク'**
  String get toneMarkMaiEk;

  /// No description provided for @toneMarkMaiTho.
  ///
  /// In ja, this message translates to:
  /// **'マイトー'**
  String get toneMarkMaiTho;

  /// No description provided for @toneMarkMaiTri.
  ///
  /// In ja, this message translates to:
  /// **'マイトリー'**
  String get toneMarkMaiTri;

  /// No description provided for @toneMarkMaiChattawa.
  ///
  /// In ja, this message translates to:
  /// **'マイチャッタワー'**
  String get toneMarkMaiChattawa;

  /// No description provided for @toneMarkSymbolNone.
  ///
  /// In ja, this message translates to:
  /// **'なし'**
  String get toneMarkSymbolNone;

  /// No description provided for @syllableLive.
  ///
  /// In ja, this message translates to:
  /// **'生音節'**
  String get syllableLive;

  /// No description provided for @syllableDead.
  ///
  /// In ja, this message translates to:
  /// **'死音節'**
  String get syllableDead;

  /// No description provided for @syllableDeadShort.
  ///
  /// In ja, this message translates to:
  /// **'死音節（短母音）'**
  String get syllableDeadShort;

  /// No description provided for @syllableDeadLong.
  ///
  /// In ja, this message translates to:
  /// **'死音節（長母音・複合母音）'**
  String get syllableDeadLong;

  /// No description provided for @syllableLiveDesc.
  ///
  /// In ja, this message translates to:
  /// **'長母音 または -m, -n, -ng, -y, -w で終わる'**
  String get syllableLiveDesc;

  /// No description provided for @syllableDeadDesc.
  ///
  /// In ja, this message translates to:
  /// **'短母音で末子音なし または -p, -t, -k で終わる'**
  String get syllableDeadDesc;

  /// No description provided for @toneMid.
  ///
  /// In ja, this message translates to:
  /// **'平声'**
  String get toneMid;

  /// No description provided for @toneLow.
  ///
  /// In ja, this message translates to:
  /// **'低声'**
  String get toneLow;

  /// No description provided for @toneFalling.
  ///
  /// In ja, this message translates to:
  /// **'下降声'**
  String get toneFalling;

  /// No description provided for @toneHigh.
  ///
  /// In ja, this message translates to:
  /// **'高声'**
  String get toneHigh;

  /// No description provided for @toneRising.
  ///
  /// In ja, this message translates to:
  /// **'上昇声'**
  String get toneRising;

  /// No description provided for @toneAnalyzerEmptyWord.
  ///
  /// In ja, this message translates to:
  /// **'単語が空です'**
  String get toneAnalyzerEmptyWord;

  /// No description provided for @toneDialogTitle.
  ///
  /// In ja, this message translates to:
  /// **'文字の解説'**
  String get toneDialogTitle;

  /// No description provided for @toneSyllableBreakdown.
  ///
  /// In ja, this message translates to:
  /// **'音節分解'**
  String get toneSyllableBreakdown;

  /// No description provided for @toneSyllableNumber.
  ///
  /// In ja, this message translates to:
  /// **'音節 {number}'**
  String toneSyllableNumber(int number);

  /// No description provided for @toneMainConsonant.
  ///
  /// In ja, this message translates to:
  /// **'先頭の子音'**
  String get toneMainConsonant;

  /// No description provided for @toneSyllableType.
  ///
  /// In ja, this message translates to:
  /// **'音節タイプ'**
  String get toneSyllableType;

  /// No description provided for @toneResultPrefix.
  ///
  /// In ja, this message translates to:
  /// **'結果: '**
  String get toneResultPrefix;

  /// No description provided for @toneMarkLabel.
  ///
  /// In ja, this message translates to:
  /// **'声調記号'**
  String get toneMarkLabel;

  /// No description provided for @toneResultTone.
  ///
  /// In ja, this message translates to:
  /// **'結果の声調'**
  String get toneResultTone;

  /// No description provided for @toneShiftFor.
  ///
  /// In ja, this message translates to:
  /// **'{consonantClass}の声調変化'**
  String toneShiftFor(String consonantClass);

  /// No description provided for @toneShiftTableFor.
  ///
  /// In ja, this message translates to:
  /// **'{consonantClass}の声調変化表'**
  String toneShiftTableFor(String consonantClass);

  /// No description provided for @toneRareUsage.
  ///
  /// In ja, this message translates to:
  /// **'例外的な使用（現代では稀）'**
  String get toneRareUsage;

  /// No description provided for @toneAppliedRule.
  ///
  /// In ja, this message translates to:
  /// **'= この単語に適用されている規則'**
  String get toneAppliedRule;

  /// No description provided for @toneLearnMore.
  ///
  /// In ja, this message translates to:
  /// **'声調について詳しく学ぶ'**
  String get toneLearnMore;

  /// No description provided for @toneRuleException.
  ///
  /// In ja, this message translates to:
  /// **'（例外）'**
  String get toneRuleException;

  /// No description provided for @toneExamplePrefix.
  ///
  /// In ja, this message translates to:
  /// **'例: {value}'**
  String toneExamplePrefix(String value);

  /// No description provided for @toneGuideOfferTitle.
  ///
  /// In ja, this message translates to:
  /// **'声調が難しいと答えた方へ'**
  String get toneGuideOfferTitle;

  /// No description provided for @toneGuideOfferBody.
  ///
  /// In ja, this message translates to:
  /// **'5つの声調と、声調の決まり方を図で確認できます'**
  String get toneGuideOfferBody;

  /// No description provided for @vocabRetestOfferTitle.
  ///
  /// In ja, this message translates to:
  /// **'おかえりなさい'**
  String get vocabRetestOfferTitle;

  /// No description provided for @vocabRetestOfferBody.
  ///
  /// In ja, this message translates to:
  /// **'しばらく空いたので、語彙テストでいまの語彙量を測り直しませんか。例文の難しさが今のあなたに合います。'**
  String get vocabRetestOfferBody;

  /// No description provided for @toneGuideTitle.
  ///
  /// In ja, this message translates to:
  /// **'タイ語の声調ガイド'**
  String get toneGuideTitle;

  /// No description provided for @toneGuideHeading.
  ///
  /// In ja, this message translates to:
  /// **'タイ語の声調について'**
  String get toneGuideHeading;

  /// No description provided for @toneGuideIntro.
  ///
  /// In ja, this message translates to:
  /// **'タイ語には5つの声調があり、同じ綴りでも声調によって意味が変わります。声調は、子音文字の種類（高・中・低）、声調記号、音節タイプによって決まります。'**
  String get toneGuideIntro;

  /// No description provided for @toneGuideFiveTones.
  ///
  /// In ja, this message translates to:
  /// **'5つの声調'**
  String get toneGuideFiveTones;

  /// No description provided for @toneGuideConsonantClasses.
  ///
  /// In ja, this message translates to:
  /// **'子音クラス'**
  String get toneGuideConsonantClasses;

  /// No description provided for @toneLeadingHBody.
  ///
  /// In ja, this message translates to:
  /// **'一部の低子音の前に ห がつくと、発音せず高子音の声調規則に従います。'**
  String get toneLeadingHBody;

  /// No description provided for @toneGuideToneMarks.
  ///
  /// In ja, this message translates to:
  /// **'声調記号'**
  String get toneGuideToneMarks;

  /// No description provided for @toneGuideSyllableTypes.
  ///
  /// In ja, this message translates to:
  /// **'音節タイプ'**
  String get toneGuideSyllableTypes;

  /// No description provided for @toneGuideShiftTable.
  ///
  /// In ja, this message translates to:
  /// **'声調変化表'**
  String get toneGuideShiftTable;

  /// No description provided for @toneGuideShiftTableIntro.
  ///
  /// In ja, this message translates to:
  /// **'子音クラスごとに、声調記号と音節タイプの組み合わせで決まる声調を示します。'**
  String get toneGuideShiftTableIntro;

  /// No description provided for @toneGuideLetterCount.
  ///
  /// In ja, this message translates to:
  /// **'{count}文字'**
  String toneGuideLetterCount(int count);

  /// No description provided for @toneMidDesc.
  ///
  /// In ja, this message translates to:
  /// **'音の高さが平らで変化しない声調です。'**
  String get toneMidDesc;

  /// No description provided for @toneMidExample.
  ///
  /// In ja, this message translates to:
  /// **'กา (gaa) カラス'**
  String get toneMidExample;

  /// No description provided for @toneLowDesc.
  ///
  /// In ja, this message translates to:
  /// **'低い音から始まり、少し下がる声調です。'**
  String get toneLowDesc;

  /// No description provided for @toneLowExample.
  ///
  /// In ja, this message translates to:
  /// **'ก่า (gàa) ガランガル'**
  String get toneLowExample;

  /// No description provided for @toneFallingDesc.
  ///
  /// In ja, this message translates to:
  /// **'高い音から低く落ちる声調です。'**
  String get toneFallingDesc;

  /// No description provided for @toneFallingExample.
  ///
  /// In ja, this message translates to:
  /// **'ก้า (gâa) 歩み'**
  String get toneFallingExample;

  /// No description provided for @toneHighDesc.
  ///
  /// In ja, this message translates to:
  /// **'高い音で始まり、さらに上がる声調です。'**
  String get toneHighDesc;

  /// No description provided for @toneHighExample.
  ///
  /// In ja, this message translates to:
  /// **'ก๊า (gáa) 〜だよ（語尾）'**
  String get toneHighExample;

  /// No description provided for @toneRisingDesc.
  ///
  /// In ja, this message translates to:
  /// **'低い音から高く上がる声調です。'**
  String get toneRisingDesc;

  /// No description provided for @toneRisingExample.
  ///
  /// In ja, this message translates to:
  /// **'ก๋า (gǎa) 〜だね（語尾）'**
  String get toneRisingExample;

  /// No description provided for @toneMarkMaiEkDesc.
  ///
  /// In ja, this message translates to:
  /// **'第1声調記号。子音クラスによって異なる声調になります。'**
  String get toneMarkMaiEkDesc;

  /// No description provided for @toneMarkMaiThoDesc.
  ///
  /// In ja, this message translates to:
  /// **'第2声調記号。子音クラスによって異なる声調になります。'**
  String get toneMarkMaiThoDesc;

  /// No description provided for @toneMarkMaiTriDesc.
  ///
  /// In ja, this message translates to:
  /// **'第3声調記号。中子音で使用。低子音・高子音では例外的です。'**
  String get toneMarkMaiTriDesc;

  /// No description provided for @toneMarkMaiChattawaDesc.
  ///
  /// In ja, this message translates to:
  /// **'第4声調記号。中子音で使用。低子音・高子音では例外的です。'**
  String get toneMarkMaiChattawaDesc;

  /// No description provided for @loadingNextTip.
  ///
  /// In ja, this message translates to:
  /// **'次の Tips'**
  String get loadingNextTip;

  /// No description provided for @loadingReadSentence.
  ///
  /// In ja, this message translates to:
  /// **'例文を読む'**
  String get loadingReadSentence;

  /// No description provided for @loadingStartSummaryQuiz.
  ///
  /// In ja, this message translates to:
  /// **'まとめクイズを解く'**
  String get loadingStartSummaryQuiz;

  /// No description provided for @loadTip_toneSuay_head.
  ///
  /// In ja, this message translates to:
  /// **'タイ人に「キレイ」と言ったつもりが「ついてないね」になる話'**
  String get loadTip_toneSuay_head;

  /// No description provided for @loadTip_toneSuay_thai.
  ///
  /// In ja, this message translates to:
  /// **'สวย sǔai（上がる）＝美しい\nซวย suai（平ら）＝ついてない'**
  String get loadTip_toneSuay_thai;

  /// No description provided for @loadTip_toneSuay_point.
  ///
  /// In ja, this message translates to:
  /// **'違いは声調だけ。褒めるときは語尾をくいっと上げて。'**
  String get loadTip_toneSuay_point;

  /// No description provided for @loadTip_maiPenRai_head.
  ///
  /// In ja, this message translates to:
  /// **'タイで一番聞く言葉、ไม่เป็นไร mâi pen rai（マイペンライ）'**
  String get loadTip_maiPenRai_head;

  /// No description provided for @loadTip_maiPenRai_thai.
  ///
  /// In ja, this message translates to:
  /// **'「大丈夫」「気にしないで」「どういたしまして」まで、これ1つ。'**
  String get loadTip_maiPenRai_thai;

  /// No description provided for @loadTip_maiPenRai_point.
  ///
  /// In ja, this message translates to:
  /// **'ぶつかっても、遅れても、お礼を言われても、マイペンライ。'**
  String get loadTip_maiPenRai_point;

  /// No description provided for @loadTip_silentMark_head.
  ///
  /// In ja, this message translates to:
  /// **'タイ語には「この文字は読まない」という印がある'**
  String get loadTip_silentMark_head;

  /// No description provided for @loadTip_silentMark_thai.
  ///
  /// In ja, this message translates to:
  /// **'จันทร์ jan（月）\n→ ทร์ は読まない'**
  String get loadTip_silentMark_thai;

  /// No description provided for @loadTip_silentMark_point.
  ///
  /// In ja, this message translates to:
  /// **'文字の上の ์ が目印。外来語によく出てきます。'**
  String get loadTip_silentMark_point;

  /// No description provided for @loadTip_number11_head.
  ///
  /// In ja, this message translates to:
  /// **'タイ語の数字、末尾の1に注意'**
  String get loadTip_number11_head;

  /// No description provided for @loadTip_number11_thai.
  ///
  /// In ja, this message translates to:
  /// **'1＝หนึ่ง nʉ̀ng\n11＝สิบเอ็ด sìp èt\n21＝ยี่สิบเอ็ด yîi sìp èt'**
  String get loadTip_number11_thai;

  /// No description provided for @loadTip_number11_point.
  ///
  /// In ja, this message translates to:
  /// **'2桁以上で末尾の1は「エット」、20は「ソーン」ではなく「イー」。値段で必ず出てきます。'**
  String get loadTip_number11_point;

  /// No description provided for @loadTip_classifier_head.
  ///
  /// In ja, this message translates to:
  /// **'タイ語にも「〜本」「〜枚」がある'**
  String get loadTip_classifier_head;

  /// No description provided for @loadTip_classifier_thai.
  ///
  /// In ja, this message translates to:
  /// **'คน khon 人\nตัว tua 動物・服\nอัน an 小物\n\nหมาสองตัว mǎa sɔ̌ɔng tua＝犬 2 匹'**
  String get loadTip_classifier_thai;

  /// No description provided for @loadTip_classifier_point.
  ///
  /// In ja, this message translates to:
  /// **'仕組みは日本語と同じで、置く場所が後ろなだけ。'**
  String get loadTip_classifier_point;

  /// No description provided for @loadTip_price_head.
  ///
  /// In ja, this message translates to:
  /// **'市場で一番使うひとこと'**
  String get loadTip_price_head;

  /// No description provided for @loadTip_price_thai.
  ///
  /// In ja, this message translates to:
  /// **'อันนี้เท่าไร\nan-níi thâw rài\n＝これいくら？'**
  String get loadTip_price_thai;

  /// No description provided for @loadTip_price_point.
  ///
  /// In ja, this message translates to:
  /// **'最後に ครับ khráp／คะ khá を付ければ丁寧に。\n聞き取れなかったら電卓を差し出すのも定番です。'**
  String get loadTip_price_point;

  /// No description provided for @loadTip_wai_head.
  ///
  /// In ja, this message translates to:
  /// **'タイの合掌あいさつ「ワイ」🙏 手の高さで相手が変わります。'**
  String get loadTip_wai_head;

  /// No description provided for @loadTip_wai_thai.
  ///
  /// In ja, this message translates to:
  /// **'同年代 → 胸の高さ\n目上 → 鼻の高さ'**
  String get loadTip_wai_thai;

  /// No description provided for @loadTip_wai_point.
  ///
  /// In ja, this message translates to:
  /// **'年下からワイされたら、軽く手を合わせて返せばOK。'**
  String get loadTip_wai_point;

  /// No description provided for @loadTip_finalEight_head.
  ///
  /// In ja, this message translates to:
  /// **'タイ文字の子音は44字あるのに、語末の音は8つだけ'**
  String get loadTip_finalEight_head;

  /// No description provided for @loadTip_finalEight_thai.
  ///
  /// In ja, this message translates to:
  /// **'k／t／p／n／m／ng／y／w'**
  String get loadTip_finalEight_thai;

  /// No description provided for @loadTip_finalEight_point.
  ///
  /// In ja, this message translates to:
  /// **'บ・ป・พ・ภ・ฟ は語末では全部 p。\n綴りが違っても同じ音に聞こえるのはこのせいです。'**
  String get loadTip_finalEight_point;

  /// No description provided for @loadTip_pronoun_head.
  ///
  /// In ja, this message translates to:
  /// **'タイ語の「私」は男女で違う'**
  String get loadTip_pronoun_head;

  /// No description provided for @loadTip_pronoun_thai.
  ///
  /// In ja, this message translates to:
  /// **'ผม phǒm＝私（男性）\nดิฉัน dì-chǎn＝私（女性・改まった場面）\nฉัน chǎn＝私（くだけた場面）'**
  String get loadTip_pronoun_thai;

  /// No description provided for @loadTip_pronoun_point.
  ///
  /// In ja, this message translates to:
  /// **'自己紹介の最初の一語で、性別も場面も出ます。'**
  String get loadTip_pronoun_point;

  /// No description provided for @loadTip_politeEnding_head.
  ///
  /// In ja, this message translates to:
  /// **'女性の丁寧な語尾 ค่ะ khâ、質問のときだけ形が変わる'**
  String get loadTip_politeEnding_head;

  /// No description provided for @loadTip_politeEnding_thai.
  ///
  /// In ja, this message translates to:
  /// **'答える：ค่ะ khâ（下がる）\n聞く：คะ khá（高い）\n\nกินไหมคะ kin mǎi khá＝食べますか？\nกินแล้วค่ะ kin lɛ́ɛw khâ＝もう食べました'**
  String get loadTip_politeEnding_thai;

  /// No description provided for @loadTip_politeEnding_point.
  ///
  /// In ja, this message translates to:
  /// **'男性は ครับ khráp のままでOK。'**
  String get loadTip_politeEnding_point;

  /// No description provided for @loadTip_aiTwoLetters_head.
  ///
  /// In ja, this message translates to:
  /// **'タイ語の「アイ」には字が2つある'**
  String get loadTip_aiTwoLetters_head;

  /// No description provided for @loadTip_aiTwoLetters_thai.
  ///
  /// In ja, this message translates to:
  /// **'ไ（ไป pai 行く）\nใ（ใจ jai 心）'**
  String get loadTip_aiTwoLetters_thai;

  /// No description provided for @loadTip_aiTwoLetters_point.
  ///
  /// In ja, this message translates to:
  /// **'音はまったく同じ（昔は ใ を別の音で読んでいた名残）。ใ を使う単語は20語だけなので、そっちを覚えれば残りは全部 ไ です。'**
  String get loadTip_aiTwoLetters_point;

  /// No description provided for @loadTip_thaiDigits_head.
  ///
  /// In ja, this message translates to:
  /// **'タイには独自の数字もある'**
  String get loadTip_thaiDigits_head;

  /// No description provided for @loadTip_thaiDigits_thai.
  ///
  /// In ja, this message translates to:
  /// **'๐ ๑ ๒ ๓ ๔ ๕ ๖ ๗ ๘ ๙\n0 1 2 3 4 5 6 7 8 9'**
  String get loadTip_thaiDigits_thai;

  /// No description provided for @loadTip_thaiDigits_point.
  ///
  /// In ja, this message translates to:
  /// **'ふだんは算用数字が多いけど、お寺や公文書、紙幣で見かけます。\n観光地の入場料では、タイ人料金だけタイ数字で書かれていることもあります。\n๒๕ は25。'**
  String get loadTip_thaiDigits_point;

  /// No description provided for @loadTip_kinKhaaw_head.
  ///
  /// In ja, this message translates to:
  /// **'タイの「こんにちは」代わりのひとこと'**
  String get loadTip_kinKhaaw_head;

  /// No description provided for @loadTip_kinKhaaw_thai.
  ///
  /// In ja, this message translates to:
  /// **'กินข้าวหรือยัง\nkin khâaw rʉ̌ʉ yang\n＝ご飯食べた？'**
  String get loadTip_kinKhaaw_thai;

  /// No description provided for @loadTip_kinKhaaw_point.
  ///
  /// In ja, this message translates to:
  /// **'本当に食事の誘いとは限りません。「食べたよ」なら กินแล้ว kin lɛ́ɛw で返せばOK。'**
  String get loadTip_kinKhaaw_point;

  /// No description provided for @loadTip_aroi_head.
  ///
  /// In ja, this message translates to:
  /// **'タイ料理を食べたら、まずこれ'**
  String get loadTip_aroi_head;

  /// No description provided for @loadTip_aroi_thai.
  ///
  /// In ja, this message translates to:
  /// **'อร่อย à-ròi＝おいしい\nอร่อยมาก à-ròi mâak＝とてもおいしい'**
  String get loadTip_aroi_thai;

  /// No description provided for @loadTip_aroi_point.
  ///
  /// In ja, this message translates to:
  /// **'マー（mâak）を後ろに付けるだけ。お店の人がかなり喜んでくれます。'**
  String get loadTip_aroi_point;

  /// No description provided for @loadTip_khothot_head.
  ///
  /// In ja, this message translates to:
  /// **'ขอโทษ khɔ̌ɔ thôot は「ごめんなさい」だけじゃない'**
  String get loadTip_khothot_head;

  /// No description provided for @loadTip_khothot_thai.
  ///
  /// In ja, this message translates to:
  /// **'・謝るとき\n・「すみません」と人を呼ぶとき\n・人の前を通るとき'**
  String get loadTip_khothot_thai;

  /// No description provided for @loadTip_khothot_point.
  ///
  /// In ja, this message translates to:
  /// **'日本語の「すみません」とほぼ同じ感覚で使えます。'**
  String get loadTip_khothot_point;

  /// No description provided for @loadTip_chaiMai_head.
  ///
  /// In ja, this message translates to:
  /// **'タイ語の「はい」は、質問の動詞で答える'**
  String get loadTip_chaiMai_head;

  /// No description provided for @loadTip_chaiMai_thai.
  ///
  /// In ja, this message translates to:
  /// **'ใช่ไหม châi mǎi＝そうですか？\n→ ใช่ châi＝そうです\n\nไปไหม pai mǎi＝行く？\n→ ไป pai＝行く\n→ ไม่ไป mâi pai＝行かない'**
  String get loadTip_chaiMai_thai;

  /// No description provided for @loadTip_chaiMai_point.
  ///
  /// In ja, this message translates to:
  /// **'「はい」の一語より、動詞をくり返すのが自然です。'**
  String get loadTip_chaiMai_point;

  /// No description provided for @loadTip_maiEkTho_head.
  ///
  /// In ja, this message translates to:
  /// **'声調記号 ้ は、子音で声が変わる'**
  String get loadTip_maiEkTho_head;

  /// No description provided for @loadTip_maiEkTho_thai.
  ///
  /// In ja, this message translates to:
  /// **'บ้าน bâan 家 → 下がる（中子音）\nน้ำ náam 水 → 高い（低子音）'**
  String get loadTip_maiEkTho_thai;

  /// No description provided for @loadTip_maiEkTho_point.
  ///
  /// In ja, this message translates to:
  /// **'同じ記号でも、付く子音のグループで声調が違います。'**
  String get loadTip_maiEkTho_point;

  /// No description provided for @loadTip_eating_head.
  ///
  /// In ja, this message translates to:
  /// **'タイ料理の食べ方'**
  String get loadTip_eating_head;

  /// No description provided for @loadTip_eating_thai.
  ///
  /// In ja, this message translates to:
  /// **'右手にスプーン、左手にフォーク。\nフォークでスプーンに寄せて、スプーンで口へ。'**
  String get loadTip_eating_thai;

  /// No description provided for @loadTip_eating_point.
  ///
  /// In ja, this message translates to:
  /// **'箸を使うのは麺料理のときだけ。\nフォークを口に入れないのがマナーです。'**
  String get loadTip_eating_point;

  /// No description provided for @loadTip_temple_head.
  ///
  /// In ja, this message translates to:
  /// **'タイのお寺に行くときの3つのマナー'**
  String get loadTip_temple_head;

  /// No description provided for @loadTip_temple_thai.
  ///
  /// In ja, this message translates to:
  /// **'・靴を脱ぐ\n・肩と膝を隠す服で\n・仏像より高い位置に座らない'**
  String get loadTip_temple_thai;

  /// No description provided for @loadTip_temple_point.
  ///
  /// In ja, this message translates to:
  /// **'短パン・タンクトップだと入れないお寺もあります。'**
  String get loadTip_temple_point;

  /// No description provided for @loadTip_songkran_head.
  ///
  /// In ja, this message translates to:
  /// **'タイのお正月は4月'**
  String get loadTip_songkran_head;

  /// No description provided for @loadTip_songkran_thai.
  ///
  /// In ja, this message translates to:
  /// **'สงกรานต์ sǒngkraan（ソンクラーン）\n毎年4月13〜15日'**
  String get loadTip_songkran_thai;

  /// No description provided for @loadTip_songkran_point.
  ///
  /// In ja, this message translates to:
  /// **'水をかけ合って新年を祝うお祭り。\n街中で水をかけられても、笑って สุขสันต์วันสงกรานต์ sùk-sǎn wan sǒngkraan（ソンクラーンおめでとう）。'**
  String get loadTip_songkran_point;

  /// No description provided for @loadTip_loyKrathong_head.
  ///
  /// In ja, this message translates to:
  /// **'タイの灯篭流し「ローイクラトン」'**
  String get loadTip_loyKrathong_head;

  /// No description provided for @loadTip_loyKrathong_thai.
  ///
  /// In ja, this message translates to:
  /// **'ลอยกระทง lɔɔi kràthong\nลอย lɔɔi＝浮かべる\nกระทง kràthong＝灯篭'**
  String get loadTip_loyKrathong_thai;

  /// No description provided for @loadTip_loyKrathong_point.
  ///
  /// In ja, this message translates to:
  /// **'陰暦12月の満月の夜、川に灯篭を流して水の精霊に感謝します。'**
  String get loadTip_loyKrathong_point;

  /// No description provided for @loadTip_cluster_head.
  ///
  /// In ja, this message translates to:
  /// **'タイ語には子音2つを続けて読む音がある'**
  String get loadTip_cluster_head;

  /// No description provided for @loadTip_cluster_thai.
  ///
  /// In ja, this message translates to:
  /// **'ปลา plaa 魚\nกรุง krung 都\nขวา khwǎa 右'**
  String get loadTip_cluster_thai;

  /// No description provided for @loadTip_cluster_point.
  ///
  /// In ja, this message translates to:
  /// **'「プ・ラー」と分けず「プラー」と一息で。'**
  String get loadTip_cluster_point;

  /// No description provided for @loadTip_ueaVowel_head.
  ///
  /// In ja, this message translates to:
  /// **'日本人が一番苦手なタイ語の母音、เอือ ʉa'**
  String get loadTip_ueaVowel_head;

  /// No description provided for @loadTip_ueaVowel_thai.
  ///
  /// In ja, this message translates to:
  /// **'เมือง mʉang 街・国\nเรือ rʉa 船\nเสือ sʉ̌a 虎'**
  String get loadTip_ueaVowel_thai;

  /// No description provided for @loadTip_ueaVowel_point.
  ///
  /// In ja, this message translates to:
  /// **'口を「イ」の形にして「ウ」と言ってから「ア」へ。'**
  String get loadTip_ueaVowel_point;

  /// No description provided for @loadTip_tha_head.
  ///
  /// In ja, this message translates to:
  /// **'タイ語の「彼女」と「あなた」は同じ単語'**
  String get loadTip_tha_head;

  /// No description provided for @loadTip_tha_thai.
  ///
  /// In ja, this message translates to:
  /// **'เธอ thəə'**
  String get loadTip_tha_thai;

  /// No description provided for @loadTip_tha_point.
  ///
  /// In ja, this message translates to:
  /// **'恋人や親しい相手への「あなた」にも、話題の「彼女」にも使います。\n歌やドラマのセリフで本当によく出てきます。'**
  String get loadTip_tha_point;

  /// No description provided for @loadTip_555_head.
  ///
  /// In ja, this message translates to:
  /// **'タイ語で「笑」は 555'**
  String get loadTip_555_head;

  /// No description provided for @loadTip_555_thai.
  ///
  /// In ja, this message translates to:
  /// **'5＝ห้า hâa\n555＝ฮ่าฮ่าฮ่า hâa hâa hâa'**
  String get loadTip_555_thai;

  /// No description provided for @loadTip_555_point.
  ///
  /// In ja, this message translates to:
  /// **'数字の5の読みが笑い声と同じだから。SNSやチャットで、笑うほど5が増えます。'**
  String get loadTip_555_point;

  /// No description provided for @loadTip_maiYamok_head.
  ///
  /// In ja, this message translates to:
  /// **'タイ語の ๆ は「もう一回」の記号'**
  String get loadTip_maiYamok_head;

  /// No description provided for @loadTip_maiYamok_thai.
  ///
  /// In ja, this message translates to:
  /// **'เด็กๆ dèk dèk 子どもたち\nช้าๆ cháa cháa ゆっくり\nเร็วๆ reo reo 早く早く'**
  String get loadTip_maiYamok_thai;

  /// No description provided for @loadTip_maiYamok_point.
  ///
  /// In ja, this message translates to:
  /// **'前の語をくり返して読みます。複数や強調になります。'**
  String get loadTip_maiYamok_point;

  /// No description provided for @loadTip_noSpaces_head.
  ///
  /// In ja, this message translates to:
  /// **'タイ語は単語の間にスペースを入れない'**
  String get loadTip_noSpaces_head;

  /// No description provided for @loadTip_noSpaces_thai.
  ///
  /// In ja, this message translates to:
  /// **'ฉันชอบกินข้าวผัด\nchǎn chɔ̂ɔp kin khâaw phàt\n私はチャーハンが好き'**
  String get loadTip_noSpaces_thai;

  /// No description provided for @loadTip_noSpaces_point.
  ///
  /// In ja, this message translates to:
  /// **'スペースは文や句の区切りに入れます。単語の切れ目は、知っている単語から見つけていきます。'**
  String get loadTip_noSpaces_point;

  /// No description provided for @loadTip_finalR_head.
  ///
  /// In ja, this message translates to:
  /// **'語末の ร と ล は「n」と読む'**
  String get loadTip_finalR_head;

  /// No description provided for @loadTip_finalR_thai.
  ///
  /// In ja, this message translates to:
  /// **'อาหาร aahǎan 料理\nพร phɔɔn 祝福\nฟุตบอล fútbɔɔn サッカー'**
  String get loadTip_finalR_thai;

  /// No description provided for @loadTip_finalR_point.
  ///
  /// In ja, this message translates to:
  /// **'語頭では r・l なのに、語末では n になります。'**
  String get loadTip_finalR_point;

  /// No description provided for @loadTip_fourS_head.
  ///
  /// In ja, this message translates to:
  /// **'タイ文字には「s」の字が4つある'**
  String get loadTip_fourS_head;

  /// No description provided for @loadTip_fourS_thai.
  ///
  /// In ja, this message translates to:
  /// **'ส（เสือ sʉ̌a 虎）\nซ（โซ่ sôo 鎖）\nศ（ศาลา sǎalaa 東屋）\nษ（ฤๅษี rʉʉsǐi 仙人）'**
  String get loadTip_fourS_thai;

  /// No description provided for @loadTip_fourS_point.
  ///
  /// In ja, this message translates to:
  /// **'語頭ではどれも s の音。ศ・ษ は主にサンスクリット由来の語の綴りに使われます。'**
  String get loadTip_fourS_point;

  /// No description provided for @loadTip_krengJai_head.
  ///
  /// In ja, this message translates to:
  /// **'タイ人が大事にする気持ち、เกรงใจ kreeng jai'**
  String get loadTip_krengJai_head;

  /// No description provided for @loadTip_krengJai_thai.
  ///
  /// In ja, this message translates to:
  /// **'相手に迷惑をかけたくない、気をつかわせたくない、という気持ち。日本語の「遠慮」に近い言葉です。'**
  String get loadTip_krengJai_thai;

  /// No description provided for @loadTip_krengJai_point.
  ///
  /// In ja, this message translates to:
  /// **'ไม่ต้องเกรงใจ mâi tɔ̂ng kreeng jai\n遠慮しないで'**
  String get loadTip_krengJai_point;

  /// No description provided for @loadTip_paiNaiMaa_head.
  ///
  /// In ja, this message translates to:
  /// **'「どこ行ってたの？」はタイのあいさつ'**
  String get loadTip_paiNaiMaa_head;

  /// No description provided for @loadTip_paiNaiMaa_thai.
  ///
  /// In ja, this message translates to:
  /// **'ไปไหนมา pai nǎi maa どこ行ってたの？\nไปไหน pai nǎi どこ行くの？'**
  String get loadTip_paiNaiMaa_thai;

  /// No description provided for @loadTip_paiNaiMaa_point.
  ///
  /// In ja, this message translates to:
  /// **'あいさつ代わりにも使われ、詳しい行き先を求めていないことも多い声かけ。\nไปธุระมา pai thúrá maa（用事でね）くらいで返せばOKです。'**
  String get loadTip_paiNaiMaa_point;

  /// No description provided for @loadTip_diao_head.
  ///
  /// In ja, this message translates to:
  /// **'เดี๋ยว dǐao は「ちょっと待って」にも「あとで」にもなる'**
  String get loadTip_diao_head;

  /// No description provided for @loadTip_diao_thai.
  ///
  /// In ja, this message translates to:
  /// **'เดี๋ยวก่อน dǐao kɔ̀ɔn ちょっと待って\nเดี๋ยวมา dǐao maa すぐ戻る\nเดี๋ยวค่อยทำ dǐao khɔ̂i tham あとでやる'**
  String get loadTip_diao_thai;

  /// No description provided for @loadTip_diao_point.
  ///
  /// In ja, this message translates to:
  /// **'「すぐ」がどれくらいかは人によります。'**
  String get loadTip_diao_point;

  /// No description provided for @loadTip_nickname_head.
  ///
  /// In ja, this message translates to:
  /// **'タイ人はほぼ全員ニックネームがある'**
  String get loadTip_nickname_head;

  /// No description provided for @loadTip_nickname_thai.
  ///
  /// In ja, this message translates to:
  /// **'ชื่อเล่น chʉ̂ʉ lên ニックネーム\n\n本名が長いこともあり、ふだんは短いニックネームで呼び合います。職場でも使います。'**
  String get loadTip_nickname_thai;

  /// No description provided for @loadTip_nickname_point.
  ///
  /// In ja, this message translates to:
  /// **'กุ้ง kûng エビ\nมด mót アリ\nเบียร์ bia ビール'**
  String get loadTip_nickname_point;

  /// No description provided for @loadTip_buddhistYear_head.
  ///
  /// In ja, this message translates to:
  /// **'タイの年は西暦＋543'**
  String get loadTip_buddhistYear_head;

  /// No description provided for @loadTip_buddhistYear_thai.
  ///
  /// In ja, this message translates to:
  /// **'พ.ศ. phɔɔ sɔ̌ɔ 仏暦'**
  String get loadTip_buddhistYear_thai;

  /// No description provided for @loadTip_buddhistYear_point.
  ///
  /// In ja, this message translates to:
  /// **'西暦2026年は仏暦2569年。公的な書類やカレンダー、ニュースの日付はこの年で書かれます。'**
  String get loadTip_buddhistYear_point;

  /// No description provided for @loadTip_thaiTime_head.
  ///
  /// In ja, this message translates to:
  /// **'タイ語の時刻は時間帯で言い方が変わる'**
  String get loadTip_thaiTime_head;

  /// No description provided for @loadTip_thaiTime_thai.
  ///
  /// In ja, this message translates to:
  /// **'午前2時 ตีสอง tii sɔ̌ɔng\n朝7時 เจ็ดโมงเช้า jèt moong cháao\n午後2時 บ่ายสองโมง bàai sɔ̌ɔng moong\n夜8時 สองทุ่ม sɔ̌ɔng thûm'**
  String get loadTip_thaiTime_thai;

  /// No description provided for @loadTip_thaiTime_point.
  ///
  /// In ja, this message translates to:
  /// **'夜8時が「2」になるのは、夜7時から数え直すから。'**
  String get loadTip_thaiTime_point;

  /// No description provided for @loadTip_rue_head.
  ///
  /// In ja, this message translates to:
  /// **'44の子音に入らない特別な字'**
  String get loadTip_rue_head;

  /// No description provided for @loadTip_rue_thai.
  ///
  /// In ja, this message translates to:
  /// **'ฤ rʉ／ri\n\nฤดู rʉ́duu 季節\nอังกฤษ angkrìt イギリス・英語'**
  String get loadTip_rue_thai;

  /// No description provided for @loadTip_rue_point.
  ///
  /// In ja, this message translates to:
  /// **'子音の数には入らず、母音の仲間として扱われる字。サンスクリット由来の語に出てきます。'**
  String get loadTip_rue_point;

  /// No description provided for @loadTip_oAng_head.
  ///
  /// In ja, this message translates to:
  /// **'อ は母音の「土台」になる子音'**
  String get loadTip_oAng_head;

  /// No description provided for @loadTip_oAng_thai.
  ///
  /// In ja, this message translates to:
  /// **'อ่าน àan 読む\nอิ่ม ìm お腹いっぱい\nอ้วน ûan 太っている'**
  String get loadTip_oAng_thai;

  /// No description provided for @loadTip_oAng_point.
  ///
  /// In ja, this message translates to:
  /// **'母音記号の多くは単独で書けないので、母音から始まる語は อ を土台にして書きます。\nพ่อ phɔ̂ɔ（父）のように、母音 ɔɔ にもなります。'**
  String get loadTip_oAng_point;

  /// No description provided for @loadTip_similarLetters_head.
  ///
  /// In ja, this message translates to:
  /// **'タイ文字はちょっとの違いで別の字'**
  String get loadTip_similarLetters_head;

  /// No description provided for @loadTip_similarLetters_thai.
  ///
  /// In ja, this message translates to:
  /// **'ด d／ต t\nดี dii 良い・ตา taa 目\n\nบ b／ป p\nบิน bin 飛ぶ・ปิด pìt 閉める'**
  String get loadTip_similarLetters_thai;

  /// No description provided for @loadTip_similarLetters_point.
  ///
  /// In ja, this message translates to:
  /// **'ป は縦線が上に飛び出し、ต は頭がギザギザ。ここを見れば区別できます。'**
  String get loadTip_similarLetters_point;

  /// No description provided for @loadTip_hoNam_head.
  ///
  /// In ja, this message translates to:
  /// **'読まない ห で声調が変わる'**
  String get loadTip_hoNam_head;

  /// No description provided for @loadTip_hoNam_thai.
  ///
  /// In ja, this message translates to:
  /// **'มา maa 来る\nหมา mǎa 犬\n\nหนู nǔu ネズミ\nหวาน wǎan 甘い'**
  String get loadTip_hoNam_thai;

  /// No description provided for @loadTip_hoNam_point.
  ///
  /// In ja, this message translates to:
  /// **'ง ญ น ม ย ร ล ว の前の ห は読まず、後ろの字を高子音として声調を決めます。'**
  String get loadTip_hoNam_point;

  /// No description provided for @loadTip_oNam_head.
  ///
  /// In ja, this message translates to:
  /// **'読まない อ で声調が変わる単語は4つだけ'**
  String get loadTip_oNam_head;

  /// No description provided for @loadTip_oNam_thai.
  ///
  /// In ja, this message translates to:
  /// **'อยู่ yùu いる\nอย่า yàa 〜するな\nอย่าง yàang 〜のように\nอยาก yàak 〜したい'**
  String get loadTip_oNam_thai;

  /// No description provided for @loadTip_oNam_point.
  ///
  /// In ja, this message translates to:
  /// **'覚え方は อย่าอยู่อย่างอยาก yàa yùu yàang yàak（ない物ねだりで暮らすな）。'**
  String get loadTip_oNam_point;

  /// No description provided for @loadTip_sabaai_head.
  ///
  /// In ja, this message translates to:
  /// **'สบาย sabaai は「元気」も「楽」も「気持ちいい」も'**
  String get loadTip_sabaai_head;

  /// No description provided for @loadTip_sabaai_thai.
  ///
  /// In ja, this message translates to:
  /// **'สบายดีไหม sabaai dii mǎi 元気？\nสบายๆ sabaai sabaai 気楽に\nไม่สบาย mâi sabaai 体調が悪い'**
  String get loadTip_sabaai_thai;

  /// No description provided for @loadTip_sabaai_point.
  ///
  /// In ja, this message translates to:
  /// **'ไม่สบาย mâi sabaai はふつう「具合が悪い」の意味になるので注意。'**
  String get loadTip_sabaai_point;

  /// No description provided for @loadTip_jaiWords_head.
  ///
  /// In ja, this message translates to:
  /// **'ใจ jai（心）でできた言葉が多い'**
  String get loadTip_jaiWords_head;

  /// No description provided for @loadTip_jaiWords_thai.
  ///
  /// In ja, this message translates to:
  /// **'ใจดี jai dii 優しい\nใจร้อน jai rɔ́ɔn 短気（心が熱い）\nใจเย็น jai yen 落ち着いた（心が涼しい）\nเสียใจ sǐa jai 残念・悲しい'**
  String get loadTip_jaiWords_thai;

  /// No description provided for @loadTip_jaiWords_point.
  ///
  /// In ja, this message translates to:
  /// **'「ใจเย็นๆ jai yen yen」は「落ち着いて」の定番。'**
  String get loadTip_jaiWords_point;

  /// No description provided for @loadTip_na_head.
  ///
  /// In ja, this message translates to:
  /// **'文末の นะ ná で柔らかく・親しげになる'**
  String get loadTip_na_head;

  /// No description provided for @loadTip_na_thai.
  ///
  /// In ja, this message translates to:
  /// **'ไปนะ pai ná 行くね\nขอบคุณนะ khɔ̀ɔp khun ná ありがとうね\nอย่าลืมนะ yàa lʉʉm ná 忘れないでね'**
  String get loadTip_na_thai;

  /// No description provided for @loadTip_na_point.
  ///
  /// In ja, this message translates to:
  /// **'柔らかくしたり、親しみを込めて念押ししたり。日本語の「ね」「よ」に近い感覚です。'**
  String get loadTip_na_point;

  /// No description provided for @loadTip_khrapReply_head.
  ///
  /// In ja, this message translates to:
  /// **'ครับ khráp・ค่ะ khâ だけで「はい」になる'**
  String get loadTip_khrapReply_head;

  /// No description provided for @loadTip_khrapReply_thai.
  ///
  /// In ja, this message translates to:
  /// **'名前を呼ばれたら ครับ khráp／ค่ะ khâ\n話を聞きながらの相づちも ครับ khráp／ค่ะ khâ'**
  String get loadTip_khrapReply_thai;

  /// No description provided for @loadTip_khrapReply_point.
  ///
  /// In ja, this message translates to:
  /// **'文末に付ける語尾だけど、単独でも返事として使えます。'**
  String get loadTip_khrapReply_point;

  /// No description provided for @loadTip_jaa_head.
  ///
  /// In ja, this message translates to:
  /// **'「はい」をくだけて言うと จ้า jâa'**
  String get loadTip_jaa_head;

  /// No description provided for @loadTip_jaa_thai.
  ///
  /// In ja, this message translates to:
  /// **'ครับ khráp／ค่ะ khâ はい（丁寧）\nจ้า jâa はーい（くだけた）'**
  String get loadTip_jaa_thai;

  /// No description provided for @loadTip_jaa_point.
  ///
  /// In ja, this message translates to:
  /// **'呼ばれたときの返事のほか、ขอบคุณจ้า khɔ̀ɔp khun jâa（ありがとね）のように語尾にも付けます。友だち・家族・チャットで使います。'**
  String get loadTip_jaa_point;

  /// No description provided for @loadTip_phiNong_head.
  ///
  /// In ja, this message translates to:
  /// **'タイでは他人も「兄・姉」「弟・妹」と呼ぶ'**
  String get loadTip_phiNong_head;

  /// No description provided for @loadTip_phiNong_thai.
  ///
  /// In ja, this message translates to:
  /// **'พี่ phîi 年上（兄・姉）\nน้อง nɔ́ɔng 年下（弟・妹）'**
  String get loadTip_phiNong_thai;

  /// No description provided for @loadTip_phiNong_point.
  ///
  /// In ja, this message translates to:
  /// **'血縁がなくても、店員さんを น้อง nɔ́ɔng と呼ぶなど、親しみを込めて使うことがあります。\nพี่ต้น phîi tôn（トンさん）のように名前の前にも付けます。'**
  String get loadTip_phiNong_point;

  /// No description provided for @loadTip_baht_head.
  ///
  /// In ja, this message translates to:
  /// **'タイのお金はバーツとサタン'**
  String get loadTip_baht_head;

  /// No description provided for @loadTip_baht_thai.
  ///
  /// In ja, this message translates to:
  /// **'บาท bàat バーツ\nสตางค์ sataang サタン\n100สตางค์ sataang＝1บาท bàat\n\nยี่สิบบาท yîi sìp bàat 20バーツ'**
  String get loadTip_baht_thai;

  /// No description provided for @loadTip_baht_point.
  ///
  /// In ja, this message translates to:
  /// **'お札は20・50・100・500・1000バーツ。サタンの硬貨は今ではあまり見かけません。'**
  String get loadTip_baht_point;

  /// No description provided for @loadTip_order_head.
  ///
  /// In ja, this message translates to:
  /// **'屋台で「大盛り」は พิเศษ phísèet（特別）'**
  String get loadTip_order_head;

  /// No description provided for @loadTip_order_thai.
  ///
  /// In ja, this message translates to:
  /// **'ผัดไทยพิเศษ phàt thai phísèet＝パッタイ大盛り'**
  String get loadTip_order_thai;

  /// No description provided for @loadTip_order_point.
  ///
  /// In ja, this message translates to:
  /// **'料理名のあとに付けます。店によって具や麺が増え、追加料金になることが多いです。'**
  String get loadTip_order_point;

  /// No description provided for @loadTip_khaiDao_head.
  ///
  /// In ja, this message translates to:
  /// **'「目玉焼きものせて」は เอาไข่ดาวด้วย'**
  String get loadTip_khaiDao_head;

  /// No description provided for @loadTip_khaiDao_thai.
  ///
  /// In ja, this message translates to:
  /// **'เอาไข่ดาวด้วย ao khài daao dûai＝目玉焼きものせて'**
  String get loadTip_khaiDao_thai;

  /// No description provided for @loadTip_khaiDao_point.
  ///
  /// In ja, this message translates to:
  /// **'文末の ด้วย dûai で「〜も」と付け足します。ガパオご飯の定番の頼み方です。'**
  String get loadTip_khaiDao_point;

  /// No description provided for @loadTip_klapBaan_head.
  ///
  /// In ja, this message translates to:
  /// **'屋台で「持ち帰り」は เอากลับบ้าน'**
  String get loadTip_klapBaan_head;

  /// No description provided for @loadTip_klapBaan_thai.
  ///
  /// In ja, this message translates to:
  /// **'เอากลับบ้าน ao klàp bâan＝持ち帰り\nกินที่นี่ kin thîi nîi＝ここで食べる'**
  String get loadTip_klapBaan_thai;

  /// No description provided for @loadTip_klapBaan_point.
  ///
  /// In ja, this message translates to:
  /// **'直訳は「家に持って帰る」。注文のときによく聞かれます。'**
  String get loadTip_klapBaan_point;

  /// No description provided for @loadTip_dayColors_head.
  ///
  /// In ja, this message translates to:
  /// **'タイでは曜日ごとに色がある'**
  String get loadTip_dayColors_head;

  /// No description provided for @loadTip_dayColors_thai.
  ///
  /// In ja, this message translates to:
  /// **'日 赤／月 黄／火 ピンク／水 緑\n木 オレンジ／金 水色／土 紫\n\nสีเหลือง sǐi lʉ̌ang 黄色'**
  String get loadTip_dayColors_thai;

  /// No description provided for @loadTip_dayColors_point.
  ///
  /// In ja, this message translates to:
  /// **'生まれた曜日の色を大事にする人も多く、服やお守りの色選びにも使われます。'**
  String get loadTip_dayColors_point;

  /// No description provided for @loadTip_tuktuk_head.
  ///
  /// In ja, this message translates to:
  /// **'トゥクトゥクやバイタクは乗る前に値段を確認'**
  String get loadTip_tuktuk_head;

  /// No description provided for @loadTip_tuktuk_thai.
  ///
  /// In ja, this message translates to:
  /// **'ตุ๊กตุ๊ก túk túk トゥクトゥク\nไป…เท่าไหร่ pai … thâorài 〜までいくら？'**
  String get loadTip_tuktuk_thai;

  /// No description provided for @loadTip_tuktuk_point.
  ///
  /// In ja, this message translates to:
  /// **'トゥクトゥクは基本的にメーターなし。バイタクは料金表があることも多いですが、どちらも乗る前に値段を確かめると安心です。'**
  String get loadTip_tuktuk_point;

  /// No description provided for @loadTip_penCan_head.
  ///
  /// In ja, this message translates to:
  /// **'「（習って）できる」は動詞のあとに เป็น pen'**
  String get loadTip_penCan_head;

  /// No description provided for @loadTip_penCan_thai.
  ///
  /// In ja, this message translates to:
  /// **'ทำอาหารเป็น tham aahǎan pen＝料理ができる\nว่ายน้ำเป็น wâai náam pen＝泳げる'**
  String get loadTip_penCan_thai;

  /// No description provided for @loadTip_penCan_point.
  ///
  /// In ja, this message translates to:
  /// **'習って身につけた「できる」です。'**
  String get loadTip_penCan_point;

  /// No description provided for @loadTip_thamPen_head.
  ///
  /// In ja, this message translates to:
  /// **'「〜のふり」は ทำเป็น tham pen'**
  String get loadTip_thamPen_head;

  /// No description provided for @loadTip_thamPen_thai.
  ///
  /// In ja, this message translates to:
  /// **'ทำเป็นไม่รู้ tham pen mâi rúu＝知らないふりをする\nทำเป็นใจดี tham pen jai dii＝優しいふりをする'**
  String get loadTip_thamPen_thai;

  /// No description provided for @loadTip_thamPen_point.
  ///
  /// In ja, this message translates to:
  /// **'ทำเป็น tham pen＋様子で「〜のふり」。皮肉っぽく聞こえます。'**
  String get loadTip_thamPen_point;

  /// No description provided for @loadTip_klai_head.
  ///
  /// In ja, this message translates to:
  /// **'「近い」と「遠い」が、声調だけの違い'**
  String get loadTip_klai_head;

  /// No description provided for @loadTip_klai_thai.
  ///
  /// In ja, this message translates to:
  /// **'ใกล้ klâi（下がる）＝近い\nไกล klai（平ら）＝遠い'**
  String get loadTip_klai_thai;

  /// No description provided for @loadTip_klai_point.
  ///
  /// In ja, this message translates to:
  /// **'道を聞いて「ใกล้ klâi」と言われたら近い。平らに「ไกล klai」なら覚悟して。'**
  String get loadTip_klai_point;

  /// No description provided for @loadTip_khaaw_head.
  ///
  /// In ja, this message translates to:
  /// **'「カーオ」は3つある'**
  String get loadTip_khaaw_head;

  /// No description provided for @loadTip_khaaw_thai.
  ///
  /// In ja, this message translates to:
  /// **'ข้าว khâaw（下がる）＝ご飯\nข่าว khàaw（低い）＝ニュース\nขาว khǎaw（上がる）＝白い'**
  String get loadTip_khaaw_thai;

  /// No description provided for @loadTip_khaaw_point.
  ///
  /// In ja, this message translates to:
  /// **'ข้าวขาว khâaw khǎaw は「白いご飯」。声調を変えて続けて言う練習にぴったり。'**
  String get loadTip_khaaw_point;

  /// No description provided for @loadTip_suea_head.
  ///
  /// In ja, this message translates to:
  /// **'「服」を買いに行って「虎」を探す人になる'**
  String get loadTip_suea_head;

  /// No description provided for @loadTip_suea_thai.
  ///
  /// In ja, this message translates to:
  /// **'เสื้อ sʉ̂a（下がる）＝服\nเสือ sʉ̌a（上がる）＝虎'**
  String get loadTip_suea_thai;

  /// No description provided for @loadTip_suea_point.
  ///
  /// In ja, this message translates to:
  /// **'違いは記号 ้ ひとつ。服屋では上から下ろすように言いましょう。'**
  String get loadTip_suea_point;

  /// No description provided for @loadTip_maiMai_head.
  ///
  /// In ja, this message translates to:
  /// **'タイ人も笑う早口言葉「マイ・マイ・マイ・マイ・マイ」'**
  String get loadTip_maiMai_head;

  /// No description provided for @loadTip_maiMai_thai.
  ///
  /// In ja, this message translates to:
  /// **'ไม้ใหม่ไม่ไหม้ไหม\nmái mài mâi mâi mǎi\n新しい木は燃えないの？'**
  String get loadTip_maiMai_thai;

  /// No description provided for @loadTip_maiMai_point.
  ///
  /// In ja, this message translates to:
  /// **'ไม้ mái 木／ใหม่ mài 新しい／ไม่ mâi 〜ない／ไหม้ mâi 燃える／ไหม mǎi 〜か？\n全部「マイ」、違いは声調だけ。'**
  String get loadTip_maiMai_point;

  /// No description provided for @loadTip_puu_head.
  ///
  /// In ja, this message translates to:
  /// **'「カニ」と「おじいちゃん」は記号ひとつの差'**
  String get loadTip_puu_head;

  /// No description provided for @loadTip_puu_thai.
  ///
  /// In ja, this message translates to:
  /// **'ปู puu（平ら）＝カニ\nปู่ pùu（低い）＝父方の祖父'**
  String get loadTip_puu_thai;

  /// No description provided for @loadTip_puu_point.
  ///
  /// In ja, this message translates to:
  /// **'シーフード屋で ปู่ pùu と言うと、おじいちゃんを注文することに。'**
  String get loadTip_puu_point;

  /// No description provided for @loadTip_paa_head.
  ///
  /// In ja, this message translates to:
  /// **'「パー」で、投げる・森・おばさん'**
  String get loadTip_paa_head;

  /// No description provided for @loadTip_paa_thai.
  ///
  /// In ja, this message translates to:
  /// **'ปา paa（平ら）＝投げる\nป่า pàa（低い）＝森\nป้า pâa（下がる）＝おばさん'**
  String get loadTip_paa_thai;

  /// No description provided for @loadTip_paa_point.
  ///
  /// In ja, this message translates to:
  /// **'ป้า pâa は親の姉のほか、年上の女性への呼びかけにも使います。'**
  String get loadTip_paa_point;

  /// No description provided for @loadTip_checkBin_head.
  ///
  /// In ja, this message translates to:
  /// **'タイのお店で「お会計」はこれ'**
  String get loadTip_checkBin_head;

  /// No description provided for @loadTip_checkBin_thai.
  ///
  /// In ja, this message translates to:
  /// **'เช็คบิล chék bin\nเก็บเงินด้วย kèp ngən dûay'**
  String get loadTip_checkBin_thai;

  /// No description provided for @loadTip_checkBin_point.
  ///
  /// In ja, this message translates to:
  /// **'เช็คบิล chék bin は英語の check bill から。屋台なら เก็บเงินด้วย kèp ngən dûay＋ครับ khráp・ค่ะ khâ が自然です。'**
  String get loadTip_checkBin_point;

  /// No description provided for @loadTip_maiPhet_head.
  ///
  /// In ja, this message translates to:
  /// **'タイ料理で、まず覚えたい「辛さ」の頼み方'**
  String get loadTip_maiPhet_head;

  /// No description provided for @loadTip_maiPhet_thai.
  ///
  /// In ja, this message translates to:
  /// **'ไม่เผ็ด mâi phèt 辛くしないで\nเผ็ดนิดหน่อย phèt nít nɔ̀i 少し辛く\nเผ็ดมาก phèt mâak すごく辛く'**
  String get loadTip_maiPhet_thai;

  /// No description provided for @loadTip_maiPhet_point.
  ///
  /// In ja, this message translates to:
  /// **'「少し」でもタイ基準。不安なら ไม่เผ็ด mâi phèt から。'**
  String get loadTip_maiPhet_point;

  /// No description provided for @loadTip_hongNaam_head.
  ///
  /// In ja, this message translates to:
  /// **'旅行でいちばん助かるひとこと'**
  String get loadTip_hongNaam_head;

  /// No description provided for @loadTip_hongNaam_thai.
  ///
  /// In ja, this message translates to:
  /// **'ห้องน้ำอยู่ที่ไหน\nhɔ̂ng náam yùu thîi nǎi\nトイレはどこですか？'**
  String get loadTip_hongNaam_thai;

  /// No description provided for @loadTip_hongNaam_point.
  ///
  /// In ja, this message translates to:
  /// **'ห้องน้ำ hɔ̂ng náam は「水の部屋」。最後に ครับ khráp・ค่ะ khâ を付けると丁寧です。'**
  String get loadTip_hongNaam_point;

  /// No description provided for @loadTip_araiKorDai_head.
  ///
  /// In ja, this message translates to:
  /// **'「何でもいい」は、疑問詞＋ก็ได้ kɔ̂ɔ dâai'**
  String get loadTip_araiKorDai_head;

  /// No description provided for @loadTip_araiKorDai_thai.
  ///
  /// In ja, this message translates to:
  /// **'อะไรก็ได้ à-rai kɔ̂ɔ dâai 何でもいい\nที่ไหนก็ได้ thîi nǎi kɔ̂ɔ dâai どこでもいい\nเมื่อไหร่ก็ได้ mʉ̂a-rài kɔ̂ɔ dâai いつでもいい'**
  String get loadTip_araiKorDai_thai;

  /// No description provided for @loadTip_araiKorDai_point.
  ///
  /// In ja, this message translates to:
  /// **'疑問詞を入れ替えるだけで使い回せます。'**
  String get loadTip_araiKorDai_point;

  /// No description provided for @loadTip_suuSuu_head.
  ///
  /// In ja, this message translates to:
  /// **'タイ語の「がんばって！」は สู้ๆ sûu sûu'**
  String get loadTip_suuSuu_head;

  /// No description provided for @loadTip_suuSuu_thai.
  ///
  /// In ja, this message translates to:
  /// **'สู้ๆ sûu sûu\nสู้ๆน้า sûu sûu náa やわらかく、かわいく\nสู้เว้ย sûu wə́əi 親しい相手に荒っぽく'**
  String get loadTip_suuSuu_thai;

  /// No description provided for @loadTip_suuSuu_point.
  ///
  /// In ja, this message translates to:
  /// **'สู้ sûu は「戦う」。試験前の友達にも、推しにも使えます。'**
  String get loadTip_suuSuu_point;

  /// No description provided for @loadTip_keng_head.
  ///
  /// In ja, this message translates to:
  /// **'タイ語の「すごい！上手！」は เก่ง kèng'**
  String get loadTip_keng_head;

  /// No description provided for @loadTip_keng_thai.
  ///
  /// In ja, this message translates to:
  /// **'เก่งจัง kèng jang すごいね\nพูดไทยเก่ง phûut thai kèng タイ語が上手'**
  String get loadTip_keng_thai;

  /// No description provided for @loadTip_keng_point.
  ///
  /// In ja, this message translates to:
  /// **'タイ語を少し話すと、よく言われる言葉。返事は ยังไม่เก่ง yang mâi kèng（まだまだです）。'**
  String get loadTip_keng_point;

  /// No description provided for @loadTip_khitThueng_head.
  ///
  /// In ja, this message translates to:
  /// **'「会いたい」「恋しい」は คิดถึง khít thʉ̌ng'**
  String get loadTip_khitThueng_head;

  /// No description provided for @loadTip_khitThueng_thai.
  ///
  /// In ja, this message translates to:
  /// **'คิดถึง khít thʉ̌ng\nคิดถึงนะ khít thʉ̌ng ná 会いたいな'**
  String get loadTip_khitThueng_thai;

  /// No description provided for @loadTip_khitThueng_point.
  ///
  /// In ja, this message translates to:
  /// **'直訳は「〜のことを考える」。恋人にも家族にも、タイ料理にも使えます。'**
  String get loadTip_khitThueng_point;

  /// No description provided for @loadTip_yinDii_head.
  ///
  /// In ja, this message translates to:
  /// **'初対面のあいさつ「はじめまして」'**
  String get loadTip_yinDii_head;

  /// No description provided for @loadTip_yinDii_thai.
  ///
  /// In ja, this message translates to:
  /// **'ยินดีที่ได้รู้จัก\nyin-dii thîi dâai rúu-jàk'**
  String get loadTip_yinDii_thai;

  /// No description provided for @loadTip_yinDii_point.
  ///
  /// In ja, this message translates to:
  /// **'ยินดี yin-dii 嬉しい／ที่ได้ thîi dâai 〜できて／รู้จัก rúu-jàk 知り合う\n「知り合えて嬉しい」という言い方です。'**
  String get loadTip_yinDii_point;

  /// No description provided for @loadTip_naam_head.
  ///
  /// In ja, this message translates to:
  /// **'น้ำ náam は「水」だけじゃない'**
  String get loadTip_naam_head;

  /// No description provided for @loadTip_naam_thai.
  ///
  /// In ja, this message translates to:
  /// **'น้ำส้ม náam sôm オレンジジュース\nน้ำปลา náam plaa ナンプラー\nน้ำตา náam taa 涙'**
  String get loadTip_naam_thai;

  /// No description provided for @loadTip_naam_point.
  ///
  /// In ja, this message translates to:
  /// **'น้ำ náam は液体全般。「みかんの水」「魚の水」「目の水」と組み立てます。'**
  String get loadTip_naam_point;

  /// No description provided for @loadTip_khaawPhat_head.
  ///
  /// In ja, this message translates to:
  /// **'タイ料理の名前は、並べ方がわかると読める'**
  String get loadTip_khaawPhat_head;

  /// No description provided for @loadTip_khaawPhat_thai.
  ///
  /// In ja, this message translates to:
  /// **'ข้าว＋ผัด＋กุ้ง\nkhâaw phàt kûng ご飯＋炒める＋エビ＝エビチャーハン\n\nข้าวต้มปลา khâaw tôm plaa 魚の雑炊（ご飯＋煮る＋魚）'**
  String get loadTip_khaawPhat_thai;

  /// No description provided for @loadTip_khaawPhat_point.
  ///
  /// In ja, this message translates to:
  /// **'主役→調理法→具の順です。'**
  String get loadTip_khaawPhat_point;

  /// No description provided for @loadTip_yiiSip_head.
  ///
  /// In ja, this message translates to:
  /// **'タイ語の 20 は「2つの10」じゃない'**
  String get loadTip_yiiSip_head;

  /// No description provided for @loadTip_yiiSip_thai.
  ///
  /// In ja, this message translates to:
  /// **'10 สิบ sìp\n20 ยี่สิบ yîi-sìp\n30 สามสิบ sǎam-sìp'**
  String get loadTip_yiiSip_thai;

  /// No description provided for @loadTip_yiiSip_point.
  ///
  /// In ja, this message translates to:
  /// **'十の位が2のとき（20〜29）は สอง sɔ̌ɔng（2）ではなく ยี่ yîi を使います。21 は ยี่สิบเอ็ด yîi-sìp-èt。'**
  String get loadTip_yiiSip_point;

  /// No description provided for @loadTip_bigNumbers_head.
  ///
  /// In ja, this message translates to:
  /// **'タイ語には「万」の上に「十万」の単位もある'**
  String get loadTip_bigNumbers_head;

  /// No description provided for @loadTip_bigNumbers_thai.
  ///
  /// In ja, this message translates to:
  /// **'หมื่น mʉ̀ʉn 1万\nแสน sɛ̌ɛn 10万\nล้าน láan 100万'**
  String get loadTip_bigNumbers_thai;

  /// No description provided for @loadTip_bigNumbers_point.
  ///
  /// In ja, this message translates to:
  /// **'10万バーツは หนึ่งแสนบาท nʉ̀ng sɛ̌ɛn bàat。値段や家賃でよく見ます。'**
  String get loadTip_bigNumbers_point;

  /// No description provided for @loadTip_kiiMoong_head.
  ///
  /// In ja, this message translates to:
  /// **'「何時？」と「何時間？」は1語の差'**
  String get loadTip_kiiMoong_head;

  /// No description provided for @loadTip_kiiMoong_thai.
  ///
  /// In ja, this message translates to:
  /// **'กี่โมง kìi moong 何時？\nกี่ชั่วโมง kìi chûa-moong 何時間？'**
  String get loadTip_kiiMoong_thai;

  /// No description provided for @loadTip_kiiMoong_point.
  ///
  /// In ja, this message translates to:
  /// **'バスの出発を聞くなら กี่โมง kìi moong、かかる時間なら กี่ชั่วโมง kìi chûa-moong。'**
  String get loadTip_kiiMoong_point;

  /// No description provided for @loadTip_farang_head.
  ///
  /// In ja, this message translates to:
  /// **'ฝรั่ง fà-ràng は「西洋人」にも「グァバ」にもなる'**
  String get loadTip_farang_head;

  /// No description provided for @loadTip_farang_thai.
  ///
  /// In ja, this message translates to:
  /// **'ฝรั่ง fà-ràng'**
  String get loadTip_farang_thai;

  /// No description provided for @loadTip_farang_point.
  ///
  /// In ja, this message translates to:
  /// **'欧米の人を指すことも、果物のグァバを指すこともあります。屋台の ฝรั่ง fà-ràng はたぶん果物です。\nジャガイモは มันฝรั่ง man fà-ràng（西洋の芋）です。'**
  String get loadTip_farang_point;

  /// No description provided for @loadTip_fin_head.
  ///
  /// In ja, this message translates to:
  /// **'推し活で使えるタイ語、ฟิน fin'**
  String get loadTip_fin_head;

  /// No description provided for @loadTip_fin_thai.
  ///
  /// In ja, this message translates to:
  /// **'ฟิน fin 最高・萌える\nฟินมาก fin mâak 最高すぎる'**
  String get loadTip_fin_thai;

  /// No description provided for @loadTip_fin_point.
  ///
  /// In ja, this message translates to:
  /// **'好きな場面を見て幸せいっぱいの気持ち。ドラマの感想欄でよく見ます。'**
  String get loadTip_fin_point;

  /// No description provided for @loadTip_pang_head.
  ///
  /// In ja, this message translates to:
  /// **'タイのSNSでよく見る ปัง pang'**
  String get loadTip_pang_head;

  /// No description provided for @loadTip_pang_thai.
  ///
  /// In ja, this message translates to:
  /// **'ปัง pang すごい・大当たり\nปังมาก pang mâak めちゃくちゃいい'**
  String get loadTip_pang_thai;

  /// No description provided for @loadTip_pang_point.
  ///
  /// In ja, this message translates to:
  /// **'服・曲・ドラマが大当たりしたときに使います。'**
  String get loadTip_pang_point;

  /// No description provided for @loadTip_chill_head.
  ///
  /// In ja, this message translates to:
  /// **'英語の chill は、タイ語だと「チン」'**
  String get loadTip_chill_head;

  /// No description provided for @loadTip_chill_thai.
  ///
  /// In ja, this message translates to:
  /// **'ชิลๆ chin chin まったり'**
  String get loadTip_chill_thai;

  /// No description provided for @loadTip_chill_point.
  ///
  /// In ja, this message translates to:
  /// **'語末の ล は n と読むので、chill が chin になります。休日の過ごし方を聞かれたら ชิลๆ chin chin でOK。'**
  String get loadTip_chill_point;

  /// No description provided for @loadTip_thee_head.
  ///
  /// In ja, this message translates to:
  /// **'タイ語の เท は「注ぐ」と「すっぽかす」'**
  String get loadTip_thee_head;

  /// No description provided for @loadTip_thee_thai.
  ///
  /// In ja, this message translates to:
  /// **'เท thee\nโดนเท doon thee すっぽかされた・ふられた'**
  String get loadTip_thee_thai;

  /// No description provided for @loadTip_thee_point.
  ///
  /// In ja, this message translates to:
  /// **'もとは水などを「注ぐ・捨てる」。約束を捨てられたイメージです。'**
  String get loadTip_thee_point;

  /// No description provided for @loadTip_faen_head.
  ///
  /// In ja, this message translates to:
  /// **'タイ語の「恋人」は แฟน fɛɛn'**
  String get loadTip_faen_head;

  /// No description provided for @loadTip_faen_thai.
  ///
  /// In ja, this message translates to:
  /// **'แฟน fɛɛn\nมีแฟนไหม mii fɛɛn mǎi 恋人いる？'**
  String get loadTip_faen_thai;

  /// No description provided for @loadTip_faen_point.
  ///
  /// In ja, this message translates to:
  /// **'英語の fan から来た言葉。ファンは แฟนคลับ fɛɛn khláp と言い分けます。'**
  String get loadTip_faen_point;

  /// No description provided for @loadTip_headFeet_head.
  ///
  /// In ja, this message translates to:
  /// **'タイで気をつけたい「頭」と「足」'**
  String get loadTip_headFeet_head;

  /// No description provided for @loadTip_headFeet_thai.
  ///
  /// In ja, this message translates to:
  /// **'頭は体でいちばん大事な所。子どもの頭もなでないのが無難です。'**
  String get loadTip_headFeet_thai;

  /// No description provided for @loadTip_headFeet_point.
  ///
  /// In ja, this message translates to:
  /// **'足は低い所とされ、足で物を指したり、足の裏を人に向けたりは失礼になります。'**
  String get loadTip_headFeet_point;

  /// No description provided for @loadTip_seasons_head.
  ///
  /// In ja, this message translates to:
  /// **'タイの季節は、多くの地域で3つ'**
  String get loadTip_seasons_head;

  /// No description provided for @loadTip_seasons_thai.
  ///
  /// In ja, this message translates to:
  /// **'หน้าร้อน nâa rɔ́ɔn 暑季（3〜5月）\nหน้าฝน nâa fǒn 雨季（6〜10月）\nหน้าหนาว nâa nǎaw 涼季（11〜2月）'**
  String get loadTip_seasons_thai;

  /// No description provided for @loadTip_seasons_point.
  ///
  /// In ja, this message translates to:
  /// **'หน้า nâa は「顔」ですが、ここでは「季節」。時期は目安で、南部は暑季と雨季の2つです。'**
  String get loadTip_seasons_point;

  /// No description provided for @loadTip_convenience_head.
  ///
  /// In ja, this message translates to:
  /// **'タイのコンビニのレジで聞かれるひとこと'**
  String get loadTip_convenience_head;

  /// No description provided for @loadTip_convenience_thai.
  ///
  /// In ja, this message translates to:
  /// **'รับถุงไหม ráp thǔng mǎi 袋いりますか？\nอุ่นไหม ùn mǎi 温めますか？'**
  String get loadTip_convenience_thai;

  /// No description provided for @loadTip_convenience_point.
  ///
  /// In ja, this message translates to:
  /// **'答えは เอา ao（いる）か ไม่เอา mâi ao（いらない）でOK。'**
  String get loadTip_convenience_point;

  /// No description provided for @loadTip_khopJai_head.
  ///
  /// In ja, this message translates to:
  /// **'年下には ขอบใจ khɔ̀ɔp jai で「ありがとう」'**
  String get loadTip_khopJai_head;

  /// No description provided for @loadTip_khopJai_thai.
  ///
  /// In ja, this message translates to:
  /// **'ขอบคุณ khɔ̀ɔp khun 目上・誰にでも\nขอบใจ khɔ̀ɔp jai 年下・親しい人に'**
  String get loadTip_khopJai_thai;

  /// No description provided for @loadTip_khopJai_point.
  ///
  /// In ja, this message translates to:
  /// **'迷ったら ขอบคุณ khɔ̀ɔp khun。年上に ขอบใจ khɔ̀ɔp jai は失礼に聞こえることがあります。'**
  String get loadTip_khopJai_point;

  /// No description provided for @loadTip_paaLung_head.
  ///
  /// In ja, this message translates to:
  /// **'タイでは知らない年上も「おじさん・おばさん」と呼ぶ'**
  String get loadTip_paaLung_head;

  /// No description provided for @loadTip_paaLung_thai.
  ///
  /// In ja, this message translates to:
  /// **'ป้า pâa 年上の女性\nลุง lung 年上の男性\nน้า náa 少し年上の人'**
  String get loadTip_paaLung_thai;

  /// No description provided for @loadTip_paaLung_point.
  ///
  /// In ja, this message translates to:
  /// **'もとは親の兄姉（ป้า pâa・ลุง lung）と、母の弟妹（น้า náa）。屋台の店主にもよく使います。'**
  String get loadTip_paaLung_point;

  /// No description provided for @loadTip_rorHan_head.
  ///
  /// In ja, this message translates to:
  /// **'タイ語の รร は ร หัน rɔɔ hǎn。ั と同じく短い a を表す'**
  String get loadTip_rorHan_head;

  /// No description provided for @loadTip_rorHan_thai.
  ///
  /// In ja, this message translates to:
  /// **'กรรม kam 業（カルマ）\nธรรมชาติ tham-má-châat 自然\nบรรยาย ban-yaai 講義'**
  String get loadTip_rorHan_thai;

  /// No description provided for @loadTip_rorHan_point.
  ///
  /// In ja, this message translates to:
  /// **'後ろに末子音が続けば a（กรรม kam）、続かなければ an（บรร ban）と読みます。'**
  String get loadTip_rorHan_point;

  /// No description provided for @loadTip_weddingCongrats_head.
  ///
  /// In ja, this message translates to:
  /// **'結婚式で新郎新婦にかける一言'**
  String get loadTip_weddingCongrats_head;

  /// No description provided for @loadTip_weddingCongrats_thai.
  ///
  /// In ja, this message translates to:
  /// **'ยินดีด้วยนะ ขอให้รักกันนานๆ\nyin-dii dûai ná, khɔ̌ɔ hâi rák kan naan-naan'**
  String get loadTip_weddingCongrats_thai;

  /// No description provided for @loadTip_weddingCongrats_point.
  ///
  /// In ja, this message translates to:
  /// **'「おめでとう、末永くお幸せに」。ขอให้ khɔ̌ɔ hâi を付ければ、どんな願いも祝福の言葉になります。'**
  String get loadTip_weddingCongrats_point;

  /// No description provided for @loadTip_condolence_head.
  ///
  /// In ja, this message translates to:
  /// **'タイのお葬式で、遺族にかける一言'**
  String get loadTip_condolence_head;

  /// No description provided for @loadTip_condolence_thai.
  ///
  /// In ja, this message translates to:
  /// **'ขอแสดงความเสียใจด้วย\nkhɔ̌ɔ sà-dɛɛng khwaam-sǐa-jai dûai'**
  String get loadTip_condolence_thai;

  /// No description provided for @loadTip_condolence_point.
  ///
  /// In ja, this message translates to:
  /// **'「お悔やみ申し上げます」にあたる定番の言い方。親しい相手なら เสียใจด้วยนะ sǐa-jai dûai ná だけでも伝わります。'**
  String get loadTip_condolence_point;

  /// No description provided for @loadTip_babyNaaKliat_head.
  ///
  /// In ja, this message translates to:
  /// **'タイでは昔、赤ちゃんに「かわいい」と言わなかった'**
  String get loadTip_babyNaaKliat_head;

  /// No description provided for @loadTip_babyNaaKliat_thai.
  ///
  /// In ja, this message translates to:
  /// **'น่าเกลียดน่าชัง\nnâa-klìat nâa-chang'**
  String get loadTip_babyNaaKliat_thai;

  /// No description provided for @loadTip_babyNaaKliat_point.
  ///
  /// In ja, this message translates to:
  /// **'直訳は「醜くて憎らしい」。\n褒めると悪霊に連れて行かれるという言い伝えから、わざと逆の言葉で褒めました。今でも年配の人は、赤ちゃんへの褒め言葉としてこう言います。'**
  String get loadTip_babyNaaKliat_point;

  /// No description provided for @loadTip_elderBlessing_head.
  ///
  /// In ja, this message translates to:
  /// **'目上の人の誕生日に贈る祝福の言葉'**
  String get loadTip_elderBlessing_head;

  /// No description provided for @loadTip_elderBlessing_thai.
  ///
  /// In ja, this message translates to:
  /// **'ขอให้อายุยืน สุขภาพแข็งแรง\nkhɔ̌ɔ hâi aa-yú yʉʉn, sùk-khà-phâap khɛ̌ng-rɛɛng'**
  String get loadTip_elderBlessing_thai;

  /// No description provided for @loadTip_elderBlessing_point.
  ///
  /// In ja, this message translates to:
  /// **'「長生きして、いつまでもお元気で」。目上の人には ขออำนาจคุณพระศรีรัตนตรัย khɔ̌ɔ am-nâat khun-phrá-sǐi-rát-tà-ná-trai（仏法僧の力により）を前に添えると、より丁寧です。'**
  String get loadTip_elderBlessing_point;

  /// No description provided for @loadTip_newHouse_head.
  ///
  /// In ja, this message translates to:
  /// **'新築祝いで贈る、タイらしい一言'**
  String get loadTip_newHouse_head;

  /// No description provided for @loadTip_newHouse_thai.
  ///
  /// In ja, this message translates to:
  /// **'ขอให้อยู่เย็นเป็นสุข\nkhɔ̌ɔ hâi yùu yen pen sùk'**
  String get loadTip_newHouse_thai;

  /// No description provided for @loadTip_newHouse_point.
  ///
  /// In ja, this message translates to:
  /// **'「穏やかに幸せに暮らせますように」。เย็น yen は「涼しい」と「心が穏やか」の両方の意味を持っています。'**
  String get loadTip_newHouse_point;

  /// No description provided for @loadTip_anumodana_head.
  ///
  /// In ja, this message translates to:
  /// **'人の徳積みを一緒に喜ぶ言葉'**
  String get loadTip_anumodana_head;

  /// No description provided for @loadTip_anumodana_thai.
  ///
  /// In ja, this message translates to:
  /// **'อนุโมทนาด้วยนะ\nà-nú-moo-thá-naa dûai ná'**
  String get loadTip_anumodana_thai;

  /// No description provided for @loadTip_anumodana_point.
  ///
  /// In ja, this message translates to:
  /// **'友人の出家やタンブン（寄進）を聞いたら、こう言います。「あなたの功徳を一緒に喜びます」という意味です。'**
  String get loadTip_anumodana_point;

  /// No description provided for @loadTip_saathu_head.
  ///
  /// In ja, this message translates to:
  /// **'お経や祝福の終わりに唱える สาธุ sǎa-thú'**
  String get loadTip_saathu_head;

  /// No description provided for @loadTip_saathu_thai.
  ///
  /// In ja, this message translates to:
  /// **'สาธุ sǎa-thú＝善きかな'**
  String get loadTip_saathu_thai;

  /// No description provided for @loadTip_saathu_point.
  ///
  /// In ja, this message translates to:
  /// **'手を合わせて唱えます。「アーメン」に近い一言です。'**
  String get loadTip_saathu_point;

  /// No description provided for @loadTip_diaoSuay_head.
  ///
  /// In ja, this message translates to:
  /// **'「すぐキレイになるよ」は、タイ語だと脅し文句'**
  String get loadTip_diaoSuay_head;

  /// No description provided for @loadTip_diaoSuay_thai.
  ///
  /// In ja, this message translates to:
  /// **'เดี๋ยวก็สวยหรอก\ndǐao kɔ̂ɔ sǔai rɔ̀ɔk'**
  String get loadTip_diaoSuay_thai;

  /// No description provided for @loadTip_diaoSuay_point.
  ///
  /// In ja, this message translates to:
  /// **'話し言葉の สวย sǔai には「ひどい目にあう」の意味もあり、「今に痛い目を見るよ」になります。注意しても聞かない相手に言う言葉です。'**
  String get loadTip_diaoSuay_point;

  /// No description provided for @loadTip_mot_head.
  ///
  /// In ja, this message translates to:
  /// **'หมด mòt は「全部」にも「尽きる」にもなる'**
  String get loadTip_mot_head;

  /// No description provided for @loadTip_mot_thai.
  ///
  /// In ja, this message translates to:
  /// **'รักหมดใจ rák mòt jai 心から愛する\nหมดใจ mòt jai 愛想が尽きる'**
  String get loadTip_mot_thai;

  /// No description provided for @loadTip_mot_point.
  ///
  /// In ja, this message translates to:
  /// **'前に รัก rák が付けば「心のすべてで」、หมดใจ mòt jai だけなら「気持ちが尽きた」。小さな不満が積もった末に言う言葉です。'**
  String get loadTip_mot_point;

  /// No description provided for @loadTip_maiAo_head.
  ///
  /// In ja, this message translates to:
  /// **'「パクチー抜き」は「パクチー要らない」と言う'**
  String get loadTip_maiAo_head;

  /// No description provided for @loadTip_maiAo_thai.
  ///
  /// In ja, this message translates to:
  /// **'ไม่เอาผักชี mâi ao phàk-chii パクチー要らない\nไม่ใส่ผักชี mâi sài phàk-chii パクチー入れないで'**
  String get loadTip_maiAo_thai;

  /// No description provided for @loadTip_maiAo_point.
  ///
  /// In ja, this message translates to:
  /// **'ไม่เอา mâi ao は「要らない」のほか「もういい」「やめて」にも使える一言。'**
  String get loadTip_maiAo_point;

  /// No description provided for @loadTip_khaoTone_head.
  ///
  /// In ja, this message translates to:
  /// **'เขา（彼・彼女）は、会話では辞書と違う声調で言う'**
  String get loadTip_khaoTone_head;

  /// No description provided for @loadTip_khaoTone_thai.
  ///
  /// In ja, this message translates to:
  /// **'辞書：เขา khǎw（上がる）\n会話：kháw（高い）'**
  String get loadTip_khaoTone_thai;

  /// No description provided for @loadTip_khaoTone_point.
  ///
  /// In ja, this message translates to:
  /// **'会話ではたいてい高い声で言い、SNS では音のとおり เค้า と書くこともあります。'**
  String get loadTip_khaoTone_point;

  /// No description provided for @loadTip_leiSo_head.
  ///
  /// In ja, this message translates to:
  /// **'「雨なので行かない」は、タイ語だと「私 だから 行かない」'**
  String get loadTip_leiSo_head;

  /// No description provided for @loadTip_leiSo_thai.
  ///
  /// In ja, this message translates to:
  /// **'ฝนตก ผมเลยไม่ไป\nfǒn tòk phǒm ləəi mâi pai\n雨 降る 私 だから 行かない\n＝雨なので、私は行かない'**
  String get loadTip_leiSo_thai;

  /// No description provided for @loadTip_leiSo_point.
  ///
  /// In ja, this message translates to:
  /// **'「だから」の เลย ləəi は主語の後ろ、動詞の前。'**
  String get loadTip_leiSo_point;

  /// No description provided for @loadTip_kooLei_head.
  ///
  /// In ja, this message translates to:
  /// **'会話の「だから」は ก็เลย kɔ̂ɔ ləəi'**
  String get loadTip_kooLei_head;

  /// No description provided for @loadTip_kooLei_thai.
  ///
  /// In ja, this message translates to:
  /// **'ฝนตก ก็เลยไม่ไป\nfǒn tòk kɔ̂ɔ ləəi mâi pai\n＝雨なので、行かない'**
  String get loadTip_kooLei_thai;

  /// No description provided for @loadTip_kooLei_point.
  ///
  /// In ja, this message translates to:
  /// **'ก็เลย kɔ̂ɔ ləəi は会話でよく使う「だから」。主語があってもなくても使えます。'**
  String get loadTip_kooLei_point;

  /// No description provided for @loadTip_phro_head.
  ///
  /// In ja, this message translates to:
  /// **'理由をあとから言うなら เพราะ phrɔ́（なぜなら）'**
  String get loadTip_phro_head;

  /// No description provided for @loadTip_phro_thai.
  ///
  /// In ja, this message translates to:
  /// **'ไม่ไปเพราะฝนตก\nmâi pai phrɔ́ fǒn tòk\n＝雨だから行かない'**
  String get loadTip_phro_thai;

  /// No description provided for @loadTip_phro_point.
  ///
  /// In ja, this message translates to:
  /// **'結果を先に言い、理由は เพราะ phrɔ́ のあとに続けます。'**
  String get loadTip_phro_point;

  /// No description provided for @loadTip_daiLeei_head.
  ///
  /// In ja, this message translates to:
  /// **'頼まれたときの「いいよ！」は ได้เลย dâai ləəi'**
  String get loadTip_daiLeei_head;

  /// No description provided for @loadTip_daiLeei_thai.
  ///
  /// In ja, this message translates to:
  /// **'ได้ไหม dâai mǎi＝いい？\nได้เลย dâai ləəi＝もちろん！どうぞ！'**
  String get loadTip_daiLeei_thai;

  /// No description provided for @loadTip_daiLeei_point.
  ///
  /// In ja, this message translates to:
  /// **'ได้ dâai だけでも「いいよ」。เลย ləəi を付けると「遠慮しないで」と気持ちよく引き受ける感じになります。'**
  String get loadTip_daiLeei_point;

  /// No description provided for @loadTip_leiInvite_head.
  ///
  /// In ja, this message translates to:
  /// **'「どうぞどうぞ」は動詞＋เลย ləəi'**
  String get loadTip_leiInvite_head;

  /// No description provided for @loadTip_leiInvite_thai.
  ///
  /// In ja, this message translates to:
  /// **'กินเลย kin ləəi＝どうぞ食べて\nนั่งเลย nâng ləəi＝どうぞ座って\nเอาเลย ao ləəi＝それでいこう！'**
  String get loadTip_leiInvite_thai;

  /// No description provided for @loadTip_leiInvite_point.
  ///
  /// In ja, this message translates to:
  /// **'「待たなくていいよ、遠慮しないで」の気持ちが乗ります。'**
  String get loadTip_leiInvite_point;

  /// No description provided for @loadTip_leiPass_head.
  ///
  /// In ja, this message translates to:
  /// **'タクシーで「行き過ぎた！」は เลย ləəi'**
  String get loadTip_leiPass_head;

  /// No description provided for @loadTip_leiPass_thai.
  ///
  /// In ja, this message translates to:
  /// **'เลยแล้ว ləəi lɛ́ɛw＝もう過ぎちゃった\nเลยไปอีกนิด ləəi pai ìik nít＝もうちょっと先まで'**
  String get loadTip_leiPass_thai;

  /// No description provided for @loadTip_leiPass_point.
  ///
  /// In ja, this message translates to:
  /// **'動詞の เลย ləəi は「通り過ぎる」。「だから」の เลย と同じ語です。'**
  String get loadTip_leiPass_point;

  /// No description provided for @loadTip_leiTaamLeei_head.
  ///
  /// In ja, this message translates to:
  /// **'タイ人がよく言う「まあ、いっか」'**
  String get loadTip_leiTaamLeei_head;

  /// No description provided for @loadTip_leiTaamLeei_thai.
  ///
  /// In ja, this message translates to:
  /// **'เลยตามเลย\nləəi taam ləəi\n過ぎる に従う 過ぎる\n＝成り行きに任せよう'**
  String get loadTip_leiTaamLeei_thai;

  /// No description provided for @loadTip_leiTaamLeei_point.
  ///
  /// In ja, this message translates to:
  /// **'予定がずれても「もうこのままでいいや」と流す言葉。ไม่เป็นไร mâi pen rai に近い感覚です。'**
  String get loadTip_leiTaamLeei_point;

  /// No description provided for @loadTip_meToo_head.
  ///
  /// In ja, this message translates to:
  /// **'「私も行く」は、ก็ を前に置くか ด้วย を後ろに置くか'**
  String get loadTip_meToo_head;

  /// No description provided for @loadTip_meToo_thai.
  ///
  /// In ja, this message translates to:
  /// **'ผมก็ไป phǒm kɔ̂ɔ pai＝私も行く\nผมไปด้วย phǒm pai dûai＝私も（一緒に）行く'**
  String get loadTip_meToo_thai;

  /// No description provided for @loadTip_meToo_point.
  ///
  /// In ja, this message translates to:
  /// **'ก็ kɔ̂ɔ は主語の後ろで「私も同じく」、ด้วย dûai は文の最後で「私も一緒に」の感じです。'**
  String get loadTip_meToo_point;

  /// No description provided for @loadTip_korDai_head.
  ///
  /// In ja, this message translates to:
  /// **'ก็ が付くと「いいよ」が「まあいいけど」になる'**
  String get loadTip_korDai_head;

  /// No description provided for @loadTip_korDai_thai.
  ///
  /// In ja, this message translates to:
  /// **'ได้เลย dâai ləəi＝もちろん！\nก็ได้ kɔ̂ɔ dâai＝まあ、いいよ'**
  String get loadTip_korDai_thai;

  /// No description provided for @loadTip_korDai_point.
  ///
  /// In ja, this message translates to:
  /// **'ก็ได้ kɔ̂ɔ dâai は気が進まないときの「いいよ」。笑顔で引き受けるなら ได้เลย dâai ləəi。'**
  String get loadTip_korDai_point;

  /// No description provided for @loadTip_duayKan_head.
  ///
  /// In ja, this message translates to:
  /// **'「一緒に」は ด้วยกัน dûai kan'**
  String get loadTip_duayKan_head;

  /// No description provided for @loadTip_duayKan_thai.
  ///
  /// In ja, this message translates to:
  /// **'ไปด้วยกัน pai dûai kan＝一緒に行こう\nกินด้วยกัน kin dûai kan＝一緒に食べよう'**
  String get loadTip_duayKan_thai;

  /// No description provided for @loadTip_duayKan_point.
  ///
  /// In ja, this message translates to:
  /// **'動詞のあとに ด้วยกัน dûai kan を付けると「一緒に」。'**
  String get loadTip_duayKan_point;

  /// No description provided for @loadTip_duayWith_head.
  ///
  /// In ja, this message translates to:
  /// **'「手で食べる」の「で」は ด้วย dûai'**
  String get loadTip_duayWith_head;

  /// No description provided for @loadTip_duayWith_thai.
  ///
  /// In ja, this message translates to:
  /// **'กินด้วยมือ kin dûai mʉʉ＝手で食べる\nเขียนด้วยปากกา khǐan dûai pàak-kaa＝ペンで書く'**
  String get loadTip_duayWith_thai;

  /// No description provided for @loadTip_duayWith_point.
  ///
  /// In ja, this message translates to:
  /// **'名詞の前の ด้วย dûai は、道具や手段の「〜で」。'**
  String get loadTip_duayWith_point;

  /// No description provided for @loadTip_duayPlease_head.
  ///
  /// In ja, this message translates to:
  /// **'「助けて！」は ช่วยด้วย chûai dûai'**
  String get loadTip_duayPlease_head;

  /// No description provided for @loadTip_duayPlease_thai.
  ///
  /// In ja, this message translates to:
  /// **'ช่วยด้วย chûai dûai＝助けて！\nเก็บเงินด้วย kèp ngən dûai＝お会計お願いします'**
  String get loadTip_duayPlease_thai;

  /// No description provided for @loadTip_duayPlease_point.
  ///
  /// In ja, this message translates to:
  /// **'文末の ด้วย dûai は「お願い」の気持ちを足します。'**
  String get loadTip_duayPlease_point;

  /// No description provided for @loadTip_thaaKor_head.
  ///
  /// In ja, this message translates to:
  /// **'「もし〜なら」は、ถ้า と ก็ で挟む'**
  String get loadTip_thaaKor_head;

  /// No description provided for @loadTip_thaaKor_thai.
  ///
  /// In ja, this message translates to:
  /// **'ถ้าฝนตก ก็ไม่ไป\nthâa fǒn tòk kɔ̂ɔ mâi pai\nもし 雨 降る なら 行かない\n＝もし雨なら行かない'**
  String get loadTip_thaaKor_thai;

  /// No description provided for @loadTip_thaaKor_point.
  ///
  /// In ja, this message translates to:
  /// **'ก็ kɔ̂ɔ は省いても通じます。'**
  String get loadTip_thaaKor_point;

  /// No description provided for @loadTip_korExcuse_head.
  ///
  /// In ja, this message translates to:
  /// **'言い訳の「だって〜」は文頭の ก็'**
  String get loadTip_korExcuse_head;

  /// No description provided for @loadTip_korExcuse_thai.
  ///
  /// In ja, this message translates to:
  /// **'ก็ไม่รู้นี่\nkɔ̂ɔ mâi rúu nîi\n＝だって知らなかったんだもん'**
  String get loadTip_korExcuse_thai;

  /// No description provided for @loadTip_korExcuse_point.
  ///
  /// In ja, this message translates to:
  /// **'会話でよく出る、軽い言い返しです。'**
  String get loadTip_korExcuse_point;

  /// No description provided for @loadTip_hai_head.
  ///
  /// In ja, this message translates to:
  /// **'「あげる」は ให้ hâi'**
  String get loadTip_hai_head;

  /// No description provided for @loadTip_hai_thai.
  ///
  /// In ja, this message translates to:
  /// **'ให้ของขวัญ hâi khɔ̌ɔng-khwǎn＝プレゼントをあげる\nให้ดอกไม้ hâi dɔ̀ɔk-máai＝花をあげる'**
  String get loadTip_hai_thai;

  /// No description provided for @loadTip_hai_point.
  ///
  /// In ja, this message translates to:
  /// **'物の前の ให้ hâi は「あげる」。いちばん基本の使い方です。'**
  String get loadTip_hai_point;

  /// No description provided for @loadTip_haiLet_head.
  ///
  /// In ja, this message translates to:
  /// **'「〜させる」「〜させてあげる」は ให้ hâi＋人＋動詞'**
  String get loadTip_haiLet_head;

  /// No description provided for @loadTip_haiLet_thai.
  ///
  /// In ja, this message translates to:
  /// **'ให้เขาไป hâi khǎw pai＝彼を行かせる（行かせてあげる）\nให้ลูกกินผัก hâi lûuk kin phàk＝子どもに野菜を食べさせる'**
  String get loadTip_haiLet_thai;

  /// No description provided for @loadTip_haiLet_point.
  ///
  /// In ja, this message translates to:
  /// **'人＋動詞の前に ให้ hâi を置くと「〜させる」「〜させてあげる」になります。'**
  String get loadTip_haiLet_point;

  /// No description provided for @loadTip_haiFor_head.
  ///
  /// In ja, this message translates to:
  /// **'「〜してあげる」は動詞のあとに ให้ hâi'**
  String get loadTip_haiFor_head;

  /// No description provided for @loadTip_haiFor_thai.
  ///
  /// In ja, this message translates to:
  /// **'ซื้อให้แม่ sʉ́ʉ hâi mɛ̂ɛ＝母に買ってあげる\nถ่ายรูปให้เพื่อน thàai rûup hâi phʉ̂an＝友達に写真を撮ってあげる'**
  String get loadTip_haiFor_thai;

  /// No description provided for @loadTip_haiFor_point.
  ///
  /// In ja, this message translates to:
  /// **'動詞のあとの ให้ hâi は「〜してあげる」。あげる相手は ให้ hâi のあとに置きます。'**
  String get loadTip_haiFor_point;

  /// No description provided for @loadTip_laewKan_head.
  ///
  /// In ja, this message translates to:
  /// **'「じゃあ〜にしよう」は文末に แล้วกัน lɛ́ɛw kan'**
  String get loadTip_laewKan_head;

  /// No description provided for @loadTip_laewKan_thai.
  ///
  /// In ja, this message translates to:
  /// **'เอาอันนี้แล้วกัน ao an-níi lɛ́ɛw kan＝じゃあ、これにしよう\nไปแล้วกัน pai lɛ́ɛw kan＝（迷ったけど）行くことにするよ'**
  String get loadTip_laewKan_thai;

  /// No description provided for @loadTip_laewKan_point.
  ///
  /// In ja, this message translates to:
  /// **'迷ったり話し合ったりした末に、決めるときの一言です。'**
  String get loadTip_laewKan_point;

  /// No description provided for @loadTip_penAs_head.
  ///
  /// In ja, this message translates to:
  /// **'「〜として」は เป็น pen'**
  String get loadTip_penAs_head;

  /// No description provided for @loadTip_penAs_thai.
  ///
  /// In ja, this message translates to:
  /// **'ทำงานเป็นครู tham-ngaan pen khruu＝先生として働く'**
  String get loadTip_penAs_thai;

  /// No description provided for @loadTip_penAs_point.
  ///
  /// In ja, this message translates to:
  /// **'名詞の前の เป็น pen で「〜として」になります。'**
  String get loadTip_penAs_point;

  /// No description provided for @loadTip_penInto_head.
  ///
  /// In ja, this message translates to:
  /// **'「バーツに両替する」の「に」は เป็น pen'**
  String get loadTip_penInto_head;

  /// No description provided for @loadTip_penInto_thai.
  ///
  /// In ja, this message translates to:
  /// **'แลกเงินเป็นบาท lɛ̂ɛk ngən pen bàat＝お金をバーツに両替する'**
  String get loadTip_penInto_thai;

  /// No description provided for @loadTip_penInto_point.
  ///
  /// In ja, this message translates to:
  /// **'別のものに変わるときの「〜に」です。'**
  String get loadTip_penInto_point;

  /// No description provided for @loadTip_paiToo_head.
  ///
  /// In ja, this message translates to:
  /// **'「高すぎる」は、タイ語だと「高い 行く」'**
  String get loadTip_paiToo_head;

  /// No description provided for @loadTip_paiToo_thai.
  ///
  /// In ja, this message translates to:
  /// **'แพงไป phɛɛng pai＝高すぎる\nเผ็ดไป phèt pai＝辛すぎる\nเล็กไป lék pai＝小さすぎる'**
  String get loadTip_paiToo_thai;

  /// No description provided for @loadTip_paiToo_point.
  ///
  /// In ja, this message translates to:
  /// **'形容詞のあとの ไป pai は「行く」ではなく「〜すぎる」。もっと強く言うなら แพงเกินไป phɛɛng kəən pai。'**
  String get loadTip_paiToo_point;

  /// No description provided for @loadTip_paiGone_head.
  ///
  /// In ja, this message translates to:
  /// **'「なくなっちゃった」は หายไป hǎai pai'**
  String get loadTip_paiGone_head;

  /// No description provided for @loadTip_paiGone_thai.
  ///
  /// In ja, this message translates to:
  /// **'หายไป hǎai pai＝なくなっちゃった'**
  String get loadTip_paiGone_thai;

  /// No description provided for @loadTip_paiGone_point.
  ///
  /// In ja, this message translates to:
  /// **'動詞のあとの ไป pai は、何かが離れていく・消えていく感じを足します。'**
  String get loadTip_paiGone_point;

  /// No description provided for @loadTip_khuen_head.
  ///
  /// In ja, this message translates to:
  /// **'「太った」「よくなった」は ขึ้น khʉ̂n で言う'**
  String get loadTip_khuen_head;

  /// No description provided for @loadTip_khuen_thai.
  ///
  /// In ja, this message translates to:
  /// **'อ้วนขึ้น ûan khʉ̂n＝（前より）太った\nดีขึ้น dii khʉ̂n＝よくなった\nแพงขึ้น phɛɛng khʉ̂n＝高くなった'**
  String get loadTip_khuen_thai;

  /// No description provided for @loadTip_khuen_point.
  ///
  /// In ja, this message translates to:
  /// **'形容詞のあとの ขึ้น khʉ̂n（上がる）は、前より量や程度が増えたこと。'**
  String get loadTip_khuen_point;

  /// No description provided for @loadTip_long_head.
  ///
  /// In ja, this message translates to:
  /// **'「痩せた」「安くなった」は ลง long で言う'**
  String get loadTip_long_head;

  /// No description provided for @loadTip_long_thai.
  ///
  /// In ja, this message translates to:
  /// **'ผอมลง phɔ̌ɔm long＝（前より）痩せた\nถูกลง thùuk long＝安くなった\nน้อยลง nɔ́ɔi long＝少なくなった'**
  String get loadTip_long_thai;

  /// No description provided for @loadTip_long_point.
  ///
  /// In ja, this message translates to:
  /// **'形容詞のあとの ลง long（下がる）は、前より量や程度が減ったこと。ขึ้น khʉ̂n の反対です。'**
  String get loadTip_long_point;

  /// No description provided for @loadTip_waiKeep_head.
  ///
  /// In ja, this message translates to:
  /// **'「〜しておく」は ไว้ wái'**
  String get loadTip_waiKeep_head;

  /// No description provided for @loadTip_waiKeep_thai.
  ///
  /// In ja, this message translates to:
  /// **'จองไว้ jɔɔng wái＝予約しておく\nจำไว้ jam wái＝覚えておく\nเปิดไว้ pə̀ət wái＝開けておく'**
  String get loadTip_waiKeep_thai;

  /// No description provided for @loadTip_waiKeep_point.
  ///
  /// In ja, this message translates to:
  /// **'動詞のあとの ไว้ wái（置く）は、あとのために準備したり、そのままにしたりすること。'**
  String get loadTip_waiKeep_point;

  /// No description provided for @loadTip_taeOnly_head.
  ///
  /// In ja, this message translates to:
  /// **'「〜ばかり」は แต่ tɛ̀ɛ（「でも」と同じ語）'**
  String get loadTip_taeOnly_head;

  /// No description provided for @loadTip_taeOnly_thai.
  ///
  /// In ja, this message translates to:
  /// **'กินแต่ขนม kin tɛ̀ɛ khanǒm＝お菓子ばかり食べる\nเล่นแต่มือถือ lên tɛ̀ɛ mʉʉ-thʉ̌ʉ＝スマホばかりいじる'**
  String get loadTip_taeOnly_thai;

  /// No description provided for @loadTip_taeOnly_point.
  ///
  /// In ja, this message translates to:
  /// **'動詞のあとの แต่ tɛ̀ɛ は「でも」ではなく「〜ばかり」。文脈によっては、少し呆れた感じになります。'**
  String get loadTip_taeOnly_point;

  /// No description provided for @loadTip_tang_head.
  ///
  /// In ja, this message translates to:
  /// **'「3時間も！」の「も」は ตั้ง tâng'**
  String get loadTip_tang_head;

  /// No description provided for @loadTip_tang_thai.
  ///
  /// In ja, this message translates to:
  /// **'รอตั้งสามชั่วโมง rɔɔ tâng sǎam chûa-moong＝3時間も待った\nตั้งพันบาท tâng phan bàat＝1000バーツも！'**
  String get loadTip_tang_thai;

  /// No description provided for @loadTip_tang_point.
  ///
  /// In ja, this message translates to:
  /// **'数の前の ตั้ง tâng は「多い！」という驚きです。'**
  String get loadTip_tang_point;

  /// No description provided for @loadTip_eengOnly_head.
  ///
  /// In ja, this message translates to:
  /// **'「たった〜」は数のあとに เอง eeng'**
  String get loadTip_eengOnly_head;

  /// No description provided for @loadTip_eengOnly_thai.
  ///
  /// In ja, this message translates to:
  /// **'ร้อยบาทเอง rɔ́ɔi bàat eeng＝たった100バーツ\nห้านาทีเอง hâa naa-thii eeng＝たった5分'**
  String get loadTip_eengOnly_thai;

  /// No description provided for @loadTip_eengOnly_point.
  ///
  /// In ja, this message translates to:
  /// **'ตั้ง tâng（〜も）の反対で「少ない」気持ち。'**
  String get loadTip_eengOnly_point;

  /// No description provided for @loadTip_khae_head.
  ///
  /// In ja, this message translates to:
  /// **'「〜だけ」は数や量の前に แค่ khɛ̂ɛ'**
  String get loadTip_khae_head;

  /// No description provided for @loadTip_khae_thai.
  ///
  /// In ja, this message translates to:
  /// **'แค่ห้านาที khɛ̂ɛ hâa naa-thii＝5分だけ\nแค่นิดเดียว khɛ̂ɛ nít diao＝ちょっとだけ'**
  String get loadTip_khae_thai;

  /// No description provided for @loadTip_khae_point.
  ///
  /// In ja, this message translates to:
  /// **'แค่ khɛ̂ɛ は前に置く「〜だけ」。数のあとの เอง eeng と違い、位置は前です。'**
  String get loadTip_khae_point;

  /// No description provided for @loadTip_eengSelf_head.
  ///
  /// In ja, this message translates to:
  /// **'「自分で〜する」は動詞のあとに เอง eeng'**
  String get loadTip_eengSelf_head;

  /// No description provided for @loadTip_eengSelf_thai.
  ///
  /// In ja, this message translates to:
  /// **'ทำเอง tham eeng＝自分で作る\nไปเองได้ pai eeng dâai＝自分で行ける'**
  String get loadTip_eengSelf_thai;

  /// No description provided for @loadTip_eengSelf_point.
  ///
  /// In ja, this message translates to:
  /// **'動詞のあとの เอง eeng は「人に頼らず自分で」。数のあとの เอง eeng（たった〜）とは別の使い方です。'**
  String get loadTip_eengSelf_point;

  /// No description provided for @loadTip_thong_head.
  ///
  /// In ja, this message translates to:
  /// **'「お腹が…」と言ったつもりが「妊娠してます」になる話'**
  String get loadTip_thong_head;

  /// No description provided for @loadTip_thong_thai.
  ///
  /// In ja, this message translates to:
  /// **'ท้อง thɔ́ɔng＝お腹・妊娠している\nปวดท้อง pùat thɔ́ɔng＝お腹が痛い'**
  String get loadTip_thong_thai;

  /// No description provided for @loadTip_thong_point.
  ///
  /// In ja, this message translates to:
  /// **'ท้อง thɔ́ɔng だけで「妊娠している」の意味にもなります。痛いときは ปวด pùat（痛む）を前に付けて。'**
  String get loadTip_thong_point;

  /// No description provided for @loadTip_phaeKung_head.
  ///
  /// In ja, this message translates to:
  /// **'エビアレルギーは、タイ語だと「エビに負ける」'**
  String get loadTip_phaeKung_head;

  /// No description provided for @loadTip_phaeKung_thai.
  ///
  /// In ja, this message translates to:
  /// **'แพ้กุ้ง phɛ́ɛ kûng＝エビアレルギー\nแพ้ถั่ว phɛ́ɛ thùa＝豆・ナッツのアレルギー'**
  String get loadTip_phaeKung_thai;

  /// No description provided for @loadTip_phaeKung_point.
  ///
  /// In ja, this message translates to:
  /// **'แพ้ phɛ́ɛ は「負ける」。あとに食べ物を置くと「〜のアレルギーがある」になります。'**
  String get loadTip_phaeKung_point;

  /// No description provided for @loadTip_laaKon_head.
  ///
  /// In ja, this message translates to:
  /// **'教科書の「さようなら」、友達に言うとちょっと重い'**
  String get loadTip_laaKon_head;

  /// No description provided for @loadTip_laaKon_thai.
  ///
  /// In ja, this message translates to:
  /// **'ลาก่อน laa kɔ̀ɔn＝さようなら\nไปก่อนนะ pai kɔ̀ɔn ná＝先に行くね'**
  String get loadTip_laaKon_thai;

  /// No description provided for @loadTip_laaKon_point.
  ///
  /// In ja, this message translates to:
  /// **'ลาก่อน laa kɔ̀ɔn は、もう会わないような別れに使う言葉。普段は ไปก่อนนะ pai kɔ̀ɔn ná で十分です。'**
  String get loadTip_laaKon_point;

  /// No description provided for @loadTip_mao_head.
  ///
  /// In ja, this message translates to:
  /// **'車酔いも二日酔いも、タイ語では เมา mao（酔う）'**
  String get loadTip_mao_head;

  /// No description provided for @loadTip_mao_thai.
  ///
  /// In ja, this message translates to:
  /// **'เมารถ mao rót＝車に酔う\nเมาค้าง mao kháang＝二日酔い'**
  String get loadTip_mao_thai;

  /// No description provided for @loadTip_mao_point.
  ///
  /// In ja, this message translates to:
  /// **'เมา mao だけなら「お酒に酔う」。船酔いは เมาเรือ mao rʉa と、乗り物の名前をあとに置きます。'**
  String get loadTip_mao_point;

  /// No description provided for @loadTip_thongSia_head.
  ///
  /// In ja, this message translates to:
  /// **'旅先でお腹を壊したら、薬局でこのひとこと'**
  String get loadTip_thongSia_head;

  /// No description provided for @loadTip_thongSia_thai.
  ///
  /// In ja, this message translates to:
  /// **'ท้องเสีย thɔ́ɔng sǐa お腹を下しました\nมียาไหม mii yaa mǎi 薬はありますか？'**
  String get loadTip_thongSia_thai;

  /// No description provided for @loadTip_thongSia_point.
  ///
  /// In ja, this message translates to:
  /// **'เสีย sǐa は「壊れる」。日本語の「お腹を壊す」と同じ発想です。'**
  String get loadTip_thongSia_point;

  /// No description provided for @loadTip_kinYaa_head.
  ///
  /// In ja, this message translates to:
  /// **'「薬を飲む」は、タイ語だと「薬を食べる」'**
  String get loadTip_kinYaa_head;

  /// No description provided for @loadTip_kinYaa_thai.
  ///
  /// In ja, this message translates to:
  /// **'กินยา kin yaa＝薬を飲む\nกินน้ำ kin náam＝水を飲む'**
  String get loadTip_kinYaa_thai;

  /// No description provided for @loadTip_kinYaa_point.
  ///
  /// In ja, this message translates to:
  /// **'กิน kin は「食べる」ですが、会話では薬にも水にも使えます。「飲む」には ดื่ม dʉ̀ʉm もありますが、薬にはふつう使いません。'**
  String get loadTip_kinYaa_point;

  /// No description provided for @loadTip_duuMoo_head.
  ///
  /// In ja, this message translates to:
  /// **'「医者に診てもらう」のつもりが「占ってもらう」になる話'**
  String get loadTip_duuMoo_head;

  /// No description provided for @loadTip_duuMoo_thai.
  ///
  /// In ja, this message translates to:
  /// **'ดูหมอ duu mɔ̌ɔ＝占ってもらう\nหาหมอ hǎa mɔ̌ɔ＝医者に行く'**
  String get loadTip_duuMoo_thai;

  /// No description provided for @loadTip_duuMoo_point.
  ///
  /// In ja, this message translates to:
  /// **'ดู duu は「見る」、หมอ mɔ̌ɔ は「医者」。でも並べると占いの意味に。病院に行くときは หา hǎa（探す・訪ねる）を使います。'**
  String get loadTip_duuMoo_point;

  /// No description provided for @loadTip_khaaiNaa_head.
  ///
  /// In ja, this message translates to:
  /// **'「顔を売る」は、タイ語だと「恥をかく」'**
  String get loadTip_khaaiNaa_head;

  /// No description provided for @loadTip_khaaiNaa_thai.
  ///
  /// In ja, this message translates to:
  /// **'ขายหน้า khǎai nâa＝恥をかく\nขายหน้ามาก khǎai nâa mâak＝すごく恥をかいた'**
  String get loadTip_khaaiNaa_thai;

  /// No description provided for @loadTip_khaaiNaa_point.
  ///
  /// In ja, this message translates to:
  /// **'ขาย khǎai は「売る」、หน้า nâa は「顔」。日本語の「顔を売る」は名前を広めることですが、タイ語では面目を失うことです。'**
  String get loadTip_khaaiNaa_point;

  /// No description provided for @loadTip_rotFai_head.
  ///
  /// In ja, this message translates to:
  /// **'タイ語で「火の車」は電車'**
  String get loadTip_rotFai_head;

  /// No description provided for @loadTip_rotFai_thai.
  ///
  /// In ja, this message translates to:
  /// **'รถไฟ rót fai＝電車（車＋火）\nไฟฟ้า fai fáa＝電気（火＋空）'**
  String get loadTip_rotFai_thai;

  /// No description provided for @loadTip_rotFai_point.
  ///
  /// In ja, this message translates to:
  /// **'日本語の「火の車」はお金に困ること。タイ語ではただの電車です。中国語の「火車」も列車のことです。'**
  String get loadTip_rotFai_point;

  /// No description provided for @loadTip_chaang_head.
  ///
  /// In ja, this message translates to:
  /// **'修理を頼んだら、ゾウが来る話'**
  String get loadTip_chaang_head;

  /// No description provided for @loadTip_chaang_thai.
  ///
  /// In ja, this message translates to:
  /// **'ช่าง châang＝職人・修理屋さん\nช้าง cháang＝ゾウ'**
  String get loadTip_chaang_thai;

  /// No description provided for @loadTip_chaang_point.
  ///
  /// In ja, this message translates to:
  /// **'違いは声調だけ。ช่าง châang は下がる音、ช้าง cháang は高い音です。'**
  String get loadTip_chaang_point;

  /// No description provided for @loadTip_dayPlanets_head.
  ///
  /// In ja, this message translates to:
  /// **'タイ語の曜日、日本語と同じ星の名前'**
  String get loadTip_dayPlanets_head;

  /// No description provided for @loadTip_dayPlanets_thai.
  ///
  /// In ja, this message translates to:
  /// **'วันจันทร์ wan jan＝月曜（月）\nวันพุธ wan phút＝水曜（水星）\nวันอาทิตย์ wan aa-thít＝日曜（太陽）'**
  String get loadTip_dayPlanets_thai;

  /// No description provided for @loadTip_dayPlanets_point.
  ///
  /// In ja, this message translates to:
  /// **'7つとも日本語と同じ星。วัน wan は「日」です。'**
  String get loadTip_dayPlanets_point;

  /// No description provided for @loadTip_wanPhutHaircut_head.
  ///
  /// In ja, this message translates to:
  /// **'髪を切りに行ったら、床屋が閉まっている。タイの水曜あるある'**
  String get loadTip_wanPhutHaircut_head;

  /// No description provided for @loadTip_wanPhutHaircut_thai.
  ///
  /// In ja, this message translates to:
  /// **'วันพุธ wan phút＝水曜日\nตัดผม tàt phǒm＝髪を切る'**
  String get loadTip_wanPhutHaircut_thai;

  /// No description provided for @loadTip_wanPhutHaircut_point.
  ///
  /// In ja, this message translates to:
  /// **'水曜日に髪を切ると縁起が悪いとされ、今も水曜に休む床屋があります。昔、王族が水曜に髪を切っていたから、という説もあります。'**
  String get loadTip_wanPhutHaircut_point;

  /// No description provided for @loadTip_noItadakimasu_head.
  ///
  /// In ja, this message translates to:
  /// **'タイ語には「いただきます」が無い'**
  String get loadTip_noItadakimasu_head;

  /// No description provided for @loadTip_noItadakimasu_thai.
  ///
  /// In ja, this message translates to:
  /// **'กินข้าวกัน kin khâaw kan＝ご飯にしよう\nอร่อยไหม à-rɔ̀i mǎi＝おいしい？'**
  String get loadTip_noItadakimasu_thai;

  /// No description provided for @loadTip_noItadakimasu_point.
  ///
  /// In ja, this message translates to:
  /// **'食べる前に決まった一言を言う習慣はありません。代わりに「ご飯にしよう」と声をかけたり、食べながら「おいしい？」と聞いたりします。'**
  String get loadTip_noItadakimasu_point;

  /// No description provided for @loadTip_sawatdiiAllDay_head.
  ///
  /// In ja, this message translates to:
  /// **'タイ語のあいさつは、朝も昼も夜も1つ'**
  String get loadTip_sawatdiiAllDay_head;

  /// No description provided for @loadTip_sawatdiiAllDay_thai.
  ///
  /// In ja, this message translates to:
  /// **'สวัสดี sà-wàt-dii＝おはよう・こんにちは・こんばんは・さようなら'**
  String get loadTip_sawatdiiAllDay_thai;

  /// No description provided for @loadTip_sawatdiiAllDay_point.
  ///
  /// In ja, this message translates to:
  /// **'สวัสดีตอนเช้า sà-wàt-dii tɔɔn cháao（おはようございます）という言い方もありますが、ふだんの会話ではほとんど使いません。'**
  String get loadTip_sawatdiiAllDay_point;

  /// No description provided for @loadTip_askAge_head.
  ///
  /// In ja, this message translates to:
  /// **'タイ人が初対面で年齢を聞くのは、呼び方を決めるため'**
  String get loadTip_askAge_head;

  /// No description provided for @loadTip_askAge_thai.
  ///
  /// In ja, this message translates to:
  /// **'อายุเท่าไร aa-yú thâo-rai＝何歳？\nพี่ phîi＝年上の人\nน้อง nɔ́ɔng＝年下の人'**
  String get loadTip_askAge_thai;

  /// No description provided for @loadTip_askAge_point.
  ///
  /// In ja, this message translates to:
  /// **'失礼な質問ではありません。相手を พี่ phîi と呼ぶか น้อง nɔ́ɔng と呼ぶかが、年齢で決まるからです。'**
  String get loadTip_askAge_point;

  /// No description provided for @loadTip_noKhun_head.
  ///
  /// In ja, this message translates to:
  /// **'タイ語の会話では「あなた」をあまり使わない'**
  String get loadTip_noKhun_head;

  /// No description provided for @loadTip_noKhun_thai.
  ///
  /// In ja, this message translates to:
  /// **'พี่ phîi＝（年上の相手に）あなた\nน้อง nɔ́ɔng＝（年下の相手に）あなた'**
  String get loadTip_noKhun_thai;

  /// No description provided for @loadTip_noKhun_point.
  ///
  /// In ja, this message translates to:
  /// **'相手は名前やニックネーム、พี่ phîi・น้อง nɔ́ɔng で呼びます。相手が分かっていれば、「あなた」にあたる言葉ごと省くことも多いです。'**
  String get loadTip_noKhun_point;

  /// No description provided for @loadTip_selfNickname_head.
  ///
  /// In ja, this message translates to:
  /// **'タイでは大人も、自分のことを名前で呼ぶ'**
  String get loadTip_selfNickname_head;

  /// No description provided for @loadTip_selfNickname_thai.
  ///
  /// In ja, this message translates to:
  /// **'นิดหิวแล้ว nít hǐu lɛ́ɛw＝ニット、お腹すいた'**
  String get loadTip_selfNickname_thai;

  /// No description provided for @loadTip_selfNickname_point.
  ///
  /// In ja, this message translates to:
  /// **'特に女性は、ฉัน chǎn（私）の代わりに自分のニックネームをよく使います。日本だと子どもっぽく聞こえますが、タイでは大人でも普通です。'**
  String get loadTip_selfNickname_point;

  /// No description provided for @loadTip_jaiYen_head.
  ///
  /// In ja, this message translates to:
  /// **'「心が冷たい」は、タイ語だと褒め言葉'**
  String get loadTip_jaiYen_head;

  /// No description provided for @loadTip_jaiYen_thai.
  ///
  /// In ja, this message translates to:
  /// **'ใจเย็น jai yen＝落ち着いている（心＋冷たい）\nใจร้อน jai rɔ́ɔn＝短気（心＋熱い）'**
  String get loadTip_jaiYen_thai;

  /// No description provided for @loadTip_jaiYen_point.
  ///
  /// In ja, this message translates to:
  /// **'日本語の「冷たい人」とは逆で、ใจเย็น jai yen は穏やかな人への褒め言葉です。'**
  String get loadTip_jaiYen_point;

  /// No description provided for @loadTip_tit_head.
  ///
  /// In ja, this message translates to:
  /// **'渋滞も、ドラマにハマるのも、タイ語では「くっつく」'**
  String get loadTip_tit_head;

  /// No description provided for @loadTip_tit_thai.
  ///
  /// In ja, this message translates to:
  /// **'รถติด rót tìt＝渋滞している\nติดซีรีส์ tìt sii-rîi＝ドラマにハマっている'**
  String get loadTip_tit_thai;

  /// No description provided for @loadTip_tit_point.
  ///
  /// In ja, this message translates to:
  /// **'ติด tìt は「くっつく」。車が動けないのも、ドラマから離れられないのも同じ語です。'**
  String get loadTip_tit_point;

  /// No description provided for @loadTip_paakWaan_head.
  ///
  /// In ja, this message translates to:
  /// **'タイ語で「口が甘い」人は、お世辞上手'**
  String get loadTip_paakWaan_head;

  /// No description provided for @loadTip_paakWaan_thai.
  ///
  /// In ja, this message translates to:
  /// **'ปากหวาน pàak wǎan＝お世辞がうまい\nปากหวานจัง pàak wǎan jang＝お世辞がうまいね'**
  String get loadTip_paakWaan_thai;

  /// No description provided for @loadTip_paakWaan_point.
  ///
  /// In ja, this message translates to:
  /// **'ปาก pàak は「口」、หวาน wǎan は「甘い」。うまいことを言って人を喜ばせることで、「本心かな？」という含みもあります。たくさんほめられたときの軽い返しにも。'**
  String get loadTip_paakWaan_point;

  /// No description provided for @loadTip_len_head.
  ///
  /// In ja, this message translates to:
  /// **'「遊ぶ」を動詞のあとに付けると「軽い気持ちで」になる'**
  String get loadTip_len_head;

  /// No description provided for @loadTip_len_thai.
  ///
  /// In ja, this message translates to:
  /// **'พูดเล่น phûut lên＝冗談で言う\nกินเล่น kin lên＝おやつ感覚でつまむ'**
  String get loadTip_len_thai;

  /// No description provided for @loadTip_len_point.
  ///
  /// In ja, this message translates to:
  /// **'เล่น lên は「遊ぶ」。動詞のあとに置くと「本気じゃなく、気軽に」の意味になります。'**
  String get loadTip_len_point;

  /// No description provided for @loadTip_kiiThaan_head.
  ///
  /// In ja, this message translates to:
  /// **'タイのレストランで、席に着く前に聞かれるひとこと'**
  String get loadTip_kiiThaan_head;

  /// No description provided for @loadTip_kiiThaan_thai.
  ///
  /// In ja, this message translates to:
  /// **'กี่ท่าน kìi thâan 何名様ですか？\nสองคน sɔ̌ɔng khon 2人です'**
  String get loadTip_kiiThaan_thai;

  /// No description provided for @loadTip_kiiThaan_point.
  ///
  /// In ja, this message translates to:
  /// **'ท่าน thâan は「〜名様」にあたる丁寧な言い方。自分たちの人数は คน khon（〜人）で答えます。'**
  String get loadTip_kiiThaan_point;

  /// No description provided for @loadTip_thaanNii_head.
  ///
  /// In ja, this message translates to:
  /// **'タイの食堂で「家に帰る？」と聞かれたら、持ち帰りのこと'**
  String get loadTip_thaanNii_head;

  /// No description provided for @loadTip_thaanNii_thai.
  ///
  /// In ja, this message translates to:
  /// **'ทานนี่หรือกลับบ้าน thaan nîi rʉ̌ʉ klàp bâan 店内ですか？持ち帰りですか？\nทานนี่ thaan nîi ここで食べます'**
  String get loadTip_thaanNii_thai;

  /// No description provided for @loadTip_thaanNii_point.
  ///
  /// In ja, this message translates to:
  /// **'กลับบ้าน klàp bâan は「家に帰る」。お店では「持ち帰り」の意味になります。'**
  String get loadTip_thaanNii_point;

  /// No description provided for @loadTip_rapNaam_head.
  ///
  /// In ja, this message translates to:
  /// **'「お水は何にしますか？」と聞かれたら、飲み物の注文'**
  String get loadTip_rapNaam_head;

  /// No description provided for @loadTip_rapNaam_thai.
  ///
  /// In ja, this message translates to:
  /// **'รับน้ำอะไรดี ráp náam à-rai dii お飲み物は何にしますか？\nน้ำเปล่า náam plàao お水をください'**
  String get loadTip_rapNaam_thai;

  /// No description provided for @loadTip_rapNaam_point.
  ///
  /// In ja, this message translates to:
  /// **'น้ำ náam は「水」だけでなく、飲み物全般も指します。お茶やジュースを頼んでも大丈夫。'**
  String get loadTip_rapNaam_point;

  /// No description provided for @loadTip_kinPhet_head.
  ///
  /// In ja, this message translates to:
  /// **'タイ人によく聞かれる「辛いの、食べられる？」'**
  String get loadTip_kinPhet_head;

  /// No description provided for @loadTip_kinPhet_thai.
  ///
  /// In ja, this message translates to:
  /// **'กินเผ็ดได้ไหม kin phèt dâai mǎi 辛いもの食べられる？\nได้นิดหน่อย dâai nít nɔ̀i 少しなら'**
  String get loadTip_kinPhet_thai;

  /// No description provided for @loadTip_kinPhet_point.
  ///
  /// In ja, this message translates to:
  /// **'苦手なら ไม่ได้ mâi dâai（食べられません）。タイの「少し」は、日本人には辛いこともあります。'**
  String get loadTip_kinPhet_point;

  /// No description provided for @loadTip_waanPercent_head.
  ///
  /// In ja, this message translates to:
  /// **'タイのドリンク店で聞かれる「甘さは何％？」'**
  String get loadTip_waanPercent_head;

  /// No description provided for @loadTip_waanPercent_thai.
  ///
  /// In ja, this message translates to:
  /// **'หวานกี่เปอร์เซ็นต์ wǎan kìi pəə-sen 甘さは何％にしますか？\nห้าสิบ hâa sìp 50で'**
  String get loadTip_waanPercent_thai;

  /// No description provided for @loadTip_waanPercent_point.
  ///
  /// In ja, this message translates to:
  /// **'甘さを％で選べるお店があります。数字だけで答えればOK。'**
  String get loadTip_waanPercent_point;

  /// No description provided for @loadTip_phrikMet_head.
  ///
  /// In ja, this message translates to:
  /// **'ソムタムの屋台で聞かれる「唐辛子、何本？」'**
  String get loadTip_phrikMet_head;

  /// No description provided for @loadTip_phrikMet_thai.
  ///
  /// In ja, this message translates to:
  /// **'ใส่พริกกี่เม็ด sài phrík kìi mét 唐辛子は何本入れますか？\nเม็ดเดียว mét diao 1本で\nไม่ใส่พริก mâi sài phrík 入れないで'**
  String get loadTip_phrikMet_thai;

  /// No description provided for @loadTip_phrikMet_point.
  ///
  /// In ja, this message translates to:
  /// **'辛さを唐辛子の本数で頼むお店があります。เม็ด mét は粒を数える語。'**
  String get loadTip_phrikMet_point;

  /// No description provided for @loadTip_allMember_head.
  ///
  /// In ja, this message translates to:
  /// **'タイのセブンのレジで「メンバー？」と聞かれて固まる'**
  String get loadTip_allMember_head;

  /// No description provided for @loadTip_allMember_thai.
  ///
  /// In ja, this message translates to:
  /// **'มีออลเมมเบอร์ไหม mii ɔɔn mem-bə̂ə mǎi オールメンバーの会員ですか？\nไม่มี mâi mii ありません'**
  String get loadTip_allMember_thai;

  /// No description provided for @loadTip_allMember_point.
  ///
  /// In ja, this message translates to:
  /// **'ออลเมมเบอร์ ɔɔn mem-bə̂ə はポイント会員のこと。旅行中なら ไม่มี mâi mii で大丈夫。'**
  String get loadTip_allMember_point;

  /// No description provided for @loadTip_cashScan_head.
  ///
  /// In ja, this message translates to:
  /// **'タイのお会計で「スキャン？」と聞かれたら'**
  String get loadTip_cashScan_head;

  /// No description provided for @loadTip_cashScan_thai.
  ///
  /// In ja, this message translates to:
  /// **'เงินสดหรือสแกน ngən sòt rʉ̌ʉ sà-kɛɛn 現金ですか？スキャンですか？\nเงินสด ngən sòt 現金で'**
  String get loadTip_cashScan_thai;

  /// No description provided for @loadTip_cashScan_point.
  ///
  /// In ja, this message translates to:
  /// **'สแกน sà-kɛɛn は、スマホで QR コードを読み取る支払いのことです。'**
  String get loadTip_cashScan_point;

  /// No description provided for @loadTip_jepMai_head.
  ///
  /// In ja, this message translates to:
  /// **'タイマッサージの途中で聞かれるひとこと'**
  String get loadTip_jepMai_head;

  /// No description provided for @loadTip_jepMai_thai.
  ///
  /// In ja, this message translates to:
  /// **'เจ็บไหม jèp mǎi 痛いですか？\nเบาๆ หน่อย bao bao nɔ̀i もう少しやさしく'**
  String get loadTip_jepMai_thai;

  /// No description provided for @loadTip_jepMai_point.
  ///
  /// In ja, this message translates to:
  /// **'平気なら ไม่เจ็บ mâi jèp（痛くない）。ちょうどいいときは พอดี phɔɔ dii。'**
  String get loadTip_jepMai_point;

  /// No description provided for @loadTip_tomYam_head.
  ///
  /// In ja, this message translates to:
  /// **'トムヤムクンは「煮る・和える・エビ」'**
  String get loadTip_tomYam_head;

  /// No description provided for @loadTip_tomYam_thai.
  ///
  /// In ja, this message translates to:
  /// **'ต้มยำกุ้ง tôm yam kûng\nต้ม tôm 煮る＋ยำ yam 和える＋กุ้ง kûng エビ'**
  String get loadTip_tomYam_thai;

  /// No description provided for @loadTip_tomYam_point.
  ///
  /// In ja, this message translates to:
  /// **'名前がそのまま作り方と具になっています。กุ้ง kûng を ไก่ kài（鶏）に替えれば、鶏のトムヤムです。'**
  String get loadTip_tomYam_point;

  /// No description provided for @loadTip_kaphrao_head.
  ///
  /// In ja, this message translates to:
  /// **'ガパオは料理名ではなく、葉っぱの名前'**
  String get loadTip_kaphrao_head;

  /// No description provided for @loadTip_kaphrao_thai.
  ///
  /// In ja, this message translates to:
  /// **'กะเพรา kà-phrao＝ホーリーバジル\nผัดกะเพรา phàt kà-phrao＝ホーリーバジル炒め'**
  String get loadTip_kaphrao_thai;

  /// No description provided for @loadTip_kaphrao_point.
  ///
  /// In ja, this message translates to:
  /// **'ผัด phàt は「炒める」。会話では กะเพรา kà-phrao だけでも、この炒め物を指します。'**
  String get loadTip_kaphrao_point;

  /// No description provided for @loadTip_khiaoWaan_head.
  ///
  /// In ja, this message translates to:
  /// **'グリーンカレーは、直訳すると「緑・甘い」カレー'**
  String get loadTip_khiaoWaan_head;

  /// No description provided for @loadTip_khiaoWaan_thai.
  ///
  /// In ja, this message translates to:
  /// **'แกงเขียวหวาน kɛɛng khǐao wǎan\nเขียว khǐao 緑＋หวาน wǎan 甘い'**
  String get loadTip_khiaoWaan_thai;

  /// No description provided for @loadTip_khiaoWaan_point.
  ///
  /// In ja, this message translates to:
  /// **'「甘い」は味ではなく、やわらかい緑色のこと。甘口だと思って頼むと、辛くて驚くかもしれません。'**
  String get loadTip_khiaoWaan_point;

  /// No description provided for @loadTip_khaawManKai_head.
  ///
  /// In ja, this message translates to:
  /// **'カオマンガイは「脂・ご飯・鶏」'**
  String get loadTip_khaawManKai_head;

  /// No description provided for @loadTip_khaawManKai_thai.
  ///
  /// In ja, this message translates to:
  /// **'ข้าวมันไก่ khâaw man kài\nข้าว khâaw ご飯＋มัน man 脂＋ไก่ kài 鶏'**
  String get loadTip_khaawManKai_thai;

  /// No description provided for @loadTip_khaawManKai_point.
  ///
  /// In ja, this message translates to:
  /// **'ข้าวมัน khâaw man は、脂のうまみで炊いたご飯のこと。名前の先頭は、鶏ではなくご飯です。'**
  String get loadTip_khaawManKai_point;

  /// No description provided for @loadTip_somTam_head.
  ///
  /// In ja, this message translates to:
  /// **'ソムタムの名前に、パパイヤは入っていない'**
  String get loadTip_somTam_head;

  /// No description provided for @loadTip_somTam_thai.
  ///
  /// In ja, this message translates to:
  /// **'ส้มตำ sôm tam\nส้ม sôm 酸っぱい＋ตำ tam つく'**
  String get loadTip_somTam_thai;

  /// No description provided for @loadTip_somTam_point.
  ///
  /// In ja, this message translates to:
  /// **'臼でトントンつく、酸っぱい料理という名前。青いパパイヤは มะละกอ má-lá-kɔɔ です。'**
  String get loadTip_somTam_point;

  /// No description provided for @loadTip_siiSoo_head.
  ///
  /// In ja, this message translates to:
  /// **'タイの「馬の耳に念仏」は、水牛に楽器を聴かせる'**
  String get loadTip_siiSoo_head;

  /// No description provided for @loadTip_siiSoo_thai.
  ///
  /// In ja, this message translates to:
  /// **'สีซอให้ควายฟัง\nsǐi sɔɔ hâi khwaai fang'**
  String get loadTip_siiSoo_thai;

  /// No description provided for @loadTip_siiSoo_point.
  ///
  /// In ja, this message translates to:
  /// **'ซอ sɔɔ はタイの弦楽器、ควาย khwaai は水牛。言っても無駄という意味です。相手を見下す言い方なので、人に直接言わないように。'**
  String get loadTip_siiSoo_point;

  /// No description provided for @loadTip_khiiChaang_head.
  ///
  /// In ja, this message translates to:
  /// **'タイ語で「象に乗ってバッタを捕る」とは？'**
  String get loadTip_khiiChaang_head;

  /// No description provided for @loadTip_khiiChaang_thai.
  ///
  /// In ja, this message translates to:
  /// **'ขี่ช้างจับตั๊กแตน\nkhìi cháang jàp ták-kà-tɛɛn'**
  String get loadTip_khiiChaang_thai;

  /// No description provided for @loadTip_khiiChaang_point.
  ///
  /// In ja, this message translates to:
  /// **'大きな手間をかけたのに、成果はほんの少しという意味。ช้าง cháang は象、ตั๊กแตน ták-kà-tɛɛn はバッタです。'**
  String get loadTip_khiiChaang_point;

  /// No description provided for @loadTip_naamKhuen_head.
  ///
  /// In ja, this message translates to:
  /// **'「チャンスを逃すな」は、タイ語だと「水が満ちたら急いで汲め」'**
  String get loadTip_naamKhuen_head;

  /// No description provided for @loadTip_naamKhuen_thai.
  ///
  /// In ja, this message translates to:
  /// **'น้ำขึ้นให้รีบตัก\nnáam khʉ̂n hâi rîip tàk'**
  String get loadTip_naamKhuen_thai;

  /// No description provided for @loadTip_naamKhuen_point.
  ///
  /// In ja, this message translates to:
  /// **'น้ำขึ้น náam khʉ̂n は水かさが増えること、ตัก tàk は「汲む」。よい機会が来たら、すぐ動こうということわざです。'**
  String get loadTip_naamKhuen_point;

  /// No description provided for @loadTip_kopKalaa_head.
  ///
  /// In ja, this message translates to:
  /// **'タイの「井の中の蛙」は、ココナッツの殻の中にいる'**
  String get loadTip_kopKalaa_head;

  /// No description provided for @loadTip_kopKalaa_thai.
  ///
  /// In ja, this message translates to:
  /// **'กบในกะลา\nkòp nai kà-laa'**
  String get loadTip_kopKalaa_thai;

  /// No description provided for @loadTip_kopKalaa_point.
  ///
  /// In ja, this message translates to:
  /// **'กบ kòp はカエル、กะลา kà-laa はココナッツの殻。世間が狭いのに、よく知っているつもりの人のことです。'**
  String get loadTip_kopKalaa_point;

  /// No description provided for @loadTip_plaaSoongMue_head.
  ///
  /// In ja, this message translates to:
  /// **'タイ語で「両手で魚を捕まえる」とは？'**
  String get loadTip_plaaSoongMue_head;

  /// No description provided for @loadTip_plaaSoongMue_thai.
  ///
  /// In ja, this message translates to:
  /// **'จับปลาสองมือ\njàp plaa sɔ̌ɔng mʉʉ'**
  String get loadTip_plaaSoongMue_thai;

  /// No description provided for @loadTip_plaaSoongMue_point.
  ///
  /// In ja, this message translates to:
  /// **'一度に2つのことを追いかけるという意味。日本語の「二兎を追う」に近い言い方です。'**
  String get loadTip_plaaSoongMue_point;

  /// No description provided for @loadTip_toneShift_head.
  ///
  /// In ja, this message translates to:
  /// **'中子音の声調は、記号でこう変わる'**
  String get loadTip_toneShift_head;

  /// No description provided for @loadTip_toneShift_thai.
  ///
  /// In ja, this message translates to:
  /// **'記号なし กิน kin 食べる → 平ら\n่ ไก่ kài 鶏 → 低い\n้ ต้ม tôm 煮る → 下がる\n๊ โต๊ะ tó 机 → 高い\n๋ จ๋า jǎa はーい → 上がる'**
  String get loadTip_toneShift_thai;

  /// No description provided for @loadTip_toneShift_point.
  ///
  /// In ja, this message translates to:
  /// **'4つの記号がすべて使われるのは中子音だけ。'**
  String get loadTip_toneShift_point;

  /// No description provided for @loadTip_toneShiftHigh_head.
  ///
  /// In ja, this message translates to:
  /// **'高子音の声調は、記号でこう変わる'**
  String get loadTip_toneShiftHigh_head;

  /// No description provided for @loadTip_toneShiftHigh_thai.
  ///
  /// In ja, this message translates to:
  /// **'記号なし ขา khǎa 脚 → 上がる\n่ ไข่ khài 卵 → 低い\n้ ข้าว khâaw ご飯 → 下がる\n-p・-t・-k で終わる สุข sùk 幸せ → 低い'**
  String get loadTip_toneShiftHigh_thai;

  /// No description provided for @loadTip_toneShiftHigh_point.
  ///
  /// In ja, this message translates to:
  /// **'高子音に ๊ ๋ はほぼ付きません。'**
  String get loadTip_toneShiftHigh_point;

  /// No description provided for @loadTip_toneShiftLow_head.
  ///
  /// In ja, this message translates to:
  /// **'低子音の声調は、記号でこう変わる'**
  String get loadTip_toneShiftLow_head;

  /// No description provided for @loadTip_toneShiftLow_thai.
  ///
  /// In ja, this message translates to:
  /// **'記号なし มา maa 来る → 平ら\n่ พ่อ phɔ̂ɔ 父 → 下がる\n้ ม้า máa 馬 → 高い\n短母音＋-p・-t・-k รัก rák 愛 → 高い\n長母音＋-p・-t・-k มาก mâak とても → 下がる'**
  String get loadTip_toneShiftLow_thai;

  /// No description provided for @loadTip_toneShiftLow_point.
  ///
  /// In ja, this message translates to:
  /// **'同じ ่ でも、中子音なら低く、低子音なら下がる。'**
  String get loadTip_toneShiftLow_point;

  /// No description provided for @tipToneMark.
  ///
  /// In ja, this message translates to:
  /// **'記号'**
  String get tipToneMark;

  /// No description provided for @tipToneExample.
  ///
  /// In ja, this message translates to:
  /// **'例'**
  String get tipToneExample;

  /// No description provided for @tipToneResult.
  ///
  /// In ja, this message translates to:
  /// **'声調'**
  String get tipToneResult;

  /// No description provided for @tipWordExample.
  ///
  /// In ja, this message translates to:
  /// **'{thai}（{reading}＝{meaning}）'**
  String tipWordExample(String thai, String reading, String meaning);

  /// No description provided for @tipGrammarExample.
  ///
  /// In ja, this message translates to:
  /// **'{thai}（{meaning}）'**
  String tipGrammarExample(String thai, String meaning);

  /// No description provided for @errPurchaseStatusFailed.
  ///
  /// In ja, this message translates to:
  /// **'購入状態の取得に失敗しました'**
  String get errPurchaseStatusFailed;

  /// No description provided for @errPurchaseGeneric.
  ///
  /// In ja, this message translates to:
  /// **'購入エラーが発生しました'**
  String get errPurchaseGeneric;

  /// No description provided for @purchasePending.
  ///
  /// In ja, this message translates to:
  /// **'購入の承認待ちです。承認後に反映されます'**
  String get purchasePending;

  /// No description provided for @errSignInBeforePurchase.
  ///
  /// In ja, this message translates to:
  /// **'ログインしてから購入してください'**
  String get errSignInBeforePurchase;

  /// No description provided for @errPurchaseVerificationFailed.
  ///
  /// In ja, this message translates to:
  /// **'購入の検証に失敗しました'**
  String get errPurchaseVerificationFailed;

  /// No description provided for @settingsVocabTest.
  ///
  /// In ja, this message translates to:
  /// **'語彙力を測る'**
  String get settingsVocabTest;

  /// No description provided for @settingsVocabTestNever.
  ///
  /// In ja, this message translates to:
  /// **'まだ受けていません'**
  String get settingsVocabTestNever;

  /// No description provided for @settingsVocabTestLast.
  ///
  /// In ja, this message translates to:
  /// **'前回 {date}'**
  String settingsVocabTestLast(String date);

  /// No description provided for @settingsVocabTestPremium.
  ///
  /// In ja, this message translates to:
  /// **'プレミアム限定'**
  String get settingsVocabTestPremium;

  /// No description provided for @vocabTestTitle.
  ///
  /// In ja, this message translates to:
  /// **'語彙力を測る'**
  String get vocabTestTitle;

  /// No description provided for @vocabTestIntroBody.
  ///
  /// In ja, this message translates to:
  /// **'単語の意味を4択で答えて、いまの語彙量を測ります。早ければ6問で終わり、途中でもやめられます。'**
  String get vocabTestIntroBody;

  /// No description provided for @vocabTestIntroNote.
  ///
  /// In ja, this message translates to:
  /// **'結果は例文とクイズの難しさに反映されます。'**
  String get vocabTestIntroNote;

  /// No description provided for @vocabTestStart.
  ///
  /// In ja, this message translates to:
  /// **'はじめる'**
  String get vocabTestStart;

  /// No description provided for @vocabTestQuestion.
  ///
  /// In ja, this message translates to:
  /// **'この単語の意味は？'**
  String get vocabTestQuestion;

  /// No description provided for @vocabTestDontKnow.
  ///
  /// In ja, this message translates to:
  /// **'わからない'**
  String get vocabTestDontKnow;

  /// 語彙テストの途中で、それまでに通過した段だけで測って終えるボタン
  ///
  /// In ja, this message translates to:
  /// **'ここで終える'**
  String get vocabTestQuit;

  /// No description provided for @vocabTestProgress.
  ///
  /// In ja, this message translates to:
  /// **'{current} 問目'**
  String vocabTestProgress(int current);

  /// No description provided for @vocabTestResultTitle.
  ///
  /// In ja, this message translates to:
  /// **'いまの語彙量'**
  String get vocabTestResultTitle;

  /// No description provided for @vocabTestResultVocab.
  ///
  /// In ja, this message translates to:
  /// **'約 {vocab} 語'**
  String vocabTestResultVocab(int vocab);

  /// No description provided for @vocabTestResultBody.
  ///
  /// In ja, this message translates to:
  /// **'この結果を出発点に、例文とクイズの難易度を合わせます。使ううちに実際の正誤で少しずつ動きます。'**
  String get vocabTestResultBody;

  /// No description provided for @vocabTestResultFreeCap.
  ///
  /// In ja, this message translates to:
  /// **'フリープランでは、語彙スコアと例文の難しさは100語までです。このあとの学習ではスコアが100になり、そこから上がりません。プレミアムなら測定した{vocab}語から始められます。'**
  String vocabTestResultFreeCap(int vocab);

  /// No description provided for @vocabTestResultClose.
  ///
  /// In ja, this message translates to:
  /// **'閉じる'**
  String get vocabTestResultClose;

  /// No description provided for @vocabTestError.
  ///
  /// In ja, this message translates to:
  /// **'語彙テストを実行できませんでした'**
  String get vocabTestError;

  /// No description provided for @vocabTestRetry.
  ///
  /// In ja, this message translates to:
  /// **'やり直す'**
  String get vocabTestRetry;

  /// No description provided for @vocabTestPremiumOnly.
  ///
  /// In ja, this message translates to:
  /// **'語彙テストはプレミアム限定です'**
  String get vocabTestPremiumOnly;

  /// No description provided for @vocabTestLimitReached.
  ///
  /// In ja, this message translates to:
  /// **'語彙テストを受けられる回数を使い切りました。日をおいてまたお試しください。'**
  String get vocabTestLimitReached;

  /// No description provided for @vocabTestSessionExpired.
  ///
  /// In ja, this message translates to:
  /// **'テストの途中の状態が見つかりません。もう一度はじめてください。'**
  String get vocabTestSessionExpired;

  /// No description provided for @rankingTitle.
  ///
  /// In ja, this message translates to:
  /// **'語彙ランキング'**
  String get rankingTitle;

  /// No description provided for @rankingSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'語彙スコアで他の学習者と比べる'**
  String get rankingSubtitle;

  /// No description provided for @rankingBandScope.
  ///
  /// In ja, this message translates to:
  /// **'{band} の中での順位'**
  String rankingBandScope(String band);

  /// No description provided for @rankingYourRank.
  ///
  /// In ja, this message translates to:
  /// **'あなたの順位'**
  String get rankingYourRank;

  /// ランキングの順位表示
  ///
  /// In ja, this message translates to:
  /// **'{rank}位'**
  String rankingPosition(int rank);

  /// No description provided for @rankingCapTiedNote.
  ///
  /// In ja, this message translates to:
  /// **'上限に並んでいる人が多いため順位はつきません'**
  String get rankingCapTiedNote;

  /// No description provided for @rankingUnrankedHint.
  ///
  /// In ja, this message translates to:
  /// **'例文を生成すると順位がつきます'**
  String get rankingUnrankedHint;

  /// No description provided for @rankingLoadFailed.
  ///
  /// In ja, this message translates to:
  /// **'ランキングを読み込めませんでした'**
  String get rankingLoadFailed;

  /// No description provided for @rankingYou.
  ///
  /// In ja, this message translates to:
  /// **'あなた'**
  String get rankingYou;

  /// No description provided for @rankingDistributionTitle.
  ///
  /// In ja, this message translates to:
  /// **'語彙スコアの分布'**
  String get rankingDistributionTitle;

  /// No description provided for @rankingDistributionSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'帯ごとの人数。色つきがあなたの位置'**
  String get rankingDistributionSubtitle;

  /// 全体に対する自分の位置
  ///
  /// In ja, this message translates to:
  /// **'上位{percent}%'**
  String rankingPercentile(int percent);

  /// 上限のない帯のラベル
  ///
  /// In ja, this message translates to:
  /// **'{min}〜'**
  String rankingBandOver(int min);

  /// 語彙スコアの帯ラベル
  ///
  /// In ja, this message translates to:
  /// **'{min}〜{max}'**
  String rankingBandRange(int min, int max);

  /// ニックネーム未設定ユーザーの表示名
  ///
  /// In ja, this message translates to:
  /// **'ユーザー{suffix}'**
  String rankingAnonymousName(String suffix);

  /// freeユーザー向けの語彙スコア上限の注記
  ///
  /// In ja, this message translates to:
  /// **'無料プランの語彙スコアは{limit}語で上限です'**
  String rankingFreeCapNote(int limit);

  /// No description provided for @settingsRanking.
  ///
  /// In ja, this message translates to:
  /// **'ランキング'**
  String get settingsRanking;

  /// No description provided for @settingsRankingSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'語彙スコアで他の学習者と比べる'**
  String get settingsRankingSubtitle;

  /// No description provided for @quickGuideTitle.
  ///
  /// In ja, this message translates to:
  /// **'このアプリの学習サイクル'**
  String get quickGuideTitle;

  /// No description provided for @quickGuideLead.
  ///
  /// In ja, this message translates to:
  /// **'例文とクイズをくり返して、使える単語を増やしていきます。'**
  String get quickGuideLead;

  /// No description provided for @quickGuideCycleRead.
  ///
  /// In ja, this message translates to:
  /// **'例文を読む'**
  String get quickGuideCycleRead;

  /// No description provided for @quickGuideCycleReadHint.
  ///
  /// In ja, this message translates to:
  /// **'音声と訳つき'**
  String get quickGuideCycleReadHint;

  /// No description provided for @quickGuideCycleCheckHint.
  ///
  /// In ja, this message translates to:
  /// **'**単語の日本語訳を選ぶ**。1問だけ'**
  String get quickGuideCycleCheckHint;

  /// No description provided for @quickGuideCycleSummaryHint.
  ///
  /// In ja, this message translates to:
  /// **'**空欄のタイ語を選ぶ**。スコア更新'**
  String get quickGuideCycleSummaryHint;

  /// No description provided for @quickGuideStepRead.
  ///
  /// In ja, this message translates to:
  /// **'レベルに合った例文を読む'**
  String get quickGuideStepRead;

  /// No description provided for @quickGuideOptSpeak.
  ///
  /// In ja, this message translates to:
  /// **'声に出して声調をチェック'**
  String get quickGuideOptSpeak;

  /// No description provided for @quickGuideOptSpelling.
  ///
  /// In ja, this message translates to:
  /// **'単語をタップして綴りを確認'**
  String get quickGuideOptSpelling;

  /// No description provided for @quickGuideStepCheck.
  ///
  /// In ja, this message translates to:
  /// **'例文ごとに確認クイズ'**
  String get quickGuideStepCheck;

  /// 初回の簡易ガイド2段目の添え書き。tab は単語タブの名前（navHistory）
  ///
  /// In ja, this message translates to:
  /// **'出会った単語は「{tab}」タブで見返せる'**
  String quickGuideOptReview(String tab);

  /// No description provided for @quickGuideStepQuiz.
  ///
  /// In ja, this message translates to:
  /// **'まとめクイズでスコアを更新'**
  String get quickGuideStepQuiz;

  /// No description provided for @quickGuideNextSentences.
  ///
  /// In ja, this message translates to:
  /// **'スコアアップで新しい単語が登場'**
  String get quickGuideNextSentences;

  /// No description provided for @quickGuideOptSummaryEvery.
  ///
  /// In ja, this message translates to:
  /// **'数文読むごとに出てくる'**
  String get quickGuideOptSummaryEvery;

  /// No description provided for @guideTitle.
  ///
  /// In ja, this message translates to:
  /// **'使い方ガイド'**
  String get guideTitle;

  /// No description provided for @guideSettingsSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'アプリの使い方をひと通り確認'**
  String get guideSettingsSubtitle;

  /// No description provided for @guideSkip.
  ///
  /// In ja, this message translates to:
  /// **'スキップ'**
  String get guideSkip;

  /// 初回の簡易ガイドの主ボタン。語彙テストを出さない人（ヒアリングで「まったく初めて」）向け。押すと最初の例文へ進む。
  ///
  /// In ja, this message translates to:
  /// **'学習をはじめる'**
  String get quickGuideStartLearning;

  /// No description provided for @guideStart.
  ///
  /// In ja, this message translates to:
  /// **'語彙力を測る'**
  String get guideStart;

  /// No description provided for @guideClose.
  ///
  /// In ja, this message translates to:
  /// **'閉じる'**
  String get guideClose;

  /// No description provided for @guideLead.
  ///
  /// In ja, this message translates to:
  /// **'基本の使い方をまとめました。設定からいつでも読み返せます。'**
  String get guideLead;

  /// No description provided for @guideFigureCardThai.
  ///
  /// In ja, this message translates to:
  /// **'タイ文字'**
  String get guideFigureCardThai;

  /// No description provided for @guideFigureCardPronunciation.
  ///
  /// In ja, this message translates to:
  /// **'読み方'**
  String get guideFigureCardPronunciation;

  /// No description provided for @guideFigureCardTranslation.
  ///
  /// In ja, this message translates to:
  /// **'日本語訳'**
  String get guideFigureCardTranslation;

  /// No description provided for @guideFigureCardTranslationSample.
  ///
  /// In ja, this message translates to:
  /// **'私はコーヒーが好きです'**
  String get guideFigureCardTranslationSample;

  /// No description provided for @guideFigureCardTargetWord.
  ///
  /// In ja, this message translates to:
  /// **'金色＝学習単語'**
  String get guideFigureCardTargetWord;

  /// No description provided for @guideChapterOverview.
  ///
  /// In ja, this message translates to:
  /// **'概要'**
  String get guideChapterOverview;

  /// No description provided for @guideChapterRoles.
  ///
  /// In ja, this message translates to:
  /// **'それぞれの機能の役割'**
  String get guideChapterRoles;

  /// No description provided for @guideChapterHowTo.
  ///
  /// In ja, this message translates to:
  /// **'操作のしかた'**
  String get guideChapterHowTo;

  /// No description provided for @guideRoleSentenceTitle.
  ///
  /// In ja, this message translates to:
  /// **'例文'**
  String get guideRoleSentenceTitle;

  /// No description provided for @guideRoleSentenceBody.
  ///
  /// In ja, this message translates to:
  /// **'詳細画面で単語の使い方を確認できます。使う場面と一緒に覚えると、記憶に残りやすくなります。'**
  String get guideRoleSentenceBody;

  /// No description provided for @guideRoleSoundTitle.
  ///
  /// In ja, this message translates to:
  /// **'発音練習'**
  String get guideRoleSoundTitle;

  /// No description provided for @guideRoleSoundBody.
  ///
  /// In ja, this message translates to:
  /// **'自分の発音や声調をお手本と比べられます。タイ語は声調で意味が変わります。'**
  String get guideRoleSoundBody;

  /// No description provided for @guideRoleQuizTitle.
  ///
  /// In ja, this message translates to:
  /// **'クイズ'**
  String get guideRoleQuizTitle;

  /// No description provided for @guideRoleQuizCheck.
  ///
  /// In ja, this message translates to:
  /// **'確認クイズ：例文ごとに、学習単語の意味を選びます。'**
  String get guideRoleQuizCheck;

  /// No description provided for @guideRoleQuizSummary.
  ///
  /// In ja, this message translates to:
  /// **'まとめクイズ：例文最大5つごとに、下線部に入る単語を選びます。'**
  String get guideRoleQuizSummary;

  /// No description provided for @guideRoleQuizSpelling.
  ///
  /// In ja, this message translates to:
  /// **'綴りクイズ：語彙測定の結果が100語未満の場合に出ます。学習単語の読みと意味から正しい綴りを選びます。一度正解した単語は、以後は穴埋めや並び替えなど別の形式で出題されます。間違えたときは「タイ文字について詳しく学ぶ」からタイ文字ガイドを開けます。'**
  String get guideRoleQuizSpelling;

  /// No description provided for @guideRoleReviewTitle.
  ///
  /// In ja, this message translates to:
  /// **'復習'**
  String get guideRoleReviewTitle;

  /// No description provided for @guideRoleReviewBody.
  ///
  /// In ja, this message translates to:
  /// **'出会った単語の覚え具合を確認できます。ゲージが少ない単語は、まとめクイズで優先して出題されます。'**
  String get guideRoleReviewBody;

  /// No description provided for @guideRoleScoreTitle.
  ///
  /// In ja, this message translates to:
  /// **'語彙スコア'**
  String get guideRoleScoreTitle;

  /// No description provided for @guideRoleScoreBody.
  ///
  /// In ja, this message translates to:
  /// **'語彙測定テストとまとめクイズの結果から推定した、現在の語彙量です。'**
  String get guideRoleScoreBody;

  /// No description provided for @guideRoleVocabTestTitle.
  ///
  /// In ja, this message translates to:
  /// **'語彙測定テスト'**
  String get guideRoleVocabTestTitle;

  /// No description provided for @guideRoleVocabTestBody.
  ///
  /// In ja, this message translates to:
  /// **'4択で現在の語彙量を測り、例文とクイズの難易度を決めます。設定から月1回まで受け直せます。'**
  String get guideRoleVocabTestBody;

  /// No description provided for @guideRoleRankingTitle.
  ///
  /// In ja, this message translates to:
  /// **'ランキング'**
  String get guideRoleRankingTitle;

  /// No description provided for @guideRoleRankingBody.
  ///
  /// In ja, this message translates to:
  /// **'語彙スコアによる順位を確認できます。表示名は自動で割り当てられます。'**
  String get guideRoleRankingBody;

  /// No description provided for @guideRoleTopicTitle.
  ///
  /// In ja, this message translates to:
  /// **'テーマ'**
  String get guideRoleTopicTitle;

  /// No description provided for @guideRoleTopicBody.
  ///
  /// In ja, this message translates to:
  /// **'祭り・寺院での作法・BLドラマなどを通して、タイ語と文化を学べます。'**
  String get guideRoleTopicBody;

  /// No description provided for @guideRoleNotificationTitle.
  ///
  /// In ja, this message translates to:
  /// **'学習のお知らせ'**
  String get guideRoleNotificationTitle;

  /// No description provided for @guideRoleNotificationBody.
  ///
  /// In ja, this message translates to:
  /// **'決めた時刻に新しい例文セットが届きます。しばらくアプリを開かないと通知の間隔が少しずつ広がり、最後は止まります。アプリを開けば毎日の通知に戻ります。'**
  String get guideRoleNotificationBody;

  /// No description provided for @guideRolePremiumTitle.
  ///
  /// In ja, this message translates to:
  /// **'無料版とプレミアム'**
  String get guideRolePremiumTitle;

  /// No description provided for @guideRolePremiumBody.
  ///
  /// In ja, this message translates to:
  /// **'無料版でも毎日学べ、お手本音声は何度でも再生できます。プレミアムは例文・発音採点・語彙スコアが無制限で、テーマも選べます。'**
  String get guideRolePremiumBody;

  /// No description provided for @guidePlanColFree.
  ///
  /// In ja, this message translates to:
  /// **'無料版'**
  String get guidePlanColFree;

  /// No description provided for @guidePlanColPremium.
  ///
  /// In ja, this message translates to:
  /// **'プレミアム'**
  String get guidePlanColPremium;

  /// No description provided for @guidePlanRowSentences.
  ///
  /// In ja, this message translates to:
  /// **'1日の例文'**
  String get guidePlanRowSentences;

  /// No description provided for @guidePlanRowTopic.
  ///
  /// In ja, this message translates to:
  /// **'例文テーマ'**
  String get guidePlanRowTopic;

  /// No description provided for @guidePlanRowVocab.
  ///
  /// In ja, this message translates to:
  /// **'語彙スコア'**
  String get guidePlanRowVocab;

  /// プラン比較表の premium 側。例文は無制限
  ///
  /// In ja, this message translates to:
  /// **'無制限'**
  String get guidePlanSentencesUnlimited;

  /// No description provided for @guidePlanSentences.
  ///
  /// In ja, this message translates to:
  /// **'{count}セット'**
  String guidePlanSentences(int count);

  /// No description provided for @guidePlanTopicFree.
  ///
  /// In ja, this message translates to:
  /// **'おまかせ'**
  String get guidePlanTopicFree;

  /// No description provided for @guidePlanTopicPremium.
  ///
  /// In ja, this message translates to:
  /// **'選べる'**
  String get guidePlanTopicPremium;

  /// No description provided for @guidePlanVocabFree.
  ///
  /// In ja, this message translates to:
  /// **'{count}語'**
  String guidePlanVocabFree(int count);

  /// No description provided for @guidePlanVocabUnlimited.
  ///
  /// In ja, this message translates to:
  /// **'上限なし'**
  String get guidePlanVocabUnlimited;

  /// No description provided for @guidePlanRowPronunciation.
  ///
  /// In ja, this message translates to:
  /// **'1日の発音採点'**
  String get guidePlanRowPronunciation;

  /// No description provided for @guidePlanPronunciationFree.
  ///
  /// In ja, this message translates to:
  /// **'{count}回'**
  String guidePlanPronunciationFree(int count);

  /// No description provided for @guidePlanPronunciationUnlimited.
  ///
  /// In ja, this message translates to:
  /// **'無制限'**
  String get guidePlanPronunciationUnlimited;

  /// No description provided for @guideHowSentenceTitle.
  ///
  /// In ja, this message translates to:
  /// **'今日の例文を読む'**
  String get guideHowSentenceTitle;

  /// No description provided for @guideHowSentenceStep1.
  ///
  /// In ja, this message translates to:
  /// **'学習タブに、その日の例文が表示されます。例文は最大5つで1セットです。上部で進み具合を確認できます。'**
  String get guideHowSentenceStep1;

  /// No description provided for @guideHowSentenceStep3.
  ///
  /// In ja, this message translates to:
  /// **'金色の語が学習単語です。クイズでここが問われます。'**
  String get guideHowSentenceStep3;

  /// No description provided for @guideHowSentenceStep4.
  ///
  /// In ja, this message translates to:
  /// **'例文カードをタップすると詳細画面が開きます。'**
  String get guideHowSentenceStep4;

  /// No description provided for @guideHowDetailTitle.
  ///
  /// In ja, this message translates to:
  /// **'詳細画面'**
  String get guideHowDetailTitle;

  /// No description provided for @guideHowDetailLead.
  ///
  /// In ja, this message translates to:
  /// **'詳細画面では、例文の場面・文体・綴り・声調を確認できます。複数の手がかりと結びつけると、単語が記憶に残りやすくなります。'**
  String get guideHowDetailLead;

  /// No description provided for @guideHowSoundTitle.
  ///
  /// In ja, this message translates to:
  /// **'聞く・声に出す'**
  String get guideHowSoundTitle;

  /// No description provided for @guideHowSoundStep1.
  ///
  /// In ja, this message translates to:
  /// **'「お手本を聞く」で、例文をループ再生します。'**
  String get guideHowSoundStep1;

  /// No description provided for @guideHowSoundStep2.
  ///
  /// In ja, this message translates to:
  /// **'詳細画面の「発音練習」で「押したまま話す」を長押しし、表示された読み方を見ながら例文を声に出します。タイ文字がまだ読めなくても大丈夫です。その場で声調を判定できます。'**
  String get guideHowSoundStep2;

  /// No description provided for @guideHowSoundStep3.
  ///
  /// In ja, this message translates to:
  /// **'各語の声調が合っていれば緑、惜しければ橙、違っていれば赤で表示されます。語をタップすると、お手本との声の高さの違いと直し方を確認できます。'**
  String get guideHowSoundStep3;

  /// No description provided for @guideHowQuizTitle.
  ///
  /// In ja, this message translates to:
  /// **'確認クイズを解く'**
  String get guideHowQuizTitle;

  /// No description provided for @guideHowQuizStep1.
  ///
  /// In ja, this message translates to:
  /// **'画面下の「確認クイズを解く」から進みます。'**
  String get guideHowQuizStep1;

  /// No description provided for @guideHowQuizStep2.
  ///
  /// In ja, this message translates to:
  /// **'直前の例文にある金色の語の意味を、4択で選びます。'**
  String get guideHowQuizStep2;

  /// No description provided for @guideHowQuizStep3.
  ///
  /// In ja, this message translates to:
  /// **'回答後に、単語の意味と使い方を確認できます。'**
  String get guideHowQuizStep3;

  /// No description provided for @guideHowQuizStep4.
  ///
  /// In ja, this message translates to:
  /// **'結果画面から次の例文へ進みます。セットの最後の例文のあとは「まとめクイズ」です。'**
  String get guideHowQuizStep4;

  /// No description provided for @guideHowReviewQuizTitle.
  ///
  /// In ja, this message translates to:
  /// **'まとめクイズを解く'**
  String get guideHowReviewQuizTitle;

  /// No description provided for @guideHowReviewQuizStep1.
  ///
  /// In ja, this message translates to:
  /// **'1セット（最大5つ）の例文を学ぶごとに、穴埋めや並び替えなどの問題が出ます。'**
  String get guideHowReviewQuizStep1;

  /// No description provided for @guideHowReviewQuizStep2.
  ///
  /// In ja, this message translates to:
  /// **'語彙スコア前後の単語を中心に、前日・3日前・1週間前などに学んだ単語や苦手な単語も出ます。'**
  String get guideHowReviewQuizStep2;

  /// No description provided for @guideHowReviewQuizStep3.
  ///
  /// In ja, this message translates to:
  /// **'ヒントは1回目に発音、2回目に訳が出ます。使わずに正解すると、語彙スコアが伸びやすくなります。'**
  String get guideHowReviewQuizStep3;

  /// No description provided for @guideHowReviewQuizStep4.
  ///
  /// In ja, this message translates to:
  /// **'迷ったら「例文を確認」で例文に戻れます。'**
  String get guideHowReviewQuizStep4;

  /// No description provided for @guideHowReviewQuizStep5.
  ///
  /// In ja, this message translates to:
  /// **'答えをもとに、語彙スコアと次の例文の難しさが調整されます。'**
  String get guideHowReviewQuizStep5;

  /// No description provided for @guideHowReviewQuizStep6.
  ///
  /// In ja, this message translates to:
  /// **'単語が「覚えた」に入るとカードでお知らせします。復習タブで確認できます。'**
  String get guideHowReviewQuizStep6;

  /// No description provided for @guideHowHistoryTitle.
  ///
  /// In ja, this message translates to:
  /// **'復習タブで単語を振り返る'**
  String get guideHowHistoryTitle;

  /// No description provided for @guideHowHistoryStep1.
  ///
  /// In ja, this message translates to:
  /// **'復習タブには、出会った単語が語彙ランクの大きい順に並びます。語彙スコアとクイズ出題範囲の目安も表示されます。'**
  String get guideHowHistoryStep1;

  /// No description provided for @guideHowHistoryStep2.
  ///
  /// In ja, this message translates to:
  /// **'ゲージは覚え具合です。上部で「見ただけ」「覚えかけ」「覚えた」に絞り込めます。'**
  String get guideHowHistoryStep2;

  /// No description provided for @guideHowHistoryStep3.
  ///
  /// In ja, this message translates to:
  /// **'単語をタップすると例文の一覧が、例文をタップすると詳細画面が開きます。'**
  String get guideHowHistoryStep3;

  /// No description provided for @guideHowHistoryStep4.
  ///
  /// In ja, this message translates to:
  /// **'全例文の検索・お気に入り・削除は、右上のアイコンから行えます。'**
  String get guideHowHistoryStep4;

  /// No description provided for @guideHowNotifyTitle.
  ///
  /// In ja, this message translates to:
  /// **'通知を設定する'**
  String get guideHowNotifyTitle;

  /// No description provided for @guideHowNotifyStep1.
  ///
  /// In ja, this message translates to:
  /// **'設定の「毎日の例文通知」で、通知の時刻を確認できます。スイッチでオン・オフ、時刻をタップすると変更できます。'**
  String get guideHowNotifyStep1;

  /// No description provided for @guideHowNotifyStep2.
  ///
  /// In ja, this message translates to:
  /// **'無料版は1日1回、プレミアムは1日3回まで設定できます。通知ごとに新しい例文セットが届きます。'**
  String get guideHowNotifyStep2;

  /// No description provided for @guideHowNotifyStep3.
  ///
  /// In ja, this message translates to:
  /// **'通知を開かなくても、アプリを開けば届いた例文セットが学習タブに表示されます。'**
  String get guideHowNotifyStep3;

  /// No description provided for @guideHowNotifyStep4.
  ///
  /// In ja, this message translates to:
  /// **'次の通知までに1本も読まなかった例文セットは、新しいものに入れ替わります。'**
  String get guideHowNotifyStep4;

  /// No description provided for @guideHowNotifyStep5.
  ///
  /// In ja, this message translates to:
  /// **'届かないときは、端末の設定で通知が許可されているか確認してください。無料版では、通知の前にその日の例文セットをすべて学んだ日は届きません。'**
  String get guideHowNotifyStep5;

  /// No description provided for @guideHowSettingsTitle.
  ///
  /// In ja, this message translates to:
  /// **'設定でできること'**
  String get guideHowSettingsTitle;

  /// No description provided for @guideHowSettingsStep1.
  ///
  /// In ja, this message translates to:
  /// **'通知時刻・表示フォント・訳と解説の言語を変更できます。'**
  String get guideHowSettingsStep1;

  /// No description provided for @guideHowSettingsStep2.
  ///
  /// In ja, this message translates to:
  /// **'次の例文のテーマを選び、ランキングを開くこともできます。'**
  String get guideHowSettingsStep2;

  /// No description provided for @guideHowSettingsStep3.
  ///
  /// In ja, this message translates to:
  /// **'このガイドは設定の「使い方ガイド」からいつでも開けます。'**
  String get guideHowSettingsStep3;

  /// No description provided for @guideChapterTips.
  ///
  /// In ja, this message translates to:
  /// **'学習のコツ'**
  String get guideChapterTips;

  /// No description provided for @guideTipsTitle.
  ///
  /// In ja, this message translates to:
  /// **'続けるためのコツ'**
  String get guideTipsTitle;

  /// No description provided for @guideTipsRepeat.
  ///
  /// In ja, this message translates to:
  /// **'クイズは間違えても大丈夫です。例文を丸ごと覚えなくても、学習単語を何度も見るうちに自然と語彙が増えていきます。'**
  String get guideTipsRepeat;

  /// No description provided for @guideTipsScript.
  ///
  /// In ja, this message translates to:
  /// **'タイ文字は、まず単語全体の形をつかめれば十分です。見慣れてきたら、子音・母音・声調記号を少しずつ見分けていきましょう。'**
  String get guideTipsScript;

  /// No description provided for @guideTipsSpeak.
  ///
  /// In ja, this message translates to:
  /// **'覚えた単語や例文を、会話で使ってみましょう。声に出すほど身につきます。'**
  String get guideTipsSpeak;

  /// No description provided for @settingsWordOrderGuide.
  ///
  /// In ja, this message translates to:
  /// **'語順ガイド'**
  String get settingsWordOrderGuide;

  /// No description provided for @settingsWordOrderGuideSubtitle.
  ///
  /// In ja, this message translates to:
  /// **'タイ語の語の並び方を学ぶ'**
  String get settingsWordOrderGuideSubtitle;

  /// No description provided for @wordOrderLearnMore.
  ///
  /// In ja, this message translates to:
  /// **'語順について詳しく学ぶ'**
  String get wordOrderLearnMore;

  /// No description provided for @thaiScriptLearnMore.
  ///
  /// In ja, this message translates to:
  /// **'タイ文字について詳しく学ぶ'**
  String get thaiScriptLearnMore;

  /// No description provided for @wordOrderGuideTitle.
  ///
  /// In ja, this message translates to:
  /// **'タイ語の語順ガイド'**
  String get wordOrderGuideTitle;

  /// No description provided for @wordOrderGuideHeading.
  ///
  /// In ja, this message translates to:
  /// **'タイ語の語順のきまり'**
  String get wordOrderGuideHeading;

  /// No description provided for @wordOrderGuideIntro.
  ///
  /// In ja, this message translates to:
  /// **'並び替え問題で迷ったときの手がかりです。タイ語は、話題を先に出し、動詞を目的語の前に、説明する語を後ろに置くのが基本です。'**
  String get wordOrderGuideIntro;

  /// No description provided for @wordOrderRule1Title.
  ///
  /// In ja, this message translates to:
  /// **'話題（〜は）を文の最初に置く'**
  String get wordOrderRule1Title;

  /// No description provided for @wordOrderRule1Body.
  ///
  /// In ja, this message translates to:
  /// **'何について話すかを先に出し、その後で説明します。日本語の「〜は」に近い並びです。話題になりやすいのは、場所や นี้・นั้น（この・その）が付いた名詞です。'**
  String get wordOrderRule1Body;

  /// No description provided for @wordOrderRule2Title.
  ///
  /// In ja, this message translates to:
  /// **'特定した物を話題にして前に出す'**
  String get wordOrderRule2Title;

  /// No description provided for @wordOrderRule2Body.
  ///
  /// In ja, this message translates to:
  /// **'นี้・นั้น で特定した、すでに話に出ている物は、文頭に出して「それについて」述べることがあります。'**
  String get wordOrderRule2Body;

  /// No description provided for @wordOrderRule3Title.
  ///
  /// In ja, this message translates to:
  /// **'話題の後は「だれが → する → 何を」'**
  String get wordOrderRule3Title;

  /// No description provided for @wordOrderRule3Body.
  ///
  /// In ja, this message translates to:
  /// **'動詞は目的語より前に来ます。日本語と逆です。'**
  String get wordOrderRule3Body;

  /// No description provided for @wordOrderRule4Title.
  ///
  /// In ja, this message translates to:
  /// **'名詞を説明する語は後ろ'**
  String get wordOrderRule4Title;

  /// No description provided for @wordOrderRule4Body.
  ///
  /// In ja, this message translates to:
  /// **'形容詞は名詞の後ろ。「〜の」も持ち主が後ろです。'**
  String get wordOrderRule4Body;

  /// No description provided for @wordOrderRule5Title.
  ///
  /// In ja, this message translates to:
  /// **'数える・指すときは「名詞 → 数 → 類別詞 → この」'**
  String get wordOrderRule5Title;

  /// No description provided for @wordOrderRule5Body.
  ///
  /// In ja, this message translates to:
  /// **'数は名詞の後ろに、類別詞（数える単位）と一緒に付けます。「この」はさらに後ろです。'**
  String get wordOrderRule5Body;

  /// No description provided for @wordOrderRule6Title.
  ///
  /// In ja, this message translates to:
  /// **'否定の ไม่ は、打ち消したい語句の前'**
  String get wordOrderRule6Title;

  /// No description provided for @wordOrderRule6Body.
  ///
  /// In ja, this message translates to:
  /// **'ไม่ は打ち消したい語句のすぐ前に置きます。'**
  String get wordOrderRule6Body;

  /// No description provided for @wordOrderRule7Title.
  ///
  /// In ja, this message translates to:
  /// **'疑問詞は答えが入る場所にそのまま'**
  String get wordOrderRule7Title;

  /// No description provided for @wordOrderRule7Body.
  ///
  /// In ja, this message translates to:
  /// **'疑問詞は、答えが入る場所にそのまま置きます。ただし ทำไม（なぜ）は文頭にもよく来ます。はい・いいえの質問は述語の後ろに ไหม を付けます（丁寧の語尾はさらに後ろ）。'**
  String get wordOrderRule7Body;

  /// No description provided for @wordOrderRule8Title.
  ///
  /// In ja, this message translates to:
  /// **'いつのことかを表す語（จะ・แล้ว など）'**
  String get wordOrderRule8Title;

  /// No description provided for @wordOrderRule8Body.
  ///
  /// In ja, this message translates to:
  /// **'จะ（これから〜する）・กำลัง（〜している）・เคย（〜したことがある）は動詞の前。แล้ว（もう〜した）は動詞と目的語の後ろです。'**
  String get wordOrderRule8Body;

  /// No description provided for @wordOrderRule9Title.
  ///
  /// In ja, this message translates to:
  /// **'時を表す語は文頭か文末、場所は動詞の後ろ'**
  String get wordOrderRule9Title;

  /// No description provided for @wordOrderRule9Body.
  ///
  /// In ja, this message translates to:
  /// **'時を表す語は文頭か文末。場所は動詞の後ろに置きます。'**
  String get wordOrderRule9Body;

  /// No description provided for @wordOrderRule10Title.
  ///
  /// In ja, this message translates to:
  /// **'丁寧の語尾は一番最後'**
  String get wordOrderRule10Title;

  /// No description provided for @wordOrderRule10Body.
  ///
  /// In ja, this message translates to:
  /// **'男性は ครับ。女性はふつう ค่ะ、質問では คะ。ไหม・แล้ว や、นะ（〜ね）・เลย・ด้วย などの文末の語よりも後ろに付きます。นะ の後の女性の語尾は คะ（นะคะ）です。'**
  String get wordOrderRule10Body;

  /// No description provided for @wordOrderTipsTitle.
  ///
  /// In ja, this message translates to:
  /// **'並び替えのコツ'**
  String get wordOrderTipsTitle;

  /// No description provided for @wordOrderTipsBody.
  ///
  /// In ja, this message translates to:
  /// **'場所や「この〇〇」が文全体の話題なら、文頭に置く\n動作・状態を表す語を探す。「だれが」はその前、「何を」「どこへ」はその後ろ\n説明する語・数・นี้・มาก は、説明される語の後ろ\nกับ・ใน などは名詞の前、อยาก・ต้อง は動詞の前\nไหม・แล้ว・นะ・ครับ/ค่ะ/คะ は最後のほう'**
  String get wordOrderTipsBody;

  /// No description provided for @wordOrderEx1aGloss.
  ///
  /// In ja, this message translates to:
  /// **'ツアー|この|人|多い'**
  String get wordOrderEx1aGloss;

  /// No description provided for @wordOrderEx1aMeaning.
  ///
  /// In ja, this message translates to:
  /// **'このツアーは人が多い'**
  String get wordOrderEx1aMeaning;

  /// No description provided for @wordOrderEx1bGloss.
  ///
  /// In ja, this message translates to:
  /// **'空港|人|多い'**
  String get wordOrderEx1bGloss;

  /// No description provided for @wordOrderEx1bMeaning.
  ///
  /// In ja, this message translates to:
  /// **'空港は人が多い'**
  String get wordOrderEx1bMeaning;

  /// No description provided for @wordOrderRule1Note.
  ///
  /// In ja, this message translates to:
  /// **'話題と同じものを、後ろで「彼ら」などと言い直さないのが自然です。'**
  String get wordOrderRule1Note;

  /// No description provided for @wordOrderEx2aGloss.
  ///
  /// In ja, this message translates to:
  /// **'報告書|この|明日|使う|できる|？'**
  String get wordOrderEx2aGloss;

  /// No description provided for @wordOrderEx2aMeaning.
  ///
  /// In ja, this message translates to:
  /// **'この報告書、明日使える？'**
  String get wordOrderEx2aMeaning;

  /// No description provided for @wordOrderEx3aGloss.
  ///
  /// In ja, this message translates to:
  /// **'私|食べる|ご飯'**
  String get wordOrderEx3aGloss;

  /// No description provided for @wordOrderEx3aMeaning.
  ///
  /// In ja, this message translates to:
  /// **'私はご飯を食べる'**
  String get wordOrderEx3aMeaning;

  /// No description provided for @wordOrderRule3Note.
  ///
  /// In ja, this message translates to:
  /// **'分かりきった「だれが」「何を」はよく省かれます。'**
  String get wordOrderRule3Note;

  /// No description provided for @wordOrderEx4aGloss.
  ///
  /// In ja, this message translates to:
  /// **'家|大きい'**
  String get wordOrderEx4aGloss;

  /// No description provided for @wordOrderEx4aMeaning.
  ///
  /// In ja, this message translates to:
  /// **'大きい家'**
  String get wordOrderEx4aMeaning;

  /// No description provided for @wordOrderEx4bGloss.
  ///
  /// In ja, this message translates to:
  /// **'家|〜の|私'**
  String get wordOrderEx4bGloss;

  /// No description provided for @wordOrderEx4bMeaning.
  ///
  /// In ja, this message translates to:
  /// **'私の家'**
  String get wordOrderEx4bMeaning;

  /// No description provided for @wordOrderRule4Note.
  ///
  /// In ja, this message translates to:
  /// **'บ้านใหญ่ は「家は大きい」という文にもなります。形容詞はそのまま述語になり、เป็น は要りません。ของ は省くこともあります。'**
  String get wordOrderRule4Note;

  /// No description provided for @wordOrderEx5aGloss.
  ///
  /// In ja, this message translates to:
  /// **'猫|2|匹'**
  String get wordOrderEx5aGloss;

  /// No description provided for @wordOrderEx5aMeaning.
  ///
  /// In ja, this message translates to:
  /// **'猫2匹'**
  String get wordOrderEx5aMeaning;

  /// No description provided for @wordOrderEx5bGloss.
  ///
  /// In ja, this message translates to:
  /// **'猫|2|匹|この'**
  String get wordOrderEx5bGloss;

  /// No description provided for @wordOrderEx5bMeaning.
  ///
  /// In ja, this message translates to:
  /// **'この2匹の猫'**
  String get wordOrderEx5bMeaning;

  /// No description provided for @wordOrderEx6aGloss.
  ///
  /// In ja, this message translates to:
  /// **'私|〜ない|食べる|辛い'**
  String get wordOrderEx6aGloss;

  /// No description provided for @wordOrderEx6aMeaning.
  ///
  /// In ja, this message translates to:
  /// **'私は辛いものを食べない'**
  String get wordOrderEx6aMeaning;

  /// No description provided for @wordOrderEx6bGloss.
  ///
  /// In ja, this message translates to:
  /// **'私|〜しなかった|行く'**
  String get wordOrderEx6bGloss;

  /// No description provided for @wordOrderEx6bMeaning.
  ///
  /// In ja, this message translates to:
  /// **'私は行かなかった'**
  String get wordOrderEx6bMeaning;

  /// No description provided for @wordOrderEx6cGloss.
  ///
  /// In ja, this message translates to:
  /// **'行く|できない'**
  String get wordOrderEx6cGloss;

  /// No description provided for @wordOrderEx6cMeaning.
  ///
  /// In ja, this message translates to:
  /// **'行けない'**
  String get wordOrderEx6cMeaning;

  /// No description provided for @wordOrderRule6Note.
  ///
  /// In ja, this message translates to:
  /// **'ไม่ได้＋動詞は「実際には〜しなかった・していない」。「〜できない」の ไม่ได้ は動詞の後ろです。'**
  String get wordOrderRule6Note;

  /// No description provided for @wordOrderEx7aGloss.
  ///
  /// In ja, this message translates to:
  /// **'あなた|食べる|何'**
  String get wordOrderEx7aGloss;

  /// No description provided for @wordOrderEx7aMeaning.
  ///
  /// In ja, this message translates to:
  /// **'何を食べる？'**
  String get wordOrderEx7aMeaning;

  /// No description provided for @wordOrderEx7bGloss.
  ///
  /// In ja, this message translates to:
  /// **'行く|どこ'**
  String get wordOrderEx7bGloss;

  /// No description provided for @wordOrderEx7bMeaning.
  ///
  /// In ja, this message translates to:
  /// **'どこへ行く？'**
  String get wordOrderEx7bMeaning;

  /// No description provided for @wordOrderEx7cGloss.
  ///
  /// In ja, this message translates to:
  /// **'食べる|？'**
  String get wordOrderEx7cGloss;

  /// No description provided for @wordOrderEx7cMeaning.
  ///
  /// In ja, this message translates to:
  /// **'食べる？'**
  String get wordOrderEx7cMeaning;

  /// No description provided for @wordOrderEx8aGloss.
  ///
  /// In ja, this message translates to:
  /// **'私|〜する予定|行く'**
  String get wordOrderEx8aGloss;

  /// No description provided for @wordOrderEx8aMeaning.
  ///
  /// In ja, this message translates to:
  /// **'私は行きます'**
  String get wordOrderEx8aMeaning;

  /// No description provided for @wordOrderEx8bGloss.
  ///
  /// In ja, this message translates to:
  /// **'食べる|ご飯|もう〜した'**
  String get wordOrderEx8bGloss;

  /// No description provided for @wordOrderEx8bMeaning.
  ///
  /// In ja, this message translates to:
  /// **'もうご飯を食べた'**
  String get wordOrderEx8bMeaning;

  /// No description provided for @wordOrderEx9aGloss.
  ///
  /// In ja, this message translates to:
  /// **'明日|私|〜する予定|行く|チェンマイ'**
  String get wordOrderEx9aGloss;

  /// No description provided for @wordOrderEx9aMeaning.
  ///
  /// In ja, this message translates to:
  /// **'明日、チェンマイへ行きます'**
  String get wordOrderEx9aMeaning;

  /// No description provided for @wordOrderEx9bGloss.
  ///
  /// In ja, this message translates to:
  /// **'私|働く|〜で|バンコク'**
  String get wordOrderEx9bGloss;

  /// No description provided for @wordOrderEx9bMeaning.
  ///
  /// In ja, this message translates to:
  /// **'私はバンコクで働いています'**
  String get wordOrderEx9bMeaning;

  /// No description provided for @wordOrderEx10aGloss.
  ///
  /// In ja, this message translates to:
  /// **'食べる|？|丁寧（女性）'**
  String get wordOrderEx10aGloss;

  /// No description provided for @wordOrderEx10aMeaning.
  ///
  /// In ja, this message translates to:
  /// **'食べますか？'**
  String get wordOrderEx10aMeaning;

  /// No description provided for @wordOrderEx10bGloss.
  ///
  /// In ja, this message translates to:
  /// **'食べる|もう〜した|丁寧（女性）'**
  String get wordOrderEx10bGloss;

  /// No description provided for @wordOrderEx10bMeaning.
  ///
  /// In ja, this message translates to:
  /// **'もう食べました'**
  String get wordOrderEx10bMeaning;

  /// No description provided for @wordOrderRule5Note.
  ///
  /// In ja, this message translates to:
  /// **'แมวตัวหนึ่ง のように類別詞の後ろに หนึ่ง を置くと、「ある猫」という意味になります。'**
  String get wordOrderRule5Note;

  /// No description provided for @wordOrderEx10cGloss.
  ///
  /// In ja, this message translates to:
  /// **'おいしい|〜ね|丁寧（女性）'**
  String get wordOrderEx10cGloss;

  /// No description provided for @wordOrderEx10cMeaning.
  ///
  /// In ja, this message translates to:
  /// **'おいしいですね'**
  String get wordOrderEx10cMeaning;

  /// No description provided for @wordOrderRule11Title.
  ///
  /// In ja, this message translates to:
  /// **'文で説明するときは「名詞 → ที่ → 説明」'**
  String get wordOrderRule11Title;

  /// No description provided for @wordOrderRule11Body.
  ///
  /// In ja, this message translates to:
  /// **'「私が好きな店」のように文で名詞を説明するときも、説明は後ろです。名詞の後に ที่ を置き、その後ろに説明を続けるのが基本です。'**
  String get wordOrderRule11Body;

  /// No description provided for @wordOrderEx11aGloss.
  ///
  /// In ja, this message translates to:
  /// **'店|（つなぐ語）|私|好き'**
  String get wordOrderEx11aGloss;

  /// No description provided for @wordOrderEx11aMeaning.
  ///
  /// In ja, this message translates to:
  /// **'私が好きな店'**
  String get wordOrderEx11aMeaning;

  /// No description provided for @wordOrderRule12Title.
  ///
  /// In ja, this message translates to:
  /// **'「〜と」「〜の上に」などは名詞の前'**
  String get wordOrderRule12Title;

  /// No description provided for @wordOrderRule12Body.
  ///
  /// In ja, this message translates to:
  /// **'กับ（〜と）・ใน（〜の中で）・บน（〜の上に）・ให้（〜に）・ที่（〜で）は名詞の前に置きます。日本語の「〜と」「〜で」とは逆です。'**
  String get wordOrderRule12Body;

  /// No description provided for @wordOrderEx12aGloss.
  ///
  /// In ja, this message translates to:
  /// **'私|行く|〜と|友達'**
  String get wordOrderEx12aGloss;

  /// No description provided for @wordOrderEx12aMeaning.
  ///
  /// In ja, this message translates to:
  /// **'私は友達と行く'**
  String get wordOrderEx12aMeaning;

  /// No description provided for @wordOrderEx12bGloss.
  ///
  /// In ja, this message translates to:
  /// **'猫|いる|〜の上|机'**
  String get wordOrderEx12bGloss;

  /// No description provided for @wordOrderEx12bMeaning.
  ///
  /// In ja, this message translates to:
  /// **'猫は机の上にいる'**
  String get wordOrderEx12bMeaning;

  /// No description provided for @wordOrderRule13Title.
  ///
  /// In ja, this message translates to:
  /// **'「とても」「少し」は後ろ'**
  String get wordOrderRule13Title;

  /// No description provided for @wordOrderRule13Body.
  ///
  /// In ja, this message translates to:
  /// **'มาก（とても）・จริงๆ（本当に）・นิดหน่อย（少し）は、形容詞や動詞の後ろに置きます。日本語と逆です。'**
  String get wordOrderRule13Body;

  /// No description provided for @wordOrderEx13aGloss.
  ///
  /// In ja, this message translates to:
  /// **'料理|この|おいしい|とても'**
  String get wordOrderEx13aGloss;

  /// No description provided for @wordOrderEx13aMeaning.
  ///
  /// In ja, this message translates to:
  /// **'この料理はとてもおいしい'**
  String get wordOrderEx13aMeaning;

  /// No description provided for @wordOrderRule14Title.
  ///
  /// In ja, this message translates to:
  /// **'比べるときは「形容詞 → กว่า → 相手」'**
  String get wordOrderRule14Title;

  /// No description provided for @wordOrderRule14Body.
  ///
  /// In ja, this message translates to:
  /// **'「AはBより〜」は「A＋形容詞＋กว่า＋B」。「一番〜」は形容詞の後ろに ที่สุด を付けます。'**
  String get wordOrderRule14Body;

  /// No description provided for @wordOrderEx14aGloss.
  ///
  /// In ja, this message translates to:
  /// **'今日|暑い|〜より|昨日'**
  String get wordOrderEx14aGloss;

  /// No description provided for @wordOrderEx14aMeaning.
  ///
  /// In ja, this message translates to:
  /// **'今日は昨日より暑い'**
  String get wordOrderEx14aMeaning;

  /// No description provided for @wordOrderEx14bGloss.
  ///
  /// In ja, this message translates to:
  /// **'もの|この|良い|一番'**
  String get wordOrderEx14bGloss;

  /// No description provided for @wordOrderEx14bMeaning.
  ///
  /// In ja, this message translates to:
  /// **'これが一番いい'**
  String get wordOrderEx14bMeaning;

  /// No description provided for @wordOrderRule15Title.
  ///
  /// In ja, this message translates to:
  /// **'「〜したい」は動詞の前、「できる」は後ろ'**
  String get wordOrderRule15Title;

  /// No description provided for @wordOrderRule15Body.
  ///
  /// In ja, this message translates to:
  /// **'อยาก（〜したい）・ต้อง（〜しなければ）・ควร（〜したほうがいい）は動詞の前。ได้（できる）は動詞と目的語の後ろです。'**
  String get wordOrderRule15Body;

  /// No description provided for @wordOrderEx15aGloss.
  ///
  /// In ja, this message translates to:
  /// **'私|〜したい|食べる|ソムタム'**
  String get wordOrderEx15aGloss;

  /// No description provided for @wordOrderEx15aMeaning.
  ///
  /// In ja, this message translates to:
  /// **'私はソムタムを食べたい'**
  String get wordOrderEx15aMeaning;

  /// No description provided for @wordOrderEx15bGloss.
  ///
  /// In ja, this message translates to:
  /// **'私|話す|タイ語|できる'**
  String get wordOrderEx15bGloss;

  /// No description provided for @wordOrderEx15bMeaning.
  ///
  /// In ja, this message translates to:
  /// **'私はタイ語を話せる'**
  String get wordOrderEx15bMeaning;

  /// No description provided for @wordOrderRule16Title.
  ///
  /// In ja, this message translates to:
  /// **'動詞はそのまま続けて並べる'**
  String get wordOrderRule16Title;

  /// No description provided for @wordOrderRule16Body.
  ///
  /// In ja, this message translates to:
  /// **'動詞を続けると、目的（ไป + ซื้อ + ของ）・順序（อาบน้ำ + นอน）・方法（เดิน + กลับ + บ้าน）を表せます。基本は意味の流れに沿って並べます。'**
  String get wordOrderRule16Body;

  /// No description provided for @wordOrderEx16aGloss.
  ///
  /// In ja, this message translates to:
  /// **'私|行く|買う|物'**
  String get wordOrderEx16aGloss;

  /// No description provided for @wordOrderEx16aMeaning.
  ///
  /// In ja, this message translates to:
  /// **'私は買い物に行く'**
  String get wordOrderEx16aMeaning;

  /// No description provided for @wordOrderEx16bGloss.
  ///
  /// In ja, this message translates to:
  /// **'取る|水|来る'**
  String get wordOrderEx16bGloss;

  /// No description provided for @wordOrderEx16bMeaning.
  ///
  /// In ja, this message translates to:
  /// **'水を持ってくる'**
  String get wordOrderEx16bMeaning;

  /// No description provided for @wordOrderEx16cGloss.
  ///
  /// In ja, this message translates to:
  /// **'歩く|戻る|家'**
  String get wordOrderEx16cGloss;

  /// No description provided for @wordOrderEx16cMeaning.
  ///
  /// In ja, this message translates to:
  /// **'歩いて家に帰る'**
  String get wordOrderEx16cMeaning;

  /// No description provided for @wordOrderRule17Title.
  ///
  /// In ja, this message translates to:
  /// **'後ろの動詞で結果・続きを表す'**
  String get wordOrderRule17Title;

  /// No description provided for @wordOrderRule17Body.
  ///
  /// In ja, this message translates to:
  /// **'動詞の後ろに หมด（すべて〜する）・เสร็จ（〜し終える）を置くと、動作の結果を表します。ต่อ（続ける）なら、その動作を続ける意味です。'**
  String get wordOrderRule17Body;

  /// No description provided for @wordOrderEx17aGloss.
  ///
  /// In ja, this message translates to:
  /// **'食べる|なくなる'**
  String get wordOrderEx17aGloss;

  /// No description provided for @wordOrderEx17aMeaning.
  ///
  /// In ja, this message translates to:
  /// **'全部食べる'**
  String get wordOrderEx17aMeaning;

  /// No description provided for @wordOrderEx17bGloss.
  ///
  /// In ja, this message translates to:
  /// **'食べる|終わる'**
  String get wordOrderEx17bGloss;

  /// No description provided for @wordOrderEx17bMeaning.
  ///
  /// In ja, this message translates to:
  /// **'食べ終わる'**
  String get wordOrderEx17bMeaning;

  /// No description provided for @wordOrderEx17cGloss.
  ///
  /// In ja, this message translates to:
  /// **'食べる|続ける'**
  String get wordOrderEx17cGloss;

  /// No description provided for @wordOrderEx17cMeaning.
  ///
  /// In ja, this message translates to:
  /// **'食べ続ける'**
  String get wordOrderEx17cMeaning;

  /// No description provided for @wordOrderRule18Title.
  ///
  /// In ja, this message translates to:
  /// **'同じ動詞を重ねる（ๆ）'**
  String get wordOrderRule18Title;

  /// No description provided for @wordOrderRule18Body.
  ///
  /// In ja, this message translates to:
  /// **'ๆ は直前の語を繰り返す記号です。動詞を重ねると、軽く（ลองๆ ดู）・〜たり〜たり（เดินๆ หยุดๆ）・なんとなくやしばらく（ดูๆ ไปก่อน）を表せます。'**
  String get wordOrderRule18Body;

  /// No description provided for @wordOrderEx18aGloss.
  ///
  /// In ja, this message translates to:
  /// **'ちょっと試す|みる'**
  String get wordOrderEx18aGloss;

  /// No description provided for @wordOrderEx18aMeaning.
  ///
  /// In ja, this message translates to:
  /// **'ちょっと試してみる'**
  String get wordOrderEx18aMeaning;

  /// No description provided for @wordOrderEx18bGloss.
  ///
  /// In ja, this message translates to:
  /// **'歩いたり|止まったり'**
  String get wordOrderEx18bGloss;

  /// No description provided for @wordOrderEx18bMeaning.
  ///
  /// In ja, this message translates to:
  /// **'歩いたり止まったりする'**
  String get wordOrderEx18bMeaning;

  /// No description provided for @wordOrderEx18cGloss.
  ///
  /// In ja, this message translates to:
  /// **'しばらく見る|〜していく|ひとまず'**
  String get wordOrderEx18cGloss;

  /// No description provided for @wordOrderEx18cMeaning.
  ///
  /// In ja, this message translates to:
  /// **'とりあえず様子を見る'**
  String get wordOrderEx18cMeaning;

  /// No description provided for @wordOrderRule18Note.
  ///
  /// In ja, this message translates to:
  /// **'動詞以外も重ねます。เร็วๆ（速く）・บ่อยๆ（よく）のほか、名詞では เด็กๆ（子どもたち）などがあります。'**
  String get wordOrderRule18Note;

  /// No description provided for @thaiScriptGuideTitle.
  ///
  /// In ja, this message translates to:
  /// **'タイ文字ガイド'**
  String get thaiScriptGuideTitle;

  /// No description provided for @thaiScriptGuideHeading.
  ///
  /// In ja, this message translates to:
  /// **'タイ文字を部品に分けて読む'**
  String get thaiScriptGuideHeading;

  /// No description provided for @thaiScriptGuideIntro.
  ///
  /// In ja, this message translates to:
  /// **'全部を暗記しなくても大丈夫です。よく出る子音と母音から、単語の中で見つけられるようになりましょう。札を押すと音を聞けます。'**
  String get thaiScriptGuideIntro;

  /// No description provided for @thaiScriptBasicsTitle.
  ///
  /// In ja, this message translates to:
  /// **'1. タイ文字のしくみ'**
  String get thaiScriptBasicsTitle;

  /// No description provided for @thaiScriptBasicsBody.
  ///
  /// In ja, this message translates to:
  /// **'1つの音節は、主に子音字＋母音記号＋声調記号でできています。末子音が付くこともあります。'**
  String get thaiScriptBasicsBody;

  /// No description provided for @thaiScriptBasicsDirection.
  ///
  /// In ja, this message translates to:
  /// **'文は左から右へ読みます。英語のように単語ごとにはスペースを空けず、文やまとまりの切れ目で空けます。'**
  String get thaiScriptBasicsDirection;

  /// No description provided for @thaiScriptBasicsVowelPosition.
  ///
  /// In ja, this message translates to:
  /// **'母音記号は子音の後ろだけでなく、前・上・下、または子音を囲む位置に付きます。書く位置と、読む音の順番は同じとは限りません。'**
  String get thaiScriptBasicsVowelPosition;

  /// No description provided for @thaiScriptConsonantsTitle.
  ///
  /// In ja, this message translates to:
  /// **'2. よく使う子音'**
  String get thaiScriptConsonantsTitle;

  /// No description provided for @thaiScriptConsonantsBody.
  ///
  /// In ja, this message translates to:
  /// **'大きな字が子音字、その下が字の名前です。「頭」は音節の最初、「末」は最後に来たときの音。高・中・低のクラスは声調を決める手がかりです。札を押して字の名前を聞けます。'**
  String get thaiScriptConsonantsBody;

  /// No description provided for @thaiScriptConsonantCarrierNote.
  ///
  /// In ja, this message translates to:
  /// **'อ は音を持たない子音です。母音だけの音を書くとき、母音記号を付ける台になります（อา＝aa、อิ＝i）。'**
  String get thaiScriptConsonantCarrierNote;

  /// No description provided for @thaiScriptConsonantSounds.
  ///
  /// In ja, this message translates to:
  /// **'頭 {initial}・末 {finalSound}'**
  String thaiScriptConsonantSounds(String initial, String finalSound);

  /// No description provided for @thaiScriptVowelsTitle.
  ///
  /// In ja, this message translates to:
  /// **'3. 母音記号の位置と長さ'**
  String get thaiScriptVowelsTitle;

  /// No description provided for @thaiScriptVowelsBody.
  ///
  /// In ja, this message translates to:
  /// **'อ を子音の代わりの台にして、記号の位置を見ます。母音には短い音と長い音があり、長さが違うと別の語になります。'**
  String get thaiScriptVowelsBody;

  /// No description provided for @thaiScriptVowelPositions.
  ///
  /// In ja, this message translates to:
  /// **'子音の前|子音の後ろ|子音の上|子音の下|子音を囲む'**
  String get thaiScriptVowelPositions;

  /// No description provided for @thaiScriptVowelPairsTitle.
  ///
  /// In ja, this message translates to:
  /// **'短母音と長母音'**
  String get thaiScriptVowelPairsTitle;

  /// No description provided for @thaiScriptVowelPairsBody.
  ///
  /// In ja, this message translates to:
  /// **'読みで同じ母音が2つ並ぶものは、長く伸ばします。短い形では ะ が付いたり、単語の中で形が変わったりします。'**
  String get thaiScriptVowelPairsBody;

  /// No description provided for @thaiScriptVowelChangeTitle.
  ///
  /// In ja, this message translates to:
  /// **'末子音が付くと形が変わる母音'**
  String get thaiScriptVowelChangeTitle;

  /// No description provided for @thaiScriptVowelChangeBody.
  ///
  /// In ja, this message translates to:
  /// **'後ろに子音（末子音）が付くと、母音の記号が別の形になったり、消えたりします。'**
  String get thaiScriptVowelChangeBody;

  /// No description provided for @thaiScriptVowelChangeNotes.
  ///
  /// In ja, this message translates to:
  /// **'ะ が上の ั になる|母音の記号が消える|ะ が消え、上に ็ が付く|ะ が消え、上に ็ が付く|ั が消える|後ろの อ が上の ิ になる|ย で終わると อ が消える|後ろの อ が消える|ร で終わると อ が消える|็ と อ の形になる（主に外来語）|รร の後ろに子音がなければ an、あれば a と読む'**
  String get thaiScriptVowelChangeNotes;

  /// No description provided for @thaiScriptHiddenVowelTitle.
  ///
  /// In ja, this message translates to:
  /// **'書かれない母音と例外'**
  String get thaiScriptHiddenVowelTitle;

  /// No description provided for @thaiScriptHiddenVowelBody.
  ///
  /// In ja, this message translates to:
  /// **'母音の記号がなくても、短い a を補って読む語があります。記号どおりに読まない語もあります。'**
  String get thaiScriptHiddenVowelBody;

  /// No description provided for @thaiScriptHiddenVowelNotes.
  ///
  /// In ja, this message translates to:
  /// **'ส の後ろに短い a を補って読む|ข の後ろに短い a を補って読む|็ が付くが、例外として長く読む'**
  String get thaiScriptHiddenVowelNotes;

  /// No description provided for @thaiScriptToneMarksTitle.
  ///
  /// In ja, this message translates to:
  /// **'4. 声調記号'**
  String get thaiScriptToneMarksTitle;

  /// No description provided for @thaiScriptToneMarksBody.
  ///
  /// In ja, this message translates to:
  /// **'子音の上に付く4つの記号です。記号そのものが声の上げ下げを直接表すのではなく、子音クラスとの組み合わせで声調が決まります。'**
  String get thaiScriptToneMarksBody;

  /// No description provided for @thaiScriptToneRule.
  ///
  /// In ja, this message translates to:
  /// **'声調は、子音クラス（高・中・低）×声調記号×音節の種類（母音の長短・末子音）から決まります。記号がない音節にも声調があります。'**
  String get thaiScriptToneRule;

  /// No description provided for @thaiScriptOpenToneGuide.
  ///
  /// In ja, this message translates to:
  /// **'声調の決まり方を詳しく見る'**
  String get thaiScriptOpenToneGuide;

  /// No description provided for @thaiScriptToneGuideNote.
  ///
  /// In ja, this message translates to:
  /// **'まずは声調記号を見つけられれば十分です。組み合わせの表は声調ガイドで確認できます。'**
  String get thaiScriptToneGuideNote;

  /// No description provided for @thaiScriptWordsTitle.
  ///
  /// In ja, this message translates to:
  /// **'5. 単語を分解して読む'**
  String get thaiScriptWordsTitle;

  /// No description provided for @thaiScriptWordsBody.
  ///
  /// In ja, this message translates to:
  /// **'書かれた順ではなく、子音・母音・声調記号を探します。同じ色の札が同じ役割です。単語を押すと音を聞けます。'**
  String get thaiScriptWordsBody;

  /// No description provided for @thaiScriptWordMeanings.
  ///
  /// In ja, this message translates to:
  /// **'〜ない|良い|私たち・私|食べる|来る'**
  String get thaiScriptWordMeanings;

  /// No description provided for @thaiScriptConsonantLabel.
  ///
  /// In ja, this message translates to:
  /// **'子音'**
  String get thaiScriptConsonantLabel;

  /// No description provided for @thaiScriptFinalConsonantLabel.
  ///
  /// In ja, this message translates to:
  /// **'末子音'**
  String get thaiScriptFinalConsonantLabel;

  /// No description provided for @thaiScriptVowelLabel.
  ///
  /// In ja, this message translates to:
  /// **'母音'**
  String get thaiScriptVowelLabel;

  /// No description provided for @thaiScriptToneMarkLabel.
  ///
  /// In ja, this message translates to:
  /// **'声調記号'**
  String get thaiScriptToneMarkLabel;

  /// No description provided for @pronGuideTitle.
  ///
  /// In ja, this message translates to:
  /// **'タイ語の発音ガイド'**
  String get pronGuideTitle;

  /// No description provided for @pronGuideHeading.
  ///
  /// In ja, this message translates to:
  /// **'タイ語の発音のポイント'**
  String get pronGuideHeading;

  /// No description provided for @pronGuideIntro.
  ///
  /// In ja, this message translates to:
  /// **'アプリの読みは、ローマ字に記号を足した表記です。日本語にない音の区別を、読みの記号と一緒に押さえましょう。声調は「声調ガイド」で説明しています。'**
  String get pronGuideIntro;

  /// No description provided for @pronSymbolsTitle.
  ///
  /// In ja, this message translates to:
  /// **'読みの記号'**
  String get pronSymbolsTitle;

  /// No description provided for @pronSymbolsBody.
  ///
  /// In ja, this message translates to:
  /// **'日本語のローマ字と読み方が違うものだけをまとめました。'**
  String get pronSymbolsBody;

  /// No description provided for @pronSymbolsDescs.
  ///
  /// In ja, this message translates to:
  /// **'ɛ は口を大きく開けた「エ」、ɔ は口を丸く大きく開けた「オ」|日本語より口をすぼめて言う「オ」「ウ」|口を「イ」の形にして言う「ウ」|口を半開きにした、力の抜けた「ウ」と「ア」の間|同じ母音が2つ並んだら長くのばす|k は息を出さない「カ」（「ガ」に近く聞こえる）、kh は息を強く出す「カ」|h が付くと息を強く出す。t・p は息を出さない|鼻に抜く「ン」。語頭にも来る|声調。記号なしは平ら、à 低い、â 下がる、á 高い、ǎ 上がる'**
  String get pronSymbolsDescs;

  /// No description provided for @pronAspTitle.
  ///
  /// In ja, this message translates to:
  /// **'息を出す音・出さない音'**
  String get pronAspTitle;

  /// No description provided for @pronAspBody.
  ///
  /// In ja, this message translates to:
  /// **'kh・th・ph・ch は息を強く出し、k・t・p・j は息を出さずに言います。日本語では区別しませんが、タイ語では別の語になります。'**
  String get pronAspBody;

  /// No description provided for @pronAspMeanings.
  ///
  /// In ja, this message translates to:
  /// **'鶏|卵|目|塗る|投げる|連れて行く'**
  String get pronAspMeanings;

  /// No description provided for @pronAspNote.
  ///
  /// In ja, this message translates to:
  /// **'口の前に手をかざして言ってみましょう。kh・th・ph で息が当たり、k・t・p で当たらなければ区別できています。'**
  String get pronAspNote;

  /// No description provided for @pronLengthTitle.
  ///
  /// In ja, this message translates to:
  /// **'長い母音・短い母音'**
  String get pronLengthTitle;

  /// No description provided for @pronLengthBody.
  ///
  /// In ja, this message translates to:
  /// **'aa・ii のように同じ母音が2つ並んだ読みは長くのばします。長さが違うだけで別の語になります。'**
  String get pronLengthBody;

  /// No description provided for @pronLengthMeanings.
  ///
  /// In ja, this message translates to:
  /// **'入る|ご飯|彼|白い'**
  String get pronLengthMeanings;

  /// No description provided for @pronVowelTitle.
  ///
  /// In ja, this message translates to:
  /// **'似た母音を区別する'**
  String get pronVowelTitle;

  /// No description provided for @pronVowelBody.
  ///
  /// In ja, this message translates to:
  /// **'e と ɛ、o と ɔ、u と ʉ は日本語ではどちらも同じ音に聞こえます。ɛ・ɔ は口を大きく開け、ʉ は口を「イ」の形にして「ウ」と言います。'**
  String get pronVowelBody;

  /// No description provided for @pronVowelMeanings.
  ///
  /// In ja, this message translates to:
  /// **'子ども|日差し|机|部屋|見る|手|お金|歩く'**
  String get pronVowelMeanings;

  /// No description provided for @pronFinalTitle.
  ///
  /// In ja, this message translates to:
  /// **'語末の k・t・p は音を出さない'**
  String get pronFinalTitle;

  /// No description provided for @pronFinalBody.
  ///
  /// In ja, this message translates to:
  /// **'語末の k・t・p は口の形だけ作って止め、「ク・ト・プ」とは言いません。n と ng も区別します。'**
  String get pronFinalBody;

  /// No description provided for @pronFinalMeanings.
  ///
  /// In ja, this message translates to:
  /// **'鳥|車|〜と|皿|薄い'**
  String get pronFinalMeanings;

  /// No description provided for @pronFinalNote.
  ///
  /// In ja, this message translates to:
  /// **'タイ文字では、語末の ด・ส・ช なども t、บ・พ なども p の音になります。'**
  String get pronFinalNote;

  /// No description provided for @pronCasualTitle.
  ///
  /// In ja, this message translates to:
  /// **'会話での崩れ'**
  String get pronCasualTitle;

  /// No description provided for @pronCasualBody.
  ///
  /// In ja, this message translates to:
  /// **'会話では読みどおりに言わないことがよくあります。r が l になる、子音が2つ続くと後ろが落ちる、声調が変わる、などです。'**
  String get pronCasualBody;

  /// No description provided for @pronCasualMeanings.
  ///
  /// In ja, this message translates to:
  /// **'愛する|丁寧（男性）|〜か？|私（女性）'**
  String get pronCasualMeanings;

  /// No description provided for @pronCasualNote.
  ///
  /// In ja, this message translates to:
  /// **'聞いて分かれば十分です。無理に真似する必要はありません。'**
  String get pronCasualNote;

  /// No description provided for @guideRoleQuizWordOrder.
  ///
  /// In ja, this message translates to:
  /// **'並び替えクイズ：まとめクイズの一部で、例文の4つの語を正しい順に並べます。解答後の「語順について詳しく学ぶ」から語順ガイドを開けます。'**
  String get guideRoleQuizWordOrder;

  /// No description provided for @guideHowSettingsGuides.
  ///
  /// In ja, this message translates to:
  /// **'「タイ文字ガイド」「発音ガイド」「声調ガイド」「語順ガイド」で、文字・読み・声調・語順のきまりを読み返せます。'**
  String get guideHowSettingsGuides;

  /// No description provided for @streakChipDays.
  ///
  /// In ja, this message translates to:
  /// **'{count}日'**
  String streakChipDays(int count);

  /// No description provided for @streakTitle.
  ///
  /// In ja, this message translates to:
  /// **'例文 {count}日継続'**
  String streakTitle(int count);

  /// No description provided for @streakBurstDays.
  ///
  /// In ja, this message translates to:
  /// **'{count}日'**
  String streakBurstDays(int count);

  /// No description provided for @streakBurstWeeks.
  ///
  /// In ja, this message translates to:
  /// **'{count}週間'**
  String streakBurstWeeks(int count);

  /// No description provided for @streakBurstMonth.
  ///
  /// In ja, this message translates to:
  /// **'1か月'**
  String get streakBurstMonth;

  /// No description provided for @streakBurstDay1.
  ///
  /// In ja, this message translates to:
  /// **'最高のスタート！'**
  String get streakBurstDay1;

  /// No description provided for @streakBurstDay2.
  ///
  /// In ja, this message translates to:
  /// **'今日もできた！'**
  String get streakBurstDay2;

  /// No description provided for @streakBurstDay3.
  ///
  /// In ja, this message translates to:
  /// **'3日連続、すごい！'**
  String get streakBurstDay3;

  /// No description provided for @streakBurstBack.
  ///
  /// In ja, this message translates to:
  /// **'おかえりなさい！'**
  String get streakBurstBack;

  /// No description provided for @streakBurstKeep.
  ///
  /// In ja, this message translates to:
  /// **'その調子！'**
  String get streakBurstKeep;

  /// No description provided for @streakBurstHabit.
  ///
  /// In ja, this message translates to:
  /// **'いい習慣になってきた！'**
  String get streakBurstHabit;

  /// No description provided for @streakBurstHabitSolid.
  ///
  /// In ja, this message translates to:
  /// **'もう立派な習慣！'**
  String get streakBurstHabitSolid;

  /// No description provided for @streakBurstBuilt.
  ///
  /// In ja, this message translates to:
  /// **'積み重ねがすごい！'**
  String get streakBurstBuilt;

  /// No description provided for @streakBurstRecord.
  ///
  /// In ja, this message translates to:
  /// **'ものすごい記録！'**
  String get streakBurstRecord;

  /// No description provided for @streakBurstLegend.
  ///
  /// In ja, this message translates to:
  /// **'伝説はまだ続く！'**
  String get streakBurstLegend;

  /// No description provided for @streakPraiseWell.
  ///
  /// In ja, this message translates to:
  /// **'よくできたね'**
  String get streakPraiseWell;

  /// No description provided for @streakPraiseGreat.
  ///
  /// In ja, this message translates to:
  /// **'すごいね'**
  String get streakPraiseGreat;

  /// No description provided for @streakPraiseAwesome.
  ///
  /// In ja, this message translates to:
  /// **'最高！'**
  String get streakPraiseAwesome;

  /// No description provided for @streakPraiseSuper.
  ///
  /// In ja, this message translates to:
  /// **'最高すぎる！'**
  String get streakPraiseSuper;

  /// No description provided for @streakPraiseAmazing.
  ///
  /// In ja, this message translates to:
  /// **'とびきりすごい！'**
  String get streakPraiseAmazing;

  /// No description provided for @streakPraiseExcellent.
  ///
  /// In ja, this message translates to:
  /// **'本当に素晴らしい！'**
  String get streakPraiseExcellent;

  /// No description provided for @streakPraiseRare.
  ///
  /// In ja, this message translates to:
  /// **'並じゃない！'**
  String get streakPraiseRare;

  /// No description provided for @streakPraiseGodTier.
  ///
  /// In ja, this message translates to:
  /// **'神レベルにすごい！'**
  String get streakPraiseGodTier;

  /// No description provided for @streakPraiseLegend.
  ///
  /// In ja, this message translates to:
  /// **'もう伝説！'**
  String get streakPraiseLegend;

  /// No description provided for @streakRestart.
  ///
  /// In ja, this message translates to:
  /// **'1本作ると再スタート'**
  String get streakRestart;

  /// No description provided for @streakStart.
  ///
  /// In ja, this message translates to:
  /// **'今日の1本で記録を始めよう'**
  String get streakStart;

  /// No description provided for @streakBest.
  ///
  /// In ja, this message translates to:
  /// **'最長 {count}日'**
  String streakBest(int count);

  /// No description provided for @streakNextMilestone.
  ///
  /// In ja, this message translates to:
  /// **'{target}日まで あと{count}日'**
  String streakNextMilestone(int count, int target);

  /// No description provided for @streakRescuePending.
  ///
  /// In ja, this message translates to:
  /// **'今日の昼の12時までに1問解くと、継続記録がつながります'**
  String get streakRescuePending;

  /// No description provided for @streakRescueNoticeTitle.
  ///
  /// In ja, this message translates to:
  /// **'継続記録、まだ間に合います！'**
  String get streakRescueNoticeTitle;

  /// No description provided for @streakRescueNoticeBody.
  ///
  /// In ja, this message translates to:
  /// **'{count}日の継続記録を守るなら、今日の昼の12時までに1問でOK'**
  String streakRescueNoticeBody(int count);

  /// No description provided for @streakRescueChannelName.
  ///
  /// In ja, this message translates to:
  /// **'継続記録のお知らせ'**
  String get streakRescueChannelName;

  /// No description provided for @streakRescueChannelDescription.
  ///
  /// In ja, this message translates to:
  /// **'1日休んだとき、継続記録をつなげる期限をお知らせします'**
  String get streakRescueChannelDescription;

  /// No description provided for @streakToday.
  ///
  /// In ja, this message translates to:
  /// **'今日'**
  String get streakToday;

  /// 月曜始まりの曜日1文字×7。1文字ずつ切って使う。
  ///
  /// In ja, this message translates to:
  /// **'月火水木金土日'**
  String get streakWeekdayLetters;

  /// 例文詳細を初めて開いた人への案内カード（DetailGuideCard）
  ///
  /// In ja, this message translates to:
  /// **'この画面でできること'**
  String get detailGuideTitle;

  /// 例文詳細を初めて開いた人への案内カード（DetailGuideCard）
  ///
  /// In ja, this message translates to:
  /// **'単語をタップして声調ルールを見る'**
  String get detailGuideWords;

  /// 例文詳細を初めて開いた人への案内カード（DetailGuideCard）
  ///
  /// In ja, this message translates to:
  /// **'なぜこの声調になるのかを、文字の組み合わせから解説'**
  String get detailGuideWordsHint;

  /// 例文詳細を初めて開いた人への案内カード（DetailGuideCard）
  ///
  /// In ja, this message translates to:
  /// **'使い方を読む'**
  String get detailGuideUsage;

  /// 例文詳細を初めて開いた人への案内カード（DetailGuideCard）
  ///
  /// In ja, this message translates to:
  /// **'どんな場面で使うか、文体や文化の背景がわかる'**
  String get detailGuideUsageHint;

  /// 例文詳細を初めて開いた人への案内カード（DetailGuideCard）
  ///
  /// In ja, this message translates to:
  /// **'学習に戻って確認クイズを解く'**
  String get detailGuideBackToQuiz;

  /// No description provided for @vocabAllSentences.
  ///
  /// In ja, this message translates to:
  /// **'すべての例文'**
  String get vocabAllSentences;

  /// No description provided for @vocabGuideTitle.
  ///
  /// In ja, this message translates to:
  /// **'復習のしかた'**
  String get vocabGuideTitle;

  /// No description provided for @vocabGuideMeaning.
  ///
  /// In ja, this message translates to:
  /// **'各円グラフは単語の覚え具合'**
  String get vocabGuideMeaning;

  /// No description provided for @vocabGuideMeaningHint.
  ///
  /// In ja, this message translates to:
  /// **'クイズの結果で増減します'**
  String get vocabGuideMeaningHint;

  /// No description provided for @vocabGuideQuiz.
  ///
  /// In ja, this message translates to:
  /// **'まとめクイズに向けて復習'**
  String get vocabGuideQuiz;

  /// No description provided for @vocabGuideQuizHint.
  ///
  /// In ja, this message translates to:
  /// **'まだ覚えていない単語から出題します'**
  String get vocabGuideQuizHint;

  /// No description provided for @vocabGuideRangeHint.
  ///
  /// In ja, this message translates to:
  /// **'「クイズに出やすい単語」は目安です'**
  String get vocabGuideRangeHint;

  /// No description provided for @vocabQuizLikely.
  ///
  /// In ja, this message translates to:
  /// **'クイズに出やすい単語'**
  String get vocabQuizLikely;

  /// No description provided for @vocabQuizOthers.
  ///
  /// In ja, this message translates to:
  /// **'そのほか'**
  String get vocabQuizOthers;

  /// No description provided for @vocabGuideTapWord.
  ///
  /// In ja, this message translates to:
  /// **'単語をタップして例文を確認'**
  String get vocabGuideTapWord;

  /// {icon} には AppBar の例文一覧アイコンが入る
  ///
  /// In ja, this message translates to:
  /// **'右上の{icon}で例文一覧も見れます'**
  String vocabGuideTapWordHint(String icon);

  /// No description provided for @vocabWordsMet.
  ///
  /// In ja, this message translates to:
  /// **'語に出会いました'**
  String get vocabWordsMet;

  /// No description provided for @vocabScoreValue.
  ///
  /// In ja, this message translates to:
  /// **'語彙スコア {score}'**
  String vocabScoreValue(int score);

  /// No description provided for @vocabRankValue.
  ///
  /// In ja, this message translates to:
  /// **'語彙ランク {rank}'**
  String vocabRankValue(int rank);

  /// No description provided for @vocabFilterAll.
  ///
  /// In ja, this message translates to:
  /// **'すべて'**
  String get vocabFilterAll;

  /// No description provided for @vocabMasterySeen.
  ///
  /// In ja, this message translates to:
  /// **'見ただけ'**
  String get vocabMasterySeen;

  /// No description provided for @vocabMasteryLearning.
  ///
  /// In ja, this message translates to:
  /// **'覚えかけ'**
  String get vocabMasteryLearning;

  /// No description provided for @vocabMasteryLearned.
  ///
  /// In ja, this message translates to:
  /// **'覚えた'**
  String get vocabMasteryLearned;

  /// No description provided for @vocabExamples.
  ///
  /// In ja, this message translates to:
  /// **'例文 {count}'**
  String vocabExamples(int count);

  /// No description provided for @vocabEmpty.
  ///
  /// In ja, this message translates to:
  /// **'まだ単語がありません'**
  String get vocabEmpty;

  /// No description provided for @vocabSearchHint.
  ///
  /// In ja, this message translates to:
  /// **'単語を検索'**
  String get vocabSearchHint;

  /// No description provided for @vocabSearchEmpty.
  ///
  /// In ja, this message translates to:
  /// **'見つかりませんでした'**
  String get vocabSearchEmpty;

  /// No description provided for @vocabLearnedAdded.
  ///
  /// In ja, this message translates to:
  /// **'覚えたに追加されました！'**
  String get vocabLearnedAdded;

  /// No description provided for @tipQuizPromptPron.
  ///
  /// In ja, this message translates to:
  /// **'発音のコツ'**
  String get tipQuizPromptPron;

  /// No description provided for @tipQuizPromptTone.
  ///
  /// In ja, this message translates to:
  /// **'声調のコツ'**
  String get tipQuizPromptTone;

  /// No description provided for @tipQuizPromptScript.
  ///
  /// In ja, this message translates to:
  /// **'タイ文字のコツ'**
  String get tipQuizPromptScript;

  /// No description provided for @tipQuizPromptWordOrder.
  ///
  /// In ja, this message translates to:
  /// **'語順のコツ'**
  String get tipQuizPromptWordOrder;

  /// No description provided for @tipQuizWordOrderQuestion.
  ///
  /// In ja, this message translates to:
  /// **'「{meaning}」を表す並びは？'**
  String tipQuizWordOrderQuestion(String meaning);

  /// No description provided for @tipQuizW7Question.
  ///
  /// In ja, this message translates to:
  /// **'「行かなかった」ではなく「行けない」はどっち？'**
  String get tipQuizW7Question;

  /// No description provided for @pronLearnMore.
  ///
  /// In ja, this message translates to:
  /// **'発音について詳しく学ぶ'**
  String get pronLearnMore;

  /// No description provided for @tipQuizCompareQuestion.
  ///
  /// In ja, this message translates to:
  /// **'2つの語の違いは？'**
  String get tipQuizCompareQuestion;

  /// No description provided for @tipQuizP1Question.
  ///
  /// In ja, this message translates to:
  /// **'「鶏」と「卵」。2つの語の違いは？'**
  String get tipQuizP1Question;

  /// No description provided for @tipQuizP1Meanings.
  ///
  /// In ja, this message translates to:
  /// **'鶏|卵'**
  String get tipQuizP1Meanings;

  /// No description provided for @tipQuizP1Choices.
  ///
  /// In ja, this message translates to:
  /// **'息を強く出すかどうか|声調の高さ|母音の長さ|最後の子音'**
  String get tipQuizP1Choices;

  /// No description provided for @tipQuizP2Question.
  ///
  /// In ja, this message translates to:
  /// **'th の h は何を表す？'**
  String get tipQuizP2Question;

  /// No description provided for @tipQuizP2Choices.
  ///
  /// In ja, this message translates to:
  /// **'息を強く出す印|舌を歯の間に挟む（英語の th）|音をのばす印|発音しない'**
  String get tipQuizP2Choices;

  /// No description provided for @tipQuizP3Question.
  ///
  /// In ja, this message translates to:
  /// **'「入る」と「ご飯」。2つの語の違いは？'**
  String get tipQuizP3Question;

  /// No description provided for @tipQuizP3Meanings.
  ///
  /// In ja, this message translates to:
  /// **'入る|ご飯'**
  String get tipQuizP3Meanings;

  /// No description provided for @tipQuizP3Choices.
  ///
  /// In ja, this message translates to:
  /// **'母音の長さ|息を強く出すかどうか|声調の高さ|最後の子音'**
  String get tipQuizP3Choices;

  /// No description provided for @tipQuizP4Question.
  ///
  /// In ja, this message translates to:
  /// **'読みで aa のように同じ母音が2つ並んだら？'**
  String get tipQuizP4Question;

  /// No description provided for @tipQuizP4Choices.
  ///
  /// In ja, this message translates to:
  /// **'長くのばす|2回に区切って言う|強く言う|高く言う'**
  String get tipQuizP4Choices;

  /// No description provided for @tipQuizP5Question.
  ///
  /// In ja, this message translates to:
  /// **'「日差し」の ɛ はどんな音？'**
  String get tipQuizP5Question;

  /// No description provided for @tipQuizP5Choices.
  ///
  /// In ja, this message translates to:
  /// **'口を大きく開けた「エ」|口をすぼめた「エ」|「イ」に近い音|鼻に抜く「エ」'**
  String get tipQuizP5Choices;

  /// No description provided for @tipQuizP6Question.
  ///
  /// In ja, this message translates to:
  /// **'「手」の ʉ はどんな音？'**
  String get tipQuizP6Question;

  /// No description provided for @tipQuizP6Choices.
  ///
  /// In ja, this message translates to:
  /// **'口を「イ」の形にして言う「ウ」|唇を丸めた「ウ」|「イ」と「ウ」を続けて言う|鼻に抜く「ウ」'**
  String get tipQuizP6Choices;

  /// No description provided for @tipQuizP7Question.
  ///
  /// In ja, this message translates to:
  /// **'語末の k・t はどう言う？'**
  String get tipQuizP7Question;

  /// No description provided for @tipQuizP7Choices.
  ///
  /// In ja, this message translates to:
  /// **'口の形だけ作って止め、「ク」「ト」とは言わない|「ク」「ト」とはっきり言う|「グ」「ド」と濁らせる|長くのばす'**
  String get tipQuizP7Choices;

  /// No description provided for @tipQuizP8Question.
  ///
  /// In ja, this message translates to:
  /// **'「皿」と「薄い」。2つの語の違いは？'**
  String get tipQuizP8Question;

  /// No description provided for @tipQuizP8Meanings.
  ///
  /// In ja, this message translates to:
  /// **'皿|薄い'**
  String get tipQuizP8Meanings;

  /// No description provided for @tipQuizP8Choices.
  ///
  /// In ja, this message translates to:
  /// **'語末の n と ng|声調の高さ|母音の長さ|息を強く出すかどうか'**
  String get tipQuizP8Choices;

  /// No description provided for @tipQuizP9Question.
  ///
  /// In ja, this message translates to:
  /// **'「お金」の頭の ng はどう言う？'**
  String get tipQuizP9Question;

  /// No description provided for @tipQuizP9Choices.
  ///
  /// In ja, this message translates to:
  /// **'口を開けたまま鼻へ抜く。「ン」を前に付けない|「ン」と言ってから「ガ」|「グ」と言う|発音しない'**
  String get tipQuizP9Choices;

  /// No description provided for @tipQuizP11Question.
  ///
  /// In ja, this message translates to:
  /// **'丁寧の語尾 ครับ は、会話でどう聞こえやすい？'**
  String get tipQuizP11Question;

  /// No description provided for @tipQuizP11Choices.
  ///
  /// In ja, this message translates to:
  /// **'kháp（r が落ちる）|khrâp（声調が下がる）|khráap（のびる）|kráp（息が消える）'**
  String get tipQuizP11Choices;

  /// No description provided for @tipQuizT1Question.
  ///
  /// In ja, this message translates to:
  /// **'タイ語の声調はいくつ？'**
  String get tipQuizT1Question;

  /// No description provided for @tipQuizT1Choices.
  ///
  /// In ja, this message translates to:
  /// **'5つ|4つ|6つ|9つ'**
  String get tipQuizT1Choices;

  /// No description provided for @tipQuizT5Question.
  ///
  /// In ja, this message translates to:
  /// **'声調を決めるのは？'**
  String get tipQuizT5Question;

  /// No description provided for @tipQuizT5Choices.
  ///
  /// In ja, this message translates to:
  /// **'子音クラス×声調記号×音節タイプ|声調記号だけ|母音だけ|文の中の位置'**
  String get tipQuizT5Choices;

  /// No description provided for @tipQuizT6Question.
  ///
  /// In ja, this message translates to:
  /// **'声調記号が付いていない音節は？'**
  String get tipQuizT6Question;

  /// No description provided for @tipQuizT6Choices.
  ///
  /// In ja, this message translates to:
  /// **'声調がある（組み合わせで決まる）|声調がない|必ず平声|必ず低声'**
  String get tipQuizT6Choices;

  /// No description provided for @tipQuizT7Question.
  ///
  /// In ja, this message translates to:
  /// **'「犬」の ห は？'**
  String get tipQuizT7Question;

  /// No description provided for @tipQuizT7Choices.
  ///
  /// In ja, this message translates to:
  /// **'発音せず、高子音の声調規則に従わせる|h と発音する|母音を長くする|語末の音になる'**
  String get tipQuizT7Choices;

  /// No description provided for @tipQuizS1Question.
  ///
  /// In ja, this message translates to:
  /// **'タイ語の文の書き方は？'**
  String get tipQuizS1Question;

  /// No description provided for @tipQuizS1Choices.
  ///
  /// In ja, this message translates to:
  /// **'左から右。単語ごとにはスペースを空けない|右から左|単語ごとにスペースを空ける|上から下'**
  String get tipQuizS1Choices;

  /// No description provided for @tipQuizS2Question.
  ///
  /// In ja, this message translates to:
  /// **'母音記号が付く位置は？'**
  String get tipQuizS2Question;

  /// No description provided for @tipQuizS2Choices.
  ///
  /// In ja, this message translates to:
  /// **'子音の前・後ろ・上・下・囲む|子音の後ろだけ|子音の上だけ|子音の前だけ'**
  String get tipQuizS2Choices;

  /// No description provided for @tipQuizS3Question.
  ///
  /// In ja, this message translates to:
  /// **'「子ども」の เ は ด の前に書く。読む順は？'**
  String get tipQuizS3Question;

  /// No description provided for @tipQuizS3Choices.
  ///
  /// In ja, this message translates to:
  /// **'d を読んでから e|e を読んでから d'**
  String get tipQuizS3Choices;

  /// No description provided for @tipQuizS4Question.
  ///
  /// In ja, this message translates to:
  /// **'อา の อ の役割は？'**
  String get tipQuizS4Question;

  /// No description provided for @tipQuizS4Choices.
  ///
  /// In ja, this message translates to:
  /// **'音を持たない、母音記号の台|「オ」と読む|語末の n|声調記号'**
  String get tipQuizS4Choices;

  /// No description provided for @tipQuizS5Question.
  ///
  /// In ja, this message translates to:
  /// **'ะ が付いた母音は？'**
  String get tipQuizS5Question;

  /// No description provided for @tipQuizS5Choices.
  ///
  /// In ja, this message translates to:
  /// **'短い母音|長い母音|高い声調|読まない'**
  String get tipQuizS5Choices;

  /// No description provided for @tipQuizS6Question.
  ///
  /// In ja, this message translates to:
  /// **'語末の ด はどの音？'**
  String get tipQuizS6Question;

  /// No description provided for @tipQuizS6Choices.
  ///
  /// In ja, this message translates to:
  /// **'t|d|n|読まない'**
  String get tipQuizS6Choices;

  /// No description provided for @tipQuizS7Question.
  ///
  /// In ja, this message translates to:
  /// **'声調記号はいくつ？'**
  String get tipQuizS7Question;

  /// No description provided for @tipQuizS7Choices.
  ///
  /// In ja, this message translates to:
  /// **'4つ|2つ|3つ|5つ'**
  String get tipQuizS7Choices;

  /// No description provided for @whatsNewTitle.
  ///
  /// In ja, this message translates to:
  /// **'アップデートのお知らせ'**
  String get whatsNewTitle;

  /// No description provided for @whatsNewVersion.
  ///
  /// In ja, this message translates to:
  /// **'バージョン {version}'**
  String whatsNewVersion(String version);

  /// No description provided for @whatsNewKindFeature.
  ///
  /// In ja, this message translates to:
  /// **'新機能'**
  String get whatsNewKindFeature;

  /// No description provided for @whatsNewKindImprovement.
  ///
  /// In ja, this message translates to:
  /// **'改善'**
  String get whatsNewKindImprovement;

  /// No description provided for @whatsNewKindBugFix.
  ///
  /// In ja, this message translates to:
  /// **'不具合修正'**
  String get whatsNewKindBugFix;

  /// No description provided for @whatsNewOk.
  ///
  /// In ja, this message translates to:
  /// **'OK'**
  String get whatsNewOk;

  /// No description provided for @whatsNew1450StreakTitle.
  ///
  /// In ja, this message translates to:
  /// **'継続記録がつながりやすくなりました'**
  String get whatsNew1450StreakTitle;

  /// No description provided for @whatsNew1450StreakBody.
  ///
  /// In ja, this message translates to:
  /// **'1日休んでも、翌日の昼の12時までに1問解けば継続記録が途切れません（7日に1回まで）。'**
  String get whatsNew1450StreakBody;
}

class _L10nDelegate extends LocalizationsDelegate<L10n> {
  const _L10nDelegate();

  @override
  Future<L10n> load(Locale locale) {
    return SynchronousFuture<L10n>(lookupL10n(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ja', 'ko'].contains(locale.languageCode);

  @override
  bool shouldReload(_L10nDelegate old) => false;
}

L10n lookupL10n(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return L10nEn();
    case 'ja':
      return L10nJa();
    case 'ko':
      return L10nKo();
  }

  throw FlutterError(
      'L10n.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
