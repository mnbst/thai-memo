import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thai_memo/core/config/app_config.dart';
import 'package:thai_memo/l10n/app_localizations.dart';
import 'package:thai_memo/presentation/providers/analytics_provider.dart';
import 'package:thai_memo/presentation/providers/auth_provider.dart';
import 'package:thai_memo/presentation/screens/interview_screen.dart';
import 'package:thai_memo/presentation/widgets/next_arrow_button.dart';
import 'package:thai_memo/presentation/widgets/mascot.dart';

import '../../helpers/fake_firebase.dart';

Widget _app({
  required VoidCallback onComplete,
  required FakeAnalyticsService analytics,
  VoidCallback? onExistingAccount,
}) {
  return ProviderScope(
    overrides: [
      analyticsServiceProvider.overrideWithValue(analytics),
      authControllerProvider.overrideWith((ref) => _StubAuth()),
    ],
    child: MaterialApp(
      localizationsDelegates: const [
        L10n.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: L10n.supportedLocales,
      locale: const Locale('ja'),
      home: InterviewScreen(
        onComplete: onComplete,
        onExistingAccount: onExistingAccount,
      ),
    ),
  );
}

/// 既存アカウントで必ず入れる認証。
class _StubAuth extends StateNotifier<AuthState> implements AuthController {
  _StubAuth() : super(const AuthState());

  @override
  Future<ExistingSignInResult> signInExisting({required bool apple}) async =>
      ExistingSignInResult.signedIn;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// 前置きを読み終えて設問へ入る。
Future<void> _enterQuestions(WidgetTester tester) async {
  await tester.tap(find.text('はじめる'));
  await tester.pumpAndSettle();
}

/// 選択肢をタップして次の設問へ送る。
Future<void> _answer(WidgetTester tester, String label) async {
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('回答すると応答を挟まず次の設問へ進む', (tester) async {
    final analytics = FakeAnalyticsService();
    await tester.pumpWidget(_app(onComplete: () {}, analytics: analytics));

    // 前置きを挟んでから設問に入る。
    expect(find.text('3つ質問させてください'), findsOneWidget);
    await _enterQuestions(tester);

    expect(find.text('1 / 3'), findsOneWidget);
    await _answer(tester, 'まったく初めて');

    // 途中に読み物を挟まない。次の設問がそのまま出る。
    expect(find.text('タイ語を使いたいのはどんな場面ですか？'), findsOneWidget);
    expect(find.text('2 / 3'), findsOneWidget);
    expect(find.text('次へ'), findsNothing);
  });

  testWidgets('「アカウントをお持ちの方」は、押したことと入れたことを別々に記録する', (tester) async {
    var entered = false;
    final analytics = FakeAnalyticsService();
    await tester.pumpWidget(_app(
      onComplete: () {},
      analytics: analytics,
      onExistingAccount: () => entered = true,
    ));
    Iterable<Object?> actions() =>
        analytics.interviewEvents.map((e) => e['action']);

    // 閉じただけなら、入れた扱いにしない。
    await tester.tap(find.text('アカウントをお持ちの方はこちら'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(actions(), ['start', 'have_account']);
    expect(entered, isFalse);

    await tester.tap(find.text('アカウントをお持ちの方はこちら'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(OutlinedButton));
    await tester.pumpAndSettle();
    expect(actions(),
        ['start', 'have_account', 'have_account', 'have_account_ok']);
    expect(entered, isTrue);
  });

  testWidgets('3問に答えると回答に沿った考え方が出る', (tester) async {
    var completed = false;
    final analytics = FakeAnalyticsService();
    await tester.pumpWidget(
      _app(onComplete: () => completed = true, analytics: analytics),
    );

    await _enterQuestions(tester);
    expect(find.text('タイ語はどのくらい学んでいますか？'), findsOneWidget);

    await _answer(tester, 'まったく初めて');
    await _answer(tester, '旅行で使いたい');
    await _answer(tester, '文字が読めない');

    // 箇条書き5点。学習段階・使う場面・学習単語・最初のセット・つまずきの越え方。
    expect(find.textContaining('音と意味'), findsOneWidget);
    expect(find.textContaining('学習単語が1つ'), findsOneWidget);
    expect(find.textContaining('最初は例文1つ'), findsOneWidget);
    // 「旅行で使いたい」には、旅行の場面を優先して届けると返す。
    expect(find.textContaining('旅行の場面'), findsOneWidget);
    // 「文字が読めない」には、タイ文字ガイドを案内する。
    expect(find.textContaining('タイ文字ガイド'), findsOneWidget);
    // 取れる時間の設問は外した（2026-12-30）。時間ごとの1行も出さない。
    expect(find.textContaining('数分あれば'), findsNothing);
    // 見出しは置かない。要約だけ読んでも何も伝わらないため。
    expect(find.text('今日の1文から'), findsNothing);
    expect(find.text('つまずきは仕組みで越える'), findsNothing);
    // 語彙推定の締め文はここに出さない（冗長になるため）。
    expect(find.textContaining('次の例文の難しさを調整'), findsNothing);
    // 強調マーカーは描画されない（パースされて色と太さになる）。
    expect(find.textContaining('**'), findsNothing);

    await tester.tap(find.byTooltip('使い方を見る'));
    await tester.pumpAndSettle();
    expect(completed, isTrue);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('${AppConfig.prefKeyInterviewPrefix}level'), 'none');
    expect(
      prefs.getString('${AppConfig.prefKeyInterviewPrefix}struggle'),
      'script',
    );
    expect(
      analytics.interviewEvents.map((e) => e['action']),
      containsAllInOrder(['start', 'answer', 'answer', 'answer', 'complete']),
    );
    expect(analytics.interviewLevels, ['none']);
  });

  testWidgets('考え方は上から1項目ずつ現れる', (tester) async {
    await tester
        .pumpWidget(_app(onComplete: () {}, analytics: FakeAnalyticsService()));
    await _enterQuestions(tester);
    await _answer(tester, 'まったく初めて');
    await _answer(tester, '旅行で使いたい');
    // 最後の回答は settle しない（考え方の出現アニメーションを見るため）。
    await tester.tap(find.text('文字が読めない'));
    await tester.pump();

    double opacityOf(int index) => tester
        .widget<FadeTransition>(
            find.byKey(ValueKey('philosophy_stagger_$index')))
        .opacity
        .value;

    // 出始めは見出し（0番）だけ。最後の項目（5番）とボタン（6番）はまだ。
    await tester.pump(const Duration(milliseconds: 380));
    expect(opacityOf(0), greaterThan(0.9));
    expect(opacityOf(5), lessThan(0.1));
    expect(opacityOf(6), lessThan(0.1));

    await tester.pumpAndSettle();
    expect(opacityOf(5), 1);
    expect(opacityOf(6), 1);
  });

  testWidgets('小さい画面でもスースーはボタンのすぐ上に見える', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(375, 667);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _app(onComplete: () {}, analytics: FakeAnalyticsService()),
    );
    await _enterQuestions(tester);
    await _answer(tester, 'まったく初めて');
    await _answer(tester, '旅行で使いたい');
    await _answer(tester, '文字が読めない');

    final mascot = tester.getRect(find.byType(MascotSpeech));
    final button = tester.getRect(find.byType(NextArrowButton));
    expect(button.top - mascot.bottom, 16);
    // 箇条書きと一緒にスクロールしない。
    await tester.drag(find.byType(ListView), const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byType(MascotSpeech)), mascot);
  });

  testWidgets('文字を大きくした小さい画面でも、はみ出さず最後まで読める', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(375, 667);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      _app(onComplete: () {}, analytics: FakeAnalyticsService()),
    );
    await _enterQuestions(tester);
    for (final label in ['まったく初めて', '旅行で使いたい', '文字が読めない']) {
      await tester.scrollUntilVisible(find.text(label), 80,
          scrollable: find.byType(Scrollable).last);
      await _answer(tester, label);
    }

    await tester.scrollUntilVisible(find.byType(MascotSpeech), 200,
        scrollable: find.byType(Scrollable).last);
    expect(tester.takeException(), isNull);
  });

  testWidgets('スキップは置かない（3問とも答える）', (tester) async {
    final analytics = FakeAnalyticsService();
    await tester.pumpWidget(_app(onComplete: () {}, analytics: analytics));
    await _enterQuestions(tester);

    expect(find.text('スキップ'), findsNothing);
  });
}
