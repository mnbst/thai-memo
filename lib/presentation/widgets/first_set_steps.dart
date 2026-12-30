import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../providers/analytics_provider.dart';

/// 最初の例文でだけ出す「学習の手順」（学習タブ）と、その例文の詳細で出す
/// 案内（DetailGuideCard）の共通の状態。
///
/// 1本目で止まる人が多い（prod 10月: 止まった人の6割）。読み物や暗幕の案内は
/// 読まれても次の操作につながらなかったので、例文の上に手順を2つだけ並べる。
/// 確認クイズは画面下端に固定した導線から始めるので、ここにボタンは置かない。
enum FirstSetStep { openDetail, quiz }

/// 最初の例文の ID を端末に1つだけ決めて持つ。
///
/// 決めるのは学習タブに初めて例文が出たとき。確認クイズを解いたことがある人
/// （アップデートした既存ユーザー・別端末）は空文字を入れて、どの例文にも
/// 出さない。null はまだ決めていない。
class FirstSentenceIdController extends StateNotifier<String?> {
  FirstSentenceIdController({bool load = true}) : super(null) {
    if (load) unawaited(_load());
  }

  /// モック・テスト用。最初から [state] を最初の例文として持つ。
  FirstSentenceIdController.fixed(super.state);

  bool _decided = false;

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(AppConfig.prefKeyFirstSentenceId);
    if (saved != null && mounted) {
      _decided = true;
      state = saved;
    }
  }

  /// [sentenceId] を最初の例文にしてよいか確かめて決める。既に決まっていれば何もしない。
  Future<void> claim(
    String sentenceId, {
    required Future<bool> Function() isNewLearner,
  }) async {
    if (_decided || state != null) return;
    _decided = true;
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(AppConfig.prefKeyFirstSentenceId);
    final value = saved ?? (await isNewLearner() ? sentenceId : '');
    if (saved == null) {
      await prefs.setString(AppConfig.prefKeyFirstSentenceId, value);
    }
    if (mounted) state = value;
  }
}

final firstSentenceIdProvider =
    StateNotifierProvider<FirstSentenceIdController, String?>(
  (ref) => FirstSentenceIdController(),
);

/// 済んだ手順。端末に残し、翌日開いてもチェックはそのまま。
class FirstStepsDoneController extends StateNotifier<Set<FirstSetStep>> {
  FirstStepsDoneController({bool load = true}) : super(const {}) {
    if (load) unawaited(_load());
  }

  /// モック・テスト用。
  FirstStepsDoneController.fixed(super.done);

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final names = prefs.getStringList(AppConfig.prefKeyFirstStepsDone) ?? [];
    if (!mounted) return;
    state = {
      ...state,
      for (final step in FirstSetStep.values)
        if (names.contains(step.name)) step,
    };
  }

  /// 済んだことにする。初めて済んだときだけ true。
  Future<bool> mark(FirstSetStep step) async {
    if (state.contains(step)) return false;
    state = {...state, step};
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      AppConfig.prefKeyFirstStepsDone,
      [for (final s in state) s.name],
    );
    return true;
  }
}

final firstStepsDoneProvider =
    StateNotifierProvider<FirstStepsDoneController, Set<FirstSetStep>>(
  (ref) => FirstStepsDoneController(),
);

/// [sentenceId] が最初の例文か。
bool isFirstSentence(WidgetRef ref, String? sentenceId) {
  final first = ref.watch(firstSentenceIdProvider);
  return sentenceId != null && first != null && first == sentenceId;
}

/// 最初の例文のとき、[step] を済んだことにして計測する。
void markFirstStep(WidgetRef ref, String? sentenceId, FirstSetStep step) {
  final first = ref.read(firstSentenceIdProvider);
  if (sentenceId == null || first != sentenceId) return;
  // mark の完了時には画面が閉じていることがある。ref はその前に読んでおく。
  final analytics = ref.read(analyticsServiceProvider);
  unawaited(
    ref.read(firstStepsDoneProvider.notifier).mark(step).then((isNew) {
      if (isNew) {
        unawaited(analytics.logCoachMark(id: 'first_steps', action: step.name));
      }
    }),
  );
}

class FirstSetSteps extends ConsumerStatefulWidget {
  const FirstSetSteps({super.key, required this.sentenceId});

  final String? sentenceId;

  @override
  ConsumerState<FirstSetSteps> createState() => _FirstSetStepsState();
}

class _FirstSetStepsState extends ConsumerState<FirstSetSteps> {
  bool _shownLogged = false;

  @override
  Widget build(BuildContext context) {
    if (!isFirstSentence(ref, widget.sentenceId)) {
      return const SizedBox.shrink();
    }
    if (!_shownLogged) {
      _shownLogged = true;
      unawaited(ref
          .read(analyticsServiceProvider)
          .logCoachMark(id: 'first_steps', action: 'shown'));
    }
    final done = ref.watch(firstStepsDoneProvider);
    final l10n = L10n.of(context);

    (String, String) text(FirstSetStep step) => switch (step) {
          FirstSetStep.openDetail => (
              l10n.firstStepsOpenDetail,
              l10n.firstStepsOpenDetailHint
            ),
          FirstSetStep.quiz => (l10n.firstStepsQuiz, l10n.firstStepsQuizHint),
        };

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConfig.cardBorderRadius),
        side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
        child: Column(
          children: [
            for (final (i, step) in FirstSetStep.values.indexed) ...[
              if (i > 0) const SizedBox(height: 6),
              _StepRow(
                number: i + 1,
                label: text(step).$1,
                hint: text(step).$2,
                done: done.contains(step),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.number,
    required this.label,
    required this.hint,
    required this.done,
  });

  final int number;
  final String label;
  final String hint;
  final bool done;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        CircleAvatar(
          radius: 12,
          backgroundColor:
              done ? AppColors.jade : AppColors.jade.withValues(alpha: 0.12),
          child: done
              ? const Icon(Icons.check_rounded, size: 16, color: Colors.white)
              : Text(
                  '$number',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: AppColors.jade,
                    fontWeight: FontWeight.w700,
                  ),
                ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              Text(
                hint,
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
