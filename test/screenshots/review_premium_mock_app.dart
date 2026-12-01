// =============================================================================
// review_premium_mock_app.dart
// 「プレミアムなら苦手な単語を覚えるまで何度でも復習」の見え方を確かめるモック。
// 上限到達（free）の画面を出す。ボタンから課金画面へ進める。
// Firebase・ストアなし。商品は差し込み、購入はしない。
//
//   flutter run -t test/screenshots/review_premium_mock_app.dart
//   flutter run -t test/screenshots/review_premium_mock_app.dart --dart-define=LANG=en
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:thai_memo/core/config/app_config.dart';
import 'package:thai_memo/core/theme/app_colors.dart';
import 'package:thai_memo/core/theme/app_theme.dart';
import 'package:thai_memo/l10n/app_localizations.dart';
import 'package:thai_memo/presentation/providers/analytics_provider.dart';
import 'package:thai_memo/presentation/providers/remaining_quota_provider.dart';
import 'package:thai_memo/presentation/providers/settings_provider.dart';
import 'package:thai_memo/presentation/providers/subscription_provider.dart';
import 'package:thai_memo/presentation/screens/paywall_screen.dart';
import 'package:thai_memo/services/analytics_service.dart';

const _lang = String.fromEnvironment('LANG', defaultValue: 'ja');

void main() => runApp(
      ProviderScope(
        overrides: [
          analyticsServiceProvider.overrideWithValue(_NoopAnalytics()),
          userDocSnapshotProvider.overrideWith(
            (ref) => Stream.value(
                const UserDocSnapshot(data: null, isFromCache: false)),
          ),
          subscriptionControllerProvider
              .overrideWith((ref) => _StubController()),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          locale: const Locale(_lang),
          localizationsDelegates: L10n.localizationsDelegates,
          supportedLocales: L10n.supportedLocales,
          theme: buildAppLightTheme(ThaiFont.sarabun),
          home: const _QuotaUpsellPage(),
        ),
      ),
    );

/// today_screen.dart の _buildQuotaUpsell を写したもの（free がセットを終えて上限に当たった状態）。
/// 本体を変えたらここも合わせる。
class _QuotaUpsellPage extends StatelessWidget {
  const _QuotaUpsellPage();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurface.withValues(alpha: 0.6);
    final l10n = L10n.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppConfig.defaultPadding * 2),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.emoji_events_outlined,
                    size: 64, color: AppColors.gold),
                const SizedBox(height: 20),
                Text(
                  l10n.quotaUpsellTitle(freeDailySets),
                  style: theme.textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.quotaUpsellBody,
                  style: theme.textTheme.bodyLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    onPressed: () =>
                        PaywallScreen.show(context, source: 'mock'),
                    child: Text(
                      l10n.quotaUpsellCta,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                Text(
                  l10n.quotaUpsellResetHours(5, 12),
                  style: theme.textTheme.bodySmall?.copyWith(color: muted),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StubController extends SubscriptionController {
  _StubController()
      : super(
          analytics: _NoopAnalytics(),
          l10n: () => lookupL10n(const Locale(_lang)),
        ) {
    state = SubscriptionState(
      product: _product('premium_monthly', 'プレミアム（月額）', '¥600', 600),
      yearlyProduct: _product('premium_annual', 'プレミアム（年額）', '¥4,800', 4800),
      lifetimeProduct:
          _product('premium_lifetime', 'プレミアム 買い切り', '¥5,800', 5800),
    );
  }

  static ProductDetails _product(
          String id, String title, String price, double rawPrice) =>
      ProductDetails(
        id: id,
        title: title,
        description: title,
        price: price,
        rawPrice: rawPrice,
        currencyCode: 'JPY',
      );
}

class _NoopAnalytics extends Fake implements AnalyticsService {
  @override
  Future<void> logPaywallView({
    required String source,
    required bool productLoaded,
    String? copyVersion,
  }) async {}

  @override
  Future<void> logTapPaywall({required String source}) async {}
}
