// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class L10nKo extends L10n {
  L10nKo([String locale = 'ko']) : super(locale);

  @override
  String get appTitle => '매일 태국어';

  @override
  String get settingsDisplay => '화면';

  @override
  String get settingsFont => '글꼴';

  @override
  String get settingsFontPickerTitle => '글꼴 선택';

  @override
  String get settingsLanguage => '언어';

  @override
  String get settingsLanguagePickerTitle => '언어 선택';

  @override
  String get settingsLanguageSubtitle => '번역과 해설 언어가 변경돼요';

  @override
  String get settingsLanguageNote =>
      '번역과 해설 언어가 변경돼요. 이미 만든 예문의 번역은 생성 당시 언어로 유지돼요.';

  @override
  String get navLearn => '학습';

  @override
  String get navHistory => '복습';

  @override
  String get navSettings => '설정';

  @override
  String get learnOpenDetail => '상세';

  @override
  String get learnSentenceTitle => '예문';

  @override
  String get learnQuizTitle => '확인 퀴즈';

  @override
  String get learnSummaryQuizTitle => '종합 퀴즈';

  @override
  String get learnNextSentence => '다음 예문';

  @override
  String get learnNextSet => '다음 세트';

  @override
  String get feedExplain => '해설';

  @override
  String get feedSave => '저장';

  @override
  String get feedSpeak => '발음';

  @override
  String get feedListen => '듣기';

  @override
  String get feedCheck => '확인';

  @override
  String get feedCheckAgain => '다시';

  @override
  String get feedCheckLabel => '확인 퀴즈 풀기';

  @override
  String get feedCheckAgainLabel => '확인 퀴즈 다시 풀기';

  @override
  String get feedSwipeNext => '위로 밀면 다음 예문';

  @override
  String get feedSwipeSummary => '위로 밀면 종합 퀴즈';

  @override
  String get feedSwipeNextSet => '위로 밀면 다음 세트';

  @override
  String get feedLast => '마지막 예문이에요';

  @override
  String get feedStepExplain => '‘해설’에서 단어 뜻 보기';

  @override
  String get feedStepCheck => '‘확인’에서 딱 한 문제 풀기';

  @override
  String get feedReturnLearning => '학습으로 돌아가기';

  @override
  String get feedReturnQuiz => '종합 퀴즈로 돌아가기';

  @override
  String get feedStart => '시작하기';

  @override
  String get feedAudioLoading => '음성을 불러오는 중';

  @override
  String get learnGoToSummaryQuiz => '종합 퀴즈로';

  @override
  String get learnReviewQuizRange => '먼저 복습하기';

  @override
  String learnDailySetRemaining(int count) {
    return '$count개 더 학습하면 종합 퀴즈';
  }

  @override
  String get learnDailySetLast => '다음은 종합 퀴즈';

  @override
  String learnDailySetProgress(int position, int total) {
    return '$position / $total';
  }

  @override
  String get commonOk => '확인';

  @override
  String get commonRetry => '다시 시도';

  @override
  String get sentencePreparing => '예문을 준비하고 있어요...';

  @override
  String todaysWords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '학습 단어',
    );
    return '$_temp0';
  }

  @override
  String get playPronunciation => '발음 재생';

  @override
  String get sentenceListenModel => '모범 발음 듣기';

  @override
  String get sentencePractice => '발음 연습';

  @override
  String get sentenceUsingWord => '이 단어를 사용한 예문';

  @override
  String get badgePremiumSentence => 'Premium 예문';

  @override
  String get badgeFreeSentence => 'Free 예문';

  @override
  String get sampleSentenceNotice => '샘플 예문(저장되지 않아요)';

  @override
  String get sampleReload => '오늘의 예문 불러오기';

  @override
  String get sampleGreetingTranslation => '안녕하세요(남성 화자)';

  @override
  String get sampleGreetingWord1Meaning => '안녕하세요, 안녕히 가세요';

  @override
  String get sampleGreetingWord1Role => '인사말';

  @override
  String get sampleGreetingWord2Meaning => '~입니다(남성이 쓰는 공손한 종결 표현)';

  @override
  String get sampleGreetingWord2Role => '문말 조사';

  @override
  String get sampleGreetingTopic => '일상적인 인사';

  @override
  String get sampleGreetingStyle => '구어체';

  @override
  String get sampleGreetingEmotion => '공손함, 격식 있음';

  @override
  String get sampleGreetingUsage =>
      '아침, 낮, 저녁 언제든 쓸 수 있는 기본 인사예요. 여성은 「ค่ะ」를 사용해요.';

  @override
  String get quizTodayTitle => '퀴즈';

  @override
  String get quizGenerating => '퀴즈를 만들고 있어요...';

  @override
  String get quizOpenSentenceFirst => '먼저 예문을 열어 보세요';

  @override
  String get quizFromLearningSentence => '학습 중인 예문에서 문제가 출제돼요';

  @override
  String get quizBackToSentence => '예문으로 돌아가기';

  @override
  String get quizCorrect => '정답!';

  @override
  String get quizIncorrect => '오답';

  @override
  String quizCorrectAnswer(String answer) {
    return '정답: $answer';
  }

  @override
  String get quizPrompt => '밑줄에 들어갈 태국어를 선택해 주세요';

  @override
  String get quizMeaningPrompt => '이 단어의 뜻을 선택해 주세요';

  @override
  String get quizSpellingPrompt => '이 발음에 맞는 철자를 선택해 주세요';

  @override
  String get quizWordOrderPrompt => '올바른 순서로 배열해 주세요';

  @override
  String get quizWordOrderCheck => '정답 확인';

  @override
  String quizWordOrderYourAnswer(String order) {
    return '내가 배열한 순서: $order';
  }

  @override
  String get quizWordExplanation => '단어 해설';

  @override
  String quizProgress(int index, int total) {
    return '문제 $index / $total';
  }

  @override
  String get quizSentenceReviewed => '예문 복습 완료';

  @override
  String get quizReviewSentence => '예문 복습';

  @override
  String get quizOpenSentenceDetail => '해설 보기';

  @override
  String get quizHint => '힌트';

  @override
  String get quizHintPronunciation => '힌트 1: 발음 보기';

  @override
  String get quizHintTranslation => '힌트 2: 한국어 번역 보기';

  @override
  String get quizHintShown => '힌트를 이미 확인했어요';

  @override
  String get quizCheckSentence => '예문 확인';

  @override
  String get quizPlaySentence => '예문 재생';

  @override
  String get quizPlayWord => '단어 재생';

  @override
  String get quizWhyCorrect => '정답인 이유';

  @override
  String get quizSpellingBreakdown => '철자 분석';

  @override
  String quizToneRuleFor(String consonantClass) {
    return '$consonantClass 성조 규칙';
  }

  @override
  String get quizPartOnset => '초성 자음';

  @override
  String get quizPartVowel => '모음';

  @override
  String get quizPartCoda => '종성 자음';

  @override
  String get quizPartVowelCoda => '모음+종성 자음';

  @override
  String get quizPartToneLabel => '성조';

  @override
  String get quizPartKaran => '까란';

  @override
  String get quizPartSilent => '묵음';

  @override
  String get quizPartSilentValue => '읽지 않음';

  @override
  String get quizPartNone => '없음';

  @override
  String get quizWhyIncorrect => '오답인 이유';

  @override
  String get quizSeeResults => '결과 보기';

  @override
  String get quizNextQuestion => '다음 문제';

  @override
  String get commonTryAgain => '다시 시도';

  @override
  String get vocabScore => '어휘 점수';

  @override
  String get vocabScoreCalculating => '어휘 점수를 계산하고 있어요...';

  @override
  String get vocabScoreUp => '어휘 점수 상승!';

  @override
  String get vocabScoreCapped => '어휘 점수가 상한에 도달했어요';

  @override
  String get vocabScorePremiumPitch => 'Premium으로 계속 성장 기록하기';

  @override
  String vocabWordsRange(int min, int max) {
    return '$min~$max단어';
  }

  @override
  String vocabWordsOver(int min) {
    return '$min단어~';
  }

  @override
  String get vocabCapSheetTitle => '무료 플랜 상한에 도달!';

  @override
  String get vocabCapSheetBody => '프리미엄이라면 계속 늘릴 수 있어요.';

  @override
  String get vocabCapSheetHere => '현재 위치';

  @override
  String get vocabCapSheetPremium => '프리미엄';

  @override
  String get vocabCapSheetFeatureCap => '100단어를 넘어 어휘 점수가 늘어나요';

  @override
  String get vocabCapSheetFeatureTopic => '예문 테마를 직접 고를 수 있어요';

  @override
  String get vocabCapSheetFeatureUnlimited => '예문 무제한, 발음 채점도 몇 번이든';

  @override
  String get vocabCapSheetCta => '프리미엄으로 계속하기';

  @override
  String get vocabCapSheetLater => '나중에';

  @override
  String vocabCapTestedTitle(int count) {
    return '어휘 테스트에서는 $count단어였어요';
  }

  @override
  String vocabCapTestedBody(int count, int limit) {
    return '무료 플랜의 어휘 점수는 $limit단어가 상한이에요. 프리미엄이라면 $count단어부터 내 수준에 맞는 단어로 계속할 수 있어요.';
  }

  @override
  String get vocabCapTestedNow => '무료 플랜 상한';

  @override
  String get vocabCapTestedResult => '테스트 결과';

  @override
  String vocabCapTestedFeatureGrow(int count) {
    return '어휘 점수가 $count단어부터 늘어나요';
  }

  @override
  String get vocabCapTestedFeatureLevel => '내 수준의 단어로 예문이 만들어져요';

  @override
  String vocabCapTestedCta(int count) {
    return '프리미엄으로 $count단어부터 계속하기';
  }

  @override
  String vocabWords(int count) {
    return '$count단어';
  }

  @override
  String vocabWordsDelta(String delta) {
    return '$delta단어';
  }

  @override
  String get historyTitle => '복습';

  @override
  String get historyFavoritesOnly => '즐겨찾기만 표시';

  @override
  String get historyFilterAll => '전체';

  @override
  String get historyFilterFavorites => '즐겨찾기';

  @override
  String historyDateWithYear(int year, int month, int day) {
    return '$year년 $month월 $day일';
  }

  @override
  String historyDate(int month, int day) {
    return '$month월 $day일';
  }

  @override
  String get historySearchHint => '태국어 또는 한국어로 검색';

  @override
  String get historyEmptyFavorites => '즐겨찾기한 예문이 없어요';

  @override
  String get historyEmptySearch => '검색 결과가 없어요';

  @override
  String get historyEmpty => '아직 예문이 없어요';

  @override
  String get historyEmptyFavoritesHint => '예문의 하트 아이콘을 눌러 즐겨찾기에 추가할 수 있어요';

  @override
  String get historyEmptySearchHint => '다른 검색어로 검색해 보세요';

  @override
  String get historyEmptyHint => '새 예문을 만들어 보세요';

  @override
  String get historyDeleteFailed => '삭제하지 못했어요';

  @override
  String get historyDeleteConfirmTitle => '삭제 확인';

  @override
  String get historyDeleteConfirm => '이 예문을 삭제할까요?';

  @override
  String get historyDeletedOne => '예문을 삭제했어요';

  @override
  String get historySelectToDelete => '선택해서 삭제';

  @override
  String historySelectedCount(int count) {
    return '$count개 선택';
  }

  @override
  String get historySelectAll => '모두 선택';

  @override
  String get historyDeselectAll => '선택 해제';

  @override
  String historyDeleteSelected(int count) {
    return '$count개 삭제';
  }

  @override
  String historyDeleteSelectedConfirm(int count) {
    return '선택한 예문 $count개를 삭제할까요? 이 작업은 취소할 수 없어요.';
  }

  @override
  String historyDeletedCount(int count) {
    return '예문 $count개를 삭제했어요';
  }

  @override
  String historyWordCount(int count) {
    return '$count단어';
  }

  @override
  String get commonError => '오류가 발생했어요';

  @override
  String get commonCancel => '취소';

  @override
  String get commonDelete => '삭제';

  @override
  String get commonUnknown => '알 수 없음';

  @override
  String get detailTitle => '예문 상세';

  @override
  String get detailShare => '공유';

  @override
  String detailWordBreakdown(int count) {
    return '단어 분석 ($count)';
  }

  @override
  String get detailQuizTarget => '→ 퀴즈에 출제';

  @override
  String get detailTapForTone => '눌러서 성조 확인';

  @override
  String get detailUsageSection => '사용법';

  @override
  String get detailWordsSection => '단어';

  @override
  String get detailFavoriteAdd => '즐겨찾기에 추가';

  @override
  String get detailFavoriteRemove => '즐겨찾기에서 삭제';

  @override
  String get detailContextSection => '맥락·사용법';

  @override
  String get detailContextTopic => '상황';

  @override
  String get detailContextStyle => '문체';

  @override
  String get detailContextEmotion => '감정·어조';

  @override
  String get detailContextUsage => '사용 상황';

  @override
  String get detailContextCulture => '문화적 배경';

  @override
  String detailCreatedAt(String date) {
    return '생성일: $date';
  }

  @override
  String get detailCopied => '클립보드에 복사했어요';

  @override
  String get settingsTitle => '설정';

  @override
  String get settingsAccount => '계정';

  @override
  String get settingsUser => '사용자';

  @override
  String get settingsGuest => '게스트';

  @override
  String get settingsRankingName => '랭킹 표시 이름';

  @override
  String get settingsNotSignedIn => '로그인하지 않았어요';

  @override
  String get settingsPlan => '요금제';

  @override
  String get settingsPlanTrial => '무료 체험 중';

  @override
  String get settingsPlanTrialNoCharge => '자동 결제 없음';

  @override
  String get settingsManageSubscription => '구독 관리';

  @override
  String get settingsDeleteAccount => '계정 삭제';

  @override
  String get settingsSignOut => '로그아웃';

  @override
  String get settingsSignInToSave => '로그인하고 학습 진도 저장';

  @override
  String get settingsSignOutConfirm => '로그아웃할까요?';

  @override
  String get settingsDeleteAccountTitle => '계정 삭제';

  @override
  String get settingsDeleteAccountConfirm =>
      '계정을 삭제하면 서버와 기기에 있는 모든 학습 데이터가 영구적으로 삭제돼요. 이 작업은 되돌릴 수 없어요.';

  @override
  String get settingsAccountDeleted => '계정과 모든 데이터를 삭제했어요';

  @override
  String get settingsFontSample => '예문';

  @override
  String get settingsLearningStatus => '학습 현황';

  @override
  String get settingsGuideSection => '가이드';

  @override
  String get settingsLearningSection => '학습 설정';

  @override
  String get settingsToneGuide => '성조 가이드';

  @override
  String get settingsToneGuideSubtitle => '태국어 성조 규칙 알아보기';

  @override
  String get settingsPronGuide => '발음 가이드';

  @override
  String get settingsPronGuideSubtitle => '발음 표기와 구별하기 어려운 소리 알아보기';

  @override
  String get settingsThaiScriptGuide => '태국 문자 가이드';

  @override
  String get settingsThaiScriptGuideSubtitle => '자주 쓰는 문자와 철자 읽는 법 알아보기';

  @override
  String get settingsResetLearningData => '학습 데이터 초기화';

  @override
  String get settingsResetLearningDataSubtitle => '기기의 예문·퀴즈 기록 삭제';

  @override
  String get settingsResetTitle => '학습 데이터 초기화';

  @override
  String get settingsResetConfirm =>
      '기기에 저장된 예문, 퀴즈 기록, 학습 진도가 모두 삭제돼요. 계정은 유지돼요.';

  @override
  String get settingsResetDone => '학습 데이터를 초기화했어요';

  @override
  String get settingsResetFailed => '초기화하지 못했어요';

  @override
  String get commonReset => '초기화';

  @override
  String get settingsDailyNotification => '매일 예문 알림';

  @override
  String get settingsDailyNotificationSubtitle => '예문을 알려 드려요';

  @override
  String get settingsAllowNotificationInOsSettings => '기기 설정에서 알림을 허용해 주세요';

  @override
  String get settingsNotificationTime => '알림 시간';

  @override
  String get notifyScheduleOff => '끔';

  @override
  String notifySchedulePremiumUpsell(int count) {
    return 'Premium에서는 예문 알림을 하루 최대 $count회 설정할 수 있어요';
  }

  @override
  String get notifyScheduleReplaceNote =>
      '알림마다 새로운 예문 세트가 도착해요. 다음 알림 전까지 하나도 읽지 않은 예문 세트는 새 세트로 교체돼요.';

  @override
  String get notifyScheduleChangeTime => '시간 변경';

  @override
  String get notifyScheduleTimeTaken => '이미 설정된 시간이에요';

  @override
  String get notifyScheduleSave => '저장';

  @override
  String get settingsTopic => '주제';

  @override
  String get settingsTopicRandom => '자동 선택';

  @override
  String settingsNextLevelIn(int count) {
    return '다음 레벨까지 $count단어';
  }

  @override
  String settingsFreeVocabLimit(int limit) {
    return 'Free 요금제는 $limit단어가 상한이에요';
  }

  @override
  String get settingsCouldNotOpenUrl => 'URL을 열지 못했어요';

  @override
  String get settingsAbout => '앱 정보';

  @override
  String get settingsTagline => '태국어를 매일 충분히 만나 보세요';

  @override
  String get settingsPrivacyPolicy => '개인정보 처리방침';

  @override
  String get settingsTerms => '이용약관';

  @override
  String get settingsContact => '의견 및 문의';

  @override
  String get settingsWriteReview => '리뷰 쓰기';

  @override
  String get settingsLifetimeMigration => '평생 이용 요금제로 전환';

  @override
  String get settingsLifetimeMigrationSubtitle => '추가 결제 없음';

  @override
  String get lifetimeMigrationTitle => '평생 이용 요금제가 새로 생겼어요';

  @override
  String get lifetimeMigrationBody =>
      '항상 이용해 주셔서 감사해요. 계속 이용해 주신 분은 지금 무료로 평생 이용 요금제로 전환할 수 있어요.';

  @override
  String get lifetimeMigrationNoCharge => '추가 결제 없음';

  @override
  String lifetimeMigrationCancelNote(String store) {
    String _temp0 = intl.Intl.selectLogic(
      store,
      {
        'android':
            '전환 후 월간 자동 갱신을 직접 중지해 주세요(Google Play 정기 결제 설정). 중지하지 않으면 월 요금이 계속 청구돼요.',
        'other':
            '전환 후 월간 자동 갱신을 직접 중지해 주세요(App Store 계정 설정). 중지하지 않으면 월 요금이 계속 청구돼요.',
      },
    );
    return '$_temp0';
  }

  @override
  String get lifetimeMigrationProgress => '전환하고 있어요…';

  @override
  String get lifetimeMigrationDoneTitle => '평생 이용 요금제로 전환했어요';

  @override
  String get lifetimeMigrationDoneBody =>
      '이제 Premium을 계속 이용할 수 있어요. 월간 자동 갱신을 꼭 중지해 주세요.';

  @override
  String get lifetimeMigrationFailedTitle => '전환하지 못했어요';

  @override
  String get lifetimeMigrationFailedBody =>
      '잠시 후 다시 시도해 주세요. Premium은 이전과 같이 계속 이용할 수 있어요.';

  @override
  String get lifetimeMigrationConfirm => '평생 이용으로 전환';

  @override
  String get lifetimeMigrationLater => '나중에';

  @override
  String get trialEndedTitle => 'Premium 체험이 종료됐어요';

  @override
  String get trialEndedBody => '오늘부터 무료 요금제로 전환돼요.';

  @override
  String get trialEndedKeepPremium => 'Premium 요금제 보기';

  @override
  String get trialEndedKeepFree => '나중에';

  @override
  String get trialEndedChangeQuotaLabel => '예문';

  @override
  String get trialEndedChangeQuotaPremium => '무제한';

  @override
  String trialEndedChangeQuotaFree(int free) {
    return '하루 $free세트';
  }

  @override
  String get trialEndedChangeVocabLabel => '어휘 점수';

  @override
  String get trialEndedChangePronunciationLabel => '발음 채점';

  @override
  String get trialEndedChangePronunciationPremium => '무제한';

  @override
  String trialEndedChangePronunciationFree(int free) {
    return '하루 $free회';
  }

  @override
  String get trialEndedChangeVocabPremium => '상한 없음';

  @override
  String trialEndedChangeVocabFree(int free) {
    return '$free단어까지';
  }

  @override
  String trialStartedTitle(int days) {
    return 'Premium을 $days일 동안 체험할 수 있어요';
  }

  @override
  String get trialStartedBody => 'Free 버전에서 사용할 수 없는 기능을 이 기간 동안 열어 드렸어요.';

  @override
  String get trialStartedChangeQuotaLabel => '예문';

  @override
  String get trialStartedChangeQuota => '무제한';

  @override
  String get trialStartedChangeTopicLabel => '주제 선택';

  @override
  String get trialStartedChangeTopic => '예문 주제를 직접 선택할 수 있어요';

  @override
  String get trialStartedStart => '확인';

  @override
  String get topicPickerTitle => '주제 선택';

  @override
  String get nextTopicPrefix => '다음 주제';

  @override
  String get nextTopicChoose => '선택';

  @override
  String get topicName_blDrama => '태국 BL 드라마';

  @override
  String get topicSub_blDrama => '고백, 오해, 재회, 질투, 배신, 화해, 벽치기, 애칭 부르기';

  @override
  String get topicName_romance => '연애·남녀 관계';

  @override
  String get topicSub_romance => '고백, 데이트, 달콤한 말, 장거리 연애, 이별, 화해';

  @override
  String get topicName_work => '직장';

  @override
  String get topicSub_work => '업무 보고·연락·상담, 회의, 야근 신청, 동료와의 잡담';

  @override
  String get topicName_greetings => '인사';

  @override
  String get topicSub_greetings => '아침·낮·저녁, 첫 만남, 재회, 작별, 전화';

  @override
  String get topicName_food => '음식';

  @override
  String get topicSub_food => '컬래버 카페, 주문, 감상, 길거리 음식, 매운맛 조절, 알레르기';

  @override
  String get topicName_travel => '여행';

  @override
  String get topicSub_travel => '촬영지 투어, 호텔, 길 안내, 관광지, 공항, 투어';

  @override
  String get topicName_family => '가족';

  @override
  String get topicSub_family => '가족 소개, 육아, 부모님께 감사, 형제자매, 가족 행사';

  @override
  String get topicName_shopping => '쇼핑';

  @override
  String get topicSub_shopping => '가격 흥정, 크기·색상 확인, 반품, 야시장';

  @override
  String get topicName_transport => '교통';

  @override
  String get topicSub_transport => 'Grab, BTS, 오토바이 택시, 썽태우, 교통 체증';

  @override
  String get topicName_health => '건강';

  @override
  String get topicSub_health => '증상 설명, 약국, 마사지, 건강검진';

  @override
  String get topicName_weather => '날씨';

  @override
  String get topicSub_weather => '더위, 우기, 태풍, 자외선 대책';

  @override
  String get topicName_hobbies => '취미';

  @override
  String get topicSub_hobbies => '무에타이, 음악, 영화, 골프, SNS, 게임';

  @override
  String get topicName_school => '학교';

  @override
  String get topicSub_school => '수업, 숙제, 시험, 방과 후, 어학원';

  @override
  String get topicName_religion => '종교·신앙';

  @override
  String get topicSub_religion => '최애 생일의 탐분, 사원 예절, 탁발, 부적, 승려에게 말하는 법, 불교 행사';

  @override
  String get topicName_festivals => '전통·축제';

  @override
  String get topicSub_festivals => '송끄란, 러이끄라통, 왕실 행사, 지역 전통 음식';

  @override
  String get topicName_etiquette => '예절';

  @override
  String get topicSub_etiquette => '와이 인사법, 높임말, 금기, 식사 예절, 선물';

  @override
  String get topicName_life => '태국 생활';

  @override
  String get topicSub_life => '쇼핑, 교통, 건강, 가족, 날씨, 음식';

  @override
  String get topicName_thaiTravel => '태국 여행';

  @override
  String get topicSub_thaiTravel => '관광, 호텔, 교통, 쇼핑, 음식';

  @override
  String get topicName_oshi => '덕질';

  @override
  String get topicSub_oshi => '콘서트, 티켓팅, 굿즈, 악수회, 공항 마중';

  @override
  String get styleName_news => '뉴스 기사체';

  @override
  String get styleName_spoken => '구어체';

  @override
  String get styleName_polite => '공손한 표현';

  @override
  String get styleName_sns => 'SNS·문자 메시지';

  @override
  String get styleName_narrative => '서사·문학체';

  @override
  String get vocabLevelIntro => '입문';

  @override
  String get vocabLevelBeginner => '초급';

  @override
  String get vocabLevelUpperBeginner => '초중급';

  @override
  String get vocabLevelIntermediate => '중급';

  @override
  String get vocabLevelAdvanced => '고급';

  @override
  String get vocabSeePremium => 'Premium 보기';

  @override
  String get commonClose => '닫기';

  @override
  String get paywallTitle => 'Premium 요금제';

  @override
  String get paywallSignInRequired => '로그인이 필요해요';

  @override
  String get paywallSignInForPurchase =>
      '기기를 바꾼 뒤에도 구매 내역을 이어서 이용하려면 로그인해 주세요.';

  @override
  String get paywallSignInForRestore => '구매 내역을 복원하려면 구매할 때 사용한 계정으로 로그인해 주세요.';

  @override
  String get paywallActive => 'Premium 요금제를 이용 중이에요';

  @override
  String get paywallSubscribe => 'Premium 구독';

  @override
  String get paywallPlanMonthlyTitle => '월간';

  @override
  String paywallPlanMonthlyPrice(String price) {
    return '$price / 월';
  }

  @override
  String get paywallPlanYearlyTitle => '연간';

  @override
  String paywallPlanYearlyPrice(String price) {
    return '$price / 년';
  }

  @override
  String paywallPlanYearlySave(int percent) {
    return '$percent% 할인';
  }

  @override
  String get paywallPlanLifetimeTitle => '평생 이용';

  @override
  String get paywallPlanLifetimeNote => '한 번만 결제·갱신 없음';

  @override
  String get paywallPurchaseCta => '이 요금제로 시작';

  @override
  String get paywallChangeToLifetimeCta => '평생 이용으로 변경';

  @override
  String paywallMonthlyToLifetimeNote(String store) {
    String _temp0 = intl.Intl.selectLogic(
      store,
      {
        'android':
            '평생 이용 요금제를 구매해도 현재 구독은 자동으로 해지되지 않아요. Google Play 정기 결제 설정에서 해지해 주세요.',
        'other':
            '평생 이용 요금제를 구매해도 현재 구독은 자동으로 해지되지 않아요. App Store 계정 설정에서 해지해 주세요.',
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
            '구독은 자동으로 갱신돼요. 다음 갱신일 전까지 해지하지 않으면 같은 요금으로 자동 갱신돼요. 관리 및 해지는 Google Play 정기 결제 설정에서 할 수 있어요.',
        'other':
            '구독은 자동으로 갱신돼요. 이용 기간 종료 24시간 전까지 해지할 수 있어요. 갱신 요금은 종료 전 24시간 이내에 청구되며, 관리 및 해지는 App Store 계정 설정에서 할 수 있어요.',
      },
    );
    return '$_temp0';
  }

  @override
  String paywallLeadScoreUp(int diff) {
    return '어휘 점수 $diff단어 상승!';
  }

  @override
  String paywallLeadSetsLeft(int count) {
    return '오늘은 $count세트 더 무료';
  }

  @override
  String get paywallTrialBadge => '첫 이용 한정';

  @override
  String paywallTrialHeadline(int days) {
    return 'Premium $days일 무료 체험';
  }

  @override
  String paywallTrialCta(int days) {
    return '$days일 무료 체험';
  }

  @override
  String get paywallCancelAnytime => '언제든 해지할 수 있어요';

  @override
  String paywallTrialTermsMonthly(int days, String price) {
    return '$days일 무료, 이후 월 $price에 자동 갱신';
  }

  @override
  String paywallTrialTermsYearly(int days, String price) {
    return '$days일 무료, 이후 연 $price에 자동 갱신';
  }

  @override
  String get paywallPlanCurrent => '이용 중';

  @override
  String get paywallChangeToYearlyCta => '연간 요금제로 변경';

  @override
  String get paywallChangeToMonthlyCta => '월간 요금제로 변경';

  @override
  String paywallChangeToYearlyNote(String store) {
    String _temp0 = intl.Intl.selectLogic(
      store,
      {
        'android': '즉시 연간 요금제로 전환되고 연간 요금이 청구돼요. 남은 월간 이용 기간은 연간 요금제 기간에 추가돼요.',
        'other': '즉시 연간 요금제로 전환돼요. 남은 월간 이용 기간의 요금은 Apple에서 일할 계산해 환불해요.',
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
            '즉시 월간 요금제로 전환돼요. 결제한 연간 이용 기간이 끝날 때까지는 청구되지 않고, 이후 월간 요금으로 갱신돼요.',
        'other': '현재 연간 요금제가 만료되면 월간 요금제로 전환돼요. 그때까지는 연간 요금제를 그대로 이용할 수 있어요.',
      },
    );
    return '$_temp0';
  }

  @override
  String get paywallCancelSubscriptionNote =>
      '평생 이용 요금제를 구매했어요. 구독 자동 갱신이 계속되고 있으므로 해지하지 않으면 요금이 계속 청구돼요.';

  @override
  String get paywallManageSubscriptions => '구독 해지';

  @override
  String get paywallFairUseNote =>
      '※이용량이 매우 많은 날에는 새 예문 만들기를 다음 날까지 기다려야 할 수 있어요.';

  @override
  String get paywallRestore => '구매 복원';

  @override
  String paywallPriceYen(String amount) {
    return '¥$amount / 월';
  }

  @override
  String paywallPrice(String currency, String amount) {
    return '$currency $amount / 월';
  }

  @override
  String get interviewIntroTitle => '질문 3개에 답해 주세요';

  @override
  String get interviewIntroBody => '답변에 맞춰 이 앱으로 학습하는 방법을 알려 드릴게요. 금방 끝나요.';

  @override
  String get interviewHaveAccount => '이미 계정이 있나요?';

  @override
  String get interviewNoExistingAccount =>
      '이 계정의 이용 기록을 찾지 못했어요. 처음이라면 「시작」을 눌러 주세요(로그인은 나중에 설정에서도 할 수 있어요).';

  @override
  String get interviewIntroStart => '시작';

  @override
  String interviewStepLabel(int current, int total) {
    return '$current / $total';
  }

  @override
  String get interviewLevelQuestion => '태국어를 얼마나 공부했나요?';

  @override
  String get interviewLevelNone => '완전 처음이에요';

  @override
  String get interviewLevelChars => '문자를 조금 읽을 수 있어요';

  @override
  String get interviewLevelWords => '단어나 인사말을 알아요';

  @override
  String get interviewLevelConv => '일상 회화를 할 수 있어요';

  @override
  String get interviewGoalQuestion => '어떤 상황에서 태국어를 쓰고 싶나요?';

  @override
  String get interviewGoalTravel => '여행에서 쓰고 싶어요';

  @override
  String get interviewGoalWork => '업무에 필요해요';

  @override
  String get interviewGoalLive => '태국에서 살고 있거나 살고 싶어요';

  @override
  String get interviewGoalCulture => '드라마·음악을 즐기고 싶어요';

  @override
  String get interviewStruggleQuestion => '태국어에서 걱정되는 점이 있나요?';

  @override
  String get interviewStruggleNone => '아직 잘 모르겠어요';

  @override
  String get interviewStruggleScript => '문자를 읽기 어려워요';

  @override
  String get interviewStruggleTone => '성조가 어려워요';

  @override
  String get interviewStruggleVocab => '단어가 잘 외워지지 않아요';

  @override
  String get philosophyHeading => '이 앱의 학습 방식';

  @override
  String get philosophy1None => '먼저 예문의 **소리와 뜻**부터 익혀요. 태국 문자는 조금씩 익숙해져요.';

  @override
  String get philosophy1Chars => '예문을 **단어별로 분석**해 뜻과 발음을 보여 줘요.';

  @override
  String get philosophy1Words => '예문은 **어휘 점수**에 맞춰 만들어요.';

  @override
  String get philosophy1Conv => '예문의 난이도는 **어휘 테스트와 종합 퀴즈 결과**로 정해져요.';

  @override
  String get philosophyGoalTravel =>
      '**여행 장면** 예문을 우선으로 보내 드려요. 프리미엄에서는 **주제 선택**으로 여행에 집중할 수 있어요.';

  @override
  String get philosophyGoalWork =>
      '**업무 장면** 예문을 우선으로 보내 드려요. 프리미엄에서는 **주제 선택**으로 업무에 집중할 수 있어요.';

  @override
  String get philosophyGoalLive =>
      '**생활 장면** 예문을 우선으로 보내 드려요. 프리미엄에서는 **주제 선택**으로 생활에 집중할 수 있어요.';

  @override
  String get philosophyGoalCulture =>
      '**드라마와 문화 장면** 예문을 우선으로 보내 드려요. 프리미엄에서는 **주제 선택**으로 좋아하는 주제에 집중할 수 있어요.';

  @override
  String get philosophyKeyWord => '예문에는 매번 **핵심 단어 하나**가 들어 있어요.';

  @override
  String get philosophy2None =>
      '태국 문자를 읽지 못해도 괜찮아요. 발음이 헷갈리면 설정의 **발음 가이드**를 보세요.';

  @override
  String get philosophy2Script =>
      '설정의 **태국 문자 가이드**에서 자주 쓰는 문자와 철자 읽는 법을 배울 수 있어요.';

  @override
  String get philosophy2Tone =>
      '**발음 연습**에서 녹음하면 어느 단어의 성조가 어긋났는지 알 수 있어요. 성조 규칙은 설정의 **성조 가이드**에 있어요.';

  @override
  String get philosophy2Vocab => '**종합 퀴즈**로 단어별 학습 정도를 확인하고, 약한 단어도 복습해요.';

  @override
  String get philosophyFirstSet => '첫 세트는 **예문 하나**뿐이에요. 읽고 퀴즈에 답하면 한 세트가 끝나요.';

  @override
  String get philosophyStart => '사용법 보기';

  @override
  String get notifCoachNow => '지금';

  @override
  String get notifCoachSampleBody => '→ 커피 고마워요';

  @override
  String get notifCoachEvery => '매일';

  @override
  String notifCoachEnableAt(String time) {
    return '매일 $time에 보내 줘';
  }

  @override
  String get notifCoachChangeLater => '시간은 나중에 설정에서 바꿀 수 있어요.';

  @override
  String get notifCoachLater => '지금은 안 함';

  @override
  String get notifCoachEnabled => '매일 정해진 시간에 예문을 보내 드려요. 시간은 설정에서 변경할 수 있어요.';

  @override
  String get notifCoachStillQuiet => '알림은 지금처럼 알림 센터에 조용히 도착해요.';

  @override
  String get commonGotIt => '확인';

  @override
  String get premiumHint1Title => '발음도, 어휘도, 원하는 만큼';

  @override
  String get premiumHint1Body => '예문·발음 채점·어휘 점수는 상한 없음. 테마도 고를 수 있어요';

  @override
  String get signInReminderTitle => '학습 진도 보호';

  @override
  String get signInReminderMessage =>
      '로그인하면 진도가 저장되어 기기를 바꾼 뒤에도 계속 학습할 수 있어요. 로그인하지 않은 상태에서 3일 동안 이용하지 않으면 학습 진도가 삭제돼요.';

  @override
  String get signInReminderBanner =>
      '학습 데이터를 보호하세요\n로그인하지 않고 3일 동안 이용하지 않으면 학습 진도가 삭제돼요.';

  @override
  String get commonLater => '나중에';

  @override
  String get signIn => '로그인';

  @override
  String get signInSheetMessage => '진도를 저장하고 기기를 바꾼 뒤에도 계속 학습할 수 있어요.';

  @override
  String get signInWithApple => 'Apple로 로그인';

  @override
  String get signInWithGoogle => 'Google로 로그인';

  @override
  String get quizOfferToQuiz => '확인 퀴즈로';

  @override
  String get quizOfferOneQuestion => '확인 퀴즈 풀기';

  @override
  String get quizOfferTryOne => '확인';

  @override
  String get audioRepeat => '반복';

  @override
  String get audioOnce => '한 번만';

  @override
  String get audioSpeed => '재생 속도';

  @override
  String get audioPause => '일시 정지';

  @override
  String get audioPlay => '재생';

  @override
  String audioModeHint(String mode) {
    return '현재 $mode. 길게 눌러 재생 모드 변경';
  }

  @override
  String get audioModeRepeat => '반복 재생';

  @override
  String get audioModeOnce => '한 번만 재생';

  @override
  String get audioPosition => '재생 위치';

  @override
  String get pronunciationTitle => '발음해 보기';

  @override
  String get pronunciationHoldToSpeak => '누른 채 말하기';

  @override
  String get pronunciationRecording => '녹음 중… 손을 떼면 판정해요';

  @override
  String get pronunciationAnalyzing => '판정 중…';

  @override
  String get pronunciationRetry => '다시';

  @override
  String pronunciationCapTitle(int count) {
    return '오늘의 발음 채점은 $count회까지';
  }

  @override
  String pronunciationCapBody(int count) {
    return '내일 다시 $count회 할 수 있어요.\n프리미엄은 횟수 제한이 없어요.';
  }

  @override
  String get pronunciationCapCta => '프리미엄으로 계속하기';

  @override
  String pronunciationRemainingToday(int count) {
    return '오늘 채점 $count회 남음';
  }

  @override
  String get pronunciationReference => '모범 발음';

  @override
  String get pronunciationYours => '내 발음';

  @override
  String pronunciationScore(int score) {
    return '$score점';
  }

  @override
  String get pronunciationVerdictCorrect => '정확해요';

  @override
  String get pronunciationVerdictClose => '거의 맞아요';

  @override
  String get pronunciationVerdictWrong => '어긋났어요';

  @override
  String get pronunciationVerdictUnscored => '판정할 수 없어요';

  @override
  String get pronunciationTooQuiet => '목소리가 감지되지 않았어요. 조용한 곳에서 다시 시도해 주세요';

  @override
  String get pronunciationNoSpeakerRange => '음높이를 인식하지 못했어요. 다시 시도해 주세요';

  @override
  String get pronunciationNoSyllables => '이 예문은 발음 연습을 지원하지 않아요';

  @override
  String get pronunciationMonotone =>
      '음높이가 거의 변하지 않았어요. 모범 발음을 듣고 높낮이를 살려 다시 말해 보세요';

  @override
  String get pronunciationCaptureFailed => '마이크에서 음성을 가져오지 못했어요. 다시 시도해 주세요';

  @override
  String get pronunciationPermissionTitle => '마이크 사용을 허용해 주세요';

  @override
  String get pronunciationPermissionBody =>
      '발음을 판정하기 위해 마이크를 사용해요. 녹음한 음성은 기기 안에서 처리되며 매일 태국어 서버로는 전송되지 않아요.';

  @override
  String get pronunciationPermissionOpenSettings => '설정 열기';

  @override
  String get ttsThaiVoiceMissing =>
      '음성 읽어주기에 태국어 음성이 설치되어 있지 않아요. 음성 데이터를 다운로드하면 모범 발음을 들을 수 있어요.';

  @override
  String get ttsThaiVoiceInstall => '다운로드';

  @override
  String get pronunciationSpeechMissing => '발음을 알아듣기 어려워요';

  @override
  String get pronunciationServerOffer => '다운로드가 끝나지 않을 때는';

  @override
  String get pronunciationServerUse => 'Apple 서버에서 판정하기';

  @override
  String get pronunciationServerConsentTitle => 'Apple 서버에서 판정할까요?';

  @override
  String get pronunciationServerConsentSend =>
      '녹음한 목소리를 Apple 음성 인식으로 보내 자음·모음을 판정해요';

  @override
  String get pronunciationServerConsentNotOurs =>
      '매일 태국어 서버로는 보내지 않고, 저장하지도 않아요';

  @override
  String get pronunciationServerConsentOnline => '인터넷에 연결되어 있을 때만 사용할 수 있어요';

  @override
  String get pronunciationServerConsentRevoke =>
      '‘설정’에서 언제든지 끌 수 있어요. 기기에 태국어 데이터가 들어오면 자동으로 기기 내 판정으로 돌아가요';

  @override
  String get pronunciationServerConsentLater => '나중에';

  @override
  String get pronunciationServerEnabled => '다음 녹음부터 Apple 서버에서 판정해요';

  @override
  String get pronunciationServerBadge => 'Apple 서버에서 판정했어요';

  @override
  String get pronunciationServerFailed =>
      'Apple 서버에서 판정하지 못해 발음(자음·모음)은 판정하지 않았어요. 성조만 확인하고 있어요. 신호가 좋은 곳에서 다시 녹음해 주세요';

  @override
  String get settingsServerRecognition => 'Apple 서버에서 발음 판정';

  @override
  String get settingsServerRecognitionSubtitle =>
      '기기에 태국어 받아쓰기 데이터가 없을 때만 녹음한 목소리를 Apple로 보내 자음·모음을 판정해요. 매일 태국어 서버로는 보내지 않아요';

  @override
  String get pronunciationSpeechUnavailable =>
      '현재 발음(자음·모음)을 판정할 수 없어 성조만 확인하고 있어요';

  @override
  String get pronunciationSpeechNoAsset =>
      '이 기기에 태국어 음성 입력이 없어 발음(자음·모음)을 판정할 수 없어요. 성조만 확인하고 있어요';

  @override
  String pronunciationSpeechNoAssetHow(String store) {
    String _temp0 = intl.Intl.selectLogic(
      store,
      {
        'android': '아래 버튼으로 태국어 음성 인식을 다운로드하면 사용할 수 있어요.',
        'other':
            '‘설정’ → ‘일반’ → ‘키보드’에서 태국어 키보드를 추가하고, 같은 화면 맨 아래의 ‘받아쓰기’를 켜면 사용할 수 있어요. 켠 뒤 Wi‑Fi에 연결해 몇 분 기다렸다가 다시 녹음해 주세요.',
      },
    );
    return '$_temp0';
  }

  @override
  String get pronunciationSpeechAuthDenied =>
      '음성 인식이 허용되지 않아 발음(자음·모음)을 판정할 수 없어요. 성조만 확인하고 있어요';

  @override
  String get pronunciationSpeechAuthDeniedHow =>
      '‘설정’ 앱에서 이 앱의 ‘음성 인식’을 켜면 사용할 수 있어요.';

  @override
  String get pronunciationSpeechDownload => '태국어 음성 인식 다운로드';

  @override
  String get pronunciationSpeechDownloadStarted =>
      '다운로드를 시작했어요. 끝나면 다시 녹음해 주세요';

  @override
  String get pronunciationSpeechDownloadFailed =>
      '다운로드하지 못했어요. 잠시 후 다시 시도해 주세요';

  @override
  String get pronunciationSpeechThaiUnsupported =>
      '이 기기에서는 태국어 발음(자음·모음)을 판정할 수 없어요. 성조만 확인하고 있어요';

  @override
  String get pronunciationSpeechDownloadPending =>
      '태국어 음성 인식을 다운로드하고 있어요. 끝나면 다시 녹음해 주세요';

  @override
  String get pronunciationSpeechReady => '태국어 음성 인식이 준비됐어요. 다시 녹음해 주세요';

  @override
  String get pronunciationSpeechDownloadDone => '다운로드가 끝났어요. 다시 녹음해 주세요';

  @override
  String get pronunciationSpeechDownloadScheduled =>
      '다운로드를 예약했어요. 끝나면 다시 녹음해 주세요';

  @override
  String get pronunciationSpeechAndroid =>
      'Android 13 이전 버전에서는 발음(자음·모음)을 판정할 수 없어요. 성조만 확인하고 있어요';

  @override
  String get pronunciationCoachShapeMid => '높이를 바꾸지 않고 평평하게 이어 가세요';

  @override
  String get pronunciationCoachShapeLow => '낮은 위치에서 조금 내려가는 높이를 유지하세요';

  @override
  String get pronunciationCoachShapeFalling => '높은 위치에서 시작해 끝까지 충분히 낮추세요';

  @override
  String get pronunciationCoachShapeHigh => '중간보다 높은 위치에서 더 올려 가세요';

  @override
  String get pronunciationCoachShapeRising => '한 번 낮게 내린 뒤 올리세요';

  @override
  String get pronunciationCoachStepRising => '낮은 위치에서 시작해 올리세요';

  @override
  String get pronunciationCoachStepUp => '직전 음절보다 높게 내세요';

  @override
  String get pronunciationCoachStepSame => '직전 음절과 비슷한 높이로 내세요';

  @override
  String get pronunciationCoachStepDown => '직전 음절보다 낮게 내세요';

  @override
  String pronunciationCoachNotRecognized(String word) {
    return '「$word」을(를) 알아듣지 못했어요. 조금 더 또렷하게 말해 보세요';
  }

  @override
  String pronunciationSegmentUnaspirated(
      String word, String label, String aspirated) {
    return '「$word」의 $label은(는) 숨을 내보내지 않고 소리 내세요. 숨이 새면 $aspirated(으)로 들려요';
  }

  @override
  String pronunciationSegmentFinalP(String word) {
    return '「$word」의 끝은 입술을 닫은 채 멈추세요. 뒤에 ‘으’ 모음을 붙이지 마세요';
  }

  @override
  String pronunciationSegmentFinalT(String word) {
    return '「$word」의 끝은 혀끝을 떼지 않고 멈추세요. 뒤에 ‘으’ 모음을 붙이지 마세요';
  }

  @override
  String pronunciationSegmentFinalK(String word) {
    return '「$word」의 끝은 목 안쪽에서 막아 멈추세요. 뒤에 ‘으’ 모음을 붙이지 마세요';
  }

  @override
  String pronunciationSegmentNgInitial(String word) {
    return '「$word」 첫머리의 ง은 입을 벌린 채 코로 울리세요. 앞에 ‘으’나 ‘ㄴ’을 붙이지 마세요';
  }

  @override
  String pronunciationSegmentFinalNg(String word) {
    return '「$word」의 끝은 입을 벌린 채 코로 울리세요(-ng). 입을 닫으면 다른 단어가 돼요';
  }

  @override
  String pronunciationSegmentFinalN(String word) {
    return '「$word」의 끝은 혀끝을 윗니 뒤에 대세요(-n). 혀 뒤쪽으로 막으면 -ng이 돼요';
  }

  @override
  String pronunciationSegmentFinalM(String word) {
    return '「$word」의 끝은 입술을 닫으세요(-m)';
  }

  @override
  String pronunciationSegmentVowelAe(String word) {
    return '「$word」의 모음은 ‘에’보다 입을 좌우로 더 크게 벌려요(ɛ)';
  }

  @override
  String pronunciationSegmentVowelOe(String word) {
    return '「$word」의 모음은 입을 크게 움직이지 않고 힘을 빼서 소리 내요(ə)';
  }

  @override
  String pronunciationSegmentVowelAw(String word) {
    return '「$word」의 모음은 ‘오’보다 입을 둥글고 크게 벌려요(ɔ)';
  }

  @override
  String pronunciationSegmentVowelUe(String word) {
    return '「$word」의 모음은 입을 ‘이’ 모양으로 하고 ‘우’ 소리를 내요(ʉ)';
  }

  @override
  String get pronunciationTierPass => '합격';

  @override
  String get pronunciationTierNative => '태국인 수준';

  @override
  String pronunciationToPass(int points) {
    return '합격까지 $points점';
  }

  @override
  String get pronunciationListenModelWord => '모범 발음 듣기';

  @override
  String get errQuizGenerationFailed => '퀴즈를 만들지 못했어요. 다시 시도해 주세요.';

  @override
  String get quotaQuizReached => '오늘의 새 퀴즈는 여기까지예요.';

  @override
  String get quotaSentencePremiumDailyReached =>
      '오늘 정말 많이 공부했어요. 새 예문 만들기는 오늘은 여기까지예요.\n복습 탭 오른쪽 위에서 지금까지의 예문을 다시 읽을 수 있어요.';

  @override
  String get quotaSentenceReached =>
      '오늘의 새 예문은 여기까지예요.\n복습 탭 오른쪽 위에서 지금까지의 예문을 다시 읽을 수 있어요.';

  @override
  String get errAuth => '인증 오류가 발생했어요. 앱을 다시 시작해 주세요.';

  @override
  String get errNetwork => '네트워크 연결 오류가 발생했어요. 인터넷 연결을 확인해 주세요.';

  @override
  String get errTimeout => '요청 시간이 초과됐어요. 다시 시도해 주세요.';

  @override
  String get errServer => '서버 오류가 발생했어요. 잠시 후 다시 시도해 주세요.';

  @override
  String get errSentenceGenerationFailed => '예문을 만들지 못했어요. 다시 시도해 주세요.';

  @override
  String get errLoadFailed => '데이터를 불러오지 못했어요';

  @override
  String get errLoadFailedRetry => '데이터를 불러오지 못했어요. 다시 시도해 주세요.';

  @override
  String errUnexpected(String error) {
    return '예기치 않은 오류가 발생했어요: $error';
  }

  @override
  String get errSignInRequiredForPremium => 'Premium을 이용하려면 로그인해야 해요';

  @override
  String get errProductLoadFailed => '결제 상품 정보를 가져오지 못했어요';

  @override
  String get errPurchaseStartFailed => '구매를 시작하지 못했어요';

  @override
  String errStoreUnavailable(String store) {
    String _temp0 = intl.Intl.selectLogic(
      store,
      {
        'android': 'Google Play에 연결하지 못했어요',
        'other': 'App Store에 연결하지 못했어요',
      },
    );
    return '$_temp0';
  }

  @override
  String get errNothingToRestore => '복원할 수 있는 구매 내역이 없어요';

  @override
  String get errRestoreFailed => '복원하지 못했어요';

  @override
  String get errGoogleSignInFailed => 'Google 로그인에 실패했어요';

  @override
  String get errAppleSignInFailed => 'Apple 로그인에 실패했어요';

  @override
  String get errSignOutFailed => '로그아웃하지 못했어요';

  @override
  String get errDeleteAccountFailed => '계정을 삭제하지 못했어요';

  @override
  String quotaResetInHours(int hours, int minutes) {
    return '다음 초기화까지 $hours시간 $minutes분';
  }

  @override
  String quotaUpsellTitle(int sets) {
    return '오늘의 $sets세트 완료!';
  }

  @override
  String get quotaUpsellTitleMidSet => '오늘의 무료 예문을 다 사용했어요';

  @override
  String get quotaUpsellBody => '프리미엄이라면 어려운 단어를 외울 때까지 반복해서 복습할 수 있어요.';

  @override
  String get quotaUpsellCta => 'Premium으로 무제한 학습하기';

  @override
  String quotaUpsellResetHours(int hours, int minutes) {
    return '$hours시간 $minutes분 후 초기화';
  }

  @override
  String quotaUpsellResetMinutes(int minutes) {
    return '$minutes분 후 초기화';
  }

  @override
  String quotaResetInMinutes(int minutes) {
    return '다음 초기화까지 $minutes분';
  }

  @override
  String shareTopic(String value) {
    return '【상황】$value';
  }

  @override
  String shareStyle(String value) {
    return '【문체】$value';
  }

  @override
  String shareEmotion(String value) {
    return '【어조】$value';
  }

  @override
  String shareUsage(String value) {
    return '【사용 상황】$value';
  }

  @override
  String shareCulture(String value) {
    return '【문화적 배경】$value';
  }

  @override
  String get contactSent => '전송했어요. 감사합니다.';

  @override
  String get contactFailed => '전송하지 못했어요. 잠시 후 다시 시도해 주세요.';

  @override
  String get contactName => '이름(선택)';

  @override
  String get contactEmail => '이메일 주소(선택)';

  @override
  String get contactEmailInvalid => '올바른 이메일 주소를 입력해 주세요';

  @override
  String get contactBody => '의견 및 문의 내용';

  @override
  String get contactBodyRequired => '내용을 입력해 주세요';

  @override
  String get contactSubmit => '보내기';

  @override
  String get contactAnonymousHint =>
      '이메일 주소 없이 보내면 익명으로 전달돼요. 이 경우 답변을 받을 수 없어요.';

  @override
  String get contactSurveyTitle => '설문 참여(1분)';

  @override
  String get contactSurveySubtitle => '앱 개선에 힘을 보태 주세요';

  @override
  String get consonantClassHigh => '고자음';

  @override
  String get consonantClassMiddle => '중자음';

  @override
  String get consonantClassLow => '저자음';

  @override
  String get commonUnknownShort => '알 수 없음';

  @override
  String get toneMarkNone => '성조 부호 없음';

  @override
  String get toneMarkMaiEk => '마이엑';

  @override
  String get toneMarkMaiTho => '마이토';

  @override
  String get toneMarkMaiTri => '마이뜨리';

  @override
  String get toneMarkMaiChattawa => '마이짯따와';

  @override
  String get toneMarkSymbolNone => '없음';

  @override
  String get syllableLive => '생음절';

  @override
  String get syllableDead => '사음절';

  @override
  String get syllableDeadShort => '사음절(단모음)';

  @override
  String get syllableDeadLong => '사음절(장모음·복합 모음)';

  @override
  String get syllableLiveDesc => '장모음 또는 -m, -n, -ng, -y, -w로 끝남';

  @override
  String get syllableDeadDesc => '종성 없이 단모음으로 끝나거나 -p, -t, -k로 끝남';

  @override
  String get toneMid => '평성';

  @override
  String get toneLow => '저성';

  @override
  String get toneFalling => '하강성';

  @override
  String get toneHigh => '고성';

  @override
  String get toneRising => '상승성';

  @override
  String get toneAnalyzerEmptyWord => '단어가 비어 있어요';

  @override
  String get toneDialogTitle => '문자 해설';

  @override
  String get toneSyllableBreakdown => '음절 분석';

  @override
  String toneSyllableNumber(int number) {
    return '음절 $number';
  }

  @override
  String get toneMainConsonant => '첫 자음';

  @override
  String get toneSyllableType => '음절 유형';

  @override
  String get toneResultPrefix => '결과: ';

  @override
  String get toneMarkLabel => '성조 부호';

  @override
  String get toneResultTone => '결과 성조';

  @override
  String toneShiftFor(String consonantClass) {
    return '$consonantClass 성조 변화';
  }

  @override
  String toneShiftTableFor(String consonantClass) {
    return '$consonantClass 성조 변화표';
  }

  @override
  String get toneRareUsage => '예외적인 용법(현대에는 드묾)';

  @override
  String get toneAppliedRule => '= 이 단어에 적용된 규칙';

  @override
  String get toneLearnMore => '성조 자세히 알아보기';

  @override
  String get toneRuleException => '(예외)';

  @override
  String toneExamplePrefix(String value) {
    return '예: $value';
  }

  @override
  String get toneGuideOfferTitle => '성조가 어렵다고 답했다면';

  @override
  String get toneGuideOfferBody => '다섯 가지 성조와 성조가 정해지는 원리를 그림으로 확인할 수 있어요';

  @override
  String get vocabRetestOfferTitle => '다시 만나 반가워요';

  @override
  String get vocabRetestOfferBody =>
      '한동안 쉬었으니 어휘 테스트로 현재 어휘량을 다시 측정해 볼까요? 예문 난이도가 현재 수준에 맞게 조정돼요.';

  @override
  String get toneGuideTitle => '태국어 성조 가이드';

  @override
  String get toneGuideHeading => '태국어 성조';

  @override
  String get toneGuideIntro =>
      '태국어에는 다섯 가지 성조가 있으며, 철자가 같아도 성조에 따라 뜻이 달라져요. 성조는 자음 문자의 종류(고·중·저), 성조 부호, 음절 유형에 따라 정해져요.';

  @override
  String get toneGuideFiveTones => '다섯 가지 성조';

  @override
  String get toneGuideConsonantClasses => '자음 등급';

  @override
  String get toneLeadingHBody => '일부 저자음 앞에 ห가 붙으면 발음하지 않고 고자음 성조 규칙을 따라요.';

  @override
  String get toneGuideToneMarks => '성조 부호';

  @override
  String get toneGuideSyllableTypes => '음절 유형';

  @override
  String get toneGuideShiftTable => '성조 변화표';

  @override
  String get toneGuideShiftTableIntro =>
      '자음 등급별로 성조 부호와 음절 유형의 조합에 따라 정해지는 성조를 보여 줘요.';

  @override
  String toneGuideLetterCount(int count) {
    return '$count자';
  }

  @override
  String get toneMidDesc => '음높이가 평평하게 유지되는 성조예요.';

  @override
  String get toneMidExample => 'กา (gaa) 까마귀';

  @override
  String get toneLowDesc => '낮은 음에서 시작해 조금 내려가는 성조예요.';

  @override
  String get toneLowExample => 'ก่า (gàa) 갈랑갈';

  @override
  String get toneFallingDesc => '높은 음에서 낮게 떨어지는 성조예요.';

  @override
  String get toneFallingExample => 'ก้า (gâa) 걸음';

  @override
  String get toneHighDesc => '높은 음에서 시작해 더 올라가는 성조예요.';

  @override
  String get toneHighExample => 'ก๊า (gáa) ~야(종결 표현)';

  @override
  String get toneRisingDesc => '낮은 음에서 높은 음으로 올라가는 성조예요.';

  @override
  String get toneRisingExample => 'ก๋า (gǎa) ~네(종결 표현)';

  @override
  String get toneMarkMaiEkDesc => '제1성조 부호예요. 자음 등급에 따라 다른 성조가 돼요.';

  @override
  String get toneMarkMaiThoDesc => '제2성조 부호예요. 자음 등급에 따라 다른 성조가 돼요.';

  @override
  String get toneMarkMaiTriDesc => '제3성조 부호예요. 중자음에 쓰며 저자음·고자음에서는 예외적으로 쓰여요.';

  @override
  String get toneMarkMaiChattawaDesc =>
      '제4성조 부호예요. 중자음에 쓰며 저자음·고자음에서는 예외적으로 쓰여요.';

  @override
  String get loadingNextTip => '다음 팁';

  @override
  String get loadingReadSentence => '예문 읽기';

  @override
  String get loadingStartSummaryQuiz => '복습 퀴즈 풀기';

  @override
  String get loadTip_toneSuay_head => '음을 올리면 \'예쁘다\'';

  @override
  String get loadTip_toneSuay_thai =>
      'สวย sǔuai (올라감) 예쁘다\nซวย suuai (평평) 재수 없다';

  @override
  String get loadTip_toneSuay_point => '평평한 음이면 \'재수 없다\'';

  @override
  String get loadTip_maiPenRai_head => '태국에서 가장 많이 듣는 말';

  @override
  String get loadTip_maiPenRai_thai => 'ไม่เป็นไร mâi-pen-rai';

  @override
  String get loadTip_maiPenRai_point => '괜찮아요・신경 쓰지 마요・천만에요';

  @override
  String get loadTip_silentMark_head => '읽지 않는 글자 표시';

  @override
  String get loadTip_silentMark_thai => 'เบอร์ bəə ＝ 번호';

  @override
  String get loadTip_silentMark_point => '◌์ 가 붙은 글자는 읽지 않는다';

  @override
  String get loadTip_number11_head => '끝자리 1은 \'엣\'';

  @override
  String get loadTip_number11_thai => 'สิบเอ็ด sìp-èt ＝ 11';

  @override
  String get loadTip_number11_point => '두 자리 이상 끝자리 1은 เอ็ด èt';

  @override
  String get loadTip_classifier_head => '태국어에도 \'~마리\'가 있다';

  @override
  String get loadTip_classifier_thai => 'หมาสองตัว mǎa-sɔ̌ɔng-tuua\n＝ 개 두 마리';

  @override
  String get loadTip_classifier_point => '숫자 뒤에 단위를 붙인다';

  @override
  String get loadTip_price_head => '시장에서 가장 많이 쓰는 말';

  @override
  String get loadTip_price_thai => 'อันนี้เท่าไร an-níi-thâw-rai\n＝ 이거 얼마예요?';

  @override
  String get loadTip_price_point => 'ครับ khráp／คะ khá 를 붙이면 공손해진다';

  @override
  String get loadTip_wai_head => '합장 인사 \'와이\'';

  @override
  String get loadTip_wai_thai => 'ไหว้ wâi';

  @override
  String get loadTip_wai_point => '윗사람일수록 손을 높게(코 높이)';

  @override
  String get loadTip_finalEight_head => '단어 끝소리는 8종류뿐';

  @override
  String get loadTip_finalEight_thai => 'บ ป พ ภ ฟ → 끝에서는 모두 p';

  @override
  String get loadTip_finalEight_point => 'k t p n m ng y w 의 8개';

  @override
  String get loadTip_pronoun_head => '\'나\'는 남녀가 다르다';

  @override
  String get loadTip_pronoun_thai => 'ผม phǒm (남성)\nดิฉัน dì-chǎn (여성)';

  @override
  String get loadTip_pronoun_point => '편한 자리에선 ฉัน chǎn';

  @override
  String get loadTip_politeEnding_head => '여성의 어미는 질문에서 바뀐다';

  @override
  String get loadTip_politeEnding_thai => 'ค่ะ khâ (대답)\nคะ khá (질문)';

  @override
  String get loadTip_politeEnding_point => '남성은 ครับ khráp 그대로';

  @override
  String get loadTip_aiTwoLetters_head => '\'아이\' 글자는 두 개';

  @override
  String get loadTip_aiTwoLetters_thai => 'ไป pai 가다\nใจ jai 마음';

  @override
  String get loadTip_aiTwoLetters_point => 'ใ 는 옛 발음의 흔적. 20단어뿐, 나머지는 모두 ไ';

  @override
  String get loadTip_thaiDigits_head => '태국 고유의 숫자';

  @override
  String get loadTip_thaiDigits_thai => '๑ ๒ ๓ ＝ 1 2 3';

  @override
  String get loadTip_thaiDigits_point =>
      '절・공문서・지폐에서 보인다\n관광지 입장료의 태국인 요금은 태국 숫자로만 쓰기도';

  @override
  String get loadTip_kinKhaaw_head => '\'안녕하세요\' 대신 하는 말';

  @override
  String get loadTip_kinKhaaw_thai =>
      'กินข้าวหรือยัง kin-khâaw-rʉ̌ʉ-yang\n＝ 밥 먹었어?';

  @override
  String get loadTip_kinKhaaw_point => '대답은 กินแล้ว kin-lɛ́ɛw 로 충분';

  @override
  String get loadTip_aroi_head => '먹고 나면 먼저 이 말';

  @override
  String get loadTip_aroi_thai => 'อร่อยมาก à-rɔ̀ɔi-mâak\n＝ 아주 맛있어요';

  @override
  String get loadTip_aroi_point => '가게 사람들이 무척 좋아한다';

  @override
  String get loadTip_khothot_head => '\'죄송합니다\'는 사람을 부를 때도 쓴다';

  @override
  String get loadTip_khothot_thai => 'ขอโทษ khɔ̌ɔ-thôot';

  @override
  String get loadTip_khothot_point => '사과・사람을 부를 때・앞을 지나갈 때';

  @override
  String get loadTip_chaiMai_head => '\'네\'는 동사로 대답';

  @override
  String get loadTip_chaiMai_thai => 'ไปไหม pai-mǎi ＝ 갈래?\n→ ไป pai ＝ 가';

  @override
  String get loadTip_chaiMai_point => '\'네\' 대신 동사를 반복한다';

  @override
  String get loadTip_maiEkTho_head => '같은 기호 ◌้ 라도 소리가 다르다';

  @override
  String get loadTip_maiEkTho_thai => 'บ้าน bâan (내려감) 집\nน้ำ náam (높음) 물';

  @override
  String get loadTip_maiEkTho_point => '어느 글자에 붙느냐로 내려가는 소리도, 높은 소리도 된다';

  @override
  String get loadTip_eating_head => '태국 음식 먹는 법';

  @override
  String get loadTip_eating_thai => 'ช้อน chɔ́ɔn 숟가락\nส้อม sɔ̂ɔm 포크';

  @override
  String get loadTip_eating_point => '숟가락으로 먹고, 포크는 모으기만';

  @override
  String get loadTip_temple_head => '절에서의 매너';

  @override
  String get loadTip_temple_thai => 'วัด wát ＝ 절';

  @override
  String get loadTip_temple_point => '신발 벗기・어깨와 무릎 가리기';

  @override
  String get loadTip_songkran_head => '태국의 설날은 4월';

  @override
  String get loadTip_songkran_thai => 'สงกรานต์ sǒng-kraan';

  @override
  String get loadTip_songkran_point => '4월 13~15일, 물을 뿌리며 축하';

  @override
  String get loadTip_loyKrathong_head => '등불 띄우기 \'로이끄라통\'';

  @override
  String get loadTip_loyKrathong_thai => 'ลอยกระทง lɔɔi-krà-thong';

  @override
  String get loadTip_loyKrathong_point => '보름달 밤, 강에 등불을 띄운다';

  @override
  String get loadTip_cluster_head => '자음 두 개를 한 번에';

  @override
  String get loadTip_cluster_thai => 'ปลา plaa 생선\nกรุง krung 수도';

  @override
  String get loadTip_cluster_point => '\'푸・라\'로 나누지 않고 한 번에';

  @override
  String get loadTip_ueaVowel_head => '까다로운 모음';

  @override
  String get loadTip_ueaVowel_thai => 'เรือ rʉʉa ＝ 배';

  @override
  String get loadTip_ueaVowel_point => '\'이\' 입 모양으로 \'으\'→\'아\'';

  @override
  String get loadTip_tha_head => '\'그녀\'와 \'너\'가 같은 단어';

  @override
  String get loadTip_tha_thai => 'เธอ thəə';

  @override
  String get loadTip_tha_point => '노래와 드라마에 정말 자주 나온다';

  @override
  String get loadTip_555_head => '\'ㅋㅋㅋ\'는 555';

  @override
  String get loadTip_555_thai => 'ห้า hâa ＝ 5';

  @override
  String get loadTip_555_point => '5의 발음이 웃음소리와 같다';

  @override
  String get loadTip_maiYamok_head => '\'한 번 더\' 기호';

  @override
  String get loadTip_maiYamok_thai => 'เด็กๆ dèk-dèk ＝ 아이들';

  @override
  String get loadTip_maiYamok_point => 'ๆ 는 앞 단어를 반복해 읽는다';

  @override
  String get loadTip_noSpaces_head => '단어 사이에 띄어쓰기가 없다';

  @override
  String get loadTip_noSpaces_thai => 'กินข้าวผัด kin-khâaw-phàt\n＝ 볶음밥을 먹다';

  @override
  String get loadTip_noSpaces_point => '띄어쓰기는 문장 구분에 쓴다';

  @override
  String get loadTip_finalR_head => '끝의 ร・ล 은 n';

  @override
  String get loadTip_finalR_thai => 'อาหาร aa-hǎan ＝ 음식';

  @override
  String get loadTip_finalR_point => '앞에선 r・l, 끝에선 n';

  @override
  String get loadTip_fourS_head => '\'s\' 글자는 4개';

  @override
  String get loadTip_fourS_thai => 'ส ซ ศ ษ';

  @override
  String get loadTip_fourS_point => '모두 s, ศ・ษ 는 산스크리트어 유래';

  @override
  String get loadTip_krengJai_head => '태국인이 소중히 여기는 마음';

  @override
  String get loadTip_krengJai_thai => 'เกรงใจ kreeng-jai';

  @override
  String get loadTip_krengJai_point => '남에게 폐를 끼치지 않으려는 마음';

  @override
  String get loadTip_paiNaiMaa_head => '\'어디 갔다 와?\'는 인사';

  @override
  String get loadTip_paiNaiMaa_thai => 'ไปไหนมา pai-nǎi-maa';

  @override
  String get loadTip_paiNaiMaa_point =>
      '대답은 ไปธุระมา pai-thú-rá-maa (\'볼일 좀\')면 OK';

  @override
  String get loadTip_diao_head => '\'잠깐만\'도 \'금방\'도';

  @override
  String get loadTip_diao_thai =>
      'เดี๋ยวก่อน dǐiaw-kɔ̀ɔn ＝ 잠깐만\nเดี๋ยวมา dǐiaw-maa ＝ 금방 올게';

  @override
  String get loadTip_diao_point => 'เดี๋ยว dǐiaw 는 뒤에 오는 말로 뜻이 바뀐다';

  @override
  String get loadTip_nickname_head => '거의 모두 별명이 있다';

  @override
  String get loadTip_nickname_thai => 'ชื่อเล่น chʉ̂ʉ-lên ＝ 별명';

  @override
  String get loadTip_nickname_point => '본명이 길어서 \'새우\' 같은 짧은 별명으로 부른다';

  @override
  String get loadTip_buddhistYear_head => '태국의 연도는 서기＋543';

  @override
  String get loadTip_buddhistYear_thai => 'พ.ศ. phɔɔ sɔ̌ɔ ＝ 불기';

  @override
  String get loadTip_buddhistYear_point => '2026년은 불기 2569년';

  @override
  String get loadTip_thaiTime_head => '시각은 시간대마다 말이 다르다';

  @override
  String get loadTip_thaiTime_thai => 'สองทุ่ม sɔ̌ɔng-thûm ＝ 밤 8시';

  @override
  String get loadTip_thaiTime_point => '저녁 7시를 1로 센다 (ทุ่ม thûm)';

  @override
  String get loadTip_rue_head => '태국 자음 44자에 들지 않는 글자';

  @override
  String get loadTip_rue_thai => 'ฤดู rʉ́-duu ＝ 계절';

  @override
  String get loadTip_rue_point => 'ฤ 는 모음 취급, 산스크리트어 유래';

  @override
  String get loadTip_oAng_head => '모음으로 시작하는 말은 อ 부터 쓴다';

  @override
  String get loadTip_oAng_thai => 'อ่าน àan ＝ 읽다';

  @override
  String get loadTip_oAng_point => 'อ 는 읽지 않고 모음을 올리는 받침대';

  @override
  String get loadTip_similarLetters_head => '조금만 달라도 다른 글자';

  @override
  String get loadTip_similarLetters_thai => 'ด d ／ ต t\nบ b ／ ป p';

  @override
  String get loadTip_similarLetters_point => 'ป 는 세로선이 위로 튀어나온다';

  @override
  String get loadTip_hoNam_head => '읽지 않는 ห 로 음 높이가 바뀐다';

  @override
  String get loadTip_hoNam_thai => 'มา maa 오다\nหมา mǎa 개';

  @override
  String get loadTip_hoNam_point => 'มา maa 는 평평, หมา mǎa 는 낮게 시작해 올린다';

  @override
  String get loadTip_oNam_head => '읽지 않는 อ 는 4단어뿐';

  @override
  String get loadTip_oNam_thai => 'อยาก yàak ＝ ~하고 싶다';

  @override
  String get loadTip_oNam_point =>
      'อยู่ yùu・อย่า yàa・อย่าง yàang・อยาก yàak 의 4개';

  @override
  String get loadTip_sabaai_head => '\'잘 지내\'도 \'편하다\'도 같은 말';

  @override
  String get loadTip_sabaai_thai => 'สบายดีไหม sà-baai-dii-mǎi\n＝ 잘 지내?';

  @override
  String get loadTip_sabaai_point => 'สบาย sà-baai 만 쓰면 \'편하다・쾌적하다\'';

  @override
  String get loadTip_jaiWords_head => '\'마음\'으로 된 말이 많다';

  @override
  String get loadTip_jaiWords_thai => 'ใจเย็น jai-yen ＝ 침착한';

  @override
  String get loadTip_jaiWords_point => 'ใจเย็นๆ jai-yen-yen ＝ 진정해';

  @override
  String get loadTip_na_head => '문장 끝 한마디로 부드럽게';

  @override
  String get loadTip_na_thai => 'ขอบคุณนะ khɔ̀ɔp-khun-ná\n＝ 고마워';

  @override
  String get loadTip_na_point => '다정한 느낌을 더한다';

  @override
  String get loadTip_khrapReply_head => '어미만으로 \'네\'가 된다';

  @override
  String get loadTip_khrapReply_thai => 'ครับ khráp／ค่ะ khâ';

  @override
  String get loadTip_khrapReply_point => '부를 때 대답이나 맞장구로';

  @override
  String get loadTip_jaa_head => '\'네\'를 편하게 말하면 จ้า jâa';

  @override
  String get loadTip_jaa_thai => 'ครับ khráp／ค่ะ khâ 네 (정중)\nจ้า jâa 네~ (편하게)';

  @override
  String get loadTip_jaa_point => 'ขอบคุณจ้า khɔ̀ɔp-khun-jâa ＝ 고마워~';

  @override
  String get loadTip_phiNong_head => '모르는 사람도 \'형・언니\'라 부른다';

  @override
  String get loadTip_phiNong_thai => 'พี่ phîi 손위\nน้อง nɔ́ɔng 손아래';

  @override
  String get loadTip_phiNong_point => '이름 앞에도 붙인다';

  @override
  String get loadTip_baht_head => '돈은 바트와 사땅';

  @override
  String get loadTip_baht_thai => 'บาท bàat ＝ 바트';

  @override
  String get loadTip_baht_point => '100사땅＝1바트';

  @override
  String get loadTip_order_head => '노점에서 \'곱빼기\'';

  @override
  String get loadTip_order_thai => 'พิเศษ phí-sèet ＝ 특별';

  @override
  String get loadTip_order_point => '요리 이름 뒤에 붙이면 곱빼기(추가 요금)';

  @override
  String get loadTip_khaiDao_head => '\'계란 프라이도 주세요\'는 เอาไข่ดาวด้วย';

  @override
  String get loadTip_khaiDao_thai =>
      'เอาไข่ดาวด้วย ao khài daao dûai ＝ 계란 프라이도 주세요';

  @override
  String get loadTip_khaiDao_point => '문장 끝 ด้วย로 \'~도\'';

  @override
  String get loadTip_klapBaan_head => '\'포장\'은 เอากลับบ้าน';

  @override
  String get loadTip_klapBaan_thai =>
      'เอากลับบ้าน ao klàp bâan ＝ 포장\nกินที่นี่ kin thîi nîi ＝ 여기서 먹을게요';

  @override
  String get loadTip_klapBaan_point => '직역은 \'집에 가져가다\'';

  @override
  String get loadTip_dayColors_head => '요일마다 색이 있다';

  @override
  String get loadTip_dayColors_thai => 'สีเหลือง sǐi-lʉ̌ʉang ＝ 노랑(월요일)';

  @override
  String get loadTip_dayColors_point => '국왕이 월요일생이라 노란색은 왕실의 색';

  @override
  String get loadTip_tuktuk_head => '타기 전에 요금 확인';

  @override
  String get loadTip_tuktuk_thai => 'ไป…เท่าไหร่ pai … thâw-rài\n＝ ~까지 얼마예요?';

  @override
  String get loadTip_tuktuk_point => '뚝뚝은 기본적으로 미터기가 없다';

  @override
  String get loadTip_penCan_head => '\'할 줄 안다\'는 동사 뒤에 เป็น pen';

  @override
  String get loadTip_penCan_thai => 'ทำอาหารเป็น tham-aa-hǎan-pen ＝ 요리할 줄 안다';

  @override
  String get loadTip_penCan_point => '배워서 익힌 능력';

  @override
  String get loadTip_thamPen_head => '\'~인 척\'은 ทำเป็น tham-pen';

  @override
  String get loadTip_thamPen_thai => 'ทำเป็นไม่รู้ tham-pen-mâi-rúu ＝ 모르는 척';

  @override
  String get loadTip_thamPen_point => 'ทำเป็น＋상태＝척';

  @override
  String get loadTip_klai_head => '\'가깝다\'는 내리고 \'멀다\'는 평평';

  @override
  String get loadTip_klai_thai => 'ใกล้ klâi (내려감) 가깝다\nไกล klai (평평) 멀다';

  @override
  String get loadTip_klai_point => '내리느냐 평평하냐로 뜻이 반대가 된다';

  @override
  String get loadTip_khaaw_head => '\'카오\'는 음 높이로 세 가지';

  @override
  String get loadTip_khaaw_thai => 'ข้าว khâaw (내려감) 밥\nขาว khǎaw (올라감) 하얗다';

  @override
  String get loadTip_khaaw_point => 'ข่าว khàaw (낮음) 는 \'뉴스\'';

  @override
  String get loadTip_suea_head => '\'옷\'은 내리고 \'호랑이\'는 올린다';

  @override
  String get loadTip_suea_thai => 'เสื้อ sʉ̂ʉa (내려감) 옷\nเสือ sʉ̌ʉa (올라감) 호랑이';

  @override
  String get loadTip_suea_point => '내리느냐 올리느냐로 뜻이 바뀐다';

  @override
  String get loadTip_maiMai_head => '잰말놀이 \'마이×5\'';

  @override
  String get loadTip_maiMai_thai => 'ไม้ใหม่ไม่ไหม้ไหม\nmái-mài-mâi-mâi-mǎi';

  @override
  String get loadTip_maiMai_point => '새 나무는 안 타?';

  @override
  String get loadTip_puu_head => '\'게\'와 \'할아버지\'';

  @override
  String get loadTip_puu_thai => 'ปู puu (평평) 게\nปู่ pùu (낮음) 할아버지';

  @override
  String get loadTip_puu_point => '평평하면 게, 낮으면 할아버지';

  @override
  String get loadTip_paa_head => '\'빠\'는 음 높이로 세 가지';

  @override
  String get loadTip_paa_thai =>
      'ปา paa (평평) 던지다\nป่า pàa (낮음) 숲\nป้า pâa (내려감) 아주머니';

  @override
  String get loadTip_paa_point => '평평・낮음・내려감으로 뜻이 바뀐다';

  @override
  String get loadTip_checkBin_head => '가게에서 \'계산이요\'';

  @override
  String get loadTip_checkBin_thai => 'เช็คบิล chék-bin';

  @override
  String get loadTip_checkBin_point => '노점이라면 เก็บเงินด้วย kèp-ngən-dûuai';

  @override
  String get loadTip_maiPhet_head => '\'맵기\' 주문하는 법';

  @override
  String get loadTip_maiPhet_thai => 'ไม่เผ็ด mâi-phèt ＝ 안 맵게';

  @override
  String get loadTip_maiPhet_point => '태국의 \'조금 맵게\'는 외국인에게 꽤 매울 수 있다';

  @override
  String get loadTip_hongNaam_head => '여행에서 가장 유용한 말';

  @override
  String get loadTip_hongNaam_thai =>
      'ห้องน้ำอยู่ที่ไหน hɔ̂ɔng-náam-yùu-thîi-nǎi\n＝ 화장실 어디예요?';

  @override
  String get loadTip_hongNaam_point => 'ห้องน้ำ hɔ̂ɔng-náam 은 \'물의 방\'';

  @override
  String get loadTip_araiKorDai_head => '\'아무거나 괜찮아\' 만들기';

  @override
  String get loadTip_araiKorDai_thai => 'อะไรก็ได้ à-rai-kɔ̂ɔ-dâi\n＝ 아무거나 괜찮아';

  @override
  String get loadTip_araiKorDai_point => '의문사＋ก็ได้ kɔ̂ɔ-dâi 로 \'~든 괜찮아\'';

  @override
  String get loadTip_suuSuu_head => '\'힘내!\'';

  @override
  String get loadTip_suuSuu_thai => 'สู้ๆ sûu-sûu';

  @override
  String get loadTip_suuSuu_point => 'สู้ sûu 는 \'싸우다\'';

  @override
  String get loadTip_keng_head => '\'대단해! 잘한다!\'';

  @override
  String get loadTip_keng_thai => 'เก่งจัง kèng-jang ＝ 대단하다';

  @override
  String get loadTip_keng_point => '대답은 ยังไม่เก่ง yang-mâi-kèng(아직 멀었어요)';

  @override
  String get loadTip_khitThueng_head => '\'보고 싶어\', \'그리워\'';

  @override
  String get loadTip_khitThueng_thai => 'คิดถึงนะ khít-thʉ̌ng-ná\n＝ 보고 싶어';

  @override
  String get loadTip_khitThueng_point => '가족에게도 태국 음식에도 쓴다';

  @override
  String get loadTip_yinDii_head => '\'처음 뵙겠습니다\'';

  @override
  String get loadTip_yinDii_thai =>
      'ยินดีที่ได้รู้จัก\nyin-dii-thîi-dâi-rúu-jàk';

  @override
  String get loadTip_yinDii_point => '직역은 \'알게 되어 기쁘다\'';

  @override
  String get loadTip_naam_head => 'น้ำ(물)는 \'즙・소스\'에도 쓴다';

  @override
  String get loadTip_naam_thai => 'น้ำปลา náam-plaa ＝ 피시 소스';

  @override
  String get loadTip_naam_point => '직역은 \'생선의 물\'';

  @override
  String get loadTip_khaawPhat_head => '요리 이름은 순서로 읽힌다';

  @override
  String get loadTip_khaawPhat_thai => 'ข้าวผัดกุ้ง khâaw-phàt-kûng\n＝ 새우 볶음밥';

  @override
  String get loadTip_khaawPhat_point => '주재료→조리법→건더기 순';

  @override
  String get loadTip_yiiSip_head => '20만 \'2\'를 다르게 말한다';

  @override
  String get loadTip_yiiSip_thai => 'ยี่สิบ yîi-sìp ＝ 20';

  @override
  String get loadTip_yiiSip_point => '20대의 2는 สอง sɔ̌ɔng 이 아니라 ยี่ yîi';

  @override
  String get loadTip_bigNumbers_head => '\'십만\' 단위가 있다';

  @override
  String get loadTip_bigNumbers_thai => 'แสน sɛ̌ɛn ＝ 10만';

  @override
  String get loadTip_bigNumbers_point => '가격이나 집세에서 자주 본다';

  @override
  String get loadTip_kiiMoong_head => '\'몇 시?\'와 \'몇 시간?\'';

  @override
  String get loadTip_kiiMoong_thai =>
      'กี่โมง kìi-moong 몇 시?\nกี่ชั่วโมง kìi-chûua-moong 몇 시간?';

  @override
  String get loadTip_kiiMoong_point => '한 단어 차이로 뜻이 바뀐다';

  @override
  String get loadTip_farang_head => '\'서양인\'도 \'구아바\'도';

  @override
  String get loadTip_farang_thai => 'ฝรั่ง fà-ràng';

  @override
  String get loadTip_farang_point =>
      '외국에서 온 과일이라 같은 이름이 됐다\n감자는 มันฝรั่ง(서양 덩이뿌리)';

  @override
  String get loadTip_fin_head => '덕질할 때 쓰는 말';

  @override
  String get loadTip_fin_thai => 'ฟินมาก fin-mâak ＝ 너무 좋아';

  @override
  String get loadTip_fin_point => '행복이 가득한 기분';

  @override
  String get loadTip_pang_head => 'SNS에서 자주 보는 말';

  @override
  String get loadTip_pang_thai => 'ปังมาก pang-mâak ＝ 완전 대박';

  @override
  String get loadTip_pang_point => '옷・노래・드라마가 대박일 때';

  @override
  String get loadTip_chill_head => 'chill 은 태국어로 \'친\'';

  @override
  String get loadTip_chill_thai => 'ชิลๆ chin-chin ＝ 느긋하게';

  @override
  String get loadTip_chill_point => '끝의 ล 은 n 으로 읽는다';

  @override
  String get loadTip_thee_head => '\'붓다\'와 \'바람맞히다\'';

  @override
  String get loadTip_thee_thai => 'โดนเท doon-thee\n＝ 바람맞았다';

  @override
  String get loadTip_thee_point => 'เท thee 는 \'붓다・버리다\'. 약속을 버렸다는 뜻';

  @override
  String get loadTip_faen_head => '태국어로 \'애인\'';

  @override
  String get loadTip_faen_thai => 'แฟน fɛɛn ＝ 애인';

  @override
  String get loadTip_faen_point => '영어 fan 에서 온 말';

  @override
  String get loadTip_headFeet_head => '\'머리\'와 \'발\' 조심';

  @override
  String get loadTip_headFeet_thai => 'หัว hǔua 머리\nเท้า tháw 발';

  @override
  String get loadTip_headFeet_point => '머리는 신성, 발은 낮은 것. 쓰다듬지도 가리키지도 않기';

  @override
  String get loadTip_seasons_head => '계절은 대부분 지역에서 3개';

  @override
  String get loadTip_seasons_thai => 'หน้าฝน nâa-fǒn ＝ 우기';

  @override
  String get loadTip_seasons_point => '더운 철・우기・선선한 철';

  @override
  String get loadTip_convenience_head => '편의점 계산대에서 듣는 말';

  @override
  String get loadTip_convenience_thai => 'รับถุงไหม ráp-thǔng-mǎi\n＝ 봉투 필요하세요?';

  @override
  String get loadTip_convenience_point => 'เอา aw(필요해요)／ไม่เอา mâi-aw(괜찮아요)';

  @override
  String get loadTip_khopJai_head => '손아랫사람에게 \'고마워\'';

  @override
  String get loadTip_khopJai_thai => 'ขอบใจ khɔ̀ɔp-jai';

  @override
  String get loadTip_khopJai_point => '헷갈리면 ขอบคุณ khɔ̀ɔp-khun';

  @override
  String get loadTip_paaLung_head => '모르는 연장자도 \'아주머니・아저씨\'';

  @override
  String get loadTip_paaLung_thai => 'ป้า pâa 연상 여성\nลุง lung 연상 남성';

  @override
  String get loadTip_paaLung_point => '노점 주인에게도 자주 쓴다';

  @override
  String get loadTip_rorHan_head => 'รร 은 \'a\' 또는 \'an\'으로 읽는다';

  @override
  String get loadTip_rorHan_thai => 'กรรม kam 업(카르마)\nกรรไกร kan-krai 가위';

  @override
  String get loadTip_rorHan_point => '바로 뒤에 자음 있음→a／없으면 an';

  @override
  String get loadTip_weddingCongrats_head => '결혼식에서 \'행복하세요\'';

  @override
  String get loadTip_weddingCongrats_thai =>
      'ขอให้มีความสุขนะ khɔ̌ɔ-hâi-mii-khwaam-sùk-ná\n＝ 행복하세요';

  @override
  String get loadTip_weddingCongrats_point => 'ขอให้ khɔ̌ɔ-hâi＋소원으로 \'~하기를\'';

  @override
  String get loadTip_condolence_head => '장례식에서 유족에게 건네는 말';

  @override
  String get loadTip_condolence_thai =>
      'เสียใจด้วยนะ sǐia-jai-dûuai-ná\n＝ 위로를 전해요';

  @override
  String get loadTip_condolence_point => '친한 사이라면 이걸로 충분하다';

  @override
  String get loadTip_babyNaaKliat_head => '아기를 반대말로 칭찬한다';

  @override
  String get loadTip_babyNaaKliat_thai =>
      'น่าเกลียดน่าชัง\nnâa-klìiat-nâa-chang';

  @override
  String get loadTip_babyNaaKliat_point => '칭찬하면 악령이 데려간다는 속설에서';

  @override
  String get loadTip_elderBlessing_head => '윗사람 생일에 드리는 말';

  @override
  String get loadTip_elderBlessing_thai =>
      'ขอให้อายุยืน khɔ̌ɔ-hâi-aa-yú-yʉʉn\n＝ 오래오래 사세요';

  @override
  String get loadTip_elderBlessing_point =>
      '이어서 ขอให้แข็งแรง khɔ̌ɔ-hâi-khɛ̌ng-rɛɛng ＝ 건강하세요';

  @override
  String get loadTip_newHouse_head => '집들이 한마디';

  @override
  String get loadTip_newHouse_thai =>
      'อยู่เย็นเป็นสุข yùu-yen-pen-sùk\n＝ 평온하고 행복하게';

  @override
  String get loadTip_newHouse_point => '더운 나라라서 \'시원하다\'가 \'평온・평화\'의 뜻으로';

  @override
  String get loadTip_anumodana_head => '공덕을 함께 기뻐하는 말';

  @override
  String get loadTip_anumodana_thai =>
      'อนุโมทนาด้วยนะ à-nú-moo-thá-naa dûai ná ＝ 그 공덕을 함께 기뻐해요';

  @override
  String get loadTip_anumodana_point => '친구의 출가나 시주 소식을 들으면';

  @override
  String get loadTip_saathu_head => '\'아멘\' 같은 태국어 한마디';

  @override
  String get loadTip_saathu_thai => 'สาธุ sǎa-thú ＝ 훌륭합니다(선재)';

  @override
  String get loadTip_saathu_point => '독경이나 축복 끝에 합장하며';

  @override
  String get loadTip_diaoSuay_head => '\'곧 예뻐질 거야\'는 협박';

  @override
  String get loadTip_diaoSuay_thai => 'เดี๋ยวก็สวยหรอก dǐao kɔ̂ɔ sǔai rɔ̀ɔk';

  @override
  String get loadTip_diaoSuay_point => '구어의 สวย는 \'혼나다\'라는 뜻도 있어 \'두고 봐\'가 된다';

  @override
  String get loadTip_mot_head => 'หมด은 \'전부\'도 \'다하다\'도';

  @override
  String get loadTip_mot_thai => 'รักหมดใจ 온 마음으로 사랑해\nหมดใจ 정이 다 떨어지다';

  @override
  String get loadTip_mot_point => 'รัก이 앞에 붙으면 \'온 마음\', 혼자면 \'마음이 바닥남\'';

  @override
  String get loadTip_maiAo_head => '\'고수 빼 주세요\'는 \'고수 안 원해\'';

  @override
  String get loadTip_maiAo_thai => 'ไม่เอาผักชี mâi ao phàk-chii 고수 빼 주세요';

  @override
  String get loadTip_maiAo_point => 'ไม่เอา는 \'됐어\'・\'하지 마\'에도 쓴다';

  @override
  String get loadTip_khaoTone_head => 'เขา(그/그녀)는 회화에서 성조가 바뀐다';

  @override
  String get loadTip_khaoTone_thai => '사전: khǎw(상승)／회화: kháw(고)';

  @override
  String get loadTip_khaoTone_point => 'SNS에서는 소리대로 เค้า라고 쓰기도';

  @override
  String get loadTip_leiSo_head => '\'비가 와서 안 가\'는 \'나 그래서 안 가\'';

  @override
  String get loadTip_leiSo_thai =>
      'ฝนตก ผมเลยไม่ไป fǒn tòk phǒm ləəi mâi pai\n＝ 비가 와서 나는 안 가';

  @override
  String get loadTip_leiSo_point => '\'그래서\'의 เลย는 주어 뒤, 동사 앞';

  @override
  String get loadTip_kooLei_head => '회화의 \'그래서\'는 ก็เลย kɔ̂ɔ ləəi';

  @override
  String get loadTip_kooLei_thai =>
      'ฝนตก ก็เลยไม่ไป fǒn tòk kɔ̂ɔ ləəi mâi pai\n＝ 비가 와서 안 가';

  @override
  String get loadTip_kooLei_point => '주어가 있어도 없어도 쓸 수 있어요';

  @override
  String get loadTip_phro_head => '이유를 뒤에 말하면 เพราะ phrɔ́';

  @override
  String get loadTip_phro_thai =>
      'ไม่ไปเพราะฝนตก mâi pai phrɔ́ fǒn tòk\n＝ 비가 와서 안 가';

  @override
  String get loadTip_phro_point => '결과를 먼저, 이유는 เพราะ 뒤에';

  @override
  String get loadTip_daiLeei_head => '부탁받았을 때 \'물론이지!\'';

  @override
  String get loadTip_daiLeei_thai => 'ได้เลย dâai ləəi ＝ 물론! 얼마든지!';

  @override
  String get loadTip_daiLeei_point => 'ได้ 만으로는 \'그래\'. เลย를 붙이면 흔쾌히';

  @override
  String get loadTip_leiInvite_head => '\'어서 ~해\'는 동사＋เลย';

  @override
  String get loadTip_leiInvite_thai =>
      'กินเลย kin ləəi ＝ 어서 먹어\nนั่งเลย nâng ləəi ＝ 어서 앉아';

  @override
  String get loadTip_leiInvite_point => '\'사양하지 마\'라는 느낌';

  @override
  String get loadTip_leiPass_head => '택시에서 \'지나쳤어요!\'';

  @override
  String get loadTip_leiPass_thai => 'เลยแล้ว ləəi lɛ́ɛw ＝ 벌써 지났어요';

  @override
  String get loadTip_leiPass_point => '동사 เลย는 \'지나치다\'';

  @override
  String get loadTip_leiTaamLeei_head => '\'뭐, 어때\'라는 태국어';

  @override
  String get loadTip_leiTaamLeei_thai => 'เลยตามเลย ləəi taam ləəi ＝ 흘러가는 대로';

  @override
  String get loadTip_leiTaamLeei_point => '계획이 어긋나도 그대로 가자는 말';

  @override
  String get loadTip_meToo_head => '\'나도 갈래\'는 두 가지';

  @override
  String get loadTip_meToo_thai =>
      'ผมก็ไป phǒm kɔ̂ɔ pai\nผมไปด้วย phǒm pai dûai';

  @override
  String get loadTip_meToo_point => 'ก็는 주어 뒤, ด้วย는 문장 끝';

  @override
  String get loadTip_korDai_head => 'ก็가 붙으면 \'좋아\'가 \'뭐, 그러든가\'';

  @override
  String get loadTip_korDai_thai =>
      'ได้เลย dâai ləəi ＝ 물론!\nก็ได้ kɔ̂ɔ dâai ＝ 뭐, 그래';

  @override
  String get loadTip_korDai_point => 'ก็ได้는 마지못해 하는 대답';

  @override
  String get loadTip_duayKan_head => '\'함께\'는 ด้วยกัน dûai kan';

  @override
  String get loadTip_duayKan_thai => 'ไปด้วยกัน pai dûai kan ＝ 같이 가자';

  @override
  String get loadTip_duayKan_point => '동사 뒤에 ด้วยกัน';

  @override
  String get loadTip_duayWith_head => '도구의 \'~로\'는 ด้วย dûai';

  @override
  String get loadTip_duayWith_thai => 'กินด้วยมือ kin dûai mʉʉ ＝ 손으로 먹다';

  @override
  String get loadTip_duayWith_point => '명사 앞에 오면 도구・수단';

  @override
  String get loadTip_duayPlease_head => '\'도와주세요!\'는 ช่วยด้วย';

  @override
  String get loadTip_duayPlease_thai => 'ช่วยด้วย chûai dûai ＝ 도와주세요!';

  @override
  String get loadTip_duayPlease_point => '문장 끝 ด้วย는 \'부탁해요\'의 느낌';

  @override
  String get loadTip_thaaKor_head => '\'만약 ~하면\'은 ถ้า … ก็ …';

  @override
  String get loadTip_thaaKor_thai =>
      'ถ้าฝนตก ก็ไม่ไป thâa fǒn tòk kɔ̂ɔ mâi pai\n＝ 비가 오면 안 가';

  @override
  String get loadTip_thaaKor_point => 'ก็는 생략해도 통한다';

  @override
  String get loadTip_korExcuse_head => '변명할 때 \'그치만~\'은 문장 앞 ก็';

  @override
  String get loadTip_korExcuse_thai =>
      'ก็ไม่รู้นี่ kɔ̂ɔ mâi rúu nîi ＝ 그치만 몰랐는걸';

  @override
  String get loadTip_korExcuse_point => '회화에서 자주 쓰는 가벼운 말대꾸';

  @override
  String get loadTip_hai_head => '\'주다\'는 ให้ hâi';

  @override
  String get loadTip_hai_thai => 'ให้ของขวัญ hâi khɔ̌ɔng-khwǎn ＝ 선물을 주다';

  @override
  String get loadTip_hai_point => '물건 앞의 ให้는 \'주다\'';

  @override
  String get loadTip_haiLet_head => '\'~하게 하다/~하게 해 주다\'는 ให้ hâi＋사람＋동사';

  @override
  String get loadTip_haiLet_thai => 'ให้เขาไป hâi khǎw pai ＝ 그를 가게 하다';

  @override
  String get loadTip_haiLet_point => '사람＋동사 앞에 ให้';

  @override
  String get loadTip_haiFor_head => '\'~해 주다\'는 동사 뒤에 ให้ hâi';

  @override
  String get loadTip_haiFor_thai => 'ซื้อให้แม่ sʉ́ʉ hâi mɛ̂ɛ ＝ 엄마에게 사 주다';

  @override
  String get loadTip_haiFor_point => '동사 뒤에 오면 \'~해 주다\'';

  @override
  String get loadTip_laewKan_head => '\'그럼 ~로 하자\'는 문장 끝 แล้วกัน';

  @override
  String get loadTip_laewKan_thai =>
      'เอาอันนี้แล้วกัน ao an-níi lɛ́ɛw kan ＝ 그럼 이걸로 할게';

  @override
  String get loadTip_laewKan_point => '망설이다가 정할 때 쓰는 말';

  @override
  String get loadTip_penAs_head => '\'~로서\'는 เป็น pen';

  @override
  String get loadTip_penAs_thai =>
      'ทำงานเป็นครู tham-ngaan pen khruu ＝ 선생님으로 일하다';

  @override
  String get loadTip_penAs_point => '명사 앞의 เป็น pen 은 \'~로서\'';

  @override
  String get loadTip_penInto_head => '\'바트로 환전하다\'의 \'~로\'는 เป็น pen';

  @override
  String get loadTip_penInto_thai =>
      'แลกเงินเป็นบาท lɛ̂ɛk ngən pen bàat ＝ 돈을 바트로 환전하다';

  @override
  String get loadTip_penInto_point => '다른 것으로 바뀔 때의 \'~로\'';

  @override
  String get loadTip_paiToo_head => '\'너무 비싸다\'는 แพงไป phɛɛng pai';

  @override
  String get loadTip_paiToo_thai =>
      'แพงไป phɛɛng pai ＝ 너무 비싸다\nเผ็ดไป phèt pai ＝ 너무 맵다';

  @override
  String get loadTip_paiToo_point => '형용사 뒤의 ไป pai 는 \'가다\'가 아니라 \'너무 ~하다\'';

  @override
  String get loadTip_paiGone_head => '\'없어져 버렸다\'는 หายไป hǎai pai';

  @override
  String get loadTip_paiGone_thai => 'หายไป hǎai pai ＝ 없어져 버렸다';

  @override
  String get loadTip_paiGone_point => '동사 뒤의 ไป pai 는 멀어지거나 사라지는 느낌';

  @override
  String get loadTip_khuen_head => '\'살쪘다\' \'좋아졌다\'는 ขึ้น khʉ̂n';

  @override
  String get loadTip_khuen_thai =>
      'อ้วนขึ้น ûan khʉ̂n ＝ (전보다) 살쪘다\nดีขึ้น dii khʉ̂n ＝ 좋아졌다';

  @override
  String get loadTip_khuen_point => '형용사 뒤의 ขึ้น khʉ̂n(오르다)은 전보다 늘어난 것';

  @override
  String get loadTip_long_head => '\'살 빠졌다\' \'싸졌다\'는 ลง long';

  @override
  String get loadTip_long_thai =>
      'ผอมลง phɔ̌ɔm long ＝ (전보다) 살 빠졌다\nถูกลง thùuk long ＝ 싸졌다';

  @override
  String get loadTip_long_point => '형용사 뒤의 ลง long(내려가다)은 전보다 줄어든 것';

  @override
  String get loadTip_waiKeep_head => '\'~해 두다\'는 ไว้ wái';

  @override
  String get loadTip_waiKeep_thai =>
      'จองไว้ jɔɔng wái ＝ 예약해 두다\nจำไว้ jam wái ＝ 기억해 두다';

  @override
  String get loadTip_waiKeep_point =>
      '동사 뒤의 ไว้ wái(두다)는 나중을 위해 해 두거나 그대로 두는 것';

  @override
  String get loadTip_taeOnly_head => '\'~만 하다\'는 แต่ tɛ̀ɛ(\'그런데\'와 같은 말)';

  @override
  String get loadTip_taeOnly_thai =>
      'กินแต่ขนม kin tɛ̀ɛ khanǒm ＝ 과자만 먹다\nเล่นแต่มือถือ lên tɛ̀ɛ mʉʉ-thʉ̌ʉ ＝ 휴대폰만 하다';

  @override
  String get loadTip_taeOnly_point =>
      '동사 뒤의 แต่ tɛ̀ɛ 는 \'그런데\'가 아니라 \'~만\'. 문맥에 따라 조금 어이없어하는 느낌';

  @override
  String get loadTip_tang_head => '\'3시간이나!\'의 \'~이나\'는 ตั้ง tâng';

  @override
  String get loadTip_tang_thai =>
      'รอตั้งสามชั่วโมง rɔɔ tâng sǎam chûa-moong ＝ 3시간이나 기다렸다\nตั้งพันบาท tâng phan bàat ＝ 1000바트나!';

  @override
  String get loadTip_tang_point => '숫자 앞의 ตั้ง tâng 은 \'많다!\'는 놀람';

  @override
  String get loadTip_eengOnly_head => '\'겨우 ~\'는 숫자 뒤에 เอง eeng';

  @override
  String get loadTip_eengOnly_thai =>
      'ร้อยบาทเอง rɔ́ɔi bàat eeng ＝ 겨우 100바트\nห้านาทีเอง hâa naa-thii eeng ＝ 겨우 5분';

  @override
  String get loadTip_eengOnly_point => 'ตั้ง tâng(~이나)의 반대로 \'적다\'는 느낌';

  @override
  String get loadTip_khae_head => '\'~만\'은 숫자・양 앞에 แค่ khɛ̂ɛ';

  @override
  String get loadTip_khae_thai => 'แค่ห้านาที khɛ̂ɛ hâa naa-thii ＝ 5분만';

  @override
  String get loadTip_khae_point => '숫자나 양 앞에 놓는 말';

  @override
  String get loadTip_eengSelf_head => '\'스스로 ~하다\'는 동사 뒤에 เอง eeng';

  @override
  String get loadTip_eengSelf_thai =>
      'ทำเอง tham eeng ＝ 직접 만들다\nไปเองได้ pai eeng dâai ＝ 혼자 갈 수 있다';

  @override
  String get loadTip_eengSelf_point => '동사 뒤의 เอง eeng 은 \'남에게 기대지 않고 스스로\'';

  @override
  String get loadTip_thong_head => '\'배\'라고 했는데 \'임신했어요\'가 되는 말';

  @override
  String get loadTip_thong_thai =>
      'ท้อง thɔ́ɔng 배・임신하다\nปวดท้อง pùat thɔ́ɔng 배가 아프다';

  @override
  String get loadTip_thong_point => '아플 때는 앞에 ปวด pùat(아프다)을 붙인다';

  @override
  String get loadTip_phaeKung_head => '새우 알레르기는 태국어로 \'새우에게 지다\'';

  @override
  String get loadTip_phaeKung_thai =>
      'แพ้กุ้ง phɛ́ɛ kûng 새우 알레르기\nแพ้ถั่ว phɛ́ɛ thùa 콩・견과류 알레르기';

  @override
  String get loadTip_phaeKung_point =>
      'แพ้ phɛ́ɛ 은 \'지다\'. 뒤에 음식을 두면 \'~ 알레르기가 있다\'';

  @override
  String get loadTip_laaKon_head => '교과서의 \'안녕히\', 친구에게는 조금 무겁다';

  @override
  String get loadTip_laaKon_thai =>
      'ลาก่อน laa kɔ̀ɔn 안녕히(작별)\nไปก่อนนะ pai kɔ̀ɔn ná 먼저 갈게';

  @override
  String get loadTip_laaKon_point =>
      'ลาก่อน 은 다시 못 볼 듯한 이별에 쓴다. 평소에는 ไปก่อนนะ 로 충분';

  @override
  String get loadTip_mao_head => '차멀미도 숙취도 태국어로는 เมา mao(취하다)';

  @override
  String get loadTip_mao_thai => 'เมารถ mao rót 차멀미하다\nเมาค้าง mao kháang 숙취';

  @override
  String get loadTip_mao_point =>
      'เมา mao 만 쓰면 \'술에 취하다\'. 뱃멀미는 เมาเรือ mao rʉa';

  @override
  String get loadTip_thongSia_head => '여행지에서 배탈이 나면 약국에서 이 한마디';

  @override
  String get loadTip_thongSia_thai =>
      'ท้องเสีย thɔ́ɔng sǐa 설사를 해요\nมียาไหม mii yaa mǎi 약 있어요?';

  @override
  String get loadTip_thongSia_point =>
      'เสีย sǐa 는 \'고장 나다\'. 직역하면 \'배가 고장 났다\'';

  @override
  String get loadTip_kinYaa_head => '\'약을 먹다\'도 \'물을 마시다\'도 กิน kin';

  @override
  String get loadTip_kinYaa_thai =>
      'กินยา kin yaa 약을 먹다\nกินน้ำ kin náam 물을 마시다';

  @override
  String get loadTip_kinYaa_point =>
      'กิน kin 은 \'먹다\'지만 회화에서는 물에도 쓴다. \'마시다\'는 ดื่ม dʉ̀ʉm 도 있지만 약에는 보통 쓰지 않는다';

  @override
  String get loadTip_duuMoo_head => '\'의사를 보다\'라고 하면 \'점을 보다\'가 된다';

  @override
  String get loadTip_duuMoo_thai =>
      'ดูหมอ duu mɔ̌ɔ 점을 보다\nหาหมอ hǎa mɔ̌ɔ 병원에 가다';

  @override
  String get loadTip_duuMoo_point => '병원에 갈 때는 ดู duu(보다)가 아니라 หา hǎa(찾다)를 쓴다';

  @override
  String get loadTip_khaaiNaa_head => '태국어로 \'얼굴을 팔다\'는 \'망신을 당하다\'';

  @override
  String get loadTip_khaaiNaa_thai =>
      'ขายหน้า khǎai nâa 망신을 당하다\nขายหน้ามาก khǎai nâa mâak 너무 창피하다';

  @override
  String get loadTip_khaaiNaa_point => 'ขาย khǎai 는 \'팔다\', หน้า nâa 는 \'얼굴\'';

  @override
  String get loadTip_rotFai_head => '태국어로 \'불의 차\'는 기차';

  @override
  String get loadTip_rotFai_thai =>
      'รถไฟ rót fai 기차(차＋불)\nไฟฟ้า fai fáa 전기(불＋하늘)';

  @override
  String get loadTip_rotFai_point =>
      'ไฟ fai 는 \'불\'. 기차는 \'불의 차\', 전기는 \'하늘의 불\'이에요. 중국어로도 기차는 \'火車(불의 차)\'예요.';

  @override
  String get loadTip_chaang_head => '수리공을 불렀는데 코끼리가 오는 이야기';

  @override
  String get loadTip_chaang_thai => 'ช่าง châang 기술자・수리공\nช้าง cháang 코끼리';

  @override
  String get loadTip_chaang_point =>
      '차이는 성조뿐. ช่าง châang 은 내려가는 소리, ช้าง cháang 은 높은 소리예요.';

  @override
  String get loadTip_dayPlanets_head => '태국어 요일도 한국어와 같은 별 이름';

  @override
  String get loadTip_dayPlanets_thai =>
      'วันจันทร์ wan jan 월요일(달)\nวันพุธ wan phút 수요일(수성)\nวันอาทิตย์ wan aa-thít 일요일(해)';

  @override
  String get loadTip_dayPlanets_point => '7개 모두 한국어와 같은 별이에요. วัน wan 은 \'날\'.';

  @override
  String get loadTip_wanPhutHaircut_head => '태국에는 수요일에 쉬는 이발소가 있다';

  @override
  String get loadTip_wanPhutHaircut_thai =>
      'วันพุธ wan phút 수요일\nตัดผม tàt phǒm 머리를 자르다';

  @override
  String get loadTip_wanPhutHaircut_point =>
      '수요일에 머리를 자르면 운이 나쁘다고 여겨서, 지금도 수요일에 쉬는 이발소가 있어요. 옛날에 왕족이 수요일에 머리를 잘랐기 때문이라는 설도 있어요.';

  @override
  String get loadTip_noItadakimasu_head => '태국어에는 \'잘 먹겠습니다\'가 없다';

  @override
  String get loadTip_noItadakimasu_thai =>
      'กินข้าวกัน kin khâaw kan 밥 먹자\nอร่อยไหม à-rɔ̀i mǎi 맛있어?';

  @override
  String get loadTip_noItadakimasu_point =>
      '먹기 전에 정해진 한마디를 하는 습관이 없어요. 대신 \'밥 먹자\'라고 하거나, 먹으면서 \'맛있어?\'라고 물어요.';

  @override
  String get loadTip_sawatdiiAllDay_head => '태국어 인사는 아침・낮・밤 모두 하나';

  @override
  String get loadTip_sawatdiiAllDay_thai =>
      'สวัสดี sà-wàt-dii 좋은 아침・안녕하세요・안녕히 가세요';

  @override
  String get loadTip_sawatdiiAllDay_point =>
      'สวัสดีตอนเช้า sà-wàt-dii tɔɔn cháao(좋은 아침이에요) 같은 말도 있지만, 평소 대화에서는 거의 쓰지 않아요.';

  @override
  String get loadTip_askAge_head => '태국 사람이 처음 만나 나이를 묻는 건, 호칭을 정하려고';

  @override
  String get loadTip_askAge_thai =>
      'อายุเท่าไร aa-yú thâo-rai 몇 살이에요?\nพี่ phîi 손윗사람\nน้อง nɔ́ɔng 손아랫사람';

  @override
  String get loadTip_askAge_point =>
      '실례되는 질문이 아니에요. 상대를 พี่ phîi 라고 부를지 น้อง nɔ́ɔng 이라고 부를지가 나이로 정해지기 때문이에요.';

  @override
  String get loadTip_noKhun_head => '태국어 대화에서는 \'당신\'을 잘 쓰지 않는다';

  @override
  String get loadTip_noKhun_thai =>
      'พี่ phîi (손윗사람에게) 당신\nน้อง nɔ́ɔng (손아랫사람에게) 당신';

  @override
  String get loadTip_noKhun_point =>
      '상대는 이름이나 닉네임, พี่ phîi・น้อง nɔ́ɔng 으로 불러요. 누구인지 분명하면 \'당신\'에 해당하는 말을 아예 생략하는 경우도 많아요.';

  @override
  String get loadTip_selfNickname_head => '태국에서는 어른도 자기를 이름으로 부른다';

  @override
  String get loadTip_selfNickname_thai =>
      'นิดหิวแล้ว nít hǐu lɛ́ɛw 닛, 배고파(＝나 배고파)';

  @override
  String get loadTip_selfNickname_point =>
      '특히 여성은 ฉัน chǎn(나) 대신 자기 닉네임을 자주 써요. 어른이 써도 자연스러워요.';

  @override
  String get loadTip_jaiYen_head => '\'마음이 차갑다\'는 태국어로 칭찬';

  @override
  String get loadTip_jaiYen_thai =>
      'ใจเย็น jai yen 차분하다(마음＋차갑다)\nใจร้อน jai rɔ́ɔn 성급하다(마음＋뜨겁다)';

  @override
  String get loadTip_jaiYen_point =>
      '한국어의 \'차가운 사람\'과 반대로, ใจเย็น jai yen 은 차분한 사람을 칭찬하는 말이에요.';

  @override
  String get loadTip_tit_head => '차가 막혀도 드라마에 빠져도 ติด tìt(붙다)';

  @override
  String get loadTip_tit_thai =>
      'รถติด rót tìt 차가 막히다\nติดซีรีส์ tìt sii-rîi 드라마에 빠지다';

  @override
  String get loadTip_tit_point =>
      'ติด tìt 은 \'붙다\'. 움직이지 못하는 것도, 헤어나지 못하는 것도 같은 말';

  @override
  String get loadTip_paakWaan_head => '태국어로 \'입이 달다\'는 \'입에 발린 말을 잘하다\'';

  @override
  String get loadTip_paakWaan_thai =>
      'ปากหวาน pàak wǎan 입에 발린 말을 잘하다\nปากหวานจัง pàak wǎan jang 말은 참 잘하네';

  @override
  String get loadTip_paakWaan_point =>
      'ปาก pàak 은 \'입\', หวาน wǎan 은 \'달다\'. 칭찬을 많이 받았을 때 가볍게 받아치는 말로도 쓴다';

  @override
  String get loadTip_len_head => '동사 뒤에 \'놀다\'를 붙이면 \'가볍게, 재미로\'';

  @override
  String get loadTip_len_thai =>
      'พูดเล่น phûut lên 농담으로 말하다\nกินเล่น kin lên 간식처럼 집어 먹다';

  @override
  String get loadTip_len_point =>
      'เล่น lên 은 \'놀다\'. 동사 뒤에 두면 \'진지하지 않게, 가볍게\'';

  @override
  String get loadTip_kiiThaan_head => '태국 식당에서 자리에 앉기 전에 듣는 말';

  @override
  String get loadTip_kiiThaan_thai =>
      'กี่ท่าน kìi thâan 몇 분이세요?\nสองคน sɔ̌ɔng khon 두 명이요';

  @override
  String get loadTip_kiiThaan_point =>
      'ท่าน thâan 은 \'분\'. 우리 인원은 คน khon(명)으로 답한다';

  @override
  String get loadTip_thaanNii_head => '\'여기서 먹어요, 집에 가요?\'라고 묻는 이유';

  @override
  String get loadTip_thaanNii_thai =>
      'ทานนี่หรือกลับบ้าน thaan nîi rʉ̌ʉ klàp bâan 드시고 가세요, 포장이세요?\nทานนี่ thaan nîi 먹고 갈게요';

  @override
  String get loadTip_thaanNii_point =>
      'กลับบ้าน klàp bâan 은 \'집에 가다\'. 가게에서는 \'포장\'이라는 뜻';

  @override
  String get loadTip_rapNaam_head => '\'물은 뭘로 드릴까요?\'는 음료 주문';

  @override
  String get loadTip_rapNaam_thai =>
      'รับน้ำอะไรดี ráp náam à-rai dii 음료는 뭘로 드릴까요?\nน้ำเปล่า náam plàao 생수요';

  @override
  String get loadTip_rapNaam_point => 'น้ำ náam 은 \'물\'뿐 아니라 음료 전체를 가리킨다';

  @override
  String get loadTip_kinPhet_head => '태국인이 자주 묻는 \'매운 거 먹을 수 있어?\'';

  @override
  String get loadTip_kinPhet_thai =>
      'กินเผ็ดได้ไหม kin phèt dâai mǎi 매운 거 먹을 수 있어요?\nได้นิดหน่อย dâai nít nɔ̀i 조금은요';

  @override
  String get loadTip_kinPhet_point => '못 먹으면 ไม่ได้ mâi dâai(못 먹어요)';

  @override
  String get loadTip_waanPercent_head => '태국 음료 가게에서 묻는 \'당도는 몇 %?\'';

  @override
  String get loadTip_waanPercent_thai =>
      'หวานกี่เปอร์เซ็นต์ wǎan kìi pəə-sen 당도는 몇 %로 할까요?\nห้าสิบ hâa sìp 50이요';

  @override
  String get loadTip_waanPercent_point => '당도를 %로 고르는 가게가 있다. 숫자만 답하면 OK';

  @override
  String get loadTip_phrikMet_head => '솜땀 노점에서 묻는 \'고추 몇 개?\'';

  @override
  String get loadTip_phrikMet_thai =>
      'ใส่พริกกี่เม็ด sài phrík kìi mét 고추 몇 개 넣을까요?\nเม็ดเดียว mét diao 한 개요\nไม่ใส่พริก mâi sài phrík 넣지 마세요';

  @override
  String get loadTip_phrikMet_point =>
      '맵기를 고추 개수로 고르는 가게가 있다. เม็ด mét 는 알갱이를 세는 말';

  @override
  String get loadTip_allMember_head => '태국 세븐일레븐 계산대에서 자주 듣는 말';

  @override
  String get loadTip_allMember_thai =>
      'มีออลเมมเบอร์ไหม mii ɔɔn mem-bə̂ə mǎi 올 멤버 회원이세요?\nไม่มี mâi mii 없어요';

  @override
  String get loadTip_allMember_point => 'ออลเมมเบอร์ ɔɔn mem-bə̂ə 는 포인트 회원';

  @override
  String get loadTip_cashScan_head => '태국에서 계산할 때 \'스캔?\'이라고 물으면';

  @override
  String get loadTip_cashScan_thai =>
      'เงินสดหรือสแกน ngən sòt rʉ̌ʉ sà-kɛɛn 현금이세요, 스캔이세요?\nเงินสด ngən sòt 현금이요';

  @override
  String get loadTip_cashScan_point => 'สแกน sà-kɛɛn 은 휴대폰으로 QR 코드를 찍는 결제';

  @override
  String get loadTip_jepMai_head => '태국 마사지를 받다가 듣는 말';

  @override
  String get loadTip_jepMai_thai =>
      'เจ็บไหม jèp mǎi 아프세요?\nเบาๆ หน่อย bao bao nɔ̀i 조금 살살요';

  @override
  String get loadTip_jepMai_point =>
      '괜찮으면 ไม่เจ็บ mâi jèp(안 아파요), 딱 좋으면 พอดี phɔɔ dii';

  @override
  String get loadTip_tomYam_head => '똠얌꿍은 \'끓이다・무치다・새우\'';

  @override
  String get loadTip_tomYam_thai =>
      'ต้มยำกุ้ง tôm yam kûng\nต้ม 끓이다 + ยำ 무치다 + กุ้ง 새우';

  @override
  String get loadTip_tomYam_point => 'กุ้ง kûng 을 ไก่ kài(닭)로 바꾸면 닭고기 똠얌';

  @override
  String get loadTip_kaphrao_head => '카파오는 요리가 아니라 잎의 이름';

  @override
  String get loadTip_kaphrao_thai =>
      'กะเพรา kà-phrao 홀리바질\nผัดกะเพรา phàt kà-phrao 홀리바질 볶음';

  @override
  String get loadTip_kaphrao_point => '회화에서는 กะเพรา kà-phrao 만으로도 이 볶음을 가리킨다';

  @override
  String get loadTip_khiaoWaan_head => '그린 커리는 직역하면 \'초록・달다\' 커리';

  @override
  String get loadTip_khiaoWaan_thai =>
      'แกงเขียวหวาน kɛɛng khǐao wǎan\nเขียว 초록 + หวาน 달다';

  @override
  String get loadTip_khiaoWaan_point => '\'달다\'는 맛이 아니라 부드러운 초록색을 뜻한다';

  @override
  String get loadTip_khaawManKai_head => '카오만까이는 \'밥・기름・닭\'';

  @override
  String get loadTip_khaawManKai_thai =>
      'ข้าวมันไก่ khâaw man kài\nข้าว 밥 + มัน 기름 + ไก่ 닭';

  @override
  String get loadTip_khaawManKai_point => 'ข้าวมัน khâaw man 은 기름지고 고소하게 지은 밥';

  @override
  String get loadTip_somTam_head => '쏨땀이라는 이름에 파파야는 없다';

  @override
  String get loadTip_somTam_thai => 'ส้มตำ sôm tam\nส้ม 시다 + ตำ 찧다';

  @override
  String get loadTip_somTam_point =>
      '절구에 찧어 만드는 새콤한 요리라는 뜻. 파파야는 มะละกอ má-lá-kɔɔ';

  @override
  String get loadTip_siiSoo_head => '태국의 \'쇠귀에 경 읽기\'는 물소에게 악기 들려주기';

  @override
  String get loadTip_siiSoo_thai => 'สีซอให้ควายฟัง\nsǐi sɔɔ hâi khwaai fang';

  @override
  String get loadTip_siiSoo_point => '상대를 얕보는 말이라 직접 하지 않는 것이 좋다';

  @override
  String get loadTip_khiiChaang_head => '태국어로 \'코끼리 타고 메뚜기 잡기\'란?';

  @override
  String get loadTip_khiiChaang_thai =>
      'ขี่ช้างจับตั๊กแตน\nkhìi cháang jàp ták-kà-tɛɛn';

  @override
  String get loadTip_khiiChaang_point => '들인 수고에 비해 성과가 아주 작다는 뜻';

  @override
  String get loadTip_naamKhuen_head => '\'물 들어올 때 노 젓기\'는 태국어로 \'물이 차면 얼른 떠라\'';

  @override
  String get loadTip_naamKhuen_thai =>
      'น้ำขึ้นให้รีบตัก\nnáam khʉ̂n hâi rîip tàk';

  @override
  String get loadTip_naamKhuen_point => '좋은 기회가 오면 바로 움직이라는 속담';

  @override
  String get loadTip_kopKalaa_head => '태국의 \'우물 안 개구리\'는 코코넛 껍데기 안에 있다';

  @override
  String get loadTip_kopKalaa_thai => 'กบในกะลา\nkòp nai kà-laa';

  @override
  String get loadTip_kopKalaa_point => 'กบ kòp 은 개구리, กะลา kà-laa 는 코코넛 껍데기';

  @override
  String get loadTip_plaaSoongMue_head => '태국어로 \'두 손으로 물고기 잡기\'란?';

  @override
  String get loadTip_plaaSoongMue_thai => 'จับปลาสองมือ\njàp plaa sɔ̌ɔng mʉʉ';

  @override
  String get loadTip_plaaSoongMue_point =>
      '한 번에 두 가지를 쫓는다는 뜻. \'두 마리 토끼를 쫓다\'와 비슷하다';

  @override
  String get loadTip_toneShift_head => '중자음의 성조는 기호에 따라 이렇게 바뀐다';

  @override
  String get loadTip_toneShift_thai =>
      '없음 กิน kin 먹다 → 평평\n่ ไก่ kài 닭 → 낮음\n้ ต้ม tôm 끓이다 → 내려감\n๊ โต๊ะ tó 책상 → 높음\n๋ จ๋า jǎa 네~ → 올라감';

  @override
  String get loadTip_toneShift_point => '네 가지 기호를 모두 쓰는 것은 중자음뿐';

  @override
  String get loadTip_toneShiftHigh_head => '고자음의 성조는 기호에 따라 이렇게 바뀐다';

  @override
  String get loadTip_toneShiftHigh_thai =>
      '없음 ขา khǎa 다리 → 올라감\n่ ไข่ khài 달걀 → 낮음\n้ ข้าว khâaw 밥 → 내려감\n-p·-t·-k 로 끝남 สุข sùk 행복 → 낮음';

  @override
  String get loadTip_toneShiftHigh_point => '고자음에는 ๊ ๋ 가 거의 붙지 않는다';

  @override
  String get loadTip_toneShiftLow_head => '저자음의 성조는 기호에 따라 이렇게 바뀐다';

  @override
  String get loadTip_toneShiftLow_thai =>
      '없음 มา maa 오다 → 평평\n่ พ่อ phɔ̂ɔ 아버지 → 내려감\n้ ม้า máa 말 → 높음\n단모음 + -p·-t·-k รัก rák 사랑 → 높음\n장모음 + -p·-t·-k มาก mâak 매우 → 내려감';

  @override
  String get loadTip_toneShiftLow_point => '같은 ่ 라도 중자음이면 낮고, 저자음이면 내려간다';

  @override
  String get tipToneMark => '기호';

  @override
  String get tipToneExample => '예';

  @override
  String get tipToneResult => '성조';

  @override
  String tipWordExample(String thai, String reading, String meaning) {
    return '$thai($reading=$meaning)';
  }

  @override
  String tipGrammarExample(String thai, String meaning) {
    return '$thai($meaning)';
  }

  @override
  String get errPurchaseStatusFailed => '구매 상태를 가져오지 못했어요';

  @override
  String get errPurchaseGeneric => '구매 오류가 발생했어요';

  @override
  String get purchasePending => '구매 승인을 기다리고 있어요. 승인되면 반영돼요';

  @override
  String get errSignInBeforePurchase => '로그인한 후 구매해 주세요';

  @override
  String get errPurchaseVerificationFailed => '구매를 확인하지 못했어요';

  @override
  String get settingsVocabTest => '어휘력 측정';

  @override
  String get settingsVocabTestNever => '아직 응시하지 않았어요';

  @override
  String settingsVocabTestLast(String date) {
    return '최근 $date';
  }

  @override
  String get settingsVocabTestPremium => 'Premium 전용';

  @override
  String get vocabTestTitle => '어휘력 측정';

  @override
  String get vocabTestIntroBody =>
      '단어의 뜻을 4지선다로 골라 현재 어휘량을 측정해요. 빠르면 6문제로 끝나고, 중간에 그만둘 수도 있어요.';

  @override
  String get vocabTestIntroNote => '결과는 예문과 퀴즈 난이도에 반영돼요.';

  @override
  String get vocabTestStart => '시작';

  @override
  String get vocabTestQuestion => '이 단어의 뜻은?';

  @override
  String get vocabTestDontKnow => '모르겠어요';

  @override
  String get vocabTestQuit => '여기서 끝내기';

  @override
  String vocabTestProgress(int current) {
    return '$current번 문제';
  }

  @override
  String get vocabTestResultTitle => '현재 어휘량';

  @override
  String vocabTestResultVocab(int vocab) {
    return '약 $vocab단어';
  }

  @override
  String get vocabTestResultBody =>
      '이 결과를 출발점으로 예문과 퀴즈의 난이도를 맞춰요. 앱을 사용하면서 실제 정답과 오답에 따라 조금씩 조정돼요.';

  @override
  String vocabTestResultFreeCap(int vocab) {
    return '무료 요금제에서는 어휘 점수와 예문 난이도가 100단어까지예요. 이후 학습에서는 점수가 100이 되며 더 올라가지 않아요. Premium에서는 측정된 $vocab단어부터 시작할 수 있어요.';
  }

  @override
  String get vocabTestResultClose => '닫기';

  @override
  String get vocabTestError => '어휘 테스트를 실행하지 못했어요';

  @override
  String get vocabTestRetry => '다시 하기';

  @override
  String get vocabTestPremiumOnly => '어휘 테스트는 프리미엄 전용이에요';

  @override
  String get vocabTestLimitReached => '어휘 테스트 횟수를 다 썼어요. 며칠 뒤에 다시 해 주세요.';

  @override
  String get vocabTestSessionExpired => '진행 중인 테스트를 찾지 못했어요. 다시 시작해 주세요.';

  @override
  String get rankingTitle => '어휘 랭킹';

  @override
  String get rankingSubtitle => '어휘 점수로 다른 학습자와 비교';

  @override
  String rankingBandScope(String band) {
    return '$band 내 순위';
  }

  @override
  String get rankingYourRank => '내 순위';

  @override
  String rankingPosition(int rank) {
    return '$rank위';
  }

  @override
  String get rankingCapTiedNote => '상한에 도달한 사용자가 많아 순위가 매겨지지 않아요';

  @override
  String get rankingUnrankedHint => '예문을 만들면 순위가 매겨져요';

  @override
  String get rankingLoadFailed => '랭킹을 불러오지 못했어요';

  @override
  String get rankingYou => '나';

  @override
  String get rankingDistributionTitle => '어휘 점수 분포';

  @override
  String get rankingDistributionSubtitle => '구간별 인원이며 색으로 표시된 곳이 내 위치예요';

  @override
  String rankingPercentile(int percent) {
    return '상위 $percent%';
  }

  @override
  String rankingBandOver(int min) {
    return '$min~';
  }

  @override
  String rankingBandRange(int min, int max) {
    return '$min~$max';
  }

  @override
  String rankingAnonymousName(String suffix) {
    return '사용자$suffix';
  }

  @override
  String rankingFreeCapNote(int limit) {
    return '무료 요금제의 어휘 점수는 $limit단어가 상한이에요';
  }

  @override
  String get settingsRanking => '랭킹';

  @override
  String get settingsRankingSubtitle => '어휘 점수로 다른 학습자와 비교';

  @override
  String get quickGuideTitle => '이 앱의 학습 사이클';

  @override
  String get quickGuideLead => '예문과 퀴즈를 반복하며 쓸 수 있는 단어를 늘려 가요.';

  @override
  String get quickGuideCycleRead => '예문 읽기';

  @override
  String get quickGuideCycleReadHint => '음성과 번역 포함';

  @override
  String get quickGuideCycleCheckHint => '**단어의 한국어 뜻 고르기**. 딱 한 문제';

  @override
  String get quickGuideCycleSummaryHint => '**빈칸에 들어갈 태국어 고르기**. 점수 갱신';

  @override
  String get quickGuideStepRead => '내 수준에 맞는 예문 읽기';

  @override
  String get quickGuideOptSpeak => '소리 내어 성조 확인';

  @override
  String get quickGuideOptSpelling => '단어를 눌러 철자 확인';

  @override
  String get quickGuideStepCheck => '예문마다 확인 퀴즈';

  @override
  String quickGuideOptReview(String tab) {
    return '만난 단어는 \'$tab\' 탭에서 다시 보기';
  }

  @override
  String get quickGuideStepQuiz => '종합 퀴즈로 점수 갱신';

  @override
  String get quickGuideNextSentences => '점수가 오르면 새로운 단어를 만날 수 있어요';

  @override
  String get quickGuideOptSummaryEvery => '몇 문장마다 나와요';

  @override
  String get guideTitle => '사용법 가이드';

  @override
  String get guideSettingsSubtitle => '앱 사용법 한눈에 보기';

  @override
  String get guideSkip => '건너뛰기';

  @override
  String get quickGuideStartLearning => '학습 시작';

  @override
  String get guideStart => '어휘력 측정';

  @override
  String get guideClose => '닫기';

  @override
  String get guideLead => '기본 사용법을 정리했어요. 설정에서 언제든 다시 볼 수 있어요.';

  @override
  String get guideFigureCardThai => '태국 문자';

  @override
  String get guideFigureCardPronunciation => '읽는 법';

  @override
  String get guideFigureCardTranslation => '한국어 번역';

  @override
  String get guideFigureCardTranslationSample => '저는 커피를 좋아해요';

  @override
  String get guideFigureCardTargetWord => '금색=학습 단어';

  @override
  String get guideChapterOverview => '개요';

  @override
  String get guideChapterRoles => '각 기능의 역할';

  @override
  String get guideChapterHowTo => '사용 방법';

  @override
  String get guideRoleSentenceTitle => '예문';

  @override
  String get guideRoleSentenceBody =>
      '상세 화면에서 단어 사용법을 확인할 수 있어요. 사용하는 상황과 함께 익히면 더 오래 기억할 수 있어요.';

  @override
  String get guideRoleSoundTitle => '발음 연습';

  @override
  String get guideRoleSoundBody =>
      '내 발음과 성조를 모범 발음과 비교할 수 있어요. 태국어는 성조에 따라 뜻이 달라져요.';

  @override
  String get guideRoleQuizTitle => '퀴즈';

  @override
  String get guideRoleQuizCheck => '확인 퀴즈: 예문마다 학습 단어의 뜻을 선택해요.';

  @override
  String get guideRoleQuizSummary => '종합 퀴즈: 예문 최대 5개마다 밑줄에 들어갈 단어를 선택해요.';

  @override
  String get guideRoleQuizSpelling =>
      '철자 퀴즈: 어휘 측정 결과가 100단어 미만일 때 나와요. 학습 단어의 발음과 뜻을 보고 올바른 철자를 선택해요. 한 번 맞힌 단어는 이후 빈칸 채우기나 순서 맞추기 등 다른 형식으로 출제돼요. 틀렸을 때는 ‘태국 문자 자세히 알아보기’에서 태국 문자 가이드를 열 수 있어요.';

  @override
  String get guideRoleReviewTitle => '복습';

  @override
  String get guideRoleReviewBody =>
      '만난 단어를 얼마나 외웠는지 확인할 수 있어요. 게이지가 낮은 단어는 종합 퀴즈에서 우선 출제돼요.';

  @override
  String get guideRoleScoreTitle => '어휘 점수';

  @override
  String get guideRoleScoreBody => '어휘 측정 테스트와 종합 퀴즈 결과로 추정한 현재 어휘량이에요.';

  @override
  String get guideRoleVocabTestTitle => '어휘 측정 테스트';

  @override
  String get guideRoleVocabTestBody =>
      '4지선다로 현재 어휘량을 측정해 예문과 퀴즈의 난이도를 정해요. 설정에서 한 달에 한 번 다시 응시할 수 있어요.';

  @override
  String get guideRoleRankingTitle => '랭킹';

  @override
  String get guideRoleRankingBody =>
      '어휘 점수에 따른 순위를 확인할 수 있어요. 표시 이름은 자동으로 지정돼요.';

  @override
  String get guideRoleTopicTitle => '주제';

  @override
  String get guideRoleTopicBody => '축제·사원 예절·BL 드라마 등을 통해 태국어와 문화를 배울 수 있어요.';

  @override
  String get guideRoleNotificationTitle => '학습 알림';

  @override
  String get guideRoleNotificationBody =>
      '정해진 시간에 새 예문 세트가 도착해요. 한동안 앱을 열지 않으면 알림 간격이 조금씩 넓어지다가 결국 멈춰요. 앱을 열면 다시 매일 알림이 와요.';

  @override
  String get guideRolePremiumTitle => '무료 버전과 Premium';

  @override
  String get guideRolePremiumBody =>
      '무료 플랜으로도 매일 배울 수 있고, 모범 음성은 몇 번이든 재생할 수 있어요. 프리미엄은 예문·발음 채점·어휘 점수가 무제한이고 테마도 고를 수 있어요.';

  @override
  String get guidePlanColFree => '무료 버전';

  @override
  String get guidePlanColPremium => 'Premium';

  @override
  String get guidePlanRowSentences => '하루 예문';

  @override
  String get guidePlanRowTopic => '예문 테마';

  @override
  String get guidePlanRowVocab => '어휘 점수';

  @override
  String get guidePlanSentencesUnlimited => '무제한';

  @override
  String guidePlanSentences(int count) {
    return '$count세트';
  }

  @override
  String get guidePlanTopicFree => '자동 선택';

  @override
  String get guidePlanTopicPremium => '직접 선택';

  @override
  String guidePlanVocabFree(int count) {
    return '$count단어';
  }

  @override
  String get guidePlanVocabUnlimited => '상한 없음';

  @override
  String get guidePlanRowPronunciation => '하루 발음 채점';

  @override
  String guidePlanPronunciationFree(int count) {
    return '$count회';
  }

  @override
  String get guidePlanPronunciationUnlimited => '무제한';

  @override
  String get guideHowSentenceTitle => '오늘의 예문 읽기';

  @override
  String get guideHowSentenceStep1 =>
      '학습 탭에 그날의 예문이 표시돼요. 예문은 최대 5개가 한 세트예요. 위쪽에서 진도를 확인할 수 있어요.';

  @override
  String get guideHowSentenceStep3 => '금색 단어가 학습 단어예요. 퀴즈에서 이 단어가 출제돼요.';

  @override
  String get guideHowSentenceStep4 => '예문 카드를 누르면 상세 화면이 열려요.';

  @override
  String get guideHowDetailTitle => '상세 화면';

  @override
  String get guideHowDetailLead =>
      '상세 화면에서는 예문의 상황, 문체, 철자, 성조를 확인할 수 있어요. 여러 단서와 연결해 익히면 단어가 더 오래 기억에 남아요.';

  @override
  String get guideHowSoundTitle => '듣고 소리 내기';

  @override
  String get guideHowSoundStep1 => '‘모범 발음 듣기’를 누르면 예문이 반복 재생돼요.';

  @override
  String get guideHowSoundStep2 =>
      '상세 화면의 ‘발음 연습’에서 ‘누른 채 말하기’를 길게 누르고, 표시된 발음을 보며 예문을 소리 내어 말해요. 태국 문자를 아직 읽지 못해도 괜찮아요. 그 자리에서 성조를 판정할 수 있어요.';

  @override
  String get guideHowSoundStep3 =>
      '각 단어의 성조가 맞으면 초록색, 거의 맞으면 주황색, 다르면 빨간색으로 표시돼요. 단어를 누르면 모범 발음과의 음높이 차이와 교정 방법을 확인할 수 있어요.';

  @override
  String get guideHowQuizTitle => '확인 퀴즈 풀기';

  @override
  String get guideHowQuizStep1 => '화면 아래의 ‘확인 퀴즈 풀기’에서 시작해요.';

  @override
  String get guideHowQuizStep2 => '바로 앞 예문에 있는 금색 단어의 뜻을 4지선다로 선택해요.';

  @override
  String get guideHowQuizStep3 => '답변 후 단어의 뜻과 사용법을 확인할 수 있어요.';

  @override
  String get guideHowQuizStep4 =>
      '결과 화면에서 다음 예문으로 이동해요. 세트의 마지막 예문 다음에는 ‘종합 퀴즈’가 나와요.';

  @override
  String get guideHowReviewQuizTitle => '종합 퀴즈 풀기';

  @override
  String get guideHowReviewQuizStep1 =>
      '한 세트(최대 5개)의 예문을 학습할 때마다 빈칸 채우기, 순서 맞추기 등의 문제가 나와요.';

  @override
  String get guideHowReviewQuizStep2 =>
      '어휘 점수 전후의 단어를 중심으로 전날, 3일 전, 일주일 전 등에 학습한 단어나 어려워하는 단어도 나와요.';

  @override
  String get guideHowReviewQuizStep3 =>
      '힌트는 첫 번째에 발음, 두 번째에 번역이 나와요. 힌트 없이 맞히면 어휘 점수가 더 잘 올라요.';

  @override
  String get guideHowReviewQuizStep4 => '헷갈리면 ‘예문 확인’으로 예문을 다시 볼 수 있어요.';

  @override
  String get guideHowReviewQuizStep5 => '답변을 바탕으로 어휘 점수와 다음 예문의 난이도가 조정돼요.';

  @override
  String get guideHowReviewQuizStep6 =>
      '단어가 ‘외움’에 들어가면 카드로 알려줘요. 복습 탭에서 확인할 수 있어요.';

  @override
  String get guideHowHistoryTitle => '복습 탭에서 단어 돌아보기';

  @override
  String get guideHowHistoryStep1 =>
      '복습 탭에는 만난 단어가 어휘 순위가 높은 순으로 표시돼요. 어휘 점수와 퀴즈 출제 범위의 기준도 표시돼요.';

  @override
  String get guideHowHistoryStep2 =>
      '게이지는 암기 상태를 나타내요. 위에서 ‘보기만 함’, ‘외우는 중’, ‘외움’으로 필터링할 수 있어요.';

  @override
  String get guideHowHistoryStep3 => '단어를 누르면 예문 목록이, 예문을 누르면 상세 화면이 열려요.';

  @override
  String get guideHowHistoryStep4 => '모든 예문의 검색·즐겨찾기·삭제는 오른쪽 위 아이콘에서 할 수 있어요.';

  @override
  String get guideHowNotifyTitle => '알림 설정하기';

  @override
  String get guideHowNotifyStep1 =>
      '설정의 \'매일 예문 알림\'에서 알림 시간을 확인할 수 있어요. 스위치로 켜고 끄고, 시간을 탭하면 바꿀 수 있어요.';

  @override
  String get guideHowNotifyStep2 =>
      '무료 버전은 하루 1번, Premium은 하루 3번까지 설정할 수 있어요. 알림마다 새 예문 세트가 도착해요.';

  @override
  String get guideHowNotifyStep3 => '알림을 열지 않아도, 앱을 열면 도착한 예문 세트가 학습 탭에 표시돼요.';

  @override
  String get guideHowNotifyStep4 => '다음 알림 전까지 하나도 읽지 않은 예문 세트는 새 세트로 교체돼요.';

  @override
  String get guideHowNotifyStep5 =>
      '알림이 오지 않으면 기기 설정에서 알림이 허용되어 있는지 확인해 주세요. 무료 버전에서는 알림 전에 그날의 예문 세트를 모두 학습한 날에는 알림이 오지 않아요.';

  @override
  String get guideHowSettingsTitle => '설정에서 할 수 있는 것';

  @override
  String get guideHowSettingsStep1 => '알림 시간, 표시 글꼴, 번역과 해설 언어를 변경할 수 있어요.';

  @override
  String get guideHowSettingsStep2 => '다음 예문의 주제를 선택하고 랭킹을 열 수도 있어요.';

  @override
  String get guideHowSettingsStep3 => '이 가이드는 설정의 ‘사용법 가이드’에서 언제든 열 수 있어요.';

  @override
  String get guideChapterTips => '학습 팁';

  @override
  String get guideTipsTitle => '꾸준히 학습하는 팁';

  @override
  String get guideTipsRepeat =>
      '퀴즈는 틀려도 괜찮아요. 예문 전체를 외우지 않아도 학습 단어를 여러 번 보다 보면 자연스럽게 어휘가 늘어요.';

  @override
  String get guideTipsScript =>
      '태국 문자는 먼저 단어 전체의 모양을 익히는 것만으로도 충분해요. 눈에 익으면 자음, 모음, 성조 부호를 조금씩 구별해 보세요.';

  @override
  String get guideTipsSpeak =>
      '외운 단어나 예문을 대화에서 사용해 보세요. 소리 내어 말할수록 더 잘 익힐 수 있어요.';

  @override
  String get settingsWordOrderGuide => '어순 가이드';

  @override
  String get settingsWordOrderGuideSubtitle => '태국어 단어 배열 알아보기';

  @override
  String get wordOrderLearnMore => '어순 자세히 알아보기';

  @override
  String get thaiScriptLearnMore => '태국 문자 자세히 알아보기';

  @override
  String get wordOrderGuideTitle => '태국어 어순 가이드';

  @override
  String get wordOrderGuideHeading => '태국어 어순 규칙';

  @override
  String get wordOrderGuideIntro =>
      '순서 맞추기 문제에서 헷갈릴 때 참고하세요. 태국어는 화제를 먼저 제시하고, 동사는 목적어 앞에, 수식하는 말은 뒤에 놓는 것이 기본이에요.';

  @override
  String get wordOrderRule1Title => '화제(~은/는)를 문장 맨 앞에 놓기';

  @override
  String get wordOrderRule1Body =>
      '무엇에 관해 말할지 먼저 제시한 뒤 설명해요. 한국어의 ‘~은/는’과 비슷한 배열이에요. 장소나 นี้·นั้น(이·그)이 붙은 명사가 화제가 되기 쉬워요.';

  @override
  String get wordOrderRule2Title => '특정한 대상을 화제로 삼아 앞에 놓기';

  @override
  String get wordOrderRule2Body =>
      'นี้·นั้น으로 특정한, 이미 대화에 나온 대상은 문장 앞에 놓고 ‘그것에 관해’ 설명하기도 해요.';

  @override
  String get wordOrderRule3Title => '화제 다음은 ‘누가 → 하다 → 무엇을’';

  @override
  String get wordOrderRule3Body => '동사는 목적어보다 앞에 와요. 한국어와 반대예요.';

  @override
  String get wordOrderRule4Title => '명사를 꾸미는 말은 뒤에';

  @override
  String get wordOrderRule4Body => '형용사는 명사 뒤에 와요. ‘~의’도 소유자가 뒤에 와요.';

  @override
  String get wordOrderRule5Title => '세거나 가리킬 때는 ‘명사 → 수 → 분류사 → 이’';

  @override
  String get wordOrderRule5Body =>
      '수는 명사 뒤에 분류사(세는 단위)와 함께 붙어요. ‘이’는 그보다 더 뒤에 와요.';

  @override
  String get wordOrderRule6Title => '부정어 ไม่는 부정할 말 앞에';

  @override
  String get wordOrderRule6Body => 'ไม่는 부정할 말 바로 앞에 놓아요.';

  @override
  String get wordOrderRule7Title => '의문사는 답이 들어갈 자리에 그대로 놓기';

  @override
  String get wordOrderRule7Body =>
      '의문사는 답이 들어갈 자리에 그대로 놓아요. 단, ทำไม(왜)는 문장 맨 앞에도 자주 와요. 예·아니요 질문은 서술어 뒤에 ไหม를 붙여요(공손한 종결 표현은 그보다 더 뒤에 와요).';

  @override
  String get wordOrderRule8Title => '시제를 나타내는 말(จะ·แล้ว 등)';

  @override
  String get wordOrderRule8Body =>
      'จะ(~할 것이다)·กำลัง(~하고 있다)·เคย(~한 적이 있다)는 동사 앞에 와요. แล้ว(이미 ~했다)는 동사와 목적어 뒤에 와요.';

  @override
  String get wordOrderRule9Title => '시간 표현은 문장 앞이나 끝, 장소는 동사 뒤';

  @override
  String get wordOrderRule9Body => '시간 표현은 문장 맨 앞이나 끝에 와요. 장소는 동사 뒤에 놓아요.';

  @override
  String get wordOrderRule10Title => '공손한 종결 표현은 맨 끝에';

  @override
  String get wordOrderRule10Body =>
      '남성은 ครับ을 써요. 여성은 보통 ค่ะ, 질문에서는 คะ를 써요. ไหม·แล้ว 또는 นะ(~네요)·เลย·ด้วย 같은 문말 표현보다도 뒤에 붙어요. นะ 뒤의 여성 종결 표현은 คะ(นะคะ)예요.';

  @override
  String get wordOrderTipsTitle => '순서 맞추기 팁';

  @override
  String get wordOrderTipsBody =>
      '장소나 ‘이 〇〇’가 문장 전체의 화제라면 맨 앞에 놓기\n동작·상태를 나타내는 말을 찾기. ‘누가’는 그 앞, ‘무엇을’과 ‘어디로’는 그 뒤\n수식하는 말·수·นี้·มาก은 수식받는 말 뒤\nกับ·ใน 등은 명사 앞, อยาก·ต้อง은 동사 앞\nไหม·แล้ว·นะ·ครับ/ค่ะ/คะ는 문장 끝부분';

  @override
  String get wordOrderEx1aGloss => '투어|이|사람|많다';

  @override
  String get wordOrderEx1aMeaning => '이 투어는 사람이 많다';

  @override
  String get wordOrderEx1bGloss => '공항|사람|많다';

  @override
  String get wordOrderEx1bMeaning => '공항은 사람이 많다';

  @override
  String get wordOrderRule1Note =>
      '화제와 같은 대상을 뒤에서 ‘그들’ 등으로 다시 말하지 않는 것이 자연스러워요.';

  @override
  String get wordOrderEx2aGloss => '보고서|이|내일|사용하다|가능하다|?';

  @override
  String get wordOrderEx2aMeaning => '이 보고서, 내일 쓸 수 있어?';

  @override
  String get wordOrderEx3aGloss => '나|먹다|밥';

  @override
  String get wordOrderEx3aMeaning => '나는 밥을 먹는다';

  @override
  String get wordOrderRule3Note => '분명히 알 수 있는 ‘누가’와 ‘무엇을’은 자주 생략돼요.';

  @override
  String get wordOrderEx4aGloss => '집|크다';

  @override
  String get wordOrderEx4aMeaning => '큰 집';

  @override
  String get wordOrderEx4bGloss => '집|~의|나';

  @override
  String get wordOrderEx4bMeaning => '내 집';

  @override
  String get wordOrderRule4Note =>
      'บ้านใหญ่는 ‘집이 크다’라는 문장도 될 수 있어요. 형용사가 그대로 서술어가 되므로 เป็น은 필요하지 않아요. ของ은 생략하기도 해요.';

  @override
  String get wordOrderEx5aGloss => '고양이|2|마리';

  @override
  String get wordOrderEx5aMeaning => '고양이 2마리';

  @override
  String get wordOrderEx5bGloss => '고양이|2|마리|이';

  @override
  String get wordOrderEx5bMeaning => '이 고양이 2마리';

  @override
  String get wordOrderEx6aGloss => '나|~않다|먹다|맵다';

  @override
  String get wordOrderEx6aMeaning => '나는 매운 것을 먹지 않는다';

  @override
  String get wordOrderEx6bGloss => '나|~하지 않았다|가다';

  @override
  String get wordOrderEx6bMeaning => '나는 가지 않았다';

  @override
  String get wordOrderEx6cGloss => '가다|할 수 없다';

  @override
  String get wordOrderEx6cMeaning => '갈 수 없다';

  @override
  String get wordOrderRule6Note =>
      'ไม่ได้+동사는 ‘실제로 ~하지 않았다·하고 있지 않다’라는 뜻이에요. ‘~할 수 없다’의 ไม่ได้는 동사 뒤에 와요.';

  @override
  String get wordOrderEx7aGloss => '너|먹다|무엇';

  @override
  String get wordOrderEx7aMeaning => '무엇을 먹어?';

  @override
  String get wordOrderEx7bGloss => '가다|어디';

  @override
  String get wordOrderEx7bMeaning => '어디에 가?';

  @override
  String get wordOrderEx7cGloss => '먹다|?';

  @override
  String get wordOrderEx7cMeaning => '먹어?';

  @override
  String get wordOrderEx8aGloss => '나|~할 예정이다|가다';

  @override
  String get wordOrderEx8aMeaning => '나는 갈 거예요';

  @override
  String get wordOrderEx8bGloss => '먹다|밥|이미 ~했다';

  @override
  String get wordOrderEx8bMeaning => '이미 밥을 먹었다';

  @override
  String get wordOrderEx9aGloss => '내일|나|~할 예정이다|가다|치앙마이';

  @override
  String get wordOrderEx9aMeaning => '내일 치앙마이에 갈 거예요';

  @override
  String get wordOrderEx9bGloss => '나|일하다|~에서|방콕';

  @override
  String get wordOrderEx9bMeaning => '저는 방콕에서 일해요';

  @override
  String get wordOrderEx10aGloss => '먹다|?|공손함(여성)';

  @override
  String get wordOrderEx10aMeaning => '먹어요?';

  @override
  String get wordOrderEx10bGloss => '먹다|이미 ~했다|공손함(여성)';

  @override
  String get wordOrderEx10bMeaning => '이미 먹었어요';

  @override
  String get wordOrderRule5Note =>
      'แมวตัวหนึ่ง처럼 분류사 뒤에 หนึ่ง을 놓으면 ‘어떤 고양이 한 마리’라는 뜻이 돼요.';

  @override
  String get wordOrderEx10cGloss => '맛있다|~네요|공손함(여성)';

  @override
  String get wordOrderEx10cMeaning => '맛있네요';

  @override
  String get wordOrderRule11Title => '문장으로 꾸밀 때는 ‘명사 → ที่ → 설명’';

  @override
  String get wordOrderRule11Body =>
      '‘내가 좋아하는 가게’처럼 문장으로 명사를 꾸밀 때도 설명은 뒤에 와요. 명사 뒤에 ที่를 놓고 그 뒤에 설명을 잇는 것이 기본이에요.';

  @override
  String get wordOrderEx11aGloss => '가게|(연결어)|나|좋아하다';

  @override
  String get wordOrderEx11aMeaning => '내가 좋아하는 가게';

  @override
  String get wordOrderRule12Title => '‘~와/과’, ‘~위에’ 등은 명사 앞에';

  @override
  String get wordOrderRule12Body =>
      'กับ(~와/과)·ใน(~안에서)·บน(~위에)·ให้(~에게)·ที่(~에서)는 명사 앞에 놓아요. 한국어의 조사 ‘~와/과’, ‘~에서’와 반대예요.';

  @override
  String get wordOrderEx12aGloss => '나|가다|~와/과|친구';

  @override
  String get wordOrderEx12aMeaning => '나는 친구와 간다';

  @override
  String get wordOrderEx12bGloss => '고양이|있다|~위에|책상';

  @override
  String get wordOrderEx12bMeaning => '고양이는 책상 위에 있다';

  @override
  String get wordOrderRule13Title => '‘매우’, ‘조금’은 뒤에';

  @override
  String get wordOrderRule13Body =>
      'มาก(매우)·จริงๆ(정말)·นิดหน่อย(조금)은 형용사나 동사 뒤에 놓아요. 한국어와 반대예요.';

  @override
  String get wordOrderEx13aGloss => '요리|이|맛있다|매우';

  @override
  String get wordOrderEx13aMeaning => '이 요리는 매우 맛있다';

  @override
  String get wordOrderRule14Title => '비교할 때는 ‘형용사 → กว่า → 비교 대상’';

  @override
  String get wordOrderRule14Body =>
      '‘A는 B보다 ~하다’는 ‘A+형용사+กว่า+B’로 말해요. ‘가장 ~하다’는 형용사 뒤에 ที่สุด을 붙여요.';

  @override
  String get wordOrderEx14aGloss => '오늘|덥다|~보다|어제';

  @override
  String get wordOrderEx14aMeaning => '오늘은 어제보다 덥다';

  @override
  String get wordOrderEx14bGloss => '것|이|좋다|가장';

  @override
  String get wordOrderEx14bMeaning => '이것이 가장 좋다';

  @override
  String get wordOrderRule15Title => '‘~하고 싶다’는 동사 앞, ‘할 수 있다’는 뒤';

  @override
  String get wordOrderRule15Body =>
      'อยาก(~하고 싶다)·ต้อง(~해야 한다)·ควร(~하는 게 좋다)는 동사 앞에 와요. ได้(할 수 있다)는 동사와 목적어 뒤에 와요.';

  @override
  String get wordOrderEx15aGloss => '나|~하고 싶다|먹다|쏨땀';

  @override
  String get wordOrderEx15aMeaning => '나는 쏨땀을 먹고 싶다';

  @override
  String get wordOrderEx15bGloss => '나|말하다|태국어|할 수 있다';

  @override
  String get wordOrderEx15bMeaning => '나는 태국어를 말할 수 있다';

  @override
  String get wordOrderRule16Title => '동사는 이어서 나란히 놓기';

  @override
  String get wordOrderRule16Body =>
      '동사를 이어 놓으면 목적(ไป + ซื้อ + ของ)·순서(อาบน้ำ + นอน)·방법(เดิน + กลับ + บ้าน)을 나타낼 수 있어요. 기본적으로 의미의 흐름에 따라 배열해요.';

  @override
  String get wordOrderEx16aGloss => '나|가다|사다|물건';

  @override
  String get wordOrderEx16aMeaning => '나는 쇼핑하러 간다';

  @override
  String get wordOrderEx16bGloss => '집다|물|오다';

  @override
  String get wordOrderEx16bMeaning => '물을 가져오다';

  @override
  String get wordOrderEx16cGloss => '걷다|돌아가다|집';

  @override
  String get wordOrderEx16cMeaning => '걸어서 집에 돌아가다';

  @override
  String get wordOrderRule17Title => '뒤의 동사로 결과·계속을 나타내기';

  @override
  String get wordOrderRule17Body =>
      '동사 뒤에 หมด(모두 ~하다)·เสร็จ(~을 마치다)를 놓으면 동작의 결과를 나타내요. ต่อ(계속하다)는 그 동작을 이어 간다는 뜻이에요.';

  @override
  String get wordOrderEx17aGloss => '먹다|다 없어지다';

  @override
  String get wordOrderEx17aMeaning => '전부 먹다';

  @override
  String get wordOrderEx17bGloss => '먹다|끝내다';

  @override
  String get wordOrderEx17bMeaning => '다 먹다';

  @override
  String get wordOrderEx17cGloss => '먹다|계속하다';

  @override
  String get wordOrderEx17cMeaning => '계속 먹다';

  @override
  String get wordOrderRule18Title => '같은 동사를 반복하기(ๆ)';

  @override
  String get wordOrderRule18Body =>
      'ๆ는 바로 앞말을 반복하는 기호예요. 동사를 겹치면 가볍게(ลองๆ ดู)·~했다 ~했다(เดินๆ หยุดๆ)·별생각 없이 또는 잠시(ดูๆ ไปก่อน)라는 뜻을 나타낼 수 있어요.';

  @override
  String get wordOrderEx18aGloss => '가볍게 시도하다|보다';

  @override
  String get wordOrderEx18aMeaning => '가볍게 한번 해 보다';

  @override
  String get wordOrderEx18bGloss => '걷기도 하다|멈추기도 하다';

  @override
  String get wordOrderEx18bMeaning => '걷다가 멈추기를 반복하다';

  @override
  String get wordOrderEx18cGloss => '잠시 지켜보다|이어 가다|우선';

  @override
  String get wordOrderEx18cMeaning => '일단 지켜보다';

  @override
  String get wordOrderRule18Note =>
      '동사 외의 말도 겹쳐 써요. เร็วๆ(빨리)·บ่อยๆ(자주), 명사인 เด็กๆ(아이들) 등이 있어요.';

  @override
  String get thaiScriptGuideTitle => '태국 문자 가이드';

  @override
  String get thaiScriptGuideHeading => '태국 문자를 구성 요소로 나누어 읽기';

  @override
  String get thaiScriptGuideIntro =>
      '처음부터 모두 외우지 않아도 괜찮아요. 자주 나오는 자음과 모음부터 단어 속에서 찾아보세요. 카드를 누르면 소리를 들을 수 있어요.';

  @override
  String get thaiScriptBasicsTitle => '1. 태국 문자의 구조';

  @override
  String get thaiScriptBasicsBody =>
      '한 음절은 주로 자음자+모음 기호+성조 기호로 이루어져요. 받침 자음이 붙기도 해요.';

  @override
  String get thaiScriptBasicsDirection =>
      '글은 왼쪽에서 오른쪽으로 읽어요. 영어처럼 단어마다 띄어 쓰지 않고 문장이나 의미 단위 사이를 띄어요.';

  @override
  String get thaiScriptBasicsVowelPosition =>
      '모음 기호는 자음의 뒤뿐 아니라 앞·위·아래 또는 자음을 둘러싸는 위치에 붙어요. 쓰인 순서와 소리 순서는 항상 같지 않아요.';

  @override
  String get thaiScriptConsonantsTitle => '2. 자주 쓰는 자음';

  @override
  String get thaiScriptConsonantsBody =>
      '큰 글자는 자음자이고 그 아래는 글자 이름이에요. ‘첫소리’는 음절 처음, ‘끝소리’는 마지막에 올 때의 소리예요. 고·중·저자음 분류는 성조를 정하는 단서예요. 카드를 눌러 글자 이름을 들어 보세요.';

  @override
  String get thaiScriptConsonantCarrierNote =>
      'อ는 소리가 없는 자음이에요. 모음만 있는 소리를 쓸 때 모음 기호를 붙이는 받침대가 돼요 (อา = aa, อิ = i).';

  @override
  String thaiScriptConsonantSounds(String initial, String finalSound) {
    return '첫소리 $initial · 끝소리 $finalSound';
  }

  @override
  String get thaiScriptVowelsTitle => '3. 모음 기호의 위치와 길이';

  @override
  String get thaiScriptVowelsBody =>
      'อ를 자음 대신 받침대로 삼아 기호의 위치를 봐요. 모음에는 짧은소리와 긴소리가 있으며 길이가 달라지면 다른 단어가 돼요.';

  @override
  String get thaiScriptVowelPositions => '자음 앞|자음 뒤|자음 위|자음 아래|자음을 둘러쌈';

  @override
  String get thaiScriptVowelPairsTitle => '짧은 모음과 긴 모음';

  @override
  String get thaiScriptVowelPairsBody =>
      '읽기에 같은 모음이 두 번 쓰이면 길게 늘여요. 짧은 형태에는 ะ가 붙거나 단어 안에서 모양이 달라지기도 해요.';

  @override
  String get thaiScriptVowelChangeTitle => '받침이 붙으면 모양이 바뀌는 모음';

  @override
  String get thaiScriptVowelChangeBody =>
      '뒤에 자음(받침)이 붙으면 모음 기호가 다른 모양이 되거나 사라져요.';

  @override
  String get thaiScriptVowelChangeNotes =>
      'ะ가 위의 ั로 바뀌어요|모음 기호가 사라져요|ะ가 사라지고 위에 ็가 붙어요|ะ가 사라지고 위에 ็가 붙어요|ั가 사라져요|뒤의 อ가 위의 ิ로 바뀌어요|ย로 끝나면 อ가 사라져요|뒤의 อ가 사라져요|ร로 끝나면 อ가 사라져요|็와 อ의 모양이 돼요(주로 외래어)|รร 뒤에 자음이 없으면 an, 있으면 a로 읽어요';

  @override
  String get thaiScriptHiddenVowelTitle => '쓰지 않는 모음과 예외';

  @override
  String get thaiScriptHiddenVowelBody =>
      '모음 기호가 없어도 짧은 a를 넣어 읽는 단어가 있어요. 기호대로 읽지 않는 단어도 있어요.';

  @override
  String get thaiScriptHiddenVowelNotes =>
      'ส 뒤에 짧은 a를 넣어 읽어요|ข 뒤에 짧은 a를 넣어 읽어요|็가 붙지만 예외로 길게 읽어요';

  @override
  String get thaiScriptToneMarksTitle => '4. 성조 기호';

  @override
  String get thaiScriptToneMarksBody =>
      '자음 위에 붙는 네 가지 기호예요. 기호 하나가 음의 오르내림을 직접 나타내는 것이 아니라 자음 분류와의 조합으로 성조가 정해져요.';

  @override
  String get thaiScriptToneRule =>
      '성조는 자음 분류(고·중·저)×성조 기호×음절 종류(모음 길이·받침 자음)로 정해져요. 기호가 없는 음절에도 성조가 있어요.';

  @override
  String get thaiScriptOpenToneGuide => '성조 규칙 자세히 보기';

  @override
  String get thaiScriptToneGuideNote =>
      '우선 성조 기호를 찾을 수 있으면 충분해요. 조합표는 성조 가이드에서 확인할 수 있어요.';

  @override
  String get thaiScriptWordsTitle => '5. 실제 단어를 나누어 읽기';

  @override
  String get thaiScriptWordsBody =>
      '적힌 순서만 보지 말고 자음·모음·성조 기호를 찾아보세요. 같은 색 카드는 같은 역할이에요. 단어를 누르면 소리를 들을 수 있어요.';

  @override
  String get thaiScriptWordMeanings => '~않다|좋다|우리·나|먹다|오다';

  @override
  String get thaiScriptConsonantLabel => '자음';

  @override
  String get thaiScriptFinalConsonantLabel => '받침 자음';

  @override
  String get thaiScriptVowelLabel => '모음';

  @override
  String get thaiScriptToneMarkLabel => '성조 기호';

  @override
  String get pronGuideTitle => '태국어 발음 가이드';

  @override
  String get pronGuideHeading => '태국어 발음의 핵심';

  @override
  String get pronGuideIntro =>
      '앱의 발음 표기는 로마자에 기호를 더한 방식이에요. 한국어에 없는 소리의 차이를 발음 기호와 함께 익혀 보세요. 성조는 ‘성조 가이드’에서 설명해요.';

  @override
  String get pronSymbolsTitle => '발음 기호';

  @override
  String get pronSymbolsBody => '한국에서 일반적으로 쓰는 로마자 표기와 읽는 법이 다른 기호만 모았어요.';

  @override
  String get pronSymbolsDescs =>
      'ɛ는 ‘에’보다 입을 크게 벌린 소리, ɔ는 ‘오’보다 입을 둥글고 크게 벌린 소리|입술을 둥글게 오므려 내는 ‘오’, ‘우’ 소리|입을 ‘이’ 모양으로 하고 내는 ‘우’ 소리|입을 반쯤 벌리고 힘을 빼서 내는 ‘으’와 ‘어’ 사이의 소리|같은 모음이 두 번 이어지면 길게 늘이기|k는 숨을 거의 내보내지 않는 ‘ㄲ’에 가까운 소리, kh는 숨을 세게 내보내는 ‘ㅋ’ 소리|h가 붙으면 숨을 세게 내보내기. t·p는 숨을 내보내지 않기|코로 울리는 ‘ㅇ’ 받침 소리. 단어 첫머리에도 옴|성조. 기호가 없으면 평평하게, à는 낮게, â는 내려가게, á는 높게, ǎ는 올라가게';

  @override
  String get pronAspTitle => '숨을 내보내는 소리와 내보내지 않는 소리';

  @override
  String get pronAspBody =>
      'kh·th·ph·ch는 숨을 세게 내보내고, k·t·p·j는 숨을 거의 내보내지 않아요. 한국어의 거센소리와 된소리 차이에 가깝지만 완전히 같지는 않으며, 태국어에서는 서로 다른 단어가 돼요.';

  @override
  String get pronAspMeanings => '닭|달걀|눈|칠하다|던지다|데려가다';

  @override
  String get pronAspNote =>
      '입 앞에 손을 대고 말해 보세요. kh·th·ph에서는 바람이 느껴지고 k·t·p에서는 거의 느껴지지 않으면 잘 구별한 거예요.';

  @override
  String get pronLengthTitle => '장모음과 단모음';

  @override
  String get pronLengthBody =>
      'aa·ii처럼 같은 모음이 두 번 이어진 표기는 길게 늘여요. 길이만 달라도 서로 다른 단어가 돼요.';

  @override
  String get pronLengthMeanings => '들어가다|밥|그|하얗다';

  @override
  String get pronVowelTitle => '비슷한 모음 구별하기';

  @override
  String get pronVowelBody =>
      'e와 ɛ, o와 ɔ, u와 ʉ는 한국어로 옮기면 비슷하게 들릴 수 있어요. ɛ·ɔ는 입을 크게 벌리고, ʉ는 입을 ‘이’ 모양으로 하고 ‘우’라고 발음해요.';

  @override
  String get pronVowelMeanings => '아이|햇볕|책상|방|보다|손|돈|걷다';

  @override
  String get pronFinalTitle => '어말 k·t·p는 소리를 터뜨리지 않기';

  @override
  String get pronFinalBody =>
      '어말의 k·t·p는 조음 위치에서 막은 채 끝내고 뒤에 ‘으’ 모음을 붙이지 않아요. n과 ng도 구별해요.';

  @override
  String get pronFinalMeanings => '새|차|~와/과|접시|얇다';

  @override
  String get pronFinalNote => '태국 문자에서는 어말의 ด·ส·ช 등도 t, บ·พ 등도 p 소리가 돼요.';

  @override
  String get pronCasualTitle => '회화에서 달라지는 발음';

  @override
  String get pronCasualBody =>
      '회화에서는 표기된 발음과 다르게 말하는 경우가 많아요. r이 l로 바뀌거나, 자음이 두 개 이어질 때 뒤 자음이 탈락하거나, 성조가 바뀌기도 해요.';

  @override
  String get pronCasualMeanings => '사랑하다|공손함(남성)|~인가요?|나(여성)';

  @override
  String get pronCasualNote => '듣고 알아들을 수 있으면 충분해요. 억지로 따라 할 필요는 없어요.';

  @override
  String get guideRoleQuizWordOrder =>
      '순서 맞추기 퀴즈: 종합 퀴즈의 일부로 예문에 있는 네 단어를 올바른 순서로 배열해요. 답변 후 ‘어순 자세히 알아보기’에서 어순 가이드를 열 수 있어요.';

  @override
  String get guideHowSettingsGuides =>
      '‘태국 문자 가이드’, ‘발음 가이드’, ‘성조 가이드’, ‘어순 가이드’에서 문자·발음·성조·어순 규칙을 다시 볼 수 있어요.';

  @override
  String streakChipDays(int count) {
    return '$count일';
  }

  @override
  String streakTitle(int count) {
    return '예문 $count일 연속';
  }

  @override
  String streakBurstDays(int count) {
    return '$count일';
  }

  @override
  String streakBurstWeeks(int count) {
    return '$count주';
  }

  @override
  String get streakBurstMonth => '1개월';

  @override
  String get streakBurstDay1 => '멋진 시작이에요!';

  @override
  String get streakBurstDay2 => '오늘도 해냈어요!';

  @override
  String get streakBurstDay3 => '3일 연속, 멋져요!';

  @override
  String get streakBurstBack => '다시 와서 반가워요!';

  @override
  String get streakBurstKeep => '이대로 쭉!';

  @override
  String get streakBurstHabit => '습관이 되어 가요!';

  @override
  String get streakBurstHabitSolid => '이제 완전히 습관!';

  @override
  String get streakBurstBuilt => '꾸준함이 대단해요!';

  @override
  String get streakBurstRecord => '엄청난 기록이에요!';

  @override
  String get streakBurstLegend => '전설은 계속돼요!';

  @override
  String get streakPraiseWell => '잘했어요!';

  @override
  String get streakPraiseGreat => '대단해요!';

  @override
  String get streakPraiseAwesome => '최고예요!';

  @override
  String get streakPraiseSuper => '정말 최고예요!';

  @override
  String get streakPraiseAmazing => '정말 대단해요!';

  @override
  String get streakPraiseExcellent => '정말 훌륭해요!';

  @override
  String get streakPraiseRare => '보통이 아니에요!';

  @override
  String get streakPraiseGodTier => '신의 경지예요!';

  @override
  String get streakPraiseLegend => '이제 전설이에요!';

  @override
  String get streakRestart => '1개 만들면 다시 시작';

  @override
  String get streakStart => '오늘 예문 하나로 기록을 시작해요';

  @override
  String streakBest(int count) {
    return '최장 $count일';
  }

  @override
  String streakNextMilestone(int count, int target) {
    return '$target일까지 $count일 남음';
  }

  @override
  String get streakRescuePending => '오늘 낮 12시까지 1문제를 풀면 연속 기록이 이어져요';

  @override
  String get streakRescueNoticeTitle => '연속 기록, 아직 이어갈 수 있어요!';

  @override
  String streakRescueNoticeBody(int count) {
    return '$count일 연속 기록, 오늘 낮 12시까지 1문제만 풀면 이어져요';
  }

  @override
  String get streakRescueChannelName => '연속 기록 알림';

  @override
  String get streakRescueChannelDescription =>
      '하루 쉬었을 때 연속 기록을 이어갈 수 있는 기한을 알려 드려요';

  @override
  String get streakToday => '오늘';

  @override
  String get streakWeekdayLetters => '월화수목금토일';

  @override
  String get detailGuideTitle => '이 화면에서 할 수 있어요';

  @override
  String get detailGuideWords => '단어를 눌러 성조 규칙 보기';

  @override
  String get detailGuideWordsHint => '글자 조합으로 이 성조가 되는 이유를 설명해요';

  @override
  String get detailGuideUsage => '사용법 읽기';

  @override
  String get detailGuideUsageHint => '어떤 상황에서 쓰는지, 문체와 문화적 배경을 알 수 있어요';

  @override
  String get detailGuideBackToQuiz => '학습으로 돌아가 확인 퀴즈 풀기';

  @override
  String get vocabAllSentences => '모든 예문';

  @override
  String get vocabGuideTitle => '복습하는 법';

  @override
  String get vocabGuideMeaning => '원그래프는 단어를 외운 정도';

  @override
  String get vocabGuideMeaningHint => '퀴즈 결과에 따라 오르내려요';

  @override
  String get vocabGuideQuiz => '종합 퀴즈에 대비해 복습해요';

  @override
  String get vocabGuideQuizHint => '아직 못 외운 단어부터 출제돼요';

  @override
  String get vocabGuideRangeHint => '‘퀴즈에 나오기 쉬운 단어’는 대략적인 기준이에요';

  @override
  String get vocabQuizLikely => '퀴즈에 나오기 쉬운 단어';

  @override
  String get vocabQuizOthers => '그 외';

  @override
  String get vocabGuideTapWord => '단어를 눌러 예문 확인';

  @override
  String vocabGuideTapWordHint(String icon) {
    return '오른쪽 위 $icon에서 예문 목록도 볼 수 있어요';
  }

  @override
  String get vocabWordsMet => '단어를 만났어요';

  @override
  String vocabScoreValue(int score) {
    return '어휘 점수 $score';
  }

  @override
  String vocabRankValue(int rank) {
    return '어휘 순위 $rank';
  }

  @override
  String get vocabFilterAll => '전체';

  @override
  String get vocabMasterySeen => '보기만 함';

  @override
  String get vocabMasteryLearning => '외우는 중';

  @override
  String get vocabMasteryLearned => '외움';

  @override
  String vocabExamples(int count) {
    return '예문 $count개';
  }

  @override
  String get vocabEmpty => '아직 단어가 없어요';

  @override
  String get vocabSearchHint => '단어 검색';

  @override
  String get vocabSearchEmpty => '검색 결과가 없어요';

  @override
  String get vocabLearnedAdded => '‘외움’에 추가됐어요!';

  @override
  String get tipQuizPromptPron => '발음 팁';

  @override
  String get tipQuizPromptTone => '성조 팁';

  @override
  String get tipQuizPromptScript => '태국 문자 팁';

  @override
  String get tipQuizPromptWordOrder => '어순 팁';

  @override
  String tipQuizWordOrderQuestion(String meaning) {
    return '‘$meaning’을 나타내는 어순은?';
  }

  @override
  String get tipQuizW7Question => '‘가지 않았다’가 아니라 ‘갈 수 없다’는 어느 쪽일까요?';

  @override
  String get pronLearnMore => '발음 자세히 알아보기';

  @override
  String get tipQuizCompareQuestion => '두 단어의 차이는 무엇일까요?';

  @override
  String get tipQuizP1Question => '‘닭’과 ‘달걀’. 두 단어의 차이는 무엇일까요?';

  @override
  String get tipQuizP1Meanings => '닭|달걀';

  @override
  String get tipQuizP1Choices => '숨을 세게 내보내는지 여부|성조 높이|모음 길이|받침 자음';

  @override
  String get tipQuizP2Question => 'th의 h는 무엇을 나타낼까요?';

  @override
  String get tipQuizP2Choices =>
      '숨을 세게 내보내라는 표시|혀를 이 사이에 끼우기(영어의 th)|소리를 길게 내라는 표시|발음하지 않음';

  @override
  String get tipQuizP3Question => '‘들어가다’와 ‘밥’. 두 단어의 차이는 무엇일까요?';

  @override
  String get tipQuizP3Meanings => '들어가다|밥';

  @override
  String get tipQuizP3Choices => '모음 길이|숨을 세게 내보내는지 여부|성조 높이|받침 자음';

  @override
  String get tipQuizP4Question => '읽기에서 aa처럼 같은 모음이 두 번 이어지면 어떻게 할까요?';

  @override
  String get tipQuizP4Choices => '길게 늘여 발음하기|두 번 끊어서 발음하기|세게 발음하기|높게 발음하기';

  @override
  String get tipQuizP5Question => '‘햇빛’의 ɛ는 어떤 소리일까요?';

  @override
  String get tipQuizP5Choices =>
      '‘에’보다 입을 크게 벌린 소리|입술을 오므린 ‘에’ 소리|‘이’에 가까운 소리|코로 내는 ‘에’ 소리';

  @override
  String get tipQuizP6Question => '‘손’의 ʉ는 어떤 소리일까요?';

  @override
  String get tipQuizP6Choices =>
      '입을 ‘이’ 모양으로 하고 내는 ‘우’ 소리|입술을 둥글게 오므린 ‘우’ 소리|‘이’와 ‘우’를 이어서 내는 소리|코로 내는 ‘우’ 소리';

  @override
  String get tipQuizP7Question => '받침 k와 t는 어떻게 발음할까요?';

  @override
  String get tipQuizP7Choices =>
      '터뜨리지 않고 막아서 끝내며 모음을 붙이지 않기|뒤에 모음을 붙여 또렷하게 발음하기|g와 d처럼 유성음으로 발음하기|길게 늘여 발음하기';

  @override
  String get tipQuizP8Question => '‘접시’와 ‘연하다’. 두 단어의 차이는 무엇일까요?';

  @override
  String get tipQuizP8Meanings => '접시|연하다';

  @override
  String get tipQuizP8Choices => '받침 n과 ng|성조 높이|모음 길이|숨을 세게 내보내는지 여부';

  @override
  String get tipQuizP9Question => '‘돈’의 첫소리 ng는 어떻게 발음할까요?';

  @override
  String get tipQuizP9Choices =>
      '입을 벌린 채 코로 소리 내며 앞에 n 소리를 붙이지 않기|n 다음에 g 발음하기|g로 발음하기|발음하지 않기';

  @override
  String get tipQuizP11Question => '정중한 종결 표현 ครับ은 대화에서 어떻게 들리기 쉬울까요?';

  @override
  String get tipQuizP11Choices =>
      'kháp(r가 탈락)|khrâp(성조가 내려감)|khráap(길게 늘어남)|kráp(거센소리가 사라짐)';

  @override
  String get tipQuizT1Question => '태국어의 성조는 몇 개일까요?';

  @override
  String get tipQuizT1Choices => '5개|4개|6개|9개';

  @override
  String get tipQuizT5Question => '성조를 결정하는 것은 무엇일까요?';

  @override
  String get tipQuizT5Choices => '자음 분류×성조 기호×음절 유형|성조 기호만|모음만|문장 속 위치';

  @override
  String get tipQuizT6Question => '성조 기호가 없는 음절은 어떨까요?';

  @override
  String get tipQuizT6Choices => '조합에 따라 정해지는 성조가 있음|성조가 없음|항상 평성|항상 저성';

  @override
  String get tipQuizT7Question => '‘개’의 ห는 어떤 역할을 할까요?';

  @override
  String get tipQuizT7Choices =>
      '발음하지 않고 고자음 성조 규칙을 따르게 함|h로 발음함|모음을 길게 함|받침소리가 됨';

  @override
  String get tipQuizS1Question => '태국어 문장은 어떻게 쓸까요?';

  @override
  String get tipQuizS1Choices =>
      '왼쪽에서 오른쪽으로 쓰고 단어마다 띄어 쓰지 않음|오른쪽에서 왼쪽으로 씀|단어마다 띄어 씀|위에서 아래로 씀';

  @override
  String get tipQuizS2Question => '모음 기호는 어디에 붙을까요?';

  @override
  String get tipQuizS2Choices => '자음의 앞·뒤·위·아래 또는 자음을 둘러쌈|자음 뒤에만|자음 위에만|자음 앞에만';

  @override
  String get tipQuizS3Question => '‘아이’의 เ는 ด 앞에 써요. 소리는 어떤 순서로 읽을까요?';

  @override
  String get tipQuizS3Choices => 'd 다음에 e|e 다음에 d';

  @override
  String get tipQuizS4Question => 'อา에서 อ의 역할은 무엇일까요?';

  @override
  String get tipQuizS4Choices => '소리 없이 모음 기호를 받치는 자음|‘오’로 읽음|받침 n|성조 기호';

  @override
  String get tipQuizS5Question => 'ะ가 붙은 모음은 어떤 모음일까요?';

  @override
  String get tipQuizS5Choices => '짧은 모음|긴 모음|높은 성조|읽지 않음';

  @override
  String get tipQuizS6Question => '받침 ด는 어떤 소리일까요?';

  @override
  String get tipQuizS6Choices => 't|d|n|읽지 않음';

  @override
  String get tipQuizS7Question => '성조 기호는 몇 개일까요?';

  @override
  String get tipQuizS7Choices => '4개|2개|3개|5개';

  @override
  String get whatsNewTitle => '업데이트 안내';

  @override
  String whatsNewVersion(String version) {
    return '버전 $version';
  }

  @override
  String get whatsNewKindFeature => '새 기능';

  @override
  String get whatsNewKindImprovement => '개선';

  @override
  String get whatsNewKindBugFix => '버그 수정';

  @override
  String get whatsNewOk => '확인';

  @override
  String get whatsNew1450StreakTitle => '연속 기록을 더 쉽게 이어가요';

  @override
  String get whatsNew1450StreakBody =>
      '하루 쉬어도 다음 날 낮 12시까지 1문제를 풀면 연속 기록이 이어져요(7일에 1번까지).';
}
