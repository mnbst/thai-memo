// =============================================================================
// tip_card_screenshot.dart
// Tips・ガイドの投稿文を、アプリと同じ色・フォントの縦長カード（9:16）の画像にする。
// TikTok の写真投稿に使う。通常の `flutter test` では拾われない。
//
//   flutter test test/screenshots/tip_card_screenshot.dart \
//     --dart-define=TIP_TEXT=build/x_post/text.txt \
//     --dart-define=TIP_OUT=build/x_post/tip_ja.png \
//     --dart-define=X_POST_LANG=ja \
//     --dart-define=TIP_LABEL=Guide   # 既定は Tips
//
// 1行目を見出し、空行のあとを本文として組む。
// 子音クラスごとの声調変化（guide_tone_shift*）は、アプリの Tips と同じ表にする。
// =============================================================================

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thai_memo/core/theme/app_colors.dart';
import 'package:thai_memo/core/theme/app_theme.dart';
import 'package:thai_memo/l10n/app_localizations.dart';
import 'package:thai_memo/presentation/providers/settings_provider.dart';
import 'package:thai_memo/presentation/widgets/tone_shift_tip_table.dart';

import 'x_post_common.dart';

const String _lang = String.fromEnvironment('X_POST_LANG', defaultValue: 'ja');

/// 左上の見出し。Tips は Tips、ガイドは Guide。
const String _label = String.fromEnvironment('TIP_LABEL', defaultValue: 'Tips');

/// 9:16 の論理サイズ。描画倍率 3 で 1179×2096。
const Size _size = Size(393, 698.7);
const _key = ValueKey('tip-card');

/// 右上に置くマスコットのスースー。
const _mascot = AssetImage('assets/mascot/betta_happy.png');

void main() {
  const textPath = String.fromEnvironment(
    'TIP_TEXT',
    defaultValue: 'build/x_post/text.txt',
  );
  const outPath = String.fromEnvironment(
    'TIP_OUT',
    defaultValue: 'build/x_post/tip.png',
  );

  testWidgets('Tips の文をカード画像に書き出す', (tester) async {
    // フォントの読み込みだけ使う（例文は読まない）。
    await loadPostFonts();
    tester.view.devicePixelRatio = postPixelRatio;
    tester.view.physicalSize = _size * postPixelRatio;
    addTearDown(tester.view.reset);

    // 絵文字のフォントが無く豆腐になるので、カードからは落とす（投稿文には残る）。
    var text = _stripEmoji(File(textPath).readAsStringSync()).trim();
    // 韓国語は単語の途中で改行しない（ハングルの間に改行を禁じる見えない文字を入れる）。
    if (_lang == 'ko') {
      text = text.replaceAll(RegExp(r'(?<=[가-힣])(?=[가-힣])'), '\u2060');
    }
    final parts = text.split(RegExp(r'\n\s*\n'));
    final title = parts.first.trim();
    final body = parts.skip(1).join('\n\n').trim();

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: const Locale(_lang),
        localizationsDelegates: L10n.localizationsDelegates,
        supportedLocales: L10n.supportedLocales,
        theme: postThemeWithFallbacks(buildAppLightTheme(ThaiFont.sarabun)),
        home: RepaintBoundary(
          key: _key,
          child: _TipCard(title: title, body: body),
        ),
      ),
    );
    // テストの描画では画像の読み込みを待たないと空のまま写る。
    await tester.runAsync(() => precacheImage(
          _mascot,
          tester.element(find.byKey(_key)),
        ));
    await tester.pumpAndSettle();

    final png = (await tester.runAsync(() => capturePost(tester, _key)))!;
    File(outPath)
      ..parent.createSync(recursive: true)
      ..writeAsBytesSync(png);
  });
}

/// 絵文字（記号・絵文字の面と異体字セレクタ・ZWJ）を除く。
String _stripEmoji(String text) => text
    .replaceAll(
      RegExp(
        r'[\u{1F000}-\u{1FAFF}\u{2600}-\u{27BF}\u{FE0F}\u{200D}\u{2B50}\u{2B55}]',
        unicode: true,
      ),
      '',
    )
    .replaceAll(RegExp(r'[ \t]+\n'), '\n');

class _TipCard extends StatelessWidget {
  const _TipCard({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appName = L10n.of(context).appTitle;
    // 表は行が高いので、余白と文字を詰めて1画面に収める。
    final rows = ToneShiftTipRow.parse(body.split('\n\n').first);
    final table = rows != null;
    return ColoredBox(
      color: AppColors.paper,
      child: Padding(
        padding: table
            ? const EdgeInsets.fromLTRB(18, 36, 18, 24)
            : const EdgeInsets.fromLTRB(24, 56, 24, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(width: 4, height: 18, color: AppColors.gold),
                const SizedBox(width: 8),
                Text(
                  _label,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: AppColors.goldInk,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                  ),
                ),
                const Spacer(),
                Image(image: _mascot, width: table ? 68 : 84),
              ],
            ),
            const Spacer(),
            Container(
              padding: EdgeInsets.symmetric(
                  horizontal: table ? 18 : 22, vertical: table ? 16 : 26),
              decoration: BoxDecoration(
                color: AppColors.indigo,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Text(
                table ? title.replaceFirst('、', '、\n') : title,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                  fontSize: table ? 21 : 23,
                  fontWeight: FontWeight.w700,
                  height: 1.45,
                ),
              ),
            ),
            SizedBox(height: table ? 12 : 16),
            if (body.isNotEmpty)
              Container(
                padding: table
                    ? const EdgeInsets.fromLTRB(12, 10, 12, 16)
                    : const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: _TipCardBody(
                  body: body,
                  rows: rows,
                  style:
                      (theme.textTheme.bodyLarge ?? const TextStyle()).copyWith(
                    color: AppColors.indigo,
                    fontSize: 19,
                    height: 1.7,
                  ),
                ),
              ),
            const Spacer(),
            Center(
              child: Text(
                appName,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: AppColors.goldInk,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 本文。声調変化の行の段落だけ表にし、残りは文字で出す。
class _TipCardBody extends StatelessWidget {
  const _TipCardBody({required this.body, this.rows, required this.style});

  final String body;

  /// 本文の最初の段落を読み取った表。無ければ全部文字。
  final List<ToneShiftTipRow>? rows;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final rows = this.rows;
    if (rows == null) return Text(body, style: style);
    final small = style.copyWith(fontSize: 16, height: 1.4);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ToneShiftTipTable(
          rows: rows,
          thaiStyle: style.copyWith(fontSize: 23, height: 1.35),
          textStyle: small,
          toneStyle: small.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Text(
            body.split('\n\n').skip(1).join('\n\n'),
            style: style.copyWith(fontSize: 15.5, height: 1.5),
          ),
        ),
      ],
    );
  }
}
