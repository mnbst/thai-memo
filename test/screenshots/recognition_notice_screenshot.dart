// =============================================================================
// recognition_notice_screenshot.dart
// 発音練習で子音・母音を判定できなかったときの案内（RecognitionNotice）を
// iOS／Android の各状態で PNG に書き出す。文言の見た目確認用。
//
//   flutter test test/screenshots/recognition_notice_screenshot.dart \
//     --dart-define=OUT_DIR=build/notice --dart-define=LANG=ja
// =============================================================================

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thai_memo/core/theme/app_theme.dart';
import 'package:thai_memo/l10n/app_localizations.dart';
import 'package:thai_memo/presentation/providers/settings_provider.dart';
import 'package:thai_memo/presentation/widgets/pronunciation_practice.dart';
import 'package:thai_memo/services/speech_capture_service.dart';

const _fallbacks = ['NotoSans_regular', 'NotoSansJP'];
const _outDir = String.fromEnvironment('OUT_DIR', defaultValue: 'build/notice');
const _lang = String.fromEnvironment('LANG', defaultValue: 'ja');

const _cases = [
  ('ios_auth_denied', TargetPlatform.iOS, 'auth_denied'),
  ('ios_no_asset', TargetPlatform.iOS, 'no_on_device_asset'),
  ('android_no_asset', TargetPlatform.android, 'no_on_device_asset'),
  ('android_unsupported', TargetPlatform.android, 'language_unsupported'),
];

void main() {
  testWidgets('判定できないときの案内を撮る', (tester) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await _loadFonts();
    tester.view.physicalSize = const Size(390 * 3, 260 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    for (final (name, platform, status) in _cases) {
      debugDefaultTargetPlatformOverride = platform;
      final t = buildAppLightTheme(ThaiFont.sarabun);
      await tester.pumpWidget(ProviderScope(
          key: ValueKey(name),
          overrides: [
            speechCaptureServiceProvider.overrideWithValue(_FakeCapture()),
          ],
          child: MaterialApp(
            key: ValueKey(name),
            debugShowCheckedModeBanner: false,
            locale: const Locale(_lang),
            localizationsDelegates: L10n.localizationsDelegates,
            supportedLocales: L10n.supportedLocales,
            theme: t.copyWith(
              textTheme: t.textTheme.apply(fontFamilyFallback: _fallbacks),
              textButtonTheme: TextButtonThemeData(
                  style: ButtonStyle(
                      textStyle: const WidgetStatePropertyAll(
                          TextStyle(fontFamilyFallback: _fallbacks)))),
            ),
            home: Scaffold(
              body: RepaintBoundary(
                key: const ValueKey('shot'),
                child: Container(
                  color: t.colorScheme.surface,
                  padding: const EdgeInsets.all(16),
                  child: Builder(
                    builder: (context) => RecognitionNotice(
                      l10n: L10n.of(context),
                      recognitionStatus: status,
                    ),
                  ),
                ),
              ),
            ),
          )));
      await tester.pump(const Duration(seconds: 1));

      final boundary = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(const ValueKey('shot')));
      final bytes = await tester.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: 3);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        return data!.buffer.asUint8List();
      });
      final out = '$_outDir/$name.png';
      File(out)
        ..parent.createSync(recursive: true)
        ..writeAsBytesSync(bytes!);
      // ignore: avoid_print
      print('WROTE $out');
    }
    debugDefaultTargetPlatformOverride = null;
  });
}

class _FakeCapture extends SpeechCaptureService {
  @override
  Future<String> recognitionSupport({String localeId = 'th-TH'}) async =>
      'downloadable';
}

Future<void> _loadFonts() async {
  Future<void> load(String family, String path) async {
    final f = File(path);
    if (!f.existsSync()) return;
    await (FontLoader(family)
          ..addFont(Future.value(ByteData.sublistView(f.readAsBytesSync()))))
        .load();
  }

  const w = {
    'Regular': 'regular',
    'Medium': '500',
    'SemiBold': '600',
    'Bold': '700'
  };
  for (final e in w.entries) {
    await load('Sarabun_${e.value}', 'google_fonts/Sarabun-${e.key}.ttf');
    await load('NotoSans_${e.value}', 'google_fonts/NotoSans-${e.key}.ttf');
  }
  await load('MaterialIcons',
      '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  await load('NotoSansJP', 'tools/x_post/fonts/NotoSansJP-Regular.otf');
}
