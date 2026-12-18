import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/config/app_config.dart';
import '../../core/quota_error.dart';
import '../../core/spelling_breakdown.dart';
import '../../core/constants/guide_sections.dart';
import '../../core/constants/pronunciation_guide_sections.dart';
import '../../core/constants/mascot_lines.dart';
import '../../core/constants/tips_quiz.dart';
import 'pronunciation_guide_screen.dart';
import 'thai_script_guide_screen.dart';
import 'tone_guide_screen.dart';
import 'word_order_guide_screen.dart';
import '../../core/theme/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../data/models/quiz_question.dart';
import '../../data/models/thai_sentence.dart';
import '../../services/analytics_service.dart';
import '../../data/datasources/backend_api_service.dart';
import '../widgets/learned_word_card.dart';
import '../widgets/mascot.dart';
import '../providers/analytics_provider.dart';
import '../providers/loading_hold_provider.dart';
import '../providers/quiz_provider.dart';
import '../providers/remaining_quota_provider.dart';
import '../providers/review_prompt_provider.dart';
import '../providers/tts_provider.dart';
import '../providers/vocab_stats_provider.dart';
import '../widgets/loading_tip_carousel.dart';
import '../widgets/spelling_breakdown_view.dart';
import '../widgets/topic_picker.dart';
import '../widgets/vocab_cap_sheet.dart';
import '../widgets/vocab_level.dart';
import 'detail_screen.dart';
import 'paywall_screen.dart';

const String _summaryQuizVocabBeforeKey = 'summary_quiz_vocab_before';
const String _summaryQuizVocabSetKey = 'summary_quiz_vocab_before_set';
const int _maxSummaryQuizVocabIncrease = 50;

/// セットの最初の確認クイズで語彙スコアを控える。まとめクイズの結果は
/// ここからの伸び（セット全体）を見せる。
///
/// スコアが動くのは境界付近の新しい語に初めて答えたときで、それは確認クイズ。
/// まとめクイズは既習語の復習が中心なので、その開始時点を起点にすると
/// 伸びがほぼ0になり、上昇の演出が出なかった。
Future<void> rememberVocabAtSetStart(WidgetRef ref, String setId) async {
  final prefs = await SharedPreferences.getInstance();
  if (prefs.getString(_summaryQuizVocabSetKey) == setId) return;
  final vocab = ref.read(vocabStatsProvider).valueOrNull?.estimatedVocab ??
      (await ref.read(vocabStatsProvider.future)).estimatedVocab;
  await prefs.setInt(_summaryQuizVocabBeforeKey, vocab);
  await prefs.setString(_summaryQuizVocabSetKey, setId);
}

/// まとめクイズの結果画面に出すスコア（セット開始時→今）。結果カード・
/// ペイウォールの文言・レビュー依頼で同じ数え方にする。
({int before, int after}) summaryQuizVocabScores({
  required int savedBefore,
  required int vocab,
  required bool isPremium,
}) {
  final cap = isPremium ? (1 << 31) : freeVocabScoreLimit;
  final after = vocab.clamp(0, cap);
  final before = savedBefore.clamp(0, cap);
  return (
    before:
        before == 0 && after > _maxSummaryQuizVocabIncrease ? after : before,
    after: after,
  );
}

/// まとめクイズの結果画面に出したスコアの伸び（セット開始時から）。
/// 下がった・控えが無いときは 0。
Future<int> summaryQuizVocabGain(WidgetRef ref) async {
  final prefs = await SharedPreferences.getInstance();
  final before = prefs.getInt(_summaryQuizVocabBeforeKey);
  if (before == null) return 0;
  final vocab = ref.read(vocabStatsProvider).valueOrNull?.estimatedVocab ??
      (await ref.read(vocabStatsProvider.future)).estimatedVocab;
  final scores = summaryQuizVocabScores(
    savedBefore: before,
    vocab: vocab,
    isPremium: ref.read(effectivePremiumProvider),
  );
  return math.max(0, scores.after - scores.before);
}

const Duration _correctAnswerAutoAdvanceDelay = Duration(milliseconds: 1200);

/// 出題中の位置。1問だけのクイズには進み具合が無いので持たせない。
typedef QuizProgress = ({int index, int total});

/// まとめクイズの前で、読み込み中の Tips を出しているか（生成中・読み込み直後の
/// 右矢印待ち・学習レコードの読み込み待ち）。進み具合はその間出さない。
bool summaryQuizTipsShowing(TipsHold? hold, QuizState state) =>
    state is QuizGenerating ||
    (state is QuizAnswering &&
        state.index == 0 &&
        state.answers.isEmpty &&
        (hold == null || hold.summaryQuiz));

QuizProgress? quizProgressOf(QuizState state) {
  if (state is QuizAnswering && state.questions.length > 1) {
    return (index: state.index, total: state.questions.length);
  }
  if (state is QuizShowResult && state.questions.length > 1) {
    return (index: state.index, total: state.questions.length);
  }
  return null;
}

/// AppBar に出す「2 / 5」。クイズの AppBar は画面ごとに別の場所が持つので、
/// 数え方だけをここに置いて共有する。
class QuizProgressCounter extends ConsumerWidget {
  const QuizProgressCounter({super.key, this.holdAfterLoading = false});

  /// まとめクイズの読み込み後に Tips を残す画面か（[QuizScreen.holdAfterLoading]）。
  /// 残している間は数えない。
  final bool holdAfterLoading;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quizState = ref.watch(quizControllerProvider);
    if (holdAfterLoading &&
        summaryQuizTipsShowing(ref.watch(tipsHoldProvider), quizState)) {
      return const SizedBox.shrink();
    }
    final progress = quizProgressOf(quizState);
    if (progress == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(right: AppConfig.screenPadding),
      child: Center(
        child: Text(
          '${progress.index + 1} / ${progress.total}',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
      ),
    );
  }
}

/// 画面下端の固定バー。押せる導線だけを載せ、紙面とは細い罫で分ける。
class _QuizActionBar extends StatelessWidget {
  final List<Widget> children;

  const _QuizActionBar({required this.children});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return SafeArea(
      top: false,
      child: Container(
        decoration: BoxDecoration(
          color: colorScheme.surface,
          border: Border(top: BorderSide(color: colorScheme.outlineVariant)),
        ),
        padding: const EdgeInsets.fromLTRB(
            AppConfig.screenPadding, 12, AppConfig.screenPadding, 12),
        child: Row(children: children),
      ),
    );
  }
}

/// 空欄を金の下線に置き換えた例文。
///
/// 下線記号（`___`）そのものは透明にして線だけを引く。記号を出したままだと、
/// 途切れた線がタイ文字の一部に見える。
TextSpan buildQuizBlankSpan(String blankText, TextStyle base) {
  const marker = '___';
  final index = blankText.indexOf(marker);
  if (index < 0) return TextSpan(text: blankText, style: base);
  return TextSpan(
    style: base,
    children: [
      TextSpan(text: blankText.substring(0, index)),
      TextSpan(
        text: marker,
        style: base.copyWith(
          color: Colors.transparent,
          letterSpacing: 3,
          decoration: TextDecoration.underline,
          decorationColor: AppColors.gold,
          decorationThickness: 2.5,
        ),
      ),
      TextSpan(text: blankText.substring(index + marker.length)),
    ],
  );
}

class QuizScreen extends ConsumerStatefulWidget {
  static const routeName = 'quiz';

  final bool showAppBar;

  /// null なら「今日のクイズ」。既定値は文言なのでビルド時に解決する。
  final String? title;
  final ThaiSentence? learningSentence;
  final VoidCallback? onBackToLearningStart;
  final Future<void> Function()? onNextSentence;
  final String? nextButtonLabel;
  final bool showVocabScoreTransition;

  /// 確認クイズの結果から、まとめクイズの出題範囲を開く。null なら出さない。
  final VoidCallback? onReviewRange;

  /// 生成中の Tips を、生成が終わっても右矢印が押されるまで残す（まとめクイズ）。
  final bool holdAfterLoading;

  const QuizScreen({
    super.key,
    this.showAppBar = true,
    this.title,
    this.learningSentence,
    this.onBackToLearningStart,
    this.onNextSentence,
    this.nextButtonLabel,
    this.showVocabScoreTransition = false,
    this.onReviewRange,
    this.holdAfterLoading = false,
  });

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

/// 全問正解時のクラッカー演出の長さ。
const Duration _celebrationDuration = Duration(milliseconds: 1400);

class _QuizScreenState extends ConsumerState<QuizScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _celebrationController;
  late final List<_ConfettiParticle> _confettiParticles;
  late final AnalyticsService _analytics;
  int? _vocabBeforeQuiz;

  /// 上限到達のシートを出すか判定したか（再描画のたびに判定しない）
  bool _vocabCapSheetChecked = false;
  Stopwatch? _confirmationResponseTimer;
  bool _confirmationQuestionActive = false;
  String _confirmationQuizFormat = QuizQuestion.clozeChoiceFormat;
  StreamSubscription<String>? _learnedWords;

  /// 回答した語が「覚えた」に入ったらカードを出す。回答から応答まで間があり、
  /// 待ち行列の古い回答も届くので、いま結果を見ている問題の語だけに絞る。
  void _onWordLearned(String word) {
    if (!mounted || ModalRoute.of(context)?.isCurrent == false) return;
    final state = ref.read(quizControllerProvider);
    if (state is! QuizShowResult) return;
    final question = state.questions[state.index];
    if (question.correctAnswer != word) return;
    unawaited(showLearnedWordCard(
      context,
      word: word,
      pronunciation: question.pronunciation,
      meaning: question.correctAnswerMeaning,
    ));
  }

  @override
  void initState() {
    super.initState();
    _learnedWords = BackendApiService.learnedWords.listen(_onWordLearned);
    _analytics = ref.read(analyticsServiceProvider);
    final rng = math.Random(7);
    _celebrationController = AnimationController(
      vsync: this,
      duration: _celebrationDuration,
    );
    _confettiParticles = List.generate(18, (index) {
      final angle = math.pi * (1.08 + rng.nextDouble() * 0.84);
      final distance = 44.0 + rng.nextDouble() * 58;
      return _ConfettiParticle(
        dx: math.cos(angle) * distance,
        dy: math.sin(angle) * distance,
        color: [
          const Color(0xFF4F63A0),
          const Color(0xFF7DA7E8),
          const Color(0xFFFFC857),
          const Color(0xFFE76F51),
          const Color(0xFF6BCB77),
        ][index % 5],
        size: 4.0 + rng.nextDouble() * 5,
        rotation: rng.nextDouble() * math.pi,
      );
    });
    ref.listenManual(quizControllerProvider, (prev, next) {
      // クイズ完了時にstatsを再取得
      if (next is QuizSummary) {
        if (next.totalCorrect == next.questions.length) {
          unawaited(SystemSound.play(SystemSoundType.alert));
          _celebrationController.forward(from: 0);
        }
        ref.invalidate(quizStatsProvider);
        // 評価の依頼はまとめクイズの結果だけ。確認クイズは1問なので、
        // 満足度の目安にならない。
        if (prev is QuizShowResult && widget.showVocabScoreTransition) {
          unawaited(_afterQuizCompleted(next));
        }
        if (widget.showVocabScoreTransition) {
          _logSummaryQuizComplete(next);
        }
      }
      if (widget.showVocabScoreTransition &&
          next is QuizAnswering &&
          next.index == 0 &&
          prev is! QuizAnswering) {
        _captureVocabBeforeQuiz();
      }
      if (next is QuizAnswering) {
        _logConfirmationQuestionShown(next);
      } else if (prev is QuizAnswering && _confirmationQuestionActive) {
        _logConfirmationQuestionAbandoned(exitReason: 'state_changed');
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final state = ref.read(quizControllerProvider);
      if (state is QuizAnswering) {
        _logConfirmationQuestionShown(state);
      }
    });
    unawaited(_restoreVocabBeforeQuiz());
  }

  void _logConfirmationQuestionShown(QuizAnswering state) {
    if (widget.learningSentence == null ||
        state.questions.length != 1 ||
        _confirmationQuestionActive) {
      return;
    }
    _confirmationQuestionActive = true;
    _confirmationQuizFormat = state.questions[state.index].quizFormat;
    _confirmationResponseTimer = Stopwatch()..start();
    unawaited(
      _analytics.logConfirmationQuizQuestion(
        action: 'shown',
        quizFormat: _confirmationQuizFormat,
      ),
    );
  }

  void _logConfirmationQuestionAnswered(
    QuizQuestion question,
    int choiceIndex,
  ) {
    if (!_confirmationQuestionActive) return;
    final timer = _confirmationResponseTimer?..stop();
    _confirmationQuestionActive = false;
    final correct = choiceIndex >= 0 &&
        choiceIndex < question.choices.length &&
        question.choices[choiceIndex] == question.correctChoice;
    unawaited(
      _analytics.logConfirmationQuizQuestion(
        action: 'answered',
        quizFormat: _confirmationQuizFormat,
        responseMs: timer?.elapsedMilliseconds,
        correct: correct,
      ),
    );
  }

  void _logConfirmationQuestionAbandoned({required String exitReason}) {
    if (!_confirmationQuestionActive) return;
    final timer = _confirmationResponseTimer?..stop();
    _confirmationQuestionActive = false;
    unawaited(
      _analytics.logConfirmationQuizQuestion(
        action: 'abandoned',
        quizFormat: _confirmationQuizFormat,
        responseMs: timer?.elapsedMilliseconds,
        exitReason: exitReason,
      ),
    );
  }

  Future<void> _captureVocabBeforeQuiz() async {
    if (_vocabBeforeQuiz != null) return;
    if (widget.showVocabScoreTransition) {
      // セット開始時に控えた値があればそれを起点にする（rememberVocabAtSetStart）。
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getInt(_summaryQuizVocabBeforeKey);
      if (!mounted || _vocabBeforeQuiz != null) return;
      if (saved != null) {
        setState(() => _vocabBeforeQuiz = saved);
        return;
      }
    }
    final vocab = ref.read(vocabStatsProvider).valueOrNull?.estimatedVocab ??
        (await ref.read(vocabStatsProvider.future)).estimatedVocab;
    if (!mounted || _vocabBeforeQuiz != null) return;
    _vocabBeforeQuiz = vocab;
    if (widget.showVocabScoreTransition) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_summaryQuizVocabBeforeKey, vocab);
    }
  }

  Future<void> _restoreVocabBeforeQuiz() async {
    if (!widget.showVocabScoreTransition || _vocabBeforeQuiz != null) return;
    final quizState = ref.read(quizControllerProvider);
    final shouldRestore = quizState is QuizSummary ||
        quizState is QuizShowResult ||
        (quizState is QuizAnswering && quizState.index > 0);
    if (!shouldRestore) return;

    final prefs = await SharedPreferences.getInstance();
    final vocab = prefs.getInt(_summaryQuizVocabBeforeKey);
    if (!mounted || vocab == null || _vocabBeforeQuiz != null) return;
    setState(() => _vocabBeforeQuiz = vocab);
  }

  void _logSummaryQuizComplete(QuizSummary summary) {
    final vocabAfter = ref.read(vocabStatsProvider).valueOrNull?.estimatedVocab;
    unawaited(
      ref.read(analyticsServiceProvider).logSummaryQuizComplete(
            score: summary.totalCorrect,
            questionCount: summary.questions.length,
            vocabBefore: _vocabBeforeQuiz,
            vocabAfter: vocabAfter,
          ),
    );
  }

  Future<void> _clearVocabBeforeQuiz() async {
    if (!widget.showVocabScoreTransition) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_summaryQuizVocabBeforeKey);
    await prefs.remove(_summaryQuizVocabSetKey);
  }

  @override
  void dispose() {
    unawaited(_learnedWords?.cancel());
    _logConfirmationQuestionAbandoned(exitReason: 'screen_disposed');
    _celebrationController.dispose();
    super.dispose();
  }

  /// 結果を見せてから、レビュー依頼を出す。通知の案内は設定タブを開いた
  /// ときに出す（まとめクイズのあとは初回のペイウォールと重なるため）。
  Future<void> _afterQuizCompleted(QuizSummary summary) async {
    await Future<void>.delayed(const Duration(seconds: 2));
    if (!mounted || ref.read(quizControllerProvider) is! QuizSummary) {
      return;
    }

    final before = _vocabBeforeQuiz;
    if (before == null) return;
    final vocab = ref.read(vocabStatsProvider).valueOrNull?.estimatedVocab ??
        (await ref.read(vocabStatsProvider.future)).estimatedVocab;
    if (!mounted) return;
    // 結果画面に出した伸びで判断する。正答率は復習中心のまとめクイズだと
    // ほぼ毎回高く、学びの手応えを表さない。
    final scores = summaryQuizVocabScores(
      savedBefore: before,
      vocab: vocab,
      isPremium: ref.read(effectivePremiumProvider),
    );
    final statsData = QuizStatsData.fromDatabase(summary.stats);
    final outcome = await ref
        .read(reviewPromptServiceProvider)
        .maybeRequestAfterQuizCompleted(
          vocabBefore: scores.before,
          vocabAfter: scores.after,
          totalAnswered: statsData.totalAnswered,
        );
    // 出せたかどうかだけでなく、どの条件で降りたかまで送る。しきい値が
    // 実データに合っているかは、内訳が無いと判断できない。
    unawaited(
      ref.read(analyticsServiceProvider).logReviewPrompt(
            source: 'quiz',
            outcome: outcome.name,
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final quizState = ref.watch(quizControllerProvider);
    final hold = widget.holdAfterLoading ? ref.watch(tipsHoldProvider) : null;
    final progress =
        widget.holdAfterLoading && summaryQuizTipsShowing(hold, quizState)
            ? null
            : quizProgressOf(quizState);
    // 進み具合は画面の上端に細い帯で置く。本文に混ぜると、読むべき例文より
    // 先に目に入る。
    final body = Column(
      children: [
        if (progress != null)
          LinearProgressIndicator(
            value: (progress.index + 1) / progress.total,
            minHeight: 4,
            backgroundColor: Theme.of(context).colorScheme.surfaceContainerHigh,
            color: AppColors.gold,
          ),
        Expanded(child: _buildContent(context, quizState)),
      ],
    );

    if (!widget.showAppBar) {
      return body;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title ?? L10n.of(context).quizTodayTitle),
        actions: const [QuizProgressCounter()],
      ),
      body: body,
    );
  }

  Widget _buildContent(BuildContext context, QuizState state) {
    if (widget.showVocabScoreTransition &&
        _vocabBeforeQuiz == null &&
        state is QuizAnswering &&
        state.index == 0) {
      _captureVocabBeforeQuiz();
    }

    if (state is QuizGenerating) {
      return _buildGeneratingState(context);
    }
    if (state is QuizNoSentences) {
      return _buildNoSentencesState(context);
    }
    if (state is QuizError) {
      return _buildErrorState(context, state.message);
    }
    if (state is QuizAnswering) {
      // 矢印を出すのは1問目に答える前だけ。途中から再開した回に残った状態で
      // 問題を塞がない。
      if (widget.holdAfterLoading &&
          state.index == 0 &&
          state.answers.isEmpty) {
        // 生成中の Tips を出していたら、右矢印が押されるまで残す
        // （再起動しても矢印から。端末から読み終わるまでは待ちの面のまま）。
        final hold = ref.watch(tipsHoldProvider);
        if (hold == null) return _buildGeneratingState(context);
        if (hold.summaryQuiz) {
          return LoadingCard(
            message: L10n.of(context).quizGenerating,
            vocabScore: _tipsVocabScore(),
            continueLabel: L10n.of(context).loadingStartSummaryQuiz,
            onContinue: () =>
                ref.read(tipsHoldProvider.notifier).releaseSummaryQuiz(),
          );
        }
      }
      return _buildAnsweringState(context, state);
    }
    if (state is QuizShowResult) {
      return _buildShowResultState(context, state);
    }
    if (state is QuizSummary) {
      return _buildSummaryState(context, state);
    }
    return const Center(child: CircularProgressIndicator());
  }

  Widget _buildNoSentencesState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppConfig.defaultPadding * 2),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.menu_book,
                size: 64, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 24),
            Text(
              L10n.of(context).quizOpenSentenceFirst,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              L10n.of(context).quizFromLearningSentence,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGeneratingState(BuildContext context) {
    return LoadingCard(
      message: L10n.of(context).quizGenerating,
      vocabScore: _tipsVocabScore(),
    );
  }

  /// Tips の難しさを決める語彙スコア。まだ取れていなければ 0（入門の Tips）。
  int _tipsVocabScore() =>
      ref.watch(vocabStatsProvider).valueOrNull?.estimatedVocab ?? 0;

  Widget _buildErrorState(BuildContext context, String message) {
    final isQuotaError = isQuotaErrorMessage(message);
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
            Text(message,
                style: Theme.of(context).textTheme.bodyLarge,
                textAlign: TextAlign.center),
            if (isQuotaError) ...[
              const SizedBox(height: 8),
              Text(
                nextResetText(L10n.of(context)),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
            ],
            // 上限到達時はアップグレード促しを表示しない
            // （premium もクイズ上限は同じ 5 回/日のため訴求が噛み合わない）
            if (!isQuotaError) ...[
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () {
                  final sentence = widget.learningSentence;
                  if (sentence != null) {
                    ref
                        .read(quizControllerProvider.notifier)
                        .retryLearningQuiz(sentence);
                  } else {
                    ref
                        .read(quizControllerProvider.notifier)
                        .generateAndStartQuiz();
                  }
                },
                icon: const Icon(Icons.refresh),
                label: Text(L10n.of(context).commonTryAgain),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAnsweringState(BuildContext context, QuizAnswering state) {
    final question = state.questions[state.index];
    return _QuizQuestionView(
      key: ValueKey('quiz_question_${state.index}'),
      question: question,
      questionIndex: state.index,
      totalQuestions: state.questions.length,
      // 綴り4択のヒントは中身が出題文と重なる（1段=発音、2段=訳）ので出さない。
      showHints: widget.learningSentence == null &&
          !question.isMeaningChoice &&
          !question.isSpellingChoice &&
          !question.isTip,
      onShowSentence: widget.onBackToLearningStart,
      onAnswer: (choiceIndex, hintLevel, reviewedSentence) async {
        _logConfirmationQuestionAnswered(question, choiceIndex);
        await ref.read(quizControllerProvider.notifier).answerQuestion(
              choiceIndex,
              hintLevel: hintLevel,
              reviewedSentence: reviewedSentence,
            );
      },
    );
  }

  Widget _buildShowResultState(BuildContext context, QuizShowResult state) {
    final question = state.questions[state.index];
    // 1問の学習クイズは従来どおり結果画面を使う。まとめクイズは、正解時は
    // テンポを優先してインライン表示、不正解時は既存の結果画面で復習する。
    // 並び替えは不正解でも同じ画面に正誤を重ねる（結果画面は4択前提）。
    // コツ問題も同じ画面に正誤と解説を重ねる（結果画面は例文の語の解説）。
    if (widget.learningSentence != null ||
        (!state.isCorrect && !question.isWordOrder && !question.isTip)) {
      return _QuizResultView(
        question: question,
        questionIndex: state.index,
        totalQuestions: state.questions.length,
        selectedIndex: state.selectedIndex,
        isCorrect: state.isCorrect,
        showExplanations: widget.learningSentence == null,
        learningNextLabel:
            widget.nextButtonLabel ?? L10n.of(context).learnNextSentence,
        onLearningNext: widget.onNextSentence,
        onNext: () {
          ref.read(quizControllerProvider.notifier).nextQuestion();
        },
      );
    }

    return _QuizQuestionView(
      key: ValueKey('quiz_question_${state.index}'),
      question: question,
      questionIndex: state.index,
      totalQuestions: state.questions.length,
      selectedIndex: state.selectedIndex,
      isCorrect: state.isCorrect,
      showHints: widget.learningSentence == null && !question.isTip,
      autoAdvanceCorrect: widget.learningSentence == null,
      onShowSentence: widget.onBackToLearningStart,
      onAnswer: null,
      onNext: () async {
        await ref.read(quizControllerProvider.notifier).nextQuestion();
      },
    );
  }

  Widget _buildSummaryState(BuildContext context, QuizSummary state) {
    final isConfirmationQuiz =
        widget.learningSentence != null && state.questions.length == 1;

    final isPerfect = state.totalCorrect == state.questions.length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppConfig.defaultPadding * 2),
      child: Column(
        children: [
          const SizedBox(height: 32),
          if (isPerfect)
            _CrackerCelebration(
              controller: _celebrationController,
              particles: _confettiParticles,
            )
          else if (isConfirmationQuiz)
            Icon(
              Icons.celebration,
              size: 64,
              color: Theme.of(context).colorScheme.primary,
            ),
          // まとめクイズの締めはスースーが出来に合わせてひとこと言う。
          if (!isConfirmationQuiz) ...[
            if (isPerfect) const SizedBox(height: 16),
            _SummaryMascot(
              correct: state.totalCorrect,
              total: state.questions.length,
              scoreGain: _summaryScoreGain(),
            ),
          ],
          const SizedBox(height: 24),
          if (widget.showVocabScoreTransition && _vocabBeforeQuiz != null) ...[
            _buildVocabTransitionCard(context, _vocabBeforeQuiz!),
            const SizedBox(height: 16),
          ],
          if (isConfirmationQuiz) ...[
            _buildConfirmationSummaryResult(
              context,
              question: state.questions.first,
              isCorrect: state.answers.first,
            ),
          ] else ...[
            // 各問題の結果一覧
            ...List.generate(state.questions.length, (i) {
              final q = state.questions[i];
              final ok = state.answers[i];
              final selectedIdx = i < state.selectedIndices.length
                  ? state.selectedIndices[i]
                  : -1;
              final tip = q.isTip ? tipQuizItemById(q.tipId) : null;
              final l10n = L10n.of(context);
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Card(
                  color: ok
                      ? Theme.of(context)
                          .colorScheme
                          .primaryContainer
                          .withValues(alpha: 0.3)
                      : Theme.of(context)
                          .colorScheme
                          .errorContainer
                          .withValues(alpha: 0.3),
                  child: ListTile(
                    leading: Icon(
                      ok ? Icons.check_circle : Icons.cancel,
                      color: ok
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context).colorScheme.error,
                    ),
                    // コツ問題は問いを出し、押すと出典のガイドの節を開く。
                    title: tip != null
                        ? Text(
                            tip.question(l10n),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 15),
                          )
                        : Text(
                            q.correctAnswer,
                            style: const TextStyle(fontSize: 18),
                          ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (tip != null)
                          Text(tipPromptLabel(l10n, tip.kind))
                        else if (q.correctAnswerMeaning.isNotEmpty)
                          Text(
                            q.correctAnswerMeaning,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      if (tip != null) {
                        openTipGuide(context, tip.guide);
                        return;
                      }
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        useSafeArea: true,
                        builder: (_) => DraggableScrollableSheet(
                          initialChildSize: 0.85,
                          minChildSize: 0.5,
                          maxChildSize: 0.95,
                          expand: false,
                          builder: (context, scrollController) =>
                              _QuizResultDetail(
                            question: q,
                            selectedIndex: selectedIdx,
                            isCorrect: ok,
                            showExplanations: widget.learningSentence == null,
                            scrollController: scrollController,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              );
            }),
          ],
          const SizedBox(height: 16),
          // 次の例文のテーマ表示／変更（課金導線）。
          //
          // 確認クイズ（learningSentence あり＝セットの途中）では出さない。
          // テーマの選択はまとめクイズの後に一本化した。途中で変えても、
          // そのセットの残りは同じテーマで作り終えているので効かない。
          if (widget.onNextSentence != null &&
              widget.learningSentence == null) ...[
            // 学習タブと同じ帯にする。まとめクイズを終えた直後は次のセットの
            // テーマを決める唯一の場面なので、チップだと小さすぎて素通りする。
            KeyedSubtree(
              child: const NextSentenceTopicLabel(
                paywallSource: 'quiz_next_topic',
                banner: true,
              ),
            ),
            const SizedBox(height: 12),
          ],
          // 「次へ」を主導線にする。確認クイズを終えた時点で1日が閉じて
          // しまい free の生成数が中央値1本で止まっていたため、幅いっぱいの
          // 主ボタンに引き上げ、「例文に戻る」は控えめな導線に下げた。
          // セットの最後だけはラベルが「まとめクイズへ」に変わる（呼び出し側）。
          if (widget.onBackToLearningStart != null) ...[
            // まとめクイズの手前だけ。出題範囲を先に見て、復習してから挑める。
            if (widget.onReviewRange != null) ...[
              TextButton.icon(
                key: const ValueKey('quiz_review_range_button'),
                onPressed: widget.onReviewRange,
                // 復習タブと同じ本のアイコン。押すとそのタブへ切り替わる。
                icon: const Icon(Icons.menu_book_outlined, size: 18),
                label: Text(L10n.of(context).learnReviewQuizRange),
              ),
              const SizedBox(height: 4),
            ],
            Builder(
              builder: (context) {
                final label = Text(
                  widget.nextButtonLabel ?? L10n.of(context).learnNextSentence,
                );
                const icon = Icon(Icons.arrow_forward);
                Future<void> onPressed() async {
                  if (widget.onNextSentence != null) {
                    unawaited(_clearVocabBeforeQuiz());
                    await widget.onNextSentence!();
                  }
                }

                return FilledButton.icon(
                  onPressed: onPressed,
                  icon: icon,
                  label: label,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    minimumSize: const Size.fromHeight(52),
                  ),
                );
              },
            ),
            const SizedBox(height: 4),
            TextButton.icon(
              onPressed: widget.onBackToLearningStart,
              icon: const Icon(Icons.arrow_back, size: 18),
              label: Text(L10n.of(context).quizBackToSentence),
            ),
          ] else ...[
            FilledButton.icon(
              onPressed: () async {
                if (widget.onNextSentence != null) {
                  unawaited(_clearVocabBeforeQuiz());
                  await widget.onNextSentence!();
                } else {
                  unawaited(_clearVocabBeforeQuiz());
                  ref.read(quizControllerProvider.notifier).reset();
                  Navigator.maybePop(context);
                }
              },
              icon: const Icon(Icons.arrow_forward),
              label: Text(
                widget.nextButtonLabel ?? L10n.of(context).learnNextSentence,
              ),
              // 幅は上の帯に揃える。内容幅のままだと、まとめクイズの締めに
              // 出る唯一の導線が画面の真ん中で小さく浮く。
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                minimumSize: const Size.fromHeight(56),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildConfirmationSummaryResult(
    BuildContext context, {
    required QuizQuestion question,
    required bool isCorrect,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          color: isCorrect
              ? colorScheme.primaryContainer
              : colorScheme.errorContainer,
          child: Padding(
            padding: const EdgeInsets.all(AppConfig.defaultPadding),
            child: Row(
              children: [
                Icon(
                  isCorrect ? Icons.check_circle : Icons.cancel,
                  color: isCorrect ? colorScheme.primary : colorScheme.error,
                  size: 32,
                ),
                const SizedBox(width: 12),
                Text(
                  isCorrect
                      ? L10n.of(context).quizCorrect
                      : L10n.of(context).quizIncorrect,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color:
                            isCorrect ? colorScheme.primary : colorScheme.error,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (question.isMeaningChoice && !isCorrect)
          _MeaningQuizIncorrectReview(question: question)
        else ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppConfig.defaultPadding * 1.5),
              child: _QuizAnswerWordRow(
                question: question,
                analyticsSource: 'quiz_summary_confirmation',
                showSentenceContext: false,
              ),
            ),
          ),
          // 正解でも対象語の解説は読ませる。意味4択は語の理解が目的なので、
          // 当たった＝分かったとは限らない。
          if (question.isMeaningChoice)
            _MeaningWordExplanationCard(question: question),
        ],
      ],
    );
  }

  /// 結果画面のスコアの伸び（_buildVocabTransitionCard と同じ数え方）。
  /// スコアの欄を出さない画面や、まだ値が無いときは null。
  int? _summaryScoreGain() {
    final before = _vocabBeforeQuiz;
    if (!widget.showVocabScoreTransition || before == null) return null;
    final vocab = ref.watch(vocabStatsProvider).valueOrNull;
    if (vocab == null) return null;
    final scores = summaryQuizVocabScores(
      savedBefore: before,
      vocab: vocab.estimatedVocab,
      isPremium: ref.watch(effectivePremiumProvider),
    );
    return scores.after - scores.before;
  }

  Widget _buildVocabTransitionCard(BuildContext context, int before) {
    final vocabAsync = ref.watch(vocabStatsProvider);
    // 体験中はサーバー側も語彙上限を外しているので、表示も合わせる。
    final isPremium = ref.watch(effectivePremiumProvider);
    return vocabAsync.when(
      data: (vocab) {
        final scores = summaryQuizVocabScores(
          savedBefore: before,
          vocab: vocab.estimatedVocab,
          isPremium: isPremium,
        );
        final after = scores.after;
        final displayBefore = scores.before;
        final diff = after - displayBefore;
        // free が上限に張り付いていれば、全画面のシートで先が premium だと見せる
        // （間隔は VocabCapSheet.reshowInterval）。下の小さな1行はそのまま残す。
        // 「このクイズで届いた回」に限らないのは、スコアが例文の生成でも動き、
        // 結果画面では既に100のことが多いため。語彙テストで上限を超えていた人は
        // テスト版を出す。
        final testedOverCap = VocabCapSheet.isTestedOverCap(vocab.testedVocab);
        final atCap = after >= freeVocabScoreLimit;
        if (!isPremium && !_vocabCapSheetChecked && atCap) {
          _vocabCapSheetChecked = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              unawaited(VocabCapSheet.showIfDue(context,
                  testedVocab: testedOverCap ? vocab.testedVocab : 0));
            }
          });
        }
        return Card(
          color:
              diff > 0 ? Theme.of(context).colorScheme.primaryContainer : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
            child: Column(
              children: [
                if (diff > 0) ...[
                  _VocabScoreIncreaseHeader(diff: diff),
                  const SizedBox(height: 12),
                ] else ...[
                  Text(
                    L10n.of(context).vocabScore,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 12),
                ],
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      L10n.of(context).vocabWords(displayBefore),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Icon(
                        Icons.arrow_forward,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      L10n.of(context).vocabWords(after),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
                if (diff < 0) ...[
                  const SizedBox(height: 6),
                  Text(
                    L10n.of(context).vocabWordsDelta('$diff'),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                ],
                if (!isPremium && after >= 100) ...[
                  const SizedBox(height: 12),
                  const Divider(),
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: () => PaywallScreen.show(
                      context,
                      source: 'quiz_vocab_cap_banner',
                    ),
                    borderRadius: BorderRadius.circular(8),
                    child: Row(
                      children: [
                        Icon(
                          Icons.celebration,
                          color: Theme.of(context).colorScheme.primary,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                L10n.of(context).vocabScoreCapped,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              Text(
                                L10n.of(context).vocabScorePremiumPitch,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.arrow_forward_ios,
                          size: 14,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
      loading: () => Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              const SizedBox(width: 12),
              Text(
                L10n.of(context).vocabScoreCalculating,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
            ],
          ),
        ),
      ),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}

class _VocabScoreIncreaseHeader extends StatefulWidget {
  final int diff;

  const _VocabScoreIncreaseHeader({required this.diff});

  @override
  State<_VocabScoreIncreaseHeader> createState() =>
      _VocabScoreIncreaseHeaderState();
}

class _VocabScoreIncreaseHeaderState extends State<_VocabScoreIncreaseHeader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _sparkleProgress;
  late final Animation<double> _badgeScale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..forward();
    unawaited(SystemSound.play(SystemSoundType.click));
    _sparkleProgress = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _badgeScale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.92, end: 1.08)
            .chain(CurveTween(curve: Curves.easeOutBack)),
        weight: 55,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.08, end: 1.0)
            .chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 45,
      ),
    ]).animate(_controller);
  }

  @override
  void didUpdateWidget(_VocabScoreIncreaseHeader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.diff != widget.diff) {
      _controller.forward(from: 0);
      unawaited(SystemSound.play(SystemSoundType.click));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final primary = colorScheme.primary;
    final onContainer = colorScheme.onPrimaryContainer;

    return SizedBox(
      height: 104,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _VocabSparklePainter(
                    progress: _sparkleProgress.value,
                    color: primary,
                  ),
                ),
              ),
              Transform.scale(
                scale: _badgeScale.value,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                  decoration: BoxDecoration(
                    color: colorScheme.surface.withValues(alpha: 0.62),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: primary.withValues(alpha: 0.22),
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TweenAnimationBuilder<int>(
                        tween: IntTween(begin: 0, end: widget.diff),
                        duration: const Duration(milliseconds: 850),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, _) {
                          return Text(
                            L10n.of(context).vocabWordsDelta('+$value'),
                            style: Theme.of(context)
                                .textTheme
                                .displaySmall
                                ?.copyWith(
                                  color: primary,
                                  fontWeight: FontWeight.bold,
                                ),
                          );
                        },
                      ),
                      const SizedBox(height: 4),
                      Text(
                        L10n.of(context).vocabScoreUp,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: onContainer,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _VocabSparklePainter extends CustomPainter {
  final double progress;
  final Color color;

  const _VocabSparklePainter({
    required this.progress,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    final sparkles = [
      (const Offset(0.14, 0.34), 5.0, 0.00),
      (const Offset(0.24, 0.72), 3.5, 0.18),
      (const Offset(0.76, 0.28), 4.5, 0.10),
      (const Offset(0.86, 0.66), 3.8, 0.26),
      (const Offset(0.50, 0.16), 3.2, 0.34),
    ];

    for (final sparkle in sparkles) {
      final localProgress =
          ((progress - sparkle.$3) / (1 - sparkle.$3)).clamp(0.0, 1.0);
      if (localProgress <= 0) continue;

      final opacity = math.sin(localProgress * math.pi).clamp(0.0, 1.0);
      final center = Offset(
        size.width * sparkle.$1.dx,
        size.height * sparkle.$1.dy,
      );
      final radius = sparkle.$2 * (0.7 + localProgress * 0.55);
      paint.color = color.withValues(alpha: opacity * 0.72);
      _drawSparkle(canvas, paint, center, radius);
    }
  }

  void _drawSparkle(Canvas canvas, Paint paint, Offset center, double radius) {
    final path = Path();
    for (var i = 0; i < 8; i++) {
      final angle = -math.pi / 2 + i * math.pi / 4;
      final r = i.isEven ? radius : radius * 0.38;
      final point = center + Offset(math.cos(angle) * r, math.sin(angle) * r);
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_VocabSparklePainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}

class _CrackerCelebration extends StatelessWidget {
  final AnimationController controller;
  final List<_ConfettiParticle> particles;

  const _CrackerCelebration({
    required this.controller,
    required this.particles,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      width: 132,
      height: 112,
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, child) {
          final burst = Curves.easeOutCubic.transform(controller.value);
          final pop = Curves.elasticOut.transform(
            controller.value.clamp(0.0, 0.72) / 0.72,
          );

          return Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: const Size(132, 112),
                painter: _ConfettiPainter(
                  particles: particles,
                  progress: burst,
                ),
              ),
              Transform.rotate(
                angle: -0.45 + math.sin(controller.value * math.pi * 2) * 0.06,
                child: Transform.scale(
                  scale: 0.72 + pop * 0.28,
                  child: Icon(
                    Icons.celebration,
                    size: 64,
                    color: colorScheme.primary,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ConfettiParticle {
  final double dx;
  final double dy;
  final Color color;
  final double size;
  final double rotation;

  const _ConfettiParticle({
    required this.dx,
    required this.dy,
    required this.color,
    required this.size,
    required this.rotation,
  });
}

class _ConfettiPainter extends CustomPainter {
  final List<_ConfettiParticle> particles;
  final double progress;

  const _ConfettiPainter({
    required this.particles,
    required this.progress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final origin = Offset(size.width / 2 - 10, size.height / 2 + 12);
    final opacity = (1.0 - progress).clamp(0.0, 1.0);

    for (final particle in particles) {
      final fall = 26 * progress * progress;
      final offset = origin +
          Offset(
            particle.dx * progress,
            particle.dy * progress + fall,
          );
      final paint = Paint()
        ..color = particle.color.withValues(alpha: opacity)
        ..style = PaintingStyle.fill;

      canvas.save();
      canvas.translate(offset.dx, offset.dy);
      canvas.rotate(particle.rotation + progress * math.pi * 1.8);
      final rect = Rect.fromCenter(
        center: Offset.zero,
        width: particle.size * 0.8,
        height: particle.size * 1.8,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(1)),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

// ==================== 出題ビュー ====================

class _QuizQuestionView extends ConsumerStatefulWidget {
  final QuizQuestion question;
  final int questionIndex;
  final int totalQuestions;
  final VoidCallback? onShowSentence;
  final Future<void> Function(
    int choiceIndex,
    int hintLevel,
    bool reviewedSentence,
  )? onAnswer;
  final int? selectedIndex;
  final bool? isCorrect;
  final Future<void> Function()? onNext;

  /// ヒント（発音→訳文の2段階）を出すか。
  ///
  /// 5問テストだけ true。例文を読んだ直後に解く確認クイズにヒントは要らない
  /// （あちらは例文へ戻れば済む）。
  final bool showHints;
  final bool autoAdvanceCorrect;

  const _QuizQuestionView({
    super.key,
    required this.question,
    required this.questionIndex,
    required this.totalQuestions,
    this.onShowSentence,
    required this.onAnswer,
    this.selectedIndex,
    this.isCorrect,
    this.onNext,
    this.showHints = true,
    this.autoAdvanceCorrect = false,
  });

  @override
  ConsumerState<_QuizQuestionView> createState() => _QuizQuestionViewState();
}

class _QuizQuestionViewState extends ConsumerState<_QuizQuestionView>
    with WidgetsBindingObserver {
  /// 開いたヒントの段（0=未使用 / 1=発音 / 2=訳文）。回答と一緒に送り、
  /// サーバー側のUVMがαの重みに使う。
  int _hintLevel = 0;
  bool _reviewedSentence = false;
  bool _isSubmitting = false;
  bool _isContinuing = false;

  /// 並び替えで置いたタイル（choices の添字を置いた順）。
  List<int> _placed = [];
  Timer? _autoAdvanceTimer;
  int _autoAdvanceGeneration = 0;

  bool get _hasResult =>
      widget.selectedIndex != null && widget.isCorrect != null;

  /// コツ問題の出典。コツ問題でなければ null。
  TipQuizItem? get _tip =>
      widget.question.isTip ? tipQuizItemById(widget.question.tipId) : null;

  TipChoice? _tipChoice(BuildContext context, int index) {
    final tip = _tip;
    if (tip == null) return null;
    final choices = tip.choices(L10n.of(context));
    final i = int.tryParse(widget.question.choices[index]) ?? -1;
    return i >= 0 && i < choices.length ? choices[i] : null;
  }

  bool get _canAutoAdvance =>
      _hasResult &&
      widget.isCorrect == true &&
      // 解説を出す回は自分で読み終えてから進む。1.2秒で流すなら出す意味がない。
      widget.question.explanation.trim().isEmpty &&
      // コツ問題は解説（ガイドの本文）を読ませるのが目的。
      !widget.question.isTip &&
      widget.autoAdvanceCorrect &&
      widget.questionIndex + 1 < widget.totalQuestions &&
      widget.onNext != null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scheduleAutoAdvanceIfNeeded();
  }

  @override
  void didUpdateWidget(_QuizQuestionView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.questionIndex != widget.questionIndex) {
      _hintLevel = 0;
      _reviewedSentence = false;
      _isSubmitting = false;
      _isContinuing = false;
      _placed = [];
    }
    final resultChanged = oldWidget.questionIndex != widget.questionIndex ||
        oldWidget.selectedIndex != widget.selectedIndex ||
        oldWidget.isCorrect != widget.isCorrect;
    if (resultChanged) {
      _scheduleAutoAdvanceIfNeeded();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      _cancelAutoAdvance();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cancelAutoAdvance();
    super.dispose();
  }

  void _scheduleAutoAdvanceIfNeeded() {
    _cancelAutoAdvance();
    if (!_canAutoAdvance) return;

    final generation = ++_autoAdvanceGeneration;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || generation != _autoAdvanceGeneration) return;
      if (MediaQuery.of(context).accessibleNavigation) return;
      _autoAdvanceTimer = Timer(
        _correctAnswerAutoAdvanceDelay,
        () => unawaited(_continueToNext()),
      );
    });
  }

  void _cancelAutoAdvance() {
    _autoAdvanceGeneration++;
    _autoAdvanceTimer?.cancel();
    _autoAdvanceTimer = null;
  }

  Future<void> _submitAnswer(int choiceIndex) async {
    final onAnswer = widget.onAnswer;
    if (_isSubmitting || _hasResult || onAnswer == null) return;

    setState(() => _isSubmitting = true);
    // 並び替えで読みを最初から見せた回は、発音ヒントを開いたのと同じ扱い。
    final hintLevel = widget.question.isWordOrder &&
            widget.question.wordOrderShowPronunciation
        ? math.max(_hintLevel, 1)
        : _hintLevel;
    try {
      await onAnswer(choiceIndex, hintLevel, _reviewedSentence);
    } finally {
      if (mounted && !_hasResult) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  Future<void> _continueToNext() async {
    final onNext = widget.onNext;
    if (_isContinuing || !_hasResult || onNext == null) return;

    _cancelAutoAdvance();
    setState(() => _isContinuing = true);
    try {
      await onNext();
    } finally {
      if (mounted && _hasResult) {
        setState(() => _isContinuing = false);
      }
    }
  }

  Future<void> _showSentenceDetail(ThaiSentence sentence) async {
    setState(() => _reviewedSentence = true);
    await Navigator.of(context).push(
      MaterialPageRoute(
        settings: const RouteSettings(name: DetailScreen.routeName),
        builder: (_) => DetailScreen(
          sentence: sentence,
          source: 'quiz_review_button',
        ),
      ),
    );
  }

  /// 正誤と正解語の要約。本文の流れの中に置く。
  ///
  /// 下端に貼り付けると、続く解説まで読み切れない。下端はボタンだけに残す。
  Widget _buildFeedbackBox(BuildContext context) {
    final l10n = L10n.of(context);
    final isCorrect = widget.isCorrect!;
    final accent = isCorrect ? AppColors.jade : AppColors.vermilion;
    final meaning = widget.question.correctAnswerMeaning.trim();
    final pronunciation = widget.question.pronunciation.trim();
    final answerDetails = [
      widget.question.correctAnswer,
      if (meaning.isNotEmpty)
        meaning
      else if (pronunciation.isNotEmpty)
        pronunciation,
    ].join(' · ');
    final resultLabel = isCorrect ? l10n.quizCorrect : l10n.quizIncorrect;
    final tip = _tip;
    // 読ませたいのは「なぜその語なのか」。解説が無い問題だけ、正解語と意味で
    // 埋め合わせる。コツ問題の解説はガイドの本文。
    final explanation = tip != null
        ? tip.explanation(l10n).trim()
        : widget.question.explanation.trim();
    final body = explanation.isNotEmpty
        ? explanation
        : tip != null
            ? tip.choices(l10n).first.text
            : answerDetails;
    return Semantics(
      key: const ValueKey('quiz_inline_feedback'),
      container: true,
      liveRegion: true,
      // 中の表示は読ませず、ここで1文にまとめて読む。スースーのセリフも含める。
      label: [
        resultLabel,
        _QuizMascotReaction.lineFor(context, isCorrect),
        body
      ].whereType<String>().join(' '),
      child: ExcludeSemantics(
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppConfig.defaultPadding),
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(AppConfig.cardBorderRadius),
            border: Border.all(color: accent.withValues(alpha: 0.35)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    isCorrect ? Icons.check_rounded : Icons.close_rounded,
                    size: 18,
                    color: accent,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    resultLabel,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: accent,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: _QuizMascotReaction(isCorrect: isCorrect)),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                body,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 下端の固定バー。左は例文へ戻る導線、右は先へ進む導線。
  Widget? _buildActionBar(BuildContext context) {
    final l10n = L10n.of(context);
    final showCheck = widget.onShowSentence != null;
    final showNext = _hasResult && widget.onNext != null;
    if (!showCheck && !showNext) return null;
    final nextLabel = widget.questionIndex + 1 >= widget.totalQuestions
        ? l10n.quizSeeResults
        : l10n.quizNextQuestion;
    return _QuizActionBar(
      children: [
        if (showCheck)
          Expanded(
            child: OutlinedButton(
              onPressed: widget.onShowSentence,
              child: Text(l10n.quizCheckSentence),
            ),
          ),
        if (showCheck && showNext) const SizedBox(width: 12),
        if (showNext)
          Expanded(
            child: FilledButton(
              key: const ValueKey('quiz_next_button'),
              onPressed: _isContinuing ? null : _continueToNext,
              child: _isContinuing
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(nextLabel),
            ),
          ),
      ],
    );
  }

  /// 穴埋め例文のカード。ヒントで開く発音と訳文もこの中に積む。
  Widget _buildSentenceCard(BuildContext context) {
    final tip = _tip;
    if (tip != null) return _TipQuestionHeader(item: tip);
    final theme = Theme.of(context);
    final question = widget.question;
    final hasPronunciation = question.sentencePronunciation.isNotEmpty;
    final hasTranslation = question.japaneseTranslation.isNotEmpty;
    // タイ文字の大きさは本文の見出し系より一段上げる。声調記号と母音記号が
    // 上下に付くので、日本語と同じ級数だと潰れて読めない。
    final base = (theme.textTheme.headlineMedium ?? const TextStyle()).copyWith(
      fontSize: 28,
      fontWeight: FontWeight.w500,
      height: 1.6,
    );
    final blankedPronunciation = question.blankSentencePronunciation.isNotEmpty
        ? question.blankSentencePronunciation
        : question.pronunciation.isNotEmpty
            ? question.sentencePronunciation
                .replaceFirst(question.pronunciation, '___')
            : '';
    final showPronunciation = widget.showHints &&
        _hintLevel >= 1 &&
        hasPronunciation &&
        blankedPronunciation.isNotEmpty &&
        blankedPronunciation != question.sentencePronunciation;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (question.isSpellingChoice) ...[
              // 出題文は読みと意味。タイ文字は選択肢にしか出さない。
              Text(
                question.pronunciation,
                key: const ValueKey('quiz_spelling_pronunciation'),
                style: base,
              ),
              if (question.correctAnswerMeaning.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  question.correctAnswerMeaning,
                  key: const ValueKey('quiz_spelling_meaning'),
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ] else if (question.isMeaningChoice) ...[
              Text(
                question.correctAnswer,
                key: const ValueKey('quiz_meaning_word'),
                style: base,
              ),
              // 意味4択のローマ字はヒントにしない。読めない語は意味も思い出せず、
              // 出題そのものが成立しないため常に添える。
              if (question.pronunciation.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  question.pronunciation,
                  key: const ValueKey('quiz_meaning_word_pronunciation'),
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ] else
              Text.rich(buildQuizBlankSpan(question.blankText, base)),
            if (showPronunciation) ...[
              const SizedBox(height: 10),
              Text(
                blankedPronunciation,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontStyle: FontStyle.italic,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            if (widget.showHints && _hintLevel >= 2 && hasTranslation) ...[
              const SizedBox(height: 8),
              Text(
                question.japaneseTranslation,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// 選択肢1つ。タイ語とローマ字読みを1行に並べ、右端に正誤を出す。
  /// 並び替えで読みを見せるか。入門用の対象者は最初から、それ以外はヒント1段から。
  bool get _showWordOrderPronunciation =>
      widget.question.wordOrderShowPronunciation ||
      (widget.showHints && _hintLevel >= 1);

  /// 枠に並んでいるタイル。回答後は回答履歴から戻す。
  List<int> get _wordOrderShown => _hasResult
      ? QuizQuestion.decodeWordOrder(
              widget.selectedIndex!, widget.question.choices.length) ??
          const []
      : _placed;

  /// タイル1枚。読みは見せる段になってから下に添える。
  Widget _buildWordOrderTile(
    BuildContext context,
    int index, {
    VoidCallback? onTap,
    Color? accent,
    Key? key,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final question = widget.question;
    final pronunciation = index < question.choicePronunciations.length
        ? question.choicePronunciations[index]
        : '';
    return Material(
      key: key,
      color: accent?.withValues(alpha: 0.08) ?? colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConfig.cardBorderRadius),
        side: BorderSide(
          color: accent ?? colorScheme.outlineVariant,
          width: accent != null ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConfig.cardBorderRadius),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                question.choices[index],
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w500,
                  color: accent ?? colorScheme.onSurface,
                ),
              ),
              if (_showWordOrderPronunciation && pronunciation.isNotEmpty)
                Text(
                  pronunciation,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontStyle: FontStyle.italic,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// 並び替えの例文カード。枠の外はそのまま見せ、枠には置いた順にタイルを積む。
  /// 置いたタイルを押すと手元へ戻す。回答後は位置ごとに正誤の色を付ける。
  Widget _buildWordOrderCard(BuildContext context) {
    final theme = Theme.of(context);
    final question = widget.question;
    final shown = _wordOrderShown;
    final base = (theme.textTheme.headlineMedium ?? const TextStyle()).copyWith(
      fontSize: 28,
      fontWeight: FontWeight.w500,
      height: 1.6,
    );
    final locked = _isSubmitting || _hasResult;
    final pronunciation = question.blankSentencePronunciation;

    Widget slot(int position) {
      if (position >= shown.length) {
        // 空の枠は金の下線。穴埋めの空欄と同じ見た目にそろえる。
        return Container(
          width: 56,
          height: 44,
          decoration: const BoxDecoration(
            border: Border(
              bottom: BorderSide(color: AppColors.gold, width: 2.5),
            ),
          ),
        );
      }
      final index = shown[position];
      Color? accent;
      if (_hasResult) {
        accent = position < question.wordOrderAnswer.length &&
                question.choices[index] == question.wordOrderAnswer[position]
            ? AppColors.jade
            : AppColors.vermilion;
      }
      return _buildWordOrderTile(
        context,
        index,
        key: ValueKey('quiz_word_order_slot_$position'),
        accent: accent,
        onTap: locked ? null : () => setState(() => _placed.remove(index)),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (question.wordOrderPrefix.isNotEmpty)
                  Text(question.wordOrderPrefix, style: base),
                for (var i = 0; i < question.choices.length; i++) slot(i),
                if (question.wordOrderSuffix.isNotEmpty)
                  Text(question.wordOrderSuffix, style: base),
              ],
            ),
            if (_showWordOrderPronunciation &&
                pronunciation.replaceAll('___', '').trim().isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                pronunciation,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontStyle: FontStyle.italic,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            if (widget.showHints &&
                _hintLevel >= 2 &&
                question.japaneseTranslation.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                question.japaneseTranslation,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// 手元のタイルと答え合わせボタン。置いたタイルの場所は空けたまま残し、
  /// 残りのタイルの位置がずれないようにする。
  Widget _buildWordOrderPool(BuildContext context) {
    final l10n = L10n.of(context);
    final question = widget.question;
    final locked = _isSubmitting || _hasResult;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            for (var i = 0; i < question.choices.length; i++)
              Visibility(
                visible: !_placed.contains(i),
                maintainSize: true,
                maintainAnimation: true,
                maintainState: true,
                child: _buildWordOrderTile(
                  context,
                  i,
                  key: ValueKey('quiz_word_order_tile_$i'),
                  onTap: locked || _placed.contains(i)
                      ? null
                      : () => setState(() => _placed.add(i)),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        FilledButton(
          key: const ValueKey('quiz_word_order_check'),
          onPressed: locked || _placed.length != question.choices.length
              ? null
              : () => _submitAnswer(QuizQuestion.encodeWordOrder(_placed)),
          child: Text(l10n.quizWordOrderCheck),
        ),
      ],
    );
  }

  Widget _buildChoiceTile(BuildContext context, int index) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final question = widget.question;
    // コツ問題の choices は出典の選択肢の添字。文言は今の言語で引く。
    final tipChoice = _tipChoice(context, index);
    final choicePronunciation = tipChoice != null
        ? tipChoice.reading
        : index < question.choicePronunciations.length
            ? question.choicePronunciations[index]
            : '';
    final showChoicePronunciation = choicePronunciation.isNotEmpty &&
        (tipChoice != null || (widget.showHints && _hintLevel >= 1));
    // 日本語などの文の選択肢は長いので、横幅いっぱいに折り返す。
    final isTextChoice = tipChoice != null && tipChoice.reading.isEmpty;
    final isSelected = _hasResult && widget.selectedIndex == index;
    final isCorrectChoice =
        _hasResult && question.choices[index] == question.correctChoice;
    final isWrongSelection = isSelected && widget.isCorrect == false;

    // 正誤は緑と朱で示す。深藍で塗ると「選んだ」ことしか伝わらず、
    // 合っていたのかが読み取れない。
    Color? accent;
    IconData? resultIcon;
    if (isCorrectChoice) {
      accent = AppColors.jade;
      resultIcon = Icons.check_rounded;
    } else if (isWrongSelection) {
      accent = AppColors.vermilion;
      resultIcon = Icons.close_rounded;
    }
    // 回答後、関わらなかった選択肢は沈める。同じ濃さで残ると、どれが答えか
    // 目が迷う。
    final isDimmed = _hasResult && accent == null;
    final foreground = accent ??
        (isDimmed
            ? colorScheme.onSurfaceVariant.withValues(alpha: 0.6)
            : colorScheme.onSurface);

    final answerLocked = _isSubmitting || _hasResult;
    return ElevatedButton(
      key: ValueKey('quiz_choice_$index'),
      onPressed: answerLocked ? null : () => _submitAnswer(index),
      style: ElevatedButton.styleFrom(
        // 未回答の選択肢は白い面＋罫線。塗り潰すと4つ並んだときに画面が
        // 重くなり、タイ文字も読みにくくなる。
        elevation: 0,
        alignment: Alignment.centerLeft,
        backgroundColor: accent?.withValues(alpha: 0.08) ?? colorScheme.surface,
        disabledBackgroundColor:
            accent?.withValues(alpha: 0.08) ?? colorScheme.surface,
        foregroundColor: foreground,
        disabledForegroundColor: foreground,
        side: BorderSide(
          color: accent ?? colorScheme.outlineVariant,
          width: accent != null ? 1.5 : 1,
        ),
        minimumSize: const Size.fromHeight(58),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConfig.cardBorderRadius),
        ),
      ),
      child: Row(
        children: [
          (isTextChoice ? Expanded.new : Flexible.new)(
            child: Text(
              tipChoice?.text ?? question.choices[index],
              // タイ文字は太字にすると声調記号と頭のループが潰れるので w500 まで。
              style: TextStyle(
                fontSize: question.isMeaningChoice || isTextChoice ? 18 : 24,
                fontWeight: FontWeight.w500,
                color: foreground,
              ),
            ),
          ),
          if (showChoicePronunciation) ...[
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                choicePronunciation,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontStyle: FontStyle.italic,
                  color: colorScheme.onSurfaceVariant
                      .withValues(alpha: isDimmed ? 0.6 : 1),
                ),
              ),
            ),
          ],
          if (!isTextChoice) const Spacer(),
          if (resultIcon != null) ...[
            const SizedBox(width: 8),
            Icon(
              resultIcon,
              color: accent,
              semanticLabel: isWrongSelection
                  ? L10n.of(context).quizIncorrect
                  : L10n.of(context).quizCorrect,
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final theme = Theme.of(context);
    final question = widget.question;
    // ヒントは 1=発音 / 2=訳文 の2段階。片方しか無い例文でも段階の意味は
    // 変えず、使える段階だけを順に開示する（UVMのα倍率が段階に対応する）。
    // 並び替えの発音はタイルの読み。最初から見せる対象者には訳の1段だけ。
    final availableHintLevels = question.isWordOrder
        ? <int>[
            if (!question.wordOrderShowPronunciation &&
                question.choicePronunciations.any((p) => p.isNotEmpty))
              1,
            if (question.japaneseTranslation.isNotEmpty) 2,
          ]
        : <int>[
            if (question.sentencePronunciation.isNotEmpty) 1,
            if (question.japaneseTranslation.isNotEmpty) 2,
          ];
    final nextHintLevel = availableHintLevels.firstWhere(
      (level) => level > _hintLevel,
      orElse: () => 0,
    );
    final sentenceDetail = question.sentenceDetail;
    final canReviewSentence = widget.totalQuestions > 1 &&
        sentenceDetail != null &&
        !question.isMeaningChoice &&
        // 例文には正解の綴り・並びがそのまま入っているので戻せない。
        !question.isSpellingChoice &&
        !question.isWordOrder;
    final actionBar = _buildActionBar(context);

    return Listener(
      onPointerDown: (_) {
        if (_autoAdvanceTimer != null) _cancelAutoAdvance();
      },
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                  AppConfig.screenPadding, 16, AppConfig.screenPadding, 20),
              child: KeyedSubtree(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      _tip != null
                          ? tipPromptLabel(l10n, _tip!.kind)
                          : question.isMeaningChoice
                              ? l10n.quizMeaningPrompt
                              : question.isSpellingChoice
                                  ? l10n.quizSpellingPrompt
                                  : question.isWordOrder
                                      ? l10n.quizWordOrderPrompt
                                      : l10n.quizPrompt,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (question.isWordOrder) ...[
                      _buildWordOrderCard(context),
                      const SizedBox(height: 16),
                      if (!_hasResult) ...[
                        _buildWordOrderPool(context),
                        const SizedBox(height: 12),
                      ],
                    ] else ...[
                      _buildSentenceCard(context),
                      const SizedBox(height: 16),
                      ...List.generate(
                        question.choices.length,
                        (i) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _buildChoiceTile(context, i),
                        ),
                      ),
                    ],
                    if (_hasResult) ...[
                      const SizedBox(height: 4),
                      _buildFeedbackBox(context),
                      if (question.isWordOrder) const _WordOrderGuideButton(),
                      if (_tip != null) _TipGuideButton(link: _tip!.guide),
                      // 押すと上の Listener が自動で次へ進むのを止める。
                      if (widget.showHints)
                        _SentenceDetailLink(
                          question: question,
                          source: 'quiz_inline_result',
                        ),
                    ],
                    if (!_hasResult &&
                        widget.showHints &&
                        availableHintLevels.isNotEmpty)
                      // 全段階を出し切ってもボタンは不活性のまま残す。消すと
                      // 4択の位置がずれ、使い切ったことも伝わらない。
                      KeyedSubtree(
                        child: TextButton.icon(
                          key: const ValueKey('quiz_hint_button'),
                          onPressed: nextHintLevel == 0
                              ? null
                              : () =>
                                  setState(() => _hintLevel = nextHintLevel),
                          icon: const Icon(Icons.lightbulb_outline, size: 20),
                          label: Text(switch (nextHintLevel) {
                            1 => l10n.quizHintPronunciation,
                            2 => l10n.quizHintTranslation,
                            _ => l10n.quizHintShown,
                          }),
                        ),
                      ),
                    if (!_hasResult && canReviewSentence)
                      TextButton(
                        onPressed: () => _showSentenceDetail(sentenceDetail),
                        child: Text(
                          _reviewedSentence
                              ? l10n.quizSentenceReviewed
                              : l10n.quizReviewSentence,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          if (actionBar != null) actionBar,
        ],
      ),
    );
  }
}

// ==================== 結果表示ビュー ====================

class _QuizAnswerWordRow extends ConsumerWidget {
  final QuizQuestion question;
  final String analyticsSource;
  final bool showSentenceContext;
  final bool showCorrectAnswerLabel;

  /// 正解語を大きく出すか。綴りの分解では、タイ文字の形そのものを
  /// 見せたいので大きくする。
  final bool largeWord;

  const _QuizAnswerWordRow({
    required this.question,
    required this.analyticsSource,
    this.showSentenceContext = true,
    this.showCorrectAnswerLabel = false,
    this.largeWord = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showSentenceContext) ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Flexible(
                child: Text(
                  question.thaiText,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w500,
                        height: 1.45,
                      ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon:
                    Icon(Icons.volume_up, size: 20, color: colorScheme.primary),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () {
                  unawaited(
                    ref.read(analyticsServiceProvider).logPlayTts(
                          contentType: 'sentence',
                          text: question.thaiText,
                          sentenceId: question.sentenceId,
                          source: analyticsSource,
                        ),
                  );
                  ref.read(ttsServiceProvider).speak(question.thaiText);
                },
                tooltip: L10n.of(context).quizPlaySentence,
              ),
            ],
          ),
          if (question.sentencePronunciation.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              question.sentencePronunciation,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
          if (question.japaneseTranslation.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              question.japaneseTranslation,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
          const Divider(height: 28),
        ],
        Row(
          children: [
            Flexible(
              child: Text(
                showCorrectAnswerLabel
                    ? L10n.of(context).quizCorrectAnswer(
                        question.correctAnswer,
                      )
                    : question.correctAnswer,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: colorScheme.primary,
                      // タイ文字は太字にすると声調記号と頭のループが潰れる。
                      fontWeight: largeWord ? FontWeight.w500 : FontWeight.w600,
                      fontSize: largeWord ? 40 : null,
                      height: largeWord ? 1.3 : null,
                    ),
              ),
            ),
            SizedBox(width: largeWord ? 12 : 8),
            IconButton(
              icon: Icon(Icons.volume_up,
                  size: largeWord ? 24 : 20, color: colorScheme.primary),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              onPressed: () {
                unawaited(
                  ref.read(analyticsServiceProvider).logPlayTts(
                        contentType: 'word',
                        text: question.correctAnswer,
                        sentenceId: question.sentenceId,
                        source: analyticsSource,
                      ),
                );
                ref.read(ttsServiceProvider).speak(question.correctAnswer);
              },
              tooltip: L10n.of(context).quizPlayWord,
            ),
          ],
        ),
        if (question.correctAnswerMeaning.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            question.correctAnswerMeaning,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
          ),
        ],
        if (question.pronunciation.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            question.pronunciation,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
          ),
        ],
      ],
    );
  }
}

bool _hasQuizExplanationContent(QuizQuestion question) {
  return question.explanation.trim().isNotEmpty ||
      question.dummyReasons.any((reason) => reason.trim().isNotEmpty);
}

class _QuizExplanationSection extends StatelessWidget {
  final QuizQuestion question;

  const _QuizExplanationSection({required this.question});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final hasCorrectReason = question.explanation.trim().isNotEmpty;
    final hasIncorrectReasons =
        question.dummyReasons.any((reason) => reason.trim().isNotEmpty);

    if (!hasCorrectReason && !hasIncorrectReasons) {
      return const SizedBox.shrink();
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConfig.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (hasCorrectReason) ...[
              _QuizReasonHeader(
                icon: Icons.check_circle,
                label: L10n.of(context).quizWhyCorrect,
                color: colorScheme.primary,
              ),
              const SizedBox(height: 8),
              Text(
                question.explanation,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
            if (hasCorrectReason && hasIncorrectReasons)
              const SizedBox(height: 16),
            if (hasIncorrectReasons) ...[
              _QuizReasonHeader(
                icon: Icons.cancel,
                label: L10n.of(context).quizWhyIncorrect,
                color: colorScheme.error,
              ),
              const SizedBox(height: 8),
              ..._buildIncorrectReasonRows(context),
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _buildIncorrectReasonRows(BuildContext context) {
    final rows = <Widget>[];

    for (var i = 0; i < question.dummyReasons.length; i++) {
      final reason = question.dummyReasons[i].trim();
      if (reason.isEmpty) {
        continue;
      }

      rows.add(
        Padding(
          padding: EdgeInsets.only(
            bottom: i == question.dummyReasons.length - 1 ? 0 : 8,
          ),
          child: Text(
            reason,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      );
    }

    return rows;
  }
}

/// 正誤の欄の右に置くスースー（正解は喜ぶ、不正解はがっかり）とセリフ。
/// セリフは日本語しか無いので、ja 以外は絵だけ。
class _QuizMascotReaction extends StatelessWidget {
  const _QuizMascotReaction({required this.isCorrect});

  final bool isCorrect;

  /// 出すセリフ。セリフの無い言語では null。
  static String? lineFor(BuildContext context, bool isCorrect) =>
      MascotLines.speaks(Localizations.localeOf(context))
          ? (isCorrect ? MascotLines.quizCorrect : MascotLines.quizIncorrect)
          : null;

  @override
  Widget build(BuildContext context) {
    final line = lineFor(context, isCorrect);
    return Row(
      children: [
        Expanded(
          child: line != null
              ? Text(
                  line,
                  textAlign: TextAlign.right,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                )
              : const SizedBox.shrink(),
        ),
        const SizedBox(width: 4),
        Mascot(
          mood: isCorrect ? MascotMood.happy : MascotMood.sad,
          size: 56,
        ),
      ],
    );
  }
}

/// まとめクイズの結果の上に出すスースー。
///
/// スコアが伸びた回はその伸びで（大きく伸びたら応援、少しなら喜ぶ）、
/// 伸びなかった回は正解数で（全問は応援、半分以上は喜ぶ、それ未満は
/// 「マイペンライ」で次へ送り出す）言うことを変える。
class _SummaryMascot extends StatelessWidget {
  const _SummaryMascot({
    required this.correct,
    required this.total,
    this.scoreGain,
  });

  final int correct;
  final int total;
  final int? scoreGain;

  @override
  Widget build(BuildContext context) {
    final gain = scoreGain ?? 0;
    final (mood, line) = gain >= MascotLines.summaryBigGainAtLeast
        ? (MascotMood.cheer, MascotLines.summaryBigGain)
        : gain > 0
            ? (MascotMood.happy, MascotLines.summaryGain)
            : correct >= total
                ? (MascotMood.cheer, MascotLines.summaryPerfect)
                : correct * 2 >= total
                    ? (MascotMood.happy, MascotLines.summaryGood)
                    : (MascotMood.normal, MascotLines.summaryLow);
    return MascotSpeech(mood: mood, line: line);
  }
}

class _QuizReasonHeader extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _QuizReasonHeader({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 6),
        Text(
          label,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
        ),
      ],
    );
  }
}

class _QuizResultView extends StatelessWidget {
  final QuizQuestion question;
  final int questionIndex;
  final int totalQuestions;
  final int selectedIndex;
  final bool isCorrect;
  final bool showExplanations;
  final String learningNextLabel;
  final Future<void> Function()? onLearningNext;
  final VoidCallback onNext;

  const _QuizResultView({
    required this.question,
    required this.questionIndex,
    required this.totalQuestions,
    required this.selectedIndex,
    required this.isCorrect,
    required this.showExplanations,
    required this.learningNextLabel,
    this.onLearningNext,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final accent = isCorrect ? AppColors.jade : AppColors.vermilion;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
                AppConfig.screenPadding, 16, AppConfig.screenPadding, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 正誤。緑と朱で示し、面は薄く敷くだけにする。
                Container(
                  padding: const EdgeInsets.all(AppConfig.defaultPadding),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.08),
                    borderRadius:
                        BorderRadius.circular(AppConfig.cardBorderRadius),
                    border: Border.all(color: accent.withValues(alpha: 0.35)),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isCorrect ? Icons.check_rounded : Icons.close_rounded,
                        color: accent,
                        size: 22,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        isCorrect ? l10n.quizCorrect : l10n.quizIncorrect,
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  color: accent,
                                  fontWeight: FontWeight.w700,
                                ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _QuizMascotReaction(isCorrect: isCorrect),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (question.isMeaningChoice && !isCorrect)
                  _MeaningQuizIncorrectReview(question: question)
                else ...[
                  // 正解ワード。綴り4択では分解と同じカードにまとめる
                  // （声調や読み上げを1か所で見せる）。
                  if (question.isSpellingChoice)
                    _SpellingBreakdownCard(
                      question: question,
                      header: _QuizAnswerWordRow(
                        question: question,
                        analyticsSource: 'quiz_result',
                        showSentenceContext: false,
                        showCorrectAnswerLabel: showExplanations && !isCorrect,
                        largeWord: true,
                      ),
                    ),
                  if (question.isSpellingChoice && !isCorrect)
                    const _ThaiScriptGuideButton(),
                  if (!question.isSpellingChoice)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(
                            AppConfig.defaultPadding * 1.5),
                        child: Center(
                          child: _QuizAnswerWordRow(
                            question: question,
                            analyticsSource: 'quiz_result',
                            showSentenceContext: showExplanations,
                            showCorrectAnswerLabel:
                                showExplanations && !isCorrect,
                          ),
                        ),
                      ),
                    ),
                  if (showExplanations &&
                      !question.isSpellingChoice &&
                      _hasQuizExplanationContent(question)) ...[
                    const SizedBox(height: 16),
                    _QuizExplanationSection(question: question),
                  ],
                ],
                if (showExplanations && !question.isMeaningChoice) ...[
                  const SizedBox(height: 16),
                  // 4択（正誤ハイライト付き）
                  ...List.generate(question.choices.length, (i) {
                    final isSelected = i == selectedIndex;
                    final isCorrectChoice =
                        question.choices[i] == question.correctChoice;
                    Color? choiceAccent;
                    if (isCorrectChoice) {
                      choiceAccent = AppColors.jade;
                    } else if (isSelected && !isCorrect) {
                      choiceAccent = AppColors.vermilion;
                    }
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 58),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 18, vertical: 12),
                        decoration: BoxDecoration(
                          color: choiceAccent?.withValues(alpha: 0.08) ??
                              colorScheme.surface,
                          borderRadius:
                              BorderRadius.circular(AppConfig.cardBorderRadius),
                          border: Border.all(
                            color: choiceAccent ?? colorScheme.outlineVariant,
                            width: choiceAccent != null ? 1.5 : 1,
                          ),
                        ),
                        alignment: Alignment.centerLeft,
                        child: Text(
                          question.choices[i],
                          style: TextStyle(
                            fontSize: question.isMeaningChoice ? 18 : 24,
                            fontWeight: FontWeight.w500,
                            color: choiceAccent ??
                                colorScheme.onSurfaceVariant
                                    .withValues(alpha: 0.6),
                          ),
                        ),
                      ),
                    );
                  }),
                ],
                if (showExplanations)
                  _SentenceDetailLink(
                    question: question,
                    source: 'quiz_result',
                  ),
              ],
            ),
          ),
        ),
        _QuizActionBar(
          children: [
            if (showExplanations)
              Expanded(
                child: FilledButton(
                  key: const ValueKey('quiz_result_next_button'),
                  onPressed: onNext,
                  child: Text(
                    questionIndex + 1 >= totalQuestions
                        ? l10n.quizSeeResults
                        : l10n.quizNextQuestion,
                  ),
                ),
              )
            else
              Expanded(
                child: FilledButton.icon(
                  key: const ValueKey('quiz_result_next_button'),
                  onPressed: () async {
                    final next = onLearningNext;
                    if (next != null) {
                      await next();
                    } else {
                      onNext();
                    }
                  },
                  icon: const Icon(Icons.arrow_forward),
                  label: Text(learningNextLabel),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// 意味4択で問われた単語そのものの解説。解説が空なら何も出さない。
class _MeaningWordExplanationCard extends StatelessWidget {
  final QuizQuestion question;

  const _MeaningWordExplanationCard({required this.question});

  @override
  Widget build(BuildContext context) {
    final explanation = question.explanation.trim();
    if (explanation.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(AppConfig.defaultPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                L10n.of(context).quizWordExplanation,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                explanation,
                key: const ValueKey('quiz_word_explanation'),
                style: theme.textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 意味4択を間違えたときの復習。正解語と、その単語そのものの解説を出す。
/// 元例文は出題前に読んだばかりなので再掲しない。
class _MeaningQuizIncorrectReview extends StatelessWidget {
  final QuizQuestion question;

  const _MeaningQuizIncorrectReview({required this.question});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppConfig.defaultPadding * 1.5),
            child: _QuizAnswerWordRow(
              question: question,
              analyticsSource: 'meaning_quiz_result',
              showSentenceContext: false,
              showCorrectAnswerLabel: true,
            ),
          ),
        ),
        _MeaningWordExplanationCard(question: question),
      ],
    );
  }
}

// ==================== 綴り4択の分解カード ====================

/// 綴り4択の答え合わせ。正解の綴りと、その字が何に当たるかを並べて見せる。
/// 間違えた選択肢は実在しない綴りなので出さない。
class _SpellingBreakdownCard extends StatelessWidget {
  final QuizQuestion question;

  /// 同じカードの頭に置く正解語（読み上げ・意味・発音）。
  final Widget header;

  const _SpellingBreakdownCard({required this.question, required this.header});

  @override
  Widget build(BuildContext context) {
    // 端末の分解を優先する。修正がサーバーのデプロイを待たずに届き、ほかの画面と
    // 同じ分解になる。読み込み中と端末で切れない綴りは、サーバーの分解を出す。
    return FutureBuilder<SpellingIndex>(
      future: SpellingIndex.load(),
      builder: (context, snapshot) {
        final local = snapshot.data?.segmented(question.correctAnswer);
        return _buildCard(
          context,
          parts: local?.parts ?? question.spellingParts,
          glyphs: local?.glyphs ?? question.spellingGlyphs,
          toneRule: local != null ? local.toneRule : question.spellingToneRule,
        );
      },
    );
  }

  Widget _buildCard(
    BuildContext context, {
    required List<SpellingPart> parts,
    required List<SpellingGlyph> glyphs,
    required SpellingToneRule? toneRule,
  }) {
    final l10n = L10n.of(context);
    final theme = Theme.of(context);
    if (parts.isEmpty) return const SizedBox.shrink();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConfig.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            header,
            const Divider(height: 28),
            _QuizReasonHeader(
              icon: Icons.account_tree_outlined,
              label: l10n.quizSpellingBreakdown,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            SpellingPartsRow(
              parts: parts,
              glyphs: glyphs,
              toneRule: toneRule,
            ),
            if (toneRule != null) ...[
              const SizedBox(height: 12),
              SpellingToneRuleTile(parts: parts, rule: toneRule),
            ],
          ],
        ),
      ),
    );
  }
}

// ==================== 結果詳細ボトムシート ====================

class _QuizResultDetail extends StatelessWidget {
  final QuizQuestion question;
  final int selectedIndex;
  final bool isCorrect;
  final bool showExplanations;
  final ScrollController scrollController;

  const _QuizResultDetail({
    required this.question,
    required this.selectedIndex,
    required this.isCorrect,
    required this.showExplanations,
    required this.scrollController,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      controller: scrollController,
      padding: const EdgeInsets.all(AppConfig.defaultPadding),
      children: [
        // ドラッグハンドル
        Center(
          child: Container(
            width: 32,
            height: 4,
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: Theme.of(context)
                  .colorScheme
                  .onSurfaceVariant
                  .withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
        // 正誤バナー
        Card(
          color: isCorrect
              ? Theme.of(context).colorScheme.primaryContainer
              : Theme.of(context).colorScheme.errorContainer,
          child: Padding(
            padding: const EdgeInsets.all(AppConfig.defaultPadding),
            child: Row(
              children: [
                Icon(
                  isCorrect ? Icons.check_circle : Icons.cancel,
                  color: isCorrect
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.error,
                  size: 32,
                ),
                const SizedBox(width: 12),
                Text(
                  isCorrect
                      ? L10n.of(context).quizCorrect
                      : L10n.of(context).quizIncorrect,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: isCorrect
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).colorScheme.error,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        // 正解ワード。綴り4択では分解と同じカードにまとめる。
        if (question.isSpellingChoice)
          _SpellingBreakdownCard(
            question: question,
            header: _QuizAnswerWordRow(
              question: question,
              analyticsSource: 'quiz_result_detail',
              showSentenceContext: false,
              largeWord: true,
            ),
          ),
        if (question.isSpellingChoice && !isCorrect)
          const _ThaiScriptGuideButton(),
        if (!question.isSpellingChoice)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppConfig.defaultPadding * 1.5),
              child: Center(
                child: _QuizAnswerWordRow(
                  question: question,
                  analyticsSource: 'quiz_result_detail',
                  showSentenceContext: showExplanations,
                ),
              ),
            ),
          ),
        const SizedBox(height: 16),
        if (showExplanations &&
            !question.isSpellingChoice &&
            _hasQuizExplanationContent(question)) ...[
          _QuizExplanationSection(question: question),
          const SizedBox(height: 16),
        ],
        if (question.isWordOrder) ...[
          if (QuizQuestion.decodeWordOrder(
                  selectedIndex, question.choices.length)
              case final order?)
            Text(
              L10n.of(context).quizWordOrderYourAnswer(
                  order.map((i) => question.choices[i]).join(' ')),
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          const _WordOrderGuideButton(),
        ] else if (showExplanations)
          // 4択（正誤ハイライト付き）
          ...List.generate(question.choices.length, (i) {
            final isSelected = i == selectedIndex;
            final isCorrectChoice =
                question.choices[i] == question.correctChoice;
            Color? bgColor;
            Color? borderColor;
            if (isCorrectChoice) {
              bgColor = Theme.of(context)
                  .colorScheme
                  .primaryContainer
                  .withValues(alpha: 0.5);
              borderColor = Theme.of(context).colorScheme.primary;
            } else if (isSelected && !isCorrect) {
              bgColor = Theme.of(context)
                  .colorScheme
                  .errorContainer
                  .withValues(alpha: 0.5);
              borderColor = Theme.of(context).colorScheme.error;
            }
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Container(
                height: 56,
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius:
                      BorderRadius.circular(AppConfig.cardBorderRadius),
                  border: borderColor != null
                      ? Border.all(color: borderColor, width: 2)
                      : Border.all(
                          color: Theme.of(context)
                              .colorScheme
                              .outline
                              .withValues(alpha: 0.3)),
                ),
                alignment: Alignment.center,
                child: Text(
                  question.choices[i],
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight:
                        isCorrectChoice ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ),
            );
          }),
        if (showExplanations)
          _SentenceDetailLink(
            question: question,
            source: 'quiz_result_detail',
          ),
      ],
    );
  }
}

/// 解答のあとに、出題元の例文の詳細（単語分解・発音・使い方）を開く導線。
///
/// 答えが出たあとなので、回答前の「例文を復習する」より広く出せる。
/// 綴り4択は綴りそのものを問う問題で例文の出番が無いので出さない。例文の
/// 中身が届いていない問題でも出さない。
/// 並び替えの解答から語順ガイドへ送る。綴り4択の声調ガイドボタンと同じ形。
class _WordOrderGuideButton extends StatelessWidget {
  const _WordOrderGuideButton();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          key: const ValueKey('quiz_word_order_guide_button'),
          onPressed: () => Navigator.push(
            context,
            CupertinoPageRoute(
              settings:
                  const RouteSettings(name: WordOrderGuideScreen.routeName),
              builder: (context) => const WordOrderGuideScreen(),
            ),
          ),
          icon: const Icon(Icons.school),
          label: Text(L10n.of(context).wordOrderLearnMore),
        ),
      ),
    );
  }
}

/// 綴り4択を間違えたときにタイ文字ガイドへ送る。語順ガイドボタンと同じ形。
class _ThaiScriptGuideButton extends StatelessWidget {
  const _ThaiScriptGuideButton();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          key: const ValueKey('quiz_thai_script_guide_button'),
          onPressed: () => Navigator.push(
            context,
            CupertinoPageRoute(
              settings:
                  const RouteSettings(name: ThaiScriptGuideScreen.routeName),
              builder: (context) => const ThaiScriptGuideScreen(),
            ),
          ),
          icon: const Icon(Icons.school),
          label: Text(L10n.of(context).thaiScriptLearnMore),
        ),
      ),
    );
  }
}

class _SentenceDetailLink extends StatelessWidget {
  final QuizQuestion question;
  final String source;

  const _SentenceDetailLink({required this.question, required this.source});

  @override
  Widget build(BuildContext context) {
    final sentence = question.sentenceDetail;
    if (sentence == null || question.isSpellingChoice) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Center(
        child: TextButton.icon(
          key: const ValueKey('quiz_sentence_detail_link'),
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(
              settings: const RouteSettings(name: DetailScreen.routeName),
              builder: (_) => DetailScreen(sentence: sentence, source: source),
            ),
          ),
          icon: const Icon(Icons.menu_book_outlined, size: 20),
          label: Text(L10n.of(context).quizOpenSentenceDetail),
        ),
      ),
    );
  }
}

// ==================== コツ問題 ====================

/// 出題の見出し（「発音のコツ」など）。まとめ画面の一覧でも使う。
String tipPromptLabel(L10n l10n, TipKind kind) => switch (kind) {
      TipKind.pronunciation => l10n.tipQuizPromptPron,
      TipKind.tone => l10n.tipQuizPromptTone,
      TipKind.thaiScript => l10n.tipQuizPromptScript,
      TipKind.wordOrder => l10n.tipQuizPromptWordOrder,
    };

/// 出典のガイドを開き、問題の元になった節まで送る。
void openTipGuide(BuildContext context, TipGuideLink link) {
  final (name, Widget screen) = switch (link.guide) {
    TipKind.pronunciation => (
        PronunciationGuideScreen.routeName,
        PronunciationGuideScreen(focusSection: link.section),
      ),
    TipKind.tone => (
        ToneGuideScreen.routeName,
        ToneGuideScreen(focusSection: ToneGuideSection.values[link.section]),
      ),
    TipKind.thaiScript => (
        ThaiScriptGuideScreen.routeName,
        ThaiScriptGuideScreen(
            focusSection: ThaiScriptGuideSection.values[link.section]),
      ),
    TipKind.wordOrder => (
        WordOrderGuideScreen.routeName,
        WordOrderGuideScreen(focusRule: link.section),
      ),
  };
  Navigator.push(
    context,
    CupertinoPageRoute(
      settings: RouteSettings(name: name),
      builder: (_) => screen,
    ),
  );
}

/// コツ問題の問題文。問いの下に、タイ語・読み・意味を語ごとに縦へまとめて
/// 並べる。2語なら左右に分けて間を線で区切る。
/// 選択肢と同じ白い面・罫線は使わない。囲むと問題文まで選択肢の1つに見える。
class _TipQuestionHeader extends StatelessWidget {
  final TipQuizItem item;

  const _TipQuestionHeader({required this.item});

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final meanings = item.meanings?.call(l10n).split('|') ?? const <String>[];
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            meanings.isEmpty
                ? item.question(l10n)
                : l10n.tipQuizCompareQuestion,
            style: theme.textTheme.titleLarge?.copyWith(
              fontSize: 24,
              fontWeight: FontWeight.w500,
              height: 1.45,
            ),
          ),
          if (item.words.isNotEmpty) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(AppConfig.cardBorderRadius),
              ),
              child: IntrinsicHeight(
                child: Row(
                  children: [
                    for (final (i, w) in item.words.indexed) ...[
                      if (i > 0)
                        VerticalDivider(width: 1, color: colorScheme.outline),
                      Expanded(
                        child: _buildWord(
                            theme, w, i < meanings.length ? meanings[i] : ''),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildWord(ThemeData theme, PronWord word, String meaning) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        children: [
          Text(
            word.thai,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontSize: 34,
              fontWeight: FontWeight.w500,
              height: 1.5,
            ),
          ),
          Text(
            word.reading,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (meaning.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              meaning,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
          ],
        ],
      ),
    );
  }
}

/// 解答の下に出す、出典のガイドへのボタン。語順ガイドボタンと同じ形。
class _TipGuideButton extends StatelessWidget {
  final TipGuideLink link;

  const _TipGuideButton({required this.link});

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          key: const ValueKey('quiz_tip_guide_button'),
          onPressed: () => openTipGuide(context, link),
          icon: const Icon(Icons.school),
          label: Text(switch (link.guide) {
            TipKind.pronunciation => l10n.pronLearnMore,
            TipKind.tone => l10n.toneLearnMore,
            TipKind.thaiScript => l10n.thaiScriptLearnMore,
            TipKind.wordOrder => l10n.wordOrderLearnMore,
          }),
        ),
      ),
    );
  }
}
