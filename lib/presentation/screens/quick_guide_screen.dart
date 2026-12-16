// =============================================================================
// quick_guide_screen.dart
// 初回起動で出す、使い方の簡易版（1画面）。ヒアリングの後・語彙テストの前。
//
// 全文の使い方ガイド（GuideScreen）は初回に出すと英語で約870語あり、
// 英語の62%・日本語の43%が読まずに飛ばしていた（2026-11-14）。ここでは学習の
// 流れ3段だけを、図を使わず1画面に収める。任意の機能は使う画面で案内し、
// 全文のガイドは設定から読める。
// =============================================================================

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../providers/analytics_provider.dart';

class QuickGuideScreen extends ConsumerStatefulWidget {
  static const routeName = 'quick_guide';

  const QuickGuideScreen({
    super.key,
    required this.onDone,
    this.measureNext = true,
  });

  final VoidCallback onDone;

  /// 次に語彙テストを出すか。出さない人（ヒアリングで「まったく初めて」）に
  /// 「語彙力を測る」と書くと、押しても測らずに例文へ進んで食い違う。
  final bool measureNext;

  @override
  ConsumerState<QuickGuideScreen> createState() => _QuickGuideScreenState();
}

class _QuickGuideScreenState extends ConsumerState<QuickGuideScreen> {
  // 計測は全文のガイドと同じ guide イベント・source=first_launch に載せ、
  // 初回導線のファネル（ga4_funnel.py の guide_open）をそのまま使う。
  // 全文か簡易版かはアプリの版で分ける（1.4.33 以降が簡易版）。
  static const _source = 'first_launch';

  @override
  void initState() {
    super.initState();
    unawaited(ref
        .read(analyticsServiceProvider)
        .logGuide(action: 'open', source: _source));
  }

  void _done() {
    unawaited(ref
        .read(analyticsServiceProvider)
        .logGuide(action: 'completed', source: _source));
    widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    // 何を選ぶクイズかは、ここでしか説明しない。
    final steps = [
      (
        Icons.menu_book_outlined,
        l10n.quickGuideCycleRead,
        l10n.quickGuideCycleReadHint
      ),
      (
        Icons.check_circle_outline,
        l10n.learnQuizTitle,
        l10n.quickGuideCycleCheckHint
      ),
      (
        Icons.emoji_events_outlined,
        l10n.learnSummaryQuizTitle,
        l10n.quickGuideCycleSummaryHint
      ),
    ];

    // 戻るは置かない（初回導線の途中）。
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.quickGuideTitle,
                            style: theme.textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            l10n.quickGuideLead,
                            style: theme.textTheme.bodyMedium
                                ?.copyWith(color: cs.onSurfaceVariant),
                          ),
                          const SizedBox(height: 28),
                          for (final (i, (icon, title, hint))
                              in steps.indexed) ...[
                            // 丸の真下に矢印を置き、上から順に進むことを示す。
                            if (i > 0)
                              SizedBox(
                                width: 56,
                                height: 44,
                                child: Icon(
                                  Icons.arrow_downward_rounded,
                                  size: 26,
                                  color: cs.primary,
                                ),
                              ),
                            _CycleStep(
                              icon: icon,
                              title: '${i + 1}. $title',
                              hint: hint,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
                FilledButton(
                  onPressed: _done,
                  child: Text(widget.measureNext
                      ? l10n.guideStart
                      : l10n.quickGuideStartLearning),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CycleStep extends StatelessWidget {
  const _CycleStep({
    required this.icon,
    required this.title,
    required this.hint,
  });

  final IconData icon;
  final String title;

  /// ** で囲んだところだけ色を濃くする（太字は見出しとかぶる）。
  final String hint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Row(
      children: [
        CircleAvatar(
          radius: 28,
          backgroundColor: cs.primaryContainer,
          child: Icon(icon, size: 28, color: cs.onPrimaryContainer),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              Text.rich(
                TextSpan(children: [
                  for (final (i, part) in hint.split('**').indexed)
                    TextSpan(
                      text: part,
                      style: i.isOdd ? TextStyle(color: cs.onSurface) : null,
                    ),
                ]),
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: cs.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
