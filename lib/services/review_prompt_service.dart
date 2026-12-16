import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum ReviewPromptOutcome {
  requested,
  skippedUnsupportedPlatform,
  skippedNotEnoughExperience,
  skippedLowScoreGain,
  skippedAlreadyRequested,
  skippedUnavailable,
  failed,
}

class ReviewPromptService {
  ReviewPromptService({
    MethodChannel? channel,
    SharedPreferences? preferences,
    TargetPlatform? platform,
  })  : _channel = channel ?? const MethodChannel(_channelName),
        _preferences = preferences,
        _platform = platform ?? defaultTargetPlatform;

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
  static const _requestedKey = 'review_prompt_requested';
  static const _legacyLastRequestedAtKey = 'review_prompt_last_requested_at';
  static const _legacyLastRequestedVersionKey =
      'review_prompt_last_requested_version';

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

  final MethodChannel _channel;
  SharedPreferences? _preferences;
  final TargetPlatform _platform;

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

  /// 依頼は1ユーザー1回きり。一度出したら（OS が実際に出したかは分からない
  /// が）、バージョンが上がっても二度と頼まない。
  Future<ReviewPromptOutcome> _request(SharedPreferences preferences) async {
    // 旧版はバージョン単位＋60日で記録していた。どちらかが残っていれば
    // 依頼済みとみなす。
    if (preferences.getBool(_requestedKey) == true ||
        preferences.containsKey(_legacyLastRequestedAtKey) ||
        preferences.containsKey(_legacyLastRequestedVersionKey)) {
      return ReviewPromptOutcome.skippedAlreadyRequested;
    }

    try {
      final requested =
          await _channel.invokeMethod<bool>('requestReview') ?? false;
      if (!requested) {
        return ReviewPromptOutcome.skippedUnavailable;
      }
      await preferences.setBool(_requestedKey, true);
      return ReviewPromptOutcome.requested;
    } on PlatformException {
      return ReviewPromptOutcome.failed;
    } on MissingPluginException {
      return ReviewPromptOutcome.failed;
    }
  }

  Future<SharedPreferences> get _prefs async {
    return _preferences ??= await SharedPreferences.getInstance();
  }
}
