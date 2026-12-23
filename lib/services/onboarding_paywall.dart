// =============================================================================
// onboarding_paywall.dart
// 初回のペイウォールを、1セット目のまとめクイズを終えたあとに一度だけ出す。
// 語彙テストの直後から普段の本数のセットのあとへ移したら、新規（iOS）のうち見る人が
// 約8割から3割前後に減った（2026-11〜12）。体験してからという順は保ったまま、
// 例文1つの最初のセットのあとへ早める。
//
// 語彙テストで100語を超えた free には、テストの直後に上限シート（vocab_cap_sheet.dart）を
// 出している。課金の案内が続かないよう、例文1つの最初のセットでは見送り、
// 次のセットのあとに出す。
//
// 以前は語彙テストの直後（最初の例文より前）に出していたが、何も体験する前に
// 値段を見せることになり、生成まで届かずに閉じる人がいた（2026-11）。
// まとめクイズを終え「次のセットへ」を押したところで出し、
// 見出しの上にそのクイズの結果を一言添える（スコアが上がった／上がらなかった）。
//
// 初回導線を終えた時点で「保留」を端末に立て、出したら消す。初回導線を
// このビルドより前に済ませた人には立たないので出ない。
// =============================================================================

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/app_localizations.dart';
import '../presentation/providers/remaining_quota_provider.dart';
import '../presentation/providers/vocab_stats_provider.dart';
import '../presentation/screens/paywall_screen.dart';
import '../presentation/screens/quiz_screen.dart';
import '../presentation/widgets/vocab_cap_sheet.dart';
import 'onboarding_progress_reporter.dart';

const String _pendingKey = 'onboarding_paywall_pending';

/// ペイウォールを出してから閉じるまで立てる。出したままアプリを終了した人には、
/// 次にまとめクイズを終えたとき、ペイウォールなしで通知の案内だけを出す。
const String _coachPendingKey = 'onboarding_notif_coach_pending';

/// 初回導線を終えたときに呼ぶ。最初のまとめクイズのあとで出す。
Future<void> markOnboardingPaywallPending() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool(_pendingKey, true);
}

/// users doc から見て、初回のペイウォールをまだ見ていないか。例文1つの最初の
/// セットで始めた人だけが対象。出したことは onboarding.paywall_open に残る。
bool onboardingPaywallUnfinished(Map<String, dynamic>? userData) {
  if (userData?['first_set_size'] != 1) return false;
  final onboarding = userData?['onboarding'];
  if (onboarding is Map && onboarding['paywall_open'] != null) return false;
  final quizzes = userData?['quiz_generated_count'];
  // 回数はまとめクイズを作った時点で増える。100語超の人は2回目のあとに出すので、
  // 2回目を作って「次のセットへ」を押す前の人（2）まで含める。
  return (quizzes is num ? quizzes : 0) < 3;
}

/// 初回のペイウォールを次のセットのあとへ見送るか。語彙テストの直後に上限シートを
/// 見た人（100語超）の、例文1つの最初のセットだけ。
@visibleForTesting
bool defersOnboardingPaywall({
  required bool isFirstSet,
  required int testedVocab,
}) =>
    isFirstSet && VocabCapSheet.isTestedOverCap(testedVocab);

/// [future] を短く待つ。失敗・時間切れは null にし、次のセットへ進むのを止めない。
Future<T?> _settled<T>(Future<T> future) async {
  try {
    return await future.timeout(const Duration(seconds: 3));
  } catch (_) {
    return null;
  }
}

/// まとめクイズの「次のセットへ」で呼ぶ。保留があれば一度だけ出す。
/// プレミアム（体験中・テスター含む）には出さず、保留だけ消す。
///
/// 保留があったとき（＝初回のまとめクイズのあと）は true を返す。プレミアムで
/// 飛ばした場合も、[defersOnboardingPaywall] で見送った場合も、前回ペイウォールを
/// 出したままアプリを終了していた場合も true。呼び出し側は
/// この場面で通知の案内を出す（案内は表示済みなら二度出ない）。
Future<bool> maybeShowOnboardingPaywall(
  BuildContext context,
  WidgetRef ref, {
  required bool isFirstSet,
}) async {
  final prefs = await SharedPreferences.getInstance();
  if (!(prefs.getBool(_pendingKey) ?? false)) {
    if (!(prefs.getBool(_coachPendingKey) ?? false)) return false;
    await prefs.remove(_coachPendingKey);
    return true;
  }
  if (!context.mounted) return false;

  // users doc が届く前は、体験中の人も free、語彙テストの値も 0 に見える。
  await _settled(ref.read(userDocSnapshotProvider.future));
  if (!context.mounted) return false;
  final stats = await _settled(ref.read(vocabStatsProvider.future));
  if (!context.mounted) return false;

  if (ref.read(effectivePremiumProvider)) {
    await prefs.remove(_pendingKey);
    return true;
  }
  if (defersOnboardingPaywall(
    isFirstSet: isFirstSet,
    testedVocab: stats?.testedVocab ?? 0,
  )) {
    return true;
  }

  final gain = await _settled(summaryQuizVocabGain(ref)) ?? 0;
  if (!context.mounted) return false;
  // 保留は出す直前に消す。先に消すと、上の待ちの間に閉じられた人に二度と出ない。
  await prefs.setBool(_coachPendingKey, true);
  await prefs.remove(_pendingKey);
  if (!context.mounted) return true;
  final l10n = L10n.of(context);
  // 最初の1セットは無料枠に数えないので、残りは人と場面で変わる。
  final setsLeft = ref.read(remainingSentencesProvider).valueOrNull ?? 0;
  const progress = OnboardingProgressReporter();
  unawaited(progress.mark('paywall_open'));
  await PaywallScreen.show(
    context,
    source: 'onboarding',
    lead: gain > 0
        ? l10n.paywallLeadScoreUp(gain)
        : setsLeft > 0
            ? l10n.paywallLeadSetsLeft(setsLeft)
            : null,
  );
  await prefs.remove(_coachPendingKey);
  unawaited(progress.mark('paywall_done'));
  return true;
}
