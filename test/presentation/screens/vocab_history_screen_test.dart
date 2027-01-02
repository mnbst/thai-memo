import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thai_memo/core/config/app_config.dart';
import 'package:thai_memo/data/models/thai_sentence.dart';
import 'package:thai_memo/data/models/vocab_word.dart';
import 'package:thai_memo/l10n/app_localizations.dart';
import 'package:thai_memo/presentation/providers/analytics_provider.dart';
import 'package:thai_memo/presentation/providers/learning_stage_provider.dart';
import 'package:thai_memo/presentation/providers/remaining_quota_provider.dart';
import 'package:thai_memo/presentation/providers/sentence_marks_provider.dart';
import 'package:thai_memo/presentation/providers/vocab_progress_provider.dart';
import 'package:thai_memo/presentation/providers/vocab_stats_provider.dart';
import 'package:thai_memo/presentation/screens/vocab_history_screen.dart';
import 'package:thai_memo/presentation/widgets/sentence_feed.dart';
import 'package:thai_memo/presentation/widgets/vocab_gauge.dart';
import 'package:thai_memo/presentation/widgets/vocab_guide_card.dart';
import 'package:thai_memo/services/learning_progress_store.dart';

import '../../helpers/fake_firebase.dart';

Future<void> _pump(
  WidgetTester tester, {
  List<VocabEntry> entries = const [],
  int score = 0,
  bool premium = false,
  LearningStage stage = LearningStage.sentence,
}) async {
  await tester.pumpWidget(ProviderScope(
    overrides: [
      effectivePremiumProvider.overrideWithValue(premium),
      analyticsServiceProvider.overrideWithValue(FakeAnalyticsService()),
      learningStageProvider.overrideWith((ref) => stage),
      clearedSentenceIdsProvider.overrideWith((ref) async => const {}),
      quizBandProvider.overrideWith((ref) async => null),
      vocabEntriesProvider.overrideWith((ref) async => entries),
      vocabStatsProvider.overrideWith(
        (ref) => Stream.value(VocabStats(estimatedVocab: score)),
      ),
    ],
    child: MaterialApp(
      locale: const Locale('ja'),
      localizationsDelegates: L10n.localizationsDelegates,
      supportedLocales: L10n.supportedLocales,
      home: const VocabHistoryScreen(),
    ),
  ));
  await tester.pumpAndSettle();
}

void main() {
  VocabEntry entry(String word, int rank, double p, {bool answered = true}) =>
      VocabEntry(
        progress: VocabWord(word: word, rank: rank, p: p, answered: answered),
        meaning: '意味$word',
        sentences: [
          for (final n in ['新しい', '古い'])
            ThaiSentence(
              id: '$n$word',
              thaiText: 'ภาษา$word$n',
              pronunciation: 'phaa-sǎa',
              japaneseTranslation: '$n例文$word',
              wordBreakdowns: const [],
              createdAt: DateTime(2026),
            ),
        ],
      );

  group('一覧', () {
    final entries = [
      entry('ก', 500, 0.2),
      entry('ข', 300, 0.8),
      entry('ค', 290, 0.3),
      entry('ง', 280, 0.4, answered: false),
    ];

    setUp(() => SharedPreferences.setMockInitialValues({
          AppConfig.prefKeyVocabGuideDismissed: true,
        }));

    testWidgets('クイズに出やすい語を覚えていない順で先に出し、覚えた語は「そのほか」に入れる', (tester) async {
      tester.view.physicalSize = const Size(402, 874);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await _pump(tester, entries: entries, score: 300, premium: true);
      expect(find.text('クイズに出やすい単語'), findsOneWidget);
      expect(find.text('そのほか'), findsOneWidget);
      final pies = tester.widgetList<VocabPie>(find.byType(VocabPie));
      expect([for (final p in pies) p.word.word], ['ค', 'ง', 'ก', 'ข']);
      // 例文の訳ではなく、その語の意味を出す。
      expect(find.text('意味ค'), findsOneWidget);
      expect(find.text('新しい例文ค'), findsNothing);
    });

    testWidgets('絞り込みは1つずつ切り替わる', (tester) async {
      await _pump(tester, entries: entries, score: 300, premium: true);
      await tester.tap(find.text('覚えた'));
      await tester.pumpAndSettle();
      expect(find.text('ข'), findsOneWidget);
      expect(find.byType(VocabPie), findsOneWidget);
      await tester.tap(find.text('見ただけ'));
      await tester.pumpAndSettle();
      expect(find.text('ง'), findsOneWidget);
      expect(find.byType(VocabPie), findsOneWidget);
    });

    testWidgets('語を押すと、その語の例文を縦に送って見られる', (tester) async {
      await _pump(tester, entries: entries, score: 300, premium: true);
      await tester.tap(find.text('ค'));
      await tester.pumpAndSettle();
      expect(find.byType(SentenceFeed), findsOneWidget);
      expect(find.text('新しい例文ค'), findsOneWidget);
      expect(find.text('確認'), findsOneWidget);

      await tester.fling(find.byType(PageView), const Offset(0, -300), 1500);
      await tester.pumpAndSettle();
      expect(find.text('古い例文ค'), findsOneWidget);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byType(SentenceFeed), findsNothing);
    });

    testWidgets('例文を右に払うと、一覧へ戻る', (tester) async {
      await _pump(tester, entries: entries, score: 300, premium: true);
      await tester.tap(find.text('ค'));
      await tester.pumpAndSettle();

      await tester.fling(find.byType(PageView), const Offset(-300, 0), 1500);
      await tester.pumpAndSettle();
      expect(find.byType(SentenceFeed), findsOneWidget);

      await tester.fling(find.byType(PageView), const Offset(300, 0), 1500);
      await tester.pumpAndSettle();
      expect(find.byType(SentenceFeed), findsNothing);
      expect(find.text('ค'), findsOneWidget);
    });

    testWidgets('学習タブがまとめクイズの途中でも、確認クイズを出す', (tester) async {
      await _pump(
        tester,
        entries: entries,
        score: 300,
        premium: true,
        stage: LearningStage.summaryQuiz,
      );
      await tester.tap(find.text('ค'));
      await tester.pumpAndSettle();
      expect(find.text('確認'), findsOneWidget);
    });
  });

  testWidgets('閉じた記録が無ければ案内を出す', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await _pump(tester);
    expect(find.byType(VocabGuideCard), findsOneWidget);
  });

  testWidgets('閉じた記録があれば案内を出さない', (tester) async {
    SharedPreferences.setMockInitialValues({
      AppConfig.prefKeyVocabGuideDismissed: true,
    });
    await _pump(tester);
    expect(find.byType(VocabGuideCard), findsNothing);
  });
}
