/// Application-wide configuration settings
class AppConfig {
  AppConfig._();

  /// 環境判定（--dart-define=ENV=prod で本番）
  static const String env = String.fromEnvironment('ENV', defaultValue: 'dev');
  static bool get isProd => env == 'prod';
  static bool get isTester => env == 'tester';
  static bool get isDev => env != 'prod' && env != 'tester';

  /// App name
  static const String appName = 'まいにちタイ語';

  /// Database configuration
  static const String databaseName = 'thai_memo.db';
  static const int databaseVersion = 16;

  /// Background task configuration
  static const Duration backgroundTaskFrequency = Duration(hours: 24);

  /// UI configuration
  static const double defaultPadding = 16.0;
  static const double cardBorderRadius = 16.0;

  /// 例文カードなど、画面の主役になる面の角丸。
  static const double heroBorderRadius = 20.0;

  /// ボタン・入力欄の角丸。
  static const double buttonBorderRadius = 14.0;

  /// タップ領域の最小辺。
  static const double minTapTarget = 44.0;

  /// 画面端の余白。
  static const double screenPadding = 20.0;

  /// Secure storage keys
  static const String secureStorageLastGeneration = 'last_generation_timestamp';

  /// Legal URLs
  static const String privacyPolicyUrl =
      'https://thai-memo-prod.web.app/privacy-policy.html';
  static const String termsOfServiceUrl =
      'https://thai-memo-prod.web.app/terms.html';

  /// ご意見画面から開くアンケート（Google フォーム・日本語のみ）
  static const String feedbackSurveyUrl =
      'https://docs.google.com/forms/d/e/1FAIpQLSfZTGTaLV09snrns9prCrDq1k6y0Ln7A2kpLeV1wBkA-M5yGQ/viewform';

  /// Shared preferences keys
  static const String prefKeyFirstLaunch = 'is_first_launch';
  static const String prefKeyThemeMode = 'theme_mode';

  /// 前に起動したときの Analytics のインスタンスID（入れ直しの判定用）。
  static const String prefKeyAnalyticsInstanceId = 'analytics_instance_id';
  static const String prefKeyPreferredGenerationTime =
      'preferred_generation_time';

  /// 通知時刻の枠（"7:0,10:1,20:0"）と、それを最後にそろえたプラン（free/premium）
  static const String prefKeyNotifySlots = 'notify_slots';
  static const String prefKeyNotifySlotsPlan = 'notify_slots_plan';
  // 通知時刻をサーバーへ送れなかった印。次の起動で送り直す。
  static const String prefKeyNotifyHoursUnsynced = 'notify_hours_unsynced';

  /// 毎日例文のプッシュ通知を受け取るか（サーバー側 daily_reminder_enabled のミラー）
  static const String prefKeyDailyReminderEnabled = 'daily_reminder_enabled';

  /// 既存ユーザー向け移行処理の実施済みフラグ（初回導線を出し直さない）。
  static const String prefKeyCoachMarksMigrated = 'coach_marks_migrated';

  /// 端末内でタイ語を認識できないとき、Apple のサーバーで認識してよいか（iOS）。
  /// 未設定（一度も同意していない）と false（同意を取り消した）を分けて持つ。
  static const String prefKeyServerRecognition = 'server_recognition_consent';

  /// 端末の学習データの持ち主（最後にサインインしていた uid）。
  /// サインアウトでは消さず、別アカウントでサインインしたときだけ消すために使う。
  static const String prefKeyLocalDataOwnerUid = 'local_data_owner_uid';

  /// サインイン促進バナーを閉じた日時（epoch ms）
  static const String prefKeySignInReminderDismissedAt =
      'sign_in_reminder_dismissed_at';

  /// 毎日例文通知のコーチングダイアログ表示済みフラグ（設定画面の初回表示時に出す）
  static const String prefKeyNotificationCoachShown =
      'notification_coach_shown';

  /// 通知コーチングダイアログを再案内したときの [notificationCoachRepromptVersion]。
  static const String prefKeyNotificationCoachRepromptedVersion =
      'notification_coach_reprompted_version';

  /// 通知コーチングを断った人へ、もう一度だけ案内するリリースの印。
  ///
  /// リリースごとに再案内するかを決め、するときだけこの値を新しいバージョン名に
  /// 変える。端末に記録した値と違えば、設定タブを開いたときに一度だけ出し直す。
  /// null なら再案内しない。2026-11 に再案内は廃止した（案内は初回の1度だけ）。対象はOSの許可をまだ一度も求めていない人だけ
  /// （iOS は一度拒否されるとアプリから再要求できない）。
  // 再案内しないリリースでは null にするので nullable のまま置く。
  // ignore: unnecessary_nullable_for_final_variable_declarations
  static const String? notificationCoachRepromptVersion = null;

  /// アプリの言語（UI文言と訳文の両方）。初回起動時にストア地域から決め、
  /// 以降はこの値が真実（設定画面から変更可能）。
  static const String prefKeyAppLanguage = 'app_language';

  /// プレミアム体験の終了を通知済みか（起動時の案内を一度だけ出すため）
  static const String prefKeyPremiumTrialEndedNotified =
      'premium_trial_ended_notified';

  /// プレミアム体験の開放を通知済みか（後から配った既存ユーザー向けの案内）
  static const String prefKeyPremiumTrialStartedNotified =
      'premium_trial_started_notified';

  /// アップデートのお知らせ（WhatsNewDialog）を最後に出したバージョン。
  /// 新規インストールの初回起動でも、そのバージョンを記録して出さない。
  static const String prefKeyWhatsNewShownVersion = 'whats_new_shown_version';

  /// 買い切りへの無償移行の案内を、この端末で処理し終えたか。
  ///
  /// 対象（移行時点で課金中）だったかに関わらず、起動時に一度だけ決着させる。
  /// free のまま素通りした人にも立てるので、このリリース後に月額を買った人へ
  /// 無償移行が出ることはない。
  static const String prefKeyLifetimeMigrationNotified =
      'lifetime_migration_notified';

  /// 実際に案内を出したか（＝移行時点で課金していた人か）。
  /// 押し損ねた人・移行に失敗した人にだけ、設定にやり直し口を出すために使う。
  static const String prefKeyLifetimeMigrationOffered =
      'lifetime_migration_offered';

  /// ヒアリングの回答を保存するキーの接頭辞（`interview_level` など）。
  /// 使い道（セットの本数・語彙テストの省略・テーマ）は interview_screen.dart の冒頭。
  static const String prefKeyInterviewPrefix = 'interview_';

  /// ヒアリングの設問キー。prefs・Firestore・GA4 でこの並びを共有する。
  /// 設問を足したらここにも足す（[interviewQuestionKeys] にない回答は
  /// users doc へ上がらない）。
  static const List<String> interviewQuestionKeys = [
    'level',
    'goal',
    'struggle',
  ];

  /// ヒアリングを通過したか。全問スキップでも立てる。
  /// 「まだ来ていない人」と「答えずに抜けた人」を分けるために要る。
  static const String prefKeyInterviewCompleted = 'interview_completed';

  /// ヒアリングの回答を users doc へ書けたか。初回起動時に圏外だと書けないので、
  /// 立つまで起動のたびに送り直す。
  static const String prefKeyInterviewSynced = 'interview_synced';

  /// ヒアリングで「声調が難しい」と答えた人へ声調ガイドを勧めるカードを、
  /// 開いたか閉じたか。立ったら二度と出さない。
  static const String prefKeyToneGuideOfferDone = 'tone_guide_offer_done';

  /// 復習タブの案内を閉じたか。立ったら二度と出さない。
  static const String prefKeyVocabGuideDismissed = 'vocab_guide_dismissed';

  /// 今日タブを最後に開いた日時（ミリ秒）。30日以上あいた復帰の判定に使う。
  static const String prefKeyLastTodayVisitAt = 'last_today_visit_at';

  /// 復帰者へ語彙テストの受け直しを勧めるカードを出す状態か。
  /// 開くか閉じるまで立ったまま。
  static const String prefKeyVocabRetestOfferPending =
      'vocab_retest_offer_pending';

  /// quiz_offer(assigned)を送信済みの実験群。画面再生成での重複を防ぐ。
  static const String prefKeyQuizOfferAssignmentLoggedV1 =
      'quiz_offer_assignment_logged_v1';

  /// 最初の例文の ID（学習の手順カード・詳細の案内カードを出す例文）。
  /// 空文字は対象外（既存ユーザー）。
  static const String prefKeyFirstSentenceId = 'first_sentence_id';

  /// 学習の手順カードで済んだ手順（FirstSetStep.name の並び）。
  static const String prefKeyFirstStepsDone = 'first_steps_done';

  /// クローズドテストの特典を自動で配る期間が終わった（以後問い合わせない）。
  static const String prefKeyClosedTesterClaimEnded =
      'closed_tester_claim_ended';
}
