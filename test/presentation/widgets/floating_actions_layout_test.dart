import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thai_memo/l10n/app_localizations.dart';
import 'package:thai_memo/presentation/providers/analytics_provider.dart';
import 'package:thai_memo/presentation/screens/quick_guide_screen.dart';
import 'package:thai_memo/presentation/widgets/next_arrow_button.dart';
import 'package:thai_memo/presentation/widgets/vocab_cap_sheet.dart';

import '../../helpers/fake_firebase.dart';

void main() {
  // 小さい画面・大きい文字で、中身がボタンの後ろまで続き、最後まで送れば隠れない。
  for (final (name, screen) in [
    ('使い方', QuickGuideScreen(measureNext: true, onDone: () {})),
    ('語彙上限', const Scaffold(body: VocabCapSheet())),
  ]) {
    testWidgets('$nameは、中身がボタンの後ろを通り、最後は隠れない', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(ProviderScope(
        overrides: [
          analyticsServiceProvider.overrideWithValue(FakeAnalyticsService()),
        ],
        child: MaterialApp(
          locale: const Locale('ja'),
          localizationsDelegates: L10n.localizationsDelegates,
          supportedLocales: L10n.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(1.4)),
            child: child!,
          ),
          home: screen,
        ),
      ));
      await tester.pumpAndSettle();

      final button = find.byWidgetPredicate(
        (w) => w is FilledButton || w is NextArrowButton,
      );
      final scroll = find.byType(SingleChildScrollView);
      expect(tester.getRect(scroll).bottom,
          greaterThan(tester.getRect(button).bottom));

      await tester.drag(scroll, const Offset(0, -3000));
      await tester.pumpAndSettle();
      final content =
          find.descendant(of: scroll, matching: find.byType(Column)).first;
      expect(
        tester.getRect(content).bottom,
        lessThanOrEqualTo(tester.getRect(button).top),
      );
      expect(tester.takeException(), isNull);
    });
  }
}
