import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../services/learning_progress_store.dart';
import 'daily_set_provider.dart';
import 'quiz_provider.dart';
import 'sentence_provider.dart';

/// 読み込み中の Tips を、読み込みが終わっても右矢印が押されるまで残すかどうか。
///
/// 例文の生成とまとめクイズの生成で使う。正本は学習レコード
/// （[LearningProgressRecord.tipsHeldSentenceId]・[summaryQuizTipsHeld]）で、
/// 進み具合と同じレコードに書くので、読む1本やセットが変われば一緒に外れる。
/// 再起動しても矢印から戻る。
@immutable
class TipsHold {
  const TipsHold({this.sentenceId, this.summaryQuiz = false});

  /// 右矢印を待っている、生成した例文の ID。
  final String? sentenceId;

  /// 生成したまとめクイズの前で右矢印を待っているか。
  final bool summaryQuiz;

  /// [sentenceId] の例文を出す前に、矢印を待つか。
  bool holdsSentence(String? id) => id != null && sentenceId == id;
}

/// 学習レコードを読み終わるまでは null（呼び出し側は待ちの面のまま）。
class TipsHoldController extends Notifier<TipsHold?> {
  LearningProgressStore get _store => ref.read(learningProgressStoreProvider);

  @override
  TipsHold? build() {
    // 立てるのはサーバーで生成した例文が届いたときだけ。起動時に端末から
    // 読むだけの読み込みでは立てない（開くたびに矢印が出るため）。
    ref.listen<SentenceState>(sentenceControllerProvider, (prev, next) {
      final id = next is SentenceStateSuccess ? next.sentence.id : null;
      if (prev is SentenceStateLoading &&
          next is SentenceStateSuccess &&
          next.generated &&
          id != null) {
        _wroteSentence = true;
        _write(
          (r) => r.copyWith(tipsHeldSentenceId: id),
          (h) => TipsHold(sentenceId: id, summaryQuiz: h.summaryQuiz),
        );
      } else if (next is SentenceStateSuccess &&
          !next.generated &&
          state?.sentenceId != null &&
          state?.sentenceId != id) {
        // 別の1本が出た（生成分が待機列へ回り、読みかけの1本へ戻った等）。
        // 残すと、その生成分が後で読む番になったときに矢印が出る。
        releaseSentence();
      }
    });
    // まとめクイズは、生成から1問目に入ったときに立て、1問答えたら下ろす。
    // 確認クイズも同じコントローラーで生成するので、まとめクイズかを見る。
    ref.listen<QuizState>(quizControllerProvider, (prev, next) {
      final summary = ref.read(quizControllerProvider.notifier).isSummaryQuiz;
      if (prev is QuizGenerating && next is QuizAnswering && summary) {
        _wroteSummaryQuiz = true;
        _writeSummaryQuiz(
          (r) => r.copyWith(summaryQuizTipsHeld: true),
          (h) => TipsHold(sentenceId: h.sentenceId, summaryQuiz: true),
        );
      } else if (next is QuizShowResult && (state?.summaryQuiz ?? false)) {
        releaseSummaryQuiz();
      } else if (next is QuizAnswering && prev is! QuizGenerating) {
        // 保存から開き直した回。ほかの書き手（セットの切り替え・クイズの
        // 消去）がレコード上で下ろしていることがあるので、レコードに合わせる。
        _syncSummaryQuiz();
      } else if (next is QuizInitial ||
          next is QuizSummary ||
          next is QuizError ||
          next is QuizNoSentences) {
        // クイズが消えた・終わった。レコード側はクイズと一緒に下りている。
        if (state?.summaryQuiz ?? false) {
          state = TipsHold(sentenceId: state?.sentenceId);
        }
      }
    });
    _load();
    return null;
  }

  /// 読み終わる前に書いた欄。読んだ値で上書きしない（押した矢印が戻らないよう）。
  bool _wroteSentence = false;
  bool _wroteSummaryQuiz = false;

  Future<void> _load() async {
    final record = await _store.load();
    final current = state ?? const TipsHold();
    state = TipsHold(
      sentenceId:
          _wroteSentence ? current.sentenceId : record.tipsHeldSentenceId,
      summaryQuiz:
          _wroteSummaryQuiz ? current.summaryQuiz : record.summaryQuizTipsHeld,
    );
  }

  Future<void> _syncSummaryQuiz() async {
    // まとめクイズの欄はクイズの待ち行列で書くので、積まれた分を待ってから読む。
    await ref.read(quizControllerProvider.notifier).waitForSavedQuizWrites();
    final record = await _store.load();
    final current = state;
    if (current == null || current.summaryQuiz == record.summaryQuizTipsHeld) {
      return;
    }
    state = TipsHold(
      sentenceId: current.sentenceId,
      summaryQuiz: record.summaryQuizTipsHeld,
    );
  }

  /// 例文の前の右矢印が押された。
  void releaseSentence() {
    _wroteSentence = true;
    _write(
      (r) => r.copyWith(clearTipsHeldSentence: true),
      (h) => TipsHold(summaryQuiz: h.summaryQuiz),
    );
  }

  /// まとめクイズの前の右矢印が押された（または1問答えた）。
  void releaseSummaryQuiz() {
    _wroteSummaryQuiz = true;
    _writeSummaryQuiz(
      (r) => r.copyWith(summaryQuizTipsHeld: false),
      (h) => TipsHold(sentenceId: h.sentenceId),
    );
  }

  void _write(
    LearningProgressRecord Function(LearningProgressRecord) change,
    TipsHold Function(TipsHold) next,
  ) {
    state = next(state ?? const TipsHold());
    _store.update(change);
  }

  /// まとめクイズの欄は、クイズの保存・消去と同じ待ち行列で書く。
  void _writeSummaryQuiz(
    LearningProgressRecord Function(LearningProgressRecord) change,
    TipsHold Function(TipsHold) next,
  ) {
    state = next(state ?? const TipsHold());
    ref.read(quizControllerProvider.notifier).updateProgressInOrder(change);
  }
}

final tipsHoldProvider =
    NotifierProvider<TipsHoldController, TipsHold?>(TipsHoldController.new);
