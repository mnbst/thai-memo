// =============================================================================
// paywall_mock_app.dart
// ペイウォール（PaywallScreen）を Firebase・ストアなしでシミュレーターに出す。
// 商品は差し込み、購入はしない。見た目の調整中は r（hot reload）で確かめる。
//
//   scripts/run_mock.sh test/screenshots/paywall_mock_app.dart
//   左上のボタンで ja → en → ko と切り替わる。--dart-define=LANG=en で最初の言語を選ぶ。
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:thai_memo/core/theme/app_theme.dart';
import 'package:thai_memo/l10n/app_localizations.dart';
import 'package:thai_memo/presentation/providers/analytics_provider.dart';
import 'package:thai_memo/presentation/providers/remaining_quota_provider.dart';
import 'package:thai_memo/presentation/providers/settings_provider.dart';
import 'package:thai_memo/presentation/providers/subscription_provider.dart';
import 'package:thai_memo/presentation/screens/paywall_screen.dart';
import 'package:thai_memo/services/analytics_service.dart';
import 'package:thai_memo/services/purchase_service.dart';

const _langs = ['ja', 'en', 'ko'];
const _initialLang = String.fromEnvironment('LANG', defaultValue: 'ja');

/// 見本の価格（月額・年額・買い切り）。ja 以外は桁数を見るための仮の値。
const _prices = {
  'ja': ('JPY', ['¥600', '¥4,800', '¥5,800'], [600.0, 4800.0, 5800.0]),
  'en': ('USD', [r'$4.99', r'$39.99', r'$49.99'], [4.99, 39.99, 49.99]),
  'ko': ('KRW', ['₩6,600', '₩55,000', '₩66,000'], [6600.0, 55000.0, 66000.0]),
};

void main() => runApp(const _MockApp());

class _MockApp extends StatefulWidget {
  const _MockApp();

  @override
  State<_MockApp> createState() => _MockAppState();
}

class _MockAppState extends State<_MockApp> {
  String _lang = _initialLang;

  void _nextLang() => setState(
      () => _lang = _langs[(_langs.indexOf(_lang) + 1) % _langs.length]);

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      // 言語ごとに価格も差し替えるので、丸ごと作り直す。
      key: ValueKey(_lang),
      overrides: [
        analyticsServiceProvider.overrideWithValue(_NoopAnalytics()),
        userDocSnapshotProvider.overrideWith(
          (ref) => Stream.value(
              const UserDocSnapshot(data: null, isFromCache: false)),
        ),
        subscriptionControllerProvider
            .overrideWith((ref) => _StubController(_lang)),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: Locale(_lang),
        localizationsDelegates: L10n.localizationsDelegates,
        supportedLocales: L10n.supportedLocales,
        theme: buildAppLightTheme(ThaiFont.sarabun),
        home: Builder(
          builder: (context) => Stack(
            children: [
              PaywallScreen(
                source: 'mock',
                lead: L10n.of(context).paywallLeadScoreUp(4),
              ),
              // 本番には無い、モック用の言語切り替え。閉じるボタンの行の左の空き。
              SafeArea(
                child: TextButton(
                  onPressed: _nextLang,
                  child: Text(_lang.toUpperCase()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StubController extends SubscriptionController {
  _StubController(String lang)
      : super(
          analytics: _NoopAnalytics(),
          l10n: () => lookupL10n(Locale(lang)),
        ) {
    final (currency, labels, raws) = _prices[lang]!;
    ProductDetails product(String id, int i) => ProductDetails(
          id: id,
          title: id,
          description: id,
          price: labels[i],
          rawPrice: raws[i],
          currencyCode: currency,
        );
    final monthly = product('premium_monthly', 0);
    final yearly = product('premium_annual', 1);
    state = SubscriptionState(
      product: monthly,
      yearlyProduct: yearly,
      lifetimeProduct: product('premium_lifetime', 2),
      trials: {
        PremiumPlan.monthly: StoreTrial(product: monthly, days: 7),
        PremiumPlan.yearly: StoreTrial(product: yearly, days: 7),
      },
    );
  }
}

class _NoopAnalytics extends Fake implements AnalyticsService {
  @override
  Future<void> logPaywallView({
    required String source,
    required bool productLoaded,
    String? storeError,
  }) async {}

  @override
  Future<void> logTapPaywall({required String source}) async {}
}
