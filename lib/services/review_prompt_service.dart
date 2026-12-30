import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum ReviewPromptOutcome {
  requested,
  skippedUnsupportedPlatform,
  skippedNotEnoughExperience,
  skippedLowScoreGain,
  skippedNotFirstPass,
  skippedAlreadyRequested,
  skippedUnavailable,
  failed,
}

class ReviewPromptService {
  ReviewPromptService({
    MethodChannel? channel,
    SharedPreferences? preferences,
    TargetPlatform? platform,
    DateTime Function()? now,
    Future<String> Function()? appVersion,
  })  : _channel = channel ?? const MethodChannel(_channelName),
        _preferences = preferences,
        _platform = platform ?? defaultTargetPlatform,
        _now = now ?? DateTime.now,
        _appVersion = appVersion ?? _platformAppVersion;

  static Future<String> _platformAppVersion() async =>
      (await PackageInfo.fromPlatform()).version;

  static const _channelName = 'thai_memo/review_prompt';

  /// ネイティブ側に依頼ダイアログ（iOS: SKStoreReviewController、
  /// Android: Play In-App Review）を実装しているプラットフォーム。
  static const _supportedPlatforms = {
    TargetPlatform.iOS,
    TargetPlatform.android
  };
  // まとめクイズだけを数える。旧キーは確認クイズ（1問）も数えていたので
  // 引き継がない。
  static const _completedQuizSessionsKey =
      'review_prompt_completed_summary_quizzes';
  static const _scoredPronunciationsKey =
      'review_prompt_scored_pronunciations';
  // 1回きりだった版の印。日時が無いので、見つけたら今を前回とみなす。
  static const _legacyRequestedKey = 'review_prompt_requested';
  // 前回頼んだ日時（ms）とバージョン。60日おきだった旧版と同じキー。
  static const _lastRequestedAtKey = 'review_prompt_last_requested_at';
  static const _lastRequestedVersionKey =
      'review_prompt_last_requested_version';

  /// 前回から、この日数がたち、かつバージョンが上がっていれば、もう一度頼む。
  /// OS 側の上限（iOS は365日に3回）に収まる間隔。
  @visibleForTesting
  static const reRequestInterval = Duration(days: 120);

  // まとめクイズのしきい値。実データではクイズ未解答のユーザーが4割強、
  // 解答済みでも平均14問だったため、旧値（4セッション / 20問）ではほぼ誰にも
  // 依頼が出ていなかった。評価母数が増えないと星1件の影響が薄まらない。
  // 2回目のあとは初回のペイウォールと通知の案内を出す予定の場面なので、
  // 続けて割り込まないよう3回目からにする。
  @visibleForTesting
  static const minCompletedQuizSessions = 3;

  @visibleForTesting
  static const minTotalAnswered = 10;

  /// まとめクイズの結果画面に出した語彙スコアの伸び（セット開始時から）。
  /// 伸びを見せた直後に頼む。率で見るとスコアの大きい人ほど届かないので語数。
  /// free の上限（100）に張り付いた人は伸びが 0 になるので頼まない（上限の
  /// シートを見た直後でもある）。
  @visibleForTesting
  static const minScoreGain = 3;

  /// 発音採点で、合格を判定にかけた回がこれだけ溜まってから頼む。
  /// 初回の練習でたまたま届いた人には、まだ頼まない。
  @visibleForTesting
  static const minScoredPronunciations = 3;

  final MethodChannel _channel;
  SharedPreferences? _preferences;
  final TargetPlatform _platform;
  final DateTime Function() _now;
  final Future<String> Function() _appVersion;

  /// まとめクイズの結果画面から呼ぶ。vocabBefore/After は結果カードに出した値。
  Future<ReviewPromptOutcome> maybeRequestAfterQuizCompleted({
    required int vocabBefore,
    required int vocabAfter,
    required int totalAnswered,
  }) async {
    final preferences = await _prefs;
    final completedQuizSessions =
        (preferences.getInt(_completedQuizSessionsKey) ?? 0) + 1;
    await preferences.setInt(
      _completedQuizSessionsKey,
      completedQuizSessions,
    );

    if (!_supportedPlatforms.contains(_platform)) {
      return ReviewPromptOutcome.skippedUnsupportedPlatform;
    }

    if (completedQuizSessions < minCompletedQuizSessions ||
        totalAnswered < minTotalAnswered) {
      return ReviewPromptOutcome.skippedNotEnoughExperience;
    }

    final gain = vocabAfter - vocabBefore;
    if (gain < minScoreGain) {
      return ReviewPromptOutcome.skippedLowScoreGain;
    }

    return _request(preferences);
  }

  /// 発音採点の結果を出したあとに呼ぶ（採点できた回だけ）。
  /// firstPass: この例文で初めて合格（80点）以上の称号に届いた回か。
  Future<ReviewPromptOutcome> maybeRequestAfterPronunciationScored({
    required bool firstPass,
  }) async {
    final preferences = await _prefs;
    final scored = (preferences.getInt(_scoredPronunciationsKey) ?? 0) + 1;
    await preferences.setInt(_scoredPronunciationsKey, scored);

    if (!_supportedPlatforms.contains(_platform)) {
      return ReviewPromptOutcome.skippedUnsupportedPlatform;
    }
    if (scored < minScoredPronunciations) {
      return ReviewPromptOutcome.skippedNotEnoughExperience;
    }
    if (!firstPass) {
      return ReviewPromptOutcome.skippedNotFirstPass;
    }
    return _request(preferences);
  }

  /// 前回から [reRequestInterval] がたち、かつバージョンが上がっていれば
  /// もう一度頼む。OS が実際に出したかは分からないので、呼んだ時点で記録する。
  Future<ReviewPromptOutcome> _request(SharedPreferences preferences) async {
    final version = await _appVersion();
    final now = _now();

    // 1回きりの版で頼んだ人は日時が無い。今を前回として数え始める。
    if (preferences.getBool(_legacyRequestedKey) == true &&
        !preferences.containsKey(_lastRequestedAtKey)) {
      await _record(preferences, now, version);
      await preferences.remove(_legacyRequestedKey);
      return ReviewPromptOutcome.skippedAlreadyRequested;
    }

    final lastAt = preferences.getInt(_lastRequestedAtKey);
    if (lastAt != null) {
      final elapsed =
          now.difference(DateTime.fromMillisecondsSinceEpoch(lastAt));
      final sameVersion =
          preferences.getString(_lastRequestedVersionKey) == version;
      if (elapsed < reRequestInterval || sameVersion) {
        return ReviewPromptOutcome.skippedAlreadyRequested;
      }
    }

    try {
      final requested =
          await _channel.invokeMethod<bool>('requestReview') ?? false;
      if (!requested) {
        return ReviewPromptOutcome.skippedUnavailable;
      }
      await _record(preferences, now, version);
      return ReviewPromptOutcome.requested;
    } on PlatformException {
      return ReviewPromptOutcome.failed;
    } on MissingPluginException {
      return ReviewPromptOutcome.failed;
    }
  }

  Future<void> _record(
    SharedPreferences preferences,
    DateTime at,
    String version,
  ) async {
    await preferences.setInt(_lastRequestedAtKey, at.millisecondsSinceEpoch);
    await preferences.setString(_lastRequestedVersionKey, version);
  }

  Future<SharedPreferences> get _prefs async {
    return _preferences ??= await SharedPreferences.getInstance();
  }
}
