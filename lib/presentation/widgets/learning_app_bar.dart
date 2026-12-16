import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../providers/remaining_quota_provider.dart';
import '../providers/vocab_stats_provider.dart';
import 'streak_widgets.dart';
import 'vocab_level.dart';

/// 例文と確認クイズで共通の上部。左に今の段（例文 / 確認クイズ）、右に連続日数と
/// 語彙スコア。段が変わっても見た目が動かないよう、同じ部品を使う。
class LearningAppBar extends StatelessWidget implements PreferredSizeWidget {
  const LearningAppBar({super.key, required this.title});

  final String title;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: false,
      centerTitle: false,
      titleSpacing: AppConfig.screenPadding,
      // 狭い端末で日数やスコアの桁が増えても、「確認クイズ」を途中で切らない。
      title: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: Text(
          title,
          style: Theme.of(context).appBarTheme.titleTextStyle?.copyWith(
                fontSize: 21,
                letterSpacing: 0.02 * 21,
              ),
        ),
      ),
      actions: const [
        StreakChip(),
        SizedBox(width: 8),
        _VocabScoreChip(),
        SizedBox(width: AppConfig.screenPadding),
      ],
    );
  }
}

/// ヘッダー右の語彙スコア。学習の手応えを常に見える場所に置く。
/// 内訳は設定画面の語彙スコアカードで見せるので、ここは表示だけ。
class _VocabScoreChip extends ConsumerWidget {
  const _VocabScoreChip();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(vocabStatsProvider).valueOrNull;
    if (stats == null) return const SizedBox.shrink();

    final isPremium = ref.watch(effectivePremiumProvider);
    final vocab = isPremium
        ? stats.estimatedVocab
        : stats.estimatedVocab.clamp(0, freeVocabScoreLimit).toInt();
    final levelId = vocabLevel(vocab);
    final level = vocabLevelLabel(L10n.of(context), levelId);
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      height: 34,
      padding: const EdgeInsets.symmetric(horizontal: 13),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(vocabLevelIcon(levelId), size: 15, color: AppColors.gold),
          const SizedBox(width: 7),
          Text(
            L10n.of(context).vocabWords(vocab),
            style: textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: cs.onSurface,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            level,
            style: textTheme.labelSmall?.copyWith(
              color: cs.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
