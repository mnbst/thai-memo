import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../l10n/app_localizations.dart';

/// 最初の1セットの間だけ上に出す、流れ（例文 → 確認クイズ → まとめクイズ）と現在地。
///
/// 例文が1つしかないので「あと何本でまとめクイズ」（DailySetProgress）は出ない。
/// その代わりに、このあと何があるかを見せる。
class FirstSetCycleBar extends StatelessWidget {
  const FirstSetCycleBar({super.key, required this.step});

  /// いまの段（0: 例文、1: 確認クイズ、2: まとめクイズ）。
  final int step;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final labels = [
      l10n.learnSentenceTitle,
      l10n.learnQuizTitle,
      l10n.learnSummaryQuizTitle,
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      // 英語や狭い端末では横にあふれるので、縮めて1行に収める。
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          children: [
            for (final (i, label) in labels.indexed) ...[
              if (i > 0)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Icon(
                    Icons.chevron_right,
                    size: 18,
                    color: cs.onSurfaceVariant,
                  ),
                ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: i == step ? AppColors.jade : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: i <= step ? AppColors.jade : cs.outlineVariant,
                  ),
                ),
                child: Text(
                  i < step ? '✓ $label' : label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: i == step
                        ? Colors.white
                        : i < step
                            ? AppColors.jade
                            : cs.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
