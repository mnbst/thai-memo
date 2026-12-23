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
  return (quizzes is num ? quizzes : 0) < 2;
}

/// 初回のペイウォールを次のセットのあとへ見送るか。語彙テストの直後に上限シートを
/// 見た人（100語超）の、例文1つの最初のセットだけ。
@visibleForTesting
bool defersOnboardingPaywall({
  required bool isFirstSet,
  required int testedVocab,
}) =>
    isFirstSet && VocabCapSheet.isTestedOverCap(testedVocab);

/// まとめクイズの「次のセットへ」で呼ぶ。保留があれば一度だけ出す。
/// プレミアム（体験中・テスター含む）には出さず、保留だけ消す。
///
/// 保留があったとき（＝初回のまとめクイズのあと）は true を返す。プレミアムで
/// 飛ばした場合も、[defersOnboardingPaywall] で見送った場合も true。呼び出し側は
/// この場面で通知の案内を出す（案内は表示済みなら二度出ない）。
Future<bool> maybeShowOnboardingPaywall(
  BuildContext context,
  WidgetRef ref, {
  required bool isFirstSet,
}) async {
  final prefs = await SharedPreferences.getInstance();
  if (!(prefs.getBool(_pendingKey) ?? false)) return false;
  if (!context.mounted) return false;
  if (!ref.read(effectivePremiumProvider) &&
      defersOnboardingPaywall(
        isFirstSet: isFirstSet,
        testedVocab:
            ref.read(vocabStatsProvider).valueOrNull?.testedVocab ?? 0,
      )) {
    return true;
  }
  await prefs.remove(_pendingKey);
  if (!context.mounted) return false;
  if (ref.read(effectivePremiumProvider)) return true;

  final gain = await summaryQuizVocabGain(ref);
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
  unawaited(progress.mark('paywall_done'));
  return true;
}
