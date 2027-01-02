// =============================================================================
// confirmation_quiz_sheet.dart
// 例文1本につき1問の確認クイズ。例文画面の上に、下から出るシートで解く。
//
// スースーが出題し、同じ場所で正誤に反応する。出題・採点・記録は
// QuizController（まとめクイズと共用）がする。
// =============================================================================

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/mascot_lines.dart';
import '../../core/quota_error.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/quiz_question.dart';
import '../../data/models/thai_sentence.dart';
import '../../l10n/app_localizations.dart';
import '../../services/analytics_service.dart';
import '../providers/analytics_provider.dart';
import '../providers/quiz_provider.dart';
import '../providers/remaining_quota_provider.dart' show nextResetText;
import '../providers/sentence_marks_provider.dart';
import '../screens/quiz_screen.dart' show buildQuizBlankSpan;
import 'first_set_steps.dart';
import 'mascot.dart';

/// 確認クイズを開く。答えたあと「次へ」で閉じたときだけ true。
Future<bool> showConfirmationQuizSheet(
  BuildContext context, {
  required ThaiSentence sentence,
  required String nextLabel,
  String? offerSource,
}) async {
  final next = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    routeSettings: const RouteSettings(name: 'confirmation_quiz'),
    builder: (_) => ConfirmationQuizSheet(
      sentence: sentence,
      nextLabel: nextLabel,
      offerSource: offerSource,
    ),
  );
  return next ?? false;
}

class ConfirmationQuizSheet extends ConsumerStatefulWidget {
  const ConfirmationQuizSheet({
    super.key,
    required this.sentence,
    required this.nextLabel,
    this.offerSource,
  });

  final ThaiSentence sentence;
  final String nextLabel;
  final String? offerSource;

  @override
  ConsumerState<ConfirmationQuizSheet> createState() =>
      _ConfirmationQuizSheetState();
}

class _ConfirmationQuizSheetState extends ConsumerState<ConfirmationQuizSheet> {
  late final AnalyticsService _analytics;

  /// このシートで始めた問題が届いたか。クイズの状態は共用なので、それまでは
  /// 前の例文の問題が残っている。
  bool _started = false;

  /// 選んだ選択肢。
  int? _selected;

  /// 出題中（まだ答えていない）の計測。
  Stopwatch? _timer;
  String _format = QuizQuestion.clozeChoiceFormat;

  @override
  void initState() {
    super.initState();
    _analytics = ref.read(analyticsServiceProvider);
    ref.listenManual(quizControllerProvider, (_, next) {
      if (!mounted) return;
      if (!_started) setState(() => _started = true);
      if (next is QuizAnswering) {
        _logShown(next.questions.first);
      } else if (next is QuizSummary && _selected != null) {
        _onAnswered(next);
      }
    });
    // provider を書き換えるので、画面を組み立て終えてから。
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_start()));
  }

  @override
  void dispose() {
    final timer = _timer?..stop();
    if (timer != null) {
      unawaited(_analytics.logConfirmationQuizQuestion(
        action: 'abandoned',
        quizFormat: _format,
        responseMs: timer.elapsedMilliseconds,
        exitReason: 'screen_disposed',
      ));
    }
    super.dispose();
  }

  Future<void> _start() async {
    if (!mounted) return;
    final quiz = ref.read(quizControllerProvider.notifier);
    await quiz.startLearningQuiz(
      widget.sentence,
      offerSource: widget.offerSource,
    );
    if (!mounted) return;
    // 前に答えた1問が残っていれば、同じ問題をもう一度解く。
    if (ref.read(quizControllerProvider) is QuizSummary && _selected == null) {
      quiz.retryQuiz();
    }
  }

  void _logShown(QuizQuestion question) {
    if (_timer != null || _selected != null) return;
    _format = question.quizFormat;
    _timer = Stopwatch()..start();
    unawaited(_analytics.logConfirmationQuizQuestion(
      action: 'shown',
      quizFormat: _format,
    ));
  }

  void _answer(QuizQuestion question, int index) {
    if (_selected != null) return;
    setState(() => _selected = index);
    final timer = _timer?..stop();
    _timer = null;
    unawaited(_analytics.logConfirmationQuizQuestion(
      action: 'answered',
      quizFormat: _format,
      responseMs: timer?.elapsedMilliseconds,
      correct: question.choices[index] == question.correctChoice,
    ));
    unawaited(
      ref.read(quizControllerProvider.notifier).answerQuestion(index),
    );
  }

  /// 記録が済んだ。正答の印（緑のバー）と統計を読み直す。
  void _onAnswered(QuizSummary summary) {
    if (summary.totalCorrect == summary.questions.length) {
      unawaited(SystemSound.play(SystemSoundType.alert));
    }
    markFirstStep(ref, widget.sentence.id, FirstSetStep.quiz);
    ref.invalidate(quizStatsProvider);
    ref.invalidate(clearedSentenceIdsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(quizControllerProvider);
    final question = switch (state) {
      QuizAnswering s when _started => s.questions.first,
      QuizSummary s when _started && _selected != null => s.questions.first,
      _ => null,
    };
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: question != null
            ? _question(question, recorded: state is QuizSummary)
            : _started && state is QuizError
                ? _error(state.message)
                : const SizedBox(
                    height: 320,
                    child: Center(child: CircularProgressIndicator()),
                  ),
      ),
    );
  }

  Widget _error(String message) {
    final l10n = L10n.of(context);
    final quota = isQuotaErrorMessage(message);
    return SizedBox(
      width: double.infinity,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Column(
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            if (quota)
              Text(nextResetText(l10n), textAlign: TextAlign.center)
            else
              FilledButton.icon(
                onPressed: () => unawaited(ref
                    .read(quizControllerProvider.notifier)
                    .retryLearningQuiz(widget.sentence)),
                icon: const Icon(Icons.refresh),
                label: Text(l10n.commonTryAgain),
              ),
          ],
        ),
      ),
    );
  }

  Widget _question(QuizQuestion question, {required bool recorded}) {
    final cs = Theme.of(context).colorScheme;
    final selected = _selected;
    final correct = question.choices.indexOf(question.correctChoice);
    final (mood, line) = selected == null
        ? (
            MascotMood.normal,
            question.isMeaningChoice
                ? MascotLines.quizAskMeaning
                : MascotLines.quizAskBlank,
          )
        : selected == correct
            ? (MascotMood.happy, MascotLines.quizCorrect)
            : (MascotMood.sad, MascotLines.quizIncorrect);
    const wordStyle = TextStyle(
      fontSize: 36,
      height: 1.6,
      fontWeight: FontWeight.w500,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          liveRegion: selected != null,
          child: MascotSpeech(mood: mood, line: line, size: 96),
        ),
        if (question.isMeaningChoice)
          Text(
            question.correctAnswer,
            textAlign: TextAlign.center,
            style: wordStyle.copyWith(color: cs.onSurface),
          )
        else
          Text.rich(
            buildQuizBlankSpan(
              question.blankText,
              wordStyle.copyWith(fontSize: 26, color: cs.onSurface),
            ),
            textAlign: TextAlign.center,
          ),
        const SizedBox(height: 12),
        for (final (i, choice) in question.choices.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                foregroundColor: cs.onSurface,
                disabledForegroundColor: cs.onSurface,
                side: selected != null && i == correct
                    ? const BorderSide(width: 2, color: AppColors.cleared)
                    : i == selected
                        ? BorderSide(width: 2, color: cs.error)
                        : BorderSide(color: cs.outline),
              ),
              onPressed: selected == null ? () => _answer(question, i) : null,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      choice,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: question.isMeaningChoice ? null : 22,
                      ),
                    ),
                  ),
                  if (selected != null && (i == correct || i == selected)) ...[
                    const SizedBox(width: 8),
                    Icon(
                      i == correct ? Icons.check_rounded : Icons.close_rounded,
                      size: 20,
                      color: i == correct ? AppColors.cleared : cs.error,
                      semanticLabel: i == correct
                          ? L10n.of(context).quizCorrect
                          : L10n.of(context).quizIncorrect,
                    ),
                  ],
                ],
              ),
            ),
          ),
        if (selected != null)
          FilledButton(
            key: const ValueKey('confirmation_quiz_next'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
            // 記録が済むまで待つ。先に進むと、次の問題の準備と重なる。
            onPressed: recorded ? () => Navigator.pop(context, true) : null,
            child: Text(widget.nextLabel),
          ),
      ],
    );
  }
}
