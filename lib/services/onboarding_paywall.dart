// =============================================================================
// onboarding_paywall.dart
// 初回のペイウォールを、最初のまとめクイズを終えたあとに一度だけ出す。
//
// 以前は語彙テストの直後（最初の例文より前）に出していたが、何も体験する前に
// 値段を見せることになり、生成まで届かずに閉じる人がいた（2026-11）。
// 1セット読んでまとめクイズを終え「次のセットへ」を押したところで出し、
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
import 'remote_copy.dart';

const String _pendingKey = 'onboarding_paywall_pending';

/// 初回導線を終えたときに呼ぶ。最初のまとめクイズのあとで出す。
Future<void> markOnboardingPaywallPending() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool(_pendingKey, true);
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
    lead: gain > 0
        ? ref.copy(
            context,
            'paywallLeadScoreUp',
            l10n.paywallLeadScoreUp(gain),
            source: 'onboarding',
            args: {'diff': gain},
            listen: false,
          )
        : ref.copy(
            context,
            'paywallLeadFirstSet',
            l10n.paywallLeadFirstSet,
            source: 'onboarding',
            listen: false,
          ),
  );
  unawaited(progress.mark('paywall_done'));
  return true;
}
