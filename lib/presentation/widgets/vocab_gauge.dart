// =============================================================================
// vocab_gauge.dart
// 語の覚え具合の円グラフ・ゲージと、状態ごとの色・文言。
// =============================================================================

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../data/models/vocab_word.dart';
import '../../l10n/app_localizations.dart';

extension VocabMasteryStyle on VocabMastery {
  String label(L10n l10n) => switch (this) {
        VocabMastery.seen => l10n.vocabMasterySeen,
        VocabMastery.learning => l10n.vocabMasteryLearning,
        VocabMastery.learned => l10n.vocabMasteryLearned,
      };

  /// 円グラフ・帯・絞り込みの点に使う色。
  Color get chartColor => switch (this) {
        VocabMastery.seen => const Color(0xFFB9BECB),
        VocabMastery.learning => AppColors.goldBright,
        VocabMastery.learned => AppColors.cleared,
      };

  /// 文字に使う色。
  Color inkColor(BuildContext context) {
    final theme = Theme.of(context);
    return switch (this) {
      VocabMastery.seen => theme.colorScheme.onSurfaceVariant,
      VocabMastery.learning => theme.brightness == Brightness.dark
          ? AppColors.gold
          : AppColors.goldInk,
      VocabMastery.learned => AppColors.jade,
    };
  }
}

/// 覚え具合のゲージ。覚えた語は緑、それ以外は金、未回答は空。
class VocabGauge extends StatelessWidget {
  final VocabWord word;
  final double? width;

  const VocabGauge({super.key, required this.word, this.width = 72});

  @override
  Widget build(BuildContext context) {
    final fill =
        word.mastery == VocabMastery.learned ? AppColors.jade : AppColors.gold;
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: SizedBox(
        width: width,
        height: 8,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: Theme.of(context).colorScheme.outlineVariant),
            FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: word.gauge,
              child: ColoredBox(color: fill),
            ),
          ],
        ),
      ),
    );
  }
}

/// 覚え具合の円グラフ。P の値をそのまま広さにし、色で3段階を分ける。
class VocabPie extends StatelessWidget {
  final VocabWord word;

  const VocabPie({super.key, required this.word});

  @override
  Widget build(BuildContext context) => CustomPaint(
        size: const Size.square(26),
        painter: _PiePainter(word.p, word.mastery.chartColor),
      );
}

class _PiePainter extends CustomPainter {
  const _PiePainter(this.value, this.color);

  final double value;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final radius = size.width / 2;
    canvas
      ..drawCircle(
          rect.center, radius, Paint()..color = const Color(0x59000000))
      ..drawArc(
        rect,
        -math.pi / 2,
        math.pi * 2 * value.clamp(0, 1),
        true,
        Paint()..color = color,
      )
      ..drawCircle(
        rect.center,
        radius - 1,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = Colors.white,
      );
  }

  @override
  bool shouldRepaint(_PiePainter old) =>
      old.value != value || old.color != color;
}
