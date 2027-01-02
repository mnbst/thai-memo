import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/config/app_config.dart';
import '../../core/quota_error.dart';
import '../../core/theme/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../data/models/syllable.dart';
import '../../data/models/thai_sentence.dart';
import '../../data/models/word_breakdown.dart';
import '../providers/daily_set_provider.dart';
import '../providers/analytics_provider.dart';
import '../providers/loading_hold_provider.dart';
import '../providers/sentence_provider.dart';
import '../providers/quiz_provider.dart';
import '../providers/sentence_marks_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/remaining_quota_provider.dart';
import '../providers/vocab_stats_provider.dart';
import '../widgets/learning_app_bar.dart';
import '../widgets/explanation_sheet.dart';
import '../widgets/first_set_steps.dart';
import '../widgets/sentence_feed.dart';
import '../widgets/sign_in_reminder_banner.dart';
import '../widgets/tone_guide_offer.dart';
import '../widgets/vocab_retest_offer.dart';
import '../widgets/loading_tip_carousel.dart';
import '../widgets/vocab_level.dart';
import 'paywall_screen.dart';

/// 例文の生成上限に当たった画面から開くペイウォールの source。
/// paywall_banner(shown) と tap_paywall で同じ値を使い、CTR を
/// learning_banner_* と同じ形で比べられるようにしている。
const String _quotaPaywallSource = 'sentence_quota_error';

/// 例文画面の確認クイズボタン（右側の丸いボタン）の計測名。以前の、例文の下に
/// 置いていたカード（learning_quiz_inline_v1）と分けて比べる。
const String feedQuizOfferSource = 'learning_quiz_feed_v1';

/// 確認クイズを開く。答えて「次へ」で閉じたら true。
typedef LearningQuizStartCallback = Future<bool> Function(
  ThaiSentence sentence, {
  required bool isLast,
  String? offerSource,
});

/// 配信セットの進み具合（「1 / 5」）。
///
/// 例文 → 確認クイズ → …（5本）… → まとめクイズ が1サイクルであることは、
/// 全体の本数が見えないと伝わらない。元の課題（サイクルがわかりにくい）への
/// 直接の答えがこの表示で、5本まとめ配信はその前提条件にすぎない。
/// セットを消化していないとき（自発生成）は何も出さない。
///
/// 全画面の例文では SentenceFeed が上にバーを出すので、ここで出すのは
/// エラーなど例文の出ない面だけ。
class DailySetProgress extends ConsumerWidget {
  const DailySetProgress({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final set = ref.watch(dailySetProvider);
    // 1本だけのもの（旧形式の配信・クォータ残1）は「セット」ではないので出さない。
    if (!set.isActive || set.total <= 1) return const SizedBox.shrink();

    final l10n = L10n.of(context);
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    // まとめクイズまであと何本か。「今日のセット」だと打ち止めに読めるので、
    // 到達点の側から数える。
    final remaining = set.total - set.position;

    return Padding(
      // どの state の上にも同じ位置で載るよう、画面端の余白は自分で持つ。
      padding: const EdgeInsets.fromLTRB(
        AppConfig.screenPadding,
        AppConfig.defaultPadding,
        AppConfig.screenPadding,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                // 残り0本（セットの最後）で「あと0本」にならないよう分ける。
                remaining > 0
                    ? l10n.learnDailySetRemaining(remaining)
                    : l10n.learnDailySetLast,
                style: textTheme.labelMedium?.copyWith(
                  color: cs.onSurfaceVariant,
                ),
              ),
              const Spacer(),
              Text(
                l10n.learnDailySetProgress(set.position, set.total),
                style: textTheme.labelMedium?.copyWith(
                  color: cs.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              for (var i = 0; i < set.total; i++) ...[
                if (i > 0) const SizedBox(width: 4),
                Expanded(
                  child: Container(
                    height: 3,
                    decoration: BoxDecoration(
                      color:
                          i <= set.index ? AppColors.gold : cs.outlineVariant,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Today's sentence screen
class TodayScreen extends ConsumerStatefulWidget {
  final LearningQuizStartCallback? onStartQuiz;

  /// セットの最後の次のページから、まとめクイズを始める。
  final VoidCallback? onStartSummaryQuiz;

  /// まとめクイズの無い1本だけのセットのあと、次のセットへ進む。
  final VoidCallback? onNextSet;

  /// 今日の例文を取り直す。サンプル表示から抜ける唯一の手段なので、
  /// 空状態のカードにこの導線を出す。
  final Future<void> Function()? onReload;

  const TodayScreen({
    super.key,
    this.onStartQuiz,
    this.onStartSummaryQuiz,
    this.onNextSet,
    this.onReload,
  });

  /// デフォルトの挨拶例文（サンプル、履歴には保存されない）。
  /// 訳・品詞・文脈は表示用の文言なので言語に追従させる。
  static ThaiSentence defaultGreetingSentence(L10n l10n) => ThaiSentence(
        id: null, // idがnullなのでDBには保存されない
        thaiText: 'สวัสดีครับ',
        pronunciation: 'sawatdii khrap',
        japaneseTranslation: l10n.sampleGreetingTranslation,
        wordBreakdowns: [
          WordBreakdown(
            wordText: 'สวัสดี',
            pronunciation: 'sà-wàt-dii',
            meaning: l10n.sampleGreetingWord1Meaning,
            grammaticalRole: l10n.sampleGreetingWord1Role,
            wordOrder: 0,
            syllables: [
              Syllable(
                text: 'สวัส',
                initialConsonant: 'สว',
                consonantClass: 'high',
                tone: 'low',
                toneMark: 'none',
                syllableType: 'dead',
              ),
              Syllable(
                text: 'ดี',
                initialConsonant: 'ด',
                consonantClass: 'middle',
                tone: 'mid',
                toneMark: 'none',
                syllableType: 'live',
              ),
            ],
          ),
          WordBreakdown(
            wordText: 'ครับ',
            pronunciation: 'khráp',
            meaning: l10n.sampleGreetingWord2Meaning,
            grammaticalRole: l10n.sampleGreetingWord2Role,
            wordOrder: 1,
            syllables: [
              Syllable(
                text: 'ครับ',
                initialConsonant: 'คร',
                consonantClass: 'low',
                tone: 'high',
                toneMark: 'none',
                syllableType: 'dead',
                hasShortVowel: true,
              ),
            ],
          ),
        ],
        context: SentenceContext(
          topic: l10n.sampleGreetingTopic,
          style: l10n.sampleGreetingStyle,
          emotion: l10n.sampleGreetingEmotion,
          usageScenarios: l10n.sampleGreetingUsage,
        ),
        createdAt: null,
        generationTier: 'free',
      );

  @override
  ConsumerState<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends ConsumerState<TodayScreen> {
  final Set<String> _loggedQuizOfferShown = {};
  final Set<String> _loggedQuizOfferTaps = {};

  /// いま見ている例文の確認クイズを先に作っておくためのタイマー。
  Timer? _prepareTimer;

  /// 再読み込み中か。押しっぱなしを防ぐためだけの状態。
  bool _reloading = false;

  /// 上限到達時のペイウォール導線の shown を二重に送らないためのフラグ。
  /// build はエラー表示のまま何度も走るので、State の生存期間中1回に絞る。
  bool _quotaPaywallImpressionLogged = false;

  @override
  void dispose() {
    _prepareTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(vocabStatsProvider, (prev, next) {
      final prevVocab = prev?.valueOrNull?.estimatedVocab ?? 0;
      final nextVocab = next.valueOrNull?.estimatedVocab ?? 0;
      if (nextVocab > prevVocab) {
        _checkLevelUp(nextVocab);
      }
    });
    final sentenceState = ref.watch(sentenceControllerProvider);
    // 読み込みの始まりを見逃さないよう、最初から見ておく。
    ref.watch(tipsHoldProvider);

    if (sentenceState is SentenceStateSuccess) {
      // 読み込み中の Tips を出していたら、右矢印が押されるまで残す
      // （再起動しても矢印から。端末から読み終わるまでは待ちの面のまま）。
      final hold = ref.watch(tipsHoldProvider);
      if (hold == null) return _loadingPage();
      if (hold.holdsSentence(sentenceState.sentence.id)) {
        return _loadingPage(
          onContinue: () =>
              ref.read(tipsHoldProvider.notifier).releaseSentence(),
        );
      }
      return _buildFeed(sentenceState.sentence);
    }
    final body = switch (sentenceState) {
      SentenceStateError(:final message) => _buildErrorState(context, message),
      SentenceStateEmpty() => _buildEmptyState(context),
      // 読み込み中。ここでサンプルを出すと、起動処理が終わらないときに
      // 「サンプルのまま切り替わらない」ようにしか見えない。
      _ => null,
    };
    if (body == null) return _loadingPage();
    return Scaffold(
      appBar: LearningAppBar(title: L10n.of(context).learnSentenceTitle),
      // 下のタブは画面に重ねてあるので、その高さを空ける。
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            // セットの途中でクォータ切れのエラーになったとき、残りが
            // 飛んだように見えないよう、進み具合を残す。
            const DailySetProgress(),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }

  /// 読み込み中。Tips だけを見せる（見出しや日数は出さない）。
  Widget _loadingPage({VoidCallback? onContinue}) => Scaffold(
        body: SafeArea(
          child: LoadingCard(
            message: L10n.of(context).sentencePreparing,
            vocabScore: _tipsVocabScore(),
            continueLabel: onContinue == null
                ? null
                : L10n.of(context).loadingReadSentence,
            onContinue: onContinue,
          ),
        ),
      );

  /// Tips の難しさを決める語彙スコア。まだ取れていなければ 0（入門の Tips）。
  int _tipsVocabScore() =>
      ref.watch(vocabStatsProvider).valueOrNull?.estimatedVocab ?? 0;

  /// 今日のセットを全画面で1本ずつ。
  Widget _buildFeed(ThaiSentence sentence) {
    // 最初の例文を決める（次の一手の案内はこの例文でだけ出る）。
    _scheduleFirstSentenceClaim(sentence);

    final l10n = L10n.of(context);
    final set = ref.watch(dailySetProvider);
    final inSet = set.isActive && set.sentences.any((s) => s.id == sentence.id);
    // セットを消化していないとき（前回の例文だけが残っている等）は、その1本だけ。
    final sentences = inSet ? set.sentences : [sentence];
    final hasSummary = inSet && (set.total > 1 || set.isFirstSet);
    return SentenceFeed(
      key: ValueKey('feed_${inSet ? set.setId : sentence.id}'),
      sentences: sentences,
      index: inSet ? sentences.indexWhere((s) => s.id == sentence.id) : 0,
      source: 'today',
      showProgress: hasSummary,
      isFirstSet: hasSummary && set.isFirstSet,
      notices: [
        // 登録のお願いは、最初の1セットを終えてから。
        if (!set.isFirstSet) const SignInReminderBanner(),
        // ヒアリングで「声調が難しい」と答えた人にだけ1回出す。
        const ToneGuideOffer(),
        // 30日以上あけて戻ったプレミアムの人に、語彙テストの受け直しを勧める。
        const VocabRetestOffer(),
      ],
      endPage: hasSummary
          ? FeedEndPage(
              title: l10n.learnSummaryQuizTitle,
              buttonLabel: l10n.feedStart,
              swipeHint: l10n.feedSwipeSummary,
              onPressed: () => widget.onStartSummaryQuiz?.call(),
            )
          : FeedEndPage(
              title: l10n.learnNextSet,
              buttonLabel: l10n.feedStart,
              swipeHint: l10n.feedSwipeNextSet,
              onPressed: () => widget.onNextSet?.call(),
              isGoal: false,
            ),
      onPageShown: (i) => _onSentenceShown(sentences, i),
      onStartQuiz: _startQuiz,
    );
  }

  /// 例文が画面に出た。初めて読む1本なら、そこまで進んだことにする。
  void _onSentenceShown(List<ThaiSentence> sentences, int index) {
    if (!mounted) return;
    final sentence = sentences[index];
    final set = ref.read(dailySetProvider);
    final setId = set.setId;
    if (setId != null &&
        index > set.index &&
        index < set.total &&
        set.sentences[index].id == sentence.id) {
      // 位置の保存を待たずに表示中の1本を替える（既読もここで付く）。
      ref.read(sentenceControllerProvider.notifier).showSentence(sentence);
      unawaited(
        ref.read(dailySetProvider.notifier).advanceTo(setId, index),
      );
    }

    final id = sentence.id;
    if (id != null &&
        TickerMode.valuesOf(context).enabled &&
        _loggedQuizOfferShown.add(id)) {
      _logQuizOffer('shown');
    }

    // 確認クイズの生成を先に済ませる。送っただけの例文の分まで作らないよう、
    // 少し止まって読んでいる1本だけ。正解済みの例文は作らない。
    _prepareTimer?.cancel();
    _prepareTimer = Timer(const Duration(seconds: 2), () {
      if (!mounted ||
          (ref.read(clearedSentenceIdsProvider).valueOrNull ?? const {})
              .contains(id)) {
        return;
      }
      unawaited(
          ref.read(quizControllerProvider.notifier).prepareQuiz(sentence));
    });
  }

  Future<bool> _startQuiz(ThaiSentence sentence, bool isLast) async {
    final start = widget.onStartQuiz;
    if (start == null) return false;
    _prepareTimer?.cancel();
    final id = sentence.id;
    if (id != null && _loggedQuizOfferTaps.add(id)) _logQuizOffer('tapped');
    return start(sentence, isLast: isLast, offerSource: feedQuizOfferSource);
  }

  void _logQuizOffer(String action) => unawaited(
        ref
            .read(analyticsServiceProvider)
            .logQuizOffer(action: action, source: feedQuizOfferSource),
      );

  bool _firstSentenceClaimScheduled = false;

  /// 学習タブに初めて出た例文を「最初の例文」に決める。確認クイズを解いた
  /// ことがある人（アップデートした既存ユーザー・別端末）は対象外にする。
  void _scheduleFirstSentenceClaim(ThaiSentence sentence) {
    final id = sentence.id;
    if (_firstSentenceClaimScheduled || id == null) return;
    if (ref.read(firstSentenceIdProvider) != null) return;
    _firstSentenceClaimScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(ref.read(firstSentenceIdProvider.notifier).claim(
        id,
        isNewLearner: () async {
          final stats = await ref.read(quizStatsProvider.future);
          return stats.totalAnswered == 0;
        },
      ));
    });
  }

  static const _levelThresholds = [100, 300, 600, 1500];
  static const _prefKeyLastLevel = 'last_vocab_level';

  String _vocabLevel(int vocab) => vocabLevel(vocab);

  Future<void> _checkLevelUp(int vocab) async {
    final crossedThreshold = _levelThresholds.any((t) => vocab >= t);
    if (!crossedThreshold) return;

    final level = _vocabLevel(vocab);
    final prefs = await SharedPreferences.getInstance();
    final lastLevel = prefs.getString(_prefKeyLastLevel) ?? '入門';

    if (level == lastLevel) return;

    // レベルが上がった場合のみ（下がった場合は無視）
    final lastIndex =
        _levelThresholds.indexWhere((t) => t > (_thresholdForLevel(lastLevel)));
    final newIndex =
        _levelThresholds.indexWhere((t) => t > (_thresholdForLevel(level)));
    final effectiveLastIndex =
        lastIndex == -1 ? _levelThresholds.length : lastIndex;
    final effectiveNewIndex =
        newIndex == -1 ? _levelThresholds.length : newIndex;
    if (effectiveNewIndex <= effectiveLastIndex) return;

    await prefs.setString(_prefKeyLastLevel, level);
  }

  int _thresholdForLevel(String level) {
    switch (level) {
      case '入門':
        return 0;
      case '初級':
        return 100;
      case '初中級':
        return 300;
      case '中級':
        return 600;
      case '上級':
        return 1500;
      default:
        return 0;
    }
  }

  /// Build error state
  Widget _buildErrorState(BuildContext context, String message) {
    final isQuotaError = isQuotaErrorMessage(message);

    // 上限に当たった free だけがアップグレードで解ける状態にある。
    // 判定が付くまで（loading）は出さない。
    final plan = ref.watch(planStatusProvider).valueOrNull;
    final showUpgrade = isQuotaError && plan == PlanStatus.free;

    if (showUpgrade && !_quotaPaywallImpressionLogged) {
      _quotaPaywallImpressionLogged = true;
      unawaited(
        ref.read(analyticsServiceProvider).logPaywallBanner(
              action: 'shown',
              source: _quotaPaywallSource,
            ),
      );
    }

    // 上限に当たった瞬間は「なぜ premium が要るのか」が最も伝わる場面なので、
    // 待たせる案内ではなく続ける導線を主役にする。premium で使い切った人には
    // 勧める先が無いので従来の案内のまま。
    if (showUpgrade) return _buildQuotaUpsell(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppConfig.defaultPadding * 2),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isQuotaError ? Icons.lock_outline : Icons.error_outline,
              size: 64,
              color: isQuotaError
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 24),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            if (isQuotaError) ...[
              const SizedBox(height: 12),
              Text(
                nextResetText(L10n.of(context)),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.64),
                    ),
                textAlign: TextAlign.center,
              ),
            ],
            if (!isQuotaError) ...[
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () {
                  final genParams = ref.read(generationParamsProvider);
                  ref
                      .read(sentenceControllerProvider.notifier)
                      .generateSentence(
                        generationParams: genParams,
                        count: learningSetSize,
                      );
                },
                icon: const Icon(Icons.refresh),
                label: Text(L10n.of(context).commonRetry),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// 上限に当たった free 向けの訴求。
  Widget _buildQuotaUpsell(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final muted = cs.onSurface.withValues(alpha: 0.6);
    final l10n = L10n.of(context);
    // リセットは JST 0:00。
    final nowJst = DateTime.now().toUtc().add(const Duration(hours: 9));
    final untilReset = DateTime.utc(nowJst.year, nowJst.month, nowJst.day + 1)
        .difference(nowJst);
    final resetText = untilReset.inHours > 0
        ? l10n.quotaUpsellResetHours(
            untilReset.inHours,
            untilReset.inMinutes % 60,
          )
        : l10n.quotaUpsellResetMinutes(untilReset.inMinutes.clamp(1, 59));
    // 普段はセットを終えてから当たるので進捗は出ていない。セットの途中で
    // 当たったときは上に進捗が残るので、「完了」と言わない。
    final midSet = ref.watch(dailySetProvider).isActive;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConfig.defaultPadding * 2),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.emoji_events_outlined,
                size: 64, color: AppColors.gold),
            const SizedBox(height: 20),
            Text(
              midSet
                  ? l10n.quotaUpsellTitleMidSet
                  : l10n.quotaUpsellTitle(freeDailySets),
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
                onPressed: () => PaywallScreen.show(
                  context,
                  source: _quotaPaywallSource,
                ),
                child: Text(
                  l10n.quotaUpsellCta,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const SizedBox(height: 32),
            Text(
              resetText,
              style: theme.textTheme.bodySmall?.copyWith(color: muted),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  /// Build empty state with default greeting sentence
  Widget _buildEmptyState(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppConfig.defaultPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // サンプル例文のラベル
          Card(
            color: Theme.of(context).colorScheme.secondaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(AppConfig.defaultPadding),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 20,
                    color: Theme.of(context).colorScheme.onSecondaryContainer,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      L10n.of(context).sampleSentenceNotice,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .onSecondaryContainer,
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          // サンプルは「まだ自分の例文が1本も無い」状態の見本でしかない。
          // 取り込みや生成が失敗してここへ来た人が、自分でやり直せるようにする。
          if (widget.onReload != null) ...[
            FilledButton.icon(
              onPressed: _reloading ? null : _reloadToday,
              icon: _reloading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.refresh),
              label: Text(L10n.of(context).sampleReload),
            ),
            const SizedBox(height: 16),
          ],
          const _SampleSentenceCard(),
        ],
      ),
    );
  }

  Future<void> _reloadToday() async {
    final reload = widget.onReload;
    if (reload == null) return;
    setState(() => _reloading = true);
    try {
      await reload();
    } finally {
      if (mounted) setState(() => _reloading = false);
    }
  }
}

/// まだ自分の例文が1本も無いときに見せる、あいさつの見本。押すと解説が開く。
class _SampleSentenceCard extends StatelessWidget {
  const _SampleSentenceCard();

  @override
  Widget build(BuildContext context) {
    final sentence = TodayScreen.defaultGreetingSentence(L10n.of(context));
    return Card(
      clipBehavior: Clip.antiAlias,
      color: AppColors.indigo,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConfig.heroBorderRadius),
      ),
      child: InkWell(
        onTap: () => unawaited(
          showExplanationSheet(context, sentence, source: 'sample'),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppConfig.defaultPadding * 1.5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                sentence.thaiText,
                style: const TextStyle(
                  fontSize: 32,
                  height: 1.5,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                sentence.pronunciation,
                style: const TextStyle(fontSize: 16.5, color: Colors.white70),
              ),
              const SizedBox(height: 14),
              Text(
                sentence.japaneseTranslation,
                style: const TextStyle(fontSize: 16.5, color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
