import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../l10n/app_localizations.dart';

/// 最初の1セットの間だけ例文の上に出す、流れ（例文 → 確認クイズ → まとめクイズ）
/// と現在地。
///
/// 例文が1つしかないので、普段の進み具合（本数ぶんのバー）では流れが見えない。
class FirstSetCycleBar extends StatelessWidget {
  const FirstSetCycleBar({super.key, required this.step});

  /// いまの段（0: 例文、1: 確認クイズ、2: まとめクイズ）。
  final int step;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final labels = [
      l10n.learnSentenceTitle,
      l10n.learnQuizTitle,
      l10n.learnSummaryQuizTitle,
    ];
    return Center(
      heightFactor: 1,
      // 英語や狭い端末では横にあふれるので、縮めて1行に収める。
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          children: [
            for (final (i, label) in labels.indexed) ...[
              if (i > 0)
                const Icon(Icons.chevron_right,
                    size: 20, color: Colors.white70),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: i == step ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    if (i < step) ...[
                      const Icon(Icons.check_circle,
                          size: 18, color: AppColors.cleared),
                      const SizedBox(width: 4),
                    ],
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: i == step
                            ? AppColors.indigo
                            : i < step
                                ? Colors.white
                                : Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
