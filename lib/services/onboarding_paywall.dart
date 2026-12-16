// =============================================================================
// onboarding_paywall.dart
// 初回のペイウォールを、2セット目のまとめクイズを終えたあとに一度だけ出す。
// 例文1つの最初のセットのあとでは出さない（learning_screen.dart）。サーバーが最初から
// 普段の本数を返した場合は、1セット目のあとに出る。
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
import '../presentation/screens/paywall_screen.dart';
import '../presentation/screens/quiz_screen.dart';
import 'onboarding_progress_reporter.dart';

const String _pendingKey = 'onboarding_paywall_pending';

/// 初回導線を終えたときに呼ぶ。最初のまとめクイズのあとで出す。
Future<void> markOnboardingPaywallPending() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool(_pendingKey, true);
}

/// users doc から見て、初回のペイウォールを出す場面（2回目のまとめクイズ）に
/// まだ届いていないか。例文1つの最初のセットで始めた人だけが対象。
bool onboardingPaywallUnfinished(Map<String, dynamic>? userData) {
  if (userData?['first_set_size'] != 1) return false;
  final quizzes = userData?['quiz_generated_count'];
  return (quizzes is num ? quizzes : 0) < 2;
}

/// まとめクイズの「次のセットへ」で呼ぶ。保留があれば一度だけ出す。
/// プレミアム（体験中・テスター含む）には出さず、保留だけ消す。
///
/// 保留を消費したとき（＝初回のまとめクイズのあと）は true を返す。
/// プレミアムでペイウォールを飛ばした場合も true。呼び出し側はこの場面で
/// 通知の案内を出す。
Future<bool> maybeShowOnboardingPaywall(
  BuildContext context,
  WidgetRef ref,
) async {
  final prefs = await SharedPreferences.getInstance();
  if (!(prefs.getBool(_pendingKey) ?? false)) return false;
  await prefs.remove(_pendingKey);
  if (!context.mounted) return false;
  if (ref.read(effectivePremiumProvider)) return true;

  final gain = await summaryQuizVocabGain(ref);
  if (!context.mounted) return true;
  final l10n = L10n.of(context);
  const progress = OnboardingProgressReporter();
  unawaited(progress.mark('paywall_open'));
  await PaywallScreen.show(
    context,
    source: 'onboarding',
    lead: gain > 0 ? l10n.paywallLeadScoreUp(gain) : l10n.paywallLeadFirstSet,
  );
  unawaited(progress.mark('paywall_done'));
  return true;
}
