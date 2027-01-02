import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thai_memo/l10n/app_localizations.dart';
import 'package:thai_memo/data/models/thai_sentence.dart';
import 'package:thai_memo/data/sentence_repository.dart';
import 'package:thai_memo/domain/delete_sentence_usecase.dart';
import 'package:thai_memo/domain/generate_sentence_usecase.dart';
import 'package:thai_memo/domain/get_sentences_usecase.dart';
import 'package:thai_memo/presentation/providers/analytics_provider.dart';
import 'package:thai_memo/presentation/providers/auth_provider.dart';
import 'package:thai_memo/presentation/providers/quiz_provider.dart';
import 'package:thai_memo/presentation/providers/remaining_quota_provider.dart';
import 'package:thai_memo/presentation/providers/sentence_provider.dart';
import 'package:thai_memo/presentation/providers/settings_provider.dart';
import 'package:thai_memo/presentation/providers/subscription_provider.dart';
import 'package:thai_memo/presentation/providers/tts_provider.dart';
import 'package:thai_memo/presentation/providers/vocab_stats_provider.dart';
import 'package:thai_memo/presentation/screens/today_screen.dart';
import 'package:thai_memo/presentation/widgets/explanation_sheet.dart';
import 'package:thai_memo/services/firebase_auth_service.dart';
import 'package:thai_memo/services/tts_service.dart';

import '../../helpers/fake_firebase.dart';

class _FakeSentenceRepository extends Fake implements SentenceRepository {
  final favorites = <String, bool>{};

  @override
  Future<Set<String>> clearedSentenceIds() async => const {};

  @override
  Future<void> toggleFavorite(String id, bool isFavorite) async =>
      favorites[id] = isFavorite;
}

class _FakeTtsService extends Fake implements TtsService {
  @override
  int get session => 0;

  @override
  void Function(int start, int end)? onProgress;

  @override
  Future<void> stop({bool waitForCancel = false}) async {}

  @override
  Future<void> stopAll() async {}

  @override
  Future<void> speak(
    String text, {
    bool slow = false,
    bool keepVoice = false,
    TtsSpeed speed = TtsSpeed.normal,
  }) async {}
}

ThaiSentence _sentence() => ThaiSentence(
      id: 'sentence-quiz-offer',
      thaiText: 'ฉันชอบภาษาไทย',
      pronunciation: 'chan chop phasa thai',
      japaneseTranslation: '私はタイ語が好きです',
      wordBreakdowns: const [],
      generationTier: 'free',
    );

SentenceController _sentenceController(FakeAnalyticsService analytics) {
  final repository = _FakeSentenceRepository();
  return SentenceController(
    GenerateSentenceUseCase(repository),
    GetSentencesUseCase(repository),
    DeleteSentenceUseCase(repository),
    analytics,
    () => 'free',
    () => null,
    () => false,
    () => lookupL10n(const Locale('ja')),
  )..showSentence(_sentence());
}

Future<void> _pumpTodayScreen(
  WidgetTester tester, {
  required FakeAnalyticsService analytics,
  required SentenceController controller,
  LearningQuizStartCallback? onStartQuiz,
  int totalAnswered = 0,
  _FakeSentenceRepository? repository,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        analyticsServiceProvider.overrideWithValue(analytics),
        sentenceRepositoryProvider
            .overrideWithValue(repository ?? _FakeSentenceRepository()),
        sentenceControllerProvider.overrideWith((ref) => controller),
        ttsServiceProvider.overrideWithValue(_FakeTtsService()),
        authControllerProvider.overrideWith(
          (ref) => AuthController(FirebaseAuthService.instance,
              () => lookupL10n(const Locale('ja')),
              clearLocalData: () async {}),
        ),
        // 例文カード上の「次のテーマ」帯とヘッダーの語彙スコアが参照する。
        // 素で読むと planStatus 経由で Firebase を叩いてしまう。
        effectivePremiumProvider.overrideWithValue(false),
        // 帯が読むテーマ設定。settingsController は Firebase を要求する。
        generationParamsProvider.overrideWithValue(const {}),
        isPremiumProvider.overrideWithValue(false),
        premiumTrialExpiresAtProvider.overrideWithValue(const AsyncData(null)),
        vocabStatsProvider.overrideWith(
          (ref) => Stream.value(const VocabStats()),
        ),
        // 初回ガイドを出すかの判定が読む。素で読むと SQLite を開いてしまう。
        quizStatsProvider.overrideWith(
          (ref) async => QuizStatsData(totalAnswered: totalAnswered),
        ),
      ],
      child: MaterialApp(
        locale: const Locale('ja'),
        localizationsDelegates: L10n.localizationsDelegates,
        supportedLocales: L10n.supportedLocales,
        home: TodayScreen(onStartQuiz: onStartQuiz),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  late FakeFirebaseAuth auth;

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    auth = FakeFirebaseAuth();
    FirebaseAuthService.authOverride = auth;
  });

  tearDown(() {
    FirebaseAuthService.authOverride = null;
  });

  testWidgets('確認クイズの導線は、例文ごとに表示とタップを一度だけ計測する', (tester) async {
    final analytics = FakeAnalyticsService();
    final controller = _sentenceController(analytics);
    final tapped = <(String?, bool, String?)>[];

    await _pumpTodayScreen(
      tester,
      analytics: analytics,
      controller: controller,
      onStartQuiz: (sentence, {required isLast, offerSource}) async {
        tapped.add((sentence.id, isLast, offerSource));
        return false;
      },
    );
    const shown = {'action': 'shown', 'source': feedQuizOfferSource};
    expect(analytics.quizOfferEvents, [shown]);

    // 同じ例文の再描画は重複計測しない。
    controller.showSentence(_sentence());
    await tester.pumpAndSettle();
    expect(analytics.quizOfferEvents, [shown]);

    await tester.tap(find.text('確認'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('確認'));
    await tester.pumpAndSettle();
    expect(tapped, hasLength(2));
    expect(tapped.first, ('sentence-quiz-offer', true, feedQuizOfferSource));
    expect(analytics.quizOfferEvents, [
      shown,
      {'action': 'tapped', 'source': feedQuizOfferSource},
    ]);
  });

  testWidgets('最初の例文には、次にすることを1つずつ案内する', (tester) async {
    final analytics = FakeAnalyticsService();
    await _pumpTodayScreen(
      tester,
      analytics: analytics,
      controller: _sentenceController(analytics),
    );

    expect(find.text('「解説」で単語の意味を見る'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('first_sentence_id'), 'sentence-quiz-offer');
    expect(
      analytics.coachMarkEvents
          .any((e) => e['id'] == 'first_steps' && e['action'] == 'shown'),
      isTrue,
    );

    await tester.tap(find.text('解説'));
    await tester.pumpAndSettle();
    expect(find.byType(ExplanationSheet), findsOneWidget);
    await tester.tapAt(const Offset(200, 10));
    await tester.pumpAndSettle();
    expect(find.byType(ExplanationSheet), findsNothing);
    expect(find.text('「確認」で1問だけ解く'), findsOneWidget);
    expect(find.text('「解説」で単語の意味を見る'), findsNothing);
  });

  testWidgets('手順が済んだら、次へ送る案内になる', (tester) async {
    SharedPreferences.setMockInitialValues({
      'first_sentence_id': 'sentence-quiz-offer',
      'first_steps_done': ['openDetail', 'quiz'],
    });
    final analytics = FakeAnalyticsService();
    await _pumpTodayScreen(
      tester,
      analytics: analytics,
      controller: _sentenceController(analytics),
    );

    expect(find.text('上にスワイプで次のセット'), findsOneWidget);
    expect(find.text('「確認」で1問だけ解く'), findsNothing);
  });

  testWidgets('クイズを解いたことがある人には案内を出さない', (tester) async {
    final analytics = FakeAnalyticsService();
    await _pumpTodayScreen(
      tester,
      analytics: analytics,
      controller: _sentenceController(analytics),
      totalAnswered: 3,
    );

    expect(find.text('「解説」で単語の意味を見る'), findsNothing);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('first_sentence_id'), '');
  });

  testWidgets('最初の例文でなければ案内を出さない', (tester) async {
    SharedPreferences.setMockInitialValues(
        {'first_sentence_id': 'another-sentence'});
    final analytics = FakeAnalyticsService();
    await _pumpTodayScreen(
      tester,
      analytics: analytics,
      controller: _sentenceController(analytics),
    );

    expect(find.text('「解説」で単語の意味を見る'), findsNothing);
  });

  testWidgets('保存を押すとお気に入りになり、もう一度押すと外れる', (tester) async {
    final analytics = FakeAnalyticsService();
    final repository = _FakeSentenceRepository();
    await _pumpTodayScreen(
      tester,
      analytics: analytics,
      controller: _sentenceController(analytics),
      repository: repository,
    );

    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();
    expect(repository.favorites, {'sentence-quiz-offer': true});
    expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);

    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();
    expect(repository.favorites, {'sentence-quiz-offer': false});
    expect(find.byIcon(Icons.favorite_rounded), findsNothing);
  });
}
