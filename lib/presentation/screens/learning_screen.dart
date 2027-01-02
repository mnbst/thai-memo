import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../l10n/app_localizations.dart';
import '../../data/models/thai_sentence.dart';
import '../providers/daily_set_provider.dart';
import '../providers/learning_stage_provider.dart';
import '../providers/loading_hold_provider.dart';
import '../providers/sentence_provider.dart';
import '../providers/quiz_provider.dart';
import '../providers/settings_provider.dart';
import '../../services/learning_progress_store.dart';
import '../../services/onboarding_paywall.dart';
import '../widgets/confirmation_quiz_sheet.dart';
import '../widgets/notification_coach_dialog.dart';
import '../widgets/streak_widgets.dart';
import 'quiz_screen.dart';
import 'today_screen.dart';

/// 「次のセットへ」でカーソルを進めてよいか。
///
/// まとめクイズはセットの締めで、最後の1本まで読んだ位置で解いている。まだ先の
/// 例文が残っているのは、別端末で差し替わった等でまとめクイズと読む位置が
/// 食い違ったときで、進めると読んでいない例文が飛ぶ。
@visibleForTesting
bool shouldAdvanceDailySetCursor(DailySetState set) =>
    !set.isActive || !set.hasNext;

class LearningScreen extends ConsumerStatefulWidget {
  const LearningScreen({
    super.key,
    this.onReload,
  });

  /// 今日の例文を取り直す（配信の取り込みからやり直す）。
  final Future<void> Function()? onReload;

  @override
  ConsumerState<LearningScreen> createState() => LearningScreenState();
}

class LearningScreenState extends ConsumerState<LearningScreen> {
  LearningStage get _stage => ref.read(learningStageProvider);

  /// 確認クイズのシートを開いているか。
  bool _quizSheetOpen = false;

  @override
  void initState() {
    super.initState();
    ref.listenManual(quizControllerProvider, (previous, next) {
      if (next is QuizInitial && mounted) _setStage(LearningStage.sentence);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      restoreProgress();
      ref.listenManual(sentenceControllerProvider, (prev, next) {
        if (prev is SentenceStateLoading &&
            next is SentenceStateSuccess &&
            next.generated &&
            _stage == LearningStage.sentence) {
          ref.read(quizControllerProvider.notifier).prepareQuiz(next.sentence);
        }
      });
    });
  }

  /// 前回の続きから開く。
  ///
  /// 段はレコードの進み具合から導出する（まとめクイズの進行が残っていれば
  /// そこへ戻す）。保存された段を読むのではないので、段と中身が食い違わない。
  ///
  /// 起動時のほか、別端末の進み具合を取り込んだあとにも呼ばれる（例文を
  /// 読んでいる段にいるときだけ動く）。
  Future<void> restoreProgress() async {
    if (_stage != LearningStage.sentence) return;
    // カーソルの復元を待つ。レコードを読むのはその後でよい。
    await ref.read(dailySetProvider.notifier).restored;
    if (!mounted || _stage != LearningStage.sentence) return;

    final record = await ref.read(learningProgressStoreProvider).load();
    if (!mounted) return;

    if (record.stage != LearningStage.summaryQuiz) return;

    final restored = await ref
        .read(quizControllerProvider.notifier)
        .restoreSavedSummaryQuiz();
    if (!mounted || !restored) return;
    _setStage(LearningStage.summaryQuiz);
  }

  /// いま例文を読んでいるか。クイズ中は本文を裏で差し替えない。
  bool get isOnSentenceStage =>
      _stage == LearningStage.sentence && !_quizSheetOpen;

  /// 段は画面の状態でしかない。保存するのは進み具合（レコード）のほうで、
  /// 段はそこから導出する。
  void _setStage(LearningStage newStage) {
    ref.read(learningStageProvider.notifier).state = newStage;
  }

  /// 確認クイズを例文の上に開く。答えて「次へ」で閉じたら true。
  Future<bool> _openConfirmationQuiz(
    ThaiSentence sentence, {
    required bool isLast,
    String? offerSource,
  }) async {
    if (_quizSheetOpen) return false;
    _quizSheetOpen = true;
    _rememberVocabAtSetStart();
    // 受けた1本を残す。別端末で同じ確認クイズを取り込み直さないため。
    final id = sentence.id;
    if (id != null) {
      unawaited(
        ref.read(learningProgressStoreProvider).update(
              (record) => record.copyWith(confirmationQuizSentenceId: id),
            ),
      );
    }
    final l10n = L10n.of(context);
    final set = ref.read(dailySetProvider);
    try {
      return await showConfirmationQuizSheet(
        context,
        sentence: sentence,
        offerSource: offerSource,
        nextLabel: !isLast
            ? l10n.learnNextSentence
            : set.isLast
                ? l10n.learnGoToSummaryQuiz
                : l10n.learnNextSet,
      );
    } finally {
      _quizSheetOpen = false;
    }
  }

  /// まとめクイズの結果で見せる伸びの起点に、セットの始めのスコアを控える。
  void _rememberVocabAtSetStart() {
    final setId = ref.read(dailySetProvider).setId;
    if (setId == null) return;
    unawaited(
      rememberVocabAtSetStart(ref, DailySetController.baseSetId(setId)),
    );
  }

  void showSentenceStage() {
    unawaited(
      ref
          .read(learningProgressStoreProvider)
          .update((record) => record.copyWith(clearConfirmation: true)),
    );
    ref.read(quizControllerProvider.notifier).reset();
    _setStage(LearningStage.sentence);
  }

  /// まとめクイズへ進む。セットの締めなので、ここは飛ばせない導線にする。
  Future<void> _startSummaryQuiz() async {
    // 確認クイズを1問も解かずに来ることもあるので、ここでも控える。
    _rememberVocabAtSetStart();
    final quizNotifier = ref.read(quizControllerProvider.notifier);
    quizNotifier.reset();
    unawaited(
      quizNotifier.generateAndStartQuiz(),
    );
    _setStage(LearningStage.summaryQuiz);
  }

  /// まとめクイズの「次のセットへ」を処理中か。
  bool _advancingToNextSet = false;

  /// 次のセットへ進む。
  ///
  /// 配信セットに残りがあれば、そこから出すだけで生成しない（クォータもLLMも
  /// 消費しない）。使い切ったら従来どおり生成へ落ちる。テーマの適用可否・
  /// トライアル消費は controller 側で判定する。
  Future<void> _proceedToNextSet() async {
    final set = ref.read(dailySetProvider);
    final current = set.current;
    if (!shouldAdvanceDailySetCursor(set) && current != null) {
      // カーソルは動かさず、現在位置の1本を出すだけ。
      _setStage(LearningStage.sentence);
      ref.read(sentenceControllerProvider.notifier).showSentence(current);
      ref.read(quizControllerProvider.notifier).prepareQuiz(current);
      return;
    }

    final next = await ref.read(dailySetProvider.notifier).advance();
    if (next == null) {
      await _generateNextLearningSentence();
      return;
    }
    if (!mounted) return;
    _setStage(LearningStage.sentence);
    ref.read(sentenceControllerProvider.notifier).showSentence(next);
    ref.read(quizControllerProvider.notifier).prepareQuiz(next);
  }

  /// まとめクイズの無いセット（1本だけ）のあと、次のセットへ。
  Future<void> _startNextSet() async {
    if (_advancingToNextSet) return;
    _advancingToNextSet = true;
    try {
      await _proceedToNextSet();
    } finally {
      _advancingToNextSet = false;
    }
  }

  Future<void> _generateNextLearningSentence() async {
    _setStage(LearningStage.sentence);
    final genParams = ref.read(generationParamsProvider);
    await ref.read(sentenceControllerProvider.notifier).generateSentence(
          generationParams: genParams,
          count: learningSetSize,
        );
    final sentenceState = ref.read(sentenceControllerProvider);
    if (sentenceState is SentenceStateSuccess) {
      ref
          .read(quizControllerProvider.notifier)
          .prepareQuiz(sentenceState.sentence);
      ref.invalidate(allSentencesProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    // 読み込み中は Tips だけを見せる（例文の読み込み中と同じ）。
    final summaryLoading = summaryQuizTipsShowing(
      ref.watch(tipsHoldProvider),
      ref.watch(quizControllerProvider),
    );
    final page = switch (ref.watch(learningStageProvider)) {
      // 確認クイズは例文の上のシートなので、段としては例文のまま。
      LearningStage.sentence || LearningStage.confirmationQuiz => TodayScreen(
          onReload: widget.onReload,
          onStartQuiz: _openConfirmationQuiz,
          onStartSummaryQuiz: () => unawaited(_startSummaryQuiz()),
          onNextSet: () => unawaited(_startNextSet()),
        ),
      LearningStage.summaryQuiz => Scaffold(
          appBar: summaryLoading
              ? null
              : AppBar(
                  title: Text(l10n.learnSummaryQuizTitle),
                  automaticallyImplyLeading: false,
                  actions: const [QuizProgressCounter(holdAfterLoading: true)],
                ),
          // 下のタブは画面に重ねてあるので、その高さを空ける。
          body: SafeArea(
            top: summaryLoading,
            child: QuizScreen(
              showAppBar: false,
              title: l10n.learnSummaryQuizTitle,
              showVocabScoreTransition: true,
              holdAfterLoading: true,
              // ここを抜けるとセットを使い切っているので、次は新しい5本を作る。
              // 「次の例文へ」だと1本だけ足すように読めるので名前を分ける。
              nextButtonLabel: l10n.learnNextSet,
              onNextSentence: () async {
                // 処理中はボタンが押せたままなので、二度押しで次のセットへ
                // 二回進んだり、ペイウォールの裏でセットが変わったりしないようにする。
                if (_advancingToNextSet) return;
                _advancingToNextSet = true;
                try {
                  // 初回だけ、次のセットへ進む前にペイウォールを挟む。
                  final firstSet = await maybeShowOnboardingPaywall(
                    context,
                    ref,
                    isFirstSet: ref.read(dailySetProvider).isFirstSet,
                  );
                  if (!mounted) return;
                  if (!firstSet) {
                    await _proceedToNextSet();
                    return;
                  }
                  // 初回は、次のセットの読み込みを待たずに通知の案内を出す。
                  // 1セットやりきった直後のほうが承諾されやすい（設定タブ12%、
                  // まとめクイズ完了直後45%）。プレミアムはペイウォールを飛ばして同じ場面で出す。
                  // Future.wait で両方に即座にエラーの受け手を付け、片方の例外を取りこぼさない。
                  await Future.wait([
                    _proceedToNextSet(),
                    maybeShowNotificationCoach(
                      this.context,
                      ref,
                      trigger: 'after_first_set',
                    ),
                  ]);
                } finally {
                  _advancingToNextSet = false;
                }
              },
            ),
          ),
        ),
    };
    return StreakCelebrator(child: page);
  }
}
