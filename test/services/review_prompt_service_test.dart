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

  Future<ReviewPromptService> service({
    TargetPlatform platform = TargetPlatform.iOS,
  }) async {
    final preferences = await SharedPreferences.getInstance();
    return ReviewPromptService(
      channel: channel,
      preferences: preferences,
      platform: platform,
    );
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

  test('requests on iOS after the second summary quiz with a score rise',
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
    await reviewPromptService.maybeRequestAfterQuizCompleted(
      vocabBefore: 40,
      vocabAfter: 50,
      totalAnswered: 5,
    );

    final outcome = await reviewPromptService.maybeRequestAfterQuizCompleted(
      vocabBefore: 40,
      vocabAfter: 50,
      totalAnswered: 10,
    );

    expect(outcome, ReviewPromptOutcome.requested);
    expect(calls, ['requestReview']);
  });

  test('never requests twice, even across versions', () async {
    SharedPreferences.setMockInitialValues({});
    var requestCount = 0;
    messenger.setMockMethodCallHandler(channel, (call) async {
      switch (call.method) {
        case 'requestReview':
          requestCount++;
          return true;
      }
      return null;
    });

    final reviewPromptService = await service();
    await reviewPromptService.maybeRequestAfterQuizCompleted(
      vocabBefore: 40,
      vocabAfter: 50,
      totalAnswered: 5,
    );
    expect(
      await reviewPromptService.maybeRequestAfterQuizCompleted(
        vocabBefore: 40,
        vocabAfter: 50,
        totalAnswered: 10,
      ),
      ReviewPromptOutcome.requested,
    );

    expect(
      await reviewPromptService.maybeRequestAfterQuizCompleted(
        vocabBefore: 40,
        vocabAfter: 50,
        totalAnswered: 25,
      ),
      ReviewPromptOutcome.skippedAlreadyRequested,
    );
    expect(requestCount, 1);
  });

  test('skips when the score barely rose', () async {
    SharedPreferences.setMockInitialValues({});
    final calls = <String>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call.method);
      return null;
    });

    final reviewPromptService = await service();
    await reviewPromptService.maybeRequestAfterQuizCompleted(
      vocabBefore: 40,
      vocabAfter: 50,
      totalAnswered: 5,
    );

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
    await reviewPromptService.maybeRequestAfterQuizCompleted(
      vocabBefore: 100,
      vocabAfter: 100,
      totalAnswered: 5,
    );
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

  test('treats users requested by the old version as already requested',
      () async {
    SharedPreferences.setMockInitialValues({
      'review_prompt_last_requested_at': 0,
    });
    final calls = <String>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call.method);
      return true;
    });

    final reviewPromptService = await service();
    await reviewPromptService.maybeRequestAfterQuizCompleted(
      vocabBefore: 40,
      vocabAfter: 50,
      totalAnswered: 5,
    );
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
    await reviewPromptService.maybeRequestAfterQuizCompleted(
      vocabBefore: 500,
      vocabAfter: 503,
      totalAnswered: 5,
    );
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
