/// subscription_provider.dart — サブスクリプション状態管理
///
/// 「まいにちタイ語」アプリの課金状態（Free / Premium）を Riverpod で管理する。
/// アプリ全体で参照され、機能制限（例文生成回数、クイズ回数、広告表示等）の判定に使用される。
///
/// 【状態の信頼元（Source of Truth）】
/// - prod/tester環境: Firestore の users/{uid}.tier フィールド
///   - 購入時: verifySubscription Cloud Function がストア API で検証後に 'premium' に更新
///   - 解約/期限切れ時: handleAppStoreNotification / handlePlayNotification が 'free' に更新
///   - クライアントは端末キャッシュを先に表示し、Firestore listener で最新 tier へ収束
/// - dev環境: Firestore（ストア接続なしでテスト可能）
///
/// 【プラン構成】
/// - premium_monthly: 月額サブスクリプション（iOS / Android）
/// - premium_annual: 年額サブスクリプション（iOS / Android）
/// - premium_lifetime: 買い切り（iOSのみ）。どれも付与される権利は同じ premium。
///
/// 【Free / Premium の機能差分】
/// - 例文生成: Free=2セット/日 / Premium=無制限（0時リセット）
/// - クイズ: Free / Premium とも回数上限なし
/// - 選べる単語: Free=100語まで / Premium=無制限
/// - テーマ: Free=3種 / Premium=15種
/// - 広告: Free=あり / Premium=なし
///
/// 【関連ファイル】
/// - purchase_service.dart: ストア決済処理（購入・復元・検証依頼）
/// - paywall_screen.dart: プレミアムプラン購入 UI
/// - generation_constants.dart: Free/Premium のパラメータ制限値
library;

import '../../core/l10n/l10n_provider.dart';
import '../../l10n/app_localizations.dart';
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/config/firebase_config.dart';
import '../../core/platform/store_platform.dart';
import '../../services/analytics_service.dart';
import '../../services/firebase_auth_service.dart';
import '../../services/purchase_service.dart';
import 'analytics_provider.dart';

// ==================== Subscription State ====================

/// ユーザーの課金ティア（無料 or プレミアム）
enum UserTier { free, premium }

/// サブスクリプション画面の状態
///
/// tier: 現在の課金ティア（アプリ全体の機能制限判定に使用）
/// isLoading: 購入/復元処理中かどうか（ボタンの無効化やローディング表示に使用）
/// isLoadingProducts: ストアからプラン一覧を取得中かどうか
/// product: ストアから取得した月額商品（価格表示に使用、取得前は null）
/// yearlyProduct: 年額商品（ストア未登録の環境では null）
/// lifetimeProduct: 買い切り商品（iOSのみ。未販売環境では null）
/// errorMessage: 直近のエラーメッセージ（購入失敗時に UI に表示）
class SubscriptionState {
  final UserTier tier;
  final bool isLoading;
  final bool isLoadingProducts;
  final ProductDetails? product;
  final ProductDetails? yearlyProduct;
  final ProductDetails? lifetimeProduct;

  /// 無料トライアル（[PremiumProducts.trials]）。
  final Map<PremiumPlan, StoreTrial> trials;
  final String? errorMessage;

  const SubscriptionState({
    this.tier = UserTier.free,
    this.isLoading = false,
    this.isLoadingProducts = false,
    this.product,
    this.yearlyProduct,
    this.lifetimeProduct,
    this.trials = const {},
    this.errorMessage,
  });

  bool get isPremium => tier == UserTier.premium;

  /// プランに対応する商品。ストアから引けていなければ null。
  ProductDetails? productFor(PremiumPlan plan) => switch (plan) {
        PremiumPlan.monthly => product,
        PremiumPlan.yearly => yearlyProduct,
        PremiumPlan.lifetime => lifetimeProduct,
      };

  /// [plan] を無料トライアルで始められるか。
  bool hasTrial(PremiumPlan plan) => trials.containsKey(plan);

  SubscriptionState copyWith({
    UserTier? tier,
    bool? isLoading,
    bool? isLoadingProducts,
    ProductDetails? product,
    ProductDetails? yearlyProduct,
    ProductDetails? lifetimeProduct,
    Map<PremiumPlan, StoreTrial>? trials,
    String? errorMessage,
  }) {
    return SubscriptionState(
      tier: tier ?? this.tier,
      isLoading: isLoading ?? this.isLoading,
      isLoadingProducts: isLoadingProducts ?? this.isLoadingProducts,
      product: product ?? this.product,
      yearlyProduct: yearlyProduct ?? this.yearlyProduct,
      lifetimeProduct: lifetimeProduct ?? this.lifetimeProduct,
      trials: trials ?? this.trials,
      errorMessage: errorMessage,
    );
  }
}

// ==================== Subscription Controller ====================

/// サブスクリプション状態を管理するコントローラ
///
/// PurchaseService（ストア決済）と Firestore（状態保存）を橋渡しする。
/// 購入完了時のコールバックで Firestore から最新 tier を再取得し、UI を更新する。
class SubscriptionController extends StateNotifier<SubscriptionState> {
  /// firestore / purchaseService / restoreDelay はテスト時の差し替え用
  SubscriptionController({
    required AnalyticsService analytics,
    required L10n Function() l10n,
    FirebaseFirestore? firestore,
    PurchaseService? purchaseService,
    FirebaseFunctions? functions,
    this.restoreDelay = const Duration(seconds: 2),
  })  : _analytics = analytics,
        _l10n = l10n,
        _firestore = firestore,
        _purchaseService = purchaseService,
        _functions = functions,
        super(const SubscriptionState(tier: UserTier.free));

  final AnalyticsService _analytics;

  /// 文言は言語設定に追従させたいので、値ではなく都度引く関数を持つ。
  final L10n Function() _l10n;
  final FirebaseFirestore? _firestore;
  final FirebaseFunctions? _functions;
  PurchaseService? _purchaseService;
  Future<void>? _storeReadyFuture;

  /// 直近の商品取得が失敗した理由（paywall_view の store_error に載せる）。
  /// unavailable は OS が課金不可と返した（スクリーンタイムの制限・管理端末など）。
  /// 取得できたら null。
  String? lastStoreError;
  Future<void>? _purchaseStreamFuture;
  Future<void>? _initializeFuture;
  String? _initializeKey;

  static const _tierCachePrefix = 'subscription_tier_';

  /// 復元リクエスト後、サーバー検証完了を待ってから Firestore を再読するまでの待機時間
  final Duration restoreDelay;

  /// 初期化: Firestore から現在のティアを取得
  ///
  /// アプリ起動時に main.dart から1回呼び出される。
  /// Firestoreにサブスク情報がない場合（新規/再登録ユーザー）は
  /// バックグラウンドでストアからの購入復元を試みる。
  Future<void> initialize() {
    final user = FirebaseAuthService.instance.currentUser;
    if (user == null) return Future.value();
    final linked = FirebaseAuthService.instance.isLinkedAccount;
    final key = '${user.uid}:$linked';
    if (_initializeKey == key && _initializeFuture != null) {
      return _initializeFuture!;
    }
    _initializeKey = key;
    return _initializeFuture = _initialize(user.uid, linked: linked);
  }

  Future<void> _initialize(String uid, {required bool linked}) async {
    if (!linked) {
      await Future<void>.delayed(Duration.zero);
      if (!mounted || FirebaseAuthService.instance.currentUser?.uid != uid) {
        return;
      }
      state = state.copyWith(tier: UserTier.free);
      unawaited(_analytics.setUserTier(UserTier.free.name));
      return;
    }

    // ストアの購入ストリームは、購読して初めてイベントが届く（未完了の
    // トランザクションや自動更新ぶんも購読時にまとめて流れてくる）。ペイウォールを
    // 開いたときだけ購読していると、検証に失敗したまま完了していない購入が
    // 「課金済みなのに free」のまま放置される。サインイン済みなら起動時に繋ぐ。
    unawaited(ensurePurchaseStream());

    // Firestoreを待たず、前回確定したtierを先に流す。画面とローカル学習状態は
    // すぐ復元し、取得後にだけ最新状態へ更新する。
    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getString('$_tierCachePrefix$uid');
    final hasCachedTier =
        cached == UserTier.premium.name || cached == UserTier.free.name;
    if (mounted && FirebaseAuthService.instance.currentUser?.uid == uid) {
      if (hasCachedTier) {
        final tier =
            cached == UserTier.premium.name ? UserTier.premium : UserTier.free;
        state = state.copyWith(tier: tier);
      }
    }

    final needsRestore = await _fetchTierFromFirestore(expectedUid: uid);
    // 匿名ユーザーは自動復元しない（premiumが匿名uidへ移ってしまうため）
    if (needsRestore && FirebaseAuthService.instance.isLinkedAccount) {
      unawaited(_silentRestore());
    }
  }

  /// 明示的にサーバー反映を待ちたい操作向けの再取得。
  /// 通常の起動・復帰は Firestore listener が自動的に追従する。
  Future<void> refreshTier() async {
    await _fetchTierFromFirestore();
  }

  bool _applyTierSnapshot(String uid, Map<String, dynamic>? data) {
    if (!mounted || FirebaseAuthService.instance.currentUser?.uid != uid) {
      return false;
    }
    final tier = FirebaseAuthService.instance.isLinkedAccount &&
            data?['tier'] == 'premium'
        ? UserTier.premium
        : UserTier.free;
    state = state.copyWith(tier: tier);
    unawaited(_cacheTier(uid, tier));
    unawaited(_analytics.setUserTier(tier.name));
    final hasSubscription = data?.containsKey('subscription') ?? false;
    return !hasSubscription && tier != UserTier.premium;
  }

  /// アプリ共通の users/{uid} listener から最新状態を受け取る。
  /// Subscription専用listenerは作らず、クォータ等と同じreadを共有する。
  void applyUserDocument(String uid, Map<String, dynamic>? data) {
    _applyTierSnapshot(uid, data);
  }

  Future<void> _cacheTier(String uid, UserTier tier) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('$_tierCachePrefix$uid', tier.name);
  }

  /// バックグラウンドでストアから購入を復元（UIブロックしない）
  Future<void> _silentRestore() async {
    try {
      await ensureStoreReady();
      if (_purchaseService == null) return;
      await _purchaseService!.restore();
      await _purchaseService!
          .waitForPendingVerifications(settleDelay: restoreDelay);
      await _fetchTierFromFirestore();
    } catch (e) {
      debugPrint('Silent restore failed: $e');
    }
  }

  /// 購入を開始
  ///
  /// [plan] の商品を買う。年額・買い切りを売っていない環境（Android・商品
  /// 未登録）では該当の商品が無いので、呼び出し側が選択肢自体を出さない。
  Future<void> purchase({PremiumPlan plan = PremiumPlan.monthly}) async {
    if (!FirebaseAuthService.instance.isLinkedAccount) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _l10n().errSignInRequiredForPremium,
      );
      return;
    }
    try {
      await ensureStoreReady();
      // トライアルを使える人にはトライアル付きで売る（Android はオファーが別商品）。
      final product = state.trials[plan]?.product ?? state.productFor(plan);
      if (_purchaseService == null || product == null) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: _l10n().errProductLoadFailed,
        );
        return;
      }
      state = state.copyWith(isLoading: true, errorMessage: null);
      await _purchaseService!.buy(product);
    } catch (e) {
      debugPrint('Failed to start purchase: $e');
      state = state.copyWith(
          isLoading: false, errorMessage: _l10n().errPurchaseStartFailed);
    }
  }

  /// 購入を復元（機種変更・再インストール後に過去の有効な購入を復元）
  ///
  /// ストアに復元リクエスト → サーバー検証 → Firestore 更新の一連の流れが完了するまで
  /// 2秒の待機を入れてから Firestore を再読み込みしている。
  /// （復元イベントは purchaseStream 経由で非同期に届くため、即座に Firestore を
  ///   読んでも反映されていない可能性がある）
  Future<void> restore() async {
    if (!FirebaseAuthService.instance.isLinkedAccount) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _l10n().errSignInRequiredForPremium,
      );
      return;
    }
    try {
      await ensureStoreReady();
      if (_purchaseService == null) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: _l10n().errStoreUnavailable(StorePlatform.current.id),
        );
        return;
      }
      state = state.copyWith(isLoading: true, errorMessage: null);
      await _purchaseService!.restore();
      // purchaseStream から開始されたサーバー検証が完了してから最新状態を読む。
      await _purchaseService!
          .waitForPendingVerifications(settleDelay: restoreDelay);
      await _fetchTierFromFirestore();
      state = state.copyWith(
        isLoading: false,
        errorMessage: state.isPremium ? null : _l10n().errNothingToRestore,
      );
    } catch (e) {
      debugPrint('Failed to restore purchase: $e');
      state = state.copyWith(
          isLoading: false, errorMessage: _l10n().errRestoreFailed);
    }
  }

  /// 月額から買い切りへ無償で移行する。
  ///
  /// サーバーが subscription に買い切りの印を立てるだけで、購入は発生しない。
  /// 月額の自動更新はアプリからは止められないので、停止はユーザー本人が行う
  /// （案内ダイアログで伝えている）。
  Future<void> migrateToLifetime() async {
    final functions = _functions ??
        FirebaseFunctions.instanceFor(region: FirebaseConfig.functionsRegion);
    final callable = functions.httpsCallable(
      FirebaseConfig.migrateToLifetimeFunctionName,
      options: HttpsCallableOptions(timeout: const Duration(seconds: 30)),
    );
    await callable.call<dynamic>();
    // 権利そのものは変わらない（premium のまま）が、doc を読み直して
    // 画面の状態をサーバーに合わせる。
    await refreshTier();
  }

  /// Firestore の users/{uid}.tier フィールドからサブスクリプション状態を取得
  ///
  /// サブスク情報がないユーザー（新規/再登録）の場合 true を返す。
  Future<bool> _fetchTierFromFirestore({String? expectedUid}) async {
    final uid = expectedUid ?? FirebaseAuthService.instance.currentUser?.uid;
    if (uid == null) return false;

    // プレミアムはサインイン（正規アカウント）時のみ有効。
    // 匿名ユーザーはFirestoreの値に関わらずfree扱いとする。
    // 本メソッドはbuild中から呼ばれるため、同期的なstate更新を避ける
    if (!FirebaseAuthService.instance.isLinkedAccount) {
      await Future<void>.delayed(Duration.zero);
      if (!mounted) return false;
      state = state.copyWith(tier: UserTier.free);
      unawaited(_analytics.setUserTier(UserTier.free.name));
      return false;
    }

    try {
      final ref = (_firestore ?? FirebaseFirestore.instance)
          .collection('users')
          .doc(uid);
      final doc = await ref.get();
      if (!mounted || FirebaseAuthService.instance.currentUser?.uid != uid) {
        return false;
      }
      return _applyTierSnapshot(uid, doc.data());
    } catch (_) {
      return false;
    }
  }

  /// 購入ストリームだけを購読する（商品情報は取りに行かない）。
  ///
  /// 起動時に呼ぶ。未完了の購入をサーバー検証へ載せ直すのが目的なので、
  /// 失敗しても画面にエラーは出さず、次の機会に繋ぎ直す。
  Future<void> ensurePurchaseStream() {
    final existing = _purchaseStreamFuture;
    if (existing != null) return existing;
    return _purchaseStreamFuture = _startPurchaseStream();
  }

  Future<void> _startPurchaseStream() async {
    try {
      final available = await _ensurePurchaseService().initialize();
      if (!available) _purchaseStreamFuture = null;
    } catch (e) {
      debugPrint('Failed to observe purchase stream: $e');
      _purchaseStreamFuture = null;
    }
  }

  /// PurchaseService を用意し、購入結果のコールバックを繋ぐ。
  PurchaseService _ensurePurchaseService() {
    final service = _purchaseService ??= PurchaseService(
      l10n: _l10n,
      functions: FirebaseFunctions.instanceFor(
        region: FirebaseConfig.functionsRegion,
      ),
      analytics: _analytics,
    );
    service.onPurchaseCompleted = _onPurchaseCompleted;
    service.onPurchaseError = _onPurchaseError;
    service.onPurchaseCanceled = _onPurchaseCanceled;
    service.onPurchasePending = _onPurchasePending;
    return service;
  }

  Future<void> ensureStoreReady() {
    final existing = _storeReadyFuture;
    if (existing != null) return existing;

    late final Future<void> future;
    future = _initializeStore().whenComplete(() {
      // isAvailable=false や商品取得失敗は例外にならないため、失敗状態を
      // キャッシュするとアプリ再起動まで購入不能になる。次回表示時に再試行する。
      if (mounted &&
          state.product == null &&
          identical(_storeReadyFuture, future)) {
        _storeReadyFuture = null;
      }
    });
    _storeReadyFuture = future;
    return future;
  }

  Future<void> _loadProduct() async {
    try {
      final products = await _purchaseService?.fetchProducts();
      if (!mounted) return;
      if (products != null) {
        lastStoreError = null;
        state = state.copyWith(
          product: products.monthly,
          yearlyProduct: products.yearly,
          lifetimeProduct: products.lifetime,
          trials: products.trials,
          errorMessage: null,
        );
      } else {
        lastStoreError = 'no_service';
        state = state.copyWith(errorMessage: _l10n().errProductLoadFailed);
      }
    } on PurchaseProductLoadException catch (e) {
      debugPrint('Failed to load product: $e');
      lastStoreError = e.reason;
      if (!mounted) return;
      state = state.copyWith(errorMessage: e.message);
    } catch (e) {
      debugPrint('Failed to load product: $e');
      lastStoreError = 'exception';
      if (!mounted) return;
      state = state.copyWith(errorMessage: _l10n().errProductLoadFailed);
    }
  }

  void _onPurchaseCompleted() {
    if (!mounted) return;
    state = state.copyWith(isLoading: false);
  }

  void _onPurchaseCanceled() {
    if (!mounted) return;
    state = state.copyWith(isLoading: false, errorMessage: null);
  }

  void _onPurchaseError(String message) {
    if (!mounted) return;
    state = state.copyWith(isLoading: false, errorMessage: message);
  }

  void _onPurchasePending(String message) {
    if (!mounted) return;
    state = state.copyWith(isLoading: false, errorMessage: message);
  }

  Future<void> _initializeStore() async {
    // copyWith は errorMessage を引き継がないので、前回の失敗文言は再取得中に消える。
    state = state.copyWith(isLoadingProducts: true);
    try {
      final service = _ensurePurchaseService();

      final available = await service.initialize();
      if (!mounted) return;
      if (!available) {
        lastStoreError = 'unavailable';
        state = state.copyWith(
          isLoading: false,
          errorMessage: _l10n().errStoreUnavailable(StorePlatform.current.id),
        );
        return;
      }
      await _loadProduct();
    } catch (_) {
      _storeReadyFuture = null;
      rethrow;
    } finally {
      if (mounted) {
        state = state.copyWith(
          isLoadingProducts: false,
          errorMessage: state.errorMessage,
        );
      }
    }
  }

  @override
  void dispose() {
    _purchaseService?.dispose();
    super.dispose();
  }
}

// ==================== Providers ====================
// Riverpod プロバイダ定義。アプリ内の各画面・プロバイダから参照される。

/// PurchaseService のシングルトンプロバイダ
final purchaseServiceProvider = Provider<PurchaseService>((ref) {
  final service = PurchaseService(
    l10n: () => ref.read(l10nProvider),
    functions:
        FirebaseFunctions.instanceFor(region: FirebaseConfig.functionsRegion),
    analytics: ref.read(analyticsServiceProvider),
  );
  ref.onDispose(() => service.dispose());
  return service;
});

final subscriptionControllerProvider =
    StateNotifierProvider<SubscriptionController, SubscriptionState>((ref) {
  return SubscriptionController(
    analytics: ref.watch(analyticsServiceProvider),
    l10n: () => ref.read(l10nProvider),
  );
});

/// プレミアムかどうかを簡単に参照するプロバイダ
///
/// 使用例: ref.watch(isPremiumProvider) で bool を取得し、
/// 機能制限の分岐や広告表示の制御に使用する。
final isPremiumProvider = Provider<bool>((ref) {
  return ref.watch(subscriptionControllerProvider).isPremium;
});
