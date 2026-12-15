import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thai_memo/core/constants/loading_tips.dart';
import 'package:thai_memo/core/loading_tip_deck.dart';
import 'package:thai_memo/l10n/app_localizations.dart';

void main() {
  final tips = LoadingTips.all(lookupL10n(const Locale('ja')));
  int levelOf(String id) => tips.firstWhere((t) => t.id == id).level;

  test('id は重ならず、段階は1〜3', () {
    expect(tips.map((t) => t.id).toSet().length, tips.length);
    expect(tips.map((t) => t.level).toSet(), {1, 2, 3});
  });

  test('スコアに合う段階までを、一巡するまで重ねずに出す', () {
    for (final (score, level) in [
      (0, 1),
      (99, 1),
      (100, 2),
      (299, 2),
      (300, 3)
    ]) {
      final deck = LoadingTipDeck();
      final n = tips.where((t) => t.level <= level).length;
      final ids = [for (var i = 0; i < n; i++) deck.pick(tips, score)];
      expect(ids.toSet().length, n, reason: '$score');
      expect(ids.every((id) => levelOf(id) <= level), isTrue);
      // 一巡したら出し直す。直前と同じものは続けない。
      expect(deck.pick(tips, score), isNot(ids.last));
    }
  });

  test('段階が上がると、新しい段階を多めに出す', () {
    var fresh = 0;
    for (var run = 0; run < 200; run++) {
      final deck = LoadingTipDeck()..pick(tips, 99);
      if (levelOf(deck.pick(tips, 100)) == 2) fresh++;
    }
    expect(fresh, greaterThan(120));
  });

  test('どの言語でも件数がそろい、空の文言がない', () {
    for (final code in ['ja', 'en', 'ko']) {
      final tips = LoadingTips.all(lookupL10n(Locale(code)));
      expect(tips.length, LoadingTips.count, reason: code);
      for (final tip in tips) {
        expect(tip.head.trim(), isNotEmpty, reason: code);
        expect(tip.thai.trim(), isNotEmpty, reason: '$code ${tip.head}');
        expect(tip.point.trim(), isNotEmpty, reason: '$code ${tip.head}');
      }
    }
  });
}
