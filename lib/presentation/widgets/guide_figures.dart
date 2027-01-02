// =============================================================================
// guide_figures.dart
// 使い方ガイド（説明書）に載せる図。
//
// 画面写真は使わない。UIを変えるたび撮り直しになるうえ、言語ごとに要る。
// ここではウィジェットで模式図を描く。文言は l10n から引くので ja/en 両方で
// 成り立ち、配色もテーマに追従する。
// =============================================================================

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/pronunciation/pronunciation_scorer.dart';
import '../../data/models/vocab_word.dart';
import '../../l10n/app_localizations.dart';
import 'pronunciation_practice.dart';
import 'topic_style.dart';
import 'vocab_gauge.dart';
import 'word_order_example.dart';

/// 全画面の例文の模式図。上に進み具合のバー、右に操作のボタン、学習単語は金。
/// 実物と同じ配色と並びにして、画面で見たときに同じものだと分かるようにする。
class GuideFeedFigure extends StatelessWidget {
  const GuideFeedFigure({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);

    Widget bar(Color color) => Expanded(
          child: Container(
            height: 4,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        );

    Widget button(IconData icon, String label) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              Icon(icon, size: 20, color: Colors.white),
              _FigureLabel(label, color: Colors.white),
            ],
          ),
        );

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
      decoration: topicDecoration('食べ物').copyWith(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Row(
            children: [
              bar(AppColors.cleared),
              bar(Colors.white),
              for (var i = 0; i < 3; i++) bar(Colors.white38),
              bar(AppColors.goldBright),
              const Icon(Icons.flag_rounded,
                  size: 14, color: AppColors.goldBright),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: 'ผม'),
                          TextSpan(
                            text: 'ชอบ',
                            style: TextStyle(color: AppColors.goldBright),
                          ),
                          TextSpan(text: 'กาแฟ'),
                        ],
                        style: TextStyle(color: Colors.white, fontSize: 24),
                      ),
                    ),
                    Text(
                      'phǒm chɔ̂ɔp kaafɛɛ',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: .8),
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.guideFigureCardTranslationSample,
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: const BoxDecoration(
                            color: AppColors.goldBright,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            l10n.guideFigureCardTargetWord,
                            style: const TextStyle(
                                color: Colors.white, fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 60,
                child: Column(
                  children: [
                    button(Icons.menu_book_rounded, l10n.feedExplain),
                    button(Icons.favorite_border_rounded, l10n.feedSave),
                    button(Icons.mic_rounded, l10n.feedSpeak),
                    const _CheckButton(cleared: false, size: 48),
                    button(Icons.volume_up_rounded, l10n.feedListen),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// 図の中の小さな文字。長い言語でも1行に収める。
class _FigureLabel extends StatelessWidget {
  const _FigureLabel(this.text, {required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          text,
          maxLines: 1,
          style: TextStyle(
              fontSize: 10, color: color, fontWeight: FontWeight.w600),
        ),
      );
}

/// 例文の画面の丸い「確認」ボタン。正解すると緑のチェックになる。
class _CheckButton extends StatelessWidget {
  const _CheckButton({required this.cleared, required this.size});

  final bool cleared;
  final double size;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final color = cleared ? Colors.white : AppColors.indigo;
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: cleared ? AppColors.cleared : Colors.white,
        shape: BoxShape.circle,
        boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 6)],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(cleared ? Icons.check_rounded : Icons.quiz_rounded,
              size: size * .42, color: color),
          _FigureLabel(cleared ? l10n.feedCheckAgain : l10n.feedCheck,
              color: color),
        ],
      ),
    );
  }
}

/// 発音判定の色の意味を示す図。実際の判定チップと同じ3色を並べる。
class GuideVerdictFigure extends StatelessWidget {
  const GuideVerdictFigure({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    Widget chip(Color color, String word, String label) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: color.withValues(alpha: 0.7)),
              ),
              child: Text(
                word,
                style: theme.textTheme.bodyMedium?.copyWith(color: color),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: theme.textTheme.labelSmall
                  ?.copyWith(color: cs.onSurfaceVariant),
            ),
          ],
        );

    return Wrap(
      spacing: 14,
      runSpacing: 10,
      children: [
        chip(
          verdictColor(ToneVerdict.correct, cs),
          'ผม',
          l10n.pronunciationVerdictCorrect,
        ),
        chip(
          verdictColor(ToneVerdict.close, cs),
          'ชอบ',
          l10n.pronunciationVerdictClose,
        ),
        chip(
          verdictColor(ToneVerdict.wrong, cs),
          'กาแฟ',
          l10n.pronunciationVerdictWrong,
        ),
      ],
    );
  }
}

/// 「確認」ボタンが、正解すると緑のチェックに変わることを示す図。
class GuideCheckFigure extends StatelessWidget {
  const GuideCheckFigure({super.key});

  @override
  Widget build(BuildContext context) => Row(
        children: [
          const _CheckButton(cleared: false, size: 60),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Icon(Icons.arrow_forward_rounded,
                color: Theme.of(context).colorScheme.onSurfaceVariant),
          ),
          const _CheckButton(cleared: true, size: 60),
        ],
      );
}

/// 復習タブの円グラフの色の意味。実物と同じ円グラフを並べる。
class GuideMasteryFigure extends StatelessWidget {
  const GuideMasteryFigure({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    Widget item(double p, {required bool answered}) {
      final word = VocabWord(word: '', rank: 0, p: p, answered: answered);
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          VocabPie(word: word),
          const SizedBox(width: 6),
          Text(word.mastery.label(l10n)),
        ],
      );
    }

    return Wrap(
      spacing: 18,
      runSpacing: 10,
      children: [
        item(.3, answered: false),
        item(.4, answered: true),
        item(.8, answered: true),
      ],
    );
  }
}

/// 並び替えクイズと語順ガイドの紹介。語順ガイドと同じ語のチップで、
/// 話題が文頭に来る例を1つ見せる。
class GuideWordOrderFigure extends StatelessWidget {
  const GuideWordOrderFigure({super.key});

  @override
  Widget build(BuildContext context) {
    return WordOrderExampleView(
      example: WordOrderExample(
        const ['ทัวร์', 'นี้', 'คน', 'เยอะ'],
        const ['thua', 'níi', 'khon', 'yə́'],
        const {0, 1},
        (l) => l.wordOrderEx1aGloss,
        (l) => l.wordOrderEx1aMeaning,
      ),
    );
  }
}
