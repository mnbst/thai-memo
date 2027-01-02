import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thai_memo/l10n/app_localizations.dart';
import 'package:thai_memo/presentation/widgets/floating_tab_bar.dart';

Future<List<int>> _pump(WidgetTester tester, {bool locked = false}) async {
  final selected = <int>[];
  var index = 0;
  await tester.pumpWidget(MaterialApp(
    locale: const Locale('ja'),
    localizationsDelegates: L10n.localizationsDelegates,
    supportedLocales: L10n.supportedLocales,
    home: StatefulBuilder(
      builder: (_, setState) => Scaffold(
        bottomNavigationBar: FloatingTabBar(
          index: index,
          dark: false,
          onSelect: (i) {
            selected.add(i);
            if (!locked) setState(() => index = i);
          },
        ),
      ),
    ),
  ));
  return selected;
}

/// 選択の面の左端。
double _pill(WidgetTester tester) => tester
    .getTopLeft(find.descendant(
      of: find.byType(Positioned),
      matching: find.byType(DecoratedBox),
    ))
    .dx;

void main() {
  testWidgets('押すと、選択の面が途中を通って次のタブへ移る', (tester) async {
    final selected = await _pump(tester);
    final start = _pill(tester);
    await tester.tap(find.text('設定'));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    final middle = _pill(tester);
    await tester.pumpAndSettle();
    final end = _pill(tester);

    expect(selected, [2]);
    expect(middle, greaterThan(start));
    expect(middle, lessThan(end));
    expect(find.byIcon(Icons.settings), findsOneWidget);
  });

  testWidgets('なぞって離した所のタブを選ぶ', (tester) async {
    final selected = await _pump(tester);
    final gesture =
        await tester.startGesture(tester.getCenter(find.text('学習')));
    await gesture.moveTo(tester.getCenter(find.text('復習')));
    await tester.pump();
    await gesture.moveTo(tester.getCenter(find.text('設定')));
    await tester.pump();
    expect(selected, isEmpty);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(selected, [2]);
  });

  testWidgets('タブが変わらなければ、面は元の位置へ戻る', (tester) async {
    await _pump(tester, locked: true);
    final start = _pill(tester);
    await tester.drag(find.text('学習'), const Offset(300, 0));
    await tester.pumpAndSettle();
    expect(_pill(tester), moreOrLessEquals(start, epsilon: .5));
  });

  testWidgets('読み上げの操作でも選べる', (tester) async {
    final handle = tester.ensureSemantics();
    final selected = await _pump(tester);
    tester.semantics.tap(find.semantics.byLabel('復習'));
    await tester.pumpAndSettle();
    expect(selected, [1]);
    handle.dispose();
  });
}
