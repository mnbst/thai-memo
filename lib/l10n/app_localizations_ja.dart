// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class L10nJa extends L10n {
  L10nJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => 'まいにちタイ語';

  @override
  String get settingsDisplay => '表示';

  @override
  String get settingsFont => 'フォント';

  @override
  String get settingsFontPickerTitle => 'フォントを選択';

  @override
  String get settingsLanguage => '言語';

  @override
  String get settingsLanguagePickerTitle => '言語を選択';

  @override
  String get settingsLanguageSubtitle => '訳と解説の言語が変わります';

  @override
  String get settingsLanguageNote => '訳と解説の言語が変わります。すでに作った例文の訳は作成時の言語のまま残ります。';

  @override
  String get navLearn => '学習';

  @override
  String get navHistory => '復習';

  @override
  String get navSettings => '設定';

  @override
  String get learnOpenDetail => '詳細';

  @override
  String get learnSentenceTitle => '例文';

  @override
  String get learnQuizTitle => '確認クイズ';

  @override
  String get learnSummaryQuizTitle => 'まとめクイズ';

  @override
  String get learnNextSentence => '次の例文へ';

  @override
  String get learnNextSet => '次のセットへ';

  @override
  String get feedExplain => '解説';

  @override
  String get feedSave => '保存';

  @override
  String get feedSpeak => '発音';

  @override
  String get feedListen => '聞く';

  @override
  String get feedCheck => '確認';

  @override
  String get feedCheckAgain => 'もう一度';

  @override
  String get feedCheckLabel => '確認クイズを解く';

  @override
  String get feedCheckAgainLabel => '確認クイズをもう一度解く';

  @override
  String get feedSwipeNext => '上にスワイプで次の例文';

  @override
  String get feedSwipeSummary => '上にスワイプでまとめクイズ';

  @override
  String get feedSwipeNextSet => '上にスワイプで次のセット';

  @override
  String get feedLast => 'これで最後です';

  @override
  String get feedStepExplain => '「解説」で単語の意味を見る';

  @override
  String get feedStepCheck => '「確認」で1問だけ解く';

  @override
  String get feedReturnLearning => '学習に戻る';

  @override
  String get feedReturnQuiz => 'まとめクイズに戻る';

  @override
  String get feedStart => 'はじめる';

  @override
  String get feedAudioLoading => '音声を読み込み中';

  @override
  String get learnGoToSummaryQuiz => 'まとめクイズへ';

  @override
  String get learnReviewQuizRange => '先に復習する';

  @override
  String learnDailySetRemaining(int count) {
    return 'あと$count本でまとめクイズ';
  }

  @override
  String get learnDailySetLast => '次はまとめクイズ';

  @override
  String learnDailySetProgress(int position, int total) {
    return '$position / $total';
  }

  @override
  String get commonOk => 'OK';

  @override
  String get commonRetry => '再試行';

  @override
  String get sentencePreparing => '例文を準備中...';

  @override
  String todaysWords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '学習単語',
    );
    return '$_temp0';
  }

  @override
  String get playPronunciation => '発音を再生';

  @override
  String get sentenceListenModel => 'お手本を聞く';

  @override
  String get sentencePractice => '発音練習';

  @override
  String get sentenceUsingWord => 'この単語を使った例文';

  @override
  String get badgePremiumSentence => 'Premium例文';

  @override
  String get badgeFreeSentence => 'Free例文';

  @override
  String get sampleSentenceNotice => 'サンプル例文（保存されません）';

  @override
  String get sampleReload => '今日の例文を読み込む';

  @override
  String get sampleGreetingTranslation => 'こんにちは（男性の場合）';

  @override
  String get sampleGreetingWord1Meaning => 'こんにちは、さようなら';

  @override
  String get sampleGreetingWord1Role => '挨拶語';

  @override
  String get sampleGreetingWord2Meaning => '〜です（男性の丁寧な語尾）';

  @override
  String get sampleGreetingWord2Role => '語尾詞';

  @override
  String get sampleGreetingTopic => '日常的な挨拶';

  @override
  String get sampleGreetingStyle => '口語体';

  @override
  String get sampleGreetingEmotion => '丁寧、フォーマル';

  @override
  String get sampleGreetingUsage => '朝昼晩いつでも使える基本的な挨拶。女性の場合は「ค่ะ」を使います。';

  @override
  String get quizTodayTitle => 'クイズ';

  @override
  String get quizGenerating => 'クイズを生成中...';

  @override
  String get quizOpenSentenceFirst => 'まず例文を開きましょう';

  @override
  String get quizFromLearningSentence => 'クイズは学習中の例文から出題されます';

  @override
  String get quizBackToSentence => '例文に戻る';

  @override
  String get quizCorrect => '正解！';

  @override
  String get quizIncorrect => '不正解';

  @override
  String quizCorrectAnswer(String answer) {
    return '正解: $answer';
  }

  @override
  String get quizPrompt => '下線部に入るタイ語を選んでください';

  @override
  String get quizMeaningPrompt => 'この単語の意味を選んでください';

  @override
  String get quizSpellingPrompt => 'この読みの綴りを選んでください';

  @override
  String get quizWordOrderPrompt => '正しい順に並べてください';

  @override
  String get quizWordOrderCheck => '答え合わせ';

  @override
  String quizWordOrderYourAnswer(String order) {
    return 'あなたの並び: $order';
  }

  @override
  String get quizWordExplanation => '単語の解説';

  @override
  String quizProgress(int index, int total) {
    return '問題 $index / $total';
  }

  @override
  String get quizSentenceReviewed => '例文を復習済み';

  @override
  String get quizReviewSentence => '例文を復習する';

  @override
  String get quizOpenSentenceDetail => '解説を見る';

  @override
  String get quizHint => 'ヒント';

  @override
  String get quizHintPronunciation => 'ヒント1: 発音を見る';

  @override
  String get quizHintTranslation => 'ヒント2: 日本語訳を見る';

  @override
  String get quizHintShown => 'ヒントは表示済み';

  @override
  String get quizCheckSentence => '例文を確認';

  @override
  String get quizPlaySentence => '例文を再生';

  @override
  String get quizPlayWord => '単語を再生';

  @override
  String get quizWhyCorrect => '正解理由';

  @override
  String get quizSpellingBreakdown => '綴りの分解';

  @override
  String quizToneRuleFor(String consonantClass) {
    return '$consonantClassの声調規則';
  }

  @override
  String get quizPartOnset => '頭子音';

  @override
  String get quizPartVowel => '母音';

  @override
  String get quizPartCoda => '末子音';

  @override
  String get quizPartVowelCoda => '母音＋末子音';

  @override
  String get quizPartToneLabel => '声調';

  @override
  String get quizPartKaran => 'ガーラン';

  @override
  String get quizPartSilent => '黙字';

  @override
  String get quizPartSilentValue => '読まない';

  @override
  String get quizPartNone => 'なし';

  @override
  String get quizWhyIncorrect => '不正解理由';

  @override
  String get quizSeeResults => '結果を見る';

  @override
  String get quizNextQuestion => '次の問題へ';

  @override
  String get commonTryAgain => 'もう一度試す';

  @override
  String get vocabScore => '語彙スコア';

  @override
  String get vocabScoreCalculating => '語彙スコアを計算中...';

  @override
  String get vocabScoreUp => '語彙スコアアップ！';

  @override
  String get vocabScoreCapped => '語彙スコアが上限に達しました';

  @override
  String get vocabScorePremiumPitch => 'Premiumで続きの成長を記録しよう';

  @override
  String vocabWordsRange(int min, int max) {
    return '$min〜$max語';
  }

  @override
  String vocabWordsOver(int min) {
    return '$min語〜';
  }

  @override
  String get vocabCapSheetTitle => '無料プランの上限に到達！';

  @override
  String get vocabCapSheetBody => 'プレミアムなら、この先も伸ばせます。';

  @override
  String get vocabCapSheetHere => 'いまここ';

  @override
  String get vocabCapSheetPremium => 'プレミアム';

  @override
  String get vocabCapSheetFeatureCap => '100語を超えて語彙スコアが伸びる';

  @override
  String get vocabCapSheetFeatureTopic => '例文のテーマを自分で選べる';

  @override
  String get vocabCapSheetFeatureUnlimited => '例文は無制限、発音採点も何度でも';

  @override
  String get vocabCapSheetCta => 'プレミアムで続ける';

  @override
  String get vocabCapSheetLater => 'あとで';

  @override
  String vocabCapTestedTitle(int count) {
    return '語彙テストでは$count語でした';
  }

  @override
  String vocabCapTestedBody(int count, int limit) {
    return '無料プランの語彙スコアは$limit語が上限です。プレミアムなら$count語から、レベルに合った単語で続けられます。';
  }

  @override
  String get vocabCapTestedNow => '無料プランの上限';

  @override
  String get vocabCapTestedResult => 'テストの結果';

  @override
  String vocabCapTestedFeatureGrow(int count) {
    return '語彙スコアが$count語から伸びる';
  }

  @override
  String get vocabCapTestedFeatureLevel => 'あなたのレベルの単語で例文が作られる';

  @override
  String vocabCapTestedCta(int count) {
    return 'プレミアムで$count語から続ける';
  }

  @override
  String vocabWords(int count) {
    return '$count語';
  }

  @override
  String vocabWordsDelta(String delta) {
    return '$delta語';
  }

  @override
  String get historyTitle => '復習';

  @override
  String get historyFavoritesOnly => 'お気に入りのみ表示';

  @override
  String get historyFilterAll => 'すべて';

  @override
  String get historyFilterFavorites => 'お気に入り';

  @override
  String historyDateWithYear(int year, int month, int day) {
    return '$year年$month月$day日';
  }

  @override
  String historyDate(int month, int day) {
    return '$month月$day日';
  }

  @override
  String get historySearchHint => 'タイ語または日本語で検索';

  @override
  String get historyEmptyFavorites => 'お気に入りの例文がありません';

  @override
  String get historyEmptySearch => '検索結果が見つかりませんでした';

  @override
  String get historyEmpty => 'まだ例文がありません';

  @override
  String get historyEmptyFavoritesHint => '例文のハートアイコンをタップしてお気に入りに追加できます';

  @override
  String get historyEmptySearchHint => '別のキーワードで検索してみてください';

  @override
  String get historyEmptyHint => '新しい例文を生成してみましょう';

  @override
  String get historyDeleteFailed => '削除に失敗しました';

  @override
  String get historyDeleteConfirmTitle => '削除の確認';

  @override
  String get historyDeleteConfirm => 'この例文を削除しますか？';

  @override
  String get historyDeletedOne => '例文を削除しました';

  @override
  String get historySelectToDelete => '選択して削除';

  @override
  String historySelectedCount(int count) {
    return '$count件選択';
  }

  @override
  String get historySelectAll => 'すべて選択';

  @override
  String get historyDeselectAll => '選択を解除';

  @override
  String historyDeleteSelected(int count) {
    return '$count件を削除';
  }

  @override
  String historyDeleteSelectedConfirm(int count) {
    return '選んだ$count件の例文を削除しますか？この操作は取り消せません。';
  }

  @override
  String historyDeletedCount(int count) {
    return '$count件の例文を削除しました';
  }

  @override
  String historyWordCount(int count) {
    return '$count 単語';
  }

  @override
  String get commonError => 'エラーが発生しました';

  @override
  String get commonCancel => 'キャンセル';

  @override
  String get commonDelete => '削除';

  @override
  String get commonUnknown => '不明';

  @override
  String get detailTitle => '例文の詳細';

  @override
  String get detailShare => '共有';

  @override
  String detailWordBreakdown(int count) {
    return '単語の分解 ($count)';
  }

  @override
  String get detailQuizTarget => '→ クイズで出題';

  @override
  String get detailTapForTone => 'タップして声調を確認';

  @override
  String get detailUsageSection => '使い方';

  @override
  String get detailWordsSection => '単語';

  @override
  String get detailFavoriteAdd => 'お気に入りに追加';

  @override
  String get detailFavoriteRemove => 'お気に入りから外す';

  @override
  String get detailContextSection => '文脈・使い方';

  @override
  String get detailContextTopic => '場面';

  @override
  String get detailContextStyle => '文体';

  @override
  String get detailContextEmotion => '感情・トーン';

  @override
  String get detailContextUsage => '使用シーン';

  @override
  String get detailContextCulture => '文化的背景';

  @override
  String detailCreatedAt(String date) {
    return '作成日: $date';
  }

  @override
  String get detailCopied => 'クリップボードにコピーしました';

  @override
  String get settingsTitle => '設定';

  @override
  String get settingsAccount => 'アカウント';

  @override
  String get settingsUser => 'ユーザー';

  @override
  String get settingsGuest => 'ゲスト';

  @override
  String get settingsRankingName => 'ランキングでの表示名';

  @override
  String get settingsNotSignedIn => 'サインインしていません';

  @override
  String get settingsPlan => 'プラン';

  @override
  String get settingsPlanTrial => '無料体験中';

  @override
  String get settingsPlanTrialNoCharge => '自動課金なし';

  @override
  String get settingsManageSubscription => 'サブスクリプションを管理';

  @override
  String get settingsDeleteAccount => 'アカウントを削除';

  @override
  String get settingsSignOut => 'サインアウト';

  @override
  String get settingsSignInToSave => 'サインインして進捗を保存';

  @override
  String get settingsSignOutConfirm => 'サインアウトしますか？';

  @override
  String get settingsDeleteAccountTitle => 'アカウント削除';

  @override
  String get settingsDeleteAccountConfirm =>
      'アカウントを削除すると、サーバーおよび端末のすべての学習データが完全に削除されます。この操作は元に戻せません。';

  @override
  String get settingsAccountDeleted => 'アカウントとすべてのデータを削除しました';

  @override
  String get settingsFontSample => '例文';

  @override
  String get settingsLearningStatus => '学習状況';

  @override
  String get settingsGuideSection => 'ガイド';

  @override
  String get settingsLearningSection => '学習設定';

  @override
  String get settingsToneGuide => '声調ガイド';

  @override
  String get settingsToneGuideSubtitle => 'タイ語の声調ルールを学ぶ';

  @override
  String get settingsPronGuide => '発音ガイド';

  @override
  String get settingsPronGuideSubtitle => '読みの記号と、区別しにくい音を学ぶ';

  @override
  String get settingsThaiScriptGuide => 'タイ文字ガイド';

  @override
  String get settingsThaiScriptGuideSubtitle => 'よく使う文字と、綴りの読み方を学ぶ';

  @override
  String get settingsResetLearningData => '学習データをリセット';

  @override
  String get settingsResetLearningDataSubtitle => '端末の例文・クイズ履歴を削除';

  @override
  String get settingsResetTitle => '学習データのリセット';

  @override
  String get settingsResetConfirm =>
      '端末に保存されている例文・クイズ履歴・学習進捗がすべて削除されます。アカウントは維持されます。';

  @override
  String get settingsResetDone => '学習データをリセットしました';

  @override
  String get settingsResetFailed => 'リセットに失敗しました';

  @override
  String get commonReset => 'リセット';

  @override
  String get settingsDailyNotification => '毎日の例文通知';

  @override
  String get settingsDailyNotificationSubtitle => '例文をお知らせします';

  @override
  String get settingsAllowNotificationInOsSettings => '端末の設定で通知を許可してください';

  @override
  String get settingsNotificationTime => '通知する時刻';

  @override
  String get notifyScheduleOff => 'オフ';

  @override
  String notifySchedulePremiumUpsell(int count) {
    return 'プレミアムでは、例文通知を1日$count回まで設定できます';
  }

  @override
  String get notifyScheduleReplaceNote =>
      '通知ごとに新しい例文セットが届きます。次の通知までに1本も読まなかった例文セットは、新しいものに入れ替わります。';

  @override
  String get notifyScheduleChangeTime => '時刻を変更';

  @override
  String get notifyScheduleTimeTaken => 'その時刻はもう設定されています';

  @override
  String get notifyScheduleSave => '保存';

  @override
  String get settingsTopic => 'テーマ';

  @override
  String get settingsTopicRandom => 'おまかせ';

  @override
  String settingsNextLevelIn(int count) {
    return '次のレベルまで あと$count語';
  }

  @override
  String settingsFreeVocabLimit(int limit) {
    return 'Freeプランは$limit語が上限です';
  }

  @override
  String get settingsCouldNotOpenUrl => 'URLを開けませんでした';

  @override
  String get settingsAbout => 'アプリについて';

  @override
  String get settingsTagline => 'タイ語に、たっぷりふれよう';

  @override
  String get settingsPrivacyPolicy => 'プライバシーポリシー';

  @override
  String get settingsTerms => '利用規約';

  @override
  String get settingsContact => 'ご意見・お問い合わせ';

  @override
  String get settingsWriteReview => 'レビューを書く';

  @override
  String get settingsLifetimeMigration => '買い切りプランへ移行';

  @override
  String get settingsLifetimeMigrationSubtitle => '追加のお支払いはありません';

  @override
  String get lifetimeMigrationTitle => '買い切りプランを新設しました';

  @override
  String get lifetimeMigrationBody =>
      'いつもご利用ありがとうございます。継続してくださっている方へ、いまなら無料で買い切りプランへ移行いただけます。';

  @override
  String get lifetimeMigrationNoCharge => '追加のお支払いはありません';

  @override
  String lifetimeMigrationCancelNote(String store) {
    String _temp0 = intl.Intl.selectLogic(
      store,
      {
        'android':
            '移行後、月額の自動更新はお客様ご自身で停止してください（Google Playの定期購入の設定）。停止しないと月額の請求が続きます。',
        'other':
            '移行後、月額の自動更新はお客様ご自身で停止してください（App Storeのアカウント設定）。停止しないと月額の請求が続きます。',
      },
    );
    return '$_temp0';
  }

  @override
  String get lifetimeMigrationProgress => '移行しています…';

  @override
  String get lifetimeMigrationDoneTitle => '買い切りプランに移行しました';

  @override
  String get lifetimeMigrationDoneBody =>
      'これ以降ずっとプレミアムをご利用いただけます。月額の自動更新の停止をお忘れなく。';

  @override
  String get lifetimeMigrationFailedTitle => '移行できませんでした';

  @override
  String get lifetimeMigrationFailedBody =>
      '時間をおいて、もう一度お試しください。プレミアムのご利用はこれまでどおり続きます。';

  @override
  String get lifetimeMigrationConfirm => '買い切りに移行する';

  @override
  String get lifetimeMigrationLater => 'あとで';

  @override
  String get trialEndedTitle => 'プレミアム体験が終了しました';

  @override
  String get trialEndedBody => '今日から無料プランになります。';

  @override
  String get trialEndedKeepPremium => 'プレミアムプランを見る';

  @override
  String get trialEndedKeepFree => 'あとで';

  @override
  String get trialEndedChangeQuotaLabel => '例文';

  @override
  String get trialEndedChangeQuotaPremium => '無制限';

  @override
  String trialEndedChangeQuotaFree(int free) {
    return '1日$freeセット';
  }

  @override
  String get trialEndedChangeVocabLabel => '語彙スコア';

  @override
  String get trialEndedChangePronunciationLabel => '発音採点';

  @override
  String get trialEndedChangePronunciationPremium => '無制限';

  @override
  String trialEndedChangePronunciationFree(int free) {
    return '1日$free回';
  }

  @override
  String get trialEndedChangeVocabPremium => '上限なし';

  @override
  String trialEndedChangeVocabFree(int free) {
    return '$free語まで';
  }

  @override
  String trialStartedTitle(int days) {
    return 'プレミアムを$days日間おためしできます';
  }

  @override
  String get trialStartedBody => 'free版では使えない機能を、この期間だけ開放しました。';

  @override
  String get trialStartedChangeQuotaLabel => '例文';

  @override
  String get trialStartedChangeQuota => '無制限';

  @override
  String get trialStartedChangeTopicLabel => 'テーマ選択';

  @override
  String get trialStartedChangeTopic => '例文のテーマを自分で選べます';

  @override
  String get trialStartedStart => 'わかった';

  @override
  String get topicPickerTitle => 'テーマを選択';

  @override
  String get nextTopicPrefix => '次のテーマ';

  @override
  String get nextTopicChoose => '選ぶ';

  @override
  String get topicName_blDrama => 'タイBLドラマ';

  @override
  String get topicSub_blDrama => '告白、すれ違い、再会、嫉妬、裏切り、仲直り、壁ドン、あだ名呼び';

  @override
  String get topicName_romance => '恋愛・男女関係';

  @override
  String get topicSub_romance => '告白、デート、甘い言葉、遠距離、別れ、仲直り';

  @override
  String get topicName_work => '仕事';

  @override
  String get topicSub_work => '報告・連絡・相談、打ち合わせ、残業申請、同僚雑談';

  @override
  String get topicName_greetings => 'あいさつ';

  @override
  String get topicSub_greetings => '朝・昼・夜、初対面、再会、別れ、電話';

  @override
  String get topicName_food => '食べ物';

  @override
  String get topicSub_food => 'コラボカフェ、注文、感想、屋台、辛さ調整、アレルギー';

  @override
  String get topicName_travel => '旅行';

  @override
  String get topicSub_travel => 'ロケ地めぐり、ホテル、道案内、観光地、空港、ツアー';

  @override
  String get topicName_family => '家族';

  @override
  String get topicSub_family => '家族紹介、子育て、親への感謝、兄弟、家族行事';

  @override
  String get topicName_shopping => '買い物';

  @override
  String get topicSub_shopping => '値段交渉、サイズ・色の確認、返品、ナイトマーケット';

  @override
  String get topicName_transport => '交通';

  @override
  String get topicSub_transport => 'Grab、BTS、バイタク、ソンテウ、渋滞';

  @override
  String get topicName_health => '健康';

  @override
  String get topicSub_health => '症状説明、薬局、マッサージ、健康診断';

  @override
  String get topicName_weather => '天気';

  @override
  String get topicSub_weather => '暑さ、雨季、台風、日焼け対策';

  @override
  String get topicName_hobbies => '趣味';

  @override
  String get topicSub_hobbies => 'ムエタイ、音楽、映画、ゴルフ、SNS、ゲーム';

  @override
  String get topicName_school => '学校';

  @override
  String get topicSub_school => '授業中、宿題、試験、放課後、語学学校';

  @override
  String get topicName_religion => '宗教・信仰';

  @override
  String get topicSub_religion => '推しの誕生日のタンブン、寺院マナー、托鉢、お守り、僧侶への話し方、仏教行事';

  @override
  String get topicName_festivals => '伝統・祭り';

  @override
  String get topicSub_festivals => 'ソンクラーン、ロイクラトン、王室行事、地域の伝統料理';

  @override
  String get topicName_etiquette => '礼儀作法';

  @override
  String get topicSub_etiquette => 'ワイの使い分け、敬語、タブー、食事マナー、贈り物';

  @override
  String get topicName_life => 'タイ暮らし';

  @override
  String get topicSub_life => '買い物、交通、健康、家族、天気、食べ物';

  @override
  String get topicName_thaiTravel => 'タイ旅行';

  @override
  String get topicSub_thaiTravel => '観光、ホテル、交通、買い物、食べ物';

  @override
  String get topicName_oshi => '推し活';

  @override
  String get topicSub_oshi => 'ライブ、チケット、グッズ、握手会、出待ち';

  @override
  String get styleName_news => 'ニュース記事体';

  @override
  String get styleName_spoken => '口語体';

  @override
  String get styleName_polite => '丁寧語';

  @override
  String get styleName_sns => 'SNS・テキストメッセージ';

  @override
  String get styleName_narrative => '物語・文学体';

  @override
  String get vocabLevelIntro => '入門';

  @override
  String get vocabLevelBeginner => '初級';

  @override
  String get vocabLevelUpperBeginner => '初中級';

  @override
  String get vocabLevelIntermediate => '中級';

  @override
  String get vocabLevelAdvanced => '上級';

  @override
  String get vocabSeePremium => 'Premiumを見る';

  @override
  String get commonClose => '閉じる';

  @override
  String get paywallTitle => 'プレミアムプラン';

  @override
  String get paywallSignInRequired => 'サインインが必要です';

  @override
  String get paywallSignInForPurchase => '購入を機種変更後も引き継ぐため、サインインしてください。';

  @override
  String get paywallSignInForRestore => '購入を復元するには、購入時のアカウントでサインインしてください。';

  @override
  String get paywallActive => 'プレミアムプランに加入中です';

  @override
  String get paywallSubscribe => 'プレミアムに登録';

  @override
  String get paywallPlanMonthlyTitle => '月額';

  @override
  String paywallPlanMonthlyPrice(String price) {
    return '$price / 月';
  }

  @override
  String get paywallPlanYearlyTitle => '年額';

  @override
  String paywallPlanYearlyPrice(String price) {
    return '$price / 年';
  }

  @override
  String paywallPlanYearlySave(int percent) {
    return '$percent%お得';
  }

  @override
  String get paywallPlanLifetimeTitle => '買い切り';

  @override
  String get paywallPlanLifetimeNote => '支払いは1回だけ・更新なし';

  @override
  String get paywallPurchaseCta => 'このプランで始める';

  @override
  String get paywallChangeToLifetimeCta => '買い切りへ変更する';

  @override
  String paywallMonthlyToLifetimeNote(String store) {
    String _temp0 = intl.Intl.selectLogic(
      store,
      {
        'android':
            '買い切りの購入後も、現在のサブスクリプションは自動では解約されません。Google Playの定期購入の設定から解約してください。',
        'other':
            '買い切りの購入後も、現在のサブスクリプションは自動では解約されません。App Storeのアカウント設定から解約してください。',
      },
    );
    return '$_temp0';
  }

  @override
  String paywallLegal(String store) {
    String _temp0 = intl.Intl.selectLogic(
      store,
      {
        'android':
            'サブスクリプションは自動更新です。次の更新日の前までにキャンセルしない限り、同じ料金で自動的に更新されます。管理・キャンセルはGoogle Playの定期購入の設定から行えます。',
        'other':
            'サブスクリプションは自動更新です。期間終了24時間前までにキャンセルできます。更新料金は終了24時間以内に請求され、管理・キャンセルはApp Storeのアカウント設定から行えます。',
      },
    );
    return '$_temp0';
  }

  @override
  String paywallLeadScoreUp(int diff) {
    return '語彙スコアが$diff語アップ！';
  }

  @override
  String paywallLeadSetsLeft(int count) {
    return '今日はあと$countセット無料';
  }

  @override
  String get paywallTrialBadge => '初回限定';

  @override
  String paywallTrialHeadline(int days) {
    return 'プレミアムを$days日間無料で体験';
  }

  @override
  String paywallTrialCta(int days) {
    return '$days日間無料で試す';
  }

  @override
  String get paywallCancelAnytime => 'いつでも解約できます';

  @override
  String paywallTrialTermsMonthly(int days, String price) {
    return '$days日間無料、その後月額$priceで自動更新';
  }

  @override
  String paywallTrialTermsYearly(int days, String price) {
    return '$days日間無料、その後年額$priceで自動更新';
  }

  @override
  String get paywallPlanCurrent => 'ご利用中';

  @override
  String get paywallChangeToYearlyCta => '年額プランに変更する';

  @override
  String get paywallChangeToMonthlyCta => '月額プランに変更する';

  @override
  String paywallChangeToYearlyNote(String store) {
    String _temp0 = intl.Intl.selectLogic(
      store,
      {
        'android': 'すぐに年額プランへ切り替わり、年額の料金が請求されます。月額の残り期間ぶんは、年額プランの期間に上乗せされます。',
        'other': 'すぐに年額プランへ切り替わります。月額の残り期間の料金は、Appleが日割りで返金します。',
      },
    );
    return '$_temp0';
  }

  @override
  String paywallChangeToMonthlyNote(String store) {
    String _temp0 = intl.Intl.selectLogic(
      store,
      {
        'android': 'すぐに月額プランへ切り替わります。お支払い済みの年額の期間が終わるまでは請求されず、そのあと月額で更新されます。',
        'other': '今の年額プランの期限が来たら、月額プランへ切り替わります。それまでは年額プランのままご利用いただけます。',
      },
    );
    return '$_temp0';
  }

  @override
  String get paywallCancelSubscriptionNote =>
      '買い切りプランをご購入済みです。サブスクリプションの自動更新が続いているため、解約しないと料金がかかり続けます。';

  @override
  String get paywallManageSubscriptions => 'サブスクリプションを解約する';

  @override
  String get paywallFairUseNote => '※ご利用が非常に多い日は、新しい例文の作成を翌日までお待ちいただくことがあります。';

  @override
  String get paywallRestore => '購入を復元';

  @override
  String paywallPriceYen(String amount) {
    return '¥$amount / 月';
  }

  @override
  String paywallPrice(String currency, String amount) {
    return '$currency $amount / 月';
  }

  @override
  String get interviewIntroTitle => '3つ質問させてください';

  @override
  String get interviewIntroBody => '答えに合わせて、このアプリの学び方をお伝えします。すぐ終わります。';

  @override
  String get interviewHaveAccount => 'アカウントをお持ちの方はこちら';

  @override
  String get interviewNoExistingAccount =>
      'このアカウントでの利用記録が見つかりませんでした。初めての方は「はじめる」から進めてください（サインインはあとから設定でもできます）';

  @override
  String get interviewIntroStart => 'はじめる';

  @override
  String interviewStepLabel(int current, int total) {
    return '$current / $total';
  }

  @override
  String get interviewLevelQuestion => 'タイ語はどのくらい学んでいますか？';

  @override
  String get interviewLevelNone => 'まったく初めて';

  @override
  String get interviewLevelChars => '文字を少し読める';

  @override
  String get interviewLevelWords => '単語や挨拶はわかる';

  @override
  String get interviewLevelConv => '日常会話はできる';

  @override
  String get interviewGoalQuestion => 'タイ語を使いたいのはどんな場面ですか？';

  @override
  String get interviewGoalTravel => '旅行で使いたい';

  @override
  String get interviewGoalWork => '仕事で必要';

  @override
  String get interviewGoalLive => 'タイで暮らす・暮らしたい';

  @override
  String get interviewGoalCulture => 'ドラマ・音楽を楽しみたい';

  @override
  String get interviewStruggleQuestion => 'タイ語で不安なことはありますか？';

  @override
  String get interviewStruggleNone => 'まだわからない';

  @override
  String get interviewStruggleScript => '文字が読めない';

  @override
  String get interviewStruggleTone => '声調が難しい';

  @override
  String get interviewStruggleVocab => '単語が覚えられない';

  @override
  String get philosophyHeading => 'このアプリの考え方';

  @override
  String get philosophy1None => 'まずは例文の**音と意味**から覚えます。タイ文字は少しずつ慣れていきます。';

  @override
  String get philosophy1Chars => '例文は**1単語ずつ分解**して、意味と発音を表示します。';

  @override
  String get philosophy1Words => '例文は**語彙スコア**に合わせて作ります。';

  @override
  String get philosophy1Conv => '例文の難しさは**語彙テストとまとめクイズの結果**で決まります。';

  @override
  String get philosophyGoalTravel =>
      '**旅行の場面**の例文を優先して届けます。プレミアムでは**テーマ選択**で旅行に絞れます。';

  @override
  String get philosophyGoalWork =>
      '**仕事の場面**の例文を優先して届けます。プレミアムでは**テーマ選択**で仕事に絞れます。';

  @override
  String get philosophyGoalLive =>
      '**暮らしの場面**の例文を優先して届けます。プレミアムでは**テーマ選択**で暮らしに絞れます。';

  @override
  String get philosophyGoalCulture =>
      '**ドラマや文化の場面**の例文を優先して届けます。プレミアムでは**テーマ選択**で好きなテーマに絞れます。';

  @override
  String get philosophyKeyWord => '例文には毎回**学習単語が1つ**入っています。';

  @override
  String get philosophy2None => 'タイ文字が読めなくても大丈夫です。発音に迷ったら、設定の**発音ガイド**を見てください。';

  @override
  String get philosophy2Script => '設定の**タイ文字ガイド**で、よく使う文字と綴りの読み方を学べます。';

  @override
  String get philosophy2Tone =>
      '**発音練習**で録音すると、どの単語の声調がズレているかがわかります。声調のきまりは設定の**声調ガイド**にあります。';

  @override
  String get philosophy2Vocab => '**まとめクイズ**で単語ごとの覚え具合を測り、苦手な単語も復習します。';

  @override
  String get philosophyFirstSet => '最初は**例文1つ**だけ。読んでクイズに答えたら1セット終わりです。';

  @override
  String get philosophyStart => '使い方を見る';

  @override
  String get notifCoachNow => '今';

  @override
  String get notifCoachSampleBody => '→ コーヒーをありがとうございます';

  @override
  String get notifCoachEvery => '毎日';

  @override
  String notifCoachEnableAt(String time) {
    return '毎日 $time に届けて';
  }

  @override
  String get notifCoachChangeLater => '時間はあとから設定で変えられます。';

  @override
  String get notifCoachLater => '今はしない';

  @override
  String get notifCoachEnabled => '毎日、決まった時間に例文をお届けします。時刻は設定で変更できます。';

  @override
  String get notifCoachStillQuiet => '通知はこれまでどおり、通知センターに静かに届きます。';

  @override
  String get commonGotIt => 'わかった';

  @override
  String get premiumHint1Title => '発音も、語彙も、好きなだけ';

  @override
  String get premiumHint1Body => '例文・発音採点・語彙スコアは上限なし。テーマも選べます';

  @override
  String get signInReminderTitle => '学習の進捗を保護';

  @override
  String get signInReminderMessage =>
      'サインインすると進捗が保存され、機種変更後も学習を続けられます。サインインしない場合、3日間ご利用がないと学習の進捗は削除されます。';

  @override
  String get signInReminderBanner =>
      '学習データを保護しましょう\nサインインしないと、3日間ご利用がない場合に学習の進捗が削除されます。';

  @override
  String get commonLater => 'あとで';

  @override
  String get signIn => 'サインイン';

  @override
  String get signInSheetMessage => '進捗を保存し、機種変更後も学習を続けられます。';

  @override
  String get signInWithApple => 'Appleでサインイン';

  @override
  String get signInWithGoogle => 'Googleでサインイン';

  @override
  String get quizOfferToQuiz => '確認クイズへ';

  @override
  String get quizOfferOneQuestion => '確認クイズを解く';

  @override
  String get quizOfferTryOne => '確認する';

  @override
  String get audioRepeat => 'リピート';

  @override
  String get audioOnce => '1回だけ';

  @override
  String get audioSpeed => '再生速度';

  @override
  String get audioPause => '一時停止';

  @override
  String get audioPlay => '再生';

  @override
  String audioModeHint(String mode) {
    return '現在は$mode。長押しで再生モードを変更';
  }

  @override
  String get audioModeRepeat => 'リピート再生';

  @override
  String get audioModeOnce => '1回だけ再生';

  @override
  String get audioPosition => '再生位置';

  @override
  String get pronunciationTitle => '発音してみる';

  @override
  String get pronunciationHoldToSpeak => '押したまま話す';

  @override
  String get pronunciationRecording => '録音中… 指を離すと判定';

  @override
  String get pronunciationAnalyzing => '判定中…';

  @override
  String get pronunciationRetry => 'もう一度';

  @override
  String pronunciationCapTitle(int count) {
    return '今日の発音採点は$count回まで';
  }

  @override
  String pronunciationCapBody(int count) {
    return '明日また$count回できます。\nプレミアムなら回数は無制限です。';
  }

  @override
  String get pronunciationCapCta => 'プレミアムで続ける';

  @override
  String pronunciationRemainingToday(int count) {
    return '今日の採点 あと$count回';
  }

  @override
  String get pronunciationReference => 'お手本';

  @override
  String get pronunciationYours => 'あなた';

  @override
  String pronunciationScore(int score) {
    return '$score点';
  }

  @override
  String get pronunciationVerdictCorrect => '合っています';

  @override
  String get pronunciationVerdictClose => '惜しい';

  @override
  String get pronunciationVerdictWrong => 'ずれています';

  @override
  String get pronunciationVerdictUnscored => '判定できず';

  @override
  String get pronunciationTooQuiet => '声が拾えませんでした。静かな場所でもう一度お試しください';

  @override
  String get pronunciationNoSpeakerRange => '声の高さが読み取れませんでした。もう一度お試しください';

  @override
  String get pronunciationNoSyllables => 'この例文は発音練習に対応していません';

  @override
  String get pronunciationMonotone => '声の高さがほとんど動いていません。お手本を聞いて、上げ下げを付けてもう一度';

  @override
  String get pronunciationCaptureFailed => 'マイクから音声を取得できませんでした。もう一度お試しください';

  @override
  String get pronunciationPermissionTitle => 'マイクの使用を許可してください';

  @override
  String get pronunciationPermissionBody =>
      '発音を判定するためにマイクを使います。録音した音声は端末の中で処理され、まいにちタイ語のサーバーには送信されません。';

  @override
  String get pronunciationPermissionOpenSettings => '設定を開く';

  @override
  String get ttsThaiVoiceMissing =>
      '読み上げにタイ語の音声が入っていません。音声データをダウンロードすると、お手本を聞けるようになります。';

  @override
  String get ttsThaiVoiceInstall => 'ダウンロード';

  @override
  String get pronunciationSpeechMissing => '発音が通じませんでした';

  @override
  String get pronunciationServerOffer => 'ダウンロードが終わらないときは';

  @override
  String get pronunciationServerUse => 'Apple のサーバーで判定する';

  @override
  String get pronunciationServerConsentTitle => 'Apple のサーバーで判定しますか？';

  @override
  String get pronunciationServerConsentSend =>
      '録音した声を Apple の音声認識に送り、子音・母音を判定します';

  @override
  String get pronunciationServerConsentNotOurs => 'まいにちタイ語のサーバーには送りません。保存もしません';

  @override
  String get pronunciationServerConsentOnline => 'インターネットにつながっているときだけ使えます';

  @override
  String get pronunciationServerConsentRevoke =>
      '「設定」からいつでもやめられます。端末にタイ語のデータが入れば、自動で端末内の判定に戻ります';

  @override
  String get pronunciationServerConsentLater => '今はしない';

  @override
  String get pronunciationServerEnabled => '次の録音から Apple のサーバーで判定します';

  @override
  String get pronunciationServerBadge => 'Apple のサーバーで判定しました';

  @override
  String get pronunciationServerFailed =>
      'Apple のサーバーで判定できなかったため、発音（子音・母音）は判定していません。声調だけを見ています。電波のよいところでもう一度録音してください';

  @override
  String get settingsServerRecognition => 'Apple のサーバーで発音を判定';

  @override
  String get settingsServerRecognitionSubtitle =>
      '端末にタイ語の音声入力データがないときだけ、録音した声を Apple に送って子音・母音を判定します。まいにちタイ語のサーバーには送りません';

  @override
  String get pronunciationSpeechUnavailable =>
      'いまは発音（子音・母音）を判定できません。声調だけを見ています';

  @override
  String get pronunciationSpeechNoAsset =>
      'この端末にタイ語の音声入力が入っていないため、発音（子音・母音）は判定できません。声調だけを見ています';

  @override
  String pronunciationSpeechNoAssetHow(String store) {
    String _temp0 = intl.Intl.selectLogic(
      store,
      {
        'android': '下のボタンからタイ語の音声認識をダウンロードすると使えるようになります。',
        'other':
            '「設定」→「一般」→「キーボード」でタイ語のキーボードを追加し、同じ画面の一番下にある「音声入力」をオンにすると使えるようになります。オンにしたら Wi‑Fi につないで数分待ってから、もう一度録音してください。',
      },
    );
    return '$_temp0';
  }

  @override
  String get pronunciationSpeechAuthDenied =>
      '音声認識が許可されていないため、発音（子音・母音）は判定できません。声調だけを見ています';

  @override
  String get pronunciationSpeechAuthDeniedHow =>
      '「設定」アプリの「まいにちタイ語」で「音声認識」をオンにすると使えるようになります。';

  @override
  String get pronunciationSpeechDownload => 'タイ語の音声認識をダウンロード';

  @override
  String get pronunciationSpeechDownloadStarted =>
      'ダウンロードを始めました。終わったら、もう一度録音してください';

  @override
  String get pronunciationSpeechDownloadFailed =>
      'ダウンロードできませんでした。時間をおいて、もう一度お試しください';

  @override
  String get pronunciationSpeechThaiUnsupported =>
      'この端末ではタイ語の発音（子音・母音）を判定できません。声調だけを見ています';

  @override
  String get pronunciationSpeechDownloadPending =>
      'タイ語の音声認識をダウンロードしています。終わったら、もう一度録音してください';

  @override
  String get pronunciationSpeechReady => 'タイ語の音声認識が入りました。もう一度録音してください';

  @override
  String get pronunciationSpeechDownloadDone => 'ダウンロードが終わりました。もう一度録音してください';

  @override
  String get pronunciationSpeechDownloadScheduled =>
      'ダウンロードを予約しました。終わったら、もう一度録音してください';

  @override
  String get pronunciationSpeechAndroid =>
      'Android 13 より前のバージョンでは発音（子音・母音）を判定できません。声調だけを見ています';

  @override
  String get pronunciationCoachShapeMid => '高さを変えずに平らに伸ばす';

  @override
  String get pronunciationCoachShapeLow => '低いところで下げ気味のまま保つ';

  @override
  String get pronunciationCoachShapeFalling => '高いところから始めて最後まで下げ切る';

  @override
  String get pronunciationCoachShapeHigh => '真ん中より高いところから、さらに上げていく';

  @override
  String get pronunciationCoachShapeRising => '一度低く下げてから上げる';

  @override
  String get pronunciationCoachStepRising => '低いところから出して上げる';

  @override
  String get pronunciationCoachStepUp => '直前の音節より高く出す';

  @override
  String get pronunciationCoachStepSame => '直前の音節と同じくらいの高さで出す';

  @override
  String get pronunciationCoachStepDown => '直前の音節より低く出す';

  @override
  String pronunciationCoachNotRecognized(String word) {
    return '「$word」が聞き取れませんでした。もう少しはっきり言ってみる';
  }

  @override
  String pronunciationSegmentUnaspirated(
      String word, String label, String aspirated) {
    return '「$word」の $label は息を出さずに出す。息が漏れると $aspirated に聞こえる';
  }

  @override
  String pronunciationSegmentFinalP(String word) {
    return '「$word」の終わりは唇を閉じたまま止める。「プ」と母音を足さない';
  }

  @override
  String pronunciationSegmentFinalT(String word) {
    return '「$word」の終わりは舌先を離さず止める。「ト」と母音を足さない';
  }

  @override
  String pronunciationSegmentFinalK(String word) {
    return '「$word」の終わりは喉の奥で止める。「ク」と母音を足さない';
  }

  @override
  String pronunciationSegmentNgInitial(String word) {
    return '「$word」の頭の ง は、口を開けたまま鼻へ抜く。「ン」を前に付けない';
  }

  @override
  String pronunciationSegmentFinalNg(String word) {
    return '「$word」の終わりは口を開けたまま鼻へ抜く（-ng）。口を閉じると別の語になる';
  }

  @override
  String pronunciationSegmentFinalN(String word) {
    return '「$word」の終わりは舌先を歯の裏に付ける（-n）。鼻に抜くと -ng になる';
  }

  @override
  String pronunciationSegmentFinalM(String word) {
    return '「$word」の終わりは唇を閉じる（-m）';
  }

  @override
  String pronunciationSegmentVowelAe(String word) {
    return '「$word」の母音は「エ」より口を横に大きく開く（ɛ）';
  }

  @override
  String pronunciationSegmentVowelOe(String word) {
    return '「$word」の母音は口をあまり動かさず、こもった音で出す（ə）';
  }

  @override
  String pronunciationSegmentVowelAw(String word) {
    return '「$word」の母音は「オ」より口を丸く大きく開く（ɔ）';
  }

  @override
  String pronunciationSegmentVowelUe(String word) {
    return '「$word」の母音は口を「イ」の形にして「ウ」と出す（ʉ）';
  }

  @override
  String get pronunciationTierPass => '合格';

  @override
  String get pronunciationTierNative => 'タイ人レベル';

  @override
  String pronunciationToPass(int points) {
    return 'あと$points点で合格';
  }

  @override
  String get pronunciationListenModelWord => 'お手本を聞く';

  @override
  String get errQuizGenerationFailed => 'クイズの生成に失敗しました。もう一度お試しください。';

  @override
  String get quotaQuizReached => '今日の新しいクイズはここまでです。';

  @override
  String get quotaSentencePremiumDailyReached =>
      '今日はたくさん学びましたね。新しい例文の作成は今日はここまでです。\n復習タブの右上から、これまでの例文を読み返せます。';

  @override
  String get quotaSentenceReached =>
      '今日の新しい例文はここまでです。\n復習タブの右上から、これまでの例文を読み返せます。';

  @override
  String get errAuth => '認証エラーが発生しました。アプリを再起動してください。';

  @override
  String get errNetwork => 'ネットワーク接続エラーが発生しました。インターネット接続を確認してください。';

  @override
  String get errTimeout => 'リクエストがタイムアウトしました。もう一度お試しください。';

  @override
  String get errServer => 'サーバーエラーが発生しました。しばらく待ってから再試行してください。';

  @override
  String get errSentenceGenerationFailed => '例文の生成に失敗しました。もう一度お試しください。';

  @override
  String get errLoadFailed => 'データの読み込みに失敗しました';

  @override
  String get errLoadFailedRetry => 'データの読み込みに失敗しました。もう一度お試しください。';

  @override
  String errUnexpected(String error) {
    return '予期しないエラーが発生しました: $error';
  }

  @override
  String get errSignInRequiredForPremium => 'プレミアムのご利用にはサインインが必要です';

  @override
  String get errProductLoadFailed => '課金商品を取得できませんでした';

  @override
  String get errPurchaseStartFailed => '購入を開始できませんでした';

  @override
  String errStoreUnavailable(String store) {
    String _temp0 = intl.Intl.selectLogic(
      store,
      {
        'android': 'Google Playに接続できませんでした',
        'other': 'App Storeに接続できませんでした',
      },
    );
    return '$_temp0';
  }

  @override
  String get errNothingToRestore => '復元できる購入が見つかりませんでした';

  @override
  String get errRestoreFailed => '復元に失敗しました';

  @override
  String get errGoogleSignInFailed => 'Googleサインインに失敗しました';

  @override
  String get errAppleSignInFailed => 'Appleサインインに失敗しました';

  @override
  String get errSignOutFailed => 'サインアウトに失敗しました';

  @override
  String get errDeleteAccountFailed => 'アカウント削除に失敗しました';

  @override
  String quotaResetInHours(int hours, int minutes) {
    return '次のリセットまで $hours時間$minutes分';
  }

  @override
  String quotaUpsellTitle(int sets) {
    return '今日の$setsセット完了！';
  }

  @override
  String get quotaUpsellTitleMidSet => '今日の無料枠を使い切りました';

  @override
  String get quotaUpsellBody => 'プレミアムなら、苦手な単語を\n覚えるまで繰り返し復習できます。';

  @override
  String get quotaUpsellCta => 'Premiumで無制限に学ぶ';

  @override
  String quotaUpsellResetHours(int hours, int minutes) {
    return 'あと$hours時間$minutes分でリセット';
  }

  @override
  String quotaUpsellResetMinutes(int minutes) {
    return 'あと$minutes分でリセット';
  }

  @override
  String quotaResetInMinutes(int minutes) {
    return '次のリセットまで $minutes分';
  }

  @override
  String shareTopic(String value) {
    return '【場面】$value';
  }

  @override
  String shareStyle(String value) {
    return '【文体】$value';
  }

  @override
  String shareEmotion(String value) {
    return '【トーン】$value';
  }

  @override
  String shareUsage(String value) {
    return '【使用シーン】$value';
  }

  @override
  String shareCulture(String value) {
    return '【文化的背景】$value';
  }

  @override
  String get contactSent => '送信しました。ありがとうございます。';

  @override
  String get contactFailed => '送信に失敗しました。しばらくしてから再度お試しください。';

  @override
  String get contactName => 'お名前（任意）';

  @override
  String get contactEmail => 'メールアドレス（任意）';

  @override
  String get contactEmailInvalid => '正しいメールアドレスを入力してください';

  @override
  String get contactBody => 'ご意見・お問い合わせ内容';

  @override
  String get contactBodyRequired => '内容を入力してください';

  @override
  String get contactSubmit => '送信する';

  @override
  String get contactAnonymousHint => 'メールアドレスを入れずに送ると匿名で届きます。その場合は返信できません。';

  @override
  String get contactSurveyTitle => 'アンケートに答える（1分）';

  @override
  String get contactSurveySubtitle => 'アプリの改善にご協力ください';

  @override
  String get consonantClassHigh => '高子音';

  @override
  String get consonantClassMiddle => '中子音';

  @override
  String get consonantClassLow => '低子音';

  @override
  String get commonUnknownShort => '不明';

  @override
  String get toneMarkNone => '声調記号なし';

  @override
  String get toneMarkMaiEk => 'マイエーク';

  @override
  String get toneMarkMaiTho => 'マイトー';

  @override
  String get toneMarkMaiTri => 'マイトリー';

  @override
  String get toneMarkMaiChattawa => 'マイチャッタワー';

  @override
  String get toneMarkSymbolNone => 'なし';

  @override
  String get syllableLive => '生音節';

  @override
  String get syllableDead => '死音節';

  @override
  String get syllableDeadShort => '死音節（短母音）';

  @override
  String get syllableDeadLong => '死音節（長母音・複合母音）';

  @override
  String get syllableLiveDesc => '長母音 または -m, -n, -ng, -y, -w で終わる';

  @override
  String get syllableDeadDesc => '短母音で末子音なし または -p, -t, -k で終わる';

  @override
  String get toneMid => '平声';

  @override
  String get toneLow => '低声';

  @override
  String get toneFalling => '下降声';

  @override
  String get toneHigh => '高声';

  @override
  String get toneRising => '上昇声';

  @override
  String get toneAnalyzerEmptyWord => '単語が空です';

  @override
  String get toneDialogTitle => '文字の解説';

  @override
  String get toneSyllableBreakdown => '音節分解';

  @override
  String toneSyllableNumber(int number) {
    return '音節 $number';
  }

  @override
  String get toneMainConsonant => '先頭の子音';

  @override
  String get toneSyllableType => '音節タイプ';

  @override
  String get toneResultPrefix => '結果: ';

  @override
  String get toneMarkLabel => '声調記号';

  @override
  String get toneResultTone => '結果の声調';

  @override
  String toneShiftFor(String consonantClass) {
    return '$consonantClassの声調変化';
  }

  @override
  String toneShiftTableFor(String consonantClass) {
    return '$consonantClassの声調変化表';
  }

  @override
  String get toneRareUsage => '例外的な使用（現代では稀）';

  @override
  String get toneAppliedRule => '= この単語に適用されている規則';

  @override
  String get toneLearnMore => '声調について詳しく学ぶ';

  @override
  String get toneRuleException => '（例外）';

  @override
  String toneExamplePrefix(String value) {
    return '例: $value';
  }

  @override
  String get toneGuideOfferTitle => '声調が難しいと答えた方へ';

  @override
  String get toneGuideOfferBody => '5つの声調と、声調の決まり方を図で確認できます';

  @override
  String get vocabRetestOfferTitle => 'おかえりなさい';

  @override
  String get vocabRetestOfferBody =>
      'しばらく空いたので、語彙テストでいまの語彙量を測り直しませんか。例文の難しさが今のあなたに合います。';

  @override
  String get toneGuideTitle => 'タイ語の声調ガイド';

  @override
  String get toneGuideHeading => 'タイ語の声調について';

  @override
  String get toneGuideIntro =>
      'タイ語には5つの声調があり、同じ綴りでも声調によって意味が変わります。声調は、子音文字の種類（高・中・低）、声調記号、音節タイプによって決まります。';

  @override
  String get toneGuideFiveTones => '5つの声調';

  @override
  String get toneGuideConsonantClasses => '子音クラス';

  @override
  String get toneLeadingHBody => '一部の低子音の前に ห がつくと、発音せず高子音の声調規則に従います。';

  @override
  String get toneGuideToneMarks => '声調記号';

  @override
  String get toneGuideSyllableTypes => '音節タイプ';

  @override
  String get toneGuideShiftTable => '声調変化表';

  @override
  String get toneGuideShiftTableIntro =>
      '子音クラスごとに、声調記号と音節タイプの組み合わせで決まる声調を示します。';

  @override
  String toneGuideLetterCount(int count) {
    return '$count文字';
  }

  @override
  String get toneMidDesc => '音の高さが平らで変化しない声調です。';

  @override
  String get toneMidExample => 'กา (gaa) カラス';

  @override
  String get toneLowDesc => '低い音から始まり、少し下がる声調です。';

  @override
  String get toneLowExample => 'ก่า (gàa) ガランガル';

  @override
  String get toneFallingDesc => '高い音から低く落ちる声調です。';

  @override
  String get toneFallingExample => 'ก้า (gâa) 歩み';

  @override
  String get toneHighDesc => '高い音で始まり、さらに上がる声調です。';

  @override
  String get toneHighExample => 'ก๊า (gáa) 〜だよ（語尾）';

  @override
  String get toneRisingDesc => '低い音から高く上がる声調です。';

  @override
  String get toneRisingExample => 'ก๋า (gǎa) 〜だね（語尾）';

  @override
  String get toneMarkMaiEkDesc => '第1声調記号。子音クラスによって異なる声調になります。';

  @override
  String get toneMarkMaiThoDesc => '第2声調記号。子音クラスによって異なる声調になります。';

  @override
  String get toneMarkMaiTriDesc => '第3声調記号。中子音で使用。低子音・高子音では例外的です。';

  @override
  String get toneMarkMaiChattawaDesc => '第4声調記号。中子音で使用。低子音・高子音では例外的です。';

  @override
  String get loadingNextTip => '次の Tips';

  @override
  String get loadingReadSentence => '例文を読む';

  @override
  String get loadingStartSummaryQuiz => 'まとめクイズを解く';

  @override
  String get loadTip_toneSuay_head => 'タイ人に「キレイ」と言ったつもりが「ついてないね」になる話';

  @override
  String get loadTip_toneSuay_thai => 'สวย sǔai（上がる）＝美しい\nซวย suai（平ら）＝ついてない';

  @override
  String get loadTip_toneSuay_point => '違いは声調だけ。褒めるときは語尾をくいっと上げて。';

  @override
  String get loadTip_maiPenRai_head =>
      'タイで一番聞く言葉、ไม่เป็นไร mâi pen rai（マイペンライ）';

  @override
  String get loadTip_maiPenRai_thai => '「大丈夫」「気にしないで」「どういたしまして」まで、これ1つ。';

  @override
  String get loadTip_maiPenRai_point => 'ぶつかっても、遅れても、お礼を言われても、マイペンライ。';

  @override
  String get loadTip_silentMark_head => 'タイ語には「この文字は読まない」という印がある';

  @override
  String get loadTip_silentMark_thai => 'จันทร์ jan（月）\n→ ทร์ は読まない';

  @override
  String get loadTip_silentMark_point => '文字の上の ์ が目印。外来語によく出てきます。';

  @override
  String get loadTip_number11_head => 'タイ語の数字、末尾の1に注意';

  @override
  String get loadTip_number11_thai =>
      '1＝หนึ่ง nʉ̀ng\n11＝สิบเอ็ด sìp èt\n21＝ยี่สิบเอ็ด yîi sìp èt';

  @override
  String get loadTip_number11_point =>
      '2桁以上で末尾の1は「エット」、20は「ソーン」ではなく「イー」。値段で必ず出てきます。';

  @override
  String get loadTip_classifier_head => 'タイ語にも「〜本」「〜枚」がある';

  @override
  String get loadTip_classifier_thai =>
      'คน khon 人\nตัว tua 動物・服\nอัน an 小物\n\nหมาสองตัว mǎa sɔ̌ɔng tua＝犬 2 匹';

  @override
  String get loadTip_classifier_point => '仕組みは日本語と同じで、置く場所が後ろなだけ。';

  @override
  String get loadTip_price_head => '市場で一番使うひとこと';

  @override
  String get loadTip_price_thai => 'อันนี้เท่าไร\nan-níi thâw rài\n＝これいくら？';

  @override
  String get loadTip_price_point =>
      '最後に ครับ khráp／คะ khá を付ければ丁寧に。\n聞き取れなかったら電卓を差し出すのも定番です。';

  @override
  String get loadTip_wai_head => 'タイの合掌あいさつ「ワイ」🙏 手の高さで相手が変わります。';

  @override
  String get loadTip_wai_thai => '同年代 → 胸の高さ\n目上 → 鼻の高さ';

  @override
  String get loadTip_wai_point => '年下からワイされたら、軽く手を合わせて返せばOK。';

  @override
  String get loadTip_finalEight_head => 'タイ文字の子音は44字あるのに、語末の音は8つだけ';

  @override
  String get loadTip_finalEight_thai => 'k／t／p／n／m／ng／y／w';

  @override
  String get loadTip_finalEight_point =>
      'บ・ป・พ・ภ・ฟ は語末では全部 p。\n綴りが違っても同じ音に聞こえるのはこのせいです。';

  @override
  String get loadTip_pronoun_head => 'タイ語の「私」は男女で違う';

  @override
  String get loadTip_pronoun_thai =>
      'ผม phǒm＝私（男性）\nดิฉัน dì-chǎn＝私（女性・改まった場面）\nฉัน chǎn＝私（くだけた場面）';

  @override
  String get loadTip_pronoun_point => '自己紹介の最初の一語で、性別も場面も出ます。';

  @override
  String get loadTip_politeEnding_head => '女性の丁寧な語尾 ค่ะ khâ、質問のときだけ形が変わる';

  @override
  String get loadTip_politeEnding_thai =>
      '答える：ค่ะ khâ（下がる）\n聞く：คะ khá（高い）\n\nกินไหมคะ kin mǎi khá＝食べますか？\nกินแล้วค่ะ kin lɛ́ɛw khâ＝もう食べました';

  @override
  String get loadTip_politeEnding_point => '男性は ครับ khráp のままでOK。';

  @override
  String get loadTip_aiTwoLetters_head => 'タイ語の「アイ」には字が2つある';

  @override
  String get loadTip_aiTwoLetters_thai => 'ไ（ไป pai 行く）\nใ（ใจ jai 心）';

  @override
  String get loadTip_aiTwoLetters_point =>
      '音はまったく同じ（昔は ใ を別の音で読んでいた名残）。ใ を使う単語は20語だけなので、そっちを覚えれば残りは全部 ไ です。';

  @override
  String get loadTip_thaiDigits_head => 'タイには独自の数字もある';

  @override
  String get loadTip_thaiDigits_thai =>
      '๐ ๑ ๒ ๓ ๔ ๕ ๖ ๗ ๘ ๙\n0 1 2 3 4 5 6 7 8 9';

  @override
  String get loadTip_thaiDigits_point =>
      'ふだんは算用数字が多いけど、お寺や公文書、紙幣で見かけます。\n観光地の入場料では、タイ人料金だけタイ数字で書かれていることもあります。\n๒๕ は25。';

  @override
  String get loadTip_kinKhaaw_head => 'タイの「こんにちは」代わりのひとこと';

  @override
  String get loadTip_kinKhaaw_thai =>
      'กินข้าวหรือยัง\nkin khâaw rʉ̌ʉ yang\n＝ご飯食べた？';

  @override
  String get loadTip_kinKhaaw_point =>
      '本当に食事の誘いとは限りません。「食べたよ」なら กินแล้ว kin lɛ́ɛw で返せばOK。';

  @override
  String get loadTip_aroi_head => 'タイ料理を食べたら、まずこれ';

  @override
  String get loadTip_aroi_thai =>
      'อร่อย à-ròi＝おいしい\nอร่อยมาก à-ròi mâak＝とてもおいしい';

  @override
  String get loadTip_aroi_point => 'マー（mâak）を後ろに付けるだけ。お店の人がかなり喜んでくれます。';

  @override
  String get loadTip_khothot_head => 'ขอโทษ khɔ̌ɔ thôot は「ごめんなさい」だけじゃない';

  @override
  String get loadTip_khothot_thai => '・謝るとき\n・「すみません」と人を呼ぶとき\n・人の前を通るとき';

  @override
  String get loadTip_khothot_point => '日本語の「すみません」とほぼ同じ感覚で使えます。';

  @override
  String get loadTip_chaiMai_head => 'タイ語の「はい」は、質問の動詞で答える';

  @override
  String get loadTip_chaiMai_thai =>
      'ใช่ไหม châi mǎi＝そうですか？\n→ ใช่ châi＝そうです\n\nไปไหม pai mǎi＝行く？\n→ ไป pai＝行く\n→ ไม่ไป mâi pai＝行かない';

  @override
  String get loadTip_chaiMai_point => '「はい」の一語より、動詞をくり返すのが自然です。';

  @override
  String get loadTip_maiEkTho_head => '声調記号 ้ は、子音で声が変わる';

  @override
  String get loadTip_maiEkTho_thai =>
      'บ้าน bâan 家 → 下がる（中子音）\nน้ำ náam 水 → 高い（低子音）';

  @override
  String get loadTip_maiEkTho_point => '同じ記号でも、付く子音のグループで声調が違います。';

  @override
  String get loadTip_eating_head => 'タイ料理の食べ方';

  @override
  String get loadTip_eating_thai => '右手にスプーン、左手にフォーク。\nフォークでスプーンに寄せて、スプーンで口へ。';

  @override
  String get loadTip_eating_point => '箸を使うのは麺料理のときだけ。\nフォークを口に入れないのがマナーです。';

  @override
  String get loadTip_temple_head => 'タイのお寺に行くときの3つのマナー';

  @override
  String get loadTip_temple_thai => '・靴を脱ぐ\n・肩と膝を隠す服で\n・仏像より高い位置に座らない';

  @override
  String get loadTip_temple_point => '短パン・タンクトップだと入れないお寺もあります。';

  @override
  String get loadTip_songkran_head => 'タイのお正月は4月';

  @override
  String get loadTip_songkran_thai => 'สงกรานต์ sǒngkraan（ソンクラーン）\n毎年4月13〜15日';

  @override
  String get loadTip_songkran_point =>
      '水をかけ合って新年を祝うお祭り。\n街中で水をかけられても、笑って สุขสันต์วันสงกรานต์ sùk-sǎn wan sǒngkraan（ソンクラーンおめでとう）。';

  @override
  String get loadTip_loyKrathong_head => 'タイの灯篭流し「ローイクラトン」';

  @override
  String get loadTip_loyKrathong_thai =>
      'ลอยกระทง lɔɔi kràthong\nลอย lɔɔi＝浮かべる\nกระทง kràthong＝灯篭';

  @override
  String get loadTip_loyKrathong_point => '陰暦12月の満月の夜、川に灯篭を流して水の精霊に感謝します。';

  @override
  String get loadTip_cluster_head => 'タイ語には子音2つを続けて読む音がある';

  @override
  String get loadTip_cluster_thai => 'ปลา plaa 魚\nกรุง krung 都\nขวา khwǎa 右';

  @override
  String get loadTip_cluster_point => '「プ・ラー」と分けず「プラー」と一息で。';

  @override
  String get loadTip_ueaVowel_head => '日本人が一番苦手なタイ語の母音、เอือ ʉa';

  @override
  String get loadTip_ueaVowel_thai =>
      'เมือง mʉang 街・国\nเรือ rʉa 船\nเสือ sʉ̌a 虎';

  @override
  String get loadTip_ueaVowel_point => '口を「イ」の形にして「ウ」と言ってから「ア」へ。';

  @override
  String get loadTip_tha_head => 'タイ語の「彼女」と「あなた」は同じ単語';

  @override
  String get loadTip_tha_thai => 'เธอ thəə';

  @override
  String get loadTip_tha_point =>
      '恋人や親しい相手への「あなた」にも、話題の「彼女」にも使います。\n歌やドラマのセリフで本当によく出てきます。';

  @override
  String get loadTip_555_head => 'タイ語で「笑」は 555';

  @override
  String get loadTip_555_thai => '5＝ห้า hâa\n555＝ฮ่าฮ่าฮ่า hâa hâa hâa';

  @override
  String get loadTip_555_point => '数字の5の読みが笑い声と同じだから。SNSやチャットで、笑うほど5が増えます。';

  @override
  String get loadTip_maiYamok_head => 'タイ語の ๆ は「もう一回」の記号';

  @override
  String get loadTip_maiYamok_thai =>
      'เด็กๆ dèk dèk 子どもたち\nช้าๆ cháa cháa ゆっくり\nเร็วๆ reo reo 早く早く';

  @override
  String get loadTip_maiYamok_point => '前の語をくり返して読みます。複数や強調になります。';

  @override
  String get loadTip_noSpaces_head => 'タイ語は単語の間にスペースを入れない';

  @override
  String get loadTip_noSpaces_thai =>
      'ฉันชอบกินข้าวผัด\nchǎn chɔ̂ɔp kin khâaw phàt\n私はチャーハンが好き';

  @override
  String get loadTip_noSpaces_point =>
      'スペースは文や句の区切りに入れます。単語の切れ目は、知っている単語から見つけていきます。';

  @override
  String get loadTip_finalR_head => '語末の ร と ล は「n」と読む';

  @override
  String get loadTip_finalR_thai =>
      'อาหาร aahǎan 料理\nพร phɔɔn 祝福\nฟุตบอล fútbɔɔn サッカー';

  @override
  String get loadTip_finalR_point => '語頭では r・l なのに、語末では n になります。';

  @override
  String get loadTip_fourS_head => 'タイ文字には「s」の字が4つある';

  @override
  String get loadTip_fourS_thai =>
      'ส（เสือ sʉ̌a 虎）\nซ（โซ่ sôo 鎖）\nศ（ศาลา sǎalaa 東屋）\nษ（ฤๅษี rʉʉsǐi 仙人）';

  @override
  String get loadTip_fourS_point => '語頭ではどれも s の音。ศ・ษ は主にサンスクリット由来の語の綴りに使われます。';

  @override
  String get loadTip_krengJai_head => 'タイ人が大事にする気持ち、เกรงใจ kreeng jai';

  @override
  String get loadTip_krengJai_thai =>
      '相手に迷惑をかけたくない、気をつかわせたくない、という気持ち。日本語の「遠慮」に近い言葉です。';

  @override
  String get loadTip_krengJai_point =>
      'ไม่ต้องเกรงใจ mâi tɔ̂ng kreeng jai\n遠慮しないで';

  @override
  String get loadTip_paiNaiMaa_head => '「どこ行ってたの？」はタイのあいさつ';

  @override
  String get loadTip_paiNaiMaa_thai =>
      'ไปไหนมา pai nǎi maa どこ行ってたの？\nไปไหน pai nǎi どこ行くの？';

  @override
  String get loadTip_paiNaiMaa_point =>
      'あいさつ代わりにも使われ、詳しい行き先を求めていないことも多い声かけ。\nไปธุระมา pai thúrá maa（用事でね）くらいで返せばOKです。';

  @override
  String get loadTip_diao_head => 'เดี๋ยว dǐao は「ちょっと待って」にも「あとで」にもなる';

  @override
  String get loadTip_diao_thai =>
      'เดี๋ยวก่อน dǐao kɔ̀ɔn ちょっと待って\nเดี๋ยวมา dǐao maa すぐ戻る\nเดี๋ยวค่อยทำ dǐao khɔ̂i tham あとでやる';

  @override
  String get loadTip_diao_point => '「すぐ」がどれくらいかは人によります。';

  @override
  String get loadTip_nickname_head => 'タイ人はほぼ全員ニックネームがある';

  @override
  String get loadTip_nickname_thai =>
      'ชื่อเล่น chʉ̂ʉ lên ニックネーム\n\n本名が長いこともあり、ふだんは短いニックネームで呼び合います。職場でも使います。';

  @override
  String get loadTip_nickname_point =>
      'กุ้ง kûng エビ\nมด mót アリ\nเบียร์ bia ビール';

  @override
  String get loadTip_buddhistYear_head => 'タイの年は西暦＋543';

  @override
  String get loadTip_buddhistYear_thai => 'พ.ศ. phɔɔ sɔ̌ɔ 仏暦';

  @override
  String get loadTip_buddhistYear_point =>
      '西暦2026年は仏暦2569年。公的な書類やカレンダー、ニュースの日付はこの年で書かれます。';

  @override
  String get loadTip_thaiTime_head => 'タイ語の時刻は時間帯で言い方が変わる';

  @override
  String get loadTip_thaiTime_thai =>
      '午前2時 ตีสอง tii sɔ̌ɔng\n朝7時 เจ็ดโมงเช้า jèt moong cháao\n午後2時 บ่ายสองโมง bàai sɔ̌ɔng moong\n夜8時 สองทุ่ม sɔ̌ɔng thûm';

  @override
  String get loadTip_thaiTime_point => '夜8時が「2」になるのは、夜7時から数え直すから。';

  @override
  String get loadTip_rue_head => '44の子音に入らない特別な字';

  @override
  String get loadTip_rue_thai =>
      'ฤ rʉ／ri\n\nฤดู rʉ́duu 季節\nอังกฤษ angkrìt イギリス・英語';

  @override
  String get loadTip_rue_point => '子音の数には入らず、母音の仲間として扱われる字。サンスクリット由来の語に出てきます。';

  @override
  String get loadTip_oAng_head => 'อ は母音の「土台」になる子音';

  @override
  String get loadTip_oAng_thai => 'อ่าน àan 読む\nอิ่ม ìm お腹いっぱい\nอ้วน ûan 太っている';

  @override
  String get loadTip_oAng_point =>
      '母音記号の多くは単独で書けないので、母音から始まる語は อ を土台にして書きます。\nพ่อ phɔ̂ɔ（父）のように、母音 ɔɔ にもなります。';

  @override
  String get loadTip_similarLetters_head => 'タイ文字はちょっとの違いで別の字';

  @override
  String get loadTip_similarLetters_thai =>
      'ด d／ต t\nดี dii 良い・ตา taa 目\n\nบ b／ป p\nบิน bin 飛ぶ・ปิด pìt 閉める';

  @override
  String get loadTip_similarLetters_point =>
      'ป は縦線が上に飛び出し、ต は頭がギザギザ。ここを見れば区別できます。';

  @override
  String get loadTip_hoNam_head => '読まない ห で声調が変わる';

  @override
  String get loadTip_hoNam_thai =>
      'มา maa 来る\nหมา mǎa 犬\n\nหนู nǔu ネズミ\nหวาน wǎan 甘い';

  @override
  String get loadTip_hoNam_point =>
      'ง ญ น ม ย ร ล ว の前の ห は読まず、後ろの字を高子音として声調を決めます。';

  @override
  String get loadTip_oNam_head => '読まない อ で声調が変わる単語は4つだけ';

  @override
  String get loadTip_oNam_thai =>
      'อยู่ yùu いる\nอย่า yàa 〜するな\nอย่าง yàang 〜のように\nอยาก yàak 〜したい';

  @override
  String get loadTip_oNam_point =>
      '覚え方は อย่าอยู่อย่างอยาก yàa yùu yàang yàak（ない物ねだりで暮らすな）。';

  @override
  String get loadTip_sabaai_head => 'สบาย sabaai は「元気」も「楽」も「気持ちいい」も';

  @override
  String get loadTip_sabaai_thai =>
      'สบายดีไหม sabaai dii mǎi 元気？\nสบายๆ sabaai sabaai 気楽に\nไม่สบาย mâi sabaai 体調が悪い';

  @override
  String get loadTip_sabaai_point =>
      'ไม่สบาย mâi sabaai はふつう「具合が悪い」の意味になるので注意。';

  @override
  String get loadTip_jaiWords_head => 'ใจ jai（心）でできた言葉が多い';

  @override
  String get loadTip_jaiWords_thai =>
      'ใจดี jai dii 優しい\nใจร้อน jai rɔ́ɔn 短気（心が熱い）\nใจเย็น jai yen 落ち着いた（心が涼しい）\nเสียใจ sǐa jai 残念・悲しい';

  @override
  String get loadTip_jaiWords_point => '「ใจเย็นๆ jai yen yen」は「落ち着いて」の定番。';

  @override
  String get loadTip_na_head => '文末の นะ ná で柔らかく・親しげになる';

  @override
  String get loadTip_na_thai =>
      'ไปนะ pai ná 行くね\nขอบคุณนะ khɔ̀ɔp khun ná ありがとうね\nอย่าลืมนะ yàa lʉʉm ná 忘れないでね';

  @override
  String get loadTip_na_point => '柔らかくしたり、親しみを込めて念押ししたり。日本語の「ね」「よ」に近い感覚です。';

  @override
  String get loadTip_khrapReply_head => 'ครับ khráp・ค่ะ khâ だけで「はい」になる';

  @override
  String get loadTip_khrapReply_thai =>
      '名前を呼ばれたら ครับ khráp／ค่ะ khâ\n話を聞きながらの相づちも ครับ khráp／ค่ะ khâ';

  @override
  String get loadTip_khrapReply_point => '文末に付ける語尾だけど、単独でも返事として使えます。';

  @override
  String get loadTip_jaa_head => '「はい」をくだけて言うと จ้า jâa';

  @override
  String get loadTip_jaa_thai => 'ครับ khráp／ค่ะ khâ はい（丁寧）\nจ้า jâa はーい（くだけた）';

  @override
  String get loadTip_jaa_point =>
      '呼ばれたときの返事のほか、ขอบคุณจ้า khɔ̀ɔp khun jâa（ありがとね）のように語尾にも付けます。友だち・家族・チャットで使います。';

  @override
  String get loadTip_phiNong_head => 'タイでは他人も「兄・姉」「弟・妹」と呼ぶ';

  @override
  String get loadTip_phiNong_thai => 'พี่ phîi 年上（兄・姉）\nน้อง nɔ́ɔng 年下（弟・妹）';

  @override
  String get loadTip_phiNong_point =>
      '血縁がなくても、店員さんを น้อง nɔ́ɔng と呼ぶなど、親しみを込めて使うことがあります。\nพี่ต้น phîi tôn（トンさん）のように名前の前にも付けます。';

  @override
  String get loadTip_baht_head => 'タイのお金はバーツとサタン';

  @override
  String get loadTip_baht_thai =>
      'บาท bàat バーツ\nสตางค์ sataang サタン\n100สตางค์ sataang＝1บาท bàat\n\nยี่สิบบาท yîi sìp bàat 20バーツ';

  @override
  String get loadTip_baht_point =>
      'お札は20・50・100・500・1000バーツ。サタンの硬貨は今ではあまり見かけません。';

  @override
  String get loadTip_order_head => '屋台で「大盛り」は พิเศษ phísèet（特別）';

  @override
  String get loadTip_order_thai => 'ผัดไทยพิเศษ phàt thai phísèet＝パッタイ大盛り';

  @override
  String get loadTip_order_point => '料理名のあとに付けます。店によって具や麺が増え、追加料金になることが多いです。';

  @override
  String get loadTip_khaiDao_head => '「目玉焼きものせて」は เอาไข่ดาวด้วย';

  @override
  String get loadTip_khaiDao_thai => 'เอาไข่ดาวด้วย ao khài daao dûai＝目玉焼きものせて';

  @override
  String get loadTip_khaiDao_point =>
      '文末の ด้วย dûai で「〜も」と付け足します。ガパオご飯の定番の頼み方です。';

  @override
  String get loadTip_klapBaan_head => '屋台で「持ち帰り」は เอากลับบ้าน';

  @override
  String get loadTip_klapBaan_thai =>
      'เอากลับบ้าน ao klàp bâan＝持ち帰り\nกินที่นี่ kin thîi nîi＝ここで食べる';

  @override
  String get loadTip_klapBaan_point => '直訳は「家に持って帰る」。注文のときによく聞かれます。';

  @override
  String get loadTip_dayColors_head => 'タイでは曜日ごとに色がある';

  @override
  String get loadTip_dayColors_thai =>
      '日 赤／月 黄／火 ピンク／水 緑\n木 オレンジ／金 水色／土 紫\n\nสีเหลือง sǐi lʉ̌ang 黄色';

  @override
  String get loadTip_dayColors_point => '生まれた曜日の色を大事にする人も多く、服やお守りの色選びにも使われます。';

  @override
  String get loadTip_tuktuk_head => 'トゥクトゥクやバイタクは乗る前に値段を確認';

  @override
  String get loadTip_tuktuk_thai =>
      'ตุ๊กตุ๊ก túk túk トゥクトゥク\nไป…เท่าไหร่ pai … thâorài 〜までいくら？';

  @override
  String get loadTip_tuktuk_point =>
      'トゥクトゥクは基本的にメーターなし。バイタクは料金表があることも多いですが、どちらも乗る前に値段を確かめると安心です。';

  @override
  String get loadTip_penCan_head => '「（習って）できる」は動詞のあとに เป็น pen';

  @override
  String get loadTip_penCan_thai =>
      'ทำอาหารเป็น tham aahǎan pen＝料理ができる\nว่ายน้ำเป็น wâai náam pen＝泳げる';

  @override
  String get loadTip_penCan_point => '習って身につけた「できる」です。';

  @override
  String get loadTip_thamPen_head => '「〜のふり」は ทำเป็น tham pen';

  @override
  String get loadTip_thamPen_thai =>
      'ทำเป็นไม่รู้ tham pen mâi rúu＝知らないふりをする\nทำเป็นใจดี tham pen jai dii＝優しいふりをする';

  @override
  String get loadTip_thamPen_point => 'ทำเป็น tham pen＋様子で「〜のふり」。皮肉っぽく聞こえます。';

  @override
  String get loadTip_klai_head => '「近い」と「遠い」が、声調だけの違い';

  @override
  String get loadTip_klai_thai => 'ใกล้ klâi（下がる）＝近い\nไกล klai（平ら）＝遠い';

  @override
  String get loadTip_klai_point =>
      '道を聞いて「ใกล้ klâi」と言われたら近い。平らに「ไกล klai」なら覚悟して。';

  @override
  String get loadTip_khaaw_head => '「カーオ」は3つある';

  @override
  String get loadTip_khaaw_thai =>
      'ข้าว khâaw（下がる）＝ご飯\nข่าว khàaw（低い）＝ニュース\nขาว khǎaw（上がる）＝白い';

  @override
  String get loadTip_khaaw_point =>
      'ข้าวขาว khâaw khǎaw は「白いご飯」。声調を変えて続けて言う練習にぴったり。';

  @override
  String get loadTip_suea_head => '「服」を買いに行って「虎」を探す人になる';

  @override
  String get loadTip_suea_thai => 'เสื้อ sʉ̂a（下がる）＝服\nเสือ sʉ̌a（上がる）＝虎';

  @override
  String get loadTip_suea_point => '違いは記号 ้ ひとつ。服屋では上から下ろすように言いましょう。';

  @override
  String get loadTip_maiMai_head => 'タイ人も笑う早口言葉「マイ・マイ・マイ・マイ・マイ」';

  @override
  String get loadTip_maiMai_thai =>
      'ไม้ใหม่ไม่ไหม้ไหม\nmái mài mâi mâi mǎi\n新しい木は燃えないの？';

  @override
  String get loadTip_maiMai_point =>
      'ไม้ mái 木／ใหม่ mài 新しい／ไม่ mâi 〜ない／ไหม้ mâi 燃える／ไหม mǎi 〜か？\n全部「マイ」、違いは声調だけ。';

  @override
  String get loadTip_puu_head => '「カニ」と「おじいちゃん」は記号ひとつの差';

  @override
  String get loadTip_puu_thai => 'ปู puu（平ら）＝カニ\nปู่ pùu（低い）＝父方の祖父';

  @override
  String get loadTip_puu_point => 'シーフード屋で ปู่ pùu と言うと、おじいちゃんを注文することに。';

  @override
  String get loadTip_paa_head => '「パー」で、投げる・森・おばさん';

  @override
  String get loadTip_paa_thai =>
      'ปา paa（平ら）＝投げる\nป่า pàa（低い）＝森\nป้า pâa（下がる）＝おばさん';

  @override
  String get loadTip_paa_point => 'ป้า pâa は親の姉のほか、年上の女性への呼びかけにも使います。';

  @override
  String get loadTip_checkBin_head => 'タイのお店で「お会計」はこれ';

  @override
  String get loadTip_checkBin_thai =>
      'เช็คบิล chék bin\nเก็บเงินด้วย kèp ngən dûay';

  @override
  String get loadTip_checkBin_point =>
      'เช็คบิล chék bin は英語の check bill から。屋台なら เก็บเงินด้วย kèp ngən dûay＋ครับ khráp・ค่ะ khâ が自然です。';

  @override
  String get loadTip_maiPhet_head => 'タイ料理で、まず覚えたい「辛さ」の頼み方';

  @override
  String get loadTip_maiPhet_thai =>
      'ไม่เผ็ด mâi phèt 辛くしないで\nเผ็ดนิดหน่อย phèt nít nɔ̀i 少し辛く\nเผ็ดมาก phèt mâak すごく辛く';

  @override
  String get loadTip_maiPhet_point => '「少し」でもタイ基準。不安なら ไม่เผ็ด mâi phèt から。';

  @override
  String get loadTip_hongNaam_head => '旅行でいちばん助かるひとこと';

  @override
  String get loadTip_hongNaam_thai =>
      'ห้องน้ำอยู่ที่ไหน\nhɔ̂ng náam yùu thîi nǎi\nトイレはどこですか？';

  @override
  String get loadTip_hongNaam_point =>
      'ห้องน้ำ hɔ̂ng náam は「水の部屋」。最後に ครับ khráp・ค่ะ khâ を付けると丁寧です。';

  @override
  String get loadTip_araiKorDai_head => '「何でもいい」は、疑問詞＋ก็ได้ kɔ̂ɔ dâai';

  @override
  String get loadTip_araiKorDai_thai =>
      'อะไรก็ได้ à-rai kɔ̂ɔ dâai 何でもいい\nที่ไหนก็ได้ thîi nǎi kɔ̂ɔ dâai どこでもいい\nเมื่อไหร่ก็ได้ mʉ̂a-rài kɔ̂ɔ dâai いつでもいい';

  @override
  String get loadTip_araiKorDai_point => '疑問詞を入れ替えるだけで使い回せます。';

  @override
  String get loadTip_suuSuu_head => 'タイ語の「がんばって！」は สู้ๆ sûu sûu';

  @override
  String get loadTip_suuSuu_thai =>
      'สู้ๆ sûu sûu\nสู้ๆน้า sûu sûu náa やわらかく、かわいく\nสู้เว้ย sûu wə́əi 親しい相手に荒っぽく';

  @override
  String get loadTip_suuSuu_point => 'สู้ sûu は「戦う」。試験前の友達にも、推しにも使えます。';

  @override
  String get loadTip_keng_head => 'タイ語の「すごい！上手！」は เก่ง kèng';

  @override
  String get loadTip_keng_thai =>
      'เก่งจัง kèng jang すごいね\nพูดไทยเก่ง phûut thai kèng タイ語が上手';

  @override
  String get loadTip_keng_point =>
      'タイ語を少し話すと、よく言われる言葉。返事は ยังไม่เก่ง yang mâi kèng（まだまだです）。';

  @override
  String get loadTip_khitThueng_head => '「会いたい」「恋しい」は คิดถึง khít thʉ̌ng';

  @override
  String get loadTip_khitThueng_thai =>
      'คิดถึง khít thʉ̌ng\nคิดถึงนะ khít thʉ̌ng ná 会いたいな';

  @override
  String get loadTip_khitThueng_point => '直訳は「〜のことを考える」。恋人にも家族にも、タイ料理にも使えます。';

  @override
  String get loadTip_yinDii_head => '初対面のあいさつ「はじめまして」';

  @override
  String get loadTip_yinDii_thai =>
      'ยินดีที่ได้รู้จัก\nyin-dii thîi dâai rúu-jàk';

  @override
  String get loadTip_yinDii_point =>
      'ยินดี yin-dii 嬉しい／ที่ได้ thîi dâai 〜できて／รู้จัก rúu-jàk 知り合う\n「知り合えて嬉しい」という言い方です。';

  @override
  String get loadTip_naam_head => 'น้ำ náam は「水」だけじゃない';

  @override
  String get loadTip_naam_thai =>
      'น้ำส้ม náam sôm オレンジジュース\nน้ำปลา náam plaa ナンプラー\nน้ำตา náam taa 涙';

  @override
  String get loadTip_naam_point => 'น้ำ náam は液体全般。「みかんの水」「魚の水」「目の水」と組み立てます。';

  @override
  String get loadTip_khaawPhat_head => 'タイ料理の名前は、並べ方がわかると読める';

  @override
  String get loadTip_khaawPhat_thai =>
      'ข้าว＋ผัด＋กุ้ง\nkhâaw phàt kûng ご飯＋炒める＋エビ＝エビチャーハン\n\nข้าวต้มปลา khâaw tôm plaa 魚の雑炊（ご飯＋煮る＋魚）';

  @override
  String get loadTip_khaawPhat_point => '主役→調理法→具の順です。';

  @override
  String get loadTip_yiiSip_head => 'タイ語の 20 は「2つの10」じゃない';

  @override
  String get loadTip_yiiSip_thai =>
      '10 สิบ sìp\n20 ยี่สิบ yîi-sìp\n30 สามสิบ sǎam-sìp';

  @override
  String get loadTip_yiiSip_point =>
      '十の位が2のとき（20〜29）は สอง sɔ̌ɔng（2）ではなく ยี่ yîi を使います。21 は ยี่สิบเอ็ด yîi-sìp-èt。';

  @override
  String get loadTip_bigNumbers_head => 'タイ語には「万」の上に「十万」の単位もある';

  @override
  String get loadTip_bigNumbers_thai =>
      'หมื่น mʉ̀ʉn 1万\nแสน sɛ̌ɛn 10万\nล้าน láan 100万';

  @override
  String get loadTip_bigNumbers_point =>
      '10万バーツは หนึ่งแสนบาท nʉ̀ng sɛ̌ɛn bàat。値段や家賃でよく見ます。';

  @override
  String get loadTip_kiiMoong_head => '「何時？」と「何時間？」は1語の差';

  @override
  String get loadTip_kiiMoong_thai =>
      'กี่โมง kìi moong 何時？\nกี่ชั่วโมง kìi chûa-moong 何時間？';

  @override
  String get loadTip_kiiMoong_point =>
      'バスの出発を聞くなら กี่โมง kìi moong、かかる時間なら กี่ชั่วโมง kìi chûa-moong。';

  @override
  String get loadTip_farang_head => 'ฝรั่ง fà-ràng は「西洋人」にも「グァバ」にもなる';

  @override
  String get loadTip_farang_thai => 'ฝรั่ง fà-ràng';

  @override
  String get loadTip_farang_point =>
      '欧米の人を指すことも、果物のグァバを指すこともあります。屋台の ฝรั่ง fà-ràng はたぶん果物です。\nジャガイモは มันฝรั่ง man fà-ràng（西洋の芋）です。';

  @override
  String get loadTip_fin_head => '推し活で使えるタイ語、ฟิน fin';

  @override
  String get loadTip_fin_thai => 'ฟิน fin 最高・萌える\nฟินมาก fin mâak 最高すぎる';

  @override
  String get loadTip_fin_point => '好きな場面を見て幸せいっぱいの気持ち。ドラマの感想欄でよく見ます。';

  @override
  String get loadTip_pang_head => 'タイのSNSでよく見る ปัง pang';

  @override
  String get loadTip_pang_thai =>
      'ปัง pang すごい・大当たり\nปังมาก pang mâak めちゃくちゃいい';

  @override
  String get loadTip_pang_point => '服・曲・ドラマが大当たりしたときに使います。';

  @override
  String get loadTip_chill_head => '英語の chill は、タイ語だと「チン」';

  @override
  String get loadTip_chill_thai => 'ชิลๆ chin chin まったり';

  @override
  String get loadTip_chill_point =>
      '語末の ล は n と読むので、chill が chin になります。休日の過ごし方を聞かれたら ชิลๆ chin chin でOK。';

  @override
  String get loadTip_thee_head => 'タイ語の เท は「注ぐ」と「すっぽかす」';

  @override
  String get loadTip_thee_thai => 'เท thee\nโดนเท doon thee すっぽかされた・ふられた';

  @override
  String get loadTip_thee_point => 'もとは水などを「注ぐ・捨てる」。約束を捨てられたイメージです。';

  @override
  String get loadTip_faen_head => 'タイ語の「恋人」は แฟน fɛɛn';

  @override
  String get loadTip_faen_thai => 'แฟน fɛɛn\nมีแฟนไหม mii fɛɛn mǎi 恋人いる？';

  @override
  String get loadTip_faen_point =>
      '英語の fan から来た言葉。ファンは แฟนคลับ fɛɛn khláp と言い分けます。';

  @override
  String get loadTip_headFeet_head => 'タイで気をつけたい「頭」と「足」';

  @override
  String get loadTip_headFeet_thai => '頭は体でいちばん大事な所。子どもの頭もなでないのが無難です。';

  @override
  String get loadTip_headFeet_point => '足は低い所とされ、足で物を指したり、足の裏を人に向けたりは失礼になります。';

  @override
  String get loadTip_seasons_head => 'タイの季節は、多くの地域で3つ';

  @override
  String get loadTip_seasons_thai =>
      'หน้าร้อน nâa rɔ́ɔn 暑季（3〜5月）\nหน้าฝน nâa fǒn 雨季（6〜10月）\nหน้าหนาว nâa nǎaw 涼季（11〜2月）';

  @override
  String get loadTip_seasons_point =>
      'หน้า nâa は「顔」ですが、ここでは「季節」。時期は目安で、南部は暑季と雨季の2つです。';

  @override
  String get loadTip_convenience_head => 'タイのコンビニのレジで聞かれるひとこと';

  @override
  String get loadTip_convenience_thai =>
      'รับถุงไหม ráp thǔng mǎi 袋いりますか？\nอุ่นไหม ùn mǎi 温めますか？';

  @override
  String get loadTip_convenience_point =>
      '答えは เอา ao（いる）か ไม่เอา mâi ao（いらない）でOK。';

  @override
  String get loadTip_khopJai_head => '年下には ขอบใจ khɔ̀ɔp jai で「ありがとう」';

  @override
  String get loadTip_khopJai_thai =>
      'ขอบคุณ khɔ̀ɔp khun 目上・誰にでも\nขอบใจ khɔ̀ɔp jai 年下・親しい人に';

  @override
  String get loadTip_khopJai_point =>
      '迷ったら ขอบคุณ khɔ̀ɔp khun。年上に ขอบใจ khɔ̀ɔp jai は失礼に聞こえることがあります。';

  @override
  String get loadTip_paaLung_head => 'タイでは知らない年上も「おじさん・おばさん」と呼ぶ';

  @override
  String get loadTip_paaLung_thai =>
      'ป้า pâa 年上の女性\nลุง lung 年上の男性\nน้า náa 少し年上の人';

  @override
  String get loadTip_paaLung_point =>
      'もとは親の兄姉（ป้า pâa・ลุง lung）と、母の弟妹（น้า náa）。屋台の店主にもよく使います。';

  @override
  String get loadTip_rorHan_head => 'タイ語の รร は ร หัน rɔɔ hǎn。ั と同じく短い a を表す';

  @override
  String get loadTip_rorHan_thai =>
      'กรรม kam 業（カルマ）\nธรรมชาติ tham-má-châat 自然\nบรรยาย ban-yaai 講義';

  @override
  String get loadTip_rorHan_point =>
      '後ろに末子音が続けば a（กรรม kam）、続かなければ an（บรร ban）と読みます。';

  @override
  String get loadTip_weddingCongrats_head => '結婚式で新郎新婦にかける一言';

  @override
  String get loadTip_weddingCongrats_thai =>
      'ยินดีด้วยนะ ขอให้รักกันนานๆ\nyin-dii dûai ná, khɔ̌ɔ hâi rák kan naan-naan';

  @override
  String get loadTip_weddingCongrats_point =>
      '「おめでとう、末永くお幸せに」。ขอให้ khɔ̌ɔ hâi を付ければ、どんな願いも祝福の言葉になります。';

  @override
  String get loadTip_condolence_head => 'タイのお葬式で、遺族にかける一言';

  @override
  String get loadTip_condolence_thai =>
      'ขอแสดงความเสียใจด้วย\nkhɔ̌ɔ sà-dɛɛng khwaam-sǐa-jai dûai';

  @override
  String get loadTip_condolence_point =>
      '「お悔やみ申し上げます」にあたる定番の言い方。親しい相手なら เสียใจด้วยนะ sǐa-jai dûai ná だけでも伝わります。';

  @override
  String get loadTip_babyNaaKliat_head => 'タイでは昔、赤ちゃんに「かわいい」と言わなかった';

  @override
  String get loadTip_babyNaaKliat_thai =>
      'น่าเกลียดน่าชัง\nnâa-klìat nâa-chang';

  @override
  String get loadTip_babyNaaKliat_point =>
      '直訳は「醜くて憎らしい」。\n褒めると悪霊に連れて行かれるという言い伝えから、わざと逆の言葉で褒めました。今でも年配の人は、赤ちゃんへの褒め言葉としてこう言います。';

  @override
  String get loadTip_elderBlessing_head => '目上の人の誕生日に贈る祝福の言葉';

  @override
  String get loadTip_elderBlessing_thai =>
      'ขอให้อายุยืน สุขภาพแข็งแรง\nkhɔ̌ɔ hâi aa-yú yʉʉn, sùk-khà-phâap khɛ̌ng-rɛɛng';

  @override
  String get loadTip_elderBlessing_point =>
      '「長生きして、いつまでもお元気で」。目上の人には ขออำนาจคุณพระศรีรัตนตรัย khɔ̌ɔ am-nâat khun-phrá-sǐi-rát-tà-ná-trai（仏法僧の力により）を前に添えると、より丁寧です。';

  @override
  String get loadTip_newHouse_head => '新築祝いで贈る、タイらしい一言';

  @override
  String get loadTip_newHouse_thai =>
      'ขอให้อยู่เย็นเป็นสุข\nkhɔ̌ɔ hâi yùu yen pen sùk';

  @override
  String get loadTip_newHouse_point =>
      '「穏やかに幸せに暮らせますように」。เย็น yen は「涼しい」と「心が穏やか」の両方の意味を持っています。';

  @override
  String get loadTip_anumodana_head => '人の徳積みを一緒に喜ぶ言葉';

  @override
  String get loadTip_anumodana_thai =>
      'อนุโมทนาด้วยนะ\nà-nú-moo-thá-naa dûai ná';

  @override
  String get loadTip_anumodana_point =>
      '友人の出家やタンブン（寄進）を聞いたら、こう言います。「あなたの功徳を一緒に喜びます」という意味です。';

  @override
  String get loadTip_saathu_head => 'お経や祝福の終わりに唱える สาธุ sǎa-thú';

  @override
  String get loadTip_saathu_thai => 'สาธุ sǎa-thú＝善きかな';

  @override
  String get loadTip_saathu_point => '手を合わせて唱えます。「アーメン」に近い一言です。';

  @override
  String get loadTip_diaoSuay_head => '「すぐキレイになるよ」は、タイ語だと脅し文句';

  @override
  String get loadTip_diaoSuay_thai => 'เดี๋ยวก็สวยหรอก\ndǐao kɔ̂ɔ sǔai rɔ̀ɔk';

  @override
  String get loadTip_diaoSuay_point =>
      '話し言葉の สวย sǔai には「ひどい目にあう」の意味もあり、「今に痛い目を見るよ」になります。注意しても聞かない相手に言う言葉です。';

  @override
  String get loadTip_mot_head => 'หมด mòt は「全部」にも「尽きる」にもなる';

  @override
  String get loadTip_mot_thai =>
      'รักหมดใจ rák mòt jai 心から愛する\nหมดใจ mòt jai 愛想が尽きる';

  @override
  String get loadTip_mot_point =>
      '前に รัก rák が付けば「心のすべてで」、หมดใจ mòt jai だけなら「気持ちが尽きた」。小さな不満が積もった末に言う言葉です。';

  @override
  String get loadTip_maiAo_head => '「パクチー抜き」は「パクチー要らない」と言う';

  @override
  String get loadTip_maiAo_thai =>
      'ไม่เอาผักชี mâi ao phàk-chii パクチー要らない\nไม่ใส่ผักชี mâi sài phàk-chii パクチー入れないで';

  @override
  String get loadTip_maiAo_point =>
      'ไม่เอา mâi ao は「要らない」のほか「もういい」「やめて」にも使える一言。';

  @override
  String get loadTip_khaoTone_head => 'เขา（彼・彼女）は、会話では辞書と違う声調で言う';

  @override
  String get loadTip_khaoTone_thai => '辞書：เขา khǎw（上がる）\n会話：kháw（高い）';

  @override
  String get loadTip_khaoTone_point =>
      '会話ではたいてい高い声で言い、SNS では音のとおり เค้า と書くこともあります。';

  @override
  String get loadTip_leiSo_head => '「雨なので行かない」は、タイ語だと「私 だから 行かない」';

  @override
  String get loadTip_leiSo_thai =>
      'ฝนตก ผมเลยไม่ไป\nfǒn tòk phǒm ləəi mâi pai\n雨 降る 私 だから 行かない\n＝雨なので、私は行かない';

  @override
  String get loadTip_leiSo_point => '「だから」の เลย ləəi は主語の後ろ、動詞の前。';

  @override
  String get loadTip_kooLei_head => '会話の「だから」は ก็เลย kɔ̂ɔ ləəi';

  @override
  String get loadTip_kooLei_thai =>
      'ฝนตก ก็เลยไม่ไป\nfǒn tòk kɔ̂ɔ ləəi mâi pai\n＝雨なので、行かない';

  @override
  String get loadTip_kooLei_point =>
      'ก็เลย kɔ̂ɔ ləəi は会話でよく使う「だから」。主語があってもなくても使えます。';

  @override
  String get loadTip_phro_head => '理由をあとから言うなら เพราะ phrɔ́（なぜなら）';

  @override
  String get loadTip_phro_thai =>
      'ไม่ไปเพราะฝนตก\nmâi pai phrɔ́ fǒn tòk\n＝雨だから行かない';

  @override
  String get loadTip_phro_point => '結果を先に言い、理由は เพราะ phrɔ́ のあとに続けます。';

  @override
  String get loadTip_daiLeei_head => '頼まれたときの「いいよ！」は ได้เลย dâai ləəi';

  @override
  String get loadTip_daiLeei_thai =>
      'ได้ไหม dâai mǎi＝いい？\nได้เลย dâai ləəi＝もちろん！どうぞ！';

  @override
  String get loadTip_daiLeei_point =>
      'ได้ dâai だけでも「いいよ」。เลย ləəi を付けると「遠慮しないで」と気持ちよく引き受ける感じになります。';

  @override
  String get loadTip_leiInvite_head => '「どうぞどうぞ」は動詞＋เลย ləəi';

  @override
  String get loadTip_leiInvite_thai =>
      'กินเลย kin ləəi＝どうぞ食べて\nนั่งเลย nâng ləəi＝どうぞ座って\nเอาเลย ao ləəi＝それでいこう！';

  @override
  String get loadTip_leiInvite_point => '「待たなくていいよ、遠慮しないで」の気持ちが乗ります。';

  @override
  String get loadTip_leiPass_head => 'タクシーで「行き過ぎた！」は เลย ləəi';

  @override
  String get loadTip_leiPass_thai =>
      'เลยแล้ว ləəi lɛ́ɛw＝もう過ぎちゃった\nเลยไปอีกนิด ləəi pai ìik nít＝もうちょっと先まで';

  @override
  String get loadTip_leiPass_point =>
      '動詞の เลย ləəi は「通り過ぎる」。「だから」の เลย と同じ語です。';

  @override
  String get loadTip_leiTaamLeei_head => 'タイ人がよく言う「まあ、いっか」';

  @override
  String get loadTip_leiTaamLeei_thai =>
      'เลยตามเลย\nləəi taam ləəi\n過ぎる に従う 過ぎる\n＝成り行きに任せよう';

  @override
  String get loadTip_leiTaamLeei_point =>
      '予定がずれても「もうこのままでいいや」と流す言葉。ไม่เป็นไร mâi pen rai に近い感覚です。';

  @override
  String get loadTip_meToo_head => '「私も行く」は、ก็ を前に置くか ด้วย を後ろに置くか';

  @override
  String get loadTip_meToo_thai =>
      'ผมก็ไป phǒm kɔ̂ɔ pai＝私も行く\nผมไปด้วย phǒm pai dûai＝私も（一緒に）行く';

  @override
  String get loadTip_meToo_point =>
      'ก็ kɔ̂ɔ は主語の後ろで「私も同じく」、ด้วย dûai は文の最後で「私も一緒に」の感じです。';

  @override
  String get loadTip_korDai_head => 'ก็ が付くと「いいよ」が「まあいいけど」になる';

  @override
  String get loadTip_korDai_thai =>
      'ได้เลย dâai ləəi＝もちろん！\nก็ได้ kɔ̂ɔ dâai＝まあ、いいよ';

  @override
  String get loadTip_korDai_point =>
      'ก็ได้ kɔ̂ɔ dâai は気が進まないときの「いいよ」。笑顔で引き受けるなら ได้เลย dâai ləəi。';

  @override
  String get loadTip_duayKan_head => '「一緒に」は ด้วยกัน dûai kan';

  @override
  String get loadTip_duayKan_thai =>
      'ไปด้วยกัน pai dûai kan＝一緒に行こう\nกินด้วยกัน kin dûai kan＝一緒に食べよう';

  @override
  String get loadTip_duayKan_point => '動詞のあとに ด้วยกัน dûai kan を付けると「一緒に」。';

  @override
  String get loadTip_duayWith_head => '「手で食べる」の「で」は ด้วย dûai';

  @override
  String get loadTip_duayWith_thai =>
      'กินด้วยมือ kin dûai mʉʉ＝手で食べる\nเขียนด้วยปากกา khǐan dûai pàak-kaa＝ペンで書く';

  @override
  String get loadTip_duayWith_point => '名詞の前の ด้วย dûai は、道具や手段の「〜で」。';

  @override
  String get loadTip_duayPlease_head => '「助けて！」は ช่วยด้วย chûai dûai';

  @override
  String get loadTip_duayPlease_thai =>
      'ช่วยด้วย chûai dûai＝助けて！\nเก็บเงินด้วย kèp ngən dûai＝お会計お願いします';

  @override
  String get loadTip_duayPlease_point => '文末の ด้วย dûai は「お願い」の気持ちを足します。';

  @override
  String get loadTip_thaaKor_head => '「もし〜なら」は、ถ้า と ก็ で挟む';

  @override
  String get loadTip_thaaKor_thai =>
      'ถ้าฝนตก ก็ไม่ไป\nthâa fǒn tòk kɔ̂ɔ mâi pai\nもし 雨 降る なら 行かない\n＝もし雨なら行かない';

  @override
  String get loadTip_thaaKor_point => 'ก็ kɔ̂ɔ は省いても通じます。';

  @override
  String get loadTip_korExcuse_head => '言い訳の「だって〜」は文頭の ก็';

  @override
  String get loadTip_korExcuse_thai =>
      'ก็ไม่รู้นี่\nkɔ̂ɔ mâi rúu nîi\n＝だって知らなかったんだもん';

  @override
  String get loadTip_korExcuse_point => '会話でよく出る、軽い言い返しです。';

  @override
  String get loadTip_hai_head => '「あげる」は ให้ hâi';

  @override
  String get loadTip_hai_thai =>
      'ให้ของขวัญ hâi khɔ̌ɔng-khwǎn＝プレゼントをあげる\nให้ดอกไม้ hâi dɔ̀ɔk-máai＝花をあげる';

  @override
  String get loadTip_hai_point => '物の前の ให้ hâi は「あげる」。いちばん基本の使い方です。';

  @override
  String get loadTip_haiLet_head => '「〜させる」「〜させてあげる」は ให้ hâi＋人＋動詞';

  @override
  String get loadTip_haiLet_thai =>
      'ให้เขาไป hâi khǎw pai＝彼を行かせる（行かせてあげる）\nให้ลูกกินผัก hâi lûuk kin phàk＝子どもに野菜を食べさせる';

  @override
  String get loadTip_haiLet_point =>
      '人＋動詞の前に ให้ hâi を置くと「〜させる」「〜させてあげる」になります。';

  @override
  String get loadTip_haiFor_head => '「〜してあげる」は動詞のあとに ให้ hâi';

  @override
  String get loadTip_haiFor_thai =>
      'ซื้อให้แม่ sʉ́ʉ hâi mɛ̂ɛ＝母に買ってあげる\nถ่ายรูปให้เพื่อน thàai rûup hâi phʉ̂an＝友達に写真を撮ってあげる';

  @override
  String get loadTip_haiFor_point =>
      '動詞のあとの ให้ hâi は「〜してあげる」。あげる相手は ให้ hâi のあとに置きます。';

  @override
  String get loadTip_laewKan_head => '「じゃあ〜にしよう」は文末に แล้วกัน lɛ́ɛw kan';

  @override
  String get loadTip_laewKan_thai =>
      'เอาอันนี้แล้วกัน ao an-níi lɛ́ɛw kan＝じゃあ、これにしよう\nไปแล้วกัน pai lɛ́ɛw kan＝（迷ったけど）行くことにするよ';

  @override
  String get loadTip_laewKan_point => '迷ったり話し合ったりした末に、決めるときの一言です。';

  @override
  String get loadTip_penAs_head => '「〜として」は เป็น pen';

  @override
  String get loadTip_penAs_thai => 'ทำงานเป็นครู tham-ngaan pen khruu＝先生として働く';

  @override
  String get loadTip_penAs_point => '名詞の前の เป็น pen で「〜として」になります。';

  @override
  String get loadTip_penInto_head => '「バーツに両替する」の「に」は เป็น pen';

  @override
  String get loadTip_penInto_thai =>
      'แลกเงินเป็นบาท lɛ̂ɛk ngən pen bàat＝お金をバーツに両替する';

  @override
  String get loadTip_penInto_point => '別のものに変わるときの「〜に」です。';

  @override
  String get loadTip_paiToo_head => '「高すぎる」は、タイ語だと「高い 行く」';

  @override
  String get loadTip_paiToo_thai =>
      'แพงไป phɛɛng pai＝高すぎる\nเผ็ดไป phèt pai＝辛すぎる\nเล็กไป lék pai＝小さすぎる';

  @override
  String get loadTip_paiToo_point =>
      '形容詞のあとの ไป pai は「行く」ではなく「〜すぎる」。もっと強く言うなら แพงเกินไป phɛɛng kəən pai。';

  @override
  String get loadTip_paiGone_head => '「なくなっちゃった」は หายไป hǎai pai';

  @override
  String get loadTip_paiGone_thai => 'หายไป hǎai pai＝なくなっちゃった';

  @override
  String get loadTip_paiGone_point => '動詞のあとの ไป pai は、何かが離れていく・消えていく感じを足します。';

  @override
  String get loadTip_khuen_head => '「太った」「よくなった」は ขึ้น khʉ̂n で言う';

  @override
  String get loadTip_khuen_thai =>
      'อ้วนขึ้น ûan khʉ̂n＝（前より）太った\nดีขึ้น dii khʉ̂n＝よくなった\nแพงขึ้น phɛɛng khʉ̂n＝高くなった';

  @override
  String get loadTip_khuen_point => '形容詞のあとの ขึ้น khʉ̂n（上がる）は、前より量や程度が増えたこと。';

  @override
  String get loadTip_long_head => '「痩せた」「安くなった」は ลง long で言う';

  @override
  String get loadTip_long_thai =>
      'ผอมลง phɔ̌ɔm long＝（前より）痩せた\nถูกลง thùuk long＝安くなった\nน้อยลง nɔ́ɔi long＝少なくなった';

  @override
  String get loadTip_long_point =>
      '形容詞のあとの ลง long（下がる）は、前より量や程度が減ったこと。ขึ้น khʉ̂n の反対です。';

  @override
  String get loadTip_waiKeep_head => '「〜しておく」は ไว้ wái';

  @override
  String get loadTip_waiKeep_thai =>
      'จองไว้ jɔɔng wái＝予約しておく\nจำไว้ jam wái＝覚えておく\nเปิดไว้ pə̀ət wái＝開けておく';

  @override
  String get loadTip_waiKeep_point =>
      '動詞のあとの ไว้ wái（置く）は、あとのために準備したり、そのままにしたりすること。';

  @override
  String get loadTip_taeOnly_head => '「〜ばかり」は แต่ tɛ̀ɛ（「でも」と同じ語）';

  @override
  String get loadTip_taeOnly_thai =>
      'กินแต่ขนม kin tɛ̀ɛ khanǒm＝お菓子ばかり食べる\nเล่นแต่มือถือ lên tɛ̀ɛ mʉʉ-thʉ̌ʉ＝スマホばかりいじる';

  @override
  String get loadTip_taeOnly_point =>
      '動詞のあとの แต่ tɛ̀ɛ は「でも」ではなく「〜ばかり」。文脈によっては、少し呆れた感じになります。';

  @override
  String get loadTip_tang_head => '「3時間も！」の「も」は ตั้ง tâng';

  @override
  String get loadTip_tang_thai =>
      'รอตั้งสามชั่วโมง rɔɔ tâng sǎam chûa-moong＝3時間も待った\nตั้งพันบาท tâng phan bàat＝1000バーツも！';

  @override
  String get loadTip_tang_point => '数の前の ตั้ง tâng は「多い！」という驚きです。';

  @override
  String get loadTip_eengOnly_head => '「たった〜」は数のあとに เอง eeng';

  @override
  String get loadTip_eengOnly_thai =>
      'ร้อยบาทเอง rɔ́ɔi bàat eeng＝たった100バーツ\nห้านาทีเอง hâa naa-thii eeng＝たった5分';

  @override
  String get loadTip_eengOnly_point => 'ตั้ง tâng（〜も）の反対で「少ない」気持ち。';

  @override
  String get loadTip_khae_head => '「〜だけ」は数や量の前に แค่ khɛ̂ɛ';

  @override
  String get loadTip_khae_thai =>
      'แค่ห้านาที khɛ̂ɛ hâa naa-thii＝5分だけ\nแค่นิดเดียว khɛ̂ɛ nít diao＝ちょっとだけ';

  @override
  String get loadTip_khae_point =>
      'แค่ khɛ̂ɛ は前に置く「〜だけ」。数のあとの เอง eeng と違い、位置は前です。';

  @override
  String get loadTip_eengSelf_head => '「自分で〜する」は動詞のあとに เอง eeng';

  @override
  String get loadTip_eengSelf_thai =>
      'ทำเอง tham eeng＝自分で作る\nไปเองได้ pai eeng dâai＝自分で行ける';

  @override
  String get loadTip_eengSelf_point =>
      '動詞のあとの เอง eeng は「人に頼らず自分で」。数のあとの เอง eeng（たった〜）とは別の使い方です。';

  @override
  String get loadTip_thong_head => '「お腹が…」と言ったつもりが「妊娠してます」になる話';

  @override
  String get loadTip_thong_thai =>
      'ท้อง thɔ́ɔng＝お腹・妊娠している\nปวดท้อง pùat thɔ́ɔng＝お腹が痛い';

  @override
  String get loadTip_thong_point =>
      'ท้อง thɔ́ɔng だけで「妊娠している」の意味にもなります。痛いときは ปวด pùat（痛む）を前に付けて。';

  @override
  String get loadTip_phaeKung_head => 'エビアレルギーは、タイ語だと「エビに負ける」';

  @override
  String get loadTip_phaeKung_thai =>
      'แพ้กุ้ง phɛ́ɛ kûng＝エビアレルギー\nแพ้ถั่ว phɛ́ɛ thùa＝豆・ナッツのアレルギー';

  @override
  String get loadTip_phaeKung_point =>
      'แพ้ phɛ́ɛ は「負ける」。あとに食べ物を置くと「〜のアレルギーがある」になります。';

  @override
  String get loadTip_laaKon_head => '教科書の「さようなら」、友達に言うとちょっと重い';

  @override
  String get loadTip_laaKon_thai =>
      'ลาก่อน laa kɔ̀ɔn＝さようなら\nไปก่อนนะ pai kɔ̀ɔn ná＝先に行くね';

  @override
  String get loadTip_laaKon_point =>
      'ลาก่อน laa kɔ̀ɔn は、もう会わないような別れに使う言葉。普段は ไปก่อนนะ pai kɔ̀ɔn ná で十分です。';

  @override
  String get loadTip_mao_head => '車酔いも二日酔いも、タイ語では เมา mao（酔う）';

  @override
  String get loadTip_mao_thai => 'เมารถ mao rót＝車に酔う\nเมาค้าง mao kháang＝二日酔い';

  @override
  String get loadTip_mao_point =>
      'เมา mao だけなら「お酒に酔う」。船酔いは เมาเรือ mao rʉa と、乗り物の名前をあとに置きます。';

  @override
  String get loadTip_thongSia_head => '旅先でお腹を壊したら、薬局でこのひとこと';

  @override
  String get loadTip_thongSia_thai =>
      'ท้องเสีย thɔ́ɔng sǐa お腹を下しました\nมียาไหม mii yaa mǎi 薬はありますか？';

  @override
  String get loadTip_thongSia_point => 'เสีย sǐa は「壊れる」。日本語の「お腹を壊す」と同じ発想です。';

  @override
  String get loadTip_kinYaa_head => '「薬を飲む」は、タイ語だと「薬を食べる」';

  @override
  String get loadTip_kinYaa_thai => 'กินยา kin yaa＝薬を飲む\nกินน้ำ kin náam＝水を飲む';

  @override
  String get loadTip_kinYaa_point =>
      'กิน kin は「食べる」ですが、会話では薬にも水にも使えます。「飲む」には ดื่ม dʉ̀ʉm もありますが、薬にはふつう使いません。';

  @override
  String get loadTip_duuMoo_head => '「医者に診てもらう」のつもりが「占ってもらう」になる話';

  @override
  String get loadTip_duuMoo_thai =>
      'ดูหมอ duu mɔ̌ɔ＝占ってもらう\nหาหมอ hǎa mɔ̌ɔ＝医者に行く';

  @override
  String get loadTip_duuMoo_point =>
      'ดู duu は「見る」、หมอ mɔ̌ɔ は「医者」。でも並べると占いの意味に。病院に行くときは หา hǎa（探す・訪ねる）を使います。';

  @override
  String get loadTip_khaaiNaa_head => '「顔を売る」は、タイ語だと「恥をかく」';

  @override
  String get loadTip_khaaiNaa_thai =>
      'ขายหน้า khǎai nâa＝恥をかく\nขายหน้ามาก khǎai nâa mâak＝すごく恥をかいた';

  @override
  String get loadTip_khaaiNaa_point =>
      'ขาย khǎai は「売る」、หน้า nâa は「顔」。日本語の「顔を売る」は名前を広めることですが、タイ語では面目を失うことです。';

  @override
  String get loadTip_rotFai_head => 'タイ語で「火の車」は電車';

  @override
  String get loadTip_rotFai_thai =>
      'รถไฟ rót fai＝電車（車＋火）\nไฟฟ้า fai fáa＝電気（火＋空）';

  @override
  String get loadTip_rotFai_point =>
      '日本語の「火の車」はお金に困ること。タイ語ではただの電車です。中国語の「火車」も列車のことです。';

  @override
  String get loadTip_chaang_head => '修理を頼んだら、ゾウが来る話';

  @override
  String get loadTip_chaang_thai => 'ช่าง châang＝職人・修理屋さん\nช้าง cháang＝ゾウ';

  @override
  String get loadTip_chaang_point =>
      '違いは声調だけ。ช่าง châang は下がる音、ช้าง cháang は高い音です。';

  @override
  String get loadTip_dayPlanets_head => 'タイ語の曜日、日本語と同じ星の名前';

  @override
  String get loadTip_dayPlanets_thai =>
      'วันจันทร์ wan jan＝月曜（月）\nวันพุธ wan phút＝水曜（水星）\nวันอาทิตย์ wan aa-thít＝日曜（太陽）';

  @override
  String get loadTip_dayPlanets_point => '7つとも日本語と同じ星。วัน wan は「日」です。';

  @override
  String get loadTip_wanPhutHaircut_head => '髪を切りに行ったら、床屋が閉まっている。タイの水曜あるある';

  @override
  String get loadTip_wanPhutHaircut_thai =>
      'วันพุธ wan phút＝水曜日\nตัดผม tàt phǒm＝髪を切る';

  @override
  String get loadTip_wanPhutHaircut_point =>
      '水曜日に髪を切ると縁起が悪いとされ、今も水曜に休む床屋があります。昔、王族が水曜に髪を切っていたから、という説もあります。';

  @override
  String get loadTip_noItadakimasu_head => 'タイ語には「いただきます」が無い';

  @override
  String get loadTip_noItadakimasu_thai =>
      'กินข้าวกัน kin khâaw kan＝ご飯にしよう\nอร่อยไหม à-rɔ̀i mǎi＝おいしい？';

  @override
  String get loadTip_noItadakimasu_point =>
      '食べる前に決まった一言を言う習慣はありません。代わりに「ご飯にしよう」と声をかけたり、食べながら「おいしい？」と聞いたりします。';

  @override
  String get loadTip_sawatdiiAllDay_head => 'タイ語のあいさつは、朝も昼も夜も1つ';

  @override
  String get loadTip_sawatdiiAllDay_thai =>
      'สวัสดี sà-wàt-dii＝おはよう・こんにちは・こんばんは・さようなら';

  @override
  String get loadTip_sawatdiiAllDay_point =>
      'สวัสดีตอนเช้า sà-wàt-dii tɔɔn cháao（おはようございます）という言い方もありますが、ふだんの会話ではほとんど使いません。';

  @override
  String get loadTip_askAge_head => 'タイ人が初対面で年齢を聞くのは、呼び方を決めるため';

  @override
  String get loadTip_askAge_thai =>
      'อายุเท่าไร aa-yú thâo-rai＝何歳？\nพี่ phîi＝年上の人\nน้อง nɔ́ɔng＝年下の人';

  @override
  String get loadTip_askAge_point =>
      '失礼な質問ではありません。相手を พี่ phîi と呼ぶか น้อง nɔ́ɔng と呼ぶかが、年齢で決まるからです。';

  @override
  String get loadTip_noKhun_head => 'タイ語の会話では「あなた」をあまり使わない';

  @override
  String get loadTip_noKhun_thai =>
      'พี่ phîi＝（年上の相手に）あなた\nน้อง nɔ́ɔng＝（年下の相手に）あなた';

  @override
  String get loadTip_noKhun_point =>
      '相手は名前やニックネーム、พี่ phîi・น้อง nɔ́ɔng で呼びます。相手が分かっていれば、「あなた」にあたる言葉ごと省くことも多いです。';

  @override
  String get loadTip_selfNickname_head => 'タイでは大人も、自分のことを名前で呼ぶ';

  @override
  String get loadTip_selfNickname_thai => 'นิดหิวแล้ว nít hǐu lɛ́ɛw＝ニット、お腹すいた';

  @override
  String get loadTip_selfNickname_point =>
      '特に女性は、ฉัน chǎn（私）の代わりに自分のニックネームをよく使います。日本だと子どもっぽく聞こえますが、タイでは大人でも普通です。';

  @override
  String get loadTip_jaiYen_head => '「心が冷たい」は、タイ語だと褒め言葉';

  @override
  String get loadTip_jaiYen_thai =>
      'ใจเย็น jai yen＝落ち着いている（心＋冷たい）\nใจร้อน jai rɔ́ɔn＝短気（心＋熱い）';

  @override
  String get loadTip_jaiYen_point =>
      '日本語の「冷たい人」とは逆で、ใจเย็น jai yen は穏やかな人への褒め言葉です。';

  @override
  String get loadTip_tit_head => '渋滞も、ドラマにハマるのも、タイ語では「くっつく」';

  @override
  String get loadTip_tit_thai =>
      'รถติด rót tìt＝渋滞している\nติดซีรีส์ tìt sii-rîi＝ドラマにハマっている';

  @override
  String get loadTip_tit_point =>
      'ติด tìt は「くっつく」。車が動けないのも、ドラマから離れられないのも同じ語です。';

  @override
  String get loadTip_paakWaan_head => 'タイ語で「口が甘い」人は、お世辞上手';

  @override
  String get loadTip_paakWaan_thai =>
      'ปากหวาน pàak wǎan＝お世辞がうまい\nปากหวานจัง pàak wǎan jang＝お世辞がうまいね';

  @override
  String get loadTip_paakWaan_point =>
      'ปาก pàak は「口」、หวาน wǎan は「甘い」。うまいことを言って人を喜ばせることで、「本心かな？」という含みもあります。たくさんほめられたときの軽い返しにも。';

  @override
  String get loadTip_len_head => '「遊ぶ」を動詞のあとに付けると「軽い気持ちで」になる';

  @override
  String get loadTip_len_thai =>
      'พูดเล่น phûut lên＝冗談で言う\nกินเล่น kin lên＝おやつ感覚でつまむ';

  @override
  String get loadTip_len_point =>
      'เล่น lên は「遊ぶ」。動詞のあとに置くと「本気じゃなく、気軽に」の意味になります。';

  @override
  String get loadTip_kiiThaan_head => 'タイのレストランで、席に着く前に聞かれるひとこと';

  @override
  String get loadTip_kiiThaan_thai =>
      'กี่ท่าน kìi thâan 何名様ですか？\nสองคน sɔ̌ɔng khon 2人です';

  @override
  String get loadTip_kiiThaan_point =>
      'ท่าน thâan は「〜名様」にあたる丁寧な言い方。自分たちの人数は คน khon（〜人）で答えます。';

  @override
  String get loadTip_thaanNii_head => 'タイの食堂で「家に帰る？」と聞かれたら、持ち帰りのこと';

  @override
  String get loadTip_thaanNii_thai =>
      'ทานนี่หรือกลับบ้าน thaan nîi rʉ̌ʉ klàp bâan 店内ですか？持ち帰りですか？\nทานนี่ thaan nîi ここで食べます';

  @override
  String get loadTip_thaanNii_point =>
      'กลับบ้าน klàp bâan は「家に帰る」。お店では「持ち帰り」の意味になります。';

  @override
  String get loadTip_rapNaam_head => '「お水は何にしますか？」と聞かれたら、飲み物の注文';

  @override
  String get loadTip_rapNaam_thai =>
      'รับน้ำอะไรดี ráp náam à-rai dii お飲み物は何にしますか？\nน้ำเปล่า náam plàao お水をください';

  @override
  String get loadTip_rapNaam_point =>
      'น้ำ náam は「水」だけでなく、飲み物全般も指します。お茶やジュースを頼んでも大丈夫。';

  @override
  String get loadTip_kinPhet_head => 'タイ人によく聞かれる「辛いの、食べられる？」';

  @override
  String get loadTip_kinPhet_thai =>
      'กินเผ็ดได้ไหม kin phèt dâai mǎi 辛いもの食べられる？\nได้นิดหน่อย dâai nít nɔ̀i 少しなら';

  @override
  String get loadTip_kinPhet_point =>
      '苦手なら ไม่ได้ mâi dâai（食べられません）。タイの「少し」は、日本人には辛いこともあります。';

  @override
  String get loadTip_waanPercent_head => 'タイのドリンク店で聞かれる「甘さは何％？」';

  @override
  String get loadTip_waanPercent_thai =>
      'หวานกี่เปอร์เซ็นต์ wǎan kìi pəə-sen 甘さは何％にしますか？\nห้าสิบ hâa sìp 50で';

  @override
  String get loadTip_waanPercent_point => '甘さを％で選べるお店があります。数字だけで答えればOK。';

  @override
  String get loadTip_phrikMet_head => 'ソムタムの屋台で聞かれる「唐辛子、何本？」';

  @override
  String get loadTip_phrikMet_thai =>
      'ใส่พริกกี่เม็ด sài phrík kìi mét 唐辛子は何本入れますか？\nเม็ดเดียว mét diao 1本で\nไม่ใส่พริก mâi sài phrík 入れないで';

  @override
  String get loadTip_phrikMet_point => '辛さを唐辛子の本数で頼むお店があります。เม็ด mét は粒を数える語。';

  @override
  String get loadTip_allMember_head => 'タイのセブンのレジで「メンバー？」と聞かれて固まる';

  @override
  String get loadTip_allMember_thai =>
      'มีออลเมมเบอร์ไหม mii ɔɔn mem-bə̂ə mǎi オールメンバーの会員ですか？\nไม่มี mâi mii ありません';

  @override
  String get loadTip_allMember_point =>
      'ออลเมมเบอร์ ɔɔn mem-bə̂ə はポイント会員のこと。旅行中なら ไม่มี mâi mii で大丈夫。';

  @override
  String get loadTip_cashScan_head => 'タイのお会計で「スキャン？」と聞かれたら';

  @override
  String get loadTip_cashScan_thai =>
      'เงินสดหรือสแกน ngən sòt rʉ̌ʉ sà-kɛɛn 現金ですか？スキャンですか？\nเงินสด ngən sòt 現金で';

  @override
  String get loadTip_cashScan_point =>
      'สแกน sà-kɛɛn は、スマホで QR コードを読み取る支払いのことです。';

  @override
  String get loadTip_jepMai_head => 'タイマッサージの途中で聞かれるひとこと';

  @override
  String get loadTip_jepMai_thai =>
      'เจ็บไหม jèp mǎi 痛いですか？\nเบาๆ หน่อย bao bao nɔ̀i もう少しやさしく';

  @override
  String get loadTip_jepMai_point =>
      '平気なら ไม่เจ็บ mâi jèp（痛くない）。ちょうどいいときは พอดี phɔɔ dii。';

  @override
  String get loadTip_tomYam_head => 'トムヤムクンは「煮る・和える・エビ」';

  @override
  String get loadTip_tomYam_thai =>
      'ต้มยำกุ้ง tôm yam kûng\nต้ม tôm 煮る＋ยำ yam 和える＋กุ้ง kûng エビ';

  @override
  String get loadTip_tomYam_point =>
      '名前がそのまま作り方と具になっています。กุ้ง kûng を ไก่ kài（鶏）に替えれば、鶏のトムヤムです。';

  @override
  String get loadTip_kaphrao_head => 'ガパオは料理名ではなく、葉っぱの名前';

  @override
  String get loadTip_kaphrao_thai =>
      'กะเพรา kà-phrao＝ホーリーバジル\nผัดกะเพรา phàt kà-phrao＝ホーリーバジル炒め';

  @override
  String get loadTip_kaphrao_point =>
      'ผัด phàt は「炒める」。会話では กะเพรา kà-phrao だけでも、この炒め物を指します。';

  @override
  String get loadTip_khiaoWaan_head => 'グリーンカレーは、直訳すると「緑・甘い」カレー';

  @override
  String get loadTip_khiaoWaan_thai =>
      'แกงเขียวหวาน kɛɛng khǐao wǎan\nเขียว khǐao 緑＋หวาน wǎan 甘い';

  @override
  String get loadTip_khiaoWaan_point =>
      '「甘い」は味ではなく、やわらかい緑色のこと。甘口だと思って頼むと、辛くて驚くかもしれません。';

  @override
  String get loadTip_khaawManKai_head => 'カオマンガイは「脂・ご飯・鶏」';

  @override
  String get loadTip_khaawManKai_thai =>
      'ข้าวมันไก่ khâaw man kài\nข้าว khâaw ご飯＋มัน man 脂＋ไก่ kài 鶏';

  @override
  String get loadTip_khaawManKai_point =>
      'ข้าวมัน khâaw man は、脂のうまみで炊いたご飯のこと。名前の先頭は、鶏ではなくご飯です。';

  @override
  String get loadTip_somTam_head => 'ソムタムの名前に、パパイヤは入っていない';

  @override
  String get loadTip_somTam_thai => 'ส้มตำ sôm tam\nส้ม sôm 酸っぱい＋ตำ tam つく';

  @override
  String get loadTip_somTam_point =>
      '臼でトントンつく、酸っぱい料理という名前。青いパパイヤは มะละกอ má-lá-kɔɔ です。';

  @override
  String get loadTip_siiSoo_head => 'タイの「馬の耳に念仏」は、水牛に楽器を聴かせる';

  @override
  String get loadTip_siiSoo_thai => 'สีซอให้ควายฟัง\nsǐi sɔɔ hâi khwaai fang';

  @override
  String get loadTip_siiSoo_point =>
      'ซอ sɔɔ はタイの弦楽器、ควาย khwaai は水牛。言っても無駄という意味です。相手を見下す言い方なので、人に直接言わないように。';

  @override
  String get loadTip_khiiChaang_head => 'タイ語で「象に乗ってバッタを捕る」とは？';

  @override
  String get loadTip_khiiChaang_thai =>
      'ขี่ช้างจับตั๊กแตน\nkhìi cháang jàp ták-kà-tɛɛn';

  @override
  String get loadTip_khiiChaang_point =>
      '大きな手間をかけたのに、成果はほんの少しという意味。ช้าง cháang は象、ตั๊กแตน ták-kà-tɛɛn はバッタです。';

  @override
  String get loadTip_naamKhuen_head => '「チャンスを逃すな」は、タイ語だと「水が満ちたら急いで汲め」';

  @override
  String get loadTip_naamKhuen_thai =>
      'น้ำขึ้นให้รีบตัก\nnáam khʉ̂n hâi rîip tàk';

  @override
  String get loadTip_naamKhuen_point =>
      'น้ำขึ้น náam khʉ̂n は水かさが増えること、ตัก tàk は「汲む」。よい機会が来たら、すぐ動こうということわざです。';

  @override
  String get loadTip_kopKalaa_head => 'タイの「井の中の蛙」は、ココナッツの殻の中にいる';

  @override
  String get loadTip_kopKalaa_thai => 'กบในกะลา\nkòp nai kà-laa';

  @override
  String get loadTip_kopKalaa_point =>
      'กบ kòp はカエル、กะลา kà-laa はココナッツの殻。世間が狭いのに、よく知っているつもりの人のことです。';

  @override
  String get loadTip_plaaSoongMue_head => 'タイ語で「両手で魚を捕まえる」とは？';

  @override
  String get loadTip_plaaSoongMue_thai => 'จับปลาสองมือ\njàp plaa sɔ̌ɔng mʉʉ';

  @override
  String get loadTip_plaaSoongMue_point =>
      '一度に2つのことを追いかけるという意味。日本語の「二兎を追う」に近い言い方です。';

  @override
  String get loadTip_toneShift_head => '中子音の声調は、記号でこう変わる';

  @override
  String get loadTip_toneShift_thai =>
      '記号なし กิน kin 食べる → 平ら\n่ ไก่ kài 鶏 → 低い\n้ ต้ม tôm 煮る → 下がる\n๊ โต๊ะ tó 机 → 高い\n๋ จ๋า jǎa はーい → 上がる';

  @override
  String get loadTip_toneShift_point => '4つの記号がすべて使われるのは中子音だけ。';

  @override
  String get loadTip_toneShiftHigh_head => '高子音の声調は、記号でこう変わる';

  @override
  String get loadTip_toneShiftHigh_thai =>
      '記号なし ขา khǎa 脚 → 上がる\n่ ไข่ khài 卵 → 低い\n้ ข้าว khâaw ご飯 → 下がる\n-p・-t・-k で終わる สุข sùk 幸せ → 低い';

  @override
  String get loadTip_toneShiftHigh_point => '高子音に ๊ ๋ はほぼ付きません。';

  @override
  String get loadTip_toneShiftLow_head => '低子音の声調は、記号でこう変わる';

  @override
  String get loadTip_toneShiftLow_thai =>
      '記号なし มา maa 来る → 平ら\n่ พ่อ phɔ̂ɔ 父 → 下がる\n้ ม้า máa 馬 → 高い\n短母音＋-p・-t・-k รัก rák 愛 → 高い\n長母音＋-p・-t・-k มาก mâak とても → 下がる';

  @override
  String get loadTip_toneShiftLow_point => '同じ ่ でも、中子音なら低く、低子音なら下がる。';

  @override
  String get tipToneMark => '記号';

  @override
  String get tipToneExample => '例';

  @override
  String get tipToneResult => '声調';

  @override
  String tipWordExample(String thai, String reading, String meaning) {
    return '$thai（$reading＝$meaning）';
  }

  @override
  String tipGrammarExample(String thai, String meaning) {
    return '$thai（$meaning）';
  }

  @override
  String get errPurchaseStatusFailed => '購入状態の取得に失敗しました';

  @override
  String get errPurchaseGeneric => '購入エラーが発生しました';

  @override
  String get purchasePending => '購入の承認待ちです。承認後に反映されます';

  @override
  String get errSignInBeforePurchase => 'ログインしてから購入してください';

  @override
  String get errPurchaseVerificationFailed => '購入の検証に失敗しました';

  @override
  String get settingsVocabTest => '語彙力を測る';

  @override
  String get settingsVocabTestNever => 'まだ受けていません';

  @override
  String settingsVocabTestLast(String date) {
    return '前回 $date';
  }

  @override
  String get settingsVocabTestPremium => 'プレミアム限定';

  @override
  String get vocabTestTitle => '語彙力を測る';

  @override
  String get vocabTestIntroBody =>
      '単語の意味を4択で答えて、いまの語彙量を測ります。早ければ6問で終わり、途中でもやめられます。';

  @override
  String get vocabTestIntroNote => '結果は例文とクイズの難しさに反映されます。';

  @override
  String get vocabTestStart => 'はじめる';

  @override
  String get vocabTestQuestion => 'この単語の意味は？';

  @override
  String get vocabTestDontKnow => 'わからない';

  @override
  String get vocabTestQuit => 'ここで終える';

  @override
  String vocabTestProgress(int current) {
    return '$current 問目';
  }

  @override
  String get vocabTestResultTitle => 'いまの語彙量';

  @override
  String vocabTestResultVocab(int vocab) {
    return '約 $vocab 語';
  }

  @override
  String get vocabTestResultBody =>
      'この結果を出発点に、例文とクイズの難易度を合わせます。使ううちに実際の正誤で少しずつ動きます。';

  @override
  String vocabTestResultFreeCap(int vocab) {
    return 'フリープランでは、語彙スコアと例文の難しさは100語までです。このあとの学習ではスコアが100になり、そこから上がりません。プレミアムなら測定した$vocab語から始められます。';
  }

  @override
  String get vocabTestResultClose => '閉じる';

  @override
  String get vocabTestError => '語彙テストを実行できませんでした';

  @override
  String get vocabTestRetry => 'やり直す';

  @override
  String get vocabTestPremiumOnly => '語彙テストはプレミアム限定です';

  @override
  String get vocabTestLimitReached => '語彙テストを受けられる回数を使い切りました。日をおいてまたお試しください。';

  @override
  String get vocabTestSessionExpired => 'テストの途中の状態が見つかりません。もう一度はじめてください。';

  @override
  String get rankingTitle => '語彙ランキング';

  @override
  String get rankingSubtitle => '語彙スコアで他の学習者と比べる';

  @override
  String rankingBandScope(String band) {
    return '$band の中での順位';
  }

  @override
  String get rankingYourRank => 'あなたの順位';

  @override
  String rankingPosition(int rank) {
    return '$rank位';
  }

  @override
  String get rankingCapTiedNote => '上限に並んでいる人が多いため順位はつきません';

  @override
  String get rankingUnrankedHint => '例文を生成すると順位がつきます';

  @override
  String get rankingLoadFailed => 'ランキングを読み込めませんでした';

  @override
  String get rankingYou => 'あなた';

  @override
  String get rankingDistributionTitle => '語彙スコアの分布';

  @override
  String get rankingDistributionSubtitle => '帯ごとの人数。色つきがあなたの位置';

  @override
  String rankingPercentile(int percent) {
    return '上位$percent%';
  }

  @override
  String rankingBandOver(int min) {
    return '$min〜';
  }

  @override
  String rankingBandRange(int min, int max) {
    return '$min〜$max';
  }

  @override
  String rankingAnonymousName(String suffix) {
    return 'ユーザー$suffix';
  }

  @override
  String rankingFreeCapNote(int limit) {
    return '無料プランの語彙スコアは$limit語で上限です';
  }

  @override
  String get settingsRanking => 'ランキング';

  @override
  String get settingsRankingSubtitle => '語彙スコアで他の学習者と比べる';

  @override
  String get quickGuideTitle => 'このアプリの学習サイクル';

  @override
  String get quickGuideLead => '例文とクイズをくり返して、使える単語を増やしていきます。';

  @override
  String get quickGuideCycleRead => '例文を読む';

  @override
  String get quickGuideCycleReadHint => '音声と訳つき';

  @override
  String get quickGuideCycleCheckHint => '**単語の日本語訳を選ぶ**。1問だけ';

  @override
  String get quickGuideCycleSummaryHint => '**空欄のタイ語を選ぶ**。スコア更新';

  @override
  String get quickGuideStepRead => 'レベルに合った例文を読む';

  @override
  String get quickGuideOptSpeak => '声に出して声調をチェック';

  @override
  String get quickGuideOptSpelling => '単語をタップして綴りを確認';

  @override
  String get quickGuideStepCheck => '例文ごとに確認クイズ';

  @override
  String quickGuideOptReview(String tab) {
    return '出会った単語は「$tab」タブで見返せる';
  }

  @override
  String get quickGuideStepQuiz => 'まとめクイズでスコアを更新';

  @override
  String get quickGuideNextSentences => 'スコアアップで新しい単語が登場';

  @override
  String get quickGuideOptSummaryEvery => '数文読むごとに出てくる';

  @override
  String get guideTitle => '使い方ガイド';

  @override
  String get guideSettingsSubtitle => 'アプリの使い方をひと通り確認';

  @override
  String get guideSkip => 'スキップ';

  @override
  String get quickGuideStartLearning => '学習をはじめる';

  @override
  String get guideStart => '語彙力を測る';

  @override
  String get guideClose => '閉じる';

  @override
  String get guideLead => '基本の使い方をまとめました。設定からいつでも読み返せます。';

  @override
  String get guideFigureCardThai => 'タイ文字';

  @override
  String get guideFigureCardPronunciation => '読み方';

  @override
  String get guideFigureCardTranslation => '日本語訳';

  @override
  String get guideFigureCardTranslationSample => '私はコーヒーが好きです';

  @override
  String get guideFigureCardTargetWord => '金色＝学習単語';

  @override
  String get guideChapterOverview => '概要';

  @override
  String get guideChapterRoles => 'それぞれの機能の役割';

  @override
  String get guideChapterHowTo => '操作のしかた';

  @override
  String get guideRoleSentenceTitle => '例文';

  @override
  String get guideRoleSentenceBody =>
      '詳細画面で単語の使い方を確認できます。使う場面と一緒に覚えると、記憶に残りやすくなります。';

  @override
  String get guideRoleSoundTitle => '発音練習';

  @override
  String get guideRoleSoundBody => '自分の発音や声調をお手本と比べられます。タイ語は声調で意味が変わります。';

  @override
  String get guideRoleQuizTitle => 'クイズ';

  @override
  String get guideRoleQuizCheck => '確認クイズ：例文ごとに、学習単語の意味を選びます。';

  @override
  String get guideRoleQuizSummary => 'まとめクイズ：例文最大5つごとに、下線部に入る単語を選びます。';

  @override
  String get guideRoleQuizSpelling =>
      '綴りクイズ：語彙測定の結果が100語未満の場合に出ます。学習単語の読みと意味から正しい綴りを選びます。一度正解した単語は、以後は穴埋めや並び替えなど別の形式で出題されます。間違えたときは「タイ文字について詳しく学ぶ」からタイ文字ガイドを開けます。';

  @override
  String get guideRoleReviewTitle => '復習';

  @override
  String get guideRoleReviewBody =>
      '出会った単語の覚え具合を確認できます。ゲージが少ない単語は、まとめクイズで優先して出題されます。';

  @override
  String get guideRoleScoreTitle => '語彙スコア';

  @override
  String get guideRoleScoreBody => '語彙測定テストとまとめクイズの結果から推定した、現在の語彙量です。';

  @override
  String get guideRoleVocabTestTitle => '語彙測定テスト';

  @override
  String get guideRoleVocabTestBody =>
      '4択で現在の語彙量を測り、例文とクイズの難易度を決めます。設定から月1回まで受け直せます。';

  @override
  String get guideRoleRankingTitle => 'ランキング';

  @override
  String get guideRoleRankingBody => '語彙スコアによる順位を確認できます。表示名は自動で割り当てられます。';

  @override
  String get guideRoleTopicTitle => 'テーマ';

  @override
  String get guideRoleTopicBody => '祭り・寺院での作法・BLドラマなどを通して、タイ語と文化を学べます。';

  @override
  String get guideRoleNotificationTitle => '学習のお知らせ';

  @override
  String get guideRoleNotificationBody =>
      '決めた時刻に新しい例文セットが届きます。しばらくアプリを開かないと通知の間隔が少しずつ広がり、最後は止まります。アプリを開けば毎日の通知に戻ります。';

  @override
  String get guideRolePremiumTitle => '無料版とプレミアム';

  @override
  String get guideRolePremiumBody =>
      '無料版でも毎日学べ、お手本音声は何度でも再生できます。プレミアムは例文・発音採点・語彙スコアが無制限で、テーマも選べます。';

  @override
  String get guidePlanColFree => '無料版';

  @override
  String get guidePlanColPremium => 'プレミアム';

  @override
  String get guidePlanRowSentences => '1日の例文';

  @override
  String get guidePlanRowTopic => '例文テーマ';

  @override
  String get guidePlanRowVocab => '語彙スコア';

  @override
  String get guidePlanSentencesUnlimited => '無制限';

  @override
  String guidePlanSentences(int count) {
    return '$countセット';
  }

  @override
  String get guidePlanTopicFree => 'おまかせ';

  @override
  String get guidePlanTopicPremium => '選べる';

  @override
  String guidePlanVocabFree(int count) {
    return '$count語';
  }

  @override
  String get guidePlanVocabUnlimited => '上限なし';

  @override
  String get guidePlanRowPronunciation => '1日の発音採点';

  @override
  String guidePlanPronunciationFree(int count) {
    return '$count回';
  }

  @override
  String get guidePlanPronunciationUnlimited => '無制限';

  @override
  String get guideHowSentenceTitle => '今日の例文を読む';

  @override
  String get guideHowSentenceStep1 =>
      '学習タブに、その日の例文が表示されます。例文は最大5つで1セットです。上部で進み具合を確認できます。';

  @override
  String get guideHowSentenceStep3 => '金色の語が学習単語です。クイズでここが問われます。';

  @override
  String get guideHowSentenceStep4 => '例文カードをタップすると詳細画面が開きます。';

  @override
  String get guideHowDetailTitle => '詳細画面';

  @override
  String get guideHowDetailLead =>
      '詳細画面では、例文の場面・文体・綴り・声調を確認できます。複数の手がかりと結びつけると、単語が記憶に残りやすくなります。';

  @override
  String get guideHowSoundTitle => '聞く・声に出す';

  @override
  String get guideHowSoundStep1 => '「お手本を聞く」で、例文をループ再生します。';

  @override
  String get guideHowSoundStep2 =>
      '詳細画面の「発音練習」で「押したまま話す」を長押しし、表示された読み方を見ながら例文を声に出します。タイ文字がまだ読めなくても大丈夫です。その場で声調を判定できます。';

  @override
  String get guideHowSoundStep3 =>
      '各語の声調が合っていれば緑、惜しければ橙、違っていれば赤で表示されます。語をタップすると、お手本との声の高さの違いと直し方を確認できます。';

  @override
  String get guideHowQuizTitle => '確認クイズを解く';

  @override
  String get guideHowQuizStep1 => '画面下の「確認クイズを解く」から進みます。';

  @override
  String get guideHowQuizStep2 => '直前の例文にある金色の語の意味を、4択で選びます。';

  @override
  String get guideHowQuizStep3 => '回答後に、単語の意味と使い方を確認できます。';

  @override
  String get guideHowQuizStep4 => '結果画面から次の例文へ進みます。セットの最後の例文のあとは「まとめクイズ」です。';

  @override
  String get guideHowReviewQuizTitle => 'まとめクイズを解く';

  @override
  String get guideHowReviewQuizStep1 =>
      '1セット（最大5つ）の例文を学ぶごとに、穴埋めや並び替えなどの問題が出ます。';

  @override
  String get guideHowReviewQuizStep2 =>
      '語彙スコア前後の単語を中心に、前日・3日前・1週間前などに学んだ単語や苦手な単語も出ます。';

  @override
  String get guideHowReviewQuizStep3 =>
      'ヒントは1回目に発音、2回目に訳が出ます。使わずに正解すると、語彙スコアが伸びやすくなります。';

  @override
  String get guideHowReviewQuizStep4 => '迷ったら「例文を確認」で例文に戻れます。';

  @override
  String get guideHowReviewQuizStep5 => '答えをもとに、語彙スコアと次の例文の難しさが調整されます。';

  @override
  String get guideHowReviewQuizStep6 => '単語が「覚えた」に入るとカードでお知らせします。復習タブで確認できます。';

  @override
  String get guideHowHistoryTitle => '復習タブで単語を振り返る';

  @override
  String get guideHowHistoryStep1 =>
      '復習タブには、出会った単語が語彙ランクの大きい順に並びます。語彙スコアとクイズ出題範囲の目安も表示されます。';

  @override
  String get guideHowHistoryStep2 => 'ゲージは覚え具合です。上部で「見ただけ」「覚えかけ」「覚えた」に絞り込めます。';

  @override
  String get guideHowHistoryStep3 => '単語をタップすると例文の一覧が、例文をタップすると詳細画面が開きます。';

  @override
  String get guideHowHistoryStep4 => '全例文の検索・お気に入り・削除は、右上のアイコンから行えます。';

  @override
  String get guideHowNotifyTitle => '通知を設定する';

  @override
  String get guideHowNotifyStep1 =>
      '設定の「毎日の例文通知」で、通知の時刻を確認できます。スイッチでオン・オフ、時刻をタップすると変更できます。';

  @override
  String get guideHowNotifyStep2 =>
      '無料版は1日1回、プレミアムは1日3回まで設定できます。通知ごとに新しい例文セットが届きます。';

  @override
  String get guideHowNotifyStep3 => '通知を開かなくても、アプリを開けば届いた例文セットが学習タブに表示されます。';

  @override
  String get guideHowNotifyStep4 => '次の通知までに1本も読まなかった例文セットは、新しいものに入れ替わります。';

  @override
  String get guideHowNotifyStep5 =>
      '届かないときは、端末の設定で通知が許可されているか確認してください。無料版では、通知の前にその日の例文セットをすべて学んだ日は届きません。';

  @override
  String get guideHowSettingsTitle => '設定でできること';

  @override
  String get guideHowSettingsStep1 => '通知時刻・表示フォント・訳と解説の言語を変更できます。';

  @override
  String get guideHowSettingsStep2 => '次の例文のテーマを選び、ランキングを開くこともできます。';

  @override
  String get guideHowSettingsStep3 => 'このガイドは設定の「使い方ガイド」からいつでも開けます。';

  @override
  String get guideChapterTips => '学習のコツ';

  @override
  String get guideTipsTitle => '続けるためのコツ';

  @override
  String get guideTipsRepeat =>
      'クイズは間違えても大丈夫です。例文を丸ごと覚えなくても、学習単語を何度も見るうちに自然と語彙が増えていきます。';

  @override
  String get guideTipsScript =>
      'タイ文字は、まず単語全体の形をつかめれば十分です。見慣れてきたら、子音・母音・声調記号を少しずつ見分けていきましょう。';

  @override
  String get guideTipsSpeak => '覚えた単語や例文を、会話で使ってみましょう。声に出すほど身につきます。';

  @override
  String get settingsWordOrderGuide => '語順ガイド';

  @override
  String get settingsWordOrderGuideSubtitle => 'タイ語の語の並び方を学ぶ';

  @override
  String get wordOrderLearnMore => '語順について詳しく学ぶ';

  @override
  String get thaiScriptLearnMore => 'タイ文字について詳しく学ぶ';

  @override
  String get wordOrderGuideTitle => 'タイ語の語順ガイド';

  @override
  String get wordOrderGuideHeading => 'タイ語の語順のきまり';

  @override
  String get wordOrderGuideIntro =>
      '並び替え問題で迷ったときの手がかりです。タイ語は、話題を先に出し、動詞を目的語の前に、説明する語を後ろに置くのが基本です。';

  @override
  String get wordOrderRule1Title => '話題（〜は）を文の最初に置く';

  @override
  String get wordOrderRule1Body =>
      '何について話すかを先に出し、その後で説明します。日本語の「〜は」に近い並びです。話題になりやすいのは、場所や นี้・นั้น（この・その）が付いた名詞です。';

  @override
  String get wordOrderRule2Title => '特定した物を話題にして前に出す';

  @override
  String get wordOrderRule2Body =>
      'นี้・นั้น で特定した、すでに話に出ている物は、文頭に出して「それについて」述べることがあります。';

  @override
  String get wordOrderRule3Title => '話題の後は「だれが → する → 何を」';

  @override
  String get wordOrderRule3Body => '動詞は目的語より前に来ます。日本語と逆です。';

  @override
  String get wordOrderRule4Title => '名詞を説明する語は後ろ';

  @override
  String get wordOrderRule4Body => '形容詞は名詞の後ろ。「〜の」も持ち主が後ろです。';

  @override
  String get wordOrderRule5Title => '数える・指すときは「名詞 → 数 → 類別詞 → この」';

  @override
  String get wordOrderRule5Body => '数は名詞の後ろに、類別詞（数える単位）と一緒に付けます。「この」はさらに後ろです。';

  @override
  String get wordOrderRule6Title => '否定の ไม่ は、打ち消したい語句の前';

  @override
  String get wordOrderRule6Body => 'ไม่ は打ち消したい語句のすぐ前に置きます。';

  @override
  String get wordOrderRule7Title => '疑問詞は答えが入る場所にそのまま';

  @override
  String get wordOrderRule7Body =>
      '疑問詞は、答えが入る場所にそのまま置きます。ただし ทำไม（なぜ）は文頭にもよく来ます。はい・いいえの質問は述語の後ろに ไหม を付けます（丁寧の語尾はさらに後ろ）。';

  @override
  String get wordOrderRule8Title => 'いつのことかを表す語（จะ・แล้ว など）';

  @override
  String get wordOrderRule8Body =>
      'จะ（これから〜する）・กำลัง（〜している）・เคย（〜したことがある）は動詞の前。แล้ว（もう〜した）は動詞と目的語の後ろです。';

  @override
  String get wordOrderRule9Title => '時を表す語は文頭か文末、場所は動詞の後ろ';

  @override
  String get wordOrderRule9Body => '時を表す語は文頭か文末。場所は動詞の後ろに置きます。';

  @override
  String get wordOrderRule10Title => '丁寧の語尾は一番最後';

  @override
  String get wordOrderRule10Body =>
      '男性は ครับ。女性はふつう ค่ะ、質問では คะ。ไหม・แล้ว や、นะ（〜ね）・เลย・ด้วย などの文末の語よりも後ろに付きます。นะ の後の女性の語尾は คะ（นะคะ）です。';

  @override
  String get wordOrderTipsTitle => '並び替えのコツ';

  @override
  String get wordOrderTipsBody =>
      '場所や「この〇〇」が文全体の話題なら、文頭に置く\n動作・状態を表す語を探す。「だれが」はその前、「何を」「どこへ」はその後ろ\n説明する語・数・นี้・มาก は、説明される語の後ろ\nกับ・ใน などは名詞の前、อยาก・ต้อง は動詞の前\nไหม・แล้ว・นะ・ครับ/ค่ะ/คะ は最後のほう';

  @override
  String get wordOrderEx1aGloss => 'ツアー|この|人|多い';

  @override
  String get wordOrderEx1aMeaning => 'このツアーは人が多い';

  @override
  String get wordOrderEx1bGloss => '空港|人|多い';

  @override
  String get wordOrderEx1bMeaning => '空港は人が多い';

  @override
  String get wordOrderRule1Note => '話題と同じものを、後ろで「彼ら」などと言い直さないのが自然です。';

  @override
  String get wordOrderEx2aGloss => '報告書|この|明日|使う|できる|？';

  @override
  String get wordOrderEx2aMeaning => 'この報告書、明日使える？';

  @override
  String get wordOrderEx3aGloss => '私|食べる|ご飯';

  @override
  String get wordOrderEx3aMeaning => '私はご飯を食べる';

  @override
  String get wordOrderRule3Note => '分かりきった「だれが」「何を」はよく省かれます。';

  @override
  String get wordOrderEx4aGloss => '家|大きい';

  @override
  String get wordOrderEx4aMeaning => '大きい家';

  @override
  String get wordOrderEx4bGloss => '家|〜の|私';

  @override
  String get wordOrderEx4bMeaning => '私の家';

  @override
  String get wordOrderRule4Note =>
      'บ้านใหญ่ は「家は大きい」という文にもなります。形容詞はそのまま述語になり、เป็น は要りません。ของ は省くこともあります。';

  @override
  String get wordOrderEx5aGloss => '猫|2|匹';

  @override
  String get wordOrderEx5aMeaning => '猫2匹';

  @override
  String get wordOrderEx5bGloss => '猫|2|匹|この';

  @override
  String get wordOrderEx5bMeaning => 'この2匹の猫';

  @override
  String get wordOrderEx6aGloss => '私|〜ない|食べる|辛い';

  @override
  String get wordOrderEx6aMeaning => '私は辛いものを食べない';

  @override
  String get wordOrderEx6bGloss => '私|〜しなかった|行く';

  @override
  String get wordOrderEx6bMeaning => '私は行かなかった';

  @override
  String get wordOrderEx6cGloss => '行く|できない';

  @override
  String get wordOrderEx6cMeaning => '行けない';

  @override
  String get wordOrderRule6Note =>
      'ไม่ได้＋動詞は「実際には〜しなかった・していない」。「〜できない」の ไม่ได้ は動詞の後ろです。';

  @override
  String get wordOrderEx7aGloss => 'あなた|食べる|何';

  @override
  String get wordOrderEx7aMeaning => '何を食べる？';

  @override
  String get wordOrderEx7bGloss => '行く|どこ';

  @override
  String get wordOrderEx7bMeaning => 'どこへ行く？';

  @override
  String get wordOrderEx7cGloss => '食べる|？';

  @override
  String get wordOrderEx7cMeaning => '食べる？';

  @override
  String get wordOrderEx8aGloss => '私|〜する予定|行く';

  @override
  String get wordOrderEx8aMeaning => '私は行きます';

  @override
  String get wordOrderEx8bGloss => '食べる|ご飯|もう〜した';

  @override
  String get wordOrderEx8bMeaning => 'もうご飯を食べた';

  @override
  String get wordOrderEx9aGloss => '明日|私|〜する予定|行く|チェンマイ';

  @override
  String get wordOrderEx9aMeaning => '明日、チェンマイへ行きます';

  @override
  String get wordOrderEx9bGloss => '私|働く|〜で|バンコク';

  @override
  String get wordOrderEx9bMeaning => '私はバンコクで働いています';

  @override
  String get wordOrderEx10aGloss => '食べる|？|丁寧（女性）';

  @override
  String get wordOrderEx10aMeaning => '食べますか？';

  @override
  String get wordOrderEx10bGloss => '食べる|もう〜した|丁寧（女性）';

  @override
  String get wordOrderEx10bMeaning => 'もう食べました';

  @override
  String get wordOrderRule5Note =>
      'แมวตัวหนึ่ง のように類別詞の後ろに หนึ่ง を置くと、「ある猫」という意味になります。';

  @override
  String get wordOrderEx10cGloss => 'おいしい|〜ね|丁寧（女性）';

  @override
  String get wordOrderEx10cMeaning => 'おいしいですね';

  @override
  String get wordOrderRule11Title => '文で説明するときは「名詞 → ที่ → 説明」';

  @override
  String get wordOrderRule11Body =>
      '「私が好きな店」のように文で名詞を説明するときも、説明は後ろです。名詞の後に ที่ を置き、その後ろに説明を続けるのが基本です。';

  @override
  String get wordOrderEx11aGloss => '店|（つなぐ語）|私|好き';

  @override
  String get wordOrderEx11aMeaning => '私が好きな店';

  @override
  String get wordOrderRule12Title => '「〜と」「〜の上に」などは名詞の前';

  @override
  String get wordOrderRule12Body =>
      'กับ（〜と）・ใน（〜の中で）・บน（〜の上に）・ให้（〜に）・ที่（〜で）は名詞の前に置きます。日本語の「〜と」「〜で」とは逆です。';

  @override
  String get wordOrderEx12aGloss => '私|行く|〜と|友達';

  @override
  String get wordOrderEx12aMeaning => '私は友達と行く';

  @override
  String get wordOrderEx12bGloss => '猫|いる|〜の上|机';

  @override
  String get wordOrderEx12bMeaning => '猫は机の上にいる';

  @override
  String get wordOrderRule13Title => '「とても」「少し」は後ろ';

  @override
  String get wordOrderRule13Body =>
      'มาก（とても）・จริงๆ（本当に）・นิดหน่อย（少し）は、形容詞や動詞の後ろに置きます。日本語と逆です。';

  @override
  String get wordOrderEx13aGloss => '料理|この|おいしい|とても';

  @override
  String get wordOrderEx13aMeaning => 'この料理はとてもおいしい';

  @override
  String get wordOrderRule14Title => '比べるときは「形容詞 → กว่า → 相手」';

  @override
  String get wordOrderRule14Body =>
      '「AはBより〜」は「A＋形容詞＋กว่า＋B」。「一番〜」は形容詞の後ろに ที่สุด を付けます。';

  @override
  String get wordOrderEx14aGloss => '今日|暑い|〜より|昨日';

  @override
  String get wordOrderEx14aMeaning => '今日は昨日より暑い';

  @override
  String get wordOrderEx14bGloss => 'もの|この|良い|一番';

  @override
  String get wordOrderEx14bMeaning => 'これが一番いい';

  @override
  String get wordOrderRule15Title => '「〜したい」は動詞の前、「できる」は後ろ';

  @override
  String get wordOrderRule15Body =>
      'อยาก（〜したい）・ต้อง（〜しなければ）・ควร（〜したほうがいい）は動詞の前。ได้（できる）は動詞と目的語の後ろです。';

  @override
  String get wordOrderEx15aGloss => '私|〜したい|食べる|ソムタム';

  @override
  String get wordOrderEx15aMeaning => '私はソムタムを食べたい';

  @override
  String get wordOrderEx15bGloss => '私|話す|タイ語|できる';

  @override
  String get wordOrderEx15bMeaning => '私はタイ語を話せる';

  @override
  String get wordOrderRule16Title => '動詞はそのまま続けて並べる';

  @override
  String get wordOrderRule16Body =>
      '動詞を続けると、目的（ไป + ซื้อ + ของ）・順序（อาบน้ำ + นอน）・方法（เดิน + กลับ + บ้าน）を表せます。基本は意味の流れに沿って並べます。';

  @override
  String get wordOrderEx16aGloss => '私|行く|買う|物';

  @override
  String get wordOrderEx16aMeaning => '私は買い物に行く';

  @override
  String get wordOrderEx16bGloss => '取る|水|来る';

  @override
  String get wordOrderEx16bMeaning => '水を持ってくる';

  @override
  String get wordOrderEx16cGloss => '歩く|戻る|家';

  @override
  String get wordOrderEx16cMeaning => '歩いて家に帰る';

  @override
  String get wordOrderRule17Title => '後ろの動詞で結果・続きを表す';

  @override
  String get wordOrderRule17Body =>
      '動詞の後ろに หมด（すべて〜する）・เสร็จ（〜し終える）を置くと、動作の結果を表します。ต่อ（続ける）なら、その動作を続ける意味です。';

  @override
  String get wordOrderEx17aGloss => '食べる|なくなる';

  @override
  String get wordOrderEx17aMeaning => '全部食べる';

  @override
  String get wordOrderEx17bGloss => '食べる|終わる';

  @override
  String get wordOrderEx17bMeaning => '食べ終わる';

  @override
  String get wordOrderEx17cGloss => '食べる|続ける';

  @override
  String get wordOrderEx17cMeaning => '食べ続ける';

  @override
  String get wordOrderRule18Title => '同じ動詞を重ねる（ๆ）';

  @override
  String get wordOrderRule18Body =>
      'ๆ は直前の語を繰り返す記号です。動詞を重ねると、軽く（ลองๆ ดู）・〜たり〜たり（เดินๆ หยุดๆ）・なんとなくやしばらく（ดูๆ ไปก่อน）を表せます。';

  @override
  String get wordOrderEx18aGloss => 'ちょっと試す|みる';

  @override
  String get wordOrderEx18aMeaning => 'ちょっと試してみる';

  @override
  String get wordOrderEx18bGloss => '歩いたり|止まったり';

  @override
  String get wordOrderEx18bMeaning => '歩いたり止まったりする';

  @override
  String get wordOrderEx18cGloss => 'しばらく見る|〜していく|ひとまず';

  @override
  String get wordOrderEx18cMeaning => 'とりあえず様子を見る';

  @override
  String get wordOrderRule18Note =>
      '動詞以外も重ねます。เร็วๆ（速く）・บ่อยๆ（よく）のほか、名詞では เด็กๆ（子どもたち）などがあります。';

  @override
  String get thaiScriptGuideTitle => 'タイ文字ガイド';

  @override
  String get thaiScriptGuideHeading => 'タイ文字を部品に分けて読む';

  @override
  String get thaiScriptGuideIntro =>
      '全部を暗記しなくても大丈夫です。よく出る子音と母音から、単語の中で見つけられるようになりましょう。札を押すと音を聞けます。';

  @override
  String get thaiScriptBasicsTitle => '1. タイ文字のしくみ';

  @override
  String get thaiScriptBasicsBody =>
      '1つの音節は、主に子音字＋母音記号＋声調記号でできています。末子音が付くこともあります。';

  @override
  String get thaiScriptBasicsDirection =>
      '文は左から右へ読みます。英語のように単語ごとにはスペースを空けず、文やまとまりの切れ目で空けます。';

  @override
  String get thaiScriptBasicsVowelPosition =>
      '母音記号は子音の後ろだけでなく、前・上・下、または子音を囲む位置に付きます。書く位置と、読む音の順番は同じとは限りません。';

  @override
  String get thaiScriptConsonantsTitle => '2. よく使う子音';

  @override
  String get thaiScriptConsonantsBody =>
      '大きな字が子音字、その下が字の名前です。「頭」は音節の最初、「末」は最後に来たときの音。高・中・低のクラスは声調を決める手がかりです。札を押して字の名前を聞けます。';

  @override
  String get thaiScriptConsonantCarrierNote =>
      'อ は音を持たない子音です。母音だけの音を書くとき、母音記号を付ける台になります（อา＝aa、อิ＝i）。';

  @override
  String thaiScriptConsonantSounds(String initial, String finalSound) {
    return '頭 $initial・末 $finalSound';
  }

  @override
  String get thaiScriptVowelsTitle => '3. 母音記号の位置と長さ';

  @override
  String get thaiScriptVowelsBody =>
      'อ を子音の代わりの台にして、記号の位置を見ます。母音には短い音と長い音があり、長さが違うと別の語になります。';

  @override
  String get thaiScriptVowelPositions => '子音の前|子音の後ろ|子音の上|子音の下|子音を囲む';

  @override
  String get thaiScriptVowelPairsTitle => '短母音と長母音';

  @override
  String get thaiScriptVowelPairsBody =>
      '読みで同じ母音が2つ並ぶものは、長く伸ばします。短い形では ะ が付いたり、単語の中で形が変わったりします。';

  @override
  String get thaiScriptVowelChangeTitle => '末子音が付くと形が変わる母音';

  @override
  String get thaiScriptVowelChangeBody =>
      '後ろに子音（末子音）が付くと、母音の記号が別の形になったり、消えたりします。';

  @override
  String get thaiScriptVowelChangeNotes =>
      'ะ が上の ั になる|母音の記号が消える|ะ が消え、上に ็ が付く|ะ が消え、上に ็ が付く|ั が消える|後ろの อ が上の ิ になる|ย で終わると อ が消える|後ろの อ が消える|ร で終わると อ が消える|็ と อ の形になる（主に外来語）|รร の後ろに子音がなければ an、あれば a と読む';

  @override
  String get thaiScriptHiddenVowelTitle => '書かれない母音と例外';

  @override
  String get thaiScriptHiddenVowelBody =>
      '母音の記号がなくても、短い a を補って読む語があります。記号どおりに読まない語もあります。';

  @override
  String get thaiScriptHiddenVowelNotes =>
      'ส の後ろに短い a を補って読む|ข の後ろに短い a を補って読む|็ が付くが、例外として長く読む';

  @override
  String get thaiScriptToneMarksTitle => '4. 声調記号';

  @override
  String get thaiScriptToneMarksBody =>
      '子音の上に付く4つの記号です。記号そのものが声の上げ下げを直接表すのではなく、子音クラスとの組み合わせで声調が決まります。';

  @override
  String get thaiScriptToneRule =>
      '声調は、子音クラス（高・中・低）×声調記号×音節の種類（母音の長短・末子音）から決まります。記号がない音節にも声調があります。';

  @override
  String get thaiScriptOpenToneGuide => '声調の決まり方を詳しく見る';

  @override
  String get thaiScriptToneGuideNote =>
      'まずは声調記号を見つけられれば十分です。組み合わせの表は声調ガイドで確認できます。';

  @override
  String get thaiScriptWordsTitle => '5. 単語を分解して読む';

  @override
  String get thaiScriptWordsBody =>
      '書かれた順ではなく、子音・母音・声調記号を探します。同じ色の札が同じ役割です。単語を押すと音を聞けます。';

  @override
  String get thaiScriptWordMeanings => '〜ない|良い|私たち・私|食べる|来る';

  @override
  String get thaiScriptConsonantLabel => '子音';

  @override
  String get thaiScriptFinalConsonantLabel => '末子音';

  @override
  String get thaiScriptVowelLabel => '母音';

  @override
  String get thaiScriptToneMarkLabel => '声調記号';

  @override
  String get pronGuideTitle => 'タイ語の発音ガイド';

  @override
  String get pronGuideHeading => 'タイ語の発音のポイント';

  @override
  String get pronGuideIntro =>
      'アプリの読みは、ローマ字に記号を足した表記です。日本語にない音の区別を、読みの記号と一緒に押さえましょう。声調は「声調ガイド」で説明しています。';

  @override
  String get pronSymbolsTitle => '読みの記号';

  @override
  String get pronSymbolsBody => '日本語のローマ字と読み方が違うものだけをまとめました。';

  @override
  String get pronSymbolsDescs =>
      'ɛ は口を大きく開けた「エ」、ɔ は口を丸く大きく開けた「オ」|日本語より口をすぼめて言う「オ」「ウ」|口を「イ」の形にして言う「ウ」|口を半開きにした、力の抜けた「ウ」と「ア」の間|同じ母音が2つ並んだら長くのばす|k は息を出さない「カ」（「ガ」に近く聞こえる）、kh は息を強く出す「カ」|h が付くと息を強く出す。t・p は息を出さない|鼻に抜く「ン」。語頭にも来る|声調。記号なしは平ら、à 低い、â 下がる、á 高い、ǎ 上がる';

  @override
  String get pronAspTitle => '息を出す音・出さない音';

  @override
  String get pronAspBody =>
      'kh・th・ph・ch は息を強く出し、k・t・p・j は息を出さずに言います。日本語では区別しませんが、タイ語では別の語になります。';

  @override
  String get pronAspMeanings => '鶏|卵|目|塗る|投げる|連れて行く';

  @override
  String get pronAspNote =>
      '口の前に手をかざして言ってみましょう。kh・th・ph で息が当たり、k・t・p で当たらなければ区別できています。';

  @override
  String get pronLengthTitle => '長い母音・短い母音';

  @override
  String get pronLengthBody =>
      'aa・ii のように同じ母音が2つ並んだ読みは長くのばします。長さが違うだけで別の語になります。';

  @override
  String get pronLengthMeanings => '入る|ご飯|彼|白い';

  @override
  String get pronVowelTitle => '似た母音を区別する';

  @override
  String get pronVowelBody =>
      'e と ɛ、o と ɔ、u と ʉ は日本語ではどちらも同じ音に聞こえます。ɛ・ɔ は口を大きく開け、ʉ は口を「イ」の形にして「ウ」と言います。';

  @override
  String get pronVowelMeanings => '子ども|日差し|机|部屋|見る|手|お金|歩く';

  @override
  String get pronFinalTitle => '語末の k・t・p は音を出さない';

  @override
  String get pronFinalBody =>
      '語末の k・t・p は口の形だけ作って止め、「ク・ト・プ」とは言いません。n と ng も区別します。';

  @override
  String get pronFinalMeanings => '鳥|車|〜と|皿|薄い';

  @override
  String get pronFinalNote => 'タイ文字では、語末の ด・ส・ช なども t、บ・พ なども p の音になります。';

  @override
  String get pronCasualTitle => '会話での崩れ';

  @override
  String get pronCasualBody =>
      '会話では読みどおりに言わないことがよくあります。r が l になる、子音が2つ続くと後ろが落ちる、声調が変わる、などです。';

  @override
  String get pronCasualMeanings => '愛する|丁寧（男性）|〜か？|私（女性）';

  @override
  String get pronCasualNote => '聞いて分かれば十分です。無理に真似する必要はありません。';

  @override
  String get guideRoleQuizWordOrder =>
      '並び替えクイズ：まとめクイズの一部で、例文の4つの語を正しい順に並べます。解答後の「語順について詳しく学ぶ」から語順ガイドを開けます。';

  @override
  String get guideHowSettingsGuides =>
      '「タイ文字ガイド」「発音ガイド」「声調ガイド」「語順ガイド」で、文字・読み・声調・語順のきまりを読み返せます。';

  @override
  String streakChipDays(int count) {
    return '$count日';
  }

  @override
  String streakTitle(int count) {
    return '例文 $count日継続';
  }

  @override
  String streakBurstDays(int count) {
    return '$count日';
  }

  @override
  String streakBurstWeeks(int count) {
    return '$count週間';
  }

  @override
  String get streakBurstMonth => '1か月';

  @override
  String get streakBurstDay1 => '最高のスタート！';

  @override
  String get streakBurstDay2 => '今日もできた！';

  @override
  String get streakBurstDay3 => '3日連続、すごい！';

  @override
  String get streakBurstBack => 'おかえりなさい！';

  @override
  String get streakBurstKeep => 'その調子！';

  @override
  String get streakBurstHabit => 'いい習慣になってきた！';

  @override
  String get streakBurstHabitSolid => 'もう立派な習慣！';

  @override
  String get streakBurstBuilt => '積み重ねがすごい！';

  @override
  String get streakBurstRecord => 'ものすごい記録！';

  @override
  String get streakBurstLegend => '伝説はまだ続く！';

  @override
  String get streakPraiseWell => 'よくできたね';

  @override
  String get streakPraiseGreat => 'すごいね';

  @override
  String get streakPraiseAwesome => '最高！';

  @override
  String get streakPraiseSuper => '最高すぎる！';

  @override
  String get streakPraiseAmazing => 'とびきりすごい！';

  @override
  String get streakPraiseExcellent => '本当に素晴らしい！';

  @override
  String get streakPraiseRare => '並じゃない！';

  @override
  String get streakPraiseGodTier => '神レベルにすごい！';

  @override
  String get streakPraiseLegend => 'もう伝説！';

  @override
  String get streakRestart => '1本作ると再スタート';

  @override
  String get streakStart => '今日の1本で記録を始めよう';

  @override
  String streakBest(int count) {
    return '最長 $count日';
  }

  @override
  String streakNextMilestone(int count, int target) {
    return '$target日まで あと$count日';
  }

  @override
  String get streakRescuePending => '今日の昼の12時までに1問解くと、継続記録がつながります';

  @override
  String get streakRescueNoticeTitle => '継続記録、まだ間に合います！';

  @override
  String streakRescueNoticeBody(int count) {
    return '$count日の継続記録を守るなら、今日の昼の12時までに1問でOK';
  }

  @override
  String get streakRescueChannelName => '継続記録のお知らせ';

  @override
  String get streakRescueChannelDescription => '1日休んだとき、継続記録をつなげる期限をお知らせします';

  @override
  String get streakToday => '今日';

  @override
  String get streakWeekdayLetters => '月火水木金土日';

  @override
  String get detailGuideTitle => 'この画面でできること';

  @override
  String get detailGuideWords => '単語をタップして声調ルールを見る';

  @override
  String get detailGuideWordsHint => 'なぜこの声調になるのかを、文字の組み合わせから解説';

  @override
  String get detailGuideUsage => '使い方を読む';

  @override
  String get detailGuideUsageHint => 'どんな場面で使うか、文体や文化の背景がわかる';

  @override
  String get detailGuideBackToQuiz => '学習に戻って確認クイズを解く';

  @override
  String get vocabAllSentences => 'すべての例文';

  @override
  String get vocabGuideTitle => '復習のしかた';

  @override
  String get vocabGuideMeaning => '各円グラフは単語の覚え具合';

  @override
  String get vocabGuideMeaningHint => 'クイズの結果で増減します';

  @override
  String get vocabGuideQuiz => 'まとめクイズに向けて復習';

  @override
  String get vocabGuideQuizHint => 'まだ覚えていない単語から出題します';

  @override
  String get vocabGuideRangeHint => '「クイズに出やすい単語」は目安です';

  @override
  String get vocabQuizLikely => 'クイズに出やすい単語';

  @override
  String get vocabQuizOthers => 'そのほか';

  @override
  String get vocabGuideTapWord => '単語をタップして例文を確認';

  @override
  String vocabGuideTapWordHint(String icon) {
    return '右上の$iconで例文一覧も見れます';
  }

  @override
  String get vocabWordsMet => '語に出会いました';

  @override
  String vocabScoreValue(int score) {
    return '語彙スコア $score';
  }

  @override
  String vocabRankValue(int rank) {
    return '語彙ランク $rank';
  }

  @override
  String get vocabFilterAll => 'すべて';

  @override
  String get vocabMasterySeen => '見ただけ';

  @override
  String get vocabMasteryLearning => '覚えかけ';

  @override
  String get vocabMasteryLearned => '覚えた';

  @override
  String vocabExamples(int count) {
    return '例文 $count';
  }

  @override
  String get vocabEmpty => 'まだ単語がありません';

  @override
  String get vocabSearchHint => '単語を検索';

  @override
  String get vocabSearchEmpty => '見つかりませんでした';

  @override
  String get vocabLearnedAdded => '覚えたに追加されました！';

  @override
  String get tipQuizPromptPron => '発音のコツ';

  @override
  String get tipQuizPromptTone => '声調のコツ';

  @override
  String get tipQuizPromptScript => 'タイ文字のコツ';

  @override
  String get tipQuizPromptWordOrder => '語順のコツ';

  @override
  String tipQuizWordOrderQuestion(String meaning) {
    return '「$meaning」を表す並びは？';
  }

  @override
  String get tipQuizW7Question => '「行かなかった」ではなく「行けない」はどっち？';

  @override
  String get pronLearnMore => '発音について詳しく学ぶ';

  @override
  String get tipQuizCompareQuestion => '2つの語の違いは？';

  @override
  String get tipQuizP1Question => '「鶏」と「卵」。2つの語の違いは？';

  @override
  String get tipQuizP1Meanings => '鶏|卵';

  @override
  String get tipQuizP1Choices => '息を強く出すかどうか|声調の高さ|母音の長さ|最後の子音';

  @override
  String get tipQuizP2Question => 'th の h は何を表す？';

  @override
  String get tipQuizP2Choices => '息を強く出す印|舌を歯の間に挟む（英語の th）|音をのばす印|発音しない';

  @override
  String get tipQuizP3Question => '「入る」と「ご飯」。2つの語の違いは？';

  @override
  String get tipQuizP3Meanings => '入る|ご飯';

  @override
  String get tipQuizP3Choices => '母音の長さ|息を強く出すかどうか|声調の高さ|最後の子音';

  @override
  String get tipQuizP4Question => '読みで aa のように同じ母音が2つ並んだら？';

  @override
  String get tipQuizP4Choices => '長くのばす|2回に区切って言う|強く言う|高く言う';

  @override
  String get tipQuizP5Question => '「日差し」の ɛ はどんな音？';

  @override
  String get tipQuizP5Choices => '口を大きく開けた「エ」|口をすぼめた「エ」|「イ」に近い音|鼻に抜く「エ」';

  @override
  String get tipQuizP6Question => '「手」の ʉ はどんな音？';

  @override
  String get tipQuizP6Choices =>
      '口を「イ」の形にして言う「ウ」|唇を丸めた「ウ」|「イ」と「ウ」を続けて言う|鼻に抜く「ウ」';

  @override
  String get tipQuizP7Question => '語末の k・t はどう言う？';

  @override
  String get tipQuizP7Choices =>
      '口の形だけ作って止め、「ク」「ト」とは言わない|「ク」「ト」とはっきり言う|「グ」「ド」と濁らせる|長くのばす';

  @override
  String get tipQuizP8Question => '「皿」と「薄い」。2つの語の違いは？';

  @override
  String get tipQuizP8Meanings => '皿|薄い';

  @override
  String get tipQuizP8Choices => '語末の n と ng|声調の高さ|母音の長さ|息を強く出すかどうか';

  @override
  String get tipQuizP9Question => '「お金」の頭の ng はどう言う？';

  @override
  String get tipQuizP9Choices =>
      '口を開けたまま鼻へ抜く。「ン」を前に付けない|「ン」と言ってから「ガ」|「グ」と言う|発音しない';

  @override
  String get tipQuizP11Question => '丁寧の語尾 ครับ は、会話でどう聞こえやすい？';

  @override
  String get tipQuizP11Choices =>
      'kháp（r が落ちる）|khrâp（声調が下がる）|khráap（のびる）|kráp（息が消える）';

  @override
  String get tipQuizT1Question => 'タイ語の声調はいくつ？';

  @override
  String get tipQuizT1Choices => '5つ|4つ|6つ|9つ';

  @override
  String get tipQuizT5Question => '声調を決めるのは？';

  @override
  String get tipQuizT5Choices => '子音クラス×声調記号×音節タイプ|声調記号だけ|母音だけ|文の中の位置';

  @override
  String get tipQuizT6Question => '声調記号が付いていない音節は？';

  @override
  String get tipQuizT6Choices => '声調がある（組み合わせで決まる）|声調がない|必ず平声|必ず低声';

  @override
  String get tipQuizT7Question => '「犬」の ห は？';

  @override
  String get tipQuizT7Choices => '発音せず、高子音の声調規則に従わせる|h と発音する|母音を長くする|語末の音になる';

  @override
  String get tipQuizS1Question => 'タイ語の文の書き方は？';

  @override
  String get tipQuizS1Choices => '左から右。単語ごとにはスペースを空けない|右から左|単語ごとにスペースを空ける|上から下';

  @override
  String get tipQuizS2Question => '母音記号が付く位置は？';

  @override
  String get tipQuizS2Choices => '子音の前・後ろ・上・下・囲む|子音の後ろだけ|子音の上だけ|子音の前だけ';

  @override
  String get tipQuizS3Question => '「子ども」の เ は ด の前に書く。読む順は？';

  @override
  String get tipQuizS3Choices => 'd を読んでから e|e を読んでから d';

  @override
  String get tipQuizS4Question => 'อา の อ の役割は？';

  @override
  String get tipQuizS4Choices => '音を持たない、母音記号の台|「オ」と読む|語末の n|声調記号';

  @override
  String get tipQuizS5Question => 'ะ が付いた母音は？';

  @override
  String get tipQuizS5Choices => '短い母音|長い母音|高い声調|読まない';

  @override
  String get tipQuizS6Question => '語末の ด はどの音？';

  @override
  String get tipQuizS6Choices => 't|d|n|読まない';

  @override
  String get tipQuizS7Question => '声調記号はいくつ？';

  @override
  String get tipQuizS7Choices => '4つ|2つ|3つ|5つ';

  @override
  String get whatsNewTitle => 'アップデートのお知らせ';

  @override
  String whatsNewVersion(String version) {
    return 'バージョン $version';
  }

  @override
  String get whatsNewKindFeature => '新機能';

  @override
  String get whatsNewKindImprovement => '改善';

  @override
  String get whatsNewKindBugFix => '不具合修正';

  @override
  String get whatsNewOk => 'OK';

  @override
  String get whatsNew1450StreakTitle => '継続記録がつながりやすくなりました';

  @override
  String get whatsNew1450StreakBody =>
      '1日休んでも、翌日の昼の12時までに1問解けば継続記録が途切れません（7日に1回まで）。';
}
