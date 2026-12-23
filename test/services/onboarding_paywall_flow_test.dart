// 初回のペイウォールを出す・見送る・保留を残す、の経路のテスト。
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thai_memo/presentation/providers/remaining_quota_provider.dart';
import 'package:thai_memo/presentation/providers/vocab_stats_provider.dart';
import 'package:thai_memo/presentation/screens/paywall_screen.dart';
import 'package:thai_memo/services/onboarding_paywall.dart';

const _pendingKey = 'onboarding_paywall_pending';

Future<bool> _run(
  WidgetTester tester, {
  required bool premium,
  required Stream<VocabStats> stats,
  bool isFirstSet = true,
}) async {
  late BuildContext context;
  late WidgetRef ref;
  await tester.pumpWidget(ProviderScope(
    overrides: [
      userDocSnapshotProvider.overrideWith((_) =>
          Stream.value(const UserDocSnapshot(data: null, isFromCache: false))),
      effectivePremiumProvider.overrideWithValue(premium),
      vocabStatsProvider.overrideWith((_) => stats),
    ],
    child: MaterialApp(home: Consumer(builder: (c, r, _) {
      context = c;
      ref = r;
      return const SizedBox();
    })),
  ));
  final result =
      maybeShowOnboardingPaywall(context, ref, isFirstSet: isFirstSet);
  await tester.pump(const Duration(seconds: 4));
  return result;
}

Future<bool?> _pending() async =>
    (await SharedPreferences.getInstance()).getBool(_pendingKey);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({_pendingKey: true}));

  testWidgets('100語超の人は1セット目で見送り、保留を残して案内へ進む', (tester) async {
    // 値が遅れて届いても、0 とみなさず待つ。
    final late = Stream.fromFuture(Future.delayed(const Duration(seconds: 1),
        () => const VocabStats(estimatedVocab: 100, testedVocab: 350)));
    expect(await _run(tester, premium: false, stats: late), isTrue);
    expect(await _pending(), isTrue);
  });

  testWidgets('プレミアムは出さずに保留を消し、案内へ進む', (tester) async {
    final stats = Stream.value(const VocabStats(testedVocab: 350));
    expect(await _run(tester, premium: true, stats: stats), isTrue);
    expect(await _pending(), isNull);
  });

  testWidgets('ペイウォールを出したまま終了した人には、次に案内だけを1回出す', (tester) async {
    const coachKey = 'onboarding_notif_coach_pending';
    SharedPreferences.setMockInitialValues({coachKey: true});
    Stream<VocabStats> stats() => Stream.value(const VocabStats());
    expect(await _run(tester, premium: false, stats: stats()), isTrue);
    expect(find.byType(PaywallScreen), findsNothing);
    expect((await SharedPreferences.getInstance()).getBool(coachKey), isNull);
    expect(await _run(tester, premium: false, stats: stats()), isFalse);
  });

  testWidgets('保留が無ければ何もしない', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final stats = Stream.value(const VocabStats());
    expect(await _run(tester, premium: false, stats: stats), isFalse);
  });
}
