import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/config/app_config.dart';
import '../../core/constants/whats_new.dart';
import '../../core/constants/generation_constants.dart';
import '../../l10n/app_localizations.dart';
import '../../data/models/thai_sentence.dart';
import '../../data/datasources/backend_api_service.dart';
import '../providers/auth_provider.dart';
import '../../services/app_version_reporter.dart';
import '../../services/daily_sentence_service.dart';
import '../../services/firebase_auth_service.dart';
import '../../services/interview_reporter.dart';
import '../../services/onboarding_paywall.dart';
import '../../services/onboarding_progress_reporter.dart';
import '../../services/reinstall_detector.dart';
import '../../services/sentence_view_marker.dart';
import '../../services/streak_rescue_notifier.dart';
import '../../services/uvm_update_queue.dart';
import '../providers/daily_set_provider.dart';
import '../providers/learning_stage_provider.dart';
import '../providers/streak_provider.dart';
import '../providers/analytics_provider.dart';
import '../providers/sentence_provider.dart';
import '../providers/vocab_progress_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/subscription_provider.dart';
import '../providers/tts_provider.dart';
import '../providers/remaining_quota_provider.dart';
import '../widgets/floating_tab_bar.dart';
import '../widgets/premium_lifetime_migration_dialog.dart';
import '../widgets/premium_trial_ended_dialog.dart';
import '../widgets/premium_trial_started_dialog.dart';
import '../widgets/whats_new_dialog.dart';
import 'vocab_history_screen.dart';
import 'interview_screen.dart';
import 'notified_sentence_screen.dart';
import 'quick_guide_screen.dart';
import 'vocab_test_screen.dart';
import 'paywall_screen.dart';
import 'learning_screen.dart';
import 'settings_screen.dart';

/// Home screen with bottom navigation
class HomeScreen extends ConsumerStatefulWidget {
  static const routeName = 'home';

  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with WidgetsBindingObserver, RouteAware {
  int _currentIndex = 0;
  bool _initialLoadCompleted = false;

  /// この起動が新規インストール後の初回起動だったか。アップデートのお知らせを
  /// 出さない判定に使う（初めての人に「直しました」は意味がない）。
  bool _launchedAsFirst = false;
  Future<void>? _initialLoadFuture;
  final _dailySentenceService = DailySentenceService();
  final _learningKey = GlobalKey<LearningScreenState>();
  StreamSubscription<RemoteMessage>? _notificationOpenSubscription;
  Timer? _streakTimer;
  ModalRoute<dynamic>? _analyticsRoute;
  // dispose では ref を読めない（アカウント削除などで破棄されると例外になる）ので、
  // 購読した observer を持っておく。
  FirebaseAnalyticsObserver? _analyticsObserver;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _logCurrentTabScreen();
      // サーバーが「この端末のアプリが何を持っているか」を知るための記録。
      // 学習の導線とは無関係なので待たない。
      unawaited(AppVersionReporter().report());
      // 初回起動で書けなかったヒアリング回答を送り直す（送信済みなら何もしない）。
      unawaited(InterviewReporter().report());
      // 通信できずに端末へ溜まった既読を流す。
      unawaited(SentenceViewMarker.instance.flush());
      // 送れずに端末へ溜まったクイズ回答（語彙スコアの更新）を流す。
      unawaited(
          UvmUpdateQueue.instance.flush(BackendApiService().sendUvmPayload));
      _notificationOpenSubscription =
          FirebaseMessaging.onMessageOpenedApp.listen(
        (message) => _handleNotificationOpen(message, launch: 'resume'),
      );
      // 設定などから別アカウントへ切り替えたら、そのアカウントの続き
      // （配信・進行位置）を読み込み直す。端末データは切替時に消えている。
      ref.listenManual(accountSwitchEpochProvider, (_, __) {
        if (_initialLoadCompleted && mounted) unawaited(_reloadToday());
        unawaited(ref.read(streakProvider.notifier).syncFromCloud());
      });
      // 後ろで取り込んだ別端末の進行位置を、例文を読んでいる間だけ反映する。
      ref.listenManual(dailySetProvider, (previous, next) {
        if (!_initialLoadCompleted) return;
        final current = next.current;
        if (current == null || current.id == previous?.current?.id) return;
        _showIfNotVisible(current);
      });
      // 連続日数・通知設定・言語が変わるたびに、救済の案内を予約し直す。
      ref.listenManual(streakProvider, (_, __) => _scheduleStreakRescue());
      ref.listenManual(
        settingsControllerProvider
            .select((s) => (s.dailyReminderEnabled, s.appLanguage)),
        (_, __) => _scheduleStreakRescue(),
      );
      _scheduleStreakRescue();
      StreakRescueNotifier.instance.onTap = _onStreakRescueTap;
      _scheduleStreakRefresh();
      unawaited(ref.read(streakProvider.notifier).syncFromCloud());
      _loadInitialSentenceThenHandleNotification();
      // remaining_sentences監視: 0→正数（dailyBatchリセット）で自動読み込み
      ref.listenManual(remainingSentencesProvider, (prev, next) {
        if (!_initialLoadCompleted) return;
        if (!changedFromNoRemainingToAvailable(prev, next)) return;

        final data = ref.read(userDocProvider).valueOrNull;
        final isGenerated =
            (data?['daily_sentence_generated'] as bool?) ?? false;
        if (shouldAutoLoadAfterSentenceQuotaRefresh(
          previous: prev,
          next: next,
          dailySentenceGenerated: isGenerated,
          hasActiveSet: ref.read(dailySetProvider).isActive,
        )) {
          // dailyBatchリセット時は、進行中セットが無い場合だけ新日の例文を生成。
          // 購入・復元などでquotaだけ戻った場合は当日生成済みフラグを尊重する。
          ref.read(sentenceControllerProvider.notifier).loadOrGenerateToday(
                dailySentenceGenerated: false,
                generationParams: ref.read(generationParamsProvider),
              );
          ref.invalidate(allSentencesProvider);
        }
      });
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route == null || identical(route, _analyticsRoute)) return;
    final observer = ref.read(analyticsServiceProvider).observer;
    if (_analyticsRoute != null) observer.unsubscribe(this);
    _analyticsRoute = route;
    _analyticsObserver = observer;
    observer.subscribe(this, route);
  }

  @override
  void didPopNext() {
    // 詳細画面などから戻ったとき、root route の「/」ではなく現在のタブを送る。
    _logCurrentTabScreen();
  }

  @override
  void dispose() {
    _notificationOpenSubscription?.cancel();
    _streakTimer?.cancel();
    // 作り直された HomeScreen が先に登録していれば、そちらを残す。
    if (StreakRescueNotifier.instance.onTap == _onStreakRescueTap) {
      StreakRescueNotifier.instance.onTap = null;
    }
    _analyticsObserver?.unsubscribe(this);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // 日をまたいで開き直したとき、連続日数の「今日」を進める。
      final streak = ref.read(streakProvider.notifier);
      unawaited(streak.refresh().then((_) => streak.syncFromCloud()));
      _scheduleStreakRefresh();
      _checkAndReloadIfNeeded();
    }
  }

  /// 開いたまま0時・救済の期限を越えたとき、連続日数を数え直す。
  void _scheduleStreakRefresh() {
    _streakTimer?.cancel();
    final now = DateTime.now();
    _streakTimer = Timer(
      nextStreakBoundary(now).difference(now) + const Duration(seconds: 1),
      () {
        unawaited(ref.read(streakProvider.notifier).refresh());
        _scheduleStreakRefresh();
      },
    );
  }

  void _onStreakRescueTap() {
    if (mounted) _openLearningTab();
  }

  void _scheduleStreakRescue() {
    final settings = ref.read(settingsControllerProvider);
    final streak = ref.read(streakProvider);
    unawaited(StreakRescueNotifier.instance.update(
      at: settings.dailyReminderEnabled
          ? streakRescueNoticeAt(streak, DateTime.now())
          : null,
      days: streak.current,
      l10n: lookupL10n(Locale(settings.appLanguage.code)),
    ));
  }

  /// 配信された今日の例文を取り込む。
  ///
  /// 通知をタップせずに開いたとき（[sentenceId] なし）も、未読の配信があれば
  /// 通知の例文の画面を開く。
  ///
  /// 複数日ぶん溜まっていても取りこぼさない。結果は取り込んだ全セットの
  /// 論理和で返す（[DeliveredOutcome] を参照）。
  Future<DeliveredOutcome> _showDeliveredIfAny({
    String? sentenceId,
  }) async {
    // 自分で生成した例文・ほかの端末でのお気に入りと削除もここで反映される。
    final synced = await _dailySentenceService.syncAll(sentenceId: sentenceId);
    if (synced.historyChanged && mounted) {
      ref.invalidate(allSentencesProvider);
      ref.invalidate(sentenceCountProvider);
    }
    var result = noDelivery;
    for (final delivered in synced.sets) {
      if (!mounted) break;
      result = mergeDeliveredOutcome(
        result,
        await _acceptDeliveredSet(delivered),
      );
    }
    if (sentenceId == null && mounted) _openUnreadDelivery(synced.sets);
    return result;
  }

  /// 新しく届いていた未読の例文を、通知をタップしたときと同じ画面で開く。
  ///
  /// ほかの画面やシート（課金・発音練習など）が重なっているときは割り込まない。
  /// その例文は学習タブのセットか待機列に入っている。
  void _openUnreadDelivery(List<DailySentenceSet> sets) {
    if (ModalRoute.of(context)?.isCurrent != true) return;
    final state = ref.read(sentenceControllerProvider);
    final sentence = unreadDeliveryToOpen(
      sets,
      handledIds: _handledNotifiedIds,
      visibleId: _currentIndex == 0 &&
              _isOnLearningSentenceStage &&
              state is SentenceStateSuccess
          ? state.sentence.id
          : null,
    );
    if (sentence == null) return;
    _handledNotifiedIds.add(sentence.id!);
    unawaited(ref.read(ttsServiceProvider).stopAll());
    _pushNotifiedSentence(Future.value(sentence), id: sentence.id!);
  }

  Future<DeliveredOutcome> _acceptDeliveredSet(
    DailySentenceSet delivered,
  ) async {
    final activeSet = ref.read(dailySetProvider);
    // 同じ通知をもう一度開いても、途中まで進めたカーソルを先頭へ戻さない。
    if (isSameDailySet(activeSet, delivered)) {
      return (
        displayed: _showIfNotVisible(activeSet.current!),
        imported: true,
      );
    }

    // フォアグラウンド復帰と通知タップは同時に走りうる。進行中セットを新着で
    // 上書きすると、残りの例文が履歴にしか残らず「飛ばされた」ように見えるため、
    // 消化中なら次のセットとして永続化し、表示は奪わない。
    final queued = activeSet.isActive;
    final accepted =
        await ref.read(dailySetProvider.notifier).acceptDeliveredSet(
              setId: delivered.setId,
              sentences: delivered.sentences,
            );
    // 断られたもの（古い通知の再タップ）を表示すると、終わったセットの例文が
    // 復活する。待機列へ回したぶんは「取り込んだ」として数える。
    if (!mounted || !accepted) {
      return (displayed: false, imported: queued);
    }
    final shown = ref.read(dailySetProvider).current ?? delivered.first;
    return (
      displayed: _showIfNotVisible(shown),
      imported: true,
    );
  }

  /// 表示中の例文と違うときだけ差し替える。同じものを入れ直すと画面が瞬く。
  ///
  /// クイズを解いている最中は差し替えない。裏の例文だけ変わると、いま答えて
  /// いる問題と本文がずれる。
  ///
  /// 戻り値は、その例文が画面に出ているか。差し替えを見送ったのに「出した」と
  /// 答えると、呼び出し側は何も表示されていない画面のまま先へ進んでしまう。
  bool _showIfNotVisible(ThaiSentence sentence) {
    if (!(_learningKey.currentState?.isOnSentenceStage ?? true)) return false;
    final current = ref.read(sentenceControllerProvider);
    if (current is SentenceStateSuccess && current.sentence.id == sentence.id) {
      return true;
    }
    ref.read(sentenceControllerProvider.notifier).showSentence(sentence);
    ref.invalidate(allSentencesProvider);
    return true;
  }

  /// 別端末（iPhone と iPad など）で進んだ位置とまとめクイズを取り込む。
  ///
  /// 読んでいる位置まで合わせるのは例文の段にいるときだけ。クイズを解いている
  /// 最中に裏のセットを動かすと、解き終えたあとの「次へ」が別の1本を指す。
  /// 例文の差し替えは initState のリスナーが拾う。
  Future<void> _adoptProgressFromOtherDevices() async {
    if (!mounted) return;
    final adopt = _learningKey.currentState?.isOnSentenceStage ?? true;
    await ref.read(dailySetProvider.notifier).syncFromCloud(adopt: adopt);
    if (!mounted || !adopt) return;
    await _shrinkSetToCurrentSize();
    if (!mounted) return;
    await _learningKey.currentState?.restoreProgress();
  }

  /// 読みかけのセットが今の本数（入門者は語彙スコアに応じて2〜4本）より長ければ
  /// 縮める。本数を減らす前の5本セットで止まっている人を、まとめクイズへ早く
  /// 届かせるため。users doc が読めなければ何もしない。
  Future<void> _shrinkSetToCurrentSize() async {
    final UserDocSnapshot snapshot;
    try {
      snapshot = await ref.read(userDocSnapshotProvider.future);
    } catch (_) {
      return;
    }
    final data = snapshot.data;
    if (data == null || !mounted) return;
    await ref
        .read(dailySetProvider.notifier)
        .shrinkActiveSet(learningSetSizeFor(data));
  }

  /// 初回ロードと通知タップ処理を直列化する。
  ///
  /// 並行させると sync() が二重に走り、通知経由で表示した配信例文を
  /// 初回ロード側の loadOrGenerateToday が上書きしてしまう。
  /// 初回起動時はヒアリング等の push 中に popUntil が走る危険もある。
  Future<void> _loadInitialSentenceThenHandleNotification() async {
    await runInitialLoad(
      load: _checkFirstLaunchAndLoadSentence,
      recover: _recoverAfterInitialLoadFailure,
      markCompleted: () => _initialLoadCompleted = true,
    );
    // 起動時の復元は端末の記録から出す（通信を待たない）。別端末のほうが
    // 先へ進んでいれば、表示してから追いつかせる。
    if (_initialLoadCompleted) unawaited(_adoptProgressFromOtherDevices());

    await _handleInitialNotificationOpen();
    await _maybeShowPremiumTrialStarted();
    await _maybeShowPremiumTrialEnded();
    await _maybeShowLifetimeMigration();
    await _maybeShowWhatsNew();
  }

  /// サンプル表示から本人がやり直す導線。起動時と同じ手順（配信の取り込み →
  /// 前回の続き → 生成）をもう一度通す。
  Future<void> _reloadToday() async {
    try {
      await _loadTodaySentence();
    } catch (e) {
      debugPrint('HomeScreen: reload failed: $e');
      await _recoverAfterInitialLoadFailure();
    }
  }

  /// 起動ロードが落ちたときの最後の受け皿。ローカルの最新例文（無ければ空）を出す。
  Future<void> _recoverAfterInitialLoadFailure() async {
    if (!mounted) return;
    if (ref.read(sentenceControllerProvider) is SentenceStateSuccess) return;
    await ref.read(sentenceControllerProvider.notifier).loadMostRecent();
  }

  /// 後から配られたプレミアム体験の開放を、最初の起動で一度だけ知らせる。
  ///
  /// 黙って配ると本人は増えたことに気づかず、終了ダイアログで初めて「失った」と
  /// 知らされる。それでは体験させたことにならないので、開放側にも案内を出す。
  ///
  /// 開放と終了が同じ起動で両方立つことはない（体験中は premium_trial_ended_at が
  /// まだ無く、終了後は premiumTrialActive が false になる）が、順序として
  /// 開放を先に呼ぶ。
  Future<void> _maybeShowPremiumTrialStarted() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted ||
        (prefs.getBool(AppConfig.prefKeyPremiumTrialStartedNotified) ??
            false)) {
      return;
    }
    await ref.read(userDocSnapshotProvider.future);
    if (!mounted) return;

    // 一括配布で配られた人だけが対象。
    if (ref.read(premiumTrialBackfilledAtProvider).valueOrNull == null) return;
    // 配布後に起動しないまま期限が切れた人には、開放を伝えても意味がない。
    // 何も持っていない状態で「開放しました」と言うことになる。
    if (!ref.read(trialActiveProvider)) return;

    if (ModalRoute.of(context)?.isCurrent != true) return;

    final expiresAt = ref.read(premiumTrialExpiresAtProvider).valueOrNull;
    if (expiresAt == null) return;
    unawaited(
      ref
          .read(analyticsServiceProvider)
          .logPremiumTrialStarted(action: 'shown'),
    );
    await showPremiumTrialStartedDialog(
      context,
      days: legacyPremiumTrialDays,
    );
    await prefs.setBool(AppConfig.prefKeyPremiumTrialStartedNotified, true);
  }

  /// プレミアム体験が切れていたら、最初の起動で一度だけ知らせて登録へ誘導する。
  ///
  /// 黙って機能が減ると不具合に見えるので、終了そのものを伝えることが主目的。
  /// 表示できなかった場合はフラグを立てないので、次の起動で出し直される。
  ///
  /// 期限そのものではなく premium_trial_ended_at（期限切れ後の最初の日次リセットで
  /// dailyBatch が刻む）で判定する。期限切れ当日はまだ premium の回数が残っており、
  /// 何も失っていないうちに「終了しました」と言うと嘘になる。
  Future<void> _maybeShowPremiumTrialEnded() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted ||
        (prefs.getBool(AppConfig.prefKeyPremiumTrialEndedNotified) ?? false)) {
      return;
    }
    // users doc が届く前に読むと常に「判定不能」で素通りしてしまう。
    await ref.read(userDocSnapshotProvider.future);
    if (!mounted) return;

    // トライアルを持たない旧ユーザーには出さない。
    if (ref.read(premiumTrialEndedAtProvider).valueOrNull == null) return;
    if (ref.read(effectivePremiumProvider)) return;

    if (ModalRoute.of(context)?.isCurrent != true) return;

    // premium_trial_ended_at は旧サーバー体験にしか付かない。
    // ストアの無料トライアルとは重ならないため、旧体験の終了時だけ
    // 減る機能を説明してプランへ案内する。
    final analytics = ref.read(analyticsServiceProvider);
    unawaited(analytics.logPremiumTrialEnded(action: 'shown'));

    final openPaywall = await showPremiumTrialEndedDialog(context);
    unawaited(
      analytics.logPremiumTrialEnded(
        action: openPaywall ? 'accepted' : 'dismissed',
      ),
    );
    await prefs.setBool(AppConfig.prefKeyPremiumTrialEndedNotified, true);
    if (!mounted) return;
    // 体験中に選んだテーマは free では効かない。表示と実際の生成を揃える。
    await ref
        .read(settingsControllerProvider.notifier)
        .setGenerationParam('topic', null);
    if (!openPaywall || !mounted) return;
    await PaywallScreen.show(context, source: 'trial_ended');
  }

  /// 月額を買ってくださった方に、買い切りへの無償移行を案内する。
  /// いま継続中の方に加えて、過去に買って期限が切れた方も対象。
  ///
  /// 買い切りプランを出したこと自体を知る機会がここしか無いので、起動時に
  /// 割り込んで伝える。案内は一度だけ（押し損ねた人・移行に失敗した人は
  /// 設定のプラン欄から入り直せる）。
  Future<void> _maybeShowLifetimeMigration() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted ||
        (prefs.getBool(AppConfig.prefKeyLifetimeMigrationNotified) ?? false)) {
      return;
    }
    // users doc が届く前に読むと、常に「対象外」で素通りしてしまう。
    await ref.read(userDocSnapshotProvider.future);
    if (!mounted) return;

    if (!ref.read(lifetimeMigrationEligibleProvider)) {
      // 対象外（名簿に無い人）にも「案内は済んだ」と記録して閉じる。ここを
      // 開けたままにすると、このリリース後に月額を買った人にまで無償移行が
      // 出てしまう。案内はあくまで、出した時点で続けてくださっていた方向け。
      await prefs.setBool(AppConfig.prefKeyLifetimeMigrationNotified, true);
      return;
    }
    if (ModalRoute.of(context)?.isCurrent != true) return;

    // 出した時点で立てる。移行に失敗しても起動のたびに割り込まない
    //（やり直しは設定から）。
    await prefs.setBool(AppConfig.prefKeyLifetimeMigrationNotified, true);
    await prefs.setBool(AppConfig.prefKeyLifetimeMigrationOffered, true);
    if (!mounted) return;

    await showLifetimeMigrationFlow(
      context,
      migrate: () =>
          ref.read(subscriptionControllerProvider.notifier).migrateToLifetime(),
    );
  }

  /// アップデート内容を、そのバージョンの最初の起動で一度だけ知らせる。
  ///
  /// お知らせのバージョン（whats_new.dart）とアプリのバージョンが一致するとき
  /// だけ出す。新規インストールの人には出さず、出したことにして閉じる。
  Future<void> _maybeShowWhatsNew() async {
    final whatsNew = currentWhatsNew(L10n.of(context));
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getString(AppConfig.prefKeyWhatsNewShownVersion) ==
        whatsNew.version) {
      return;
    }
    final info = await PackageInfo.fromPlatform();
    if (info.version != whatsNew.version) return;
    if (_launchedAsFirst) {
      await prefs.setString(
          AppConfig.prefKeyWhatsNewShownVersion, whatsNew.version);
      return;
    }
    if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;

    await prefs.setString(
        AppConfig.prefKeyWhatsNewShownVersion, whatsNew.version);
    if (!mounted) return;
    await showWhatsNewDialog(context, whatsNew);
  }

  Future<void> _handleInitialNotificationOpen() async {
    final message = await FirebaseMessaging.instance.getInitialMessage();
    if (message != null) {
      await _handleNotificationOpen(message, launch: 'cold');
    }
  }

  /// 通知で開いた例文の画面。続けて別の通知を開いたら入れ替える。
  Route<void>? _notifiedRoute;
  String? _notifiedId;

  /// この起動で開いた通知の例文。タップと復帰時の取り込みは同時に走るので、
  /// 閉じたあとに同じ例文をもう一度開かないために覚えておく。
  final _handledNotifiedIds = <String>{};

  /// 通知の例文を、いまの画面の上に重ねて開く。
  ///
  /// 下の画面（クイズの途中など）には触らないので、閉じれば元の所へ戻る。
  /// 端末にまだ無い例文は、開いた画面で取り込みを待つ。
  Future<void> _handleNotificationOpen(
    RemoteMessage message, {
    required String launch,
  }) async {
    if (!_isDailySentenceNotification(message) || !mounted) return;
    unawaited(ref.read(analyticsServiceProvider).logNotificationOpen(
          launch: launch,
          bodyArm: message.data['body_arm']?.toString() ?? 'none',
        ));
    final id = message.data['sentence_id']?.toString() ?? '';
    if (id.isEmpty) {
      await _showDeliveredIfAny();
      return;
    }
    _handledNotifiedIds.add(id);
    // 起動時の取り込みが先に開いていれば、そのままにする。
    if (_notifiedId == id && (_notifiedRoute?.isActive ?? false)) return;
    unawaited(ref.read(ttsServiceProvider).stopAll());

    final local = await _localSentence(id);
    if (!mounted) return;
    if (_isShowingSentence(id)) {
      unawaited(_showDeliveredIfAny(sentenceId: id));
      return;
    }
    if (local != null) {
      _pushNotifiedSentence(Future.value(local), id: id);
      unawaited(_showDeliveredIfAny(sentenceId: id));
      return;
    }

    final onLearningTab =
        _currentIndex == 0 && ModalRoute.of(context)?.isCurrent == true;
    final loaded = Completer<ThaiSentence?>();
    final route = _pushNotifiedSentence(loaded.future, id: id);
    ThaiSentence? sentence;
    try {
      await _showDeliveredIfAny(sentenceId: id);
      sentence = await _localSentence(id);
    } catch (e) {
      debugPrint('HomeScreen: notified sentence failed: $e');
    }
    // 取り込んだ例文がそのまま今日の1本目になったなら、重ねる意味がない。
    if (mounted && onLearningTab && route.isActive && _isSentenceInFeed(id)) {
      Navigator.of(context).removeRoute(route);
    }
    loaded.complete(sentence);
  }

  Future<ThaiSentence?> _localSentence(String id) async {
    try {
      return await ref.read(sentenceRepositoryProvider).getSentenceById(id);
    } catch (_) {
      return null;
    }
  }

  Route<void> _pushNotifiedSentence(
    Future<ThaiSentence?> sentence, {
    required String id,
  }) {
    final navigator = Navigator.of(context);
    final previous = _notifiedRoute;
    if (previous != null && previous.isActive) navigator.removeRoute(previous);
    final route = MaterialPageRoute<void>(
      settings: const RouteSettings(name: NotifiedSentenceScreen.routeName),
      builder: (_) => NotifiedSentenceScreen(sentence: sentence),
    );
    _notifiedRoute = route;
    _notifiedId = id;
    unawaited(navigator.push(route));
    return route;
  }

  /// その例文が、学習タブの全画面の例文に出ているか（タブや重なりは見ない）。
  bool _isSentenceInFeed(String id) {
    final state = ref.read(sentenceControllerProvider);
    return _isOnLearningSentenceStage &&
        ref.read(learnFeedVisibleProvider) &&
        state is SentenceStateSuccess &&
        state.sentence.id == id;
  }

  /// その例文が、いま目の前に出ているか。
  bool _isShowingSentence(String id) =>
      _currentIndex == 0 &&
      ModalRoute.of(context)?.isCurrent == true &&
      _isSentenceInFeed(id);

  bool get _isOnLearningSentenceStage =>
      _learningKey.currentState?.isOnSentenceStage ?? true;

  bool _isDailySentenceNotification(RemoteMessage message) {
    return message.data['type'] == 'daily_sentence';
  }

  void _openLearningTab() {
    Navigator.of(context).popUntil((route) => route.isFirst);
    if (_currentIndex != 0) {
      setState(() => _currentIndex = 0);
      _logCurrentTabScreen(index: 0);
    }
  }

  /// アプリ復帰時にFirestoreフラグを確認し、未生成なら再ロード
  Future<void> _checkAndReloadIfNeeded() async {
    // 初回ロードが完了する前はスキップ（_checkFirstLaunchAndLoadSentenceとの二重生成を防ぐ）
    if (!_initialLoadCompleted) return;

    // 圏外のあいだに溜まったクイズ回答を流す。
    unawaited(
        UvmUpdateQueue.instance.flush(BackendApiService().sendUvmPayload));

    // 別端末で進んだ位置は後ろで取り込む。待たないのは、通信が遅いあいだ
    // 端末の続きを表示できないほうが困るため。
    unawaited(_adoptProgressFromOtherDevices());

    // 生成中ならスキップ
    final currentState = ref.read(sentenceControllerProvider);
    if (currentState is SentenceStateLoading) {
      return;
    }

    // 裏に回っている間に配信されていれば、それに差し替える
    if ((await _showDeliveredIfAny()).imported) return;

    final data = (await ref.read(userDocSnapshotProvider.future)).data;
    final isGenerated = (data?['daily_sentence_generated'] as bool?) ?? false;

    // 今日の生成済みフラグが立っていて表示成功状態なら、そのまま維持する
    if (isGenerated && currentState is SentenceStateSuccess) {
      return;
    }

    // 日付が変わると daily_sentence_generated は false へ戻る。セットの途中で
    // ここを通ると新しいセットを生成してしまい、開いた瞬間に例文が切り替わって
    // 残りが飛ばされる。消化しきってから次を出す。
    if (!isGenerated && !ref.read(dailySetProvider).isActive) {
      ref.read(sentenceControllerProvider.notifier).loadOrGenerateToday(
            dailySentenceGenerated: false,
            generationParams: ref.read(generationParamsProvider),
          );
      ref.invalidate(allSentencesProvider);
    }
  }

  /// 入れ直し・機種変更なら記録する。初回導線の離脱と見分けるため。
  Future<void> _logReinstall({required bool isFirstLaunch}) async {
    final analytics = ref.read(analyticsServiceProvider);
    final value = await detectReinstall(
      prefs: await SharedPreferences.getInstance(),
      instanceId: await analytics.appInstanceId(),
      isFirstLaunch: isFirstLaunch,
      signedInThisLaunch:
          FirebaseAuthService.instance.signedInAnonymouslyThisLaunch,
    );
    if (value == null) return;
    await analytics.logStartup(action: 'reinstall', value: value);
  }

  /// Check if first launch and load sentence
  Future<void> _checkFirstLaunchAndLoadSentence() async {
    // 設定の読み込み完了を待ってから判定する
    await ref.read(settingsControllerProvider.notifier).initialized;
    final isFirstLaunch = ref.read(isFirstLaunchProvider);
    _launchedAsFirst = isFirstLaunch;
    unawaited(ref.read(analyticsServiceProvider).logStartup(
          action: 'home',
          value: isFirstLaunch ? 'first_launch' : 'returning',
        ));
    unawaited(_logReinstall(isFirstLaunch: isFirstLaunch));

    if (isFirstLaunch) {
      var existingAccount = false;
      if (mounted) {
        // まずヒアリング。本人の状況を聞いてから説明書・語彙テストへ入る。
        // 前置きの1枚から既存アカウントにも入れる。
        await Navigator.push<void>(
          context,
          MaterialPageRoute(
            settings: const RouteSettings(name: InterviewScreen.routeName),
            builder: (context) => InterviewScreen(
              onComplete: () => Navigator.pop(context),
              onExistingAccount: () {
                existingAccount = true;
                Navigator.pop(context);
              },
            ),
          ),
        );
      }
      // 別の端末で使っていたアカウントで入った人は、ヒアリング・語彙テストを
      // 済ませている。続きはクラウドから戻す（_loadTodaySentence）。
      if (existingAccount) {
        ref.read(settingsControllerProvider.notifier).completeFirstLaunch();
        // 初回のペイウォールを見る前に端末を替えた人は、こちらで出す。
        unawaited(_carryOverOnboardingPaywall());
      } else {
        // ガイド・語彙テストを進めている間に回答を送る。セット本数の判定にも
        // interview.level を使うため、初回生成の直前ではこの着地を待つ。
        final interviewReport = InterviewReporter().report();
        // 生成まで届かなかった人がどの画面で閉じたかを1人ずつ追うための記録。
        const progress = OnboardingProgressReporter();

        // 「まったく初めて」の人には語彙テストを出さない（下）。
        final skipVocabTest = await _savedLevel() == 'none';

        if (mounted) {
          unawaited(progress.mark('guide_open'));
          // 先に使い方の簡易版（1画面）を見せる。語彙テストは「何を測るのか」が
          // 分かってからのほうが、意味の分からない4択を突然出されるより降りられにくい。
          // 全文のガイドは初回に出すと読まれずに飛ばされていた（英語62%）ので、
          // 簡易版から第3章へ案内し、設定からも読めるようにしてある。
          await Navigator.push<void>(
            context,
            MaterialPageRoute(
              settings: const RouteSettings(name: QuickGuideScreen.routeName),
              builder: (context) => QuickGuideScreen(
                measureNext: !skipVocabTest,
                onDone: () => Navigator.pop(context),
              ),
            ),
          );
          unawaited(progress.mark('guide_done'));
        }

        // 最後に語彙テスト（任意）。生成の開始はこの後まで待つ。key_word は
        // estimated_vocab の帯から選ぶので、測る前に始めると初回の1文だけ
        // 0 語相当の難度で出てしまう。受けずに進んだ人は 0 語から始まる。
        //
        // ヒアリングで「まったく初めて」と答えた人には出さない。prod では
        // 受けた全員（17人）が 0 語で、測っても受けない人と同じ 0 語から
        // 始まる。最初の体験が「0語」の結果画面になるだけなので省く。
        // 設定からはいつでも受けられる。
        if (mounted && skipVocabTest) {
          unawaited(progress.mark('vocab_test_auto_skip'));
          unawaited(ref
              .read(analyticsServiceProvider)
              .logVocabTest(action: 'auto_skip', source: 'onboarding'));
        } else if (mounted) {
          unawaited(progress.mark('vocab_test_open'));
          await Navigator.push<void>(
            context,
            MaterialPageRoute(
              settings: const RouteSettings(name: VocabTestScreen.routeName),
              builder: (context) => VocabTestScreen(
                source: 'onboarding',
                onFinished: (_) => Navigator.pop(context),
              ),
            ),
          );
          unawaited(progress.mark('vocab_test_done'));
        }

        // クローズドテストのテスターは、ここで体験を受け取ってプレミアムになる。
        // ペイウォールはここでは出さず、最初のまとめクイズのあとで出す
        // （onboarding_paywall.dart）。何も体験する前に値段を見せると、
        // 最初の例文に届く前に閉じられていた。
        await _claimClosedTesterTrial();
        await markOnboardingPaywallPending();

        unawaited(progress.mark('generate_start'));

        // 生成開始。ここから先は学習画面のローディングで待たせる。
        _initialLoadFuture ??= runInitialGenerationAfterInterviewReport(
          report: interviewReport,
          generate: () async => _applyInterviewTopicAndLoad(await _savedGoal()),
        );
      }

      // 初回起動完了を記録
      ref.read(settingsControllerProvider.notifier).completeFirstLaunch();
    } else if (!ref.read(effectivePremiumProvider)) {
      // 初回起動を済ませたあとにテスターになった人にも配る。
      unawaited(_claimClosedTesterTrial());
    }

    if (!mounted) return;

    await (_initialLoadFuture ??= _loadTodaySentence());

    if (!mounted) return;

    // 履歴を更新
    ref.invalidate(allSentencesProvider);
  }

  Future<void> _carryOverOnboardingPaywall() async {
    try {
      final data = (await ref.read(userDocSnapshotProvider.future)).data;
      if (onboardingPaywallUnfinished(data)) {
        await markOnboardingPaywallPending();
      }
    } catch (e) {
      debugPrint('carryOverOnboardingPaywall failed: $e');
    }
  }

  /// クローズドテストのテスター特典を受け取る。体験を持っていれば true。
  ///
  /// 製品版の公開前に本番アプリを Android に入れられるのはテスターだけなので、
  /// サーバーは Android アプリからの呼び出しに体験を配る（closed_tester.go）。
  /// 配る期間が終わったと返されたら、以後は問い合わせない。失敗しても学習は
  /// 止めない（ペイウォールが出るだけ）。
  Future<bool> _claimClosedTesterTrial() async {
    if (defaultTargetPlatform != TargetPlatform.android) return false;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getBool(AppConfig.prefKeyClosedTesterClaimEnded) ?? false) {
        return false;
      }
      if (FirebaseAuth.instance.currentUser == null) return false;
      final result = await BackendApiService()
          .claimClosedTesterTrial()
          .timeout(const Duration(seconds: 10));
      if (!result.active) {
        await prefs.setBool(AppConfig.prefKeyClosedTesterClaimEnded, true);
      }
      return result.granted;
    } catch (e) {
      debugPrint('claimClosedTesterTrial failed: $e');
      return false;
    }
  }

  /// 端末に残っているヒアリングの用途（interview.goal）。未回答なら null。
  Future<String?> _savedLevel() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('${AppConfig.prefKeyInterviewPrefix}level');
  }

  Future<String?> _savedGoal() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('${AppConfig.prefKeyInterviewPrefix}goal');
  }

  /// ヒアリングで申告した用途に関連するテーマを1つ引き、テーマ設定に入れてから
  /// 初回例文を生成する。
  ///
  /// 以後の変更は本人がテーマ選択UIでやる。ここで設定に入れておくと、次の
  /// テーマが画面に出るし、毎日配信（preferred_topic）にも同じテーマが乗る。
  /// テーマ選択の利用率を水増ししないよう、設定変更イベントは送らない。
  Future<void> _applyInterviewTopicAndLoad(String? goal) async {
    final topic = GenerationConstants.topicForInterviewGoal(goal);
    if (topic != null) {
      await ref
          .read(settingsControllerProvider.notifier)
          .setGenerationParam('topic', topic, logChange: false);
    }
    await _loadTodaySentence();
  }

  /// Firestoreフラグを取得し、未生成なら自動生成、済みなら最新を表示
  Future<void> _loadTodaySentence() async {
    // 読み込み元を確かめる前にローディングを立てる。ここから下は配信の取り込みや
    // Firestore の読みで待たされるので、Initial のままだと画面が空に見える。
    ref.read(sentenceControllerProvider.notifier).markLoading();

    // カーソル復元と新着同期を直列化する。復元を投げっぱなしにすると、同期で
    // 開始した新しいセットを古いカーソルが後から上書きする。
    // 復元そのものは controller 側で1回に束ねている。
    await ref.read(dailySetProvider.notifier).restored;

    // 配信を取り込む前に、別端末で進んだ位置・終えたセットを合わせる。端末の
    // 記録が古いままだと、別端末で読み終えたセットを1本目から出し直したり、
    // 取り込んだ配信で待機列が溢れて読みかけのセットを捨てたりする。
    // 通信が遅いときは待たずに進む（合わせるのは後ろで続く）。
    await ref
        .read(dailySetProvider.notifier)
        .syncFromCloud(
          adopt: _learningKey.currentState?.isOnSentenceStage ?? true,
        )
        .timeout(const Duration(seconds: 3), onTimeout: () {});

    // 配信例文の取り込みを先に終わらせる。今日ぶんがあればそれが今日の例文なので、
    // 生成もローカル読み込みも走らせない（通知タップかどうかの判定は不要）。
    //
    // 待機列へ回しただけ（queued）のときは何も表示していない。ここで抜けると
    // 起動直後が空表示のままになるので、下の復元へ落とす。
    if ((await _showDeliveredIfAny()).displayed) return;

    // 新着が無ければ、前回閉じた位置の例文をそのまま表示する。「最新の例文」を
    // 読むと、カーソルが2/5なのに本文は5本目という不整合になる。
    final restored = ref.read(dailySetProvider).current;
    if (restored != null) {
      ref.read(sentenceControllerProvider.notifier).showSentence(restored);
      return;
    }

    final data = (await ref.read(userDocSnapshotProvider.future)).data;
    final isGenerated = (data?['daily_sentence_generated'] as bool?) ?? false;
    await ref.read(sentenceControllerProvider.notifier).loadOrGenerateToday(
          dailySentenceGenerated: isGenerated,
          generationParams: ref.read(generationParamsProvider),
          resumeFirstSet: await _isOnlyFirstSet(data),
        );
  }

  /// 受け取った例文が最初の1セット（例文1つ）だけか。配信の例文が混ざると
  /// どれが最初のセットか分からないので、端末に1本だけのときに限る。
  Future<bool> _isOnlyFirstSet(Map<String, dynamic>? data) async {
    if (data?['first_set_size'] != 1 ||
        data?['sentence_generated_count'] != 1 ||
        // まとめクイズまで進んだ人の、終えたセットは出し直さない。
        (data?['quiz_generated_count'] ?? 0) != 0) {
      return false;
    }
    try {
      return await ref.refresh(sentenceCountProvider.future) == 1;
    } catch (_) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      LearningScreen(
        key: _learningKey,
        onReload: _reloadToday,
      ),
      const VocabHistoryScreen(),
      const SettingsScreen(),
    ];

    // Android の戻るでアプリを閉じない。学習以外のタブなら学習タブへ戻し、
    // 学習タブでは何もしない。
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _currentIndex != 0) _selectTab(0);
      },
      child: Scaffold(
        // IndexedStack は隠れたタブのアニメーションを止めない（TickerMode が
        // 有効のまま）。画面側は TickerMode で「見えているか」を判定するので、
        // 隠れたタブでは明示的に切る。切らないと、別タブにいる間に学習タブの
        // コーチマークが出て、いま見ている画面の上に暗幕が重なる。
        body: IndexedStack(
          index: _currentIndex,
          children: [
            for (final (i, screen) in screens.indexed)
              TickerMode(enabled: i == _currentIndex, child: screen),
          ],
        ),
        // 下のタブは画面に浮かせる。後ろまで描かせて、透けて見せる。
        extendBody: true,
        bottomNavigationBar: FloatingTabBar(
          index: _currentIndex,
          dark: _currentIndex == 0 && ref.watch(learnFeedVisibleProvider),
          onSelect: _selectTab,
        ),
      ),
    );
  }

  void _selectTab(int index) {
    // クイズで変わった習熟度を、履歴を開くたびに取り直す。
    if (index == 1 && _currentIndex != 1) {
      ref.invalidate(vocabProgressProvider);
    }
    // IndexedStack は他タブを破棄しないため、再生中の例文が
    // 鳴り続けてしまう。タブを離れたら明示的に止める。
    unawaited(ref.read(ttsServiceProvider).stopAll());
    setState(() {
      _currentIndex = index;
    });
    _logCurrentTabScreen(index: index);
  }

  void _logCurrentTabScreen({int? index}) {
    final currentIndex = index ?? _currentIndex;
    final screenName = switch (currentIndex) {
      0 => 'learning',
      1 => 'history',
      2 => 'settings',
      _ => 'home',
    };

    // IndexedStack は route が増えないため、タブ切り替えは手動で screen_view を送る。
    unawaited(
      ref.read(analyticsServiceProvider).logScreenView(
            screenName: screenName,
            screenClass: 'HomeTab',
          ),
    );
  }
}

/// 配信取り込みの結果。
///
/// [displayed] は実際に画面へ出したか。[imported] は表示・待機を問わず新しい
/// 配信を受け取ったか（受け取っていれば、その日の例文は決まっているので
/// 生成もローカル読み込みも要らない）。
typedef DeliveredOutcome = ({bool displayed, bool imported});

const DeliveredOutcome noDelivery = (displayed: false, imported: false);

/// 自分でアプリを開いたときに、通知の例文の画面で見せる1本。無ければ null。
///
/// 何日ぶんも届いていたら、いちばん新しいものだけ。もう見たもの・いま学習タブに
/// 出ているもの（[visibleId]）・この起動で開いたもの（[handledIds]）は除く。
@visibleForTesting
ThaiSentence? unreadDeliveryToOpen(
  List<DailySentenceSet> sets, {
  required String? visibleId,
  required Set<String> handledIds,
}) {
  if (sets.isEmpty || sets.last.viewed) return null;
  final sentence = sets.last.first;
  final id = sentence.id;
  if (id == null || id == visibleId || handledIds.contains(id)) return null;
  return sentence;
}

/// ヒアリング回答が users doc に着地してから初回セットを生成する。
///
/// 送信はガイド・語彙テストより前に始めておき、待つのは生成直前だけにする。
/// 送信失敗で学習開始まで止めないため、予期しない例外でも生成は続ける。
@visibleForTesting
Future<void> runInitialGenerationAfterInterviewReport({
  required Future<void> report,
  required Future<void> Function() generate,
}) async {
  try {
    await report;
  } catch (e) {
    debugPrint('HomeScreen: interview report failed before generation: $e');
  }
  await generate();
}

@visibleForTesting
DeliveredOutcome mergeDeliveredOutcome(DeliveredOutcome a, DeliveredOutcome b) {
  return (
    displayed: a.displayed || b.displayed,
    imported: a.imported || b.imported,
  );
}

/// 起動ロードを実行し、失敗しても「完了」として扱う。
///
/// [markCompleted] を落とすと、復帰時の再ロードも配信・クォータのリスナーも
/// 全て素通りになり、アプリを再起動するまで例文が出ない。失敗こそ、この後の
/// 経路を生かしておく必要がある。[recover] は画面を待たせっぱなしにしない
/// ための受け皿。
@visibleForTesting
Future<void> runInitialLoad({
  required Future<void> Function() load,
  required Future<void> Function() recover,
  required void Function() markCompleted,
}) async {
  try {
    await load();
  } catch (e) {
    debugPrint('HomeScreen: initial load failed: $e');
    try {
      await recover();
    } catch (e) {
      debugPrint('HomeScreen: initial load recovery failed: $e');
    }
  } finally {
    markCompleted();
  }
}

/// 通知を再度開いたとき、消化中の同じセットを先頭へ戻さないための判定。
@visibleForTesting
bool isSameDailySet(DailySetState active, DailySentenceSet delivered) {
  if (!active.isActive) return false;

  // Firestore を読めない通知タップは、ローカルにある通知対象の1本だけを返す。
  // それが消化中セットの一員なら同じセットとして扱い、カーソルを壊さない。
  if (delivered.sentences.length == 1) {
    final deliveredId = delivered.first.id;
    return deliveredId != null &&
        active.sentences.any((sentence) => sentence.id == deliveredId);
  }

  return active.sentences.length == delivered.sentences.length &&
      active.sentences.asMap().entries.every(
            (entry) => entry.value.id == delivered.sentences[entry.key].id,
          );
}

@visibleForTesting
bool shouldAutoLoadAfterSentenceQuotaRefresh({
  required AsyncValue<int>? previous,
  required AsyncValue<int> next,
  required bool dailySentenceGenerated,
  bool hasActiveSet = false,
}) {
  return !dailySentenceGenerated &&
      !hasActiveSet &&
      changedFromNoRemainingToAvailable(previous, next);
}
