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
  String get learnQuizTitle => '確認クイズ';

  @override
  String get learnSummaryQuizTitle => 'まとめクイズ';

  @override
  String get learnNextSentence => '次の例文へ';

  @override
  String get learnNextSet => '次のセットへ';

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
  String get quizPrompt => '下線部に入る単語を選んでください';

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
  String get quizOpenSentenceDetail => '例文の詳細を見る';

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
    return '無料プランでは、語彙スコアは$limit語までの表示です。プレミアムなら$count語から、レベルに合った単語で続けられます。';
  }

  @override
  String get vocabCapTestedNow => 'いまの表示';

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
  String historyDeleteFailed(String error) {
    return '削除に失敗しました: $error';
  }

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
  String get nextTopicPrefix => '次のテーマ: ';

  @override
  String get topicPrefix => 'テーマ: ';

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
  String get paywallPlanMonthlyTitle => '月額プラン';

  @override
  String get paywallPlanMonthlyNote => '毎月自動更新・いつでも解約';

  @override
  String paywallPlanMonthlyPrice(String price) {
    return '$price / 月';
  }

  @override
  String get paywallPlanYearlyTitle => '年額プラン';

  @override
  String get paywallPlanYearlyNote => '毎年自動更新・いつでも解約';

  @override
  String paywallPlanYearlyPrice(String price) {
    return '$price / 年';
  }

  @override
  String paywallPlanYearlySave(int percent) {
    return '$percent%お得';
  }

  @override
  String get paywallPlanLifetimeTitle => '買い切りプラン';

  @override
  String get paywallPlanLifetimeNote => '支払いは1回だけ・更新なし';

  @override
  String get paywallPurchaseCta => 'このプランで始める';

  @override
  String get paywallChangeToLifetimeCta => '買い切りへ変更する';

  @override
  String get paywallLifetimeNote => '1回きりの支払いです。更新はありません。';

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
    return '$diff語アップ！\nプレミアムなら制限なし';
  }

  @override
  String get paywallLeadFirstSet => '今日はあと1セット無料。\nプレミアムなら制限なし';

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
  String paywallTrialTermsMonthly(int days, String price) {
    return '$days日間無料。その後は月額$priceで自動更新されます。料金を発生させないためには、無料期間終了の24時間前までに解約してください。';
  }

  @override
  String paywallTrialTermsYearly(int days, String price) {
    return '$days日間無料。その後は年額$priceで自動更新されます。料金を発生させないためには、無料期間終了の24時間前までに解約してください。';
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
  String get interviewIntroTitle => '4つ質問させてください';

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
  String get interviewTimeQuestion => '1日にどのくらい学習できそうですか？';

  @override
  String get interviewTimeShort => '数分だけ';

  @override
  String get interviewTimeMedium => '10分くらい';

  @override
  String get interviewTimeLong => '30分以上';

  @override
  String get interviewStruggleQuestion => 'タイ語でつまずいたことはありますか？';

  @override
  String get interviewStruggleNone => 'まだ始めたばかり';

  @override
  String get interviewStruggleScript => '文字が読めない';

  @override
  String get interviewStruggleTone => '声調が難しい';

  @override
  String get interviewStruggleVocab => '単語が覚えられない';

  @override
  String get philosophyHeading => 'このアプリの考え方';

  @override
  String get philosophy1None =>
      '届いた例文を、まず**音と意味**から覚えます。**タイ文字**はなんとなくの形から入って、ゆっくり覚えていきましょう。';

  @override
  String get philosophy1Chars =>
      '届く例文は、**1単語ずつ分解**して意味と発音を表示します。読めるタイ文字が増えるほど、自力で追える範囲が広がります。';

  @override
  String get philosophy1Words =>
      '届く例文は、アプリ内の**語彙スコア**に応じて作られます。挨拶だけの段階から、日常の言い回しへ広がっていきます。';

  @override
  String get philosophy1Conv =>
      '届く例文の難しさは、**クイズの結果**から決まります。解けるほど、出てくる単語の幅が広がります。';

  @override
  String get philosophyKeyWord =>
      '例文には毎回、**中心になる単語が1つ**あります。その単語が実際にどう使われるかを例文で覚えていきましょう。';

  @override
  String get philosophy2None =>
      'タイ文字は最初は読めなくても大丈夫です。このアプリでは**タイ文字と声調の関係**も学べます。読み方に迷ったら、設定の発音ガイドも使えます。';

  @override
  String get philosophy2Script =>
      'タイ文字は、**つづりで声調が決まります**。このアプリでは、その仕組みを単語ごとに確認できます。アプリの読みの見方や区別しにくい音は、設定の発音ガイドで確認できます。';

  @override
  String get philosophy2Tone =>
      '**発音練習機能**を活用しましょう。お手本と自分の声を比べて、単語のどこで声調がズレているかがわかります。声調のきまりは、設定の声調ガイドで確認できます。';

  @override
  String get philosophy2Vocab => '**クイズ**が単語ごとの覚え具合を測ります。あいまいな単語は後で再出題されます。';

  @override
  String get philosophy3Travel =>
      '**プレミアム**なら、例文のテーマを自分で選べます。「タイ旅行」を選べば、観光・移動・買い物など現地で使う場面の例文が届きます。';

  @override
  String get philosophy3Work =>
      '**プレミアム**なら、例文のテーマを自分で選べます。「仕事」を選べば、職場で使う場面の例文が届きます。';

  @override
  String get philosophy3Live =>
      '**プレミアム**なら、例文のテーマを自分で選べます。「タイ暮らし」を選べば、買い物・交通・家族など暮らしの中で使う例文が届きます。';

  @override
  String get philosophy3Culture =>
      '**プレミアム**なら、例文のテーマを自分で選べます。「タイBLドラマ」や「推し活」を選べば、作品やファン活動で使う表現が届きます。';

  @override
  String get philosophy3TimeShort => '**数分あれば**、例文を1つ読んで確認クイズまで進められます。';

  @override
  String get philosophy3TimeMedium =>
      '**10分あれば**、例文を追加しながら、発音練習やこれまでの単語の復習まで進められます。';

  @override
  String get philosophy3TimeLong =>
      '**30分あれば**、例文の追加と発音練習に加えて、過去の例文の復習や声調の学習まで手が回ります。';

  @override
  String get philosophyStart => '使い方を見る';

  @override
  String get notifCoachTitle => '通知で学習を毎日の習慣に';

  @override
  String get notifCoachHabit => '決めた時間に新しい例文が届き、続けるきっかけになります';

  @override
  String get notifCoachNow => '今';

  @override
  String get notifCoachSampleTitle => '🇹🇭 ขอบคุณ（ありがとう）';

  @override
  String get notifCoachSampleBody => '→ コーヒーをありがとうございます';

  @override
  String get notifCoachEnable => '通知をオンにする';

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
  String get quizOfferOneQuestion => '覚えたか確認';

  @override
  String get quizOfferBody => '単語を覚えたかクイズで確認。';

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
      '発音を判定するためにマイクを使います。録音した音声は端末の中だけで処理され、どこにも送信されません。';

  @override
  String get pronunciationPermissionOpenSettings => '設定を開く';

  @override
  String get ttsThaiVoiceMissing =>
      '読み上げにタイ語の音声が入っていません。音声データをダウンロードすると、お手本を聞けるようになります。';

  @override
  String get ttsThaiVoiceInstall => 'ダウンロード';

  @override
  String get pronunciationSpeechRecognized => '発音（子音・母音）：通じました';

  @override
  String get pronunciationSpeechMissing => '発音（子音・母音）：通じませんでした';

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
        'android': '端末の設定で、音声入力（端末上の音声認識）にタイ語を追加すると使えるようになります。',
        'other': '「設定」→「一般」→「キーボード」でタイ語のキーボードを追加し、音声入力をオンにすると使えるようになります。',
      },
    );
    return '$_temp0';
  }

  @override
  String get pronunciationSpeechAuthDenied =>
      '音声認識が許可されていないため、発音（子音・母音）は判定できません。声調だけを見ています';

  @override
  String get pronunciationSpeechAndroid =>
      'Android 13 より前のバージョンでは発音（子音・母音）を判定できません。声調だけを見ています';

  @override
  String get pronunciationCoachLead => '次はここを直す';

  @override
  String get pronunciationCoachShapeMid => '平声は、高さを変えずに平らに伸ばす';

  @override
  String get pronunciationCoachShapeLow => '低声は、低いところで下げ気味のまま保つ';

  @override
  String get pronunciationCoachShapeFalling => '下降声は、高いところから始めて最後まで下げ切る';

  @override
  String get pronunciationCoachShapeHigh => '高声は、上げたところで止めずに最後まで上げ続ける';

  @override
  String get pronunciationCoachShapeRising => '上昇声は、一度下げてから上げ切る';

  @override
  String get pronunciationCoachStepRising => '上昇声は、低いところから入って上げ切る';

  @override
  String pronunciationCoachStepUp(String tone) {
    return '$toneは、直前の音より高いところから入る';
  }

  @override
  String pronunciationCoachStepSame(String tone) {
    return '$toneは、直前の音と同じくらいの高さから入る';
  }

  @override
  String pronunciationCoachStepDown(String tone) {
    return '$toneは、直前の音より低いところから入る';
  }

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
  String pronunciationSummaryRecognized(int ok, int total) {
    return '$total語中 $ok語が通じた';
  }

  @override
  String pronunciationNextFocus(String word) {
    return '「$word」を直そう';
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
  String pronunciationToNative(int points) {
    return 'あと$points点でタイ人レベル';
  }

  @override
  String pronunciationNativeFirst(int score) {
    return 'この例文で初めて$score点を超えました';
  }

  @override
  String get pronunciationNativeAgain => 'この例文は達成済み';

  @override
  String get pronunciationCountCorrect => 'OK';

  @override
  String get pronunciationCountClose => '惜しい';

  @override
  String get pronunciationCountWrong => '直す';

  @override
  String get pronunciationTapWordHintDetail => '語をタップすると、お手本の聞き比べと直し方が出ます';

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
  String get loadTip_toneSuay_head => '語尾を上げると「美しい」';

  @override
  String get loadTip_toneSuay_thai => 'สวย sǔuai（上がる）美しい\nซวย suuai（平ら）ついてない';

  @override
  String get loadTip_toneSuay_point => '平らな音だと「ついてない」';

  @override
  String get loadTip_maiPenRai_head => 'タイで一番聞く言葉';

  @override
  String get loadTip_maiPenRai_thai => 'ไม่เป็นไร mâi-pen-rai';

  @override
  String get loadTip_maiPenRai_point => '大丈夫・気にしないで・どういたしまして';

  @override
  String get loadTip_silentMark_head => '読まない文字の印';

  @override
  String get loadTip_silentMark_thai => 'เบอร์ bəə ＝ 番号';

  @override
  String get loadTip_silentMark_point => '◌์ の付いた文字は読まない';

  @override
  String get loadTip_number11_head => '末尾の1は「エット」';

  @override
  String get loadTip_number11_thai => 'สิบเอ็ด sìp-èt ＝ 11';

  @override
  String get loadTip_number11_point => '2桁以上の末尾の1は เอ็ด èt';

  @override
  String get loadTip_classifier_head => 'タイ語にも「〜匹」がある';

  @override
  String get loadTip_classifier_thai => 'หมาสองตัว mǎa-sɔ̌ɔng-tuua\n＝ 犬2匹';

  @override
  String get loadTip_classifier_point => '数のあとに類別詞を置く';

  @override
  String get loadTip_price_head => '市場で一番使うひとこと';

  @override
  String get loadTip_price_thai => 'อันนี้เท่าไร an-níi-thâw-rai\n＝ これいくら？';

  @override
  String get loadTip_price_point => 'ครับ khráp／คะ khá で丁寧に';

  @override
  String get loadTip_wai_head => '合掌のあいさつ「ワイ」';

  @override
  String get loadTip_wai_thai => 'ไหว้ wâi';

  @override
  String get loadTip_wai_point => '目上の人ほど手を高く（鼻の高さ）';

  @override
  String get loadTip_finalEight_head => '単語の最後の音は8種類だけ';

  @override
  String get loadTip_finalEight_thai => 'บ ป พ ภ ฟ → 語末は全部 p';

  @override
  String get loadTip_finalEight_point => 'k t p n m ng y w の8つ';

  @override
  String get loadTip_pronoun_head => '「私」は男女で違う';

  @override
  String get loadTip_pronoun_thai => 'ผม phǒm（男性）\nดิฉัน dì-chǎn（女性）';

  @override
  String get loadTip_pronoun_point => 'くだけた場面は ฉัน chǎn';

  @override
  String get loadTip_politeEnding_head => '女性の語尾は質問で変わる';

  @override
  String get loadTip_politeEnding_thai => 'ค่ะ khâ（答える）\nคะ khá（聞く）';

  @override
  String get loadTip_politeEnding_point => '男性は ครับ khráp のままでOK';

  @override
  String get loadTip_aiTwoLetters_head => '「アイ」の字は2つ';

  @override
  String get loadTip_aiTwoLetters_thai => 'ไป pai 行く\nใจ jai 心';

  @override
  String get loadTip_aiTwoLetters_point => 'ใ は20語だけ。残りは全部 ไ';

  @override
  String get loadTip_thaiDigits_head => 'タイ独自の数字';

  @override
  String get loadTip_thaiDigits_thai => '๑ ๒ ๓ ＝ 1 2 3';

  @override
  String get loadTip_thaiDigits_point => 'お寺・公文書・値札で見かける';

  @override
  String get loadTip_kinKhaaw_head => '「こんにちは」代わりのひとこと';

  @override
  String get loadTip_kinKhaaw_thai =>
      'กินข้าวหรือยัง kin-khâaw-rʉ̌ʉ-yang\n＝ ご飯食べた？';

  @override
  String get loadTip_kinKhaaw_point => '返事は กินแล้ว kin-lɛ́ɛw でOK';

  @override
  String get loadTip_aroi_head => '食べたらまずこれ';

  @override
  String get loadTip_aroi_thai => 'อร่อยมาก à-rɔ̀ɔi-mâak\n＝ とてもおいしい';

  @override
  String get loadTip_aroi_point => 'お店の人がかなり喜ぶ';

  @override
  String get loadTip_khothot_head => '「すみません」は呼びかけにも使う';

  @override
  String get loadTip_khothot_thai => 'ขอโทษ khɔ̌ɔ-thôot';

  @override
  String get loadTip_khothot_point => '謝る・人を呼ぶ・前を通るときに';

  @override
  String get loadTip_chaiMai_head => '「はい」は動詞で答える';

  @override
  String get loadTip_chaiMai_thai => 'ไปไหม pai-mǎi ＝ 行く？\n→ ไป pai ＝ 行く';

  @override
  String get loadTip_chaiMai_point => '「はい」より動詞をくり返す';

  @override
  String get loadTip_maiEkTho_head => '同じ記号 ◌้ でも音が変わる';

  @override
  String get loadTip_maiEkTho_thai => 'บ้าน bâan（下がる）家\nน้ำ náam（高い）水';

  @override
  String get loadTip_maiEkTho_point => 'どの字に付くかで、下がる音にも高い音にもなる';

  @override
  String get loadTip_eating_head => 'タイ料理の食べ方';

  @override
  String get loadTip_eating_thai => 'ช้อน chɔ́ɔn スプーン\nส้อม sɔ̂ɔm フォーク';

  @override
  String get loadTip_eating_point => 'スプーンで食べ、フォークは寄せるだけ';

  @override
  String get loadTip_temple_head => 'お寺のマナー';

  @override
  String get loadTip_temple_thai => 'วัด wát ＝ お寺';

  @override
  String get loadTip_temple_point => '靴を脱ぐ・肩と膝を隠す';

  @override
  String get loadTip_songkran_head => 'タイのお正月は4月';

  @override
  String get loadTip_songkran_thai => 'สงกรานต์ sǒng-kraan';

  @override
  String get loadTip_songkran_point => '4月13〜15日、水をかけ合って祝う';

  @override
  String get loadTip_loyKrathong_head => '灯篭流し「ローイクラトン」';

  @override
  String get loadTip_loyKrathong_thai => 'ลอยกระทง lɔɔi-krà-thong';

  @override
  String get loadTip_loyKrathong_point => '満月の夜、川に灯篭を流す';

  @override
  String get loadTip_cluster_head => '子音2つを一息で';

  @override
  String get loadTip_cluster_thai => 'ปลา plaa 魚\nกรุง krung 都';

  @override
  String get loadTip_cluster_point => '「プ・ラー」でなく「プラー」';

  @override
  String get loadTip_ueaVowel_head => '日本人が苦手な母音';

  @override
  String get loadTip_ueaVowel_thai => 'เรือ rʉʉa ＝ 船';

  @override
  String get loadTip_ueaVowel_point => '「イ」の口で「ウ」→「ア」';

  @override
  String get loadTip_tha_head => '「彼女」と「あなた」が同じ単語';

  @override
  String get loadTip_tha_thai => 'เธอ thəə';

  @override
  String get loadTip_tha_point => '歌やドラマで本当によく出る';

  @override
  String get loadTip_555_head => '「笑」は 555';

  @override
  String get loadTip_555_thai => 'ห้า hâa ＝ 5';

  @override
  String get loadTip_555_point => '5の読みが笑い声と同じ';

  @override
  String get loadTip_maiYamok_head => '「もう一回」の記号';

  @override
  String get loadTip_maiYamok_thai => 'เด็กๆ dèk-dèk ＝ 子どもたち';

  @override
  String get loadTip_maiYamok_point => 'ๆ は前の語をくり返して読む';

  @override
  String get loadTip_noSpaces_head => '単語の間にスペースなし';

  @override
  String get loadTip_noSpaces_thai => 'กินข้าวผัด kin-khâaw-phàt\n＝ チャーハンを食べる';

  @override
  String get loadTip_noSpaces_point => 'スペースは文の区切りに入れる';

  @override
  String get loadTip_finalR_head => '語末の ร・ล は n';

  @override
  String get loadTip_finalR_thai => 'อาหาร aa-hǎan ＝ 料理';

  @override
  String get loadTip_finalR_point => '語頭では r・l、語末では n';

  @override
  String get loadTip_fourS_head => '「s」の字は4つ';

  @override
  String get loadTip_fourS_thai => 'ส ซ ศ ษ';

  @override
  String get loadTip_fourS_point => 'どれも s。ศ・ษ はサンスクリット由来';

  @override
  String get loadTip_krengJai_head => 'タイ人が大事にする気持ち';

  @override
  String get loadTip_krengJai_thai => 'เกรงใจ kreeng-jai';

  @override
  String get loadTip_krengJai_point => '日本語の「遠慮」に近い';

  @override
  String get loadTip_paiNaiMaa_head => '「どこ行ってたの？」はあいさつ';

  @override
  String get loadTip_paiNaiMaa_thai => 'ไปไหนมา pai-nǎi-maa';

  @override
  String get loadTip_paiNaiMaa_point =>
      '答えは ไปธุระมา pai-thú-rá-maa（ちょっと用事で）でOK';

  @override
  String get loadTip_diao_head => '「ちょっと待って」も「すぐ」も';

  @override
  String get loadTip_diao_thai =>
      'เดี๋ยวก่อน dǐiaw-kɔ̀ɔn ＝ ちょっと待って\nเดี๋ยวมา dǐiaw-maa ＝ すぐ戻る';

  @override
  String get loadTip_diao_point => 'เดี๋ยว dǐiaw は後ろの言葉で意味が変わる';

  @override
  String get loadTip_nickname_head => 'ほぼ全員ニックネームがある';

  @override
  String get loadTip_nickname_thai => 'ชื่อเล่น chʉ̂ʉ-lên ＝ ニックネーム';

  @override
  String get loadTip_nickname_point => '本名が長いので、エビなど短いあだ名で呼ぶ';

  @override
  String get loadTip_buddhistYear_head => 'タイの年は西暦＋543';

  @override
  String get loadTip_buddhistYear_thai => 'พ.ศ. phɔɔ sɔ̌ɔ ＝ 仏暦';

  @override
  String get loadTip_buddhistYear_point => '2026年は仏暦2569年';

  @override
  String get loadTip_thaiTime_head => '時刻は時間帯で言い方が変わる';

  @override
  String get loadTip_thaiTime_thai => 'สองทุ่ม sɔ̌ɔng-thûm ＝ 夜8時';

  @override
  String get loadTip_thaiTime_point => '夜7時を1として数える（ทุ่ม thûm）';

  @override
  String get loadTip_rue_head => 'タイ文字の子音44字に入らない字';

  @override
  String get loadTip_rue_thai => 'ฤดู rʉ́-duu ＝ 季節';

  @override
  String get loadTip_rue_point => 'ฤ は母音の仲間。サンスクリット由来';

  @override
  String get loadTip_oAng_head => '母音で始まる語は อ から書く';

  @override
  String get loadTip_oAng_thai => 'อ่าน àan ＝ 読む';

  @override
  String get loadTip_oAng_point => 'อ は読まず、母音を載せる台になる';

  @override
  String get loadTip_similarLetters_head => 'ちょっとの違いで別の字';

  @override
  String get loadTip_similarLetters_thai => 'ด d ／ ต t\nบ b ／ ป p';

  @override
  String get loadTip_similarLetters_point => 'ป は縦線が上に飛び出す';

  @override
  String get loadTip_hoNam_head => '読まない ห で音の高さが変わる';

  @override
  String get loadTip_hoNam_thai => 'มา maa 来る\nหมา mǎa 犬';

  @override
  String get loadTip_hoNam_point => 'มา maa は平ら、หมา mǎa は低い音から上げる';

  @override
  String get loadTip_oNam_head => '読まない อ は4語だけ';

  @override
  String get loadTip_oNam_thai => 'อยาก yàak ＝ 〜したい';

  @override
  String get loadTip_oNam_point =>
      'อยู่ yùu・อย่า yàa・อย่าง yàang・อยาก yàak の4つ';

  @override
  String get loadTip_sabaai_head => '「元気」も「楽」も同じ語';

  @override
  String get loadTip_sabaai_thai => 'สบายดีไหม sà-baai-dii-mǎi\n＝ 元気？';

  @override
  String get loadTip_sabaai_point => 'สบาย sà-baai だけだと「楽・快適」';

  @override
  String get loadTip_jaiWords_head => '「心」でできた言葉が多い';

  @override
  String get loadTip_jaiWords_thai => 'ใจเย็น jai-yen ＝ 落ち着いた';

  @override
  String get loadTip_jaiWords_point => 'ใจเย็นๆ jai-yen-yen ＝ 落ち着いて';

  @override
  String get loadTip_na_head => '文末のひとことで柔らかく';

  @override
  String get loadTip_na_thai => 'ขอบคุณนะ khɔ̀ɔp-khun-ná\n＝ ありがとうね';

  @override
  String get loadTip_na_point => '日本語の「ね」「よ」に近い';

  @override
  String get loadTip_khrapReply_head => '語尾だけで「はい」になる';

  @override
  String get loadTip_khrapReply_thai => 'ครับ khráp／ค่ะ khâ';

  @override
  String get loadTip_khrapReply_point => '呼ばれた返事や相づちにも';

  @override
  String get loadTip_jaa_head => '柔らかい「はーい」';

  @override
  String get loadTip_jaa_thai => 'จ้า jâa';

  @override
  String get loadTip_jaa_point => '友だち・家族とのくだけた返事';

  @override
  String get loadTip_phiNong_head => '他人も「兄・姉」「弟・妹」';

  @override
  String get loadTip_phiNong_thai => 'พี่ phîi 年上\nน้อง nɔ́ɔng 年下';

  @override
  String get loadTip_phiNong_point => '名前の前にも付ける';

  @override
  String get loadTip_baht_head => 'お金はバーツとサタン';

  @override
  String get loadTip_baht_thai => 'บาท bàat ＝ バーツ';

  @override
  String get loadTip_baht_point => '100サタン＝1バーツ';

  @override
  String get loadTip_order_head => '屋台で「大盛り」';

  @override
  String get loadTip_order_thai => 'พิเศษ phí-sèet ＝ 特別';

  @override
  String get loadTip_order_point => '料理名の後に付けると大盛り（追加料金）';

  @override
  String get loadTip_dayColors_head => '曜日ごとに色がある';

  @override
  String get loadTip_dayColors_thai => 'สีเหลือง sǐi-lʉ̌ʉang ＝ 黄色（月曜）';

  @override
  String get loadTip_dayColors_point => '国王が月曜生まれで、黄色は王室の色に';

  @override
  String get loadTip_tuktuk_head => '乗る前に値段を確認';

  @override
  String get loadTip_tuktuk_thai => 'ไป…เท่าไหร่ pai … thâw-rài\n＝ 〜までいくら？';

  @override
  String get loadTip_tuktuk_point => 'トゥクトゥクは基本メーターなし';

  @override
  String get loadTip_thamPen_head => '「〜できる」と「〜ふり」は語順だけの違い';

  @override
  String get loadTip_thamPen_thai =>
      'ทำเป็นไม่รู้ tham-pen-mâi-rúu ＝ 知らないふり\nทำอาหารเป็น tham-aa-hǎan-pen ＝ 料理ができる';

  @override
  String get loadTip_thamPen_point => 'ทำเป็น tham-pen＋動詞＝ふり／動詞＋เป็น pen＝できる';

  @override
  String get loadTip_klai_head => '「近い」は語尾を下げる、「遠い」は平ら';

  @override
  String get loadTip_klai_thai => 'ใกล้ klâi（下がる）近い\nไกล klai（平ら）遠い';

  @override
  String get loadTip_klai_point => '語尾を下げるか平らにするかで意味が反対に';

  @override
  String get loadTip_khaaw_head => '「カーオ」は音の高さで3つ';

  @override
  String get loadTip_khaaw_thai => 'ข้าว khâaw（下がる）ご飯\nขาว khǎaw（上がる）白い';

  @override
  String get loadTip_khaaw_point => 'ข่าว khàaw（低い）は「ニュース」';

  @override
  String get loadTip_suea_head => '「服」は語尾を下げる、「虎」は上げる';

  @override
  String get loadTip_suea_thai => 'เสื้อ sʉ̂ʉa（下がる）服\nเสือ sʉ̌ʉa（上がる）虎';

  @override
  String get loadTip_suea_point => '語尾を下げるか上げるかで意味が変わる';

  @override
  String get loadTip_maiMai_head => '早口言葉「マイ×5」';

  @override
  String get loadTip_maiMai_thai => 'ไม้ใหม่ไม่ไหม้ไหม\nmái-mài-mâi-mâi-mǎi';

  @override
  String get loadTip_maiMai_point => '新しい木は燃えないの？';

  @override
  String get loadTip_puu_head => '「カニ」と「おじいちゃん」';

  @override
  String get loadTip_puu_thai => 'ปู puu（平ら）カニ\nปู่ pùu（低い）祖父';

  @override
  String get loadTip_puu_point => '平らならカニ、低い音なら祖父';

  @override
  String get loadTip_paa_head => '「パー」は音の高さで3つ';

  @override
  String get loadTip_paa_thai =>
      'ปา paa（平ら）投げる\nป่า pàa（低い）森\nป้า pâa（下がる）おばさん';

  @override
  String get loadTip_paa_point => '平ら・低い・下がるで意味が変わる';

  @override
  String get loadTip_checkBin_head => 'お店で「お会計」';

  @override
  String get loadTip_checkBin_thai => 'เช็คบิล chék-bin';

  @override
  String get loadTip_checkBin_point => '屋台なら เก็บเงินด้วย kèp-ngən-dûuai';

  @override
  String get loadTip_maiPhet_head => '「辛さ」の頼み方';

  @override
  String get loadTip_maiPhet_thai => 'ไม่เผ็ด mâi-phèt ＝ 辛くしないで';

  @override
  String get loadTip_maiPhet_point => 'タイの「少し辛い」は日本人にはかなり辛いことも';

  @override
  String get loadTip_hongNaam_head => '旅行で一番助かるひとこと';

  @override
  String get loadTip_hongNaam_thai =>
      'ห้องน้ำอยู่ที่ไหน hɔ̂ɔng-náam-yùu-thîi-nǎi\n＝ トイレはどこ？';

  @override
  String get loadTip_hongNaam_point => 'ห้องน้ำ hɔ̂ɔng-náam は「水の部屋」';

  @override
  String get loadTip_araiKorDai_head => '「何でもいい」の作り方';

  @override
  String get loadTip_araiKorDai_thai => 'อะไรก็ได้ à-rai-kɔ̂ɔ-dâi\n＝ 何でもいい';

  @override
  String get loadTip_araiKorDai_point => '疑問詞＋ก็ได้ kɔ̂ɔ-dâi で「〜でもいい」';

  @override
  String get loadTip_suuSuu_head => '「がんばって！」';

  @override
  String get loadTip_suuSuu_thai => 'สู้ๆ sûu-sûu';

  @override
  String get loadTip_suuSuu_point => 'สู้ sûu は「戦う」。推しにも使える';

  @override
  String get loadTip_keng_head => '「すごい！上手！」';

  @override
  String get loadTip_keng_thai => 'เก่งจัง kèng-jang ＝ すごいね';

  @override
  String get loadTip_keng_point => '返事は ยังไม่เก่ง yang-mâi-kèng（まだまだ）';

  @override
  String get loadTip_khitThueng_head => '「会いたい」「恋しい」';

  @override
  String get loadTip_khitThueng_thai => 'คิดถึงนะ khít-thʉ̌ng-ná\n＝ 会いたいな';

  @override
  String get loadTip_khitThueng_point => '家族にもタイ料理にも使える';

  @override
  String get loadTip_yinDii_head => '「はじめまして」';

  @override
  String get loadTip_yinDii_thai =>
      'ยินดีที่ได้รู้จัก\nyin-dii-thîi-dâi-rúu-jàk';

  @override
  String get loadTip_yinDii_point => '直訳は「知り合えて嬉しい」';

  @override
  String get loadTip_naam_head => 'น้ำ（水）は「汁・ソース」にも使う';

  @override
  String get loadTip_naam_thai => 'น้ำปลา náam-plaa ＝ ナンプラー';

  @override
  String get loadTip_naam_point => '直訳は「魚の水」';

  @override
  String get loadTip_khaawPhat_head => '料理名は並べ方で読める';

  @override
  String get loadTip_khaawPhat_thai => 'ข้าวผัดกุ้ง khâaw-phàt-kûng\n＝ エビチャーハン';

  @override
  String get loadTip_khaawPhat_point => '主役→調理法→具の順';

  @override
  String get loadTip_yiiSip_head => '20だけ「2」の言い方が違う';

  @override
  String get loadTip_yiiSip_thai => 'ยี่สิบ yîi-sìp ＝ 20';

  @override
  String get loadTip_yiiSip_point => '20台の2は สอง sɔ̌ɔng でなく ยี่ yîi';

  @override
  String get loadTip_bigNumbers_head => '「十万」の単位がある';

  @override
  String get loadTip_bigNumbers_thai => 'แสน sɛ̌ɛn ＝ 10万';

  @override
  String get loadTip_bigNumbers_point => '値段や家賃でよく見る';

  @override
  String get loadTip_kiiMoong_head => '「何時？」と「何時間？」';

  @override
  String get loadTip_kiiMoong_thai =>
      'กี่โมง kìi-moong 何時？\nกี่ชั่วโมง kìi-chûua-moong 何時間？';

  @override
  String get loadTip_kiiMoong_point => '1語の差で意味が変わる';

  @override
  String get loadTip_farang_head => '「西洋人」にも「グァバ」にも';

  @override
  String get loadTip_farang_thai => 'ฝรั่ง fà-ràng';

  @override
  String get loadTip_farang_point => '外国から来た果物なので同じ名前に';

  @override
  String get loadTip_fin_head => '推し活で使える言葉';

  @override
  String get loadTip_fin_thai => 'ฟินมาก fin-mâak ＝ 最高すぎる';

  @override
  String get loadTip_fin_point => '幸せいっぱいの気持ち';

  @override
  String get loadTip_pang_head => 'SNSでよく見る言葉';

  @override
  String get loadTip_pang_thai => 'ปังมาก pang-mâak ＝ めちゃくちゃいい';

  @override
  String get loadTip_pang_point => '服・曲・ドラマが大当たりのとき';

  @override
  String get loadTip_chill_head => 'chill はタイ語で「チン」';

  @override
  String get loadTip_chill_thai => 'ชิลๆ chin-chin ＝ まったり';

  @override
  String get loadTip_chill_point => '語末の ล は n と読む';

  @override
  String get loadTip_thee_head => '「注ぐ」と「すっぽかす」';

  @override
  String get loadTip_thee_thai => 'โดนเท doon-thee\n＝ すっぽかされた';

  @override
  String get loadTip_thee_point => 'เท thee は「注ぐ・捨てる」。約束を捨てられた、の意味';

  @override
  String get loadTip_faen_head => 'タイ語の「恋人」';

  @override
  String get loadTip_faen_thai => 'แฟน fɛɛn ＝ 恋人';

  @override
  String get loadTip_faen_point => '英語の fan から来た言葉';

  @override
  String get loadTip_headFeet_head => '「頭」と「足」に注意';

  @override
  String get loadTip_headFeet_thai => 'หัว hǔua 頭\nเท้า tháw 足';

  @override
  String get loadTip_headFeet_point => '頭は神聖、足は低いもの。頭をなでず足で指さない';

  @override
  String get loadTip_seasons_head => '季節は多くの地域で3つ';

  @override
  String get loadTip_seasons_thai => 'หน้าฝน nâa-fǒn ＝ 雨季';

  @override
  String get loadTip_seasons_point => '暑季・雨季・涼季';

  @override
  String get loadTip_convenience_head => 'コンビニのレジで聞かれる';

  @override
  String get loadTip_convenience_thai => 'รับถุงไหม ráp-thǔng-mǎi\n＝ 袋いりますか？';

  @override
  String get loadTip_convenience_point => 'เอา aw（いる）／ไม่เอา mâi-aw（いらない）';

  @override
  String get loadTip_khopJai_head => '年下への「ありがとう」';

  @override
  String get loadTip_khopJai_thai => 'ขอบใจ khɔ̀ɔp-jai';

  @override
  String get loadTip_khopJai_point => '迷ったら ขอบคุณ khɔ̀ɔp-khun';

  @override
  String get loadTip_paaLung_head => '知らない年上も「おじさん・おばさん」';

  @override
  String get loadTip_paaLung_thai => 'ป้า pâa 年上の女性\nลุง lung 年上の男性';

  @override
  String get loadTip_paaLung_point => '屋台の店主にもよく使う';

  @override
  String get loadTip_rorHan_head => 'รร は「ア」か「アン」と読む';

  @override
  String get loadTip_rorHan_thai => 'กรรม kam 業\nกรรไกร kan-krai はさみ';

  @override
  String get loadTip_rorHan_point => '直後に子音あり→a／なければ an';

  @override
  String get loadTip_weddingCongrats_head => '結婚式で「お幸せに」';

  @override
  String get loadTip_weddingCongrats_thai =>
      'ขอให้มีความสุขนะ khɔ̌ɔ-hâi-mii-khwaam-sùk-ná\n＝ お幸せに';

  @override
  String get loadTip_weddingCongrats_point => 'ขอให้ khɔ̌ɔ-hâi＋願い で「〜しますように」';

  @override
  String get loadTip_condolence_head => 'お葬式で遺族にかける一言';

  @override
  String get loadTip_condolence_thai =>
      'เสียใจด้วยนะ sǐia-jai-dûuai-ná\n＝ ご愁傷さまです';

  @override
  String get loadTip_condolence_point => '親しい相手ならこれで伝わる';

  @override
  String get loadTip_babyNaaKliat_head => '赤ちゃんを逆の言葉で褒める';

  @override
  String get loadTip_babyNaaKliat_thai =>
      'น่าเกลียดน่าชัง\nnâa-klìiat-nâa-chang';

  @override
  String get loadTip_babyNaaKliat_point => '褒めると悪霊に連れて行かれるという言い伝えから';

  @override
  String get loadTip_elderBlessing_head => '目上の誕生日に贈る言葉';

  @override
  String get loadTip_elderBlessing_thai =>
      'ขอให้อายุยืน khɔ̌ɔ-hâi-aa-yú-yʉʉn\n＝ 長生きしてね';

  @override
  String get loadTip_elderBlessing_point =>
      '続けて ขอให้แข็งแรง khɔ̌ɔ-hâi-khɛ̌ng-rɛɛng ＝ 元気でいてね';

  @override
  String get loadTip_newHouse_head => '新築祝いの一言';

  @override
  String get loadTip_newHouse_thai =>
      'อยู่เย็นเป็นสุข yùu-yen-pen-sùk\n＝ 穏やかに幸せに';

  @override
  String get loadTip_newHouse_point => '暑い国なので「涼しい」が「穏やか・平和」の意味に';

  @override
  String get loadTip_anumodana_head => '「アーメン」のようなタイの一言';

  @override
  String get loadTip_anumodana_thai => 'สาธุ sǎa-thú ＝ 善きかな';

  @override
  String get loadTip_anumodana_point => 'お経や祝福の終わりに合掌して';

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
      'タイ語の単語を4択で答えてもらい、いまの語彙量を測ります。わからない単語が続いたらそこで終わりです。早ければ6問、語彙が多い人ほど長くなります。途中で終えても、そこまでの結果で測れます。';

  @override
  String get vocabTestIntroNote => '結果は例文とクイズの難易度に反映されます。設定画面から月1回まで受け直せます。';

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
  String get quickGuideTitle => 'こんなふうに学びます';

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
  String get quickGuideMore => '使い方ガイドを詳しく読む';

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
  String get guideHowQuizStep1 => '例文の下の「覚えたか確認」から確認クイズへ進みます。';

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
  String get pronCasualNote => '崩れた形は聞き取りの手がかりです。話すときは読みどおりで通じます。';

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
  String get streakChipStart => '今日から';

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
  String get streakToday => '今日';

  @override
  String get streakWeekdayLetters => '月火水木金土日';

  @override
  String get firstStepsTitle => '学習の手順';

  @override
  String get firstStepsListenSentence => '例文の音声を聞く';

  @override
  String get firstStepsListenSentenceHint => '例文の下の「お手本を聞く」を押す';

  @override
  String get firstStepsOpenDetail => '例文カードをタップして詳細を見る';

  @override
  String get firstStepsOpenDetailHint => '発音練習や、単語ごとの声調が見られる';

  @override
  String get firstStepsQuiz => '確認クイズを解く';

  @override
  String get firstStepsQuizHint => '1問だけ。覚えたか確かめる';

  @override
  String get firstStepsQuizStart => '解く';

  @override
  String get detailGuideTitle => 'この画面でできること';

  @override
  String get detailGuidePractice => '発音を練習する';

  @override
  String get detailGuidePracticeHint => 'お手本を聞いて録音すると、声調と発音が合っているか判定';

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
  String get vocabGuideMeaning => '各ゲージは単語の覚え具合';

  @override
  String get vocabGuideMeaningHint => 'クイズの結果で増減します';

  @override
  String get vocabGuideQuiz => 'まとめクイズに向けて復習';

  @override
  String get vocabGuideQuizHint => 'ゲージが少ない単語から出題します';

  @override
  String get vocabGuideRangeHint => 'クイズ出題範囲は目安です';

  @override
  String get vocabQuizRange => 'クイズ出題範囲';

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
  String get vocabRankHeader => '語彙ランク';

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
  String get tipQuizP1Question => '「鶏」と「卵」。2つの語の違いは？';

  @override
  String get tipQuizP1Choices => '息を強く出すかどうか|声調の高さ|母音の長さ|最後の子音';

  @override
  String get tipQuizP2Question => 'th の h は何を表す？';

  @override
  String get tipQuizP2Choices => '息を強く出す印|舌を歯の間に挟む（英語の th）|音をのばす印|発音しない';

  @override
  String get tipQuizP3Question => '「入る」と「ご飯」。2つの語の違いは？';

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
      '閉じて止める。「ク」「ト」と母音を足さない|「ク」「ト」とはっきり言う|「グ」「ド」と濁らせる|長くのばす';

  @override
  String get tipQuizP8Question => '「皿」と「薄い」。2つの語の違いは？';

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
  String get whatsNew1442StreakTitle => '連続学習日数';

  @override
  String get whatsNew1442StreakBody => '連続日数が正しく反映されるように修正しました。';
}
