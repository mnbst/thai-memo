import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thai_memo/services/review_prompt_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('test_review_prompt');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  tearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
  });

  var now = DateTime(2027, 1, 1);
  var version = '1.0.0';

  setUp(() {
    now = DateTime(2027, 1, 1);
    version = '1.0.0';
  });

  Future<ReviewPromptService> service({
    TargetPlatform platform = TargetPlatform.iOS,
  }) async {
    final preferences = await SharedPreferences.getInstance();
    return ReviewPromptService(
      channel: channel,
      preferences: preferences,
      platform: platform,
      now: () => now,
      appVersion: () async => version,
    );
  }

  /// 2回目までは、回答数とスコアの伸びが足りていても頼まない。
  Future<void> completeTwoSummaryQuizzes(ReviewPromptService service) async {
    for (var i = 0; i < 2; i++) {
      expect(
        await service.maybeRequestAfterQuizCompleted(
          vocabBefore: 40,
          vocabAfter: 50,
          totalAnswered: 20,
        ),
        ReviewPromptOutcome.skippedNotEnoughExperience,
      );
    }
  }

  test('skips until enough quiz completions and total answers exist', () async {
    SharedPreferences.setMockInitialValues({});
    final calls = <String>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call.method);
      return null;
    });

    final reviewPromptService = await service();

    for (var i = 0; i < 3; i++) {
      final outcome = await reviewPromptService.maybeRequestAfterQuizCompleted(
        vocabBefore: 40,
        vocabAfter: 50,
        totalAnswered: 5,
      );

      expect(outcome, ReviewPromptOutcome.skippedNotEnoughExperience);
    }

    expect(calls, isEmpty);
  });

  test('requests on iOS after the third summary quiz with a score rise',
      () async {
    SharedPreferences.setMockInitialValues({});
    final calls = <String>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call.method);
      switch (call.method) {
        case 'requestReview':
          return true;
      }
      return null;
    });

    final reviewPromptService = await service();
    await completeTwoSummaryQuizzes(reviewPromptService);

    final outcome = await reviewPromptService.maybeRequestAfterQuizCompleted(
      vocabBefore: 40,
      vocabAfter: 50,
      totalAnswered: 10,
    );

    expect(outcome, ReviewPromptOutcome.requested);
    expect(calls, ['requestReview']);
  });

  test('re-requests only after 120 days and a version bump', () async {
    SharedPreferences.setMockInitialValues({});
    var requestCount = 0;
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'requestReview') requestCount++;
      return true;
    });

    final reviewPromptService = await service();
    await completeTwoSummaryQuizzes(reviewPromptService);
    Future<ReviewPromptOutcome> quiz() =>
        reviewPromptService.maybeRequestAfterQuizCompleted(
          vocabBefore: 40,
          vocabAfter: 50,
          totalAnswered: 25,
        );

    expect(await quiz(), ReviewPromptOutcome.requested);

    // バージョンが上がっても、120日たつまでは頼まない。
    version = '1.1.0';
    now = now.add(const Duration(days: 119));
    expect(await quiz(), ReviewPromptOutcome.skippedAlreadyRequested);

    // 120日たっても、同じバージョンなら頼まない。
    version = '1.0.0';
    now = now.add(const Duration(days: 1));
    expect(await quiz(), ReviewPromptOutcome.skippedAlreadyRequested);

    version = '1.1.0';
    expect(await quiz(), ReviewPromptOutcome.requested);
    expect(await quiz(), ReviewPromptOutcome.skippedAlreadyRequested);
    expect(requestCount, 2);
  });

  test('starts the 120 days from now for users of the one-shot version',
      () async {
    SharedPreferences.setMockInitialValues({'review_prompt_requested': true});
    final calls = <String>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call.method);
      return true;
    });

    final reviewPromptService = await service();
    await completeTwoSummaryQuizzes(reviewPromptService);
    Future<ReviewPromptOutcome> quiz() =>
        reviewPromptService.maybeRequestAfterQuizCompleted(
          vocabBefore: 40,
          vocabAfter: 50,
          totalAnswered: 25,
        );

    expect(await quiz(), ReviewPromptOutcome.skippedAlreadyRequested);
    version = '1.1.0';
    now = now.add(const Duration(days: 120));
    expect(await quiz(), ReviewPromptOutcome.requested);
    expect(calls, ['requestReview']);
  });

  test('pronunciation: requests on a first pass after 3 scored attempts',
      () async {
    SharedPreferences.setMockInitialValues({});
    final calls = <String>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call.method);
      return true;
    });

    final reviewPromptService = await service();
    Future<ReviewPromptOutcome> scored(bool firstPass) => reviewPromptService
        .maybeRequestAfterPronunciationScored(firstPass: firstPass);

    expect(await scored(true), ReviewPromptOutcome.skippedNotEnoughExperience);
    expect(await scored(false), ReviewPromptOutcome.skippedNotEnoughExperience);
    expect(await scored(false), ReviewPromptOutcome.skippedNotFirstPass);
    expect(calls, isEmpty);
    expect(await scored(true), ReviewPromptOutcome.requested);
    // クイズ側と記録を共有する。
    expect(await scored(true), ReviewPromptOutcome.skippedAlreadyRequested);
    expect(calls, ['requestReview']);
  });

  test('skips when the score barely rose', () async {
    SharedPreferences.setMockInitialValues({});
    final calls = <String>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call.method);
      return null;
    });

    final reviewPromptService = await service();
    await completeTwoSummaryQuizzes(reviewPromptService);

    final outcome = await reviewPromptService.maybeRequestAfterQuizCompleted(
      vocabBefore: 40,
      vocabAfter: 42,
      totalAnswered: 10,
    );

    expect(outcome, ReviewPromptOutcome.skippedLowScoreGain);
    expect(calls, isEmpty);
  });

  test('skips platforms without a native review dialog', () async {
    SharedPreferences.setMockInitialValues({});
    final calls = <String>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call.method);
      return null;
    });

    final reviewPromptService = await service(platform: TargetPlatform.windows);

    final outcome = await reviewPromptService.maybeRequestAfterQuizCompleted(
      vocabBefore: 40,
      vocabAfter: 50,
      totalAnswered: 20,
    );

    expect(outcome, ReviewPromptOutcome.skippedUnsupportedPlatform);
    expect(calls, isEmpty);
  });

  test('skips when the score did not rise (e.g. free cap)', () async {
    SharedPreferences.setMockInitialValues({});
    final calls = <String>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call.method);
      return null;
    });

    final reviewPromptService = await service();
    await completeTwoSummaryQuizzes(reviewPromptService);
    expect(
      await reviewPromptService.maybeRequestAfterQuizCompleted(
        vocabBefore: 100,
        vocabAfter: 100,
        totalAnswered: 10,
      ),
      ReviewPromptOutcome.skippedLowScoreGain,
    );
    expect(calls, isEmpty);
  });

  test('counts the 120 days from the date the 60-day version recorded',
      () async {
    SharedPreferences.setMockInitialValues({
      'review_prompt_last_requested_at':
          DateTime(2026, 12, 1).millisecondsSinceEpoch,
      'review_prompt_last_requested_version': '0.9.0',
    });
    final calls = <String>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call.method);
      return true;
    });

    final reviewPromptService = await service();
    await completeTwoSummaryQuizzes(reviewPromptService);
    expect(
      await reviewPromptService.maybeRequestAfterQuizCompleted(
        vocabBefore: 40,
        vocabAfter: 50,
        totalAnswered: 10,
      ),
      ReviewPromptOutcome.skippedAlreadyRequested,
    );
    expect(calls, isEmpty);
  });

  test('requests on a +3 rise', () async {
    SharedPreferences.setMockInitialValues({});
    messenger.setMockMethodCallHandler(channel, (call) async => true);

    final reviewPromptService = await service();
    await completeTwoSummaryQuizzes(reviewPromptService);
    expect(
      await reviewPromptService.maybeRequestAfterQuizCompleted(
        vocabBefore: 500,
        vocabAfter: 503,
        totalAnswered: 10,
      ),
      ReviewPromptOutcome.requested,
    );
  });
}
