import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thai_memo/core/constants/generation_constants.dart';
import 'package:thai_memo/l10n/app_localizations.dart';
import 'package:thai_memo/presentation/providers/settings_provider.dart';
import 'package:thai_memo/presentation/widgets/topic_picker.dart';

class _Settings extends StateNotifier<SettingsState>
    implements SettingsController {
  _Settings() : super(SettingsState.initial());

  final saved = <String?>[];

  @override
  Future<void> setGenerationParam(String key, String? value,
      {bool logChange = true}) async {
    saved.add(value);
    state = state
        .copyWith(generationParams: {...state.generationParams, key: value});
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

Future<_Settings> _pump(WidgetTester tester,
    {String lang = 'ja', double textScale = 1}) async {
  tester.view.physicalSize = const Size(375, 667);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final settings = _Settings();
  await tester.pumpWidget(ProviderScope(
    overrides: [settingsControllerProvider.overrideWith((ref) => settings)],
    child: MaterialApp(
      locale: Locale(lang),
      localizationsDelegates: L10n.localizationsDelegates,
      supportedLocales: L10n.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: Consumer(
        builder: (context, ref, _) => Scaffold(
          body: TextButton(
            onPressed: () => showTopicPicker(context, ref),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  ));
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return settings;
}

void main() {
  testWidgets('選んだテーマを保存し、次に開くと印が付く。おまかせで戻せる', (tester) async {
    final settings = await _pump(tester);
    await tester.tap(find.text('推し活'));
    await tester.pumpAndSettle();
    expect(settings.saved, [GenerationConstants.topics[16]]);

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
    await tester.tap(find.text('おまかせ'));
    await tester.pumpAndSettle();
    expect(settings.saved.last, isNull);
  });

  testWidgets('選ばずに閉じたら、テーマは変えない', (tester) async {
    final settings = await _pump(tester);
    await tester.tapAt(const Offset(180, 20));
    await tester.pumpAndSettle();
    expect(find.text('おまかせ'), findsNothing);
    expect(settings.saved, isEmpty);
  });

  for (final lang in ['ja', 'en', 'ko']) {
    testWidgets('小さい端末・大きい文字でもはみ出さない（$lang）', (tester) async {
      await _pump(tester, lang: lang, textScale: 1.6);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -3000));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
