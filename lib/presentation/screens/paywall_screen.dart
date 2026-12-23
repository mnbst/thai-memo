/// paywall_screen.dart — プレミアムプラン購入画面（ペイウォール）
///
/// Free ユーザーに対してプレミアムプランの特典を提示し、購入・復元を促す画面。
/// 全画面のページとして表示し、購入ボタン以外は1本のスクロールに載せる
/// （ボトムシート＋固定購入バーだと、小さい iPhone で特典が見切れた）:
///
/// 1. 表題カードと特典
/// 2. プラン選択（月額／買い切り。価格はストアから取得した実際の値）
/// 3. 開示文と「購入を復元」・規約・プライバシーポリシー
/// 4. 下端に固定した購入ボタン → OS ネイティブの決済シートを起動
///
/// 【表示トリガー】
/// - 設定画面のアップグレードバナータップ
/// - ホーム画面で例文生成のクォータ超過時
/// - クイズ画面でクイズ生成のレート制限時
///
/// 【関連ファイル】
/// - subscription_provider.dart: 購入状態管理（SubscriptionController）
/// - purchase_service.dart: ストア決済処理
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/config/app_config.dart';
import '../../core/platform/store_platform.dart';
import '../../core/theme/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../services/firebase_auth_service.dart';
import '../../services/purchase_service.dart';
import '../providers/analytics_provider.dart';
import '../providers/remaining_quota_provider.dart';
import '../providers/subscription_provider.dart';
import '../widgets/plan_compare_table.dart';
import '../widgets/sign_in_sheet.dart';

/// free の1日あたりのセット数。サーバ側の quota.FreeDailySentences と一致させること。
/// 1セットの本数は人によって2〜5本なので、本数ではなくセット数で数える。
/// premium は無制限なので、対応する定数は持たない（文言側で「無制限」と書く）。
const freeDailySets = 2;

/// 1.4.12以前のユーザーに互換付与する旧体験の期間（日）。
/// 新規ユーザーの無料期間はストアから取得し、この値は使わない。
/// サーバ側の quota.PremiumTrialDays と一致させること。
const legacyPremiumTrialDays = 2;

/// プレミアムプランの説明を表示する全画面ページ
class PaywallScreen extends ConsumerStatefulWidget {
  static const routeName = 'paywall';

  const PaywallScreen({super.key, required this.source, this.lead});

  final String source;

  /// 見出しの上に出す一言（初回のまとめクイズの結果など）。null なら出さない。
  final String? lead;

  /// ペイウォールを全画面で開く
  static Future<void> show(
    BuildContext context, {
    String source = 'unknown',
    String? lead,
  }) async {
    final container = ProviderScope.containerOf(context, listen: false);
    final analytics = container.read(analyticsServiceProvider);
    // 商品取得の決着を待ってから paywall_view を送る。取得できていなければ
    // 購入ボタンは押せないので、tap_paywall との差が「開いたが買えない」数になる。
    unawaited(
      container
          .read(subscriptionControllerProvider.notifier)
          .ensureStoreReady()
          .catchError((Object error, StackTrace stackTrace) {
            debugPrint('Failed to warm up store: $error');
          })
          .whenComplete(() {
            final loaded =
                container.read(subscriptionControllerProvider).product != null;
            unawaited(
              analytics.logPaywallView(
                source: source,
                productLoaded: loaded,
                // 読めなかったときの理由。初期化そのものが例外で落ちたときは
                // 理由が残らないので init_failed にする。
                storeError: loaded
                    ? null
                    : container
                              .read(subscriptionControllerProvider.notifier)
                              .lastStoreError ??
                          'init_failed',
              ),
            );
          }),
    );
    // 呼び出し元の source を失わないよう、表示前にイベントを確定させる。
    unawaited(analytics.logTapPaywall(source: source));
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (context) => PaywallScreen(source: source, lead: lead),
      ),
    );
  }

  @override
  ConsumerState<PaywallScreen> createState() => _PaywallScreenState();
}

/// 画面の状態から決まる「いま何を売るか」。
class _Offer {
  const _Offer({
    required this.forSale,
    required this.changing,
    required this.currentPlan,
    required this.changeTargets,
    required this.hasChoice,
    required this.plan,
    required this.productLoaded,
    required this.selectedTrial,
    required this.headlineTrial,
  });

  /// 購入ボタンを出すか。加入済みで変更先も無い人には売らない。
  final bool forSale;

  /// 加入中の人のプラン変更か（月額⇄年額、サブスク→買い切り）。
  final bool changing;

  /// 加入中の自動更新プラン（iOS の月額・年額）。分からなければ null。
  final PremiumPlan? currentPlan;

  /// 加入中の人が変更できるプラン。
  final List<PremiumPlan> changeTargets;
  final bool hasChoice;

  /// 購入ボタンで買うプラン。
  final PremiumPlan plan;

  /// 選んでいるプランの商品がストアから引けているか。
  final bool productLoaded;

  /// 選んでいるプランの無料トライアル。始められなければ null。
  final StoreTrial? selectedTrial;

  /// 見出しに出す無料トライアル。どのプランでも使えなければ null
  /// （「初回限定」も出さない）。
  final StoreTrial? headlineTrial;

  bool get trial => selectedTrial != null;
  bool get anyTrial => headlineTrial != null;

  bool get lifetimeChosen => plan == PremiumPlan.lifetime;
}

class _PaywallScreenState extends ConsumerState<PaywallScreen> {
  /// 既定は年額。無料トライアルならどちらも最初は0円なので、割安な方を先に見せる。
  /// 年額が引けない環境では [_resolveOffer] が月額へ倒す。
  PremiumPlan _plan = PremiumPlan.yearly;

  String get source => widget.source;

  @override
  Widget build(BuildContext context) {
    final offer = _resolveOffer(ref);
    final bottomSafeArea = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildTopBar(context),
            // 購入ボタン以外は全部ここに載せる。下に固定する物を増やすと、
            // 小さい iPhone で特典の見える範囲が削られて見切れる。
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  AppConfig.screenPadding,
                  4,
                  AppConfig.screenPadding,
                  20 + (offer.forSale ? 0 : bottomSafeArea),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildHero(context, offer),
                    const SizedBox(height: 12),
                    // ガイドと同じ比較表。
                    const PlanCompareTable(),
                    const SizedBox(height: 12),
                    _buildPlanSection(context, ref, offer),
                  ],
                ),
              ),
            ),
            if (offer.forSale) _buildPurchaseButtonBar(context, ref, offer),
          ],
        ),
      ),
    );
  }

  /// 閉じるボタンと、まとめクイズの結果の一言。中身と一緒にスクロールさせない。
  /// 一言を閉じるボタンの行に置き、そのぶん下のプランを上へ詰める。
  Widget _buildTopBar(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          // 一言を画面の中央に置くため、閉じるボタンと同じ幅を左に空ける。
          const SizedBox(width: 48),
          Expanded(
            child: widget.lead == null
                ? const SizedBox.shrink()
                : Text(
                    widget.lead!,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close),
            color: theme.colorScheme.onSurfaceVariant,
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
          ),
        ],
      ),
    );
  }

  /// いま何を売るか。プラン欄と購入ボタンが同じ判定を使う。
  _Offer _resolveOffer(WidgetRef ref) {
    final subState = ref.watch(subscriptionControllerProvider);
    final userData = ref.watch(userDocProvider).valueOrNull;
    final subscription = userData?['subscription'];
    // 月額・年額のどちらでも、ストアの自動更新サブスクを持っている。
    final hasStoreSubscription =
        subscription is Map &&
        (subscription['platform'] == 'ios' ||
            subscription['platform'] == 'android') &&
        subscription['lifetime'] != true;
    // 無償移行の対象者に買い切りを購入させない。名簿外のサブスク加入者だけ、
    // 有効期限を待たず買い切りへ変更できる。
    final canChangeMonthlyToLifetime =
        subState.isPremium &&
        hasStoreSubscription &&
        !ref.watch(lifetimeMigrationEligibleProvider) &&
        subState.lifetimeProduct != null;

    // 加入中の自動更新プラン。もう一方を買うと切り替えになる（iOS は同じ購読
    // グループ、Android は PurchaseService が今の購読を引き継ぐ）。別のストアで
    // 買った購読は、この端末のストアからは切り替えられないので出さない。
    final currentPlan =
        subState.isPremium &&
            hasStoreSubscription &&
            subscription['platform'] == StorePlatform.current.id
        ? switch (subscription['product_id']) {
            kProductIdPremiumMonthly => PremiumPlan.monthly,
            kProductIdPremiumYearly => PremiumPlan.yearly,
            _ => null,
          }
        : null;
    final changeTargets = [
      if (currentPlan != null)
        for (final plan in [PremiumPlan.monthly, PremiumPlan.yearly])
          if (plan != currentPlan && subState.productFor(plan) != null) plan,
      if (canChangeMonthlyToLifetime) PremiumPlan.lifetime,
    ];
    final changing = subState.isPremium && changeTargets.isNotEmpty;

    // 年額も買い切りも引けない環境では選択肢が1つしか無い。ラジオも
    // 「このプランで」も出さず、これまでの1本道にする。
    final available = PremiumPlan.values
        .where((plan) => subState.productFor(plan) != null)
        .length;
    final hasChoice = changing ? changeTargets.length > 1 : available > 1;
    final plan = changing
        ? (changeTargets.contains(_plan) ? _plan : changeTargets.first)
        : hasChoice && subState.productFor(_plan) != null
        ? _plan
        : PremiumPlan.monthly;

    // 加入中の人（プラン変更）にトライアルは無い。
    final trialForSale = !subState.isPremium;

    return _Offer(
      forSale: !subState.isPremium || changing,
      changing: changing,
      currentPlan: currentPlan,
      changeTargets: changeTargets,
      hasChoice: hasChoice,
      plan: plan,
      productLoaded: subState.productFor(plan) != null,
      selectedTrial: trialForSale ? subState.trials[plan] : null,
      // 無料体験の見出しは、購入ボタンが実際に開始するプランにだけ連動させる。
      // 別プランの特典へフォールバックすると、買い切りや対象外プランを選んだ
      // 状態でも「無料体験」と表示され、実際の即時請求と食い違ってしまう。
      headlineTrial: trialForSale ? subState.trials[plan] : null,
    );
  }

  /// 表題。アプリの主役の面と同じ深藍で、ここが特別な画面だと示す。
  Widget _buildHero(BuildContext context, _Offer offer) {
    final l10n = L10n.of(context);
    return Theme(
      data: Theme.of(context).copyWith(colorScheme: AppColors.onIndigo),
      child: Builder(
        builder: (context) {
          final theme = Theme.of(context);
          final cs = theme.colorScheme;
          return Card(
            color: AppColors.indigo,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppConfig.heroBorderRadius),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              // バッジと見出しは1行に並べ、入らない言語・文字サイズでは折り返す。
              child: Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 6,
                children: [
                  if (offer.anyTrial) _buildTrialBadge(context),
                  // トライアルを出すときは見出しを1本にする。「プレミアムプラン」と
                  // 「無料でおためし」を並べると、どちらが主役か分からなくなる。
                  Text(
                    offer.anyTrial
                        ? l10n.paywallTrialHeadline(offer.headlineTrial!.days)
                        : l10n.paywallTitle,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// 「初回限定」。深藍の上で目に入るよう、金の地に濃い文字で置く。
  Widget _buildTrialBadge(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.gold,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        L10n.of(context).paywallTrialBadge,
        style: Theme.of(context).textTheme.labelMedium
            ?.copyWith(fontWeight: FontWeight.w700, color: AppColors.indigo),
      ),
    );
  }

  /// 購入を開始する。匿名ユーザーの場合は、復元のため先にサインインを必須とする。
  Future<void> _startPurchase(
    BuildContext context,
    WidgetRef ref, {
    required PremiumPlan plan,
  }) async {
    if (FirebaseAuthService.instance.currentUser?.isAnonymous ?? true) {
      final signedIn = await showSignInSheet(
        context,
        title: L10n.of(context).paywallSignInRequired,
        message: L10n.of(context).paywallSignInForPurchase,
      );
      if (!signedIn || !context.mounted) return;
    }
    unawaited(
      ref
          .read(analyticsServiceProvider)
          .logSubscribe(
            source: plan == PremiumPlan.monthly
                ? source
                : '${source}_${plan.name}',
          ),
    );
    await ref
        .read(subscriptionControllerProvider.notifier)
        .purchase(plan: plan);
  }

  /// 購入を復元する。匿名ユーザーの場合は先にサインインを必須とする。
  Future<void> _startRestore(BuildContext context, WidgetRef ref) async {
    if (FirebaseAuthService.instance.currentUser?.isAnonymous ?? true) {
      final signedIn = await showSignInSheet(
        context,
        title: L10n.of(context).paywallSignInRequired,
        message: L10n.of(context).paywallSignInForRestore,
      );
      if (!signedIn || !context.mounted) return;
    }
    await ref.read(subscriptionControllerProvider.notifier).restore();
  }

  /// プラン選択・開示文・復元と規約へのリンク。スクロールの中に置く。
  ///
  /// 既にプレミアムの場合は「加入中」メッセージのみ表示。
  Widget _buildPlanSection(BuildContext context, WidgetRef ref, _Offer offer) {
    final subState = ref.watch(subscriptionControllerProvider);

    if (!offer.forSale) {
      // 加入済みの人には売らない。いま有効だと分かれば足りる。
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildActiveBadge(context),
          if (_lifetimeWithRenewingSubscription(ref)) ...[
            const SizedBox(height: 12),
            _buildCancelSubscriptionNotice(context),
          ] else
            _buildManageSubscriptionLink(context, ref),
        ],
      );
    }
    return _buildChoosablePlanSection(context, ref, offer, subState);
  }

  /// 「プレミアムプランに加入中です」。
  Widget _buildActiveBadge(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.gold.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppConfig.buttonBorderRadius),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.42)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.workspace_premium_outlined,
            size: 20,
            color: AppColors.goldInk,
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              L10n.of(context).paywallActive,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: const Color(0xFF7A5E22),
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  /// 買い切りを持っているのに、サブスクの自動更新が続いているか。
  ///
  /// 買い切りはサブスクとは別の商品なので、買ってもサブスクは自動で
  /// 解約されない。放っておくと両方に課金され続ける。
  bool _lifetimeWithRenewingSubscription(WidgetRef ref) {
    final subscription = ref
        .watch(userDocProvider)
        .valueOrNull?['subscription'];
    return subscription is Map &&
        subscription['lifetime'] == true &&
        StorePlatform.fromId(subscription['platform']) != null &&
        subscription['auto_renewing'] == true &&
        subscription['status'] == 'active';
  }

  /// サブスクの解約を促す。購読したストアの管理画面を直接開く。
  Widget _buildCancelSubscriptionNotice(BuildContext context) {
    final l10n = L10n.of(context);
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.errorContainer.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(AppConfig.buttonBorderRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.paywallCancelSubscriptionNote,
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: () => launchUrl(
              Uri.parse(_subscriptionStore(ref).subscriptionsUrl),
              mode: LaunchMode.externalApplication,
            ),
            child: Text(l10n.paywallManageSubscriptions),
          ),
        ],
      ),
    );
  }

  /// 購読したストアの管理・解約ページを開くリンク。購読が無ければ出さない。
  Widget _buildManageSubscriptionLink(BuildContext context, WidgetRef ref) {
    final store = ref.watch(managedSubscriptionStoreProvider);
    if (store == null) return const SizedBox.shrink();
    return Center(
      child: TextButton(
        onPressed: () => launchUrl(
          Uri.parse(store.subscriptionsUrl),
          mode: LaunchMode.externalApplication,
        ),
        child: Text(L10n.of(context).settingsManageSubscription),
      ),
    );
  }

  /// サブスクを買ったストア。別の OS の端末で開いても、買った側の画面へ案内する。
  StorePlatform _subscriptionStore(WidgetRef ref) {
    final subscription = ref.read(userDocProvider).valueOrNull?['subscription'];
    final id = subscription is Map ? subscription['platform'] : null;
    return StorePlatform.fromId(id) ?? StorePlatform.current;
  }

  /// 売るプランを選ぶ欄（新規購入とプラン変更）。
  Widget _buildChoosablePlanSection(
    BuildContext context,
    WidgetRef ref,
    _Offer offer,
    SubscriptionState subState,
  ) {
    final colorScheme = Theme.of(context).colorScheme;

    Widget legalLink({
      required String label,
      required VoidCallback? onPressed,
    }) {
      return TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          minimumSize: Size.zero,
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(decoration: TextDecoration.underline),
        ),
      );
    }

    Widget separator() {
      return Text(
        '|',
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: colorScheme.onSurface.withValues(alpha: 0.4)),
      );
    }

    final noteStyle = Theme.of(context).textTheme.bodySmall?.copyWith(
      color: colorScheme.onSurface.withValues(alpha: 0.6),
      height: 1.25,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // プラン選択。月額・年額・買い切りを同じ形で横に並べ、価格を見比べられる
        // ようにする。ボタンを2つ並べると、どちらが何円で
        // 何が違うのかが読み取れなかった。
        // 商品が引けていない間は月額カードも出さない。価格が空のカードを
        // 残すと「買えない購入項目が並んでいる」状態になり、App Review で
        // Guideline 2.1(b) を取られる。買い切り側と同じ null ガードにする。
        // プラン一覧の取得中は、カードの代わりにローディングを出す。
        if (subState.isLoadingProducts && subState.product == null)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(child: CircularProgressIndicator()),
          ),
        _buildPlanRow([
          if (_showsCard(offer, PremiumPlan.monthly) && subState.product != null)
            _buildPlanCard(
              context,
              offer: offer,
              plan: PremiumPlan.monthly,
              title: L10n.of(context).paywallPlanMonthlyTitle,
              price: L10n.of(context)
                  .paywallPlanMonthlyPrice(subState.product!.price),
            ),
          if (_showsCard(offer, PremiumPlan.yearly) &&
              subState.yearlyProduct != null)
            _buildPlanCard(
              context,
              offer: offer,
              plan: PremiumPlan.yearly,
              title: L10n.of(context).paywallPlanYearlyTitle,
              price: L10n.of(context)
                  .paywallPlanYearlyPrice(subState.yearlyProduct!.price),
              badge: _yearlySavingPercent(subState) == null
                  ? null
                  : L10n.of(context)
                        .paywallPlanYearlySave(_yearlySavingPercent(subState)!),
            ),
          if (_showsCard(offer, PremiumPlan.lifetime) &&
              subState.lifetimeProduct != null)
            _buildPlanCard(
              context,
              offer: offer,
              plan: PremiumPlan.lifetime,
              title: L10n.of(context).paywallPlanLifetimeTitle,
              price: subState.lifetimeProduct!.price,
            ),
        ]),
        // 買い切りへ変えても、今のサブスクは自動では止まらない。解約先は
        // この端末のストアではなく、購読したストア。
        if (offer.changing && offer.lifetimeChosen) ...[
          const SizedBox(height: 6),
          Text(
            L10n.of(context)
                .paywallMonthlyToLifetimeNote(_subscriptionStore(ref).id),
            style: noteStyle,
          ),
        ],
        // 月額⇄年額はいつ切り替わるかが逆向きで違うので、選んだ向きの分だけ書く。
        if (offer.changing && !offer.lifetimeChosen) ...[
          const SizedBox(height: 6),
          Text(
            offer.plan == PremiumPlan.yearly
                ? L10n.of(context)
                      .paywallChangeToYearlyNote(StorePlatform.current.id)
                : L10n.of(context)
                      .paywallChangeToMonthlyNote(StorePlatform.current.id),
            style: noteStyle,
          ),
        ],
        // 例文の作成はサーバーで1日の上限を設けている（quota.PremiumDailyLLMSentences）。
        // ふつうの使い方では当たらないので数字は出さず、注記だけ置く。
        const SizedBox(height: 6),
        Text(L10n.of(context).paywallFairUseNote, style: noteStyle),
        // 自動更新サブスクリプションの開示文（App Store 3.1.2 / Play の定期購入ポリシー）
        if (!offer.lifetimeChosen) ...[
          const SizedBox(height: 6),
          Text(
            L10n.of(context).paywallLegal(StorePlatform.current.id),
            style: noteStyle,
          ),
        ],
        if (offer.changing) _buildManageSubscriptionLink(context, ref),
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 2,
          children: [
            legalLink(
              label: L10n.of(context).paywallRestore,
              onPressed: subState.isLoading
                  ? null
                  : () => _startRestore(context, ref),
            ),
            separator(),
            legalLink(
              label: L10n.of(context).settingsTerms,
              onPressed: () =>
                  launchUrl(Uri.parse(AppConfig.termsOfServiceUrl)),
            ),
            separator(),
            legalLink(
              label: L10n.of(context).settingsPrivacyPolicy,
              onPressed: () => launchUrl(Uri.parse(AppConfig.privacyPolicyUrl)),
            ),
          ],
        ),
      ],
    );
  }

  /// 下端に固定する購入ボタン。選んでいるプランをそのまま買う。
  ///
  /// エラーは押した場所の近くに出す。product が null（ストアから商品情報を
  /// 取得できていない）の場合、購入ボタンは無効化される。
  Widget _buildPurchaseButtonBar(
    BuildContext context,
    WidgetRef ref,
    _Offer offer,
  ) {
    final subState = ref.watch(subscriptionControllerProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final bottomSafeArea = MediaQuery.paddingOf(context).bottom;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        AppConfig.screenPadding,
        12,
        AppConfig.screenPadding,
        12 + bottomSafeArea,
      ),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border(top: BorderSide(color: colorScheme.outlineVariant)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (subState.errorMessage != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                subState.errorMessage!,
                style: TextStyle(color: colorScheme.error),
                textAlign: TextAlign.center,
              ),
            ),
          FilledButton(
            onPressed: subState.isLoading || !offer.productLoaded
                ? null
                : () => _startPurchase(context, ref, plan: offer.plan),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 15),
              minimumSize: const Size(double.infinity, 0),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(
                  AppConfig.buttonBorderRadius,
                ),
              ),
            ),
            child: subState.isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(
                    // 購入を開始するボタンなので、何が起きるか一読で分かる言い方にする
                    // （情緒的なコピーは上部のタイトル・比較表で担う）。
                    offer.changing
                        ? switch (offer.plan) {
                            PremiumPlan.lifetime => L10n.of(
                              context,
                            ).paywallChangeToLifetimeCta,
                            PremiumPlan.yearly => L10n.of(
                              context,
                            ).paywallChangeToYearlyCta,
                            PremiumPlan.monthly => L10n.of(
                              context,
                            ).paywallChangeToMonthlyCta,
                          }
                        : offer.trial
                        ? L10n.of(context)
                              .paywallTrialCta(offer.selectedTrial!.days)
                        : offer.hasChoice
                        ? L10n.of(context).paywallPurchaseCta
                        : L10n.of(context).paywallSubscribe,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colorScheme.onPrimary,
                    ),
                  ),
          ),
          // 無料期間のあと何円かかるかをボタンのすぐ下に書く
          // （App Review Guideline 3.1.2: トライアル後の請求額を明示する）。
          // 解約できること・買い切りに更新が無いことも、選んだプランの分だけここで言う。
          if (offer.productLoaded &&
              (offer.lifetimeChosen || !offer.changing))
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                [
                  if (offer.trial) _trialTerms(context, subState, offer),
                  offer.lifetimeChosen
                      ? L10n.of(context).paywallPlanLifetimeNote
                      : L10n.of(context).paywallCancelAnytime,
                ].join('\n'),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurface.withValues(alpha: 0.7),
                ),
                textAlign: TextAlign.center,
              ),
            ),
        ],
      ),
    );
  }

  /// 年額を月額12か月ぶんと比べた割引率（%）。比べられない・差が小さいときは null。
  int? _yearlySavingPercent(SubscriptionState subState) {
    final monthly = subState.product;
    final yearly = subState.yearlyProduct;
    if (monthly == null || yearly == null) return null;
    if (monthly.currencyCode != yearly.currencyCode) return null;
    final fullPrice = monthly.rawPrice * 12;
    if (fullPrice <= 0) return null;
    // 切り捨てにする。四捨五入で実際より大きく言わない。
    final percent = ((1 - yearly.rawPrice / fullPrice) * 100).floor();
    return percent >= 5 ? percent : null;
  }

  String _trialTerms(
    BuildContext context,
    SubscriptionState subState,
    _Offer offer,
  ) {
    final l10n = L10n.of(context);
    final price = subState.productFor(offer.plan)!.price;
    final days = offer.selectedTrial!.days;
    return offer.plan == PremiumPlan.yearly
        ? l10n.paywallTrialTermsYearly(days, price)
        : l10n.paywallTrialTermsMonthly(days, price);
  }

  /// プラン変更のときは、今のプランと変更先だけを並べる。
  bool _showsCard(_Offer offer, PremiumPlan plan) =>
      !offer.changing ||
      plan == offer.currentPlan ||
      offer.changeTargets.contains(plan);

  /// プランのカードを、同じ高さで横に並べる。
  Widget _buildPlanRow(List<Widget> cards) {
    if (cards.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, card) in cards.indexed) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(child: card),
            ],
          ],
        ),
      ),
    );
  }

  /// プラン1つぶん。ラベル・名前・価格・選択の印を縦に置く。
  ///
  /// 選んでいるカードだけ白地に紺の太枠で浮かせる。紺は購入ボタンと同じ色で、
  /// 「囲んだものを、このボタンで買う」と読めるようにする。
  Widget _buildPlanCard(
    BuildContext context, {
    required _Offer offer,
    required PremiumPlan plan,
    required String title,
    required String price,
    String? badge,
  }) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    // 今のプランは選べない。並べるのは「どこから変えるのか」を見せるため。
    final current = offer.changing && plan == offer.currentPlan;
    final selectable = offer.hasChoice && !current;
    final selected = !current && plan == offer.plan;
    if (current) badge = L10n.of(context).paywallPlanCurrent;

    // 3列は幅が狭いので、大きい文字サイズや長い価格は1行のまま縮める。
    // 縮んだカードだけ行がずれないよう、行の高さは文字サイズから決めて揃える。
    final textScaler = MediaQuery.textScalerOf(context);
    Widget line(String text, TextStyle? style, double height) => SizedBox(
          height: textScaler.scale(height),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              text,
              style: style?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        );

    return Semantics(
      button: selectable,
      selected: selected,
      child: InkWell(
        onTap: selectable ? () => setState(() => _plan = plan) : null,
        borderRadius: BorderRadius.circular(AppConfig.buttonBorderRadius),
        child: Container(
          padding: const EdgeInsets.fromLTRB(6, 10, 6, 14),
          decoration: BoxDecoration(
            color: selected ? cs.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(AppConfig.buttonBorderRadius),
            border: Border.all(
              color: selected ? AppColors.indigo : cs.outlineVariant,
              width: selected ? 2.5 : 1,
            ),
          ),
          child: Column(
            children: [
              // ラベルが無いカードも同じ高さを空け、名前と価格の行を揃える。
              SizedBox(
                height: 26,
                child: badge == null
                    ? null
                    : FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          // 「ご利用中」はおすすめに見えないよう、金にしない。
                          decoration: BoxDecoration(
                            color: current
                                ? cs.surfaceContainerHighest
                                : AppColors.gold,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            badge,
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: current
                                  ? cs.onSurfaceVariant
                                  : AppColors.indigo,
                            ),
                          ),
                        ),
                      ),
              ),
              const SizedBox(height: 6),
              line(title, theme.textTheme.titleSmall, 24),
              const SizedBox(height: 4),
              line(price, theme.textTheme.titleMedium, 26),
              if (offer.hasChoice) ...[
                const SizedBox(height: 10),
                SizedBox(
                  height: 22,
                  child: selectable
                      ? Icon(
                          selected
                              ? Icons.check_circle
                              : Icons.radio_button_unchecked,
                          size: 22,
                          color: selected ? AppColors.indigo : cs.outline,
                        )
                      : null,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
