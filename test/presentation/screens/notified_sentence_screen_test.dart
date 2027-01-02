import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thai_memo/data/models/thai_sentence.dart';
import 'package:thai_memo/l10n/app_localizations.dart';
import 'package:thai_memo/presentation/providers/analytics_provider.dart';
import 'package:thai_memo/presentation/providers/learning_stage_provider.dart';
import 'package:thai_memo/presentation/providers/sentence_marks_provider.dart';
import 'package:thai_memo/presentation/screens/notified_sentence_screen.dart';
import 'package:thai_memo/services/learning_progress_store.dart';

import '../../helpers/fake_firebase.dart';

final _sentence = ThaiSentence(
  id: 'notified',
  thaiText: 'ขอน้ำหน่อย',
  pronunciation: 'khɔ̌ɔ náam nɔ̀i',
  japaneseTranslation: 'お水をください。',
  wordBreakdowns: const [],
);

/// 下に入力途中の画面を置いて、その上に通知の例文を重ねる。
Future<void> _open(
  WidgetTester tester,
  Future<ThaiSentence?> sentence, {
  LearningStage stage = LearningStage.summaryQuiz,
}) async {
  SharedPreferences.setMockInitialValues({});
  final navigator = GlobalKey<NavigatorState>();
  await tester.pumpWidget(ProviderScope(
    overrides: [
      analyticsServiceProvider.overrideWithValue(FakeAnalyticsService()),
      learningStageProvider.overrideWith((ref) => stage),
      clearedSentenceIdsProvider.overrideWith((ref) async => const {}),
    ],
    child: MaterialApp(
      navigatorKey: navigator,
      locale: const Locale('ja'),
      localizationsDelegates: L10n.localizationsDelegates,
      supportedLocales: L10n.supportedLocales,
      home: const Scaffold(body: TextField()),
    ),
  ));
  await tester.enterText(find.byType(TextField), '途中');
  unawaited(navigator.currentState!.push(MaterialPageRoute<void>(
    builder: (_) => NotifiedSentenceScreen(sentence: sentence),
  )));
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  testWidgets('クイズの途中で開いても、ボタンで元の画面の続きに戻る', (tester) async {
    await _open(tester, Future.value(_sentence));
    expect(find.text('お水をください。'), findsOneWidget);
    expect(find.text('確認'), findsOneWidget);

    await tester.tap(find.text('戻る'));
    await tester.pumpAndSettle();
    expect(find.byType(NotifiedSentenceScreen), findsNothing);
    expect(find.text('途中'), findsOneWidget);
  });

  testWidgets('小さい端末でも、速度と「戻る」が画面に収まる', (tester) async {
    tester.view.physicalSize = const Size(375, 667);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await _open(tester, Future.value(_sentence));

    await tester.tap(find.byKey(const ValueKey('feed_speed_button')));
    await tester.pump();
    expect(find.text('0.9x'), findsOneWidget);
    expect(tester.getRect(find.text('戻る')).bottom, lessThan(667));
  });

  testWidgets('シートの閉じるを続けて押しても、例文の画面は残る', (tester) async {
    await _open(tester, Future.value(_sentence));
    final context = tester.element(find.text('お水をください。'));
    unawaited(showModalBottomSheet<void>(
      context: context,
      builder: (sheet) => FilledButton(
        onPressed: () => Navigator.pop(sheet),
        child: const Text('シートを閉じる'),
      ),
    ));
    await tester.pumpAndSettle();
    final button = tester.getCenter(find.text('シートを閉じる'));
    await tester.tapAt(button);
    await tester.pump(const Duration(milliseconds: 30));
    await tester.tapAt(button);
    await tester.pumpAndSettle();
    expect(find.byType(NotifiedSentenceScreen), findsOneWidget);
  });

  testWidgets('端末に無い例文は、取り込みを待ってから出す', (tester) async {
    final loading = Completer<ThaiSentence?>();
    await _open(tester, loading.future, stage: LearningStage.sentence);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('戻る'), findsOneWidget);

    loading.complete(_sentence);
    await tester.pumpAndSettle();
    expect(find.text('お水をください。'), findsOneWidget);
  });

  testWidgets('取れなければ知らせて、戻れるようにする', (tester) async {
    await _open(tester, Future.value());
    await tester.pumpAndSettle();
    expect(find.text('データの読み込みに失敗しました'), findsOneWidget);
    await tester.tap(find.text('戻る'));
    await tester.pumpAndSettle();
    expect(find.text('途中'), findsOneWidget);
  });
}
