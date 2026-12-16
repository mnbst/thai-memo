/// purchase_service.dart — アプリ内課金（In-App Purchase）サービス
///
/// 「まいにちタイ語」アプリのサブスクリプション購入を管理するクライアント側サービス。
/// Flutter の in_app_purchase パッケージを使用し、iOS（StoreKit）/ Android（Google Play Billing）
/// 両プラットフォームのアプリ内課金を統一的に扱う。
///
/// 【決済フロー全体像】
/// 1. ユーザーがペイウォール画面で「プレミアムに登録」をタップ
/// 2. 本サービスの buy() で OS ネイティブの決済シートを表示
/// 3. 決済完了後、purchaseStream 経由で購入結果を受信
/// 4. _verifyAndComplete() でサーバー側 Cloud Function（verifySubscription）に
///    購入トークンを送信し、ストア API で正当性を検証
/// 5. 検証成功後、サーバーが Firestore の users/{uid}.tier を 'premium' に更新
/// 6. コールバック経由で SubscriptionController に通知 → UI が更新される
///
/// 【商品構成】
/// - premium_monthly: 月額サブスクリプション（自動更新型）
///   ※ buyNonConsumable() を使用しているが、サブスクリプションは
///     in_app_purchase パッケージでは nonConsumable として扱う仕様
/// - premium_annual: 年額サブスクリプション（自動更新型）。iOS は月額と同じグループ。
/// - premium_lifetime: 買い切り（非消費型 / Play の一時購入）。期限が無く、返金・取消でのみ失効する。
///
/// 【ストアごとの違い】
/// - 月額↔年額の切り替え: iOS は同じ購読グループなので StoreKit が自動で処理する。
///   Android は今の購読を ChangeSubscriptionParam で渡さないと2本目の購読になる。
///
/// 【関連ファイル】
/// - subscription_provider.dart: 購入状態の Riverpod 状態管理
/// - paywall_screen.dart: 購入 UI（ペイウォール）
/// - verifySubscription.ts: サーバー側の購入検証 Cloud Function
/// - handleAppStoreNotification.ts: App Store からの更新/解約通知ハンドラ
/// - handlePlayNotification.ts: Google Play からの更新/解約通知ハンドラ
library;

import 'dart:async';

import 'package:cloud_functions/cloud_functions.dart';

import '../l10n/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart'
    show ReplacementMode;
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:in_app_purchase_storekit/in_app_purchase_storekit.dart';
import 'package:in_app_purchase_storekit/store_kit_2_wrappers.dart';
import 'package:in_app_purchase_storekit/store_kit_wrappers.dart';

import '../core/config/firebase_config.dart';
import '../core/platform/store_platform.dart';
import 'analytics_service.dart';
import 'firebase_auth_service.dart';

/// アプリ内課金の商品ID（App Store Connect / Google Play Console で登録した ID と一致させる）
/// tester環境では premium_monthly_test、それ以外は premium_monthly を使用
const String kProductIdPremiumMonthly =
    String.fromEnvironment('ENV') == 'tester'
        ? 'premium_monthly_test'
        : 'premium_monthly';

/// 年額プランの商品ID（自動更新型）。
const String kProductIdPremiumYearly = String.fromEnvironment('ENV') == 'tester'
    ? 'premium_annual_test'
    : 'premium_annual';

/// 買い切りプランの商品ID（非消費型）。
const String kProductIdPremiumLifetime =
    String.fromEnvironment('ENV') == 'tester'
        ? 'premium_lifetime_test'
        : 'premium_lifetime';

/// 選べるプラン。どれも付与される権利は同じ premium で、支払い方だけが違う。
enum PremiumPlan { monthly, yearly, lifetime }

/// ストアの無料トライアル（月額・年額の初回特典）。
///
/// 有無も日数もストアの設定から都度引く。App Store Connect / Play Console の
/// 開始日・期間を変えても、アプリの表示が勝手に追従する。
class StoreTrial {
  const StoreTrial({required this.product, required this.days});

  /// トライアル付きで買うための商品。iOS は表示用と同じ商品（特典はストアが
  /// 自動で当てる）。Android は無料期間付きオファーの商品で、価格が「無料」に
  /// なるので表示には使わない。
  final ProductDetails product;

  /// 無料期間の日数。
  final int days;
}

/// ペイウォールに出す購入可能な商品。
///
/// yearly と lifetime は、ストアに未登録の環境で null になりうる。
class PremiumProducts {
  const PremiumProducts({
    required this.monthly,
    this.yearly,
    this.lifetime,
    this.trials = const {},
  });

  final ProductDetails monthly;
  final ProductDetails? yearly;
  final ProductDetails? lifetime;

  /// 無料トライアル。オファーが有効で、本人が使えるプランだけ入る。
  final Map<PremiumPlan, StoreTrial> trials;
}

/// 購入状態の変化を通知するコールバック型
typedef PurchaseCallback = void Function();
typedef PurchaseVerifier = Future<void> Function(PurchaseDetails purchase);

/// 課金商品の取得失敗時に、UIへ表示するための説明付き例外
class PurchaseProductLoadException implements Exception {
  PurchaseProductLoadException(this.message, {this.reason = 'load_failed'});

  final String message;

  /// 計測用の失敗理由（query_error / not_found / empty / load_failed）。
  /// 問い合わせで「買えない」と言われたとき、ログだけで原因を分けるため。
  final String reason;

  @override
  String toString() => message;
}

/// in_app_purchase パッケージのラッパーサービス
///
/// 購入フロー（開始→ストリーム監視→サーバー検証→完了）を一元管理する。
/// SubscriptionController から呼び出され、購入結果をコールバックで返す。
class PurchaseService {
  PurchaseService({
    required this.l10n,
    FirebaseFunctions? functions,
    AnalyticsService? analytics,
    InAppPurchase? iap,
    PurchaseVerifier? verifier,
  })  : _functions = functions,
        _analytics = analytics,
        _iap = iap ?? InAppPurchase.instance,
        _verifier = verifier;

  final InAppPurchase _iap;
  final FirebaseFunctions? _functions;
  final PurchaseVerifier? _verifier;

  /// 購入結果の計測先。未指定なら計測しない（テスト用）。
  final AnalyticsService? _analytics;
  StreamSubscription<List<PurchaseDetails>>? _subscription;
  final Set<Future<void>> _pendingVerifications = {};

  /// 購入完了時のコールバック（SubscriptionControllerがセット）
  PurchaseCallback? onPurchaseCompleted;

  /// 購入エラー時のコールバック
  /// 文言は言語設定に追従させたいので、値ではなく都度引く関数を持つ。
  final L10n Function() l10n;

  void Function(String message)? onPurchaseError;

  /// 購入キャンセル時のコールバック
  PurchaseCallback? onPurchaseCanceled;

  /// 購入が承認待ちになった時のコールバック
  void Function(String message)? onPurchasePending;

  /// サービスを初期化し、購入ストリームの監視を開始
  ///
  /// purchaseStream はアプリ起動中の全購入イベント（新規購入・復元・エラー・キャンセル）を
  /// リアルタイムで配信するストリーム。OS 側の決済処理完了後に自動的にイベントが届く。
  /// アプリ起動時に1回だけ呼び出す（main.dart で実行）。
  Future<bool> initialize() async {
    if (_subscription != null) return true;

    final available = await _iap.isAvailable();
    if (!available) return false;

    _subscription = _iap.purchaseStream.listen(
      _onPurchaseUpdate,
      onDone: () {
        _subscription?.cancel();
        _subscription = null;
      },
      onError: (Object error) {
        debugPrint('Purchase stream error: $error');
        final failedSubscription = _subscription;
        _subscription = null;
        unawaited(failedSubscription?.cancel() ?? Future<void>.value());
        onPurchaseError?.call(l10n().errPurchaseStatusFailed);
      },
    );
    return true;
  }

  /// 販売中の商品情報を取得する。
  ///
  /// 月額・年額・買い切りを1回の問い合わせでまとめて引く。年額と買い切りは
  /// 見つからなくても失敗にはせず null を返す（月額だけで購入できる）。
  /// 月額が引けないときだけ、これまで通り例外にする。
  Future<PremiumProducts> fetchProducts() async {
    final ids = <String>{
      kProductIdPremiumMonthly,
      kProductIdPremiumYearly,
      kProductIdPremiumLifetime,
    };

    final response = await _iap.queryProductDetails(ids);
    if (response.error != null) {
      debugPrint('Product query error: ${response.error}');
      throw PurchaseProductLoadException(
        response.error!.message,
        reason: 'query_error',
      );
    }

    if (response.notFoundIDs.contains(kProductIdPremiumMonthly)) {
      throw PurchaseProductLoadException(
        'ストアで課金商品 $kProductIdPremiumMonthly が見つかりませんでした',
        reason: 'not_found',
      );
    }

    if (response.productDetails.isEmpty) {
      throw PurchaseProductLoadException(
        l10n().errProductLoadFailed,
        reason: 'empty',
      );
    }

    // Android は1つの商品が基本プランとオファーの数だけ並んで返る。
    // 価格の表示には基本プラン（offerId が無いもの）を使う。オファーの価格は
    // 最初の期間の値（無料トライアルなら「無料」）になっている。
    ProductDetails? find(String id) {
      ProductDetails? first;
      for (final product in response.productDetails) {
        if (product.id != id) continue;
        if (product is GooglePlayProductDetails &&
            product.subscriptionIndex != null &&
            product
                    .productDetails
                    .subscriptionOfferDetails![product.subscriptionIndex!]
                    .offerId !=
                null) {
          first ??= product;
          continue;
        }
        return product;
      }
      return first;
    }

    final monthly = find(kProductIdPremiumMonthly);
    if (monthly == null) {
      throw PurchaseProductLoadException(l10n().errProductLoadFailed);
    }
    if (response.notFoundIDs.contains(kProductIdPremiumYearly)) {
      // 年額を未登録の環境でも月額は売れる状態を保つ。
      debugPrint('Yearly product not found: $kProductIdPremiumYearly');
    }
    if (response.notFoundIDs.contains(kProductIdPremiumLifetime)) {
      // 買い切りを未登録の環境でも月額は売れる状態を保つ。
      debugPrint('Lifetime product not found: $kProductIdPremiumLifetime');
    }

    final yearly = find(kProductIdPremiumYearly);
    final trials = <PremiumPlan, StoreTrial>{};
    for (final (plan, product) in [
      (PremiumPlan.monthly, monthly),
      (PremiumPlan.yearly, yearly),
    ]) {
      if (product == null) continue;
      final trial = await _findTrial(product, response.productDetails);
      if (trial != null) trials[plan] = trial;
    }

    return PremiumProducts(
      monthly: monthly,
      yearly: yearly,
      lifetime: find(kProductIdPremiumLifetime),
      trials: trials,
    );
  }

  /// [product] の無料トライアル。オファーが無い・本人が使えないときは null。
  ///
  /// iOS: 商品と一緒に返る introductory offer から期間を読み、本人が使えるか
  /// （初回特典は購読グループで1回きり）を StoreKit 2 で見る。
  /// Android: Play は有効で本人が使えるオファーしか返さないので、無料の期間を
  /// 持つオファーがあればそれが対象。
  /// 判定に失敗したら「無料」とは出さない（出して課金されるほうが害が大きい）。
  Future<StoreTrial?> _findTrial(
    ProductDetails product,
    List<ProductDetails> all,
  ) async {
    if (product is AppStoreProduct2Details) {
      final days = iosFreeTrialDays(product);
      if (days == null) return null;
      try {
        final eligible = await SK2Product.isIntroductoryOfferEligible(
          product.id,
        );
        return eligible ? StoreTrial(product: product, days: days) : null;
      } catch (e) {
        debugPrint('Intro offer eligibility check failed: $e');
        return null;
      }
    }
    for (final candidate in all) {
      if (candidate.id != product.id ||
          candidate is! GooglePlayProductDetails ||
          candidate.subscriptionIndex == null) {
        continue;
      }
      final offer = candidate.productDetails
          .subscriptionOfferDetails![candidate.subscriptionIndex!];
      for (final phase in offer.pricingPhases) {
        if (phase.priceAmountMicros != 0) continue;
        final days = _isoPeriodDays(phase.billingPeriod);
        if (days == null) continue;
        final cycles =
            phase.billingCycleCount == 0 ? 1 : phase.billingCycleCount;
        return StoreTrial(product: candidate, days: days * cycles);
      }
    }
    return null;
  }

  /// iOS の商品レスポンスに含まれる無料トライアルの日数。
  ///
  /// StoreKit 2 のラッパーは、名前は promotionalOffers だが introductory offer
  /// も同じ配列に格納する。別途 StoreKit 1 へ問い合わせると Sandbox で空に
  /// なることがあるため、商品を取得したAPIと同じレスポンスだけを使う。
  @visibleForTesting
  static int? iosFreeTrialDays(ProductDetails product) {
    if (product is AppStoreProduct2Details) {
      final offers = product.sk2Product.subscription?.promotionalOffers ?? [];
      for (final offer in offers) {
        if (offer.type != SK2SubscriptionOfferType.introductory ||
            offer.paymentMode != SK2SubscriptionOfferPaymentMode.freeTrial) {
          continue;
        }
        final unitDays = switch (offer.period.unit) {
          SK2SubscriptionPeriodUnit.day => 1,
          SK2SubscriptionPeriodUnit.week => 7,
          SK2SubscriptionPeriodUnit.month => 30,
          SK2SubscriptionPeriodUnit.year => 365,
        };
        return unitDays * offer.period.value * offer.periodCount;
      }
      return null;
    }

    if (product is AppStoreProductDetails) {
      final intro = product.skProduct.introductoryPrice;
      // プラグインの綴りは freeTrail（Trial ではない）。
      if (intro == null ||
          intro.paymentMode != SKProductDiscountPaymentMode.freeTrail) {
        return null;
      }
      final period = intro.subscriptionPeriod;
      final unitDays = switch (period.unit) {
        SKSubscriptionPeriodUnit.day => 1,
        SKSubscriptionPeriodUnit.week => 7,
        SKSubscriptionPeriodUnit.month => 30,
        SKSubscriptionPeriodUnit.year => 365,
      };
      return unitDays * period.numberOfUnits * intro.numberOfPeriods;
    }

    return null;
  }

  /// ISO 8601 の期間（P1W / P7D / P1M / P1Y）を日数にする。読めなければ null。
  static int? _isoPeriodDays(String period) {
    final match = RegExp(r'^P(\d+)([DWMY])$').firstMatch(period);
    if (match == null) return null;
    final n = int.parse(match.group(1)!);
    return switch (match.group(2)) {
      'D' => n,
      'W' => n * 7,
      'M' => n * 30,
      _ => n * 365,
    };
  }

  /// 購入を開始（OS ネイティブの決済シートを表示）
  ///
  /// 呼び出し後、OS の決済 UI が表示される。結果は purchaseStream 経由で非同期に届く。
  /// buyNonConsumable を使用するが、サブスクリプションも in_app_purchase では
  /// この API で処理する（consumable は消費型アイテム用）。
  Future<void> buy(ProductDetails product) async {
    final purchaseParam = product is GooglePlayProductDetails
        ? GooglePlayPurchaseParam(
            productDetails: product,
            changeSubscriptionParam: await _playSubscriptionChange(product),
          )
        : PurchaseParam(productDetails: product);
    final started = await _iap.buyNonConsumable(purchaseParam: purchaseParam);
    if (!started) {
      throw StateError('Store did not accept the purchase request');
    }
  }

  /// Android で月額↔年額を切り替えるときの指定。切り替えでなければ null。
  ///
  /// iOS の振る舞い（ペイウォールの案内文）に合わせる。
  /// - 年額へ: すぐ切り替えて年額を請求。月額の残りは年額の期間に上乗せ。
  /// - 月額へ: すぐ切り替えるが、支払い済みの年額の期間が終わるまで請求しない。
  ///   （deferred だと Play が新しい購入を返さず、検証できないまま年額が失効する）
  Future<ChangeSubscriptionParam?> _playSubscriptionChange(
    GooglePlayProductDetails product,
  ) async {
    const subscriptionIds = {kProductIdPremiumMonthly, kProductIdPremiumYearly};
    if (!subscriptionIds.contains(product.id)) return null;

    final addition =
        _iap.getPlatformAddition<InAppPurchaseAndroidPlatformAddition>();
    final response = await addition.queryPastPurchases();
    if (response.error != null) {
      // 今の購読が分からないまま買うと、切り替えではなく2本目の購読になる。
      throw StateError('Failed to query past purchases: ${response.error}');
    }
    for (final purchase in response.pastPurchases) {
      if (purchase.productID == product.id ||
          !subscriptionIds.contains(purchase.productID)) {
        continue;
      }
      return ChangeSubscriptionParam(
        oldPurchaseDetails: purchase,
        replacementMode: product.id == kProductIdPremiumYearly
            ? ReplacementMode.chargeFullPrice
            : ReplacementMode.withoutProration,
      );
    }
    return null;
  }

  /// 購入を復元（機種変更・再インストール時に過去の購入を復元）
  ///
  /// App Store / Google Play に問い合わせ、有効なサブスクリプションがあれば
  /// purchaseStream に PurchaseStatus.restored イベントが届く。
  Future<void> restore() async {
    await _iap.restorePurchases();
  }

  /// restorePurchases が purchaseStream へ流した購入のサーバー検証完了を待つ。
  ///
  /// ストアAPIの Future 完了と purchaseStream の配送には僅かなずれがあるため、
  /// [settleDelay] だけ配送を待ってから、その時点の検証をすべて待機する。
  Future<void> waitForPendingVerifications({
    Duration settleDelay = const Duration(milliseconds: 500),
    Duration timeout = const Duration(seconds: 35),
  }) async {
    await Future<void>.delayed(settleDelay);
    final deadline = DateTime.now().add(timeout);

    while (_pendingVerifications.isNotEmpty) {
      final remaining = deadline.difference(DateTime.now());
      if (remaining <= Duration.zero) {
        throw TimeoutException('Purchase verification did not finish', timeout);
      }
      await Future.wait<void>(_pendingVerifications.toList())
          .timeout(remaining);
      // 完了直後に同じ restore バッチの次イベントが追加される場合に備える。
      await Future<void>.delayed(Duration.zero);
    }
  }

  /// 購入ストリームのハンドラ（全購入イベントがここに届く）
  ///
  /// purchased/restored → サーバー検証へ進む
  /// error/canceled → エラー通知して購入トランザクションを完了
  /// pending → 決済処理中（親の承認待ちなど）のため何もしない
  void _onPurchaseUpdate(List<PurchaseDetails> purchases) {
    for (final purchase in purchases) {
      switch (purchase.status) {
        case PurchaseStatus.purchased:
          _logResult('purchased');
          _startVerification(purchase);
          break;
        case PurchaseStatus.restored:
          _logResult('restored');
          _startVerification(purchase);
          break;
        case PurchaseStatus.error:
          _logResult('error', code: purchase.error?.code);
          onPurchaseError
              ?.call(purchase.error?.message ?? l10n().errPurchaseGeneric);
          unawaited(_completePurchaseIfNeeded(purchase));
          break;
        case PurchaseStatus.canceled:
          _logResult('canceled');
          onPurchaseCanceled?.call();
          unawaited(_completePurchaseIfNeeded(purchase));
          break;
        case PurchaseStatus.pending:
          _logResult('pending');
          onPurchasePending?.call(l10n().purchasePending);
          break;
      }
    }
  }

  void _logResult(String status, {String? code}) {
    unawaited(_analytics?.logPurchaseResult(status: status, code: code) ??
        Future<void>.value());
  }

  void _startVerification(PurchaseDetails purchase) {
    late final Future<void> task;
    task = _verifyAndComplete(purchase).whenComplete(() {
      _pendingVerifications.remove(task);
    });
    _pendingVerifications.add(task);
    unawaited(task);
  }

  /// サーバー側 Cloud Function（verifySubscription）で購入の正当性を検証
  ///
  /// クライアント側だけで購入を承認すると不正購入のリスクがあるため、
  /// 必ずサーバー側でストア API（App Store Server API / Google Play Developer API）に
  /// 問い合わせて検証する。検証成功時にサーバーが Firestore の tier を更新する。
  ///
  /// purchase_token の内容はプラットフォームにより異なる:
  /// - iOS: transactionId（App Store Server API で検証に使用）
  /// - Android: purchaseToken（Google Play Developer API で検証に使用）
  Future<void> _verifyAndComplete(PurchaseDetails purchase) async {
    // サーバーは匿名 uid への付与を拒否する。購入操作は先にサインインさせるので、
    // ここに来るのはサインアウト後にストアが再配信した取引だけ。エラーは出さずに
    // 保留し、取引も完了しない。サインイン後または次回起動時に再配信・復元される。
    if (!FirebaseAuthService.instance.isLinkedAccount) {
      debugPrint('Verification deferred: user not signed in');
      unawaited(
          _analytics?.logPurchaseVerify(ok: false, code: 'unauthenticated') ??
              Future<void>.value());
      return;
    }

    try {
      final verifier = _verifier;
      if (verifier != null) {
        await verifier(purchase);
      } else {
        final functions = _functions ??
            FirebaseFunctions.instanceFor(
              region: FirebaseConfig.functionsRegion,
            );
        final callable = functions.httpsCallable(
          FirebaseConfig.verifySubscriptionFunctionName,
          options: HttpsCallableOptions(
            timeout: const Duration(seconds: 30),
          ),
        );

        await callable.call<dynamic>({
          'platform': StorePlatform.current.id,
          'purchase_token': purchase.verificationData.serverVerificationData,
          'product_id': purchase.productID,
        });
      }

      unawaited(
          _analytics?.logPurchaseVerify(ok: true) ?? Future<void>.value());
      onPurchaseCompleted?.call();
      await _completePurchaseIfNeeded(purchase);
    } catch (e) {
      debugPrint('Verification failed: $e');
      unawaited(_analytics?.logPurchaseVerify(
            ok: false,
            code: e is FirebaseFunctionsException ? e.code : 'unknown',
          ) ??
          Future<void>.value());
      onPurchaseError?.call(l10n().errPurchaseVerificationFailed);
      // サーバー検証に失敗した購入は完了扱いにしない。ストアの再配信または
      // 「購入を復元」から安全に再検証できるようにする。
    }
  }

  /// 購入トランザクションを完了としてマークする
  ///
  /// completePurchase を呼ばないと、ストア側でトランザクションが未完了のまま残り、
  /// 次回アプリ起動時に再度 purchaseStream にイベントが届いてしまう。
  /// entitlement の付与後だけ呼ぶ。検証前に完了すると、一時障害時に
  /// 「課金済みだがプレミアム未付与」の取引を再取得できなくなる。
  Future<void> _completePurchaseIfNeeded(PurchaseDetails purchase) async {
    if (purchase.pendingCompletePurchase) {
      try {
        await _iap.completePurchase(purchase);
      } catch (e) {
        debugPrint('completePurchase error: $e');
      }
    }
  }

  /// リソースの解放
  void dispose() {
    _subscription?.cancel();
  }
}
