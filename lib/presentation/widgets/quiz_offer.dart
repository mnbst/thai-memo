import 'package:flutter/material.dart';
import '../../l10n/app_localizations.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_colors.dart';
import '../providers/quiz_offer_experiment_provider.dart';

/// 例文から1問確認クイズへ進むA/Bテスト用の導線。
///
/// 配置（下部固定か例文直下か）は親が決め、このWidgetは各variantの見た目だけを
/// 担う。実際に描画されたボタンへ初回ガイドを付けられるよう[targetKey]を受け取る。
class QuizOffer extends StatelessWidget {
  const QuizOffer({
    super.key,
    required this.variant,
    required this.targetKey,
    required this.onPressed,
  });

  final QuizOfferVariant variant;
  final GlobalKey targetKey;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return switch (variant) {
      QuizOfferVariant.controlBottom ||
      QuizOfferVariant.unassignedControl =>
        KeyedSubtree(
          key: const ValueKey('quiz_offer_control_v1'),
          child: _buildButton(context, L10n.of(context).quizOfferToQuiz),
        ),
      QuizOfferVariant.inlineOneQuestion => _buildInlineCard(context),
    };
  }

  Widget _buildInlineCard(BuildContext context) {
    final theme = Theme.of(context);

    // 例文カード（深藍）・学習単語カード（白）に埋もれないよう、翡翠の面で
    // 「まだ済んでいない次の一手」だと示す。文言は見出しだけにする。
    //
    // 中にボタンは置かない。枠の中にもう一段ボタンがあると、押す場所が
    // 二重になって的が絞れない。カード全体を1つのタップ領域にする。
    return KeyedSubtree(
      key: targetKey,
      child: Card(
        color: AppColors.jade,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConfig.cardBorderRadius),
        ),
        child: InkWell(
          key: const ValueKey('quiz_offer_inline_v1'),
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 18),
            child: Row(
              children: [
                // 右の › と同じ幅を空け、文字をカードの真ん中に置く。
                const SizedBox(width: 32),
                // 英語の見出しは日本語より長く、狭い端末で横にあふれる。
                Expanded(
                  child: Text(
                    L10n.of(context).quizOfferOneQuestion,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.chevron_right, size: 24, color: Colors.white),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildButton(BuildContext context, String label) {
    return KeyedSubtree(
      key: targetKey,
      child: FilledButton.icon(
        onPressed: onPressed,
        icon: const Icon(Icons.quiz),
        label: Text(label),
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 14),
          minimumSize: const Size.fromHeight(56),
        ),
      ),
    );
  }
}
