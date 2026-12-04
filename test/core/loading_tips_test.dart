import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thai_memo/core/constants/loading_tips.dart';
import 'package:thai_memo/l10n/app_localizations.dart';

void main() {
  test('どの言語でも件数がそろい、空の文言がない', () {
    for (final code in ['ja', 'en', 'ko']) {
      final tips = LoadingTips.all(lookupL10n(Locale(code)));
      expect(tips.length, LoadingTips.count, reason: code);
      for (final tip in tips) {
        expect(tip.emoji.trim(), isNotEmpty, reason: code);
        expect(tip.head.trim(), isNotEmpty, reason: code);
        expect(tip.thai.trim(), isNotEmpty, reason: '$code ${tip.head}');
        expect(tip.point.trim(), isNotEmpty, reason: '$code ${tip.head}');
      }
    }
  });

  test('タイ語の行にはタイ文字が入る', () {
    final thaiScript = RegExp(r'[฀-๿]');
    for (final code in ['ja', 'en', 'ko']) {
      for (final tip in LoadingTips.all(lookupL10n(Locale(code)))) {
        expect(thaiScript.hasMatch(tip.thai), isTrue,
            reason: '$code ${tip.head}');
      }
    }
  });
}
