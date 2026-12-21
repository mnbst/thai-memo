// 声調変化の Tips だけが表になり、ほかの Tips は文字のままなこと。
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thai_memo/core/constants/loading_tips.dart';
import 'package:thai_memo/l10n/app_localizations.dart';
import 'package:thai_memo/presentation/widgets/loading_tip_carousel.dart';
import 'package:thai_memo/presentation/widgets/tone_shift_tip_table.dart';

const _posts = {
  'guide_tone_shift',
  'guide_tone_shift_high',
  'guide_tone_shift_low',
};

void main() {
  for (final lang in ['ja', 'en', 'ko']) {
    test('$lang: 表になるのは声調変化の3件だけ', () {
      final tips = LoadingTips.all(lookupL10n(Locale(lang)));
      final tables = {
        for (final t in tips)
          if (ToneShiftTipRow.parse(t.thai) case final rows?) t.id: rows.length,
      };
      expect(tables, {'toneShift': 5, 'toneShiftHigh': 4, 'toneShiftLow': 5});
    });
  }

  test('X の投稿文も、声調変化の3件だけが表になる', () {
    final posts =
        (json.decode(File('tools/x_post/study_posts.json').readAsStringSync())
                as List)
            .cast<Map<String, dynamic>>();
    for (final (lang, key) in [('ja', 'text'), ('en', 'text_en')]) {
      final tables = <String>{};
      for (final post in posts) {
        final text = post[key] as String?;
        if (text == null) continue;
        final parts = text.trim().split('\n\n');
        if (parts.length > 1 && ToneShiftTipRow.parse(parts[1]) != null) {
          tables.add(post['id'] as String);
        }
      }
      expect(tables, _posts, reason: lang);
    }
  });

  test('行を 条件・タイ語・読み・意味・声調 に分ける', () {
    final rows = ToneShiftTipRow.parse(
        '記号なし มา maa 来る → 平ら\n่ พ่อ phɔ̂ɔ 父 → 下がる\n短母音＋-p・-t・-k รัก rák 愛 → 高い')!;
    expect(rows.map((r) => r.label), ['記号なし', '่', '短母音＋-p・-t・-k']);
    expect(rows[1].isMark, isTrue);
    expect([rows[1].thai, rows[1].roman, rows[1].meaning, rows[1].tone],
        ['พ่อ', 'phɔ̂ɔ', '父', '下がる']);
  });

  // LoadingCard の中で Tips に使える幅は、端末の幅から 72 引いたもの。
  for (final (device, scale, table) in [
    (393.0, 1.0, true),
    (360.0, 1.0, true),
    (320.0, 1.0, false),
    (393.0, 1.5, false),
    (320.0, 2.0, false),
  ]) {
    testWidgets('幅$device・文字$scale倍ではみ出さず、表=$table', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(device, 6000);
      addTearDown(tester.view.reset);
      for (final lang in ['ja', 'en', 'ko']) {
        final tips = LoadingTips.all(lookupL10n(Locale(lang)))
            .where((t) => t.id.startsWith('toneShift'));
        await tester.pumpWidget(MaterialApp(
          locale: Locale(lang),
          localizationsDelegates: L10n.localizationsDelegates,
          supportedLocales: L10n.supportedLocales,
          home: MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(scale)),
            child: Scaffold(
              body: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 36),
                children: [for (final t in tips) LoadingTipPreview(tip: t)],
              ),
            ),
          ),
        ));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.byType(LoadingTipPreview), findsNWidgets(3));
        final tables = find.byType(ToneShiftTipTable);
        expect(tables, table ? findsNWidgets(3) : findsNothing, reason: lang);
        // 表は、はみ出しても例外にならないので、文字の右端が枠の中かを見る。
        if (!table) continue;
        for (final text in find
            .descendant(of: tables, matching: find.byType(Text))
            .evaluate()) {
          final box = text.renderObject! as RenderBox;
          final right = box.localToGlobal(Offset(box.size.width, 0)).dx;
          expect(right, lessThanOrEqualTo(device - 36 - 22), reason: lang);
        }
      }
    });
  }
}
