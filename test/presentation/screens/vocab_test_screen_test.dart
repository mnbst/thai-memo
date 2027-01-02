import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thai_memo/data/datasources/backend_api_service.dart';
import 'package:thai_memo/data/models/vocab_test_step.dart';
import 'package:thai_memo/l10n/app_localizations.dart';
import 'package:thai_memo/presentation/providers/analytics_provider.dart';
import 'package:thai_memo/presentation/screens/vocab_test_screen.dart';

import '../../helpers/fake_firebase.dart';

/// 段を順に返す差し替え。回答は記録するだけで採点しない（採点はサーバー）。
class _FakeApi extends Fake implements BackendApiService {
  _FakeApi(this.steps, {this.error});

  final List<VocabTestStep> steps;
  Object? error;

  int calls = 0;
  int startCalls = 0;
  final List<List<int>> submitted = [];
  final List<int?> stages = [];

  VocabTestStep _next() {
    if (error != null) throw error!;
    final step = steps[calls.clamp(0, steps.length - 1)];
    calls++;
    return step;
  }

  @override
  Future<VocabTestStep> startVocabTest() async {
    startCalls++;
    return _next();
  }

  @override
  Future<VocabTestStep> submitVocabTest(List<int> answers, {int? stage}) async {
    submitted.add(answers);
    stages.add(stage);
    return _next();
  }

  final List<int?> quitStages = [];

  @override
  Future<VocabTestStep> quitVocabTest({int? stage}) async {
    quitStages.add(stage);
    return _next();
  }
}

VocabTestStep _stage(int stage) => VocabTestStep(
      done: false,
      stage: stage,
      totalStages: 6,
      questions: List.generate(
        4,
        (i) => VocabTestQuestion(
          word: 'คำ$stage$i',
          choices: [
            '訳$stage${i}a',
            '訳$stage${i}b',
            '訳$stage${i}c',
            '訳$stage${i}d'
          ],
        ),
      ),
    );

Widget _app(
  _FakeApi api, {
  void Function(int? vocab)? onFinished,
}) {
  return ProviderScope(
    overrides: [
      analyticsServiceProvider.overrideWithValue(FakeAnalyticsService())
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
      home: VocabTestScreen(
        source: 'test',
        onFinished: onFinished,
        api: api,
      ),
    ),
  );
}

Future<void> _start(WidgetTester tester) async {
  await tester.tap(find.text('はじめる'));
  await tester.pumpAndSettle();
}

/// 1段（4問）ぶん、先頭の選択肢を選ぶ。
Future<void> _answerStage(WidgetTester tester, int stage) async {
  for (var i = 0; i < 4; i++) {
    await tester.tap(find.text('訳$stage${i}a'));
    await tester.pumpAndSettle();
  }
}

void main() {
  testWidgets('1段で終わると4問だけ出して結果に着く', (tester) async {
    final api = _FakeApi([
      _stage(0),
      const VocabTestStep(done: true, vocab: 17, asked: 4),
    ]);
    await tester.pumpWidget(_app(api));
    await _start(tester);

    expect(find.text('1 問目'), findsOneWidget);
    await _answerStage(tester, 0);

    expect(find.text('約 17 語'), findsOneWidget);
    expect(api.submitted.single, [0, 0, 0, 0]);
  });

  testWidgets('通過すると次の段を続けて出す', (tester) async {
    final api = _FakeApi([
      _stage(0),
      _stage(1),
      const VocabTestStep(done: true, vocab: 150),
    ]);
    await tester.pumpWidget(_app(api));
    await _start(tester);
    await _answerStage(tester, 0);

    // 2段目の1問目。番号は段をまたいで通しで数える（振り出しに戻さない）。
    expect(find.text('5 問目'), findsOneWidget);
    // 進捗バーも巻き戻らない（6段中2段目の頭 ＝ 1/6 を超えている）。
    final bar = tester.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    expect(bar.value, greaterThan(1 / 6));
    await _answerStage(tester, 1);
    expect(find.text('約 150 語'), findsOneWidget);
  });

  testWidgets('わからないは誤答（-1）として送る', (tester) async {
    final api = _FakeApi([
      _stage(0),
      const VocabTestStep(done: true, vocab: 0),
    ]);
    await tester.pumpWidget(_app(api));
    await _start(tester);
    for (var i = 0; i < 4; i++) {
      await tester.tap(find.text('わからない'));
      await tester.pumpAndSettle();
    }
    expect(api.submitted.single, [-1, -1, -1, -1]);
  });

  // プレミアム限定・1日3回・セッション切れ。送り直しても結果は変わらないので
  // 再試行は出さない（出すと 1日3回の枠を空振りで使わせることになる）。
  testWidgets('受けられない理由はそのまま出し、再試行は出さない', (tester) async {
    final api = _FakeApi(
      const [],
      error: VocabTestUnavailableException(
        '語彙テストはプレミアム限定です',
        code: 'permission-denied',
      ),
    );
    await tester.pumpWidget(_app(api));
    await _start(tester);

    expect(find.text('語彙テストはプレミアム限定です'), findsOneWidget);
    expect(find.text('やり直す'), findsNothing);
  });

  // 通信断で段の送信が落ちただけなら、最初からやり直さずその段を送り直す。
  // _start に戻すと 1日3回の枠が 1 つ減る。
  testWidgets('段の送信が失敗したら、同じ段の送信を再試行する', (tester) async {
    final api =
        _FakeApi([_stage(0), const VocabTestStep(done: true, vocab: 50)]);
    await tester.pumpWidget(_app(api));
    await _start(tester);

    api.error = BackendApiException('通信に失敗しました');
    for (var i = 0; i < 4; i++) {
      await tester.tap(find.text('わからない'));
      await tester.pumpAndSettle();
    }
    expect(find.text('やり直す'), findsOneWidget);
    expect(api.startCalls, 1);

    api.error = null;
    await tester.tap(find.text('やり直す'));
    await tester.pumpAndSettle();

    // 開始し直していない。送ったのは同じ段・同じ回答。
    expect(api.startCalls, 1);
    expect(api.submitted, [
      [-1, -1, -1, -1],
      [-1, -1, -1, -1],
    ]);
    expect(api.stages, [0, 0]);
  });

  testWidgets('free 上限に掛かる結果では注意書きを出す', (tester) async {
    final api = _FakeApi([
      const VocabTestStep(done: true, vocab: 300, freeCapped: true),
    ]);
    await tester.pumpWidget(_app(api));
    await _start(tester);

    expect(find.textContaining('語彙スコアと例文の難しさは100語まで'), findsOneWidget);
    expect(find.textContaining('測定した300語から'), findsOneWidget);
  });

  testWidgets('「あとで」で受けずに閉じられる', (tester) async {
    final api = _FakeApi([_stage(0)]);
    int? finished = -1;
    await tester.pumpWidget(_app(api, onFinished: (v) => finished = v));

    await tester.tap(find.text('あとで'));
    await tester.pumpAndSettle();

    expect(finished, isNull);
    expect(api.calls, 0);
  });

  // 選択肢4つ＋設問語は、小さい端末で文字サイズを上げると縦に入らない。
  // 非スクロールの Column だと RenderFlex overflow で赤縞が出る。
  testWidgets('小さい画面と大きい文字でも溢れない', (tester) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    // MaterialApp が自前の MediaQuery を作るので、外から包んでも効かない。
    // 端末設定と同じ経路（PlatformDispatcher）で拡大する。
    tester.platformDispatcher.textScaleFactorTestValue = 1.8;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final api = _FakeApi([_stage(0)]);
    await tester.pumpWidget(_app(api));

    // イントロも Spacer で組んであるので、まずここで溢れないこと。
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('はじめる'));
    await tester.tap(find.text('はじめる'));
    await tester.pumpAndSettle();

    // 設問画面。選択肢4つ＋「わからない」まで、スクロールすれば全部届く。
    expect(tester.takeException(), isNull);
    expect(find.text('訳00a'), findsOneWidget);
    await tester.ensureVisible(find.text('わからない'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('AppBar の ✕ で抜けられる', (tester) async {
    final api = _FakeApi([_stage(0)]);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          analyticsServiceProvider.overrideWithValue(FakeAnalyticsService())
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
          // 押した先があること（＝閉じて戻る先があること）を作る。
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () => Navigator.push<void>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => VocabTestScreen(source: 'test', api: api),
                  ),
                ),
                child: const Text('開く'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('開く'));
    await tester.pumpAndSettle();
    expect(find.text('はじめる'), findsOneWidget);

    expect(find.byType(BackButton), findsNothing);
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();

    expect(find.text('はじめる'), findsNothing);
    expect(find.text('開く'), findsOneWidget);
  });

  testWidgets('ここで終えると、いまの段を送らずに結果へ着く', (tester) async {
    final api = _FakeApi([
      _stage(0),
      _stage(1),
      const VocabTestStep(done: true, vocab: 50),
    ]);
    await tester.pumpWidget(_app(api));
    await _start(tester);
    await _answerStage(tester, 0);

    await tester.tap(find.text('ここで終える'));
    await tester.pumpAndSettle();

    expect(api.quitStages, [1]);
    expect(api.submitted, hasLength(1));
    expect(find.text('約 50 語'), findsOneWidget);
  });

  testWidgets('1段も通らずに終えたら結果を出さずに閉じる', (tester) async {
    int? finished = -1;
    final api = _FakeApi([
      _stage(0),
      const VocabTestStep(done: true, measured: false),
    ]);
    await tester.pumpWidget(_app(api, onFinished: (v) => finished = v));
    await _start(tester);

    await tester.tap(find.text('ここで終える'));
    // 本番は onFinished が画面を閉じる。ここでは閉じないので読み込み表示が残る。
    await tester.pump();
    await tester.pump();

    expect(finished, isNull);
    expect(find.textContaining('約'), findsNothing);
  });

  testWidgets('段が飛んでも何問目かはサーバーの数で出し、戻ってもバーは下げない', (tester) async {
    VocabTestStep at(int stage, int answered) => VocabTestStep(
          done: false,
          stage: stage,
          totalStages: 15,
          answered: answered,
          questions: _stage(stage).questions,
        );
    final api = _FakeApi([
      at(0, 0),
      at(3, 4),
      at(1, 8),
      const VocabTestStep(done: true, vocab: 200),
    ]);
    await tester.pumpWidget(_app(api));
    await _start(tester);
    await _answerStage(tester, 0);
    expect(find.text('5 問目'), findsOneWidget);
    final before = tester
        .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
        .value!;

    await _answerStage(tester, 3);
    expect(find.text('9 問目'), findsOneWidget);
    final after = tester
        .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
        .value!;
    expect(after, greaterThanOrEqualTo(before));
    // 戻りは飛ばした2段だけ。残りが8問と決まるので、8問済みの次で 9/16。
    expect(after, closeTo(9 / 16, 0.001));
  });

  group('残りの段数', () {
    List<int> remaining(List<int> stages, {int total = 15}) {
      final r = VocabTestRemaining();
      return [
        for (final s in stages)
          (r..update(VocabTestStep(done: false, stage: s, totalStages: total)))
              .stages
      ];
    }

    test('最初は最大9段（54問）', () => expect(remaining([0]), [9]));
    test('段を飛ばすほど縮む', () {
      final r = remaining([0, 3, 6, 9, 12, 14, 13]);
      for (var i = 1; i < r.length; i++) {
        expect(r[i], lessThan(r[i - 1]), reason: '$r');
      }
      expect(r.last, 1);
    });
    test('落ちて戻ると、飛ばした段の数になる', () {
      expect(remaining([0, 3, 1, 2]).sublist(2), [2, 1]);
    });
    test('送り直しで同じ段が返っても変わらない', () {
      expect(remaining([0, 3, 3, 1, 1]).sublist(3), [2, 2]);
    });
    test('飛ばさない階段では残りの段数そのもの', () {
      expect(remaining([0, 1, 2], total: 11), [11, 10, 9]);
    });
  });
}
