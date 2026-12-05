// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class L10nEn extends L10n {
  L10nEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Daily Thai';

  @override
  String get settingsDisplay => 'Display';

  @override
  String get settingsFont => 'Font';

  @override
  String get settingsFontPickerTitle => 'Select font';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguagePickerTitle => 'Select language';

  @override
  String get settingsLanguageSubtitle => 'Translation and explanation language';

  @override
  String get settingsLanguageNote =>
      'Changes translations and explanations. Existing sentence translations keep their original language.';

  @override
  String get navLearn => 'Learn';

  @override
  String get navHistory => 'Words';

  @override
  String get navSettings => 'Settings';

  @override
  String get learnOpenDetail => 'Details';

  @override
  String get learnQuizTitle => 'Check quiz';

  @override
  String get learnSummaryQuizTitle => 'Summary quiz';

  @override
  String get learnNextSentence => 'Next sentence';

  @override
  String get learnNextSet => 'Next set';

  @override
  String get learnGoToSummaryQuiz => 'Start summary quiz';

  @override
  String get learnReviewQuizRange => 'Review first';

  @override
  String learnDailySetRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sentences to summary quiz',
      one: '1 sentence to summary quiz',
    );
    return '$_temp0';
  }

  @override
  String get learnDailySetLast => 'Summary quiz up next';

  @override
  String learnDailySetProgress(int position, int total) {
    return '$position / $total';
  }

  @override
  String get commonOk => 'OK';

  @override
  String get commonRetry => 'Retry';

  @override
  String get sentencePreparing => 'Loading sentences...';

  @override
  String todaysWords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Target words',
      one: 'Target word',
    );
    return '$_temp0';
  }

  @override
  String get playPronunciation => 'Play audio';

  @override
  String get sentenceListenModel => 'Listen';

  @override
  String get sentencePractice => 'Practice';

  @override
  String get sentenceUsingWord => 'Example with this word';

  @override
  String get badgePremiumSentence => 'Premium';

  @override
  String get badgeFreeSentence => 'Free';

  @override
  String get sampleSentenceNotice => 'Sample sentence (not saved)';

  @override
  String get sampleReload => 'Load today\'s sentence';

  @override
  String get sampleGreetingTranslation => 'Hello (said by a man)';

  @override
  String get sampleGreetingWord1Meaning => 'hello, goodbye';

  @override
  String get sampleGreetingWord1Role => 'greeting';

  @override
  String get sampleGreetingWord2Meaning => 'polite ending used by men';

  @override
  String get sampleGreetingWord2Role => 'sentence ending';

  @override
  String get sampleGreetingTopic => 'everyday greetings';

  @override
  String get sampleGreetingStyle => 'colloquial';

  @override
  String get sampleGreetingEmotion => 'polite, formal';

  @override
  String get sampleGreetingUsage =>
      'A basic greeting for any time of day; women use ค่ะ instead.';

  @override
  String get quizTodayTitle => 'Quiz';

  @override
  String get quizGenerating => 'Creating quiz...';

  @override
  String get quizOpenSentenceFirst => 'Open a sentence first';

  @override
  String get quizFromLearningSentence => 'Based on your current sentence';

  @override
  String get quizBackToSentence => 'Back to sentence';

  @override
  String get quizCorrect => 'Correct!';

  @override
  String get quizIncorrect => 'Incorrect';

  @override
  String quizCorrectAnswer(String answer) {
    return 'Correct answer: $answer';
  }

  @override
  String get quizPrompt => 'Choose the missing word';

  @override
  String get quizMeaningPrompt => 'Choose this word\'s meaning';

  @override
  String get quizSpellingPrompt => 'Choose the matching spelling';

  @override
  String get quizWordOrderPrompt => 'Put the words in order';

  @override
  String get quizWordOrderCheck => 'Check';

  @override
  String quizWordOrderYourAnswer(String order) {
    return 'Your order: $order';
  }

  @override
  String get quizWordExplanation => 'Explanation';

  @override
  String quizProgress(int index, int total) {
    return '$index of $total';
  }

  @override
  String get quizSentenceReviewed => 'Sentence reviewed';

  @override
  String get quizReviewSentence => 'Review sentence';

  @override
  String get quizOpenSentenceDetail => 'View details';

  @override
  String get quizHint => 'Hint';

  @override
  String get quizHintPronunciation => 'Hint 1: pronunciation';

  @override
  String get quizHintTranslation => 'Hint 2: translation';

  @override
  String get quizHintShown => 'Hints shown';

  @override
  String get quizCheckSentence => 'Check sentence';

  @override
  String get quizPlaySentence => 'Play sentence';

  @override
  String get quizPlayWord => 'Play word';

  @override
  String get quizWhyCorrect => 'Why it\'s right';

  @override
  String get quizSpellingBreakdown => 'Spelling breakdown';

  @override
  String quizToneRuleFor(String consonantClass) {
    return 'Tone rules for $consonantClass';
  }

  @override
  String get quizPartOnset => 'Initial';

  @override
  String get quizPartVowel => 'Vowel';

  @override
  String get quizPartCoda => 'Final';

  @override
  String get quizPartVowelCoda => 'Vowel + final';

  @override
  String get quizPartToneLabel => 'Tone';

  @override
  String get quizPartKaran => 'Karan';

  @override
  String get quizPartSilent => 'Silent';

  @override
  String get quizPartSilentValue => 'Not read';

  @override
  String get quizPartNone => 'None';

  @override
  String get quizWhyIncorrect => 'Why it\'s wrong';

  @override
  String get quizSeeResults => 'See results';

  @override
  String get quizNextQuestion => 'Next question';

  @override
  String get commonTryAgain => 'Try again';

  @override
  String get vocabScore => 'Vocabulary score';

  @override
  String get vocabScoreCalculating => 'Calculating score...';

  @override
  String get vocabScoreUp => 'Vocabulary score up!';

  @override
  String get vocabScoreCapped => 'Vocabulary score limit reached';

  @override
  String get vocabScorePremiumPitch => 'Go Premium to keep tracking progress';

  @override
  String vocabWordsRange(int min, int max) {
    return '$min–$max words';
  }

  @override
  String vocabWordsOver(int min) {
    return '$min+ words';
  }

  @override
  String get vocabCapSheetTitle => 'Free plan limit reached!';

  @override
  String get vocabCapSheetBody => 'Go Premium to keep growing.';

  @override
  String get vocabCapSheetHere => 'You are here';

  @override
  String get vocabCapSheetPremium => 'Premium';

  @override
  String get vocabCapSheetFeatureCap =>
      'Grow your vocabulary score past 100 words';

  @override
  String get vocabCapSheetFeatureTopic => 'Choose your sentence themes';

  @override
  String get vocabCapSheetFeatureUnlimited =>
      'Unlimited sentences and pronunciation checks';

  @override
  String get vocabCapSheetCta => 'Continue with Premium';

  @override
  String get vocabCapSheetLater => 'Later';

  @override
  String vocabCapTestedTitle(int count) {
    return 'Your vocabulary test said $count words';
  }

  @override
  String vocabCapTestedBody(int count, int limit) {
    return 'On the free plan, your vocabulary score shows up to $limit words. With Premium, pick up from $count words with words at your level.';
  }

  @override
  String get vocabCapTestedNow => 'Shown now';

  @override
  String get vocabCapTestedResult => 'Test result';

  @override
  String vocabCapTestedFeatureGrow(int count) {
    return 'Grow your vocabulary score from $count words';
  }

  @override
  String get vocabCapTestedFeatureLevel =>
      'Sentences built from words at your level';

  @override
  String vocabCapTestedCta(int count) {
    return 'Continue from $count words with Premium';
  }

  @override
  String vocabWords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count words',
      one: '1 word',
    );
    return '$_temp0';
  }

  @override
  String vocabWordsDelta(String delta) {
    return '$delta words';
  }

  @override
  String get historyTitle => 'Words';

  @override
  String get historyFavoritesOnly => 'Favorites only';

  @override
  String get historyFilterAll => 'All';

  @override
  String get historyFilterFavorites => 'Favorites';

  @override
  String historyDateWithYear(int year, int month, int day) {
    return '$year/$month/$day';
  }

  @override
  String historyDate(int month, int day) {
    return '$month/$day';
  }

  @override
  String get historySearchHint => 'Search Thai or English';

  @override
  String get historyEmptyFavorites => 'No favorites yet';

  @override
  String get historyEmptySearch => 'No results found';

  @override
  String get historyEmpty => 'No sentences yet';

  @override
  String get historyEmptyFavoritesHint =>
      'Tap a sentence\'s heart to add it here';

  @override
  String get historyEmptySearchHint => 'Try another keyword';

  @override
  String get historyEmptyHint => 'Create a new sentence';

  @override
  String historyDeleteFailed(String error) {
    return 'Couldn\'t delete: $error';
  }

  @override
  String get historyDeleteConfirmTitle => 'Confirm deletion';

  @override
  String get historyDeleteConfirm => 'Delete this sentence?';

  @override
  String get historyDeletedOne => 'Sentence deleted';

  @override
  String get historySelectToDelete => 'Select to delete';

  @override
  String historySelectedCount(int count) {
    return '$count selected';
  }

  @override
  String get historySelectAll => 'Select all';

  @override
  String get historyDeselectAll => 'Deselect all';

  @override
  String historyDeleteSelected(int count) {
    return 'Delete $count';
  }

  @override
  String historyDeleteSelectedConfirm(int count) {
    return 'Delete $count selected sentences? This can\'t be undone.';
  }

  @override
  String historyDeletedCount(int count) {
    return 'Deleted $count sentences';
  }

  @override
  String historyWordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count words',
      one: '1 word',
    );
    return '$_temp0';
  }

  @override
  String get commonError => 'Something went wrong';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonUnknown => 'Unknown';

  @override
  String get detailTitle => 'Details';

  @override
  String get detailShare => 'Share';

  @override
  String detailWordBreakdown(int count) {
    return 'Words ($count)';
  }

  @override
  String get detailQuizTarget => '→ Quiz word';

  @override
  String get detailTapForTone => 'Tap for tone';

  @override
  String get detailUsageSection => 'How to use';

  @override
  String get detailWordsSection => 'Words';

  @override
  String get detailFavoriteAdd => 'Favorite';

  @override
  String get detailFavoriteRemove => 'Unfavorite';

  @override
  String get detailContextSection => 'Context';

  @override
  String get detailContextTopic => 'Situation';

  @override
  String get detailContextStyle => 'Style';

  @override
  String get detailContextEmotion => 'Emotion / tone';

  @override
  String get detailContextUsage => 'Usage';

  @override
  String get detailContextCulture => 'Culture';

  @override
  String detailCreatedAt(String date) {
    return 'Created: $date';
  }

  @override
  String get detailCopied => 'Copied';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsAccount => 'Account';

  @override
  String get settingsUser => 'User';

  @override
  String get settingsGuest => 'Guest';

  @override
  String get settingsRankingName => 'Ranking name';

  @override
  String get settingsNotSignedIn => 'Not signed in';

  @override
  String get settingsPlan => 'Plan';

  @override
  String get settingsPlanTrial => 'Free trial';

  @override
  String get settingsPlanTrialNoCharge => 'No auto-charge';

  @override
  String get settingsDeleteAccount => 'Delete account';

  @override
  String get settingsSignOut => 'Sign out';

  @override
  String get settingsSignInToSave => 'Sign in to save';

  @override
  String get settingsSignOutConfirm => 'Sign out?';

  @override
  String get settingsDeleteAccountTitle => 'Delete account';

  @override
  String get settingsDeleteAccountConfirm =>
      'Deleting your account permanently erases all of your learning data, both on our servers and on this device. This can\'t be undone.';

  @override
  String get settingsAccountDeleted => 'Account and data deleted';

  @override
  String get settingsFontSample => 'Sample';

  @override
  String get settingsLearningStatus => 'Progress';

  @override
  String get settingsGuideSection => 'Guide';

  @override
  String get settingsLearningSection => 'Learning';

  @override
  String get settingsToneGuide => 'Tone guide';

  @override
  String get settingsToneGuideSubtitle => 'How Thai tones work';

  @override
  String get settingsPronGuide => 'Pronunciation guide';

  @override
  String get settingsPronGuideSubtitle => 'Reading symbols and tricky sounds';

  @override
  String get settingsThaiScriptGuide => 'Thai script guide';

  @override
  String get settingsThaiScriptGuideSubtitle =>
      'Common letters and how to read Thai spelling';

  @override
  String get settingsResetLearningData => 'Reset learning data';

  @override
  String get settingsResetLearningDataSubtitle =>
      'Clear on-device sentences and quiz history';

  @override
  String get settingsResetTitle => 'Reset learning data';

  @override
  String get settingsResetConfirm =>
      'This deletes all sentences, quiz results, and progress stored on this device. Your account will remain active.';

  @override
  String get settingsResetDone => 'Learning data reset';

  @override
  String get settingsResetFailed => 'Reset failed';

  @override
  String get commonReset => 'Reset';

  @override
  String get settingsDailyNotification => 'Daily sentence';

  @override
  String get settingsDailyNotificationSubtitle => 'Get a daily reminder';

  @override
  String get settingsAllowNotificationInOsSettings =>
      'Enable notifications in device settings';

  @override
  String get settingsNotificationTime => 'Notification time';

  @override
  String get notifyScheduleOff => 'Off';

  @override
  String notifySchedulePremiumUpsell(int count) {
    return 'With Premium, set up to $count notifications a day';
  }

  @override
  String get notifyScheduleReplaceNote =>
      'Each notification brings a new sentence set. If you don\'t read any sentence in a set before the next notification, it is replaced with a new one.';

  @override
  String get notifyScheduleChangeTime => 'Change time';

  @override
  String get notifyScheduleTimeTaken => 'That time is already set';

  @override
  String get notifyScheduleSave => 'Save';

  @override
  String get settingsTopic => 'Topic';

  @override
  String get settingsTopicRandom => 'Random';

  @override
  String settingsNextLevelIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Next level in $count words',
      one: 'Next level in 1 word',
    );
    return '$_temp0';
  }

  @override
  String settingsFreeVocabLimit(int limit) {
    return 'Free plan limit: $limit words';
  }

  @override
  String get settingsCouldNotOpenUrl => 'Couldn\'t open link';

  @override
  String get settingsAbout => 'About';

  @override
  String get settingsTagline => 'Immerse yourself in Thai';

  @override
  String get settingsPrivacyPolicy => 'Privacy policy';

  @override
  String get settingsTerms => 'Terms of service';

  @override
  String get settingsContact => 'Feedback & contact';

  @override
  String get settingsLifetimeMigration => 'Switch to lifetime';

  @override
  String get settingsLifetimeMigrationSubtitle => 'No additional payment';

  @override
  String get lifetimeMigrationTitle => 'Lifetime plan';

  @override
  String get lifetimeMigrationBody =>
      'Thanks for being a loyal subscriber. For a limited time, you can switch to the lifetime plan at no extra cost.';

  @override
  String get lifetimeMigrationNoCharge => 'No additional payment';

  @override
  String lifetimeMigrationCancelNote(String store) {
    String _temp0 = intl.Intl.selectLogic(
      store,
      {
        'android':
            'After switching, turn off monthly auto-renewal in your Google Play subscriptions. Otherwise, monthly billing will continue.',
        'other':
            'After switching, turn off monthly auto-renewal in your App Store account settings. Otherwise, monthly billing will continue.',
      },
    );
    return '$_temp0';
  }

  @override
  String get lifetimeMigrationProgress => 'Switching plans…';

  @override
  String get lifetimeMigrationDoneTitle => 'Switched to lifetime';

  @override
  String get lifetimeMigrationDoneBody =>
      'You now have Premium for life. Remember to turn off monthly auto-renewal.';

  @override
  String get lifetimeMigrationFailedTitle => 'Switch failed';

  @override
  String get lifetimeMigrationFailedBody =>
      'Please try again later. Your current Premium access remains active.';

  @override
  String get lifetimeMigrationConfirm => 'Switch to lifetime';

  @override
  String get lifetimeMigrationLater => 'Later';

  @override
  String get trialEndedTitle => 'Premium trial ended';

  @override
  String get trialEndedBody => 'You\'re on the free plan.';

  @override
  String get trialEndedKeepPremium => 'View Premium';

  @override
  String get trialEndedKeepFree => 'Later';

  @override
  String get trialEndedChangeQuotaLabel => 'Sentences';

  @override
  String get trialEndedChangeQuotaPremium => 'Unlimited';

  @override
  String trialEndedChangeQuotaFree(int free) {
    return '$free sets per day';
  }

  @override
  String get trialEndedChangeVocabLabel => 'Vocabulary score';

  @override
  String get trialEndedChangePronunciationLabel => 'Pronunciation checks';

  @override
  String get trialEndedChangePronunciationPremium => 'Unlimited';

  @override
  String trialEndedChangePronunciationFree(int free) {
    return '$free a day';
  }

  @override
  String get trialEndedChangeVocabPremium => 'No cap';

  @override
  String trialEndedChangeVocabFree(int free) {
    return 'Up to $free words';
  }

  @override
  String trialStartedTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days of Premium unlocked',
      one: '1 day of Premium unlocked',
    );
    return '$_temp0';
  }

  @override
  String get trialStartedBody =>
      'Enjoy all Premium features during your trial.';

  @override
  String get trialStartedChangeQuotaLabel => 'Sentences';

  @override
  String get trialStartedChangeQuota => 'Unlimited';

  @override
  String get trialStartedChangeTopicLabel => 'Topic selection';

  @override
  String get trialStartedChangeTopic => 'Choose sentence topics';

  @override
  String get trialStartedStart => 'Got it';

  @override
  String get topicPickerTitle => 'Select topic';

  @override
  String get nextTopicPrefix => 'Next topic: ';

  @override
  String get topicPrefix => 'Topic: ';

  @override
  String get topicName_blDrama => 'Thai BL dramas';

  @override
  String get topicSub_blDrama =>
      'confessions, misunderstandings, reunions, jealousy, betrayal, making up, pet names';

  @override
  String get topicName_romance => 'Dating and romance';

  @override
  String get topicSub_romance =>
      'confessions, dates, sweet talk, long distance, breakups, making up';

  @override
  String get topicName_work => 'Work';

  @override
  String get topicSub_work =>
      'updates, meetings, overtime requests, small talk with coworkers';

  @override
  String get topicName_greetings => 'Greetings';

  @override
  String get topicSub_greetings =>
      'morning to night, first meetings, reunions, goodbyes, phone calls';

  @override
  String get topicName_food => 'Food';

  @override
  String get topicSub_food =>
      'ordering, reactions, street stalls, spice levels, allergies';

  @override
  String get topicName_travel => 'Travel';

  @override
  String get topicSub_travel => 'hotels, directions, sights, airports, tours';

  @override
  String get topicName_family => 'Family';

  @override
  String get topicSub_family =>
      'introductions, raising kids, thanking parents, siblings, family events';

  @override
  String get topicName_shopping => 'Shopping';

  @override
  String get topicSub_shopping =>
      'haggling, sizes and colors, returns, night markets';

  @override
  String get topicName_transport => 'Transport';

  @override
  String get topicSub_transport =>
      'Grab, the BTS, motorbike taxis, songthaews, traffic';

  @override
  String get topicName_health => 'Health';

  @override
  String get topicSub_health =>
      'describing symptoms, pharmacies, massage, check-ups';

  @override
  String get topicName_weather => 'Weather';

  @override
  String get topicSub_weather => 'heat, rainy season, typhoons, sun protection';

  @override
  String get topicName_hobbies => 'Hobbies';

  @override
  String get topicSub_hobbies =>
      'Muay Thai, music, movies, golf, social media, games';

  @override
  String get topicName_school => 'School';

  @override
  String get topicSub_school =>
      'in class, homework, exams, after school, language school';

  @override
  String get topicName_religion => 'Religion and faith';

  @override
  String get topicSub_religion =>
      'temple etiquette, almsgiving, amulets, speaking to monks, Buddhist holidays';

  @override
  String get topicName_festivals => 'Traditions and festivals';

  @override
  String get topicSub_festivals =>
      'Songkran, Loy Krathong, royal ceremonies, regional dishes';

  @override
  String get topicName_etiquette => 'Etiquette';

  @override
  String get topicSub_etiquette =>
      'when to wai, polite speech, taboos, table manners, gifts';

  @override
  String get topicName_life => 'Living in Thailand';

  @override
  String get topicSub_life =>
      'shopping, transport, health, family, weather, food';

  @override
  String get topicName_thaiTravel => 'Traveling in Thailand';

  @override
  String get topicSub_thaiTravel =>
      'sightseeing, hotels, transport, shopping, food';

  @override
  String get topicName_oshi => 'Fan life';

  @override
  String get topicSub_oshi =>
      'concerts, tickets, merch, fan meets, waiting for idols';

  @override
  String get styleName_news => 'News';

  @override
  String get styleName_spoken => 'Colloquial';

  @override
  String get styleName_polite => 'Polite';

  @override
  String get styleName_sns => 'Texts and social media';

  @override
  String get styleName_narrative => 'Narrative and literary';

  @override
  String get vocabLevelIntro => 'Starter';

  @override
  String get vocabLevelBeginner => 'Beginner';

  @override
  String get vocabLevelUpperBeginner => 'Upper beginner';

  @override
  String get vocabLevelIntermediate => 'Intermediate';

  @override
  String get vocabLevelAdvanced => 'Advanced';

  @override
  String get vocabSeePremium => 'See Premium';

  @override
  String get commonClose => 'Close';

  @override
  String get paywallTitle => 'Premium';

  @override
  String get paywallSignInRequired => 'Sign-in required';

  @override
  String get paywallSignInForPurchase =>
      'Sign in to keep your purchase when you change devices.';

  @override
  String get paywallSignInForRestore =>
      'Sign in with the account used for the purchase.';

  @override
  String get paywallActive => 'You\'re subscribed to the Premium plan';

  @override
  String get paywallSubscribe => 'Get Premium';

  @override
  String get paywallPlanMonthlyTitle => 'Monthly';

  @override
  String get paywallPlanMonthlyNote => 'Renews monthly. Cancel anytime.';

  @override
  String paywallPlanMonthlyPrice(String price) {
    return '$price / month';
  }

  @override
  String get paywallPlanYearlyTitle => 'Yearly';

  @override
  String get paywallPlanYearlyNote => 'Renews yearly. Cancel anytime.';

  @override
  String paywallPlanYearlyPrice(String price) {
    return '$price / year';
  }

  @override
  String paywallPlanYearlySave(int percent) {
    return 'Save $percent%';
  }

  @override
  String get paywallPlanLifetimeTitle => 'Lifetime';

  @override
  String get paywallPlanLifetimeNote => 'One payment. No renewal.';

  @override
  String get paywallPurchaseCta => 'Choose this plan';

  @override
  String get paywallChangeToLifetimeCta => 'Switch to lifetime';

  @override
  String get paywallLifetimeNote => 'A one-time payment. No renewals.';

  @override
  String paywallMonthlyToLifetimeNote(String store) {
    String _temp0 = intl.Intl.selectLogic(
      store,
      {
        'android':
            'Buying the lifetime plan does not automatically cancel your current subscription. Cancel it separately in your Google Play subscriptions.',
        'other':
            'Buying the lifetime plan does not automatically cancel your current subscription. Cancel it separately in your App Store account settings.',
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
            'Your subscription renews automatically at the same price unless you cancel before the next renewal date. You can manage or cancel it in your Google Play subscriptions.',
        'other':
            'Your subscription renews automatically. You can cancel up to 24 hours before the period ends. Renewals are charged within 24 hours of the period ending, and you can manage or cancel from your App Store account settings.',
      },
    );
    return '$_temp0';
  }

  @override
  String paywallLeadScoreUp(int diff) {
    return '+$diff words!\nNo limits with Premium.';
  }

  @override
  String get paywallLeadFirstSet =>
      'One more set is free today.\nNo limits with Premium.';

  @override
  String get paywallTrialBadge => 'First-time offer';

  @override
  String paywallTrialHeadline(int days) {
    return '$days-day free Premium trial';
  }

  @override
  String paywallTrialCta(int days) {
    return 'Start $days-day free trial';
  }

  @override
  String paywallTrialTermsMonthly(int days, String price) {
    return 'Free for $days days, then $price per month, renewing automatically. Cancel at least 24 hours before the trial ends to avoid being charged.';
  }

  @override
  String paywallTrialTermsYearly(int days, String price) {
    return 'Free for $days days, then $price per year, renewing automatically. Cancel at least 24 hours before the trial ends to avoid being charged.';
  }

  @override
  String get paywallPlanCurrent => 'Current plan';

  @override
  String get paywallChangeToYearlyCta => 'Switch to yearly';

  @override
  String get paywallChangeToMonthlyCta => 'Switch to monthly';

  @override
  String paywallChangeToYearlyNote(String store) {
    String _temp0 = intl.Intl.selectLogic(
      store,
      {
        'android':
            'You\'ll switch to the yearly plan right away and be charged the yearly price. The unused part of your monthly plan is added to your yearly plan.',
        'other':
            'You\'ll switch to the yearly plan right away. Apple refunds the unused part of your monthly plan.',
      },
    );
    return '$_temp0';
  }

  @override
  String paywallChangeToMonthlyNote(String store) {
    String _temp0 = intl.Intl.selectLogic(
      store,
      {
        'android':
            'You\'ll switch to the monthly plan right away. You won\'t be charged until your paid yearly period ends, then it renews monthly.',
        'other':
            'You\'ll switch to the monthly plan when your current yearly plan ends. Until then, you keep the yearly plan.',
      },
    );
    return '$_temp0';
  }

  @override
  String get paywallCancelSubscriptionNote =>
      'You own the lifetime plan, but your subscription is still set to renew. Cancel it to stop being charged.';

  @override
  String get paywallManageSubscriptions => 'Cancel subscription';

  @override
  String get paywallFairUseNote =>
      '*On days with very heavy use, creating new sentences may pause until the next day.';

  @override
  String get paywallRestore => 'Restore purchase';

  @override
  String paywallPriceYen(String amount) {
    return '¥$amount / month';
  }

  @override
  String paywallPrice(String currency, String amount) {
    return '$currency $amount / month';
  }

  @override
  String get interviewIntroTitle => 'Four quick questions';

  @override
  String get interviewIntroBody =>
      'Answer four questions for personalized learning tips.';

  @override
  String get interviewHaveAccount => 'Have an account? Sign in';

  @override
  String get interviewNoExistingAccount =>
      'We couldn\'t find any history for this account. If you\'re new, tap Start to begin (you can sign in later in Settings).';

  @override
  String get interviewIntroStart => 'Start';

  @override
  String interviewStepLabel(int current, int total) {
    return '$current / $total';
  }

  @override
  String get interviewLevelQuestion => 'How much Thai do you know?';

  @override
  String get interviewLevelNone => 'I\'m new to Thai';

  @override
  String get interviewLevelChars => 'I can read a few letters';

  @override
  String get interviewLevelWords => 'I know words and greetings';

  @override
  String get interviewLevelConv => 'I can have everyday conversations';

  @override
  String get interviewGoalQuestion => 'Where do you want to use Thai?';

  @override
  String get interviewGoalTravel => 'For travel';

  @override
  String get interviewGoalWork => 'At work';

  @override
  String get interviewGoalLive => 'Living in Thailand';

  @override
  String get interviewGoalCulture => 'For dramas and music';

  @override
  String get interviewTimeQuestion => 'How long can you study daily?';

  @override
  String get interviewTimeShort => 'Just a few minutes';

  @override
  String get interviewTimeMedium => 'About 10 minutes';

  @override
  String get interviewTimeLong => '30 minutes or more';

  @override
  String get interviewStruggleQuestion => 'What\'s hard about Thai?';

  @override
  String get interviewStruggleNone => 'I just started';

  @override
  String get interviewStruggleScript => 'I can\'t read the letters';

  @override
  String get interviewStruggleTone => 'Tones are hard';

  @override
  String get interviewStruggleVocab => 'I forget words';

  @override
  String get philosophyHeading => 'How it works';

  @override
  String get philosophy1None =>
      'Start with each sentence\'s **sound and meaning**, then learn **Thai script** by recognizing its shapes.';

  @override
  String get philosophy1Chars =>
      'Each sentence is **broken down word by word** with meanings and pronunciation, helping you read more on your own.';

  @override
  String get philosophy1Words =>
      'Sentences match your **vocabulary score**, from basic greetings to everyday expressions.';

  @override
  String get philosophy1Conv =>
      'Your **quiz results** set sentence difficulty; more correct answers bring more words.';

  @override
  String get philosophyKeyWord =>
      'Each sentence shows **one target word** in context.';

  @override
  String get philosophy2None =>
      'No need to read Thai yet; you\'ll learn **how spelling affects tone**. If readings are unclear, try the pronunciation guide in Settings.';

  @override
  String get philosophy2Script =>
      'In Thai, **spelling determines tone**; see the rules for each word. The pronunciation guide in Settings explains the app\'s readings and tricky sounds.';

  @override
  String get philosophy2Tone =>
      'Use **pronunciation practice** to compare your tones with the model. You can check the tone rules in the tone guide in Settings.';

  @override
  String get philosophy2Vocab =>
      '**Quizzes** track each word; words you haven\'t mastered return later.';

  @override
  String get philosophy3Travel =>
      '**With Premium**, choose “Traveling in Thailand” for sentences you can use on your trip — sightseeing, getting around, shopping and more.';

  @override
  String get philosophy3Work =>
      '**With Premium**, choose “Work” for workplace sentences.';

  @override
  String get philosophy3Live =>
      '**With Premium**, choose “Living in Thailand” for sentences you can use in daily life — shopping, transport, family and more.';

  @override
  String get philosophy3Culture =>
      '**With Premium**, choose “Thai BL dramas” or “Fan life” to learn expressions from shows and fan activities.';

  @override
  String get philosophy3TimeShort =>
      '**In a few minutes**, read a sentence and take its quiz.';

  @override
  String get philosophy3TimeMedium =>
      '**In ten minutes**, add sentences, practice pronunciation, and review words.';

  @override
  String get philosophy3TimeLong =>
      '**In thirty minutes**, also review past sentences and tone rules.';

  @override
  String get philosophyStart => 'See how it works';

  @override
  String get notifCoachTitle => 'Make Thai practice a daily habit';

  @override
  String get notifCoachHabit =>
      'Get new example sentences at your chosen time to help you keep learning';

  @override
  String get notifCoachNow => 'now';

  @override
  String get notifCoachSampleTitle => '🇹🇭 ขอบคุณ (thank you)';

  @override
  String get notifCoachSampleBody => '→ Thank you for the coffee';

  @override
  String get notifCoachEnable => 'Enable notifications';

  @override
  String get notifCoachLater => 'Not now';

  @override
  String get notifCoachEnabled =>
      'Your sentence will arrive daily at the time set in Settings.';

  @override
  String get notifCoachStillQuiet =>
      'Notifications will arrive quietly in Notification Center.';

  @override
  String get commonGotIt => 'Got it';

  @override
  String get premiumHint1Title =>
      'Pronunciation and vocabulary, as much as you like';

  @override
  String get premiumHint1Body =>
      'No limits on sentences, pronunciation checks, or vocabulary score. Pick your themes too';

  @override
  String get signInReminderTitle => 'Protect your progress';

  @override
  String get signInReminderMessage =>
      'Sign in to save progress across devices; without an account, it\'s deleted after three inactive days.';

  @override
  String get signInReminderBanner =>
      'Protect your progress\nWithout an account, it\'s deleted after three inactive days.';

  @override
  String get commonLater => 'Later';

  @override
  String get signIn => 'Sign in';

  @override
  String get signInSheetMessage => 'Save progress across devices.';

  @override
  String get signInWithApple => 'Sign in with Apple';

  @override
  String get signInWithGoogle => 'Sign in with Google';

  @override
  String get quizOfferToQuiz => 'Start quiz';

  @override
  String get quizOfferOneQuestion => 'Quick check';

  @override
  String get quizOfferBody => 'Quiz yourself on the target word.';

  @override
  String get quizOfferTryOne => 'Check';

  @override
  String get audioRepeat => 'Repeat';

  @override
  String get audioOnce => 'Once';

  @override
  String get audioSpeed => 'Playback speed';

  @override
  String get audioPause => 'Pause';

  @override
  String get audioPlay => 'Play';

  @override
  String audioModeHint(String mode) {
    return '$mode. Hold to change playback mode';
  }

  @override
  String get audioModeRepeat => 'on repeat';

  @override
  String get audioModeOnce => 'playing once';

  @override
  String get audioPosition => 'Playback position';

  @override
  String get pronunciationTitle => 'Say it aloud';

  @override
  String get pronunciationHoldToSpeak => 'Hold to speak';

  @override
  String get pronunciationRecording => 'Recording… release to check';

  @override
  String get pronunciationAnalyzing => 'Checking…';

  @override
  String get pronunciationRetry => 'Try again';

  @override
  String pronunciationCapTitle(int count) {
    return 'Up to $count pronunciation checks a day';
  }

  @override
  String pronunciationCapBody(int count) {
    return 'You get $count more tomorrow.\nPremium has no limit.';
  }

  @override
  String get pronunciationCapCta => 'Continue with Premium';

  @override
  String pronunciationRemainingToday(int count) {
    return '$count checks left today';
  }

  @override
  String get pronunciationReference => 'Model';

  @override
  String get pronunciationYours => 'You';

  @override
  String pronunciationScore(int score) {
    return 'Score $score';
  }

  @override
  String get pronunciationVerdictCorrect => 'Correct';

  @override
  String get pronunciationVerdictClose => 'Close';

  @override
  String get pronunciationVerdictWrong => 'Incorrect';

  @override
  String get pronunciationVerdictUnscored => 'Couldn\'t check';

  @override
  String get pronunciationTooQuiet =>
      'Couldn\'t hear you. Try somewhere quieter.';

  @override
  String get pronunciationNoSpeakerRange =>
      'Couldn\'t detect your pitch. Try again.';

  @override
  String get pronunciationNoSyllables =>
      'Pronunciation practice unavailable for this sentence.';

  @override
  String get pronunciationMonotone =>
      'Your pitch barely moved. Listen to the model, then say it again with the rises and falls.';

  @override
  String get pronunciationCaptureFailed =>
      'No microphone audio detected. Try again.';

  @override
  String get pronunciationPermissionTitle => 'Microphone access needed';

  @override
  String get pronunciationPermissionBody =>
      'We use the microphone to check your pronunciation. Your audio is processed entirely on this device and is never uploaded.';

  @override
  String get pronunciationPermissionOpenSettings => 'Open Settings';

  @override
  String get ttsThaiVoiceMissing =>
      'Your text-to-speech engine has no Thai voice. Download the voice data to hear the examples.';

  @override
  String get ttsThaiVoiceInstall => 'Download';

  @override
  String get pronunciationSpeechRecognized =>
      'Consonants and vowels: recognized';

  @override
  String get pronunciationSpeechMissing =>
      'Consonants and vowels: not recognized';

  @override
  String get pronunciationSpeechUnavailable =>
      'Can\'t check consonants or vowels now — tones only';

  @override
  String get pronunciationSpeechNoAsset =>
      'Thai dictation isn\'t installed — showing tones only';

  @override
  String pronunciationSpeechNoAssetHow(String store) {
    String _temp0 = intl.Intl.selectLogic(
      store,
      {
        'android':
            'Add Thai to on-device speech recognition in your device settings to enable it.',
        'other':
            'Add the Thai keyboard under Settings → General → Keyboard, then turn on Enable Dictation.',
      },
    );
    return '$_temp0';
  }

  @override
  String get pronunciationSpeechAuthDenied =>
      'Speech recognition isn\'t allowed — showing tones only';

  @override
  String get pronunciationSpeechAndroid =>
      'Consonant and vowel checks need Android 13+ — tones only';

  @override
  String get pronunciationCoachLead => 'Fix this next';

  @override
  String get pronunciationCoachShapeMid => 'Mid tone: keep it flat throughout';

  @override
  String get pronunciationCoachShapeLow =>
      'Low tone: stay low and drift down slightly';

  @override
  String get pronunciationCoachShapeFalling =>
      'Falling tone: start high and fall fully';

  @override
  String get pronunciationCoachShapeHigh => 'High tone: keep rising to the end';

  @override
  String get pronunciationCoachShapeRising =>
      'Rising tone: dip, then rise fully';

  @override
  String get pronunciationCoachStepRising =>
      'Rising tone: start low, then rise fully';

  @override
  String pronunciationCoachStepUp(String tone) {
    return '$tone: start higher than the sound before it';
  }

  @override
  String pronunciationCoachStepSame(String tone) {
    return '$tone: start at about the same height as the sound before';
  }

  @override
  String pronunciationCoachStepDown(String tone) {
    return '$tone: start lower than the sound before it';
  }

  @override
  String pronunciationCoachNotRecognized(String word) {
    return 'Couldn\'t recognize \"$word\". Say it more clearly.';
  }

  @override
  String pronunciationSegmentUnaspirated(
      String word, String label, String aspirated) {
    return 'Say the $label in \"$word\" with no puff of air — with air it sounds like $aspirated.';
  }

  @override
  String pronunciationSegmentFinalP(String word) {
    return 'End \"$word\" with your lips closed — don\'t release it or add a vowel.';
  }

  @override
  String pronunciationSegmentFinalT(String word) {
    return 'End \"$word\" with your tongue tip in place — don\'t release it or add a vowel.';
  }

  @override
  String pronunciationSegmentFinalK(String word) {
    return 'End \"$word\" by stopping at the back of the throat — don\'t release it or add a vowel.';
  }

  @override
  String pronunciationSegmentNgInitial(String word) {
    return 'Start \"$word\" with ง through the nose — don\'t add an \"n\" before it.';
  }

  @override
  String pronunciationSegmentFinalNg(String word) {
    return 'End \"$word\" through the nose with your mouth open (-ng), not with closed lips.';
  }

  @override
  String pronunciationSegmentFinalN(String word) {
    return 'End \"$word\" with your tongue tip behind your teeth (-n), so it doesn\'t become -ng.';
  }

  @override
  String pronunciationSegmentFinalM(String word) {
    return 'End \"$word\" with your lips closed (-m).';
  }

  @override
  String pronunciationSegmentVowelAe(String word) {
    return 'For the vowel in \"$word\", open your mouth wider and stretch it sideways, past \"e\" (ɛ).';
  }

  @override
  String pronunciationSegmentVowelOe(String word) {
    return 'For the vowel in \"$word\", hardly move your mouth at all — a muffled \"uh\" (ə).';
  }

  @override
  String pronunciationSegmentVowelAw(String word) {
    return 'For the vowel in \"$word\", make your lips a bigger, rounder circle than for \"o\" (ɔ).';
  }

  @override
  String pronunciationSegmentVowelUe(String word) {
    return 'For the vowel in \"$word\", shape your mouth for \"ee,\" then say \"oo\" (ʉ).';
  }

  @override
  String pronunciationSummaryRecognized(int ok, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total words recognized',
      one: '1 word recognized',
    );
    return '$ok of $_temp0';
  }

  @override
  String pronunciationNextFocus(String word) {
    return 'Fix \"$word\" next';
  }

  @override
  String get pronunciationTierPass => 'Passed';

  @override
  String get pronunciationTierNative => 'Native level';

  @override
  String pronunciationToPass(int points) {
    return '$points more to pass';
  }

  @override
  String pronunciationToNative(int points) {
    return '$points more to native level';
  }

  @override
  String pronunciationNativeFirst(int score) {
    return 'First time scoring $score+ on this sentence';
  }

  @override
  String get pronunciationNativeAgain => 'Already reached on this sentence';

  @override
  String get pronunciationCountCorrect => 'OK';

  @override
  String get pronunciationCountClose => 'Close';

  @override
  String get pronunciationCountWrong => 'Fix';

  @override
  String get pronunciationTapWordHintDetail =>
      'Tap a word to compare with the model';

  @override
  String get pronunciationListenModelWord => 'Listen to the model';

  @override
  String get errQuizGenerationFailed => 'Couldn\'t create quiz. Try again.';

  @override
  String get quotaQuizReached => 'No more new quizzes today.';

  @override
  String get quotaSentencePremiumDailyReached =>
      'You studied a lot today! That was the last new sentence for today.\nReread past sentences from the top right of the Words tab.';

  @override
  String get quotaSentenceReached =>
      'That\'s all the new sentences for today.\nReread past sentences from the top right of the Words tab.';

  @override
  String get errAuth => 'Authentication failed. Restart the app.';

  @override
  String get errNetwork => 'Couldn\'t connect. Check your internet.';

  @override
  String get errTimeout => 'Request timed out. Try again.';

  @override
  String get errServer => 'Server unavailable. Try again later.';

  @override
  String get errSentenceGenerationFailed =>
      'Couldn\'t create sentence. Try again.';

  @override
  String get errLoadFailed => 'Couldn\'t load data';

  @override
  String get errLoadFailedRetry => 'Couldn\'t load data. Try again.';

  @override
  String errUnexpected(String error) {
    return 'Unexpected error: $error';
  }

  @override
  String get errSignInRequiredForPremium => 'Sign in to use Premium';

  @override
  String get errProductLoadFailed => 'Couldn\'t load purchase options';

  @override
  String get errPurchaseStartFailed => 'Couldn\'t start the purchase';

  @override
  String errStoreUnavailable(String store) {
    String _temp0 = intl.Intl.selectLogic(
      store,
      {
        'android': 'Couldn\'t reach Google Play',
        'other': 'Couldn\'t reach the App Store',
      },
    );
    return '$_temp0';
  }

  @override
  String get errNothingToRestore => 'No purchases to restore';

  @override
  String get errRestoreFailed => 'Couldn\'t restore purchases';

  @override
  String get errGoogleSignInFailed => 'Couldn\'t sign in with Google';

  @override
  String get errAppleSignInFailed => 'Couldn\'t sign in with Apple';

  @override
  String get errSignOutFailed => 'Couldn\'t sign out';

  @override
  String get errDeleteAccountFailed => 'Couldn\'t delete the account';

  @override
  String quotaResetInHours(int hours, int minutes) {
    return 'Resets in ${hours}h ${minutes}m';
  }

  @override
  String quotaUpsellTitle(int sets) {
    return 'You finished today\'s $sets sets!';
  }

  @override
  String get quotaUpsellTitleMidSet => 'You\'ve used today\'s free sentences';

  @override
  String get quotaUpsellBody =>
      'With Premium, you can review tricky words again and again until they stick.';

  @override
  String get quotaUpsellCta => 'Learn unlimited with Premium';

  @override
  String quotaUpsellResetHours(int hours, int minutes) {
    return 'Resets in ${hours}h ${minutes}m';
  }

  @override
  String quotaUpsellResetMinutes(int minutes) {
    return 'Resets in $minutes min';
  }

  @override
  String quotaResetInMinutes(int minutes) {
    return 'Resets in ${minutes}m';
  }

  @override
  String shareTopic(String value) {
    return 'Situation: $value';
  }

  @override
  String shareStyle(String value) {
    return 'Style: $value';
  }

  @override
  String shareEmotion(String value) {
    return 'Tone: $value';
  }

  @override
  String shareUsage(String value) {
    return 'Usage: $value';
  }

  @override
  String shareCulture(String value) {
    return 'Culture: $value';
  }

  @override
  String get contactSent => 'Message sent. Thanks!';

  @override
  String get contactFailed => 'Couldn\'t send message. Try again later.';

  @override
  String get contactName => 'Your name (optional)';

  @override
  String get contactEmail => 'Email (optional)';

  @override
  String get contactEmailInvalid => 'Enter a valid email';

  @override
  String get contactBody => 'Your message';

  @override
  String get contactBodyRequired => 'Enter a message';

  @override
  String get contactSubmit => 'Send';

  @override
  String get contactAnonymousHint =>
      'Leave email blank to send anonymously. We won\'t be able to reply.';

  @override
  String get contactSurveyTitle => 'Take a 1-minute survey';

  @override
  String get contactSurveySubtitle => 'Help us improve the app';

  @override
  String get consonantClassHigh => 'High class';

  @override
  String get consonantClassMiddle => 'Mid class';

  @override
  String get consonantClassLow => 'Low class';

  @override
  String get commonUnknownShort => 'Unknown';

  @override
  String get toneMarkNone => 'No tone mark';

  @override
  String get toneMarkMaiEk => 'Mai ek';

  @override
  String get toneMarkMaiTho => 'Mai tho';

  @override
  String get toneMarkMaiTri => 'Mai tri';

  @override
  String get toneMarkMaiChattawa => 'Mai chattawa';

  @override
  String get toneMarkSymbolNone => 'None';

  @override
  String get syllableLive => 'Live syllable';

  @override
  String get syllableDead => 'Dead syllable';

  @override
  String get syllableDeadShort => 'Dead (short vowel)';

  @override
  String get syllableDeadLong => 'Dead (long/compound vowel)';

  @override
  String get syllableLiveDesc =>
      'Ends in a long vowel, or in -m, -n, -ng, -y, or -w';

  @override
  String get syllableDeadDesc =>
      'A short vowel with no final consonant, or ends in -p, -t, or -k';

  @override
  String get toneMid => 'Mid tone';

  @override
  String get toneLow => 'Low tone';

  @override
  String get toneFalling => 'Falling tone';

  @override
  String get toneHigh => 'High tone';

  @override
  String get toneRising => 'Rising tone';

  @override
  String get toneAnalyzerEmptyWord => 'The word is empty';

  @override
  String get toneDialogTitle => 'Script details';

  @override
  String get toneSyllableBreakdown => 'Syllables';

  @override
  String toneSyllableNumber(int number) {
    return 'Syllable $number';
  }

  @override
  String get toneMainConsonant => 'Initial';

  @override
  String get toneSyllableType => 'Syllable type';

  @override
  String get toneResultPrefix => 'Result: ';

  @override
  String get toneMarkLabel => 'Tone mark';

  @override
  String get toneResultTone => 'Result';

  @override
  String toneShiftFor(String consonantClass) {
    return 'Tone shifts for $consonantClass';
  }

  @override
  String toneShiftTableFor(String consonantClass) {
    return 'Tone chart for $consonantClass';
  }

  @override
  String get toneRareUsage => 'Exception (rare in modern Thai)';

  @override
  String get toneAppliedRule => '= rule used for this word';

  @override
  String get toneLearnMore => 'More about tones';

  @override
  String get toneRuleException => '(exception)';

  @override
  String toneExamplePrefix(String value) {
    return 'Example: $value';
  }

  @override
  String get toneGuideOfferTitle => 'You said tones are hard';

  @override
  String get toneGuideOfferBody =>
      'See all five tones and the rules behind them';

  @override
  String get vocabRetestOfferTitle => 'Welcome back';

  @override
  String get vocabRetestOfferBody =>
      'Retake the vocabulary test to match sentences to your current level.';

  @override
  String get toneGuideTitle => 'Thai tone guide';

  @override
  String get toneGuideHeading => 'Thai tones';

  @override
  String get toneGuideIntro =>
      'Thai has five meaning-changing tones, determined by consonant class, tone mark, and syllable type.';

  @override
  String get toneGuideFiveTones => 'The five tones';

  @override
  String get toneGuideConsonantClasses => 'Consonant classes';

  @override
  String get toneLeadingHBody =>
      'When ห comes before certain low-class consonants, it\'s silent and high-class tone rules apply.';

  @override
  String get toneGuideToneMarks => 'Tone marks';

  @override
  String get toneGuideSyllableTypes => 'Syllable types';

  @override
  String get toneGuideShiftTable => 'Tone chart';

  @override
  String get toneGuideShiftTableIntro =>
      'See how class, tone mark, and syllable type set the tone.';

  @override
  String toneGuideLetterCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count letters',
      one: '1 letter',
    );
    return '$_temp0';
  }

  @override
  String get toneMidDesc => 'Flat, steady pitch.';

  @override
  String get toneMidExample => 'กา (gaa) crow';

  @override
  String get toneLowDesc => 'Starts low and falls slightly.';

  @override
  String get toneLowExample => 'ก่า (gàa) galangal';

  @override
  String get toneFallingDesc => 'Drops from high to low.';

  @override
  String get toneFallingExample => 'ก้า (gâa) step';

  @override
  String get toneHighDesc => 'Starts high and rises.';

  @override
  String get toneHighExample => 'ก๊า (gáa) sentence-final particle';

  @override
  String get toneRisingDesc => 'Rises from low to high.';

  @override
  String get toneRisingExample => 'ก๋า (gǎa) sentence-final particle';

  @override
  String get toneMarkMaiEkDesc =>
      'The first tone mark. The tone it produces depends on the consonant class.';

  @override
  String get toneMarkMaiThoDesc =>
      'The second tone mark. The tone it produces depends on the consonant class.';

  @override
  String get toneMarkMaiTriDesc =>
      'The third tone mark. Used with mid-class consonants; rare with low- or high-class ones.';

  @override
  String get toneMarkMaiChattawaDesc =>
      'The fourth tone mark. Used with mid-class consonants; rare with low- or high-class ones.';

  @override
  String get loadingNextTip => 'Next tip';

  @override
  String get loadingReadSentence => 'Read the sentence';

  @override
  String get loadingStartSummaryQuiz => 'Start the review quiz';

  @override
  String get loadTip_toneSuay_head => 'Rising pitch means \"beautiful\"';

  @override
  String get loadTip_toneSuay_thai =>
      'สวย sǔuai (rising) beautiful\nซวย suuai (mid) unlucky';

  @override
  String get loadTip_toneSuay_point => 'A flat pitch means \"unlucky\"';

  @override
  String get loadTip_maiPenRai_head => 'The phrase you hear most';

  @override
  String get loadTip_maiPenRai_thai => 'ไม่เป็นไร mâi-pen-rai';

  @override
  String get loadTip_maiPenRai_point =>
      'It\'s OK / Don\'t worry / You\'re welcome';

  @override
  String get loadTip_silentMark_head => 'The \"silent\" mark';

  @override
  String get loadTip_silentMark_thai => 'เบอร์ bəə ＝ number';

  @override
  String get loadTip_silentMark_point => 'Letters marked with ◌์ are silent';

  @override
  String get loadTip_number11_head => 'A final 1 is \"et\"';

  @override
  String get loadTip_number11_thai => 'สิบเอ็ด sìp-èt ＝ 11';

  @override
  String get loadTip_number11_point => 'In 11, 21, 31…, the final 1 is เอ็ด èt';

  @override
  String get loadTip_classifier_head => 'Thai has counters too';

  @override
  String get loadTip_classifier_thai => 'หมาสองตัว mǎa-sɔ̌ɔng-tuua\n＝ two dogs';

  @override
  String get loadTip_classifier_point => 'The counter comes after the number';

  @override
  String get loadTip_price_head => 'Your go-to market phrase';

  @override
  String get loadTip_price_thai =>
      'อันนี้เท่าไร an-níi-thâw-rai\n＝ How much is this?';

  @override
  String get loadTip_price_point => 'Add ครับ khráp／คะ khá to be polite';

  @override
  String get loadTip_wai_head => 'The wai greeting';

  @override
  String get loadTip_wai_thai => 'ไหว้ wâi';

  @override
  String get loadTip_wai_point => 'Hands go higher for elders (nose level)';

  @override
  String get loadTip_finalEight_head => 'Words end in only 8 sounds';

  @override
  String get loadTip_finalEight_thai => 'บ ป พ ภ ฟ → all p at the end';

  @override
  String get loadTip_finalEight_point => 'k t p n m ng y w — that\'s all';

  @override
  String get loadTip_pronoun_head => '\"I\" depends on gender';

  @override
  String get loadTip_pronoun_thai => 'ผม phǒm (men)\nดิฉัน dì-chǎn (women)';

  @override
  String get loadTip_pronoun_point => 'Casually: ฉัน chǎn';

  @override
  String get loadTip_politeEnding_head =>
      'Women\'s polite ending changes in questions';

  @override
  String get loadTip_politeEnding_thai =>
      'ค่ะ khâ (answering)\nคะ khá (asking)';

  @override
  String get loadTip_politeEnding_point => 'Men keep ครับ khráp';

  @override
  String get loadTip_aiTwoLetters_head => 'Two letters for \"ai\"';

  @override
  String get loadTip_aiTwoLetters_thai => 'ไป pai go\nใจ jai heart';

  @override
  String get loadTip_aiTwoLetters_point =>
      'Only 20 words use ใ; the rest use ไ';

  @override
  String get loadTip_thaiDigits_head => 'Thailand\'s own digits';

  @override
  String get loadTip_thaiDigits_thai => '๑ ๒ ๓ ＝ 1 2 3';

  @override
  String get loadTip_thaiDigits_point =>
      'Seen at temples, on documents and price tags';

  @override
  String get loadTip_kinKhaaw_head => 'A greeting, not an invitation';

  @override
  String get loadTip_kinKhaaw_thai =>
      'กินข้าวหรือยัง kin-khâaw-rʉ̌ʉ-yang\n＝ Have you eaten?';

  @override
  String get loadTip_kinKhaaw_point => 'Reply: กินแล้ว kin-lɛ́ɛw';

  @override
  String get loadTip_aroi_head => 'Say this after eating';

  @override
  String get loadTip_aroi_thai => 'อร่อยมาก à-rɔ̀ɔi-mâak\n＝ really delicious';

  @override
  String get loadTip_aroi_point => 'Shop owners love hearing it';

  @override
  String get loadTip_khothot_head => '\"Excuse me\" to call someone, too';

  @override
  String get loadTip_khothot_thai => 'ขอโทษ khɔ̌ɔ-thôot';

  @override
  String get loadTip_khothot_point => 'To apologize, get attention, or pass by';

  @override
  String get loadTip_chaiMai_head => 'Answer \"yes\" with the verb';

  @override
  String get loadTip_chaiMai_thai => 'ไปไหม pai-mǎi ＝ Going?\n→ ไป pai ＝ Going';

  @override
  String get loadTip_chaiMai_point => 'Repeat the verb instead of \"yes\"';

  @override
  String get loadTip_maiEkTho_head => 'Same mark ◌้, different sound';

  @override
  String get loadTip_maiEkTho_thai =>
      'บ้าน bâan (falling) house\nน้ำ náam (high) water';

  @override
  String get loadTip_maiEkTho_point =>
      'The letter it sits on makes it falling or high';

  @override
  String get loadTip_eating_head => 'How Thais eat';

  @override
  String get loadTip_eating_thai => 'ช้อน chɔ́ɔn spoon\nส้อม sɔ̂ɔm fork';

  @override
  String get loadTip_eating_point =>
      'Eat with the spoon; the fork just pushes food';

  @override
  String get loadTip_temple_head => 'Temple manners';

  @override
  String get loadTip_temple_thai => 'วัด wát ＝ temple';

  @override
  String get loadTip_temple_point => 'Remove shoes; cover shoulders and knees';

  @override
  String get loadTip_songkran_head => 'Thai New Year is in April';

  @override
  String get loadTip_songkran_thai => 'สงกรานต์ sǒng-kraan';

  @override
  String get loadTip_songkran_point => 'April 13–15, with water fights';

  @override
  String get loadTip_loyKrathong_head => 'Loy Krathong';

  @override
  String get loadTip_loyKrathong_thai => 'ลอยกระทง lɔɔi-krà-thong';

  @override
  String get loadTip_loyKrathong_point =>
      'Floating baskets on rivers under the full moon';

  @override
  String get loadTip_cluster_head => 'Two consonants in one breath';

  @override
  String get loadTip_cluster_thai => 'ปลา plaa fish\nกรุง krung capital';

  @override
  String get loadTip_cluster_point => 'Say \"plaa\", not \"pu-laa\"';

  @override
  String get loadTip_ueaVowel_head => 'A tricky vowel';

  @override
  String get loadTip_ueaVowel_thai => 'เรือ rʉʉa ＝ boat';

  @override
  String get loadTip_ueaVowel_point =>
      'Lips spread like \"ee\", say \"oo\", then \"a\"';

  @override
  String get loadTip_tha_head => '\"She\" and \"you\" are one word';

  @override
  String get loadTip_tha_thai => 'เธอ thəə';

  @override
  String get loadTip_tha_point => 'Everywhere in songs and dramas';

  @override
  String get loadTip_555_head => '\"LOL\" is 555';

  @override
  String get loadTip_555_thai => 'ห้า hâa ＝ 5';

  @override
  String get loadTip_555_point => '5 sounds like laughter';

  @override
  String get loadTip_maiYamok_head => 'The \"say it again\" mark';

  @override
  String get loadTip_maiYamok_thai => 'เด็กๆ dèk-dèk ＝ kids';

  @override
  String get loadTip_maiYamok_point => 'ๆ repeats the word before it';

  @override
  String get loadTip_noSpaces_head => 'No spaces between words';

  @override
  String get loadTip_noSpaces_thai =>
      'กินข้าวผัด kin-khâaw-phàt\n＝ eat fried rice';

  @override
  String get loadTip_noSpaces_point => 'Spaces mark sentence breaks';

  @override
  String get loadTip_finalR_head => 'Final ร and ล sound like n';

  @override
  String get loadTip_finalR_thai => 'อาหาร aa-hǎan ＝ food';

  @override
  String get loadTip_finalR_point => 'r/l at the start, n at the end';

  @override
  String get loadTip_fourS_head => 'Four letters for \"s\"';

  @override
  String get loadTip_fourS_thai => 'ส ซ ศ ษ';

  @override
  String get loadTip_fourS_point =>
      'All read s; ศ and ษ appear in Sanskrit loanwords';

  @override
  String get loadTip_krengJai_head => 'A key Thai feeling';

  @override
  String get loadTip_krengJai_thai => 'เกรงใจ kreeng-jai';

  @override
  String get loadTip_krengJai_point => 'Not wanting to impose on others';

  @override
  String get loadTip_paiNaiMaa_head => '\"Where\'ve you been?\" is a greeting';

  @override
  String get loadTip_paiNaiMaa_thai => 'ไปไหนมา pai-nǎi-maa';

  @override
  String get loadTip_paiNaiMaa_point =>
      'Just say ไปธุระมา pai-thú-rá-maa (\"on an errand\")';

  @override
  String get loadTip_diao_head => '\"Wait\" and \"right back\" in one word';

  @override
  String get loadTip_diao_thai =>
      'เดี๋ยวก่อน dǐiaw-kɔ̀ɔn ＝ wait a sec\nเดี๋ยวมา dǐiaw-maa ＝ be right back';

  @override
  String get loadTip_diao_point =>
      'เดี๋ยว dǐiaw changes with the word after it';

  @override
  String get loadTip_nickname_head => 'Almost everyone has a nickname';

  @override
  String get loadTip_nickname_thai => 'ชื่อเล่น chʉ̂ʉ-lên ＝ nickname';

  @override
  String get loadTip_nickname_point =>
      'Real names are long, so short ones like \"Shrimp\"';

  @override
  String get loadTip_buddhistYear_head => 'Thai years are AD + 543';

  @override
  String get loadTip_buddhistYear_thai => 'พ.ศ. phɔɔ sɔ̌ɔ ＝ Buddhist Era';

  @override
  String get loadTip_buddhistYear_point => '2026 is BE 2569';

  @override
  String get loadTip_thaiTime_head => 'Time words change through the day';

  @override
  String get loadTip_thaiTime_thai => 'สองทุ่ม sɔ̌ɔng-thûm ＝ 8 p.m.';

  @override
  String get loadTip_thaiTime_point =>
      'Evening counts from 7 p.m. as 1 (ทุ่ม thûm)';

  @override
  String get loadTip_rue_head => 'A letter outside the 44 consonants';

  @override
  String get loadTip_rue_thai => 'ฤดู rʉ́-duu ＝ season';

  @override
  String get loadTip_rue_point => 'ฤ acts like a vowel; from Sanskrit';

  @override
  String get loadTip_oAng_head => 'Words starting with a vowel begin with อ';

  @override
  String get loadTip_oAng_thai => 'อ่าน àan ＝ read';

  @override
  String get loadTip_oAng_point => 'อ is silent; it is a seat for the vowel';

  @override
  String get loadTip_similarLetters_head =>
      'Tiny differences, different letters';

  @override
  String get loadTip_similarLetters_thai => 'ด d ／ ต t\nบ b ／ ป p';

  @override
  String get loadTip_similarLetters_point => 'ป\'s line sticks out at the top';

  @override
  String get loadTip_hoNam_head => 'A silent ห changes the pitch';

  @override
  String get loadTip_hoNam_thai => 'มา maa come\nหมา mǎa dog';

  @override
  String get loadTip_hoNam_point =>
      'มา maa is flat; หมา mǎa starts low and rises';

  @override
  String get loadTip_oNam_head => 'Only 4 words have a silent อ';

  @override
  String get loadTip_oNam_thai => 'อยาก yàak ＝ want to';

  @override
  String get loadTip_oNam_point => 'อยู่ yùu, อย่า yàa, อย่าง yàang, อยาก yàak';

  @override
  String get loadTip_sabaai_head => 'Well, relaxed, comfy: one word';

  @override
  String get loadTip_sabaai_thai => 'สบายดีไหม sà-baai-dii-mǎi\n＝ How are you?';

  @override
  String get loadTip_sabaai_point =>
      'สบาย sà-baai alone means \"relaxed, comfy\"';

  @override
  String get loadTip_jaiWords_head => 'Many words are built on \"heart\"';

  @override
  String get loadTip_jaiWords_thai => 'ใจเย็น jai-yen ＝ calm';

  @override
  String get loadTip_jaiWords_point => 'ใจเย็นๆ jai-yen-yen ＝ calm down';

  @override
  String get loadTip_na_head => 'One word softens a sentence';

  @override
  String get loadTip_na_thai => 'ขอบคุณนะ khɔ̀ɔp-khun-ná\n＝ thanks so much';

  @override
  String get loadTip_na_point => 'Adds a warm, friendly touch';

  @override
  String get loadTip_khrapReply_head => 'A polite ending alone means \"yes\"';

  @override
  String get loadTip_khrapReply_thai => 'ครับ khráp／ค่ะ khâ';

  @override
  String get loadTip_khrapReply_point =>
      'For answering a call or nodding along';

  @override
  String get loadTip_jaa_head => 'A soft, friendly \"yeah\"';

  @override
  String get loadTip_jaa_thai => 'จ้า jâa';

  @override
  String get loadTip_jaa_point => 'A casual reply among friends and family';

  @override
  String get loadTip_phiNong_head => 'Strangers become siblings';

  @override
  String get loadTip_phiNong_thai => 'พี่ phîi older\nน้อง nɔ́ɔng younger';

  @override
  String get loadTip_phiNong_point => 'Also used before names';

  @override
  String get loadTip_baht_head => 'Baht and satang';

  @override
  String get loadTip_baht_thai => 'บาท bàat ＝ baht';

  @override
  String get loadTip_baht_point => '100 satang = 1 baht';

  @override
  String get loadTip_order_head => '\"Large\" at street stalls';

  @override
  String get loadTip_order_thai => 'พิเศษ phí-sèet ＝ special';

  @override
  String get loadTip_order_point =>
      'Add it after a dish name for a large (extra cost)';

  @override
  String get loadTip_dayColors_head => 'Each day has a color';

  @override
  String get loadTip_dayColors_thai => 'สีเหลือง sǐi-lʉ̌ʉang ＝ yellow (Monday)';

  @override
  String get loadTip_dayColors_point =>
      'The King was born on a Monday: yellow is royal';

  @override
  String get loadTip_tuktuk_head => 'Agree on the fare first';

  @override
  String get loadTip_tuktuk_thai =>
      'ไป…เท่าไหร่ pai … thâw-rài\n＝ How much to …?';

  @override
  String get loadTip_tuktuk_point => 'Tuk-tuks usually have no meter';

  @override
  String get loadTip_thamPen_head => '\"Can\" vs. \"pretend\": just word order';

  @override
  String get loadTip_thamPen_thai =>
      'ทำเป็นไม่รู้ tham-pen-mâi-rúu ＝ pretend not to know\nทำอาหารเป็น tham-aa-hǎan-pen ＝ can cook';

  @override
  String get loadTip_thamPen_point =>
      'ทำเป็น tham-pen + verb = pretend / verb + เป็น pen = can';

  @override
  String get loadTip_klai_head => '\"Near\" falls, \"far\" stays flat';

  @override
  String get loadTip_klai_thai =>
      'ใกล้ klâi (falling) near\nไกล klai (mid) far';

  @override
  String get loadTip_klai_point => 'Falling or flat flips the meaning';

  @override
  String get loadTip_khaaw_head => '\"Khaaw\": three words by pitch';

  @override
  String get loadTip_khaaw_thai =>
      'ข้าว khâaw (falling) rice\nขาว khǎaw (rising) white';

  @override
  String get loadTip_khaaw_point => 'ข่าว khàaw (low) means \"news\"';

  @override
  String get loadTip_suea_head => '\"Shirt\" falls, \"tiger\" rises';

  @override
  String get loadTip_suea_thai =>
      'เสื้อ sʉ̂ʉa (falling) shirt\nเสือ sʉ̌ʉa (rising) tiger';

  @override
  String get loadTip_suea_point => 'Falling or rising changes the word';

  @override
  String get loadTip_maiMai_head => 'The \"mai ×5\" tongue twister';

  @override
  String get loadTip_maiMai_thai => 'ไม้ใหม่ไม่ไหม้ไหม\nmái-mài-mâi-mâi-mǎi';

  @override
  String get loadTip_maiMai_point => 'Doesn\'t new wood burn?';

  @override
  String get loadTip_puu_head => '\"Crab\" vs. \"grandpa\"';

  @override
  String get loadTip_puu_thai => 'ปู puu (mid) crab\nปู่ pùu (low) grandpa';

  @override
  String get loadTip_puu_point => 'Mid is crab, low is grandpa';

  @override
  String get loadTip_paa_head => '\"Paa\": three words by pitch';

  @override
  String get loadTip_paa_thai =>
      'ปา paa (mid) throw\nป่า pàa (low) forest\nป้า pâa (falling) auntie';

  @override
  String get loadTip_paa_point => 'Mid, low, or falling changes the meaning';

  @override
  String get loadTip_checkBin_head => 'Asking for the bill';

  @override
  String get loadTip_checkBin_thai => 'เช็คบิล chék-bin';

  @override
  String get loadTip_checkBin_point => 'At stalls: เก็บเงินด้วย kèp-ngən-dûuai';

  @override
  String get loadTip_maiPhet_head => 'Ordering your spice level';

  @override
  String get loadTip_maiPhet_thai => 'ไม่เผ็ด mâi-phèt ＝ not spicy';

  @override
  String get loadTip_maiPhet_point =>
      'Thai \"a little spicy\" can be very spicy for visitors';

  @override
  String get loadTip_hongNaam_head => 'The most useful travel phrase';

  @override
  String get loadTip_hongNaam_thai =>
      'ห้องน้ำอยู่ที่ไหน hɔ̂ɔng-náam-yùu-thîi-nǎi\n＝ Where\'s the toilet?';

  @override
  String get loadTip_hongNaam_point => 'ห้องน้ำ hɔ̂ɔng-náam = \"water room\"';

  @override
  String get loadTip_araiKorDai_head => 'How to say \"anything\'s fine\"';

  @override
  String get loadTip_araiKorDai_thai =>
      'อะไรก็ได้ à-rai-kɔ̂ɔ-dâi\n＝ anything\'s fine';

  @override
  String get loadTip_araiKorDai_point => 'Question word + ก็ได้ kɔ̂ɔ-dâi';

  @override
  String get loadTip_suuSuu_head => '\"You\'ve got this!\"';

  @override
  String get loadTip_suuSuu_thai => 'สู้ๆ sûu-sûu';

  @override
  String get loadTip_suuSuu_point => 'สู้ sûu means \"fight\"';

  @override
  String get loadTip_keng_head => '\"Wow, you\'re good!\"';

  @override
  String get loadTip_keng_thai => 'เก่งจัง kèng-jang ＝ so good';

  @override
  String get loadTip_keng_point =>
      'Reply ยังไม่เก่ง yang-mâi-kèng (\"not yet\")';

  @override
  String get loadTip_khitThueng_head => '\"I miss you\"';

  @override
  String get loadTip_khitThueng_thai => 'คิดถึงนะ khít-thʉ̌ng-ná\n＝ I miss you';

  @override
  String get loadTip_khitThueng_point => 'Works for family—and Thai food';

  @override
  String get loadTip_yinDii_head => '\"Nice to meet you\"';

  @override
  String get loadTip_yinDii_thai =>
      'ยินดีที่ได้รู้จัก\nyin-dii-thîi-dâi-rúu-jàk';

  @override
  String get loadTip_yinDii_point => 'Literally \"glad to get to know you\"';

  @override
  String get loadTip_naam_head => 'น้ำ (water) also means juice or sauce';

  @override
  String get loadTip_naam_thai => 'น้ำปลา náam-plaa ＝ fish sauce';

  @override
  String get loadTip_naam_point => 'Literally \"fish water\"';

  @override
  String get loadTip_khaawPhat_head => 'Read dish names by their order';

  @override
  String get loadTip_khaawPhat_thai =>
      'ข้าวผัดกุ้ง khâaw-phàt-kûng\n＝ shrimp fried rice';

  @override
  String get loadTip_khaawPhat_point => 'Base → cooking method → topping';

  @override
  String get loadTip_yiiSip_head => 'Only 20 says \"2\" differently';

  @override
  String get loadTip_yiiSip_thai => 'ยี่สิบ yîi-sìp ＝ 20';

  @override
  String get loadTip_yiiSip_point => 'In the 20s, 2 is ยี่ yîi, not สอง sɔ̌ɔng';

  @override
  String get loadTip_bigNumbers_head => 'A word for 100,000';

  @override
  String get loadTip_bigNumbers_thai => 'แสน sɛ̌ɛn ＝ 100,000';

  @override
  String get loadTip_bigNumbers_point => 'Common in prices and rent';

  @override
  String get loadTip_kiiMoong_head => '\"What time?\" vs. \"How long?\"';

  @override
  String get loadTip_kiiMoong_thai =>
      'กี่โมง kìi-moong what time?\nกี่ชั่วโมง kìi-chûua-moong how many hours?';

  @override
  String get loadTip_kiiMoong_point => 'One word makes the difference';

  @override
  String get loadTip_farang_head => '\"Westerner\" or \"guava\"';

  @override
  String get loadTip_farang_thai => 'ฝรั่ง fà-ràng';

  @override
  String get loadTip_farang_point =>
      'The fruit came from abroad, so it got the same name';

  @override
  String get loadTip_fin_head => 'A word for fan life';

  @override
  String get loadTip_fin_thai => 'ฟินมาก fin-mâak ＝ so blissful';

  @override
  String get loadTip_fin_point => 'Pure joy over a favorite scene';

  @override
  String get loadTip_pang_head => 'All over Thai social media';

  @override
  String get loadTip_pang_thai => 'ปังมาก pang-mâak ＝ totally awesome';

  @override
  String get loadTip_pang_point => 'For a hit outfit, song or drama';

  @override
  String get loadTip_chill_head => '\"Chill\" becomes \"chin\"';

  @override
  String get loadTip_chill_thai => 'ชิลๆ chin-chin ＝ chilling';

  @override
  String get loadTip_chill_point => 'A final ล is read n';

  @override
  String get loadTip_thee_head => '\"Pour\" and \"stand someone up\"';

  @override
  String get loadTip_thee_thai => 'โดนเท doon-thee\n＝ got stood up';

  @override
  String get loadTip_thee_point =>
      'เท thee = pour or dump: your plans got dumped';

  @override
  String get loadTip_faen_head => 'The Thai word for \"partner\"';

  @override
  String get loadTip_faen_thai => 'แฟน fɛɛn ＝ boyfriend/girlfriend';

  @override
  String get loadTip_faen_point => 'It comes from English \"fan\"';

  @override
  String get loadTip_headFeet_head => 'Mind the head and feet';

  @override
  String get loadTip_headFeet_thai => 'หัว hǔua head\nเท้า tháw foot';

  @override
  String get loadTip_headFeet_point =>
      'Heads are sacred, feet are low: don\'t pat or point';

  @override
  String get loadTip_seasons_head => 'Most regions have 3 seasons';

  @override
  String get loadTip_seasons_thai => 'หน้าฝน nâa-fǒn ＝ rainy season';

  @override
  String get loadTip_seasons_point => 'Hot, rainy and cool';

  @override
  String get loadTip_convenience_head => 'At the convenience store';

  @override
  String get loadTip_convenience_thai =>
      'รับถุงไหม ráp-thǔng-mǎi\n＝ Need a bag?';

  @override
  String get loadTip_convenience_point => 'เอา aw (yes)／ไม่เอา mâi-aw (no)';

  @override
  String get loadTip_khopJai_head => '\"Thanks\" to someone younger';

  @override
  String get loadTip_khopJai_thai => 'ขอบใจ khɔ̀ɔp-jai';

  @override
  String get loadTip_khopJai_point => 'When unsure, use ขอบคุณ khɔ̀ɔp-khun';

  @override
  String get loadTip_paaLung_head => 'Older strangers: \"auntie\", \"uncle\"';

  @override
  String get loadTip_paaLung_thai => 'ป้า pâa older woman\nลุง lung older man';

  @override
  String get loadTip_paaLung_point => 'Common with street vendors';

  @override
  String get loadTip_rorHan_head => 'รร reads \"a\" or \"an\"';

  @override
  String get loadTip_rorHan_thai => 'กรรม kam karma\nกรรไกร kan-krai scissors';

  @override
  String get loadTip_rorHan_point => 'Consonant right after → a; none → an';

  @override
  String get loadTip_weddingCongrats_head => '\"Be happy\" at a wedding';

  @override
  String get loadTip_weddingCongrats_thai =>
      'ขอให้มีความสุขนะ khɔ̌ɔ-hâi-mii-khwaam-sùk-ná\n＝ wishing you happiness';

  @override
  String get loadTip_weddingCongrats_point =>
      'ขอให้ khɔ̌ɔ-hâi + a wish = \"may you…\"';

  @override
  String get loadTip_condolence_head => 'Condolences at a funeral';

  @override
  String get loadTip_condolence_thai =>
      'เสียใจด้วยนะ sǐia-jai-dûuai-ná\n＝ I\'m so sorry';

  @override
  String get loadTip_condolence_point => 'Fine with someone close to you';

  @override
  String get loadTip_babyNaaKliat_head => 'Praising babies with the opposite';

  @override
  String get loadTip_babyNaaKliat_thai =>
      'น่าเกลียดน่าชัง\nnâa-klìiat-nâa-chang';

  @override
  String get loadTip_babyNaaKliat_point =>
      'Praise was said to lure evil spirits to the baby';

  @override
  String get loadTip_elderBlessing_head => 'Birthday wishes for elders';

  @override
  String get loadTip_elderBlessing_thai =>
      'ขอให้อายุยืน khɔ̌ɔ-hâi-aa-yú-yʉʉn\n＝ wishing you long life';

  @override
  String get loadTip_elderBlessing_point =>
      'Then add ขอให้แข็งแรง khɔ̌ɔ-hâi-khɛ̌ng-rɛɛng ＝ stay healthy';

  @override
  String get loadTip_newHouse_head => 'For a new home';

  @override
  String get loadTip_newHouse_thai =>
      'อยู่เย็นเป็นสุข yùu-yen-pen-sùk\n＝ live in peace and joy';

  @override
  String get loadTip_newHouse_point =>
      'In a hot country, \"cool\" means \"calm, peaceful\"';

  @override
  String get loadTip_anumodana_head => 'A Thai word like \"amen\"';

  @override
  String get loadTip_anumodana_thai => 'สาธุ sǎa-thú ＝ \"so be it\"';

  @override
  String get loadTip_anumodana_point =>
      'Said with joined hands after a blessing';

  @override
  String tipWordExample(String thai, String reading, String meaning) {
    return '$thai ($reading = $meaning)';
  }

  @override
  String tipGrammarExample(String thai, String meaning) {
    return '$thai ($meaning)';
  }

  @override
  String get errPurchaseStatusFailed => 'Couldn\'t check your purchase status';

  @override
  String get errPurchaseGeneric => 'Something went wrong with the purchase';

  @override
  String get purchasePending =>
      'Your purchase is awaiting approval. It will take effect once approved.';

  @override
  String get errSignInBeforePurchase => 'Please sign in before purchasing';

  @override
  String get errPurchaseVerificationFailed => 'Purchase verification failed';

  @override
  String get settingsVocabTest => 'Vocabulary test';

  @override
  String get settingsVocabTestNever => 'Not taken yet';

  @override
  String settingsVocabTestLast(String date) {
    return 'Last taken: $date';
  }

  @override
  String get settingsVocabTestPremium => 'Premium only';

  @override
  String get vocabTestTitle => 'Vocabulary test';

  @override
  String get vocabTestIntroBody =>
      'Choose each Thai word\'s meaning from four options. The test ends after several misses in a row, starting at six questions and continuing if you know more. You can stop anytime and get a result from what you\'ve answered.';

  @override
  String get vocabTestIntroNote =>
      'Your result sets sentence and quiz difficulty. Retake it in Settings up to once a month.';

  @override
  String get vocabTestStart => 'Start';

  @override
  String get vocabTestQuestion => 'What does this word mean?';

  @override
  String get vocabTestDontKnow => 'I don\'t know';

  @override
  String get vocabTestQuit => 'Stop here';

  @override
  String vocabTestProgress(int current) {
    return 'Question $current';
  }

  @override
  String get vocabTestResultTitle => 'Your vocabulary';

  @override
  String vocabTestResultVocab(int vocab) {
    return 'About $vocab words';
  }

  @override
  String get vocabTestResultBody =>
      'This result sets your initial difficulty; your answers then adjust it gradually.';

  @override
  String vocabTestResultFreeCap(int vocab) {
    return 'The free plan caps your vocabulary score and sentence difficulty at 100 words. Your score will start at 100 and cannot increase. With Premium, it starts at your measured $vocab words.';
  }

  @override
  String get vocabTestResultClose => 'Close';

  @override
  String get vocabTestError => 'Couldn\'t start vocabulary test';

  @override
  String get vocabTestRetry => 'Start over';

  @override
  String get rankingTitle => 'Vocabulary ranking';

  @override
  String get rankingSubtitle => 'Compare vocabulary scores';

  @override
  String rankingBandScope(String band) {
    return 'Rank in $band';
  }

  @override
  String get rankingYourRank => 'Your rank';

  @override
  String rankingPosition(int rank) {
    return '#$rank';
  }

  @override
  String get rankingCapTiedNote =>
      'No rank shown: many learners share the limit';

  @override
  String get rankingUnrankedHint => 'Create a sentence to get ranked';

  @override
  String get rankingLoadFailed => 'Couldn\'t load the ranking';

  @override
  String get rankingYou => 'You';

  @override
  String get rankingDistributionTitle => 'Score distribution';

  @override
  String get rankingDistributionSubtitle =>
      'Learners by score range; yours is highlighted';

  @override
  String rankingPercentile(int percent) {
    return 'Top $percent%';
  }

  @override
  String rankingBandOver(int min) {
    return '$min+';
  }

  @override
  String rankingBandRange(int min, int max) {
    return '$min–$max';
  }

  @override
  String rankingAnonymousName(String suffix) {
    return 'User $suffix';
  }

  @override
  String rankingFreeCapNote(int limit) {
    return 'Free score limit: $limit words';
  }

  @override
  String get settingsRanking => 'Ranking';

  @override
  String get settingsRankingSubtitle => 'Compare vocabulary scores';

  @override
  String get quickGuideTitle => 'How you\'ll learn';

  @override
  String get quickGuideStepRead => 'Read sentences at your level';

  @override
  String get quickGuideOptSpeak => 'Say it aloud to check your tones';

  @override
  String get quickGuideOptSpelling => 'Tap a word to see its spelling';

  @override
  String get quickGuideStepCheck => 'Quick quiz after each sentence';

  @override
  String quickGuideOptReview(String tab) {
    return 'Revisit words in the $tab tab';
  }

  @override
  String get quickGuideStepQuiz => 'Summary quizzes update your score';

  @override
  String get quickGuideNextSentences => 'Raise your score to unlock new words';

  @override
  String get quickGuideOptSummaryEvery => 'Pops up every few sentences';

  @override
  String get quickGuideMore => 'See the full App guide';

  @override
  String get guideTitle => 'App guide';

  @override
  String get guideSettingsSubtitle => 'Quick app tour';

  @override
  String get guideSkip => 'Skip';

  @override
  String get quickGuideStartLearning => 'Start learning';

  @override
  String get guideStart => 'Measure your vocabulary';

  @override
  String get guideClose => 'Close';

  @override
  String get guideLead =>
      'Learn the basics; reopen this guide anytime from Settings.';

  @override
  String get guideFigureCardThai => 'Thai script';

  @override
  String get guideFigureCardPronunciation => 'Pronunciation';

  @override
  String get guideFigureCardTranslation => 'Translation';

  @override
  String get guideFigureCardTranslationSample => 'I like coffee.';

  @override
  String get guideFigureCardTargetWord => 'Gold = target word';

  @override
  String get guideChapterOverview => 'Overview';

  @override
  String get guideChapterRoles => 'Features';

  @override
  String get guideChapterHowTo => 'How to';

  @override
  String get guideRoleSentenceTitle => 'Sentences';

  @override
  String get guideRoleSentenceBody =>
      'Open Details to see each word in context and remember it more easily.';

  @override
  String get guideRoleSoundTitle => 'Pronunciation practice';

  @override
  String get guideRoleSoundBody =>
      'Compare your sounds and tones with the model; tones change meaning in Thai.';

  @override
  String get guideRoleQuizTitle => 'Quizzes';

  @override
  String get guideRoleQuizCheck =>
      'Check quiz: choose the target word\'s meaning.';

  @override
  String get guideRoleQuizSummary =>
      'Summary quiz: choose missing words after each set.';

  @override
  String get guideRoleQuizSpelling =>
      'Spelling quiz: shown when your vocabulary test result is under 100 words. Choose the target word’s spelling from its pronunciation and meaning. After you answer correctly once, that word appears in other formats, such as fill-in-the-blank or word order. If you miss one, tap “More on Thai script” to open the Thai script guide.';

  @override
  String get guideRoleReviewTitle => 'Words';

  @override
  String get guideRoleReviewBody =>
      'Check how well you remember words you’ve seen. Low-gauge words appear first in summary quizzes.';

  @override
  String get guideRoleScoreTitle => 'Vocabulary score';

  @override
  String get guideRoleScoreBody =>
      'An estimate based on your vocabulary test and summary quizzes.';

  @override
  String get guideRoleVocabTestTitle => 'Vocabulary test';

  @override
  String get guideRoleVocabTestBody =>
      'A multiple-choice test that estimates your vocabulary and sets difficulty. Retake it up to once a month.';

  @override
  String get guideRoleRankingTitle => 'Ranking';

  @override
  String get guideRoleRankingBody =>
      'Rank by vocabulary score with an automatically assigned name.';

  @override
  String get guideRoleTopicTitle => 'Topics';

  @override
  String get guideRoleTopicBody =>
      'Learn through festivals, temple etiquette, BL dramas, and more.';

  @override
  String get guideRoleNotificationTitle => 'Study reminders';

  @override
  String get guideRoleNotificationBody =>
      'Get a new sentence set at your chosen time. If you stay away, reminders slow down and eventually stop; open the app to make them daily again.';

  @override
  String get guideRolePremiumTitle => 'Free and Premium';

  @override
  String get guideRolePremiumBody =>
      'The free plan lets you learn every day, and model audio plays as often as you like. Premium removes the limits on sentences, pronunciation checks, and vocabulary score, and lets you pick themes.';

  @override
  String get guidePlanColFree => 'Free';

  @override
  String get guidePlanColPremium => 'Premium';

  @override
  String get guidePlanRowSentences => 'Daily sentences';

  @override
  String get guidePlanRowTopic => 'Sentence themes';

  @override
  String get guidePlanRowVocab => 'Vocabulary score';

  @override
  String get guidePlanSentencesUnlimited => 'Unlimited';

  @override
  String guidePlanSentences(int count) {
    return '$count sets';
  }

  @override
  String get guidePlanTopicFree => 'Random';

  @override
  String get guidePlanTopicPremium => 'You choose';

  @override
  String guidePlanVocabFree(int count) {
    return '$count words';
  }

  @override
  String get guidePlanVocabUnlimited => 'Unlimited';

  @override
  String get guidePlanRowPronunciation => 'Pronunciation checks a day';

  @override
  String guidePlanPronunciationFree(int count) {
    return '$count';
  }

  @override
  String get guidePlanPronunciationUnlimited => 'Unlimited';

  @override
  String get guideHowSentenceTitle => 'Read today\'s sentence';

  @override
  String get guideHowSentenceStep1 =>
      'Open Learn for today\'s sentence. Sets contain up to five, with progress shown at the top.';

  @override
  String get guideHowSentenceStep3 =>
      'Gold marks target words used in quizzes.';

  @override
  String get guideHowSentenceStep4 => 'Tap the sentence card for details.';

  @override
  String get guideHowDetailTitle => 'The detail screen';

  @override
  String get guideHowDetailLead =>
      'Details connect context, style, spelling, and tones to help words stick.';

  @override
  String get guideHowSoundTitle => 'Listen and repeat';

  @override
  String get guideHowSoundStep1 =>
      '“Listen to the model” plays the sentence on a loop.';

  @override
  String get guideHowSoundStep2 =>
      'In “Pronunciation practice,” hold “Hold to speak” and say the sentence aloud while following the pronunciation shown. You do not need to read Thai script yet. Your tones are checked instantly.';

  @override
  String get guideHowSoundStep3 =>
      'Words turn green, amber, or red by tone accuracy. Tap one to compare your pitch with the model.';

  @override
  String get guideHowQuizTitle => 'Take the check quiz';

  @override
  String get guideHowQuizStep1 =>
      'Tap “Quick check” below the sentence to start.';

  @override
  String get guideHowQuizStep2 => 'Choose the gold word\'s meaning.';

  @override
  String get guideHowQuizStep3 => 'Then review the word\'s meaning and use.';

  @override
  String get guideHowQuizStep4 =>
      'Continue to the next sentence; the set ends with a summary quiz.';

  @override
  String get guideHowReviewQuizTitle => 'Take the summary quiz';

  @override
  String get guideHowReviewQuizStep1 =>
      'After each set (up to five sentences), you’ll get fill-in-the-blank, reordering, and other questions.';

  @override
  String get guideHowReviewQuizStep2 =>
      'Questions focus on words near your vocabulary score, plus weak words and words learned one day, three days, or one week ago.';

  @override
  String get guideHowReviewQuizStep3 =>
      'Tap Hint once for pronunciation, twice for translation. No-hint answers raise your score faster.';

  @override
  String get guideHowReviewQuizStep4 =>
      'Not sure? “Check sentence” takes you back.';

  @override
  String get guideHowReviewQuizStep5 =>
      'Your answers adjust your vocabulary score and the difficulty of future sentences.';

  @override
  String get guideHowReviewQuizStep6 =>
      'When a word becomes “Learned,” a card lets you know. You can check it in the Words tab.';

  @override
  String get guideHowHistoryTitle => 'Look back at your words';

  @override
  String get guideHowHistoryStep1 =>
      'The Words tab lists words you’ve seen, highest vocabulary rank first. It also shows your vocabulary score and quiz range.';

  @override
  String get guideHowHistoryStep2 =>
      'The gauge shows mastery. Filter by “Seen,” “Learning,” or “Learned” at the top.';

  @override
  String get guideHowHistoryStep3 =>
      'Tap a word for its sentences, then a sentence for details.';

  @override
  String get guideHowHistoryStep4 =>
      'Use the top-right icon to search, favorite, or delete all sentences.';

  @override
  String get guideHowNotifyTitle => 'Set up reminders';

  @override
  String get guideHowNotifyStep1 =>
      'In Settings > \"Daily sentence\", toggle each reminder on or off, or tap a time to change it.';

  @override
  String get guideHowNotifyStep2 =>
      'Free: 1 reminder a day; Premium: up to 3. Each brings a new set.';

  @override
  String get guideHowNotifyStep3 =>
      'Delivered sets appear in the Learn tab even if you skip the notification.';

  @override
  String get guideHowNotifyStep4 =>
      'An unread set is replaced at the next reminder.';

  @override
  String get guideHowNotifyStep5 =>
      'No reminders? Check that notifications are allowed in your device settings. On Free, none comes once you\'ve finished the day\'s sets.';

  @override
  String get guideHowSettingsTitle => 'Settings';

  @override
  String get guideHowSettingsStep1 =>
      'Change notification time, font, and translation language.';

  @override
  String get guideHowSettingsStep2 =>
      'Also choose the next topic and view rankings.';

  @override
  String get guideHowSettingsStep3 =>
      'Reopen this guide anytime from Settings.';

  @override
  String get guideChapterTips => 'Learning tips';

  @override
  String get guideTipsTitle => 'Tips';

  @override
  String get guideTipsRepeat =>
      'Quiz mistakes are fine; repeated target words build vocabulary without memorizing whole sentences.';

  @override
  String get guideTipsScript =>
      'Start by recognizing each Thai word\'s shape, then gradually distinguish consonants, vowels, and tone marks.';

  @override
  String get guideTipsSpeak =>
      'Use learned words and sentences in conversation; saying them aloud helps them stick.';

  @override
  String get settingsWordOrderGuide => 'Word order guide';

  @override
  String get settingsWordOrderGuideSubtitle => 'How Thai word order works';

  @override
  String get wordOrderLearnMore => 'More on word order';

  @override
  String get thaiScriptLearnMore => 'More on Thai script';

  @override
  String get wordOrderGuideTitle => 'Thai word order guide';

  @override
  String get wordOrderGuideHeading => 'Thai word order basics';

  @override
  String get wordOrderGuideIntro =>
      'Stuck? Thai usually puts the topic first, verbs before objects, and describing words after their nouns.';

  @override
  String get wordOrderRule1Title => 'Put the topic first';

  @override
  String get wordOrderRule1Body =>
      'Thai often names what you are talking about first, then says something about it. Places and nouns marked with นี้/นั้น (this/that) often serve as topics.';

  @override
  String get wordOrderRule2Title => 'Specific things can be topics';

  @override
  String get wordOrderRule2Body =>
      'Something already mentioned and marked with นี้/นั้น can go at the start, and the rest of the sentence says something about it.';

  @override
  String get wordOrderRule3Title => 'After the topic: who → does → what';

  @override
  String get wordOrderRule3Body =>
      'The verb comes before its object, as in English.';

  @override
  String get wordOrderRule4Title => 'Descriptions follow nouns';

  @override
  String get wordOrderRule4Body =>
      'Adjectives follow the noun. The owner also comes after the thing owned.';

  @override
  String get wordOrderRule5Title => 'Noun → number → classifier → this';

  @override
  String get wordOrderRule5Body =>
      'Numbers follow the noun, together with a classifier (a counting word). \"This\" comes after that.';

  @override
  String get wordOrderRule6Title => 'ไม่ (not) goes before what it negates';

  @override
  String get wordOrderRule6Body => 'ไม่ goes right before what it negates.';

  @override
  String get wordOrderRule7Title => 'Question words stay in place';

  @override
  String get wordOrderRule7Body =>
      'Question words stay where the answer goes, though ทำไม (why) often comes first. For yes/no questions, add ไหม after the predicate (polite endings go after it).';

  @override
  String get wordOrderRule8Title => 'Words like จะ and แล้ว';

  @override
  String get wordOrderRule8Body =>
      'จะ (will), กำลัง (be doing) and เคย (have ever) go before the verb. แล้ว (already) goes after the verb and its object.';

  @override
  String get wordOrderRule9Title => 'Time: first/last · place: after verb';

  @override
  String get wordOrderRule9Body =>
      'Time expressions go first or last. Places usually follow the verb.';

  @override
  String get wordOrderRule10Title => 'Polite endings come last';

  @override
  String get wordOrderRule10Body =>
      'Men use ครับ. Women usually use ค่ะ, and คะ in questions. They go after ไหม, แล้ว and sentence-final words like นะ, เลย and ด้วย. After นะ, women use คะ (นะคะ).';

  @override
  String get wordOrderTipsTitle => 'Word-order tips';

  @override
  String get wordOrderTipsBody =>
      'If a place or \"this ...\" is the topic of the whole sentence, put it first\nFind the action or state word. \"Who\" goes before it; \"what\" and \"where\" go after it\nDescribing words, numbers, นี้ and มาก go after what they describe\nกับ, ใน etc. go before the noun; อยาก and ต้อง go before the verb\nไหม, แล้ว, นะ and ครับ/ค่ะ/คะ go near the end';

  @override
  String get wordOrderEx1aGloss => 'tour|this|people|many';

  @override
  String get wordOrderEx1aMeaning => 'This tour is crowded';

  @override
  String get wordOrderEx1bGloss => 'airport|people|many';

  @override
  String get wordOrderEx1bMeaning => 'The airport is crowded';

  @override
  String get wordOrderRule1Note =>
      'Thai usually doesn\'t repeat a topic with a pronoun like \"they\".';

  @override
  String get wordOrderEx2aGloss => 'report|this|tomorrow|use|can|?';

  @override
  String get wordOrderEx2aMeaning => 'Can we use this report tomorrow?';

  @override
  String get wordOrderEx3aGloss => 'I|eat|rice';

  @override
  String get wordOrderEx3aMeaning => 'I eat rice';

  @override
  String get wordOrderRule3Note =>
      'Obvious \"who\" and \"what\" are often omitted.';

  @override
  String get wordOrderEx4aGloss => 'house|big';

  @override
  String get wordOrderEx4aMeaning => 'a big house';

  @override
  String get wordOrderEx4bGloss => 'house|of|me';

  @override
  String get wordOrderEx4bMeaning => 'my house';

  @override
  String get wordOrderRule4Note =>
      'บ้านใหญ่ can also mean \"The house is big\": adjectives work as predicates without เป็น. ของ can be left out.';

  @override
  String get wordOrderEx5aGloss => 'cat|two|[classifier]';

  @override
  String get wordOrderEx5aMeaning => 'two cats';

  @override
  String get wordOrderEx5bGloss => 'cat|two|[classifier]|this';

  @override
  String get wordOrderEx5bMeaning => 'these two cats';

  @override
  String get wordOrderEx6aGloss => 'I|not|eat|spicy';

  @override
  String get wordOrderEx6aMeaning => 'I don\'t eat spicy food';

  @override
  String get wordOrderEx6bGloss => 'I|didn\'t|go';

  @override
  String get wordOrderEx6bMeaning => 'I didn\'t go';

  @override
  String get wordOrderEx6cGloss => 'go|can\'t';

  @override
  String get wordOrderEx6cMeaning => 'I can\'t go';

  @override
  String get wordOrderRule6Note =>
      'ไม่ได้ + verb often means \"didn\'t\" or \"am not doing\". In \"can\'t\", ไม่ได้ comes after the verb.';

  @override
  String get wordOrderEx7aGloss => 'you|eat|what';

  @override
  String get wordOrderEx7aMeaning => 'What do you eat?';

  @override
  String get wordOrderEx7bGloss => 'go|where';

  @override
  String get wordOrderEx7bMeaning => 'Where are you going?';

  @override
  String get wordOrderEx7cGloss => 'eat|?';

  @override
  String get wordOrderEx7cMeaning => 'Will you eat?';

  @override
  String get wordOrderEx8aGloss => 'I|will|go';

  @override
  String get wordOrderEx8aMeaning => 'I will go';

  @override
  String get wordOrderEx8bGloss => 'eat|rice|already';

  @override
  String get wordOrderEx8bMeaning => 'I\'ve already eaten';

  @override
  String get wordOrderEx9aGloss => 'tomorrow|I|will|go|Chiang Mai';

  @override
  String get wordOrderEx9aMeaning => 'Tomorrow I\'ll go to Chiang Mai';

  @override
  String get wordOrderEx9bGloss => 'I|work|at|Bangkok';

  @override
  String get wordOrderEx9bMeaning => 'I work in Bangkok';

  @override
  String get wordOrderEx10aGloss => 'eat|?|polite (female)';

  @override
  String get wordOrderEx10aMeaning => 'Will you eat?';

  @override
  String get wordOrderEx10bGloss => 'eat|already|polite (female)';

  @override
  String get wordOrderEx10bMeaning => 'I\'ve already eaten';

  @override
  String get wordOrderRule5Note =>
      'หนึ่ง after the classifier, as in แมวตัวหนึ่ง, means \"a certain cat\".';

  @override
  String get wordOrderEx10cGloss => 'tasty|[softener]|polite (female)';

  @override
  String get wordOrderEx10cMeaning => 'It\'s tasty, isn\'t it?';

  @override
  String get wordOrderRule11Title => 'Clauses: noun → ที่ → description';

  @override
  String get wordOrderRule11Body =>
      'When a clause describes a noun (\"the shop I like\"), it still comes after: usually put ที่ after the noun, then the clause.';

  @override
  String get wordOrderEx11aGloss => 'shop|that|I|like';

  @override
  String get wordOrderEx11aMeaning => 'the shop I like';

  @override
  String get wordOrderRule12Title => 'Prepositions come before the noun';

  @override
  String get wordOrderRule12Body =>
      'กับ (with), ใน (in), บน (on), ให้ (to/for) and ที่ (at) go before the noun.';

  @override
  String get wordOrderEx12aGloss => 'I|go|with|friend';

  @override
  String get wordOrderEx12aMeaning => 'I\'m going with a friend';

  @override
  String get wordOrderEx12bGloss => 'cat|be|on|table';

  @override
  String get wordOrderEx12bMeaning => 'The cat is on the table';

  @override
  String get wordOrderRule13Title => '\"Very\" and \"a little\" come after';

  @override
  String get wordOrderRule13Body =>
      'มาก (very), จริงๆ (really) and นิดหน่อย (a little) follow the adjective or verb.';

  @override
  String get wordOrderEx13aGloss => 'food|this|tasty|very';

  @override
  String get wordOrderEx13aMeaning => 'This food is very tasty';

  @override
  String get wordOrderRule14Title => 'Comparing: adjective → กว่า → other';

  @override
  String get wordOrderRule14Body =>
      '\"A is more ... than B\" is A + adjective + กว่า + B. For \"the most ...\", add ที่สุด after the adjective.';

  @override
  String get wordOrderEx14aGloss => 'today|hot|more than|yesterday';

  @override
  String get wordOrderEx14aMeaning => 'Today is hotter than yesterday';

  @override
  String get wordOrderEx14bGloss => 'thing|this|good|most';

  @override
  String get wordOrderEx14bMeaning => 'This one is the best';

  @override
  String get wordOrderRule15Title => '\"Want\" before the verb, \"can\" after';

  @override
  String get wordOrderRule15Body =>
      'อยาก (want to), ต้อง (must) and ควร (should) go before the verb. ได้ (can) goes after the verb and its object.';

  @override
  String get wordOrderEx15aGloss => 'I|want to|eat|som tam';

  @override
  String get wordOrderEx15aMeaning => 'I want to eat som tam';

  @override
  String get wordOrderEx15bGloss => 'I|speak|Thai|can';

  @override
  String get wordOrderEx15bMeaning => 'I can speak Thai';

  @override
  String get wordOrderRule16Title => 'Verbs line up in a row';

  @override
  String get wordOrderRule16Body =>
      'Verbs can line up to show purpose (ไป + ซื้อ + ของ), sequence (อาบน้ำ + นอน), or manner (เดิน + กลับ + บ้าน). Their order follows the flow of meaning.';

  @override
  String get wordOrderEx16aGloss => 'I|go|buy|things';

  @override
  String get wordOrderEx16aMeaning => 'I\'m going shopping';

  @override
  String get wordOrderEx16bGloss => 'take|water|come';

  @override
  String get wordOrderEx16bMeaning => 'Bring some water';

  @override
  String get wordOrderEx16cGloss => 'walk|return|home';

  @override
  String get wordOrderEx16cMeaning => 'Walk home';

  @override
  String get wordOrderRule17Title =>
      'A following verb shows the result or continuation';

  @override
  String get wordOrderRule17Body =>
      'After a verb, หมด (all gone) and เสร็จ (finish) show its result. ต่อ (continue) means to keep doing the action.';

  @override
  String get wordOrderEx17aGloss => 'eat|all gone';

  @override
  String get wordOrderEx17aMeaning => 'Eat it all';

  @override
  String get wordOrderEx17bGloss => 'eat|finish';

  @override
  String get wordOrderEx17bMeaning => 'Finish eating';

  @override
  String get wordOrderEx17cGloss => 'eat|continue';

  @override
  String get wordOrderEx17cMeaning => 'Keep eating';

  @override
  String get wordOrderRule18Title => 'Repeat the same verb with ๆ';

  @override
  String get wordOrderRule18Body =>
      'ๆ repeats the word just before it. Repeating a verb can make it light (ลองๆ ดู), show alternation (เดินๆ หยุดๆ), or suggest doing it casually or for a while (ดูๆ ไปก่อน).';

  @override
  String get wordOrderEx18aGloss => 'try lightly|see';

  @override
  String get wordOrderEx18aMeaning => 'Just give it a try';

  @override
  String get wordOrderEx18bGloss => 'walk on and off|stop on and off';

  @override
  String get wordOrderEx18bMeaning => 'Walk and stop repeatedly';

  @override
  String get wordOrderEx18cGloss => 'watch for a while|go on|for now';

  @override
  String get wordOrderEx18cMeaning => 'Wait and see for now';

  @override
  String get wordOrderRule18Note =>
      'Words besides verbs also repeat: เร็วๆ (quickly), บ่อยๆ (often), and nouns such as เด็กๆ (children).';

  @override
  String get thaiScriptGuideTitle => 'Thai script guide';

  @override
  String get thaiScriptGuideHeading => 'Read Thai by breaking it into parts';

  @override
  String get thaiScriptGuideIntro =>
      'You do not need to memorize everything at once. Start with common consonants and vowels and learn to spot them in words. Tap a tile to hear it.';

  @override
  String get thaiScriptBasicsTitle => '1. How Thai script works';

  @override
  String get thaiScriptBasicsBody =>
      'A syllable is mainly built from a consonant, a vowel sign, and a tone mark. It may also have a final consonant.';

  @override
  String get thaiScriptBasicsDirection =>
      'Thai is read from left to right. Spaces usually separate phrases or sentences, not every word as in English.';

  @override
  String get thaiScriptBasicsVowelPosition =>
      'Vowel signs can appear after, before, above, or below a consonant, or surround it. Written order and sound order are not always the same.';

  @override
  String get thaiScriptConsonantsTitle => '2. Common consonants';

  @override
  String get thaiScriptConsonantsBody =>
      'The large character is the consonant and the line below is its letter name. “Initial” is its sound at the start of a syllable; “final” is its sound at the end. High, mid, and low classes help determine tone. Tap a tile to hear the letter name.';

  @override
  String get thaiScriptConsonantCarrierNote =>
      'อ is a silent consonant. When a syllable is just a vowel sound, the vowel mark is written on อ (อา = aa, อิ = i).';

  @override
  String thaiScriptConsonantSounds(String initial, String finalSound) {
    return 'Initial $initial · final $finalSound';
  }

  @override
  String get thaiScriptVowelsTitle => '3. Vowel position and length';

  @override
  String get thaiScriptVowelsBody =>
      'Here อ is a placeholder consonant that shows where each sign goes. Vowels can be short or long, and changing the length can change the word.';

  @override
  String get thaiScriptVowelPositions =>
      'Before the consonant|After the consonant|Above the consonant|Below the consonant|Around the consonant';

  @override
  String get thaiScriptVowelPairsTitle => 'Short and long vowels';

  @override
  String get thaiScriptVowelPairsBody =>
      'A doubled vowel in the reading is held longer. Short forms may use ะ or change shape inside a word.';

  @override
  String get thaiScriptToneMarksTitle => '4. Tone marks';

  @override
  String get thaiScriptToneMarksBody =>
      'These four marks sit above a consonant. A mark does not directly name the pitch by itself: the tone comes from its combination with the consonant class.';

  @override
  String get thaiScriptToneRule =>
      'Tone is determined by consonant class (high, mid, or low) × tone mark × syllable type (vowel length and final consonant). Syllables without a mark also have a tone.';

  @override
  String get thaiScriptOpenToneGuide => 'See the tone rules in detail';

  @override
  String get thaiScriptToneGuideNote =>
      'For now, simply learn to spot a tone mark. The Tone Guide has the full combination tables.';

  @override
  String get thaiScriptWordsTitle => '5. Break down real words';

  @override
  String get thaiScriptWordsBody =>
      'Look for the consonant, vowel, and tone mark rather than reading only in written order. Tiles with the same color have the same role. Tap a word to hear it.';

  @override
  String get thaiScriptWordMeanings => 'not|good|we / I|eat|come';

  @override
  String get thaiScriptConsonantLabel => 'Consonant';

  @override
  String get thaiScriptFinalConsonantLabel => 'Final';

  @override
  String get thaiScriptVowelLabel => 'Vowel';

  @override
  String get thaiScriptToneMarkLabel => 'Tone mark';

  @override
  String get pronGuideTitle => 'Thai pronunciation guide';

  @override
  String get pronGuideHeading => 'Key points of Thai pronunciation';

  @override
  String get pronGuideIntro =>
      'The app\'s readings are romanization with a few extra symbols. Learn the sounds behind them here. Tones are covered in the tone guide.';

  @override
  String get pronSymbolsTitle => 'Reading symbols';

  @override
  String get pronSymbolsBody =>
      'Only the symbols that read differently from plain romanization.';

  @override
  String get pronSymbolsDescs =>
      'ɛ is an open \"e\" as in \"bed\"; ɔ is an open \"o\" as in \"law\"|Said with rounded lips, as in \"go\" and \"too\"|Shape your mouth for \"ee,\" then say \"oo\"|A relaxed sound like the \"u\" in \"fur\", without the r|A doubled vowel is long|k has no puff of air and often sounds close to \"g\"; kh has a strong puff|With h, a strong puff of air. t and p have none|\"ng\" as in \"sing\". It can start a word|Tones: no mark is mid, à low, â falling, á high, ǎ rising';

  @override
  String get pronAspTitle => 'With or without a puff of air';

  @override
  String get pronAspBody =>
      'kh, th, ph and ch have a strong puff of air; k, t, p and j have none, like the p in \"spin\" or the t in \"stop\". In Thai this difference changes the word.';

  @override
  String get pronAspMeanings =>
      'chicken|egg|eye|to apply|to throw|to take along';

  @override
  String get pronAspNote =>
      'Say them with your hand in front of your mouth: you should feel air on kh, th and ph, but not on k, t and p.';

  @override
  String get pronLengthTitle => 'Long and short vowels';

  @override
  String get pronLengthBody =>
      'A doubled vowel such as aa or ii is long. Length alone can change the word.';

  @override
  String get pronLengthMeanings => 'to enter|rice|he/she|white';

  @override
  String get pronVowelTitle => 'Telling similar vowels apart';

  @override
  String get pronVowelBody =>
      'e/ɛ, o/ɔ and u/ʉ are different vowels. Open your mouth wide for ɛ and ɔ, and for ʉ, shape your mouth for \"ee,\" then say \"oo.\"';

  @override
  String get pronVowelMeanings =>
      'child|sunshine|table|room|to look|hand|money|to walk';

  @override
  String get pronFinalTitle => 'Final k, t, p are not released';

  @override
  String get pronFinalBody =>
      'At the end of a word, k, t and p are stopped without releasing air. Also keep n and ng apart.';

  @override
  String get pronFinalMeanings => 'bird|car|with|plate|faded';

  @override
  String get pronFinalNote =>
      'In Thai script, final ด, ส, ช etc. sound like t, and final บ, พ etc. like p.';

  @override
  String get pronCasualTitle => 'Casual speech';

  @override
  String get pronCasualBody =>
      'In conversation, words often aren\'t said as written: r becomes l, the second consonant of a cluster drops, or the tone changes.';

  @override
  String get pronCasualMeanings =>
      'to love|polite (male)|question particle|I (female)';

  @override
  String get pronCasualNote =>
      'These forms help with listening. When speaking, the written reading is fine.';

  @override
  String get guideRoleQuizWordOrder =>
      'Word-order quiz: some summary quiz questions ask you to put four words from the sentence in the right order. After answering, tap \"Learn more about word order\" to open the word order guide.';

  @override
  String get guideHowSettingsGuides =>
      'Review script, pronunciation, tone, and word-order rules in their guides.';

  @override
  String streakChipDays(int count) {
    return '$count';
  }

  @override
  String get streakChipStart => '0';

  @override
  String streakTitle(int count) {
    return '$count-day sentence streak';
  }

  @override
  String streakBurstDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String streakBurstWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weeks',
      one: '1 week',
    );
    return '$_temp0';
  }

  @override
  String get streakBurstMonth => '1 month';

  @override
  String get streakBurstDay1 => 'A great start!';

  @override
  String get streakBurstDay2 => 'You did it again!';

  @override
  String get streakBurstDay3 => 'Three days—amazing!';

  @override
  String get streakBurstBack => 'Welcome back!';

  @override
  String get streakBurstKeep => 'Keep it going!';

  @override
  String get streakBurstHabit => 'A habit is forming!';

  @override
  String get streakBurstHabitSolid => 'It\'s a real habit now!';

  @override
  String get streakBurstBuilt => 'What an achievement!';

  @override
  String get streakBurstRecord => 'What an incredible record!';

  @override
  String get streakBurstLegend => 'The legend continues!';

  @override
  String get streakPraiseWell => 'Well done!';

  @override
  String get streakPraiseGreat => 'Great job!';

  @override
  String get streakPraiseAwesome => 'Awesome!';

  @override
  String get streakPraiseSuper => 'Absolutely awesome!';

  @override
  String get streakPraiseAmazing => 'Amazing!';

  @override
  String get streakPraiseExcellent => 'Truly excellent!';

  @override
  String get streakPraiseRare => 'Extraordinary!';

  @override
  String get streakPraiseGodTier => 'God-tier!';

  @override
  String get streakPraiseLegend => 'You\'re a legend now!';

  @override
  String get streakRestart => 'Make 1 sentence to restart';

  @override
  String get streakStart => 'Make a sentence today to start';

  @override
  String streakBest(int count) {
    return 'Best $count';
  }

  @override
  String streakNextMilestone(int count, int target) {
    return '$count to go until $target days';
  }

  @override
  String get streakToday => 'Today';

  @override
  String get streakWeekdayLetters => 'MTWTFSS';

  @override
  String get firstStepsTitle => 'Study steps';

  @override
  String get firstStepsListenSentence => 'Listen to the sentence';

  @override
  String get firstStepsListenSentenceHint => 'Tap “Listen” below the sentence';

  @override
  String get firstStepsOpenDetail => 'Tap the sentence card for details';

  @override
  String get firstStepsOpenDetailHint =>
      'Practice pronunciation and check word tones';

  @override
  String get firstStepsQuiz => 'Take the check quiz';

  @override
  String get firstStepsQuizHint => 'Just one question to see if it stuck';

  @override
  String get firstStepsQuizStart => 'Start';

  @override
  String get detailGuideTitle => 'What you can do here';

  @override
  String get detailGuidePractice => 'Practice pronunciation';

  @override
  String get detailGuidePracticeHint =>
      'Listen, record, and check your tones and sounds';

  @override
  String get detailGuideWords => 'Tap a word for its tone rule';

  @override
  String get detailGuideWordsHint => 'See how its spelling determines the tone';

  @override
  String get detailGuideUsage => 'Read how it’s used';

  @override
  String get detailGuideUsageHint =>
      'When to say it, its style, and cultural notes';

  @override
  String get detailGuideBackToQuiz => 'Back to Learn for the check quiz';

  @override
  String get vocabAllSentences => 'All sentences';

  @override
  String get vocabGuideTitle => 'How to use Words';

  @override
  String get vocabGuideMeaning => 'Gauges show word mastery';

  @override
  String get vocabGuideMeaningHint => 'They change with quiz results';

  @override
  String get vocabGuideQuiz => 'Review for the summary quiz';

  @override
  String get vocabGuideQuizHint => 'Low-gauge words come first';

  @override
  String get vocabGuideRangeHint => 'Quiz range is approximate';

  @override
  String get vocabQuizRange => 'Quiz range';

  @override
  String get vocabGuideTapWord => 'Tap a word for examples';

  @override
  String vocabGuideTapWordHint(String icon) {
    return 'See examples via $icon at top right';
  }

  @override
  String get vocabWordsMet => 'Words encountered';

  @override
  String vocabScoreValue(int score) {
    return 'Score $score';
  }

  @override
  String get vocabRankHeader => 'Rank';

  @override
  String vocabRankValue(int rank) {
    return 'Rank $rank';
  }

  @override
  String get vocabFilterAll => 'All';

  @override
  String get vocabMasterySeen => 'Seen';

  @override
  String get vocabMasteryLearning => 'Learning';

  @override
  String get vocabMasteryLearned => 'Learned';

  @override
  String vocabExamples(int count) {
    return 'Examples $count';
  }

  @override
  String get vocabEmpty => 'No words yet';

  @override
  String get vocabSearchHint => 'Search words';

  @override
  String get vocabSearchEmpty => 'No matches found';

  @override
  String get vocabLearnedAdded => 'Marked as Learned!';

  @override
  String get tipQuizPromptPron => 'Pronunciation tip';

  @override
  String get tipQuizPromptTone => 'Tone tip';

  @override
  String get tipQuizPromptScript => 'Thai script tip';

  @override
  String get tipQuizPromptWordOrder => 'Word-order tip';

  @override
  String tipQuizWordOrderQuestion(String meaning) {
    return 'Which order means “$meaning”?';
  }

  @override
  String get tipQuizW7Question => 'Which means “can\'t go,” not “didn\'t go”?';

  @override
  String get pronLearnMore => 'More about pronunciation';

  @override
  String get tipQuizP1Question =>
      '“Chicken” and “egg”: what distinguishes the two words?';

  @override
  String get tipQuizP1Choices =>
      'Whether there is a strong puff of air|The tone|The vowel length|The final consonant';

  @override
  String get tipQuizP2Question => 'What does the h in th indicate?';

  @override
  String get tipQuizP2Choices =>
      'A strong puff of air|Put your tongue between your teeth (English th)|Hold the sound longer|It is silent';

  @override
  String get tipQuizP3Question =>
      '“Enter” and “rice”: what distinguishes the two words?';

  @override
  String get tipQuizP3Choices =>
      'The vowel length|Whether there is a strong puff of air|The tone|The final consonant';

  @override
  String get tipQuizP4Question =>
      'When the same vowel appears twice in a reading, as in aa, what do you do?';

  @override
  String get tipQuizP4Choices =>
      'Hold it longer|Say it as two separate sounds|Say it more forcefully|Say it at a higher pitch';

  @override
  String get tipQuizP5Question => 'What kind of sound is the ɛ in “sunlight”?';

  @override
  String get tipQuizP5Choices =>
      'An open “e” with the mouth wide|An “e” with rounded lips|A sound close to “ee”|A nasal “e”';

  @override
  String get tipQuizP6Question => 'What kind of sound is the ʉ in “hand”?';

  @override
  String get tipQuizP6Choices =>
      '“oo” said with your mouth shaped for “ee”|“oo” said with rounded lips|“ee” followed by “oo”|A nasal “oo”';

  @override
  String get tipQuizP7Question => 'How do you pronounce final k and t?';

  @override
  String get tipQuizP7Choices =>
      'Stop without releasing or adding a vowel|Release them clearly with a vowel|Voice them like g and d|Hold them longer';

  @override
  String get tipQuizP8Question =>
      '“Plate” and “pale”: what distinguishes the two words?';

  @override
  String get tipQuizP8Choices =>
      'Final n and ng|The tone|The vowel length|Whether there is a strong puff of air';

  @override
  String get tipQuizP9Question =>
      'How do you pronounce the initial ng in “money”?';

  @override
  String get tipQuizP9Choices =>
      'Send it through the nose with your mouth open; do not add n before it|Say n, then g|Say g|Do not pronounce it';

  @override
  String get tipQuizP11Question =>
      'How is the polite ending ครับ often heard in conversation?';

  @override
  String get tipQuizP11Choices =>
      'kháp (the r drops)|khrâp (the tone falls)|khráap (it is lengthened)|kráp (the puff disappears)';

  @override
  String get tipQuizT1Question => 'How many tones does Thai have?';

  @override
  String get tipQuizT1Choices => '5|4|6|9';

  @override
  String get tipQuizT5Question => 'What determines the tone?';

  @override
  String get tipQuizT5Choices =>
      'Consonant class × tone mark × syllable type|The tone mark alone|The vowel alone|Position in the sentence';

  @override
  String get tipQuizT6Question => 'What about a syllable with no tone mark?';

  @override
  String get tipQuizT6Choices =>
      'It still has a tone, determined by the combination|It has no tone|It is always mid tone|It is always low tone';

  @override
  String get tipQuizT7Question => 'What does ห do in “dog”?';

  @override
  String get tipQuizT7Choices =>
      'It is silent and makes the syllable follow high-class tone rules|It is pronounced h|It lengthens the vowel|It becomes the final sound';

  @override
  String get tipQuizS1Question => 'How is Thai written?';

  @override
  String get tipQuizS1Choices =>
      'Left to right, without spaces between every word|Right to left|With spaces between every word|Top to bottom';

  @override
  String get tipQuizS2Question => 'Where can a vowel sign appear?';

  @override
  String get tipQuizS2Choices =>
      'Before, after, above, or below a consonant, or surrounding it|Only after a consonant|Only above a consonant|Only before a consonant';

  @override
  String get tipQuizS3Question =>
      'In “child,” เ is written before ด. Which sound comes first?';

  @override
  String get tipQuizS3Choices => 'd, then e|e, then d';

  @override
  String get tipQuizS4Question => 'What is the role of อ in อา?';

  @override
  String get tipQuizS4Choices =>
      'A silent carrier for the vowel sign|It is pronounced “o”|A final n|A tone mark';

  @override
  String get tipQuizS5Question => 'What does ะ indicate on a vowel?';

  @override
  String get tipQuizS5Choices =>
      'A short vowel|A long vowel|A high tone|It is not read';

  @override
  String get tipQuizS6Question => 'What sound does final ด make?';

  @override
  String get tipQuizS6Choices => 't|d|n|It is silent';

  @override
  String get tipQuizS7Question => 'How many tone marks are there?';

  @override
  String get tipQuizS7Choices => '4|2|3|5';

  @override
  String get whatsNewTitle => 'What\'s New';

  @override
  String whatsNewVersion(String version) {
    return 'Version $version';
  }

  @override
  String get whatsNewKindFeature => 'New';

  @override
  String get whatsNewKindImprovement => 'Improved';

  @override
  String get whatsNewKindBugFix => 'Bug fix';

  @override
  String get whatsNewOk => 'OK';

  @override
  String get whatsNew1442StreakTitle => 'Study streak';

  @override
  String get whatsNew1442StreakBody => 'Your streak is now counted correctly.';
}
