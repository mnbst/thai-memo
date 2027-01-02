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
  String get learnSentenceTitle => 'Sentence';

  @override
  String get learnQuizTitle => 'Check quiz';

  @override
  String get learnSummaryQuizTitle => 'Summary quiz';

  @override
  String get learnNextSentence => 'Next sentence';

  @override
  String get learnNextSet => 'Next set';

  @override
  String get feedExplain => 'Explain';

  @override
  String get feedSave => 'Save';

  @override
  String get feedSpeak => 'Speak';

  @override
  String get feedListen => 'Listen';

  @override
  String get feedCheck => 'Check';

  @override
  String get feedCheckAgain => 'Again';

  @override
  String get feedCheckLabel => 'Take the check quiz';

  @override
  String get feedCheckAgainLabel => 'Take the check quiz again';

  @override
  String get feedSwipeNext => 'Swipe up for the next sentence';

  @override
  String get feedSwipeSummary => 'Swipe up for the summary quiz';

  @override
  String get feedSwipeNextSet => 'Swipe up for the next set';

  @override
  String get feedLast => 'This is the last one';

  @override
  String get feedStepExplain => 'Tap Explain for word meanings';

  @override
  String get feedStepCheck => 'Tap Check for one quick question';

  @override
  String get feedReturnLearning => 'Back to learning';

  @override
  String get feedReturnQuiz => 'Back to the quiz';

  @override
  String get feedStart => 'Start';

  @override
  String get feedAudioLoading => 'Loading audio';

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
  String get quizPrompt => 'Choose the missing Thai word';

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
  String get quizOpenSentenceDetail => 'View explanation';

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
    return 'On the free plan, your vocabulary score is capped at $limit words. With Premium, pick up from $count words with words at your level.';
  }

  @override
  String get vocabCapTestedNow => 'Free plan limit';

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
  String get historyDeleteFailed => 'Couldn\'t delete';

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
  String get settingsManageSubscription => 'Manage subscription';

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
  String get settingsWriteReview => 'Write a review';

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
  String get nextTopicPrefix => 'Next topic';

  @override
  String get nextTopicChoose => 'Choose';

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
  String paywallPlanMonthlyPrice(String price) {
    return '$price / month';
  }

  @override
  String get paywallPlanYearlyTitle => 'Yearly';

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
    return 'Vocabulary score: +$diff words!';
  }

  @override
  String paywallLeadSetsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more sets are free today',
      one: '1 more set is free today',
    );
    return '$_temp0';
  }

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
  String get paywallCancelAnytime => 'Cancel anytime';

  @override
  String paywallTrialTermsMonthly(int days, String price) {
    return '$days days free, then renews at $price/month';
  }

  @override
  String paywallTrialTermsYearly(int days, String price) {
    return '$days days free, then renews at $price/year';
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
  String get interviewIntroTitle => 'Three quick questions';

  @override
  String get interviewIntroBody =>
      'Answer three questions for personalized learning tips.';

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
  String get interviewStruggleQuestion => 'What feels hard about Thai?';

  @override
  String get interviewStruggleNone => 'Not sure yet';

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
      'Start with each sentence\'s **sound and meaning**. You\'ll get used to Thai script little by little.';

  @override
  String get philosophy1Chars =>
      'Each sentence is **broken down word by word** with meanings and pronunciation.';

  @override
  String get philosophy1Words =>
      'Sentences are made to match your **vocabulary score**.';

  @override
  String get philosophy1Conv =>
      'Sentence difficulty comes from your **vocabulary test and summary quiz results**.';

  @override
  String get philosophyGoalTravel =>
      'Sentences from **travel situations** come first. With Premium, **topic selection** lets you focus on travel.';

  @override
  String get philosophyGoalWork =>
      'Sentences from **work situations** come first. With Premium, **topic selection** lets you focus on work.';

  @override
  String get philosophyGoalLive =>
      'Sentences from **daily life** come first. With Premium, **topic selection** lets you focus on daily life.';

  @override
  String get philosophyGoalCulture =>
      'Sentences from **dramas and culture** come first. With Premium, **topic selection** lets you focus on the topics you like.';

  @override
  String get philosophyKeyWord => 'Each sentence has **one target word**.';

  @override
  String get philosophy2None =>
      'You don\'t need to read Thai yet. If you\'re unsure how to pronounce something, check the **pronunciation guide** in Settings.';

  @override
  String get philosophy2Script =>
      'The **Thai script guide** in Settings teaches common letters and how spellings are read.';

  @override
  String get philosophy2Tone =>
      'Record yourself in **pronunciation practice** to see which words have the wrong tone. Tone rules are in the **tone guide** in Settings.';

  @override
  String get philosophy2Vocab =>
      'The **summary quiz** tracks how well you know each word and also reviews weak words.';

  @override
  String get philosophyFirstSet =>
      'Your first set is **just one sentence**. Read it, answer the quiz, and the set is done.';

  @override
  String get philosophyStart => 'See how it works';

  @override
  String get notifCoachNow => 'now';

  @override
  String get notifCoachSampleBody => '→ Thank you for the coffee';

  @override
  String get notifCoachEvery => 'Daily at';

  @override
  String notifCoachEnableAt(String time) {
    return 'Send daily at $time';
  }

  @override
  String get notifCoachChangeLater =>
      'You can change the time later in Settings.';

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
  String get quizOfferOneQuestion => 'Take the check quiz';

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
      'We use the microphone to check your pronunciation. Your audio is processed on this device and is never sent to Daily Thai\'s servers.';

  @override
  String get pronunciationPermissionOpenSettings => 'Open Settings';

  @override
  String get ttsThaiVoiceMissing =>
      'Your text-to-speech engine has no Thai voice. Download the voice data to hear the examples.';

  @override
  String get ttsThaiVoiceInstall => 'Download';

  @override
  String get pronunciationSpeechMissing => 'Pronunciation not recognized';

  @override
  String get pronunciationServerOffer => 'If the download never finishes:';

  @override
  String get pronunciationServerUse => 'Check on Apple\'s servers';

  @override
  String get pronunciationServerConsentTitle => 'Check on Apple\'s servers?';

  @override
  String get pronunciationServerConsentSend =>
      'Your recording is sent to Apple\'s speech recognition to check consonants and vowels';

  @override
  String get pronunciationServerConsentNotOurs =>
      'It is never sent to or stored on Daily Thai\'s servers';

  @override
  String get pronunciationServerConsentOnline =>
      'Works only while you\'re online';

  @override
  String get pronunciationServerConsentRevoke =>
      'You can turn this off anytime in Settings. Once Thai data is on your device, checking switches back to on-device automatically';

  @override
  String get pronunciationServerConsentLater => 'Not now';

  @override
  String get pronunciationServerEnabled =>
      'From your next recording, Apple\'s servers will check it';

  @override
  String get pronunciationServerBadge => 'Checked on Apple\'s servers';

  @override
  String get pronunciationServerFailed =>
      'Apple\'s servers couldn\'t check this, so consonants and vowels weren\'t checked — tones only. Try again with a better signal';

  @override
  String get settingsServerRecognition =>
      'Check pronunciation on Apple\'s servers';

  @override
  String get settingsServerRecognitionSubtitle =>
      'Only when Thai dictation data isn\'t on your device, your recording is sent to Apple to check consonants and vowels. Never sent to Daily Thai\'s servers';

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
            'Download Thai speech recognition with the button below to enable it.',
        'other':
            'Add the Thai keyboard under Settings → General → Keyboard, then turn on Dictation at the bottom of the same screen. After that, stay on Wi‑Fi for a few minutes and record again.',
      },
    );
    return '$_temp0';
  }

  @override
  String get pronunciationSpeechAuthDenied =>
      'Speech recognition isn\'t allowed — showing tones only';

  @override
  String get pronunciationSpeechAuthDeniedHow =>
      'Turn on Speech Recognition for this app in the Settings app to enable it.';

  @override
  String get pronunciationSpeechDownload => 'Download Thai speech recognition';

  @override
  String get pronunciationSpeechDownloadStarted =>
      'Download started. Record again when it finishes.';

  @override
  String get pronunciationSpeechDownloadFailed =>
      'Couldn\'t download. Please try again later.';

  @override
  String get pronunciationSpeechThaiUnsupported =>
      'This device can\'t check Thai consonants or vowels — tones only';

  @override
  String get pronunciationSpeechDownloadPending =>
      'Thai speech recognition is downloading. Record again when it finishes.';

  @override
  String get pronunciationSpeechReady =>
      'Thai speech recognition is ready. Record again.';

  @override
  String get pronunciationSpeechDownloadDone =>
      'Download finished. Record again.';

  @override
  String get pronunciationSpeechDownloadScheduled =>
      'Download scheduled. Record again when it finishes.';

  @override
  String get pronunciationSpeechAndroid =>
      'Consonant and vowel checks need Android 13+ — tones only';

  @override
  String get pronunciationCoachShapeMid => 'Keep it flat throughout';

  @override
  String get pronunciationCoachShapeLow => 'Stay low and drift down slightly';

  @override
  String get pronunciationCoachShapeFalling => 'Start high and fall fully';

  @override
  String get pronunciationCoachShapeHigh =>
      'Start above the middle and keep rising';

  @override
  String get pronunciationCoachShapeRising => 'Dip low, then rise';

  @override
  String get pronunciationCoachStepRising => 'Start low, then rise';

  @override
  String get pronunciationCoachStepUp =>
      'Say it higher than the syllable before';

  @override
  String get pronunciationCoachStepSame =>
      'Say it at about the same height as the syllable before';

  @override
  String get pronunciationCoachStepDown =>
      'Say it lower than the syllable before';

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
  String get pronunciationTierPass => 'Passed';

  @override
  String get pronunciationTierNative => 'Native level';

  @override
  String pronunciationToPass(int points) {
    return '$points more to pass';
  }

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
  String get loadTip_toneSuay_head =>
      'Try to say \"beautiful\" and you might accidentally say \"unlucky\"';

  @override
  String get loadTip_toneSuay_thai =>
      'สวย sǔai (rising)＝beautiful\nซวย suai (mid)＝unlucky';

  @override
  String get loadTip_toneSuay_point =>
      'The only difference is the tone. When giving the compliment, let your pitch rise at the end.';

  @override
  String get loadTip_maiPenRai_head =>
      'The phrase you\'ll hear everywhere in Thailand: ไม่เป็นไร (mâi pen rai)';

  @override
  String get loadTip_maiPenRai_thai =>
      'It can mean \"It\'s okay,\" \"Don\'t worry,\" or even \"You\'re welcome.\"';

  @override
  String get loadTip_maiPenRai_point =>
      'A bump, a delay, or a thank-you—the same phrase works for them all.';

  @override
  String get loadTip_silentMark_head =>
      'Thai has a mark that tells you, \"Don\'t pronounce these letters\"';

  @override
  String get loadTip_silentMark_thai => 'จันทร์ jan (moon)\n→ ทร์ is silent';

  @override
  String get loadTip_silentMark_point =>
      'Look for ์ above the letters. It\'s especially common in loanwords.';

  @override
  String get loadTip_number11_head =>
      'Watch out for 1 at the end of Thai numbers';

  @override
  String get loadTip_number11_thai =>
      '1＝หนึ่ง nʉ̀ng\n11＝สิบเอ็ด sìp èt\n21＝ยี่สิบเอ็ด yîi sìp èt';

  @override
  String get loadTip_number11_point =>
      'Above 10, a final 1 sounds like \"et.\" And 20 starts with \"yee,\" not the regular word for two. You\'ll hear both constantly when discussing prices.';

  @override
  String get loadTip_classifier_head =>
      'Thai uses classifier words for counting too';

  @override
  String get loadTip_classifier_thai =>
      'คน khon people\nตัว tua animals／clothes\nอัน an small objects\n\nหมาสองตัว mǎa sɔ̌ɔng tua＝dog two classifier';

  @override
  String get loadTip_classifier_point =>
      'The classifier comes after the number: noun＋number＋classifier.';

  @override
  String get loadTip_price_head => 'The most useful phrase at a market';

  @override
  String get loadTip_price_thai =>
      'อันนี้เท่าไร\nan-níi thâw rài\n＝How much is this?';

  @override
  String get loadTip_price_point =>
      'Add ครับ khráp／คะ khá at the end to be polite. If you miss the answer, handing over a calculator is completely normal.';

  @override
  String get loadTip_wai_head =>
      'Thailand\'s palms-together greeting is called the wai🙏 Hand height depends on the person.';

  @override
  String get loadTip_wai_thai =>
      'Someone your age → chest level\nSomeone senior → nose level';

  @override
  String get loadTip_wai_point =>
      'If someone younger gives you a wai, briefly press your palms together in return.';

  @override
  String get loadTip_finalEight_head =>
      'Thai has 44 consonant letters, but only eight possible final sounds';

  @override
  String get loadTip_finalEight_thai => 'k／t／p／n／m／ng／y／w';

  @override
  String get loadTip_finalEight_point =>
      'At the end of a word, บ・ป・พ・ภ・ฟ all become p. That\'s why different spellings can sound identical.';

  @override
  String get loadTip_pronoun_head =>
      'The Thai word for \"I\" changes with gender and context';

  @override
  String get loadTip_pronoun_thai =>
      'ผม phǒm＝I (male)\nดิฉัน dì-chǎn＝I (female／formal)\nฉัน chǎn＝I (casual)';

  @override
  String get loadTip_pronoun_point =>
      'The first word of your introduction can signal both your gender and the setting.';

  @override
  String get loadTip_politeEnding_head =>
      'The polite ending ค่ะ (khâ) changes form when a woman asks a question';

  @override
  String get loadTip_politeEnding_thai =>
      'Answering: ค่ะ khâ (falling)\nAsking: คะ khá (high)\n\nกินไหมคะ kin mǎi khá＝Would you like to eat?\nกินแล้วค่ะ kin lɛ́ɛw khâ＝I\'ve already eaten';

  @override
  String get loadTip_politeEnding_point =>
      'For men, ครับ (khráp) stays the same.';

  @override
  String get loadTip_aiTwoLetters_head =>
      'Thai has two letters for the \"ai\" sound';

  @override
  String get loadTip_aiTwoLetters_thai => 'ไ (ไป pai go)\nใ (ใจ jai heart)';

  @override
  String get loadTip_aiTwoLetters_point =>
      'They sound exactly the same (ใ is a leftover from an older, different sound). Only 20 words use ใ, so learn those and use ไ for the rest.';

  @override
  String get loadTip_thaiDigits_head =>
      'Thailand has its own set of numerals too';

  @override
  String get loadTip_thaiDigits_thai =>
      '๐ ๑ ๒ ๓ ๔ ๕ ๖ ๗ ๘ ๙\n0 1 2 3 4 5 6 7 8 9';

  @override
  String get loadTip_thaiDigits_point =>
      'Arabic numerals are more common day to day, but you\'ll see Thai numerals at temples, in official documents, and on banknotes.\nAt tourist sites, the price for Thai visitors is sometimes written in Thai numerals only.\n๒๕ is 25.';

  @override
  String get loadTip_kinKhaaw_head =>
      'A Thai alternative to saying \"How are you?\"';

  @override
  String get loadTip_kinKhaaw_thai =>
      'กินข้าวหรือยัง\nkin khâaw rʉ̌ʉ yang\n＝Have you eaten yet?';

  @override
  String get loadTip_kinKhaaw_point =>
      'It isn\'t always a literal meal invitation. If you have eaten, simply answer กินแล้ว (kin lɛ́ɛw).';

  @override
  String get loadTip_aroi_head => 'Eating Thai food? Say this first';

  @override
  String get loadTip_aroi_thai =>
      'อร่อย à-ròi＝delicious\nอร่อยมาก à-ròi mâak＝very delicious';

  @override
  String get loadTip_aroi_point =>
      'Just add \"mahk\" (mâak) at the end. The people at the restaurant will love hearing it.';

  @override
  String get loadTip_khothot_head =>
      'ขอโทษ khɔ̌ɔ thôot means more than just \"I\'m sorry\"';

  @override
  String get loadTip_khothot_thai =>
      '・to apologize\n・to get someone\'s attention\n・to pass in front of someone';

  @override
  String get loadTip_khothot_point =>
      'It covers both \"sorry\" and \"excuse me\" in English.';

  @override
  String get loadTip_chaiMai_head =>
      'In Thai, answer a yes-or-no question with its verb';

  @override
  String get loadTip_chaiMai_thai =>
      'ใช่ไหม châi mǎi＝Is that right?\n→ ใช่ châi＝That\'s right\n\nไปไหม pai mǎi＝Are you going?\n→ ไป pai＝I\'m going\n→ ไม่ไป mâi pai＝I\'m not going';

  @override
  String get loadTip_chaiMai_point =>
      'Repeating the verb sounds more natural than using one universal word for \"yes.\"';

  @override
  String get loadTip_maiEkTho_head =>
      'The tone mark ้ produces different tones with different consonants';

  @override
  String get loadTip_maiEkTho_thai =>
      'บ้าน bâan house → falling (mid-class consonant)\nน้ำ náam water → high (low-class consonant)';

  @override
  String get loadTip_maiEkTho_point =>
      'Even with the same mark, the tone changes according to the consonant class.';

  @override
  String get loadTip_eating_head => 'How to eat Thai food';

  @override
  String get loadTip_eating_thai =>
      'Hold a spoon in your right hand and a fork in your left.\nUse the fork to push food onto the spoon, then eat from the spoon.';

  @override
  String get loadTip_eating_point =>
      'Chopsticks are mainly for noodle dishes. It\'s polite not to put the fork in your mouth.';

  @override
  String get loadTip_temple_head =>
      'Three etiquette tips for visiting a Thai temple';

  @override
  String get loadTip_temple_thai =>
      '・remove your shoes\n・cover your shoulders and knees\n・don\'t sit higher than a Buddha image';

  @override
  String get loadTip_temple_point =>
      'Some temples won\'t admit visitors in shorts or tank tops.';

  @override
  String get loadTip_songkran_head => 'Thai New Year is in April';

  @override
  String get loadTip_songkran_thai =>
      'สงกรานต์ sǒngkraan (Songkran)\nEvery year, April 13–15';

  @override
  String get loadTip_songkran_point =>
      'It\'s a festival where people splash water to celebrate the new year. If you get soaked in the street, smile and say สุขสันต์วันสงกรานต์ sùk-sǎn wan sǒngkraan (Happy Songkran!).';

  @override
  String get loadTip_loyKrathong_head =>
      'Thailand\'s floating-lantern festival: Loy Krathong';

  @override
  String get loadTip_loyKrathong_thai =>
      'ลอยกระทง lɔɔi kràthong\nลอย lɔɔi＝float\nกระทง kràthong＝floating basket';

  @override
  String get loadTip_loyKrathong_point =>
      'On the full moon of the 12th lunar month, people float decorated baskets on rivers to thank the water spirits.';

  @override
  String get loadTip_cluster_head =>
      'Some Thai words pronounce two consonants together';

  @override
  String get loadTip_cluster_thai =>
      'ปลา plaa fish\nกรุง krung city／capital\nขวา khwǎa right';

  @override
  String get loadTip_cluster_point =>
      'Say \"plaa\" in one smooth syllable, not \"puh-laa.\"';

  @override
  String get loadTip_ueaVowel_head =>
      'One of the trickiest Thai vowels for English speakers: เอือ ʉa';

  @override
  String get loadTip_ueaVowel_thai =>
      'เมือง mʉang city／country\nเรือ rʉa boat\nเสือ sʉ̌a tiger';

  @override
  String get loadTip_ueaVowel_point =>
      'Shape your mouth for \"ee,\" say \"oo,\" then glide into \"ah.\"';

  @override
  String get loadTip_tha_head =>
      'In Thai, \"she\" and an intimate \"you\" can be the same word';

  @override
  String get loadTip_tha_thai => 'เธอ thəə';

  @override
  String get loadTip_tha_point =>
      'It can mean \"you\" when addressing a partner or someone close, and \"she\" when talking about someone. You\'ll hear it constantly in songs and dramas.';

  @override
  String get loadTip_555_head => 'In Thai, \"lol\" is 555';

  @override
  String get loadTip_555_thai => '5＝ห้า hâa\n555＝ฮ่าฮ่าฮ่า hâa hâa hâa';

  @override
  String get loadTip_555_point =>
      'The number 5 sounds just like a laugh. On social media and in chats, the funnier it is, the more 5s you\'ll see.';

  @override
  String get loadTip_maiYamok_head => 'The Thai mark ๆ means \"say it again\"';

  @override
  String get loadTip_maiYamok_thai =>
      'เด็กๆ dèk dèk children\nช้าๆ cháa cháa slowly\nเร็วๆ reo reo hurry up';

  @override
  String get loadTip_maiYamok_point =>
      'Read the word before it twice. It adds plurality or emphasis.';

  @override
  String get loadTip_noSpaces_head => 'Thai doesn\'t put spaces between words';

  @override
  String get loadTip_noSpaces_thai =>
      'ฉันชอบกินข้าวผัด\nchǎn chɔ̂ɔp kin khâaw phàt\nI like fried rice';

  @override
  String get loadTip_noSpaces_point =>
      'Spaces mark breaks between phrases or sentences. You spot word boundaries by recognizing words you know.';

  @override
  String get loadTip_finalR_head =>
      'At the end of a syllable, ร and ล are read as \"n\"';

  @override
  String get loadTip_finalR_thai =>
      'อาหาร aahǎan food\nพร phɔɔn blessing\nฟุตบอล fútbɔɔn soccer';

  @override
  String get loadTip_finalR_point =>
      'They\'re r and l at the start of a syllable, but n at the end.';

  @override
  String get loadTip_fourS_head =>
      'The Thai alphabet has four letters for \"s\"';

  @override
  String get loadTip_fourS_thai =>
      'ส (เสือ sʉ̌a tiger)\nซ (โซ่ sôo chain)\nศ (ศาลา sǎalaa pavilion)\nษ (ฤๅษี rʉʉsǐi hermit)';

  @override
  String get loadTip_fourS_point =>
      'At the start of a syllable, all sound like s. ศ and ษ are used mainly in words from Sanskrit.';

  @override
  String get loadTip_krengJai_head =>
      'A feeling Thai people value: เกรงใจ kreeng jai';

  @override
  String get loadTip_krengJai_thai =>
      'Not wanting to trouble others or make them go out of their way for you. A sense of reluctance to impose on others.';

  @override
  String get loadTip_krengJai_point =>
      'ไม่ต้องเกรงใจ mâi tɔ̂ng kreeng jai\nDon\'t hold back / Make yourself at home';

  @override
  String get loadTip_paiNaiMaa_head =>
      '\"Where have you been?\" is a Thai greeting';

  @override
  String get loadTip_paiNaiMaa_thai =>
      'ไปไหนมา pai nǎi maa Where have you been?\nไปไหน pai nǎi Where are you going?';

  @override
  String get loadTip_paiNaiMaa_point =>
      'It\'s often used like \"Hey!\" without expecting a detailed answer.\nA reply like ไปธุระมา pai thúrá maa (Just running errands) is fine.';

  @override
  String get loadTip_diao_head =>
      'เดี๋ยว dǐao can mean \"wait a sec\" or \"later\"';

  @override
  String get loadTip_diao_thai =>
      'เดี๋ยวก่อน dǐao kɔ̀ɔn Wait a moment\nเดี๋ยวมา dǐao maa Be right back\nเดี๋ยวค่อยทำ dǐao khɔ̂i tham I\'ll do it later';

  @override
  String get loadTip_diao_point =>
      'Just how soon \"right back\" is depends on the person.';

  @override
  String get loadTip_nickname_head => 'Almost every Thai person has a nickname';

  @override
  String get loadTip_nickname_thai =>
      'ชื่อเล่น chʉ̂ʉ lên nickname\n\nFormal names can be long, so people go by short nicknames—even at work.';

  @override
  String get loadTip_nickname_point =>
      'กุ้ง kûng Shrimp\nมด mót Ant\nเบียร์ bia Beer';

  @override
  String get loadTip_buddhistYear_head =>
      'Thai years are the Western year + 543';

  @override
  String get loadTip_buddhistYear_thai => 'พ.ศ. phɔɔ sɔ̌ɔ Buddhist Era';

  @override
  String get loadTip_buddhistYear_point =>
      '2026 is 2569 in the Buddhist Era. Official documents, calendars, and news dates use this year.';

  @override
  String get loadTip_thaiTime_head =>
      'Thai changes how it tells time depending on the part of the day';

  @override
  String get loadTip_thaiTime_thai =>
      '2 a.m. ตีสอง tii sɔ̌ɔng\n7 a.m. เจ็ดโมงเช้า jèt moong cháao\n2 p.m. บ่ายสองโมง bàai sɔ̌ɔng moong\n8 p.m. สองทุ่ม sɔ̌ɔng thûm';

  @override
  String get loadTip_thaiTime_point =>
      '8 p.m. is \"two\" because the count starts over at 7 p.m.';

  @override
  String get loadTip_rue_head =>
      'A special Thai letter outside the 44 consonants';

  @override
  String get loadTip_rue_thai =>
      'ฤ rʉ／ri\n\nฤดู rʉ́duu season\nอังกฤษ angkrìt England／English';

  @override
  String get loadTip_rue_point =>
      'It isn\'t one of the 44 consonants—it\'s treated as a kind of vowel—and appears in words from Sanskrit.';

  @override
  String get loadTip_oAng_head => 'อ is the consonant vowels sit on';

  @override
  String get loadTip_oAng_thai =>
      'อ่าน àan read\nอิ่ม ìm full (after eating)\nอ้วน ûan fat';

  @override
  String get loadTip_oAng_point =>
      'Most Thai vowel signs can\'t stand alone, so words that start with a vowel are written on อ.\nIt can also be the vowel ɔɔ, as in พ่อ phɔ̂ɔ (father).';

  @override
  String get loadTip_similarLetters_head =>
      'In Thai, a tiny stroke turns one letter into another';

  @override
  String get loadTip_similarLetters_thai =>
      'ด d／ต t\nดี dii good・ตา taa eye\n\nบ b／ป p\nบิน bin fly・ปิด pìt close';

  @override
  String get loadTip_similarLetters_point =>
      'ป has a line sticking up, and ต has a notched top. That\'s how you tell them apart.';

  @override
  String get loadTip_hoNam_head => 'A silent ห changes the tone';

  @override
  String get loadTip_hoNam_thai =>
      'มา maa come\nหมา mǎa dog\n\nหนู nǔu mouse\nหวาน wǎan sweet';

  @override
  String get loadTip_hoNam_point =>
      'Before ง ญ น ม ย ร ล ว, ห is silent and makes the next letter follow high-consonant tone rules.';

  @override
  String get loadTip_oNam_head =>
      'Only four words use a silent อ to change the tone';

  @override
  String get loadTip_oNam_thai =>
      'อยู่ yùu be／stay\nอย่า yàa don\'t\nอย่าง yàang like／kind\nอยาก yàak want to';

  @override
  String get loadTip_oNam_point =>
      'A handy memory phrase: อย่าอยู่อย่างอยาก yàa yùu yàang yàak (Don\'t live in want).';

  @override
  String get loadTip_sabaai_head =>
      'สบาย sabaai covers \"well,\" \"relaxed,\" and \"comfortable\"';

  @override
  String get loadTip_sabaai_thai =>
      'สบายดีไหม sabaai dii mǎi How are you?\nสบายๆ sabaai sabaai Take it easy\nไม่สบาย mâi sabaai I\'m not feeling well';

  @override
  String get loadTip_sabaai_point =>
      'Note: ไม่สบาย usually means \"sick,\" not just \"uncomfortable.\"';

  @override
  String get loadTip_jaiWords_head =>
      'Lots of Thai words are built from ใจ jai (heart)';

  @override
  String get loadTip_jaiWords_thai =>
      'ใจดี jai dii kind\nใจร้อน jai rɔ́ɔn short-tempered (hot heart)\nใจเย็น jai yen calm (cool heart)\nเสียใจ sǐa jai sorry／sad';

  @override
  String get loadTip_jaiWords_point =>
      'ใจเย็นๆ jai yen yen is the go-to phrase for \"Calm down.\"';

  @override
  String get loadTip_na_head =>
      'Adding นะ ná at the end makes Thai sound softer';

  @override
  String get loadTip_na_thai =>
      'ไปนะ pai ná I\'m going now\nขอบคุณนะ khɔ̀ɔp khun ná Thanks\nอย่าลืมนะ yàa lʉʉm ná Don\'t forget, OK?';

  @override
  String get loadTip_na_point =>
      'It softens what you say or adds a friendly nudge.';

  @override
  String get loadTip_khrapReply_head =>
      'ครับ khráp and ค่ะ khâ alone can mean \"yes\"';

  @override
  String get loadTip_khrapReply_thai =>
      'When someone calls your name: ครับ khráp／ค่ะ khâ\nWhen you\'re listening and nodding along: ครับ khráp／ค่ะ khâ';

  @override
  String get loadTip_khrapReply_point =>
      'They\'re usually sentence endings, but they also work as replies on their own.';

  @override
  String get loadTip_jaa_head => 'The casual way to say \"yes\": จ้า jâa';

  @override
  String get loadTip_jaa_thai =>
      'ครับ khráp／ค่ะ khâ yes (polite)\nจ้า jâa yeah! (casual)';

  @override
  String get loadTip_jaa_point =>
      'Use it to answer when someone calls you, or at the end of a phrase like ขอบคุณจ้า khɔ̀ɔp khun jâa (thanks!). For friends, family, and chats.';

  @override
  String get loadTip_phiNong_head =>
      'In Thailand, even strangers are called \"older\" or \"younger sibling\"';

  @override
  String get loadTip_phiNong_thai =>
      'พี่ phîi older (brother／sister)\nน้อง nɔ́ɔng younger (brother／sister)';

  @override
  String get loadTip_phiNong_point =>
      'People often call non-relatives พี่ phîi or น้อง nɔ́ɔng too—like calling a server น้อง nɔ́ɔng.\nIt also goes before names: พี่ต้น phîi tôn (Ton).';

  @override
  String get loadTip_baht_head => 'Thai money: baht and satang';

  @override
  String get loadTip_baht_thai =>
      'บาท bàat baht\nสตางค์ sataang satang\n100 satang＝1 baht\n\nยี่สิบบาท yîi sìp bàat 20 baht';

  @override
  String get loadTip_baht_point =>
      'Banknotes come in 20, 50, 100, 500, and 1000 baht. Satang coins are rarely seen these days.';

  @override
  String get loadTip_order_head =>
      'At Thai food stalls, \"large\" is พิเศษ phísèet (special)';

  @override
  String get loadTip_order_thai =>
      'ผัดไทยพิเศษ phàt thai phísèet＝large pad thai';

  @override
  String get loadTip_order_point =>
      'Add it after the dish name. Most shops add more meat or noodles for a bit extra.';

  @override
  String get loadTip_khaiDao_head => '\"Add a fried egg\" is เอาไข่ดาวด้วย';

  @override
  String get loadTip_khaiDao_thai =>
      'เอาไข่ดาวด้วย ao khài daao dûai＝add a fried egg, too';

  @override
  String get loadTip_khaiDao_point =>
      'ด้วย dûai at the end adds \"too.\" A classic order with basil stir-fry rice.';

  @override
  String get loadTip_klapBaan_head => '\"To go\" is เอากลับบ้าน';

  @override
  String get loadTip_klapBaan_thai =>
      'เอากลับบ้าน ao klàp bâan＝to go\nกินที่นี่ kin thîi nîi＝eat here';

  @override
  String get loadTip_klapBaan_point =>
      'Literally \"take home.\" Shops often ask this when you order.';

  @override
  String get loadTip_dayColors_head =>
      'In Thailand, each day of the week has a color';

  @override
  String get loadTip_dayColors_thai =>
      'Sun red／Mon yellow／Tue pink／Wed green\nThu orange／Fri light blue／Sat purple\n\nสีเหลือง sǐi lʉ̌ang yellow';

  @override
  String get loadTip_dayColors_point =>
      'Many people value the color of the day they were born, and use it when choosing clothes or amulets.';

  @override
  String get loadTip_tuktuk_head =>
      'Check the price before you ride a tuk-tuk or motorbike taxi';

  @override
  String get loadTip_tuktuk_thai =>
      'ตุ๊กตุ๊ก túk túk tuk-tuk\nไป…เท่าไหร่ pai … thâorài How much to ...?';

  @override
  String get loadTip_tuktuk_point =>
      'Tuk-tuks usually have no meter, and motorbike taxis often have a fare chart—either way, confirm the price before getting on.';

  @override
  String get loadTip_penCan_head =>
      '\"Know how to\" is เป็น pen after the verb';

  @override
  String get loadTip_penCan_thai =>
      'ทำอาหารเป็น tham aahǎan pen＝can cook\nว่ายน้ำเป็น wâai náam pen＝can swim';

  @override
  String get loadTip_penCan_point => 'It means a skill you have learned.';

  @override
  String get loadTip_thamPen_head => '\"Pretend\" is ทำเป็น tham pen';

  @override
  String get loadTip_thamPen_thai =>
      'ทำเป็นไม่รู้ tham pen mâi rúu＝pretend not to know\nทำเป็นใจดี tham pen jai dii＝pretend to be kind';

  @override
  String get loadTip_thamPen_point =>
      'ทำเป็น tham pen＋a description means \"pretend,\" often sarcastic.';

  @override
  String get loadTip_klai_head =>
      'In Thai, \"near\" and \"far\" differ only by tone';

  @override
  String get loadTip_klai_thai =>
      'ใกล้ klâi (falling)＝near\nไกล klai (mid)＝far';

  @override
  String get loadTip_klai_point =>
      'Ask for directions and hear a falling klâi? It\'s close. A flat klai means it\'s a long way.';

  @override
  String get loadTip_khaaw_head => '\"Khaaw\" comes in three tones';

  @override
  String get loadTip_khaaw_thai =>
      'ข้าว khâaw (falling)＝rice\nข่าว khàaw (low)＝news\nขาว khǎaw (rising)＝white';

  @override
  String get loadTip_khaaw_point =>
      'ข้าวขาว khâaw khǎaw means \"white rice\"—a great drill for switching tones.';

  @override
  String get loadTip_suea_head =>
      'Go shopping for a \"shirt\" and end up asking for a \"tiger\"';

  @override
  String get loadTip_suea_thai =>
      'เสื้อ sʉ̂a (falling)＝shirt\nเสือ sʉ̌a (rising)＝tiger';

  @override
  String get loadTip_suea_point =>
      'The only difference is one mark, ้. At a clothes shop, let your voice fall.';

  @override
  String get loadTip_maiMai_head =>
      'A Thai tongue twister that\'s just \"mai\" five times';

  @override
  String get loadTip_maiMai_thai =>
      'ไม้ใหม่ไม่ไหม้ไหม\nmái mài mâi mâi mǎi\nDoesn\'t new wood burn?';

  @override
  String get loadTip_maiMai_point =>
      'ไม้ mái wood／ใหม่ mài new／ไม่ mâi not／ไหม้ mâi burn／ไหม mǎi question\nAll \"mai\"—only the tones differ.';

  @override
  String get loadTip_puu_head => '\"Crab\" and \"grandpa\" are one mark apart';

  @override
  String get loadTip_puu_thai =>
      'ปู puu (mid)＝crab\nปู่ pùu (low)＝grandfather (father\'s side)';

  @override
  String get loadTip_puu_point =>
      'Say ปู่ at a seafood place and you\'re ordering grandpa.';

  @override
  String get loadTip_paa_head => '\"Paa\" can mean throw, forest, or auntie';

  @override
  String get loadTip_paa_thai =>
      'ปา paa (mid)＝throw\nป่า pàa (low)＝forest\nป้า pâa (falling)＝auntie';

  @override
  String get loadTip_paa_point =>
      'ป้า is a parent\'s older sister, and also a friendly way to address an older woman.';

  @override
  String get loadTip_checkBin_head => 'How to ask for the bill in Thailand';

  @override
  String get loadTip_checkBin_thai =>
      'เช็คบิล chék bin\nเก็บเงินด้วย kèp ngən dûay';

  @override
  String get loadTip_checkBin_point =>
      'เช็คบิล comes from English \"check bill.\" At street stalls, เก็บเงินด้วย plus ครับ khráp／ค่ะ khâ sounds more natural.';

  @override
  String get loadTip_maiPhet_head =>
      'The first spice-level phrases to learn for Thai food';

  @override
  String get loadTip_maiPhet_thai =>
      'ไม่เผ็ด mâi phèt not spicy\nเผ็ดนิดหน่อย phèt nít nɔ̀i a little spicy\nเผ็ดมาก phèt mâak very spicy';

  @override
  String get loadTip_maiPhet_point =>
      '\"A little\" is by Thai standards. If in doubt, start with ไม่เผ็ด mâi phèt.';

  @override
  String get loadTip_hongNaam_head => 'The most useful phrase when traveling';

  @override
  String get loadTip_hongNaam_thai =>
      'ห้องน้ำอยู่ที่ไหน\nhɔ̂ng náam yùu thîi nǎi\nWhere is the restroom?';

  @override
  String get loadTip_hongNaam_point =>
      'ห้องน้ำ literally means \"water room.\" Add ครับ khráp／ค่ะ khâ at the end to sound polite.';

  @override
  String get loadTip_araiKorDai_head =>
      '\"Anything is fine\" is a question word plus ก็ได้ kɔ̂ɔ dâai';

  @override
  String get loadTip_araiKorDai_thai =>
      'อะไรก็ได้ à-rai kɔ̂ɔ dâai anything is fine\nที่ไหนก็ได้ thîi nǎi kɔ̂ɔ dâai anywhere is fine\nเมื่อไหร่ก็ได้ mʉ̂a-rài kɔ̂ɔ dâai anytime is fine';

  @override
  String get loadTip_araiKorDai_point => 'Just swap the question word.';

  @override
  String get loadTip_suuSuu_head =>
      'Thai for \"You can do it!\" is สู้ๆ sûu sûu';

  @override
  String get loadTip_suuSuu_thai =>
      'สู้ๆ sûu sûu\nสู้ๆน้า sûu sûu náa softer and cuter\nสู้เว้ย sûu wə́əi rough, among close friends';

  @override
  String get loadTip_suuSuu_point =>
      'สู้ sûu means \"to fight.\" Use it before exams or for your idol.';

  @override
  String get loadTip_keng_head =>
      'Thai for \"Great! You\'re good at it!\" is เก่ง kèng';

  @override
  String get loadTip_keng_thai =>
      'เก่งจัง kèng jang so good\nพูดไทยเก่ง phûut thai kèng you speak Thai well';

  @override
  String get loadTip_keng_point =>
      'You\'ll hear this a lot once you speak a little Thai. Reply with ยังไม่เก่ง yang mâi kèng (not yet).';

  @override
  String get loadTip_khitThueng_head => '\"I miss you\" is คิดถึง khít thʉ̌ng';

  @override
  String get loadTip_khitThueng_thai =>
      'คิดถึง khít thʉ̌ng\nคิดถึงนะ khít thʉ̌ng ná I miss you';

  @override
  String get loadTip_khitThueng_point =>
      'Literally \"to think of.\" Use it for a partner, family, or even Thai food.';

  @override
  String get loadTip_yinDii_head => 'How to say \"Nice to meet you\"';

  @override
  String get loadTip_yinDii_thai =>
      'ยินดีที่ได้รู้จัก\nyin-dii thîi dâai rúu-jàk';

  @override
  String get loadTip_yinDii_point =>
      'ยินดี yin-dii glad／ที่ได้ thîi dâai to get to／รู้จัก rúu-jàk know someone\nLiterally \"glad to get to know you.\"';

  @override
  String get loadTip_naam_head => 'น้ำ náam isn\'t just \"water\"';

  @override
  String get loadTip_naam_thai =>
      'น้ำส้ม náam sôm orange juice\nน้ำปลา náam plaa fish sauce\nน้ำตา náam taa tears';

  @override
  String get loadTip_naam_point =>
      'น้ำ means any liquid: \"orange water,\" \"fish water,\" \"eye water.\"';

  @override
  String get loadTip_khaawPhat_head =>
      'Thai dish names make sense once you know the order';

  @override
  String get loadTip_khaawPhat_thai =>
      'ข้าว＋ผัด＋กุ้ง\nkhâaw phàt kûng rice＋fry＋shrimp＝shrimp fried rice\n\nข้าวต้มปลา khâaw tôm plaa fish rice soup (rice＋boil＋fish)';

  @override
  String get loadTip_khaawPhat_point => 'Base → cooking method → topping.';

  @override
  String get loadTip_yiiSip_head => 'Thai 20 isn\'t \"two tens\"';

  @override
  String get loadTip_yiiSip_thai =>
      '10 สิบ sìp\n20 ยี่สิบ yîi-sìp\n30 สามสิบ sǎam-sìp';

  @override
  String get loadTip_yiiSip_point =>
      'When the tens digit is 2 (20–29), use ยี่ yîi instead of สอง sɔ̌ɔng (2). 21 is ยี่สิบเอ็ด yîi-sìp-èt.';

  @override
  String get loadTip_bigNumbers_head =>
      'Thai has a word for \"hundred thousand\"';

  @override
  String get loadTip_bigNumbers_thai =>
      'หมื่น mʉ̀ʉn ten thousand\nแสน sɛ̌ɛn hundred thousand\nล้าน láan million';

  @override
  String get loadTip_bigNumbers_point =>
      '100,000 baht is หนึ่งแสนบาท nʉ̀ng sɛ̌ɛn bàat. You\'ll see it in prices and rent.';

  @override
  String get loadTip_kiiMoong_head =>
      '\"What time?\" and \"How many hours?\" differ by one word';

  @override
  String get loadTip_kiiMoong_thai =>
      'กี่โมง kìi moong what time?\nกี่ชั่วโมง kìi chûa-moong how many hours?';

  @override
  String get loadTip_kiiMoong_point =>
      'Ask when the bus leaves with กี่โมง kìi moong, and how long it takes with กี่ชั่วโมง kìi chûa-moong.';

  @override
  String get loadTip_farang_head => 'ฝรั่ง can mean \"Westerner\" or \"guava\"';

  @override
  String get loadTip_farang_thai => 'ฝรั่ง fà-ràng';

  @override
  String get loadTip_farang_point =>
      'It refers to people from Western countries, and also to the guava fruit. At a fruit stall, it\'s probably the guava.\nPotato is มันฝรั่ง man fà-ràng, literally \"Western tuber.\"';

  @override
  String get loadTip_fin_head => 'A Thai word for fans: ฟิน fin';

  @override
  String get loadTip_fin_thai =>
      'ฟิน fin blissful, swooning\nฟินมาก fin mâak so blissful';

  @override
  String get loadTip_fin_point =>
      'The happy feeling after a scene you love. You\'ll see it all over drama comment sections.';

  @override
  String get loadTip_pang_head => 'ปัง pang, a word all over Thai social media';

  @override
  String get loadTip_pang_thai =>
      'ปัง pang amazing, a hit\nปังมาก pang mâak absolutely amazing';

  @override
  String get loadTip_pang_point =>
      'Used when an outfit, song, or drama is a hit.';

  @override
  String get loadTip_chill_head => 'English \"chill\" becomes \"chin\" in Thai';

  @override
  String get loadTip_chill_thai => 'ชิลๆ chin chin chill, relaxed';

  @override
  String get loadTip_chill_point =>
      'A final ล is read as n, so chill turns into chin. If asked about your day off, just say ชิลๆ chin chin.';

  @override
  String get loadTip_thee_head => 'Thai เท means \"pour\" and \"ditch\"';

  @override
  String get loadTip_thee_thai =>
      'เท thee\nโดนเท doon thee got ditched, got dumped';

  @override
  String get loadTip_thee_point =>
      'It originally means to pour out. Picture your plans being poured away.';

  @override
  String get loadTip_faen_head =>
      'Thai for \"boyfriend／girlfriend\" is แฟน fɛɛn';

  @override
  String get loadTip_faen_thai =>
      'แฟน fɛɛn\nมีแฟนไหม mii fɛɛn mǎi do you have a partner?';

  @override
  String get loadTip_faen_point =>
      'It comes from English \"fan.\" For actual fans, Thai says แฟนคลับ fɛɛn khláp.';

  @override
  String get loadTip_headFeet_head => 'Mind the head and the feet in Thailand';

  @override
  String get loadTip_headFeet_thai =>
      'The head is the most respected part of the body, so avoid patting even a child\'s head.';

  @override
  String get loadTip_headFeet_point =>
      'Feet are considered low. Pointing at things with your feet or showing someone your soles is rude.';

  @override
  String get loadTip_seasons_head => 'Most of Thailand has three seasons';

  @override
  String get loadTip_seasons_thai =>
      'หน้าร้อน nâa rɔ́ɔn hot season (Mar–May)\nหน้าฝน nâa fǒn rainy season (Jun–Oct)\nหน้าหนาว nâa nǎaw cool season (Nov–Feb)';

  @override
  String get loadTip_seasons_point =>
      'หน้า usually means \"face,\" but here it means \"season.\" Months are approximate, and the south has just hot and rainy seasons.';

  @override
  String get loadTip_convenience_head =>
      'What the cashier asks at a Thai convenience store';

  @override
  String get loadTip_convenience_thai =>
      'รับถุงไหม ráp thǔng mǎi do you need a bag?\nอุ่นไหม ùn mǎi shall I heat it up?';

  @override
  String get loadTip_convenience_point =>
      'Just answer เอา ao (yes) or ไม่เอา mâi ao (no).';

  @override
  String get loadTip_khopJai_head =>
      'Use ขอบใจ khɔ̀ɔp jai to thank someone younger';

  @override
  String get loadTip_khopJai_thai =>
      'ขอบคุณ khɔ̀ɔp khun to anyone\nขอบใจ khɔ̀ɔp jai to someone younger or close';

  @override
  String get loadTip_khopJai_point =>
      'When in doubt, use ขอบคุณ khɔ̀ɔp khun. Saying ขอบใจ khɔ̀ɔp jai to an elder can sound rude.';

  @override
  String get loadTip_paaLung_head =>
      'In Thailand, you call older strangers \"auntie\" and \"uncle\"';

  @override
  String get loadTip_paaLung_thai =>
      'ป้า pâa older woman\nลุง lung older man\nน้า náa someone a bit older';

  @override
  String get loadTip_paaLung_point =>
      'Originally a parent\'s older siblings (ป้า pâa, ลุง lung) and mother\'s younger siblings (น้า náa). Common with street vendors.';

  @override
  String get loadTip_rorHan_head =>
      'In Thai, รร is called ร หัน rɔɔ hǎn. Like ั, it marks a short a';

  @override
  String get loadTip_rorHan_thai =>
      'กรรม kam karma\nธรรมชาติ tham-má-châat nature\nบรรยาย ban-yaai lecture';

  @override
  String get loadTip_rorHan_point =>
      'With a final consonant after it, read a (กรรม kam); without one, read an (บรร ban).';

  @override
  String get loadTip_weddingCongrats_head =>
      'Congratulating the bride and groom at a Thai wedding';

  @override
  String get loadTip_weddingCongrats_thai =>
      'ยินดีด้วยนะ ขอให้รักกันนานๆ\nyin-dii dûai ná, khɔ̌ɔ hâi rák kan naan-naan';

  @override
  String get loadTip_weddingCongrats_point =>
      '\"Congratulations, may you love each other for a long, long time.\" Put ขอให้ khɔ̌ɔ hâi in front of any wish to turn it into a blessing.';

  @override
  String get loadTip_condolence_head =>
      'What to say to the family at a Thai funeral';

  @override
  String get loadTip_condolence_thai =>
      'ขอแสดงความเสียใจด้วย\nkhɔ̌ɔ sà-dɛɛng khwaam-sǐa-jai dûai';

  @override
  String get loadTip_condolence_point =>
      'The standard \"My condolences.\" With someone close, เสียใจด้วยนะ sǐa-jai dûai ná (\"I\'m so sorry\") is enough.';

  @override
  String get loadTip_babyNaaKliat_head =>
      'In old Thailand, you didn\'t call a baby \"cute\"';

  @override
  String get loadTip_babyNaaKliat_thai =>
      'น่าเกลียดน่าชัง\nnâa-klìat nâa-chang';

  @override
  String get loadTip_babyNaaKliat_point =>
      'Literally \"ugly and hateful.\"\nPraise was thought to attract evil spirits, so people complimented babies with the opposite. Older Thais still use it today as a compliment for babies.';

  @override
  String get loadTip_elderBlessing_head => 'A birthday blessing for an elder';

  @override
  String get loadTip_elderBlessing_thai =>
      'ขอให้อายุยืน สุขภาพแข็งแรง\nkhɔ̌ɔ hâi aa-yú yʉʉn, sùk-khà-phâap khɛ̌ng-rɛɛng';

  @override
  String get loadTip_elderBlessing_point =>
      '\"Wishing you a long life and good health.\" Traditionally, younger people don\'t bless elders on their own authority: they open with ขออำนาจคุณพระศรีรัตนตรัย khɔ̌ɔ am-nâat khun-phrá-sǐi-rát-tà-ná-trai (\"by the power of the Triple Gem\") to be polite.';

  @override
  String get loadTip_newHouse_head =>
      'A very Thai wish for someone\'s new home';

  @override
  String get loadTip_newHouse_thai =>
      'ขอให้อยู่เย็นเป็นสุข\nkhɔ̌ɔ hâi yùu yen pen sùk';

  @override
  String get loadTip_newHouse_point =>
      '\"May you live in peace and happiness.\" เย็น yen means both \"cool\" and \"calm.\"';

  @override
  String get loadTip_anumodana_head => 'Sharing in someone\'s good deeds';

  @override
  String get loadTip_anumodana_thai =>
      'อนุโมทนาด้วยนะ\nà-nú-moo-thá-naa dûai ná';

  @override
  String get loadTip_anumodana_point =>
      'When a friend ordains or makes merit, say this. It means \"I rejoice in your merit.\"';

  @override
  String get loadTip_saathu_head =>
      'สาธุ sǎa-thú at the end of a chant or blessing';

  @override
  String get loadTip_saathu_thai => 'สาธุ sǎa-thú＝so be it';

  @override
  String get loadTip_saathu_point =>
      'Press your palms together as you say it, a bit like \"amen.\"';

  @override
  String get loadTip_diaoSuay_head =>
      '\"You\'ll be pretty soon\" is a threat in Thai';

  @override
  String get loadTip_diaoSuay_thai => 'เดี๋ยวก็สวยหรอก\ndǐao kɔ̂ɔ sǔai rɔ̀ɔk';

  @override
  String get loadTip_diaoSuay_point =>
      'In casual speech, สวย sǔai can also mean \"get into trouble,\" so this means \"You\'re going to regret this.\" It\'s said to someone who keeps ignoring a warning.';

  @override
  String get loadTip_mot_head => 'หมด mòt can mean \"all\" or \"run out\"';

  @override
  String get loadTip_mot_thai =>
      'รักหมดใจ rák mòt jai love with all my heart\nหมดใจ mòt jai to be completely done with someone';

  @override
  String get loadTip_mot_point =>
      'With รัก rák in front, it means \"with my whole heart\"; on its own, หมดใจ mòt jai means your feelings have run out. People say it after small frustrations have piled up.';

  @override
  String get loadTip_maiAo_head =>
      '\"No cilantro\" in Thai is \"I don\'t want cilantro\"';

  @override
  String get loadTip_maiAo_thai =>
      'ไม่เอาผักชี mâi ao phàk-chii no cilantro, please\nไม่ใส่ผักชี mâi sài phàk-chii don\'t put cilantro in';

  @override
  String get loadTip_maiAo_point =>
      'ไม่เอา mâi ao means \"I don\'t want it,\" and also works for \"that\'s enough\" or \"stop it.\"';

  @override
  String get loadTip_khaoTone_head =>
      'เขา (he/she) is said with a different tone from the dictionary';

  @override
  String get loadTip_khaoTone_thai =>
      'Dictionary: เขา khǎw (rising)\nSpeech: kháw (high)';

  @override
  String get loadTip_khaoTone_point =>
      'In conversation it\'s usually said with a high tone, and on social media people sometimes spell it เค้า to match.';

  @override
  String get loadTip_leiSo_head =>
      '\"It\'s raining, so I\'m not going\" in Thai is \"I so not go\"';

  @override
  String get loadTip_leiSo_thai =>
      'ฝนตก ผมเลยไม่ไป\nfǒn tòk phǒm ləəi mâi pai\nrain fall I so not go\n＝It\'s raining, so I\'m not going';

  @override
  String get loadTip_leiSo_point =>
      'เลย ləəi meaning \"so\" goes after the subject, before the verb.';

  @override
  String get loadTip_kooLei_head =>
      'In conversation, \"so\" is often ก็เลย kɔ̂ɔ ləəi';

  @override
  String get loadTip_kooLei_thai =>
      'ฝนตก ก็เลยไม่ไป\nfǒn tòk kɔ̂ɔ ləəi mâi pai\n＝It\'s raining, so (I\'m) not going';

  @override
  String get loadTip_kooLei_point =>
      'ก็เลย kɔ̂ɔ ləəi is a common, conversational \"so.\" It works with or without a subject.';

  @override
  String get loadTip_phro_head =>
      'To give the reason after, use เพราะ phrɔ́ (because)';

  @override
  String get loadTip_phro_thai =>
      'ไม่ไปเพราะฝนตก\nmâi pai phrɔ́ fǒn tòk\n＝Not going, because it\'s raining';

  @override
  String get loadTip_phro_point =>
      'Say the result first, then the reason after เพราะ phrɔ́.';

  @override
  String get loadTip_daiLeei_head =>
      '\"Sure!\" when someone asks a favor: ได้เลย dâai ləəi';

  @override
  String get loadTip_daiLeei_thai =>
      'ได้ไหม dâai mǎi＝Is it OK?\nได้เลย dâai ləəi＝Sure! Go ahead!';

  @override
  String get loadTip_daiLeei_point =>
      'ได้ dâai alone means \"OK.\" Adding เลย ləəi makes it a warm \"of course, no problem.\"';

  @override
  String get loadTip_leiInvite_head => '\"Go ahead\" is verb＋เลย ləəi';

  @override
  String get loadTip_leiInvite_thai =>
      'กินเลย kin ləəi＝Go ahead and eat\nนั่งเลย nâng ləəi＝Please, have a seat\nเอาเลย ao ləəi＝Let\'s go with that!';

  @override
  String get loadTip_leiInvite_point =>
      'It adds \"don\'t wait, don\'t hold back.\"';

  @override
  String get loadTip_leiPass_head => '\"We passed it!\" in a taxi is เลย ləəi';

  @override
  String get loadTip_leiPass_thai =>
      'เลยแล้ว ləəi lɛ́ɛw＝We already passed it\nเลยไปอีกนิด ləəi pai ìik nít＝A little further, please';

  @override
  String get loadTip_leiPass_point =>
      'As a verb, เลย ləəi means \"to go past.\" It\'s the same word as เลย meaning \"so.\"';

  @override
  String get loadTip_leiTaamLeei_head =>
      'A Thai way to say \"Oh well, let\'s go with it\"';

  @override
  String get loadTip_leiTaamLeei_thai =>
      'เลยตามเลย\nləəi taam ləəi\npast follow past\n＝Let it be, go with the flow';

  @override
  String get loadTip_leiTaamLeei_point =>
      'Said when plans slip and you decide to roll with it. It\'s close in spirit to ไม่เป็นไร mâi pen rai.';

  @override
  String get loadTip_meToo_head =>
      '\"I\'m going too\": ก็ after the subject, or ด้วย at the end';

  @override
  String get loadTip_meToo_thai =>
      'ผมก็ไป phǒm kɔ̂ɔ pai＝I\'m going too\nผมไปด้วย phǒm pai dûai＝I\'m going (with you) too';

  @override
  String get loadTip_meToo_point =>
      'ก็ kɔ̂ɔ goes after the subject and means \"me as well\"; ด้วย dûai goes at the end and means \"me along with you.\"';

  @override
  String get loadTip_korDai_head =>
      'Add ก็ and \"OK\" turns into \"I guess so\"';

  @override
  String get loadTip_korDai_thai =>
      'ได้เลย dâai ləəi＝Of course!\nก็ได้ kɔ̂ɔ dâai＝Well, OK';

  @override
  String get loadTip_korDai_point =>
      'ก็ได้ kɔ̂ɔ dâai is a reluctant \"fine.\" To agree happily, say ได้เลย dâai ləəi.';

  @override
  String get loadTip_duayKan_head => '\"Together\" is ด้วยกัน dûai kan';

  @override
  String get loadTip_duayKan_thai =>
      'ไปด้วยกัน pai dûai kan＝Let\'s go together\nกินด้วยกัน kin dûai kan＝Let\'s eat together';

  @override
  String get loadTip_duayKan_point =>
      'Add ด้วยกัน dûai kan after a verb to say \"together.\"';

  @override
  String get loadTip_duayWith_head => '\"With (a tool)\" is ด้วย dûai';

  @override
  String get loadTip_duayWith_thai =>
      'กินด้วยมือ kin dûai mʉʉ＝eat with your hands\nเขียนด้วยปากกา khǐan dûai pàak-kaa＝write with a pen';

  @override
  String get loadTip_duayWith_point =>
      'Before a noun, ด้วย dûai shows the tool or means.';

  @override
  String get loadTip_duayPlease_head => '\"Help!\" is ช่วยด้วย chûai dûai';

  @override
  String get loadTip_duayPlease_thai =>
      'ช่วยด้วย chûai dûai＝Help!\nเก็บเงินด้วย kèp ngən dûai＝Check, please';

  @override
  String get loadTip_duayPlease_point =>
      'ด้วย dûai at the end of a request adds a sense of \"please.\"';

  @override
  String get loadTip_thaaKor_head => '\"If ..., then ...\" is ถ้า ... ก็ ...';

  @override
  String get loadTip_thaaKor_thai =>
      'ถ้าฝนตก ก็ไม่ไป\nthâa fǒn tòk kɔ̂ɔ mâi pai\nif rain fall then not go\n＝If it rains, I won\'t go';

  @override
  String get loadTip_thaaKor_point =>
      'You can drop ก็ kɔ̂ɔ and still be understood.';

  @override
  String get loadTip_korExcuse_head => '\"But I...!\" excuses start with ก็';

  @override
  String get loadTip_korExcuse_thai =>
      'ก็ไม่รู้นี่\nkɔ̂ɔ mâi rúu nîi\n＝Well, I didn\'t know!';

  @override
  String get loadTip_korExcuse_point =>
      'A light comeback you\'ll hear often in conversation.';

  @override
  String get loadTip_hai_head => '\"Give\" is ให้ hâi';

  @override
  String get loadTip_hai_thai =>
      'ให้ของขวัญ hâi khɔ̌ɔng-khwǎn＝give a present\nให้ดอกไม้ hâi dɔ̀ɔk-máai＝give flowers';

  @override
  String get loadTip_hai_point =>
      'Before a thing, ให้ hâi means \"give.\" This is its most basic use.';

  @override
  String get loadTip_haiLet_head =>
      '\"Let\" or \"have someone do\" is ให้ hâi＋person＋verb';

  @override
  String get loadTip_haiLet_thai =>
      'ให้เขาไป hâi khǎw pai＝let him go\nให้ลูกกินผัก hâi lûuk kin phàk＝have the kids eat vegetables';

  @override
  String get loadTip_haiLet_point =>
      'Put ให้ hâi before a person＋verb to mean \"let\" or \"have someone do.\"';

  @override
  String get loadTip_haiFor_head =>
      '\"Do something for someone\" is verb＋ให้ hâi';

  @override
  String get loadTip_haiFor_thai =>
      'ซื้อให้แม่ sʉ́ʉ hâi mɛ̂ɛ＝buy it for Mom\nถ่ายรูปให้เพื่อน thàai rûup hâi phʉ̂an＝take a photo for a friend';

  @override
  String get loadTip_haiFor_point =>
      'After a verb, ให้ hâi means \"for someone.\" The person comes after ให้ hâi.';

  @override
  String get loadTip_laewKan_head =>
      '\"OK, let\'s go with...\" is แล้วกัน lɛ́ɛw kan at the end';

  @override
  String get loadTip_laewKan_thai =>
      'เอาอันนี้แล้วกัน ao an-níi lɛ́ɛw kan＝OK, I\'ll take this one\nไปแล้วกัน pai lɛ́ɛw kan＝(after thinking it over) I\'ll go';

  @override
  String get loadTip_laewKan_point =>
      'Use it when you settle on something after hesitating or talking it over.';

  @override
  String get loadTip_penAs_head => '\"As a ...\" is เป็น pen';

  @override
  String get loadTip_penAs_thai =>
      'ทำงานเป็นครู tham-ngaan pen khruu＝work as a teacher';

  @override
  String get loadTip_penAs_point => 'Before a noun, เป็น pen means \"as.\"';

  @override
  String get loadTip_penInto_head =>
      'The \"into\" in \"change money into baht\" is เป็น pen';

  @override
  String get loadTip_penInto_thai =>
      'แลกเงินเป็นบาท lɛ̂ɛk ngən pen bàat＝exchange money into baht';

  @override
  String get loadTip_penInto_point =>
      'Use it when something turns into something else.';

  @override
  String get loadTip_paiToo_head => '\"Too expensive\" is แพงไป phɛɛng pai';

  @override
  String get loadTip_paiToo_thai =>
      'แพงไป phɛɛng pai＝too expensive\nเผ็ดไป phèt pai＝too spicy\nเล็กไป lék pai＝too small';

  @override
  String get loadTip_paiToo_point =>
      'After an adjective, ไป pai doesn\'t mean \"go\" but \"too\". For more emphasis: แพงเกินไป phɛɛng kəən pai.';

  @override
  String get loadTip_paiGone_head => '\"It\'s gone\" is หายไป hǎai pai';

  @override
  String get loadTip_paiGone_thai =>
      'หายไป hǎai pai＝it\'s gone / it went missing';

  @override
  String get loadTip_paiGone_point =>
      'After a verb, ไป pai adds the sense of something moving away or disappearing.';

  @override
  String get loadTip_khuen_head =>
      '\"Gained weight\" or \"got better\" uses ขึ้น khʉ̂n';

  @override
  String get loadTip_khuen_thai =>
      'อ้วนขึ้น ûan khʉ̂n＝gained weight\nดีขึ้น dii khʉ̂n＝got better\nแพงขึ้น phɛɛng khʉ̂n＝got more expensive';

  @override
  String get loadTip_khuen_point =>
      'After an adjective, ขึ้น khʉ̂n (go up) means it has increased compared to before.';

  @override
  String get loadTip_long_head =>
      '\"Lost weight\" or \"got cheaper\" uses ลง long';

  @override
  String get loadTip_long_thai =>
      'ผอมลง phɔ̌ɔm long＝lost weight\nถูกลง thùuk long＝got cheaper\nน้อยลง nɔ́ɔi long＝became less';

  @override
  String get loadTip_long_point =>
      'After an adjective, ลง long (go down) means it has decreased compared to before. The opposite of ขึ้น khʉ̂n.';

  @override
  String get loadTip_waiKeep_head =>
      '\"Do it in advance\" or \"leave it\" is ไว้ wái';

  @override
  String get loadTip_waiKeep_thai =>
      'จองไว้ jɔɔng wái＝book in advance\nจำไว้ jam wái＝keep it in mind\nเปิดไว้ pə̀ət wái＝leave it open';

  @override
  String get loadTip_waiKeep_point =>
      'After a verb, ไว้ wái (put) means doing something for later, or leaving it as it is.';

  @override
  String get loadTip_taeOnly_head =>
      '\"Nothing but ...\" is แต่ tɛ̀ɛ (the same word as \"but\")';

  @override
  String get loadTip_taeOnly_thai =>
      'กินแต่ขนม kin tɛ̀ɛ khanǒm＝eat nothing but snacks\nเล่นแต่มือถือ lên tɛ̀ɛ mʉʉ-thʉ̌ʉ＝be on the phone all the time';

  @override
  String get loadTip_taeOnly_point =>
      'After a verb, แต่ tɛ̀ɛ means \"only / all the time\", not \"but\". Depending on context, it can sound a little exasperated.';

  @override
  String get loadTip_tang_head => '\"As much as ...!\" is ตั้ง tâng';

  @override
  String get loadTip_tang_thai =>
      'รอตั้งสามชั่วโมง rɔɔ tâng sǎam chûa-moong＝waited a whole three hours\nตั้งพันบาท tâng phan bàat＝a whole 1,000 baht!';

  @override
  String get loadTip_tang_point =>
      'Before a number, ตั้ง tâng shows surprise that it\'s a lot.';

  @override
  String get loadTip_eengOnly_head => '\"Only ...\" is เอง eeng after a number';

  @override
  String get loadTip_eengOnly_thai =>
      'ร้อยบาทเอง rɔ́ɔi bàat eeng＝only 100 baht\nห้านาทีเอง hâa naa-thii eeng＝only five minutes';

  @override
  String get loadTip_eengOnly_point =>
      'The opposite of ตั้ง tâng (as much as): it means \"just a little.\"';

  @override
  String get loadTip_khae_head =>
      '\"Just\" is แค่ khɛ̂ɛ before a number or amount';

  @override
  String get loadTip_khae_thai =>
      'แค่ห้านาที khɛ̂ɛ hâa naa-thii＝just five minutes\nแค่นิดเดียว khɛ̂ɛ nít diao＝just a little';

  @override
  String get loadTip_khae_point =>
      'แค่ khɛ̂ɛ goes before the number, unlike เอง eeng, which comes after.';

  @override
  String get loadTip_eengSelf_head => '\"By myself\" is เอง eeng after a verb';

  @override
  String get loadTip_eengSelf_thai =>
      'ทำเอง tham eeng＝make it myself\nไปเองได้ pai eeng dâai＝I can go by myself';

  @override
  String get loadTip_eengSelf_point =>
      'After a verb, เอง eeng means \"on my own, without help\". Different from เอง eeng after a number (only).';

  @override
  String get loadTip_thong_head =>
      'Try to say \"my stomach...\" and you might say \"I\'m pregnant\"';

  @override
  String get loadTip_thong_thai =>
      'ท้อง thɔ́ɔng＝stomach, pregnant\nปวดท้อง pùat thɔ́ɔng＝to have a stomachache';

  @override
  String get loadTip_thong_point =>
      'On its own, ท้อง thɔ́ɔng can also mean \"pregnant.\" If it hurts, put ปวด pùat (to ache) in front.';

  @override
  String get loadTip_phaeKung_head =>
      'In Thai, a shrimp allergy is \"losing to shrimp\"';

  @override
  String get loadTip_phaeKung_thai =>
      'แพ้กุ้ง phɛ́ɛ kûng＝allergic to shrimp\nแพ้ถั่ว phɛ́ɛ thùa＝allergic to beans or nuts';

  @override
  String get loadTip_phaeKung_point =>
      'แพ้ phɛ́ɛ means \"to lose.\" Put a food after it and it means \"allergic to ~.\"';

  @override
  String get loadTip_laaKon_head =>
      'The textbook \"goodbye\" sounds a bit heavy with friends';

  @override
  String get loadTip_laaKon_thai =>
      'ลาก่อน laa kɔ̀ɔn＝goodbye, farewell\nไปก่อนนะ pai kɔ̀ɔn ná＝I\'m heading off';

  @override
  String get loadTip_laaKon_point =>
      'ลาก่อน laa kɔ̀ɔn is for partings where you may not meet again. Day to day, ไปก่อนนะ pai kɔ̀ɔn ná is all you need.';

  @override
  String get loadTip_mao_head =>
      'Carsick or hungover, Thai uses เมา mao (drunk) for both';

  @override
  String get loadTip_mao_thai =>
      'เมารถ mao rót＝carsick\nเมาค้าง mao kháang＝hungover';

  @override
  String get loadTip_mao_point =>
      'On its own, เมา mao means \"drunk.\" For seasick, say เมาเรือ mao rʉa: just put the vehicle after it.';

  @override
  String get loadTip_thongSia_head =>
      'Upset stomach on your trip? Say this at the pharmacy';

  @override
  String get loadTip_thongSia_thai =>
      'ท้องเสีย thɔ́ɔng sǐa I have diarrhea\nมียาไหม mii yaa mǎi Do you have medicine?';

  @override
  String get loadTip_thongSia_point =>
      'เสีย sǐa means \"broken,\" so it\'s literally \"my stomach is broken.\"';

  @override
  String get loadTip_kinYaa_head => 'In Thai, you \"eat\" medicine';

  @override
  String get loadTip_kinYaa_thai =>
      'กินยา kin yaa＝take medicine\nกินน้ำ kin náam＝drink water';

  @override
  String get loadTip_kinYaa_point =>
      'กิน kin means \"eat,\" but in conversation it works for medicine and water too. There is also ดื่ม dʉ̀ʉm (drink), but it isn\'t normally used for medicine.';

  @override
  String get loadTip_duuMoo_head =>
      'Try to say \"see a doctor\" and you might say \"see a fortune teller\"';

  @override
  String get loadTip_duuMoo_thai =>
      'ดูหมอ duu mɔ̌ɔ＝have your fortune told\nหาหมอ hǎa mɔ̌ɔ＝go to the doctor';

  @override
  String get loadTip_duuMoo_point =>
      'ดู duu means \"look\" and หมอ mɔ̌ɔ means \"doctor,\" but together they mean fortune-telling. For a real doctor, use หา hǎa (look for, visit).';

  @override
  String get loadTip_khaaiNaa_head =>
      'In Thai, \"selling your face\" means embarrassing yourself';

  @override
  String get loadTip_khaaiNaa_thai =>
      'ขายหน้า khǎai nâa＝lose face\nขายหน้ามาก khǎai nâa mâak＝so embarrassing';

  @override
  String get loadTip_khaaiNaa_point =>
      'ขาย khǎai means \"sell\" and หน้า nâa means \"face.\" It\'s close to \"losing face\" in English.';

  @override
  String get loadTip_rotFai_head => 'In Thai, a train is a \"fire car\"';

  @override
  String get loadTip_rotFai_thai =>
      'รถไฟ rót fai＝train (car + fire)\nไฟฟ้า fai fáa＝electricity (fire + sky)';

  @override
  String get loadTip_rotFai_point =>
      'ไฟ fai means \"fire.\" A train is a \"fire car,\" and electricity is \"sky fire.\" Chinese also calls a train a \"fire car\" (火車).';

  @override
  String get loadTip_chaang_head => 'Call a repairman, get an elephant';

  @override
  String get loadTip_chaang_thai =>
      'ช่าง châang＝repairman, craftsman\nช้าง cháang＝elephant';

  @override
  String get loadTip_chaang_point =>
      'Only the tone differs. ช่าง châang falls, and ช้าง cháang is high.';

  @override
  String get loadTip_dayPlanets_head => 'Thai weekdays are named after planets';

  @override
  String get loadTip_dayPlanets_thai =>
      'วันจันทร์ wan jan＝Monday (moon)\nวันพุธ wan phút＝Wednesday (Mercury)\nวันอาทิตย์ wan aa-thít＝Sunday (sun)';

  @override
  String get loadTip_dayPlanets_point =>
      'Just like Monday and Sunday in English, every Thai weekday is named after a heavenly body. วัน wan means \"day.\"';

  @override
  String get loadTip_wanPhutHaircut_head =>
      'Why some Thai barbershops close on Wednesdays';

  @override
  String get loadTip_wanPhutHaircut_thai =>
      'วันพุธ wan phút＝Wednesday\nตัดผม tàt phǒm＝get a haircut';

  @override
  String get loadTip_wanPhutHaircut_point =>
      'Cutting your hair on a Wednesday is considered bad luck, so some barbers still take that day off. One story says it was the day royals had their hair cut.';

  @override
  String get loadTip_noItadakimasu_head => 'Thai has no \"itadakimasu\"';

  @override
  String get loadTip_noItadakimasu_thai =>
      'กินข้าวกัน kin khâaw kan＝Let\'s eat\nอร่อยไหม à-rɔ̀i mǎi＝Is it good?';

  @override
  String get loadTip_noItadakimasu_point =>
      'There\'s no set phrase to say before a meal, like Japanese \"itadakimasu.\" People just say \"let\'s eat,\" or ask \"is it good?\" while eating.';

  @override
  String get loadTip_sawatdiiAllDay_head =>
      'One Thai greeting covers morning, noon, and night';

  @override
  String get loadTip_sawatdiiAllDay_thai =>
      'สวัสดี sà-wàt-dii＝good morning / hello / good evening / goodbye';

  @override
  String get loadTip_sawatdiiAllDay_point =>
      'สวัสดีตอนเช้า sà-wàt-dii tɔɔn cháao (good morning) exists, but you\'ll rarely hear it in everyday conversation.';

  @override
  String get loadTip_askAge_head =>
      'Thais ask your age to know what to call you';

  @override
  String get loadTip_askAge_thai =>
      'อายุเท่าไร aa-yú thâo-rai＝How old are you?\nพี่ phîi＝someone older\nน้อง nɔ́ɔng＝someone younger';

  @override
  String get loadTip_askAge_point =>
      'It\'s not a rude question. Whether to call someone พี่ phîi or น้อง nɔ́ɔng depends on who\'s older.';

  @override
  String get loadTip_noKhun_head => 'Thais rarely say \"you\" in conversation';

  @override
  String get loadTip_noKhun_thai =>
      'พี่ phîi＝\"you\" (to someone older)\nน้อง nɔ́ɔng＝\"you\" (to someone younger)';

  @override
  String get loadTip_noKhun_point =>
      'People use names, nicknames, or พี่ phîi and น้อง nɔ́ɔng instead. When it\'s clear who you mean, the word for \"you\" is often dropped altogether.';

  @override
  String get loadTip_selfNickname_head =>
      'Thai adults call themselves by name, too';

  @override
  String get loadTip_selfNickname_thai =>
      'นิดหิวแล้ว nít hǐu lɛ́ɛw＝\"Nit\'s hungry\" (= I\'m hungry)';

  @override
  String get loadTip_selfNickname_point =>
      'Women especially often use their own nickname instead of ฉัน chǎn (I). It may sound childish in English, but it\'s normal for Thai adults.';

  @override
  String get loadTip_jaiYen_head => 'In Thai, a \"cold heart\" is a compliment';

  @override
  String get loadTip_jaiYen_thai =>
      'ใจเย็น jai yen＝calm (heart + cold)\nใจร้อน jai rɔ́ɔn＝short-tempered (heart + hot)';

  @override
  String get loadTip_jaiYen_point =>
      'Unlike \"cold-hearted\" in English, ใจเย็น jai yen praises someone calm and patient.';

  @override
  String get loadTip_tit_head =>
      'Traffic jams and binge-watching are both \"stuck\" in Thai';

  @override
  String get loadTip_tit_thai =>
      'รถติด rót tìt＝there\'s a traffic jam\nติดซีรีส์ tìt sii-rîi＝hooked on a series';

  @override
  String get loadTip_tit_point =>
      'ติด tìt means \"to stick.\" Cars that can\'t move and a show you can\'t leave use the same word.';

  @override
  String get loadTip_paakWaan_head =>
      'In Thai, a \"sweet mouth\" is a smooth talker';

  @override
  String get loadTip_paakWaan_thai =>
      'ปากหวาน pàak wǎan＝sweet-talking\nปากหวานจัง pàak wǎan jang＝you\'re such a sweet talker';

  @override
  String get loadTip_paakWaan_point =>
      'ปาก pàak means \"mouth\" and หวาน wǎan means \"sweet.\" It means charming people with nice words, often with a hint of \"do you really mean it?\" You can also say it playfully when someone showers you with compliments.';

  @override
  String get loadTip_len_head =>
      'Add \"play\" after a Thai verb and it means \"just for fun\"';

  @override
  String get loadTip_len_thai =>
      'พูดเล่น phûut lên＝say as a joke\nกินเล่น kin lên＝snack on';

  @override
  String get loadTip_len_point =>
      'เล่น lên means \"play.\" After a verb, it means doing it casually, not seriously.';

  @override
  String get loadTip_kiiThaan_head =>
      'What Thai restaurants ask before you sit down';

  @override
  String get loadTip_kiiThaan_thai =>
      'กี่ท่าน kìi thâan How many people?\nสองคน sɔ̌ɔng khon Two';

  @override
  String get loadTip_kiiThaan_point =>
      'ท่าน thâan is a polite way to count guests. For your own group, answer with คน khon (people).';

  @override
  String get loadTip_thaanNii_head =>
      '\"Eat here or go home?\" is a normal question at Thai eateries';

  @override
  String get loadTip_thaanNii_thai =>
      'ทานนี่หรือกลับบ้าน thaan nîi rʉ̌ʉ klàp bâan For here or to go?\nทานนี่ thaan nîi For here';

  @override
  String get loadTip_thaanNii_point =>
      'กลับบ้าน klàp bâan literally means \"go home.\" When ordering food, it means \"to go.\"';

  @override
  String get loadTip_rapNaam_head =>
      'Asked \"what water would you like?\" They mean any drink';

  @override
  String get loadTip_rapNaam_thai =>
      'รับน้ำอะไรดี ráp náam à-rai dii What would you like to drink?\nน้ำเปล่า náam plàao Plain water';

  @override
  String get loadTip_rapNaam_point =>
      'น้ำ náam means \"water,\" but it also covers drinks in general. Feel free to order tea or juice.';

  @override
  String get loadTip_kinPhet_head =>
      'Thais will often ask you, \"Can you eat spicy food?\"';

  @override
  String get loadTip_kinPhet_thai =>
      'กินเผ็ดได้ไหม kin phèt dâai mǎi Can you eat spicy food?\nได้นิดหน่อย dâai nít nɔ̀i A little';

  @override
  String get loadTip_kinPhet_point =>
      'If you can\'t, say ไม่ได้ mâi dâai (I can\'t). Even \"a little\" spicy in Thailand can be hot for visitors.';

  @override
  String get loadTip_waanPercent_head =>
      'At Thai drink shops you may hear, \"How many percent sweet?\"';

  @override
  String get loadTip_waanPercent_thai =>
      'หวานกี่เปอร์เซ็นต์ wǎan kìi pəə-sen How sweet would you like it?\nห้าสิบ hâa sìp 50 (percent)';

  @override
  String get loadTip_waanPercent_point =>
      'Some shops let you choose the sweetness by percentage. Just answer with the number.';

  @override
  String get loadTip_phrikMet_head =>
      'At som tam stalls you may hear, \"How many chilies?\"';

  @override
  String get loadTip_phrikMet_thai =>
      'ใส่พริกกี่เม็ด sài phrík kìi mét How many chilies would you like?\nเม็ดเดียว mét diao Just one\nไม่ใส่พริก mâi sài phrík No chilies';

  @override
  String get loadTip_phrikMet_point =>
      'Some shops let you choose the heat by the number of chilies. เม็ด mét is the counter for small round things.';

  @override
  String get loadTip_allMember_head =>
      'The mystery question at 7-Eleven registers in Thailand';

  @override
  String get loadTip_allMember_thai =>
      'มีออลเมมเบอร์ไหม mii ɔɔn mem-bə̂ə mǎi Do you have ALL Member?\nไม่มี mâi mii No, I don\'t';

  @override
  String get loadTip_allMember_point =>
      'ออลเมมเบอร์ ɔɔn mem-bə̂ə is the store\'s points membership. If you\'re just visiting, ไม่มี mâi mii is all you need.';

  @override
  String get loadTip_cashScan_head => 'When a Thai cashier asks, \"Scan?\"';

  @override
  String get loadTip_cashScan_thai =>
      'เงินสดหรือสแกน ngən sòt rʉ̌ʉ sà-kɛɛn Cash or scan?\nเงินสด ngən sòt Cash';

  @override
  String get loadTip_cashScan_point =>
      'สแกน sà-kɛɛn means paying by scanning a QR code with your phone.';

  @override
  String get loadTip_jepMai_head =>
      'What you\'ll be asked during a Thai massage';

  @override
  String get loadTip_jepMai_thai =>
      'เจ็บไหม jèp mǎi Does it hurt?\nเบาๆ หน่อย bao bao nɔ̀i A little softer, please';

  @override
  String get loadTip_jepMai_point =>
      'If you\'re fine, say ไม่เจ็บ mâi jèp (it doesn\'t hurt). If it\'s just right, say พอดี phɔɔ dii.';

  @override
  String get loadTip_tomYam_head => 'Tom yum goong means \"boil, mix, shrimp\"';

  @override
  String get loadTip_tomYam_thai =>
      'ต้มยำกุ้ง tôm yam kûng\nต้ม tôm boil + ยำ yam mix + กุ้ง kûng shrimp';

  @override
  String get loadTip_tomYam_point =>
      'The name is the cooking method plus the main ingredient. Swap กุ้ง kûng for ไก่ kài (chicken) and you get chicken tom yum.';

  @override
  String get loadTip_kaphrao_head =>
      'Kaphrao is the name of a leaf, not a dish';

  @override
  String get loadTip_kaphrao_thai =>
      'กะเพรา kà-phrao＝holy basil\nผัดกะเพรา phàt kà-phrao＝holy basil stir-fry';

  @override
  String get loadTip_kaphrao_point =>
      'ผัด phàt means \"stir-fry.\" In conversation, กะเพรา kà-phrao alone can also mean the dish.';

  @override
  String get loadTip_khiaoWaan_head =>
      'Thai green curry literally means \"green sweet\" curry';

  @override
  String get loadTip_khiaoWaan_thai =>
      'แกงเขียวหวาน kɛɛng khǐao wǎan\nเขียว khǐao green + หวาน wǎan sweet';

  @override
  String get loadTip_khiaoWaan_point =>
      '\"Sweet\" describes the soft shade of green, not the taste. Expect it to be spicy.';

  @override
  String get loadTip_khaawManKai_head =>
      'Khao man gai means \"rice, fat, chicken\"';

  @override
  String get loadTip_khaawManKai_thai =>
      'ข้าวมันไก่ khâaw man kài\nข้าว khâaw rice + มัน man fat + ไก่ kài chicken';

  @override
  String get loadTip_khaawManKai_point =>
      'ข้าวมัน khâaw man is rice cooked with rich, savory fat. The rice comes first in the name, not the chicken.';

  @override
  String get loadTip_somTam_head =>
      'There\'s no \"papaya\" in the name som tam';

  @override
  String get loadTip_somTam_thai =>
      'ส้มตำ sôm tam\nส้ม sôm sour + ตำ tam pound';

  @override
  String get loadTip_somTam_point =>
      'It\'s named for being sour and pounded in a mortar. Papaya is มะละกอ má-lá-kɔɔ.';

  @override
  String get loadTip_siiSoo_head =>
      'Thai for \"talking to a brick wall\": playing the fiddle to a buffalo';

  @override
  String get loadTip_siiSoo_thai => 'สีซอให้ควายฟัง\nsǐi sɔɔ hâi khwaai fang';

  @override
  String get loadTip_siiSoo_point =>
      'ซอ sɔɔ is a Thai fiddle and ควาย khwaai is a water buffalo. It means your advice is wasted. It looks down on the listener, so don\'t say it to anyone\'s face.';

  @override
  String get loadTip_khiiChaang_head =>
      'In Thai, what does \"ride an elephant to catch a grasshopper\" mean?';

  @override
  String get loadTip_khiiChaang_thai =>
      'ขี่ช้างจับตั๊กแตน\nkhìi cháang jàp ták-kà-tɛɛn';

  @override
  String get loadTip_khiiChaang_point =>
      'It means going to great effort for a tiny result. ช้าง cháang is elephant and ตั๊กแตน ták-kà-tɛɛn is grasshopper.';

  @override
  String get loadTip_naamKhuen_head =>
      'Thai for \"strike while the iron is hot\": scoop when the water rises';

  @override
  String get loadTip_naamKhuen_thai =>
      'น้ำขึ้นให้รีบตัก\nnáam khʉ̂n hâi rîip tàk';

  @override
  String get loadTip_naamKhuen_point =>
      'น้ำขึ้น náam khʉ̂n means the water rises and ตัก tàk means to scoop. When a good chance comes, act quickly.';

  @override
  String get loadTip_kopKalaa_head =>
      'Thailand\'s \"frog in a well\" lives in a coconut shell';

  @override
  String get loadTip_kopKalaa_thai => 'กบในกะลา\nkòp nai kà-laa';

  @override
  String get loadTip_kopKalaa_point =>
      'กบ kòp is frog and กะลา kà-laa is coconut shell. It\'s someone who has seen little of the world but thinks they know a lot.';

  @override
  String get loadTip_plaaSoongMue_head =>
      'In Thai, what does \"catching fish with two hands\" mean?';

  @override
  String get loadTip_plaaSoongMue_thai => 'จับปลาสองมือ\njàp plaa sɔ̌ɔng mʉʉ';

  @override
  String get loadTip_plaaSoongMue_point =>
      'It means going after two things at once, one fish in each hand.';

  @override
  String get loadTip_toneShift_head =>
      'How tone marks change the tone of mid-class consonants';

  @override
  String get loadTip_toneShift_thai =>
      'no mark กิน kin eat → mid\n่ ไก่ kài chicken → low\n้ ต้ม tôm boil → falling\n๊ โต๊ะ tó table → high\n๋ จ๋า jǎa \"yes?\" → rising';

  @override
  String get loadTip_toneShift_point =>
      'Only mid-class consonants use all four tone marks.';

  @override
  String get loadTip_toneShiftHigh_head =>
      'How tone marks change the tone of high-class consonants';

  @override
  String get loadTip_toneShiftHigh_thai =>
      'no mark ขา khǎa leg → rising\n่ ไข่ khài egg → low\n้ ข้าว khâaw rice → falling\nending in -p, -t, -k สุข sùk happy → low';

  @override
  String get loadTip_toneShiftHigh_point =>
      'High-class consonants almost never take ๊ or ๋.';

  @override
  String get loadTip_toneShiftLow_head =>
      'How tone marks change the tone of low-class consonants';

  @override
  String get loadTip_toneShiftLow_thai =>
      'no mark มา maa come → mid\n่ พ่อ phɔ̂ɔ father → falling\n้ ม้า máa horse → high\nshort vowel + -p, -t, -k รัก rák love → high\nlong vowel + -p, -t, -k มาก mâak very → falling';

  @override
  String get loadTip_toneShiftLow_point =>
      'The same ่ makes a mid-class letter low, but a low-class letter falling.';

  @override
  String get tipToneMark => 'Mark';

  @override
  String get tipToneExample => 'Example';

  @override
  String get tipToneResult => 'Tone';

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
      'Choose the meaning of each Thai word to measure your vocabulary. It can take as few as 6 questions, and you can stop anytime.';

  @override
  String get vocabTestIntroNote =>
      'Your result sets the difficulty of the example sentences and quizzes.';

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
  String get vocabTestPremiumOnly =>
      'The vocabulary test is for Premium members';

  @override
  String get vocabTestLimitReached =>
      'You\'ve used up your vocabulary tests for now. Please try again in a few days.';

  @override
  String get vocabTestSessionExpired =>
      'Couldn\'t find your test in progress. Please start again.';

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
  String get quickGuideTitle => 'How learning works in this app';

  @override
  String get quickGuideLead =>
      'Repeat sentences and quizzes to build up words you can use.';

  @override
  String get quickGuideCycleRead => 'Read a sentence';

  @override
  String get quickGuideCycleReadHint => 'With audio and a translation';

  @override
  String get quickGuideCycleCheckHint =>
      '**Pick the word\'s English meaning**. Just one question';

  @override
  String get quickGuideCycleSummaryHint =>
      '**Pick the missing Thai word**. Updates your score';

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
  String get guidePlanRowSentences => 'Sentences / day';

  @override
  String get guidePlanRowTopic => 'Themes';

  @override
  String get guidePlanRowVocab => 'Vocab score';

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
  String get guidePlanRowPronunciation => 'Speaking / day';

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
      'Tap “Take the check quiz” at the bottom of the screen to start.';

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
  String get thaiScriptVowelChangeTitle =>
      'Vowels that change shape before a final consonant';

  @override
  String get thaiScriptVowelChangeBody =>
      'When a consonant follows (a final consonant), some vowel marks take another shape or disappear.';

  @override
  String get thaiScriptVowelChangeNotes =>
      'ะ becomes ั above|The vowel mark disappears|ะ drops and ็ goes above|ะ drops and ็ goes above|ั disappears|The trailing อ becomes ิ above|Before final ย, อ disappears|The trailing อ disappears|Before final ร, อ disappears|Becomes ็ with อ (mostly loanwords)|รร reads an with no consonant after it, a with one';

  @override
  String get thaiScriptHiddenVowelTitle => 'Unwritten vowels and exceptions';

  @override
  String get thaiScriptHiddenVowelBody =>
      'Some words add a short a even though no vowel mark is written. Some words are not read as written.';

  @override
  String get thaiScriptHiddenVowelNotes =>
      'Add a short a after ส|Add a short a after ข|Has ็ but is read long as an exception';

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
      'It\'s enough to recognize these when you hear them. You don\'t need to imitate them.';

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
  String get streakRescuePending =>
      'Answer 1 question by noon today to keep your streak';

  @override
  String get streakRescueNoticeTitle => 'You can still save your streak!';

  @override
  String streakRescueNoticeBody(int count) {
    return 'Answer 1 question by noon today to keep your $count-day streak';
  }

  @override
  String get streakRescueChannelName => 'Streak reminders';

  @override
  String get streakRescueChannelDescription =>
      'Tells you how long you have to save your streak after a missed day';

  @override
  String get streakToday => 'Today';

  @override
  String get streakWeekdayLetters => 'MTWTFSS';

  @override
  String get detailGuideTitle => 'What you can do here';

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
  String get vocabGuideMeaning => 'Pie charts show word mastery';

  @override
  String get vocabGuideMeaningHint => 'They change with quiz results';

  @override
  String get vocabGuideQuiz => 'Review for the summary quiz';

  @override
  String get vocabGuideQuizHint => 'Words you know least come first';

  @override
  String get vocabGuideRangeHint => '“Likely in the quiz” is approximate';

  @override
  String get vocabQuizLikely => 'Likely in the quiz';

  @override
  String get vocabQuizOthers => 'Others';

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
  String get tipQuizCompareQuestion => 'What distinguishes these two words?';

  @override
  String get tipQuizP1Question =>
      '“Chicken” and “egg”: what distinguishes the two words?';

  @override
  String get tipQuizP1Meanings => 'chicken|egg';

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
  String get tipQuizP3Meanings => 'enter|rice';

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
  String get tipQuizP8Meanings => 'plate|pale';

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
  String get whatsNew1450StreakTitle => 'Easier to keep your streak';

  @override
  String get whatsNew1450StreakBody =>
      'Miss a day? Answer 1 question by noon the next day and your streak continues (once every 7 days).';
}
