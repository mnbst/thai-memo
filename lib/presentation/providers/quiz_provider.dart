// =============================================================================
// quiz_provider.dart
// クイズ機能の状態管理。
//
// クイズには2種類ある:
//   1. 学習クイズ（Learning Quiz）: 例文生成直後に出題される1問の確認クイズ。
//      生成された例文の穴埋め問題で、学習内容の即時定着を促す。
//      事前生成（prepareQuiz）により、ユーザーが例文を読んでいる間に
//      バックグラウンドでクイズを準備しておくことで待ち時間を削減する。
//   2. まとめクイズ（Summary Quiz）: クイズタブから開始する5問の復習クイズ。
//      SRS（間隔反復）で選出された過去の例文から出題される。
//
// 状態遷移:
//   QuizInitial → QuizGenerating → QuizAnswering → QuizShowResult → QuizSummary
//                                       ↑               │
//                                       └───────────────┘ (次の問題へ)
//   エラー時: QuizGenerating → QuizError / QuizNoSentences
//
// 永続化:
//   SharedPreferencesにクイズ進行状態を保存し、アプリ再起動後も途中から再開可能。
//   学習クイズとまとめクイズで別々のキーを使用。
//
// UVM連携:
//   回答ごとにupdateUvm APIを非同期で呼び出し、語彙習熟度を更新する。
//   確認クイズ（quizType=learning）も呼ぶが、サーバーは confirmed_at を書くだけで
//   P・語彙スコアは動かさない（uvm.WritesUVM、2026-11-22〜）。
//   まとめクイズではサマリー表示前に全UVM更新の完了を待つ。
// =============================================================================

import 'dart:async';

import '../../services/quiz_stats_sync.dart';
import '../../services/pending_operations.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/backend_api_service.dart'
    show
        BackendApiNoUserSentencesException,
        BackendApiRateLimitException,
        BackendApiService;
import '../../core/l10n/l10n_provider.dart';
import '../../l10n/app_localizations.dart';
import '../../data/datasources/local/database_helper.dart';
import '../../core/constants/tips_quiz.dart';
import '../../data/models/quiz_question.dart';
import '../../data/models/quiz_result.dart';
import '../../data/models/thai_sentence.dart';
import '../../services/analytics_service.dart';
import '../../services/learning_progress_store.dart';
import 'daily_set_provider.dart';
import 'analytics_provider.dart';
import 'sentence_provider.dart' show learningSetSize;
import 'settings_provider.dart';

/// タイ文字のUnicode範囲にマッチする正規表現（選択肢バリデーション用）
final RegExp _thaiScriptRegex = RegExp(r'[฀-๿]');

/// タイ語以外の文字（英字・日本語・漢字）を検出する正規表現（不正な選択肢の検出用）
final RegExp _nonThaiChoiceRegex = RegExp(r'[A-Za-z぀-ヿㇰ-ㇿ一-鿿]');

/// クイズの保存先。学習の進み具合レコード（learning_progress）の中の、
/// 確認クイズとまとめクイズのどちらを指すか。
///
/// まとめクイズの持ち主（セットID）は添えない。カーソルと同じレコードにいて、
/// セットが変われば一緒に落ちる（DailySetController._saveLocal）。確認クイズは
/// カーソルの外の1本にも付きうるので、例文IDを payload に残す。
enum _QuizSlot { confirmation, summary }

// =============================================================================
// クイズ状態クラス群
//
// Sealed classパターンで状態遷移を表現。各状態がそのフェーズに必要なデータを保持する。
// selectedIndices / hintLevels / sentenceReviewFlags は回答履歴の詳細で、
// サマリー画面での振り返り表示やUVM更新の精度向上に使用される。
// =============================================================================

/// クイズの状態を表す基底クラス
abstract class QuizState {
  const QuizState();
}

/// 初期状態（クイズ未開始）
class QuizInitial extends QuizState {
  const QuizInitial();
}

/// クイズ生成中（API呼び出し中）。ローディングUIを表示する。
class QuizGenerating extends QuizState {
  const QuizGenerating();
}

/// 問題に回答中の状態
///
/// [index] は現在の問題番号（0始まり）。
/// [answers] は回答済みの正誤リスト（長さ = index）。
/// [hintLevels] はヒント使用段階（0=未使用, 1=発音表示, 2=日本語表示）。
/// [sentenceReviewFlags] は回答前に例文を再確認したかどうか。
class QuizAnswering extends QuizState {
  final List<QuizQuestion> questions;
  final int index;
  final List<bool> answers;
  final List<int> selectedIndices;
  final List<int>? hintLevels;
  final List<bool>? sentenceReviewFlags;

  const QuizAnswering(
    this.questions,
    this.index,
    this.answers, [
    this.selectedIndices = const [],
    this.hintLevels = const [],
    this.sentenceReviewFlags = const [],
  ]);
}

/// 1問の回答結果を表示中の状態（正解/不正解のフィードバック画面）
///
/// [selectedIndex] はユーザーが選んだ選択肢のインデックス。
/// [isCorrect] は正解だったかどうか。
class QuizShowResult extends QuizState {
  final List<QuizQuestion> questions;
  final int index;
  final List<bool> answers;
  final int selectedIndex;
  final bool isCorrect;
  final List<int> selectedIndices;
  final List<int>? hintLevels;
  final List<bool>? sentenceReviewFlags;

  const QuizShowResult(
    this.questions,
    this.index,
    this.answers,
    this.selectedIndex,
    this.isCorrect, [
    this.selectedIndices = const [],
    this.hintLevels = const [],
    this.sentenceReviewFlags = const [],
  ]);
}

/// 全問回答後のサマリー表示状態
///
/// [stats] はDBから取得した累積クイズ統計（連続日数・正答率など）。
class QuizSummary extends QuizState {
  final List<QuizQuestion> questions;
  final List<bool> answers;
  final int totalCorrect;
  final Map<String, dynamic> stats;
  final List<int> selectedIndices;
  final List<int>? hintLevels;
  final List<bool>? sentenceReviewFlags;

  const QuizSummary(
    this.questions,
    this.answers,
    this.totalCorrect,
    this.stats, [
    this.selectedIndices = const [],
    this.hintLevels = const [],
    this.sentenceReviewFlags = const [],
  ]);
}

/// ユーザーの学習済み例文がないためクイズ生成不可
class QuizNoSentences extends QuizState {
  const QuizNoSentences();
}

/// クイズ生成エラー（ネットワークエラー、レートリミット等）
class QuizError extends QuizState {
  final String message;
  const QuizError(this.message);
}

// =============================================================================
// クイズ統計データモデル
// quiz_statsテーブル（1行キャッシュ）から読み出した累積統計を保持する。
// サマリー画面やホーム画面の学習進捗表示で使用。
// =============================================================================

class QuizStatsData {
  final int totalAnswered;
  final int totalCorrect;
  final int currentStreak;
  final int bestStreak;
  final int accuracyPercent;

  const QuizStatsData({
    this.totalAnswered = 0,
    this.totalCorrect = 0,
    this.currentStreak = 0,
    this.bestStreak = 0,
    this.accuracyPercent = 0,
  });

  factory QuizStatsData.fromDatabase(Map<String, dynamic>? row) {
    if (row == null) return const QuizStatsData();
    final total = row['total_answered'] as int? ?? 0;
    final correct = row['total_correct'] as int? ?? 0;
    return QuizStatsData(
      totalAnswered: total,
      totalCorrect: correct,
      currentStreak: row['current_streak'] as int? ?? 0,
      bestStreak: row['best_streak'] as int? ?? 0,
      accuracyPercent: total > 0 ? (correct / total * 100).round() : 0,
    );
  }
}

// =============================================================================
// クイズコントローラー
//
// クイズのライフサイクル全体を管理するStateNotifier。
// 主な責務:
//   - クイズの生成（API呼び出し）と事前生成（バックグラウンド）
//   - 回答の処理と正誤判定
//   - UVM（語彙習熟モデル）への結果送信
//   - クイズ進行状態のSharedPreferencesへの永続化・復元
//   - 選択肢のバリデーション（タイ語のみ・4択であることの検証）
//   - クイズ統計（累積正答数・連続日数）のDB更新
// =============================================================================

/// クイズの生成を1本ずつ順に走らせる待ち行列。
///
/// 同じユーザーが同時に頼むと、サーバーの生成ロックに弾かれて 409 になる。
/// 例文は次々に送れるので前の1本を作っている間に次を頼むことがあり、まとめ
/// クイズの裏で別の例文の確認クイズ（[detachedQuizControllerProvider]）を頼む
/// こともある。
class QuizGenerationQueue {
  Future<void> _tail = Future.value();

  Future<T> run<T>(Future<T> Function() generate) {
    final result = _tail.then((_) => generate());
    _tail = result.then((_) {}, onError: (_) {});
    return result;
  }
}

class QuizController extends StateNotifier<QuizState> {
  final _pending = PendingOperations();
  final DatabaseHelper _db;
  final BackendApiService _apiService;
  final AnalyticsService _analytics;

  /// 現在のクイズが学習クイズ（true）かまとめクイズ（false）かを区別するフラグ。
  /// UVM更新のタイミングやSP保存先キーの選択に影響する。
  bool _isLearningQuiz = false;

  /// いま出しているのがまとめクイズか（確認クイズでないか）。
  bool get isSummaryQuiz => !_isLearningQuiz;

  /// 例文画面でタップされたA/Bテスト導線。まとめクイズではnull。
  String? _quizOfferSource;

  /// 同じ学習クイズの復元・やり直しでファネルイベントを重複させない。
  bool _quizOfferStartedLogged = false;
  bool _quizOfferAnsweredLogged = false;

  /// 回答ごとに非同期で送信されるUVM更新のFutureリスト。
  /// まとめクイズのサマリー表示前にすべての完了を待つ。
  final List<Future<void>> _pendingUvmUpdates = [];
  Stopwatch? _questionResponseTimer;

  /// DB保存待ちの連打で、同じ回答・統計を二重記録しないためのガード。
  bool _isAnswering = false;
  bool _isAdvancing = false;

  /// result→次問題の保存が短時間に続いても、古いresultが後勝ちしないよう
  /// SharedPreferencesへの書き込み順を直列化する。
  Future<void> _quizStateWriteQueue = Future<void>.value();

  /// バックグラウンド事前生成で準備済みのクイズ問題
  List<QuizQuestion>? _preparedQuestions;

  /// 事前生成の対象となった例文ID（重複生成防止用）
  String? _preparedSentenceId;

  /// 文言は言語設定に追従させたいので、値ではなく都度引く関数を持つ。
  final L10n Function() _l10n;

  QuizController(
    this._apiService,
    this._analytics,
    this._l10n, {
    DatabaseHelper? databaseHelper,
    required LearningProgressStore progressStore,
    void Function(Map<String, dynamic> quiz)? onSummaryQuizSaved,
    void Function(String sentenceId, Map<String, dynamic> quiz)?
        onConfirmationQuizAnswered,
    this.summaryQuizSize = learningSetSize,
    bool Function()? isFirstSet,
    QuizGenerationQueue? generationQueue,
    this.detached = false,
  })  : _generation = generationQueue ?? QuizGenerationQueue(),
        _db = databaseHelper ?? DatabaseHelper.instance,
        _progress = progressStore,
        _onSummaryQuizSaved = onSummaryQuizSaved,
        _onConfirmationQuizAnswered = onConfirmationQuizAnswered,
        _isFirstSet = isFirstSet,
        super(const QuizInitial());

  final QuizGenerationQueue _generation;

  /// 学習の進み具合から切り離した1問か。学習レコードを読み書きしないので、
  /// 解きかけのまとめクイズや、学習タブの確認クイズを消さない。
  final bool detached;

  /// まとめクイズの本来の問題数。サーバーの問題がこれに満たなければコツ問題を
  /// 1問足す。0 なら足さない（サーバーの問題数をそのまま見るテスト用）。
  final int summaryQuizSize;

  /// いまのセットが初めて使う人の最初の1セット（例文1つ）か。
  final bool Function()? _isFirstSet;

  /// まとめクイズを保存したあとに呼ぶ。別端末へ途中経過を送るため。
  final void Function(Map<String, dynamic> quiz)? _onSummaryQuizSaved;

  /// 確認クイズを答え終えたとき（別端末へ伝えるため）。
  final void Function(String sentenceId, Map<String, dynamic> quiz)?
      _onConfirmationQuizAnswered;

  /// 学習レコード。必須にしてあるのは、カーソル側と同じインスタンスを渡し忘れると
  /// 同じレコードへの読み書きが二重の待ち行列になり、後勝ちで片方が消えるため。
  final LearningProgressStore _progress;

  /// 例文生成直後にバックグラウンドでクイズを事前生成する。
  ///
  /// 状態遷移を発生させずにAPIを呼び出し、結果をメモリとSPに保持する。
  /// ユーザーが例文を読んでいる間に裏で準備が完了するため、
  /// クイズ開始時の待ち時間がなくなる。
  /// 同じ例文IDに対する重複呼び出しはスキップされる。
  /// 生成中に別の例文のprepareが呼ばれた場合、古い結果は破棄される。
  Future<void> prepareQuiz(ThaiSentence sentence) {
    final sentenceId = sentence.id;
    if (sentenceId == null || sentenceId.isEmpty) return Future.value();
    if (sentenceId == _preparedSentenceId) {
      return _prepareInFlight ?? Future.value();
    }

    _preparedSentenceId = sentenceId;
    _preparedQuestions = null;

    final run = _runPrepareQuiz(sentence, sentenceId);
    _prepareInFlight = run;
    return run;
  }

  Future<List<QuizQuestion>> _generateLearningQuestions(
          ThaiSentence sentence) =>
      _generation.run(() => _apiService.generateLearningQuiz(sentence));

  /// 何回目の開始か。生成を待つあいだに別の例文やまとめクイズが始まったら、
  /// 遅れて届いた問題を画面に出さない。
  int _startGeneration = 0;

  /// 実行中の事前生成。開始側（startLearningQuiz）が待ち合わせるために持つ。
  Future<void>? _prepareInFlight;

  Future<void> _runPrepareQuiz(ThaiSentence sentence, String sentenceId) async {
    try {
      final questions = await _generateLearningQuestions(sentence);
      // 学習クイズは1問のみ。バリデーション通過かつ、生成中に対象が変わっていなければ採用
      if (questions.length == 1 &&
          !_hasInvalidQuizChoices(questions) &&
          _preparedSentenceId == sentenceId) {
        _preparedQuestions = questions;
        final initialState = QuizAnswering(questions, 0, []);
        unawaited(
          _enqueueQuizStateSave(_QuizSlot.confirmation, initialState,
              sentenceId: sentenceId),
        );
      }
    } catch (e) {
      debugPrint('クイズ事前生成エラー: $e');
    }
  }

  /// 事前生成済みのクイズがあるか確認
  bool hasQuizFor(String? sentenceId) {
    return sentenceId != null &&
        sentenceId == _preparedSentenceId &&
        _preparedQuestions != null;
  }

  /// 事前生成中かどうか（APIコール中）
  bool isPreparingFor(String? sentenceId) {
    return sentenceId != null &&
        sentenceId == _preparedSentenceId &&
        _preparedQuestions == null;
  }

  /// 学習クイズ（1問確認クイズ）を開始する。
  ///
  /// 復元の優先順位:
  ///   1. SharedPreferencesに保存済みの状態（アプリ再起動後の復元）
  ///   2. メモリ上の事前生成済みクイズ（prepareQuizで準備済み）
  ///   3. その場でAPI呼び出しして生成（フォールバック）
  Future<void> startLearningQuiz(ThaiSentence sentence,
          {String? offerSource}) =>
      _pending.track(_startLearningQuiz(sentence, offerSource: offerSource));

  Future<void> _startLearningQuiz(
    ThaiSentence sentence, {
    String? offerSource,
  }) async {
    final generation = ++_startGeneration;
    _isLearningQuiz = true;
    _quizOfferSource = offerSource;
    _quizOfferStartedLogged = false;
    _quizOfferAnsweredLogged = false;
    unawaited(_enqueueQuizStateClear(_QuizSlot.summary));
    final sentenceId = sentence.id;

    // 1. SP保存済み状態を復元（途中回答やサマリー完了状態も含む）
    final savedState =
        await _loadQuizState(_QuizSlot.confirmation, sentenceId: sentenceId);
    if (generation != _startGeneration) return;
    if (savedState != null) {
      _preparedSentenceId = sentenceId;
      state = savedState;
      if (savedState is QuizAnswering) {
        _questionResponseTimer = Stopwatch()..start();
      }
      _quizOfferAnsweredLogged = switch (savedState) {
        QuizAnswering s => s.answers.isNotEmpty,
        QuizShowResult() || QuizSummary() => true,
        _ => false,
      };
      if (savedState is QuizAnswering && !_quizOfferAnsweredLogged) {
        _logQuizStarted(savedState.questions);
      } else {
        // 回答済み状態からの復元後に「やり直す」を押しても、同じofferの
        // started/answeredとして二重計測しない。
        _quizOfferStartedLogged = true;
      }
      return;
    }

    // 2. 事前生成済みならそのまま開始（待ち時間ゼロ）
    if (hasQuizFor(sentenceId)) {
      _enterAnswering(_preparedQuestions!);
      return;
    }

    // 3-a. 事前生成が走っている最中なら、それを待つ。
    //
    // ここで別途APIを叩くと同じユーザーが2本同時に生成することになり、
    // サーバーの生成ロック（generate_quiz.go の operation lease）に弾かれて
    // 409 が返り、毎回エラー画面になる（もう一度押すと1本目が終わっていて
    // 通るので「2回目は成功する」ように見える）。
    if (isPreparingFor(sentenceId)) {
      state = const QuizGenerating();
      await _prepareInFlight;
      if (generation != _startGeneration) return;
      if (hasQuizFor(sentenceId)) {
        _enterAnswering(_preparedQuestions!);
        return;
      }
      // 事前生成が失敗していた場合だけ、下のその場生成へ落ちる。
    }

    // 3-b. 事前生成が無い・失敗した → その場で生成して開始
    state = const QuizGenerating();

    try {
      final questions = await _generateLearningQuestions(sentence);
      if (generation != _startGeneration) return;
      if (questions.length != 1 || _hasInvalidQuizChoices(questions)) {
        state = QuizError(_l10n().errQuizGenerationFailed);
        _logQuizOfferError();
        return;
      }

      _preparedSentenceId = sentenceId;
      _preparedQuestions = questions;
      _enterAnswering(questions);
    } on BackendApiRateLimitException {
      if (generation != _startGeneration) return;
      state = QuizError(_l10n().quotaQuizReached);
      _logQuizOfferError();
    } catch (e) {
      if (generation != _startGeneration) return;
      debugPrint('学習クイズ生成エラー: $e');
      state = QuizError(_l10n().errQuizGenerationFailed);
      _logQuizOfferError();
    }
  }

  /// 生成エラー画面から、元のA/Bテスト文脈を維持したまま再試行する。
  Future<void> retryLearningQuiz(ThaiSentence sentence) {
    return startLearningQuiz(sentence, offerSource: _quizOfferSource);
  }

  /// まとめクイズ（5問の復習クイズ）を生成して開始する。
  ///
  /// SRS（間隔反復）で選出された過去の例文から穴埋め問題を生成する。
  /// 途中から再開するのは [restoreSavedSummaryQuiz] の役目で、ここは常に作る。
  /// ユーザーの学習済み例文がない場合はQuizNoSentences状態に遷移。
  Future<void> generateAndStartQuiz() =>
      _pending.track(_generateAndStartQuiz());

  Future<void> _generateAndStartQuiz() async {
    _startGeneration++;
    _isLearningQuiz = false;
    _quizOfferSource = null;
    _quizOfferStartedLogged = false;
    _quizOfferAnsweredLogged = false;

    try {
      state = const QuizGenerating();
      final generated = await _generation.run(_apiService.generateQuiz);
      if (generated.isEmpty || _hasInvalidQuizChoices(generated)) {
        _reportSummaryQuizFailure(
          StateError(generated.isEmpty
              ? 'empty questions'
              : 'invalid choices: ${_describeQuestions(generated)}'),
          StackTrace.current,
        );
        state = QuizError(_l10n().errQuizGenerationFailed);
        return;
      }
      // 5問に届かない（多くは入門者。サーバーがセットの本数に合わせて
      // 2〜4問にしている）ときは、ガイドのコツ問題を1問だけ足す。
      // 足りない分を全部埋めると、入門者のサイクルを短くした意図が崩れる。
      // 端末だけで作り、スコアには入れない。
      // 最初の1セットには足さない。読んだばかりの例文のクイズに、まだ見て
      // いないガイドの問題が混ざると戸惑う。
      final questions =
          generated.length < summaryQuizSize && !(_isFirstSet?.call() ?? false)
              ? await TipQuizPicker.fill(generated, generated.length + 1)
              : generated;

      _enterAnswering(questions);
    } on BackendApiNoUserSentencesException {
      state = const QuizNoSentences();
    } on BackendApiRateLimitException {
      state = QuizError(_l10n().quotaQuizReached);
    } catch (e, stack) {
      debugPrint('クイズ生成エラー: $e');
      _reportSummaryQuizFailure(e, stack);
      state = QuizError(_l10n().errQuizGenerationFailed);
    }
  }

  /// まとめクイズの生成失敗を Crashlytics に送る（非致命）。リリース版では
  /// debugPrint が残らず、失敗の理由を追えないため。
  void _reportSummaryQuizFailure(Object error, StackTrace stack) {
    if (Firebase.apps.isEmpty) return;
    unawaited(
      FirebaseCrashlytics.instance
          .recordError(error, stack, reason: 'summary quiz generation failed')
          .catchError((_) {}),
    );
  }

  /// 弾いた問題の形式と選択肢。どの条件で落ちたかを Crashlytics で見るため。
  String _describeQuestions(List<QuizQuestion> questions) => questions
      .map((q) => '${q.quizFormat}:${q.correctAnswer}:${q.choices}')
      .join(' | ');

  /// 中断したまとめクイズを復元する。復元できたときだけ true。
  ///
  /// 終わったセットの保存はカーソルが動いた時点で落ちているので、ここに
  /// 残っているのは進行中セットのものだけ。生成はしないので、保存が無ければ
  /// 画面はそのまま。
  Future<bool> restoreSavedSummaryQuiz() async {
    final savedState = await _loadQuizState(_QuizSlot.summary);
    if (savedState == null) return false;
    _isLearningQuiz = false;
    _quizOfferSource = null;
    _quizOfferStartedLogged = false;
    _quizOfferAnsweredLogged = false;
    state = savedState;
    if (savedState is QuizAnswering) {
      _questionResponseTimer = Stopwatch()..start();
    }
    return true;
  }

  /// 全状態をリセットしてQuizInitialに戻す。
  /// メモリ上の事前生成データ・SP保存データ・UVM更新キューをすべてクリアする。
  void reset() {
    _startGeneration++;
    _preparedQuestions = null;
    _preparedSentenceId = null;
    _isLearningQuiz = false;
    _quizOfferSource = null;
    _quizOfferStartedLogged = false;
    _quizOfferAnsweredLogged = false;
    _pendingUvmUpdates.clear();
    _questionResponseTimer = null;
    unawaited(_enqueueQuizStateClear(_QuizSlot.confirmation));
    unawaited(_enqueueQuizStateClear(_QuizSlot.summary));
    state = const QuizInitial();
  }

  /// サーバーで学習記録を消す前に、送信済みの回答と事前生成の保存を完了させる。
  Future<void> settleForLearningReset() async {
    await _pending.settle();
    await Future.wait(List<Future<void>>.of(_pendingUvmUpdates));
    await _prepareInFlight;
    await _waitForQuizStateWrites();
  }

  /// クイズ問題の選択肢が有効かを検証する。
  ///
  /// 以下のいずれかに該当する場合、不正と判定:
  ///   - 選択肢の数が形式に合わない（意味当ては2〜4、それ以外は4）
  ///   - 正解がタイ語でない（英字・日本語・漢字を含む）
  ///   - 形式に応じた正解が選択肢リストに含まれていない
  ///   - 穴埋めなのに、いずれかの選択肢がタイ語でない
  /// Gemini APIが稀に不正な選択肢を返すことがあるため、この検証が必要。
  bool _hasInvalidQuizChoices(List<QuizQuestion> questions) {
    return questions.any((question) {
      // コツ問題の choices は出典の選択肢の添字。出典が今の版にあり、
      // 添字がそろっているかだけを見る。
      if (question.isTip) {
        final item = tipQuizItemById(question.tipId);
        if (item == null) return true;
        final count = TipQuizPicker.choiceCount(item);
        final expected = List.generate(count, (i) => '$i').toSet();
        return question.choices.length != count ||
            !question.choices.toSet().containsAll(expected);
      }
      // 意味当ては同じ例文の語から選択肢を作るので、語の少ない例文では
      // 4件に満たない。択を減らしてでも意味当てで出す（穴埋めにしない）。
      final minChoices = question.isMeaningChoice ? 2 : 4;
      if (question.choices.length < minChoices || question.choices.length > 4) {
        return true;
      }
      if (!_isThaiChoice(question.correctAnswer)) {
        return true;
      }
      // 並び替えの正解は「並び」なので、タイルと正しい並びが同じ語の集まりかを見る。
      // correct_answer（key_word）は ๆ の有無でタイルと表記が揺れうるので見ない。
      if (question.isWordOrder) {
        final tiles = question.choices.toSet();
        return tiles.length != question.choices.length ||
            question.wordOrderAnswer.length != question.choices.length ||
            !question.wordOrderAnswer.every(tiles.contains) ||
            question.choices.any((choice) => !_isThaiChoice(choice));
      }
      if (question.correctChoice.trim().isEmpty ||
          !question.choices.contains(question.correctChoice)) {
        return true;
      }
      if (question.choices.map((choice) => choice.trim()).toSet().length !=
          question.choices.length) {
        return true;
      }
      if (question.isMeaningChoice) {
        return question.choices.any((choice) => choice.trim().isEmpty);
      }
      return question.choices.any((choice) => !_isThaiChoice(choice));
    });
  }

  /// 選択肢のテキストがタイ語のみで構成されているかを判定する
  bool _isThaiChoice(String text) {
    final normalized = text.trim();
    return normalized.isNotEmpty &&
        _thaiScriptRegex.hasMatch(normalized) &&
        !_nonThaiChoiceRegex.hasMatch(normalized);
  }

  /// QuizAnswering状態に遷移してクイズを開始する共通メソッド。
  /// まとめクイズの場合はSPに状態を保存し、Analyticsにも開始イベントを送信する。
  void _enterAnswering(List<QuizQuestion> questions) {
    final answeringState = QuizAnswering(questions, 0, []);
    state = answeringState;
    _questionResponseTimer = Stopwatch()..start();
    if (!_isLearningQuiz) {
      unawaited(
        _enqueueQuizStateSave(_QuizSlot.summary, answeringState),
      );
    }
    _logQuizStarted(questions);
  }

  void _logQuizStarted(List<QuizQuestion> questions) {
    final category = _isLearningQuiz ? 'learning' : 'summary';
    unawaited(
      _analytics.logQuizStart(
        category: category,
        questionCount: questions.length,
        source: _quizOfferSource,
      ),
    );

    final source = _quizOfferSource;
    if (_isLearningQuiz && source != null && !_quizOfferStartedLogged) {
      _quizOfferStartedLogged = true;
      unawaited(
        _analytics.logQuizOffer(action: 'started', source: source),
      );
    }
  }

  void _logQuizOfferError() {
    final source = _quizOfferSource;
    if (!_isLearningQuiz || source == null) return;
    unawaited(_analytics.logQuizOffer(action: 'error', source: source));
  }

  /// ユーザーが選択肢を選んだときに呼ばれる回答処理。
  ///
  /// 処理の流れ:
  ///   1. 正誤判定を行い、回答履歴（answers, selectedIndices等）を更新
  ///   2. ローカルDB（quiz_results）に回答結果を保存
  ///   3. UVM APIに回答結果を非同期送信（語彙習熟度の更新）
  ///   4. 学習クイズ（1問のみ）なら即サマリーへ、まとめクイズならQuizShowResultへ遷移
  ///   5. Analyticsに回答イベントを送信
  ///
  /// [hintLevel] はヒント使用段階。UVMの習熟度計算で正解の重みを調整するために使用。
  /// [reviewedSentence] は回答前に元の例文を確認したかどうか。
  Future<void> answerQuestion(int choiceIndex,
          {int hintLevel = 0, bool reviewedSentence = false}) =>
      _pending.track(_answerQuestion(choiceIndex,
          hintLevel: hintLevel, reviewedSentence: reviewedSentence));

  /// 並び替えの回答。[order] は choices（タイル）の添字を並べた順。
  /// 回答履歴には [QuizQuestion.encodeWordOrder] で詰めて残す。
  Future<void> answerWordOrder(List<int> order, {int hintLevel = 0}) =>
      answerQuestion(QuizQuestion.encodeWordOrder(order), hintLevel: hintLevel);

  Future<void> _answerQuestion(
    int choiceIndex, {
    int hintLevel = 0,
    bool reviewedSentence = false,
  }) async {
    if (_isAnswering || state is! QuizAnswering) return;
    final s = state as QuizAnswering;
    final question = s.questions[s.index];
    final wordOrder = question.isWordOrder
        ? QuizQuestion.decodeWordOrder(choiceIndex, question.choices.length)
        : null;
    if (question.isWordOrder) {
      if (wordOrder == null) return;
    } else if (choiceIndex < 0 || choiceIndex >= question.choices.length) {
      return;
    }
    final userAnswer = wordOrder != null
        ? wordOrder.map((i) => question.choices[i]).join(' ')
        : question.choices[choiceIndex];

    _isAnswering = true;
    try {
      final responseTimer = _questionResponseTimer?..stop();
      final isCorrect = wordOrder != null
          ? question.isWordOrderCorrect(wordOrder)
          : question.choices[choiceIndex] == question.correctChoice;
      final newAnswers = [...s.answers, isCorrect];
      final newSelectedIndices = [...s.selectedIndices, choiceIndex];
      final newHintLevels = <int>[...s.hintLevels ?? const [], hintLevel];
      final newSentenceReviewFlags = <bool>[
        ...s.sentenceReviewFlags ?? const [],
        reviewedSentence,
      ];

      // 選択肢を押した事実は、DB/APIの成否に左右されない。最初のawaitより前に
      // 記録して、アプリ終了や保存エラーによる取りこぼしを避ける。
      final offerSource = _quizOfferSource;
      if (_isLearningQuiz &&
          s.index == 0 &&
          offerSource != null &&
          !_quizOfferAnsweredLogged) {
        _quizOfferAnsweredLogged = true;
        unawaited(
          _analytics.logQuizOffer(action: 'answered', source: offerSource),
        );
      }

      // コツ問題は例文・語彙に結び付かないので、正誤を見せるだけにする。
      // 回答履歴（DB）にも語彙スコア（UVM）にも入れない。
      if (question.isTip) {
        final resultState = QuizShowResult(
          s.questions,
          s.index,
          newAnswers,
          choiceIndex,
          isCorrect,
          newSelectedIndices,
          newHintLevels,
          newSentenceReviewFlags,
        );
        state = resultState;
        unawaited(_enqueueQuizStateSave(_QuizSlot.summary, resultState));
        unawaited(
          _analytics.logQuizAnswer(
            correct: isCorrect,
            category: 'summary',
            questionIndex: s.index + 1,
            quizFormat: question.quizFormat,
            responseMs: responseTimer?.elapsedMilliseconds,
          ),
        );
        return;
      }

      // ローカルDBに回答結果を保存
      final result = QuizResult(
        id: '${question.sentenceId}_${DateTime.now().millisecondsSinceEpoch}',
        sentenceId: question.sentenceId,
        questionText: question.blankText,
        correctAnswer: question.correctAnswer,
        userAnswer: userAnswer,
        isCorrect: isCorrect,
        answeredAt: DateTime.now(),
      );
      await _db.insertQuizResult(result.toDatabase());

      // UVMに回答結果を非同期送信（語彙習熟度P(know)の更新）
      final word = question.correctAnswer;
      if (word.isNotEmpty) {
        final uvmUpdate = _apiService.updateUvm(
          results: [
            {
              'word': word,
              'is_correct': isCorrect,
              'hint_level': hintLevel,
              if (reviewedSentence) 'sentence_reviewed': true,
              // 綴り4択は単語のPとは別に、音節の部品ごとの正誤も貯める。
              // どの部品を測ったかはサーバーが選択肢から計算するので、
              // 出題時の4択と選んだものを送る。
              if (question.isSpellingChoice) ...{
                'quiz_format': question.quizFormat,
                'choices': question.choices,
                'selected_answer': question.choices[choiceIndex],
              },
              // 並び替えは語順を測る形式なので、サーバーが証拠を弱める。
              if (question.isWordOrder) 'quiz_format': question.quizFormat,
            },
          ],
          quizType: _isLearningQuiz ? 'learning' : null,
        );
        _pendingUvmUpdates.add(uvmUpdate);
        unawaited(uvmUpdate.whenComplete(() {
          _pendingUvmUpdates.remove(uvmUpdate);
        }));
      }

      final resultState = QuizShowResult(
        s.questions,
        s.index,
        newAnswers,
        choiceIndex,
        isCorrect,
        newSelectedIndices,
        newHintLevels,
        newSentenceReviewFlags,
      );

      // 学習クイズは1問のみなので、回答後即サマリーへ遷移
      if (_isLearningQuiz && s.questions.length == 1) {
        await _showSummary(resultState);
      } else {
        state = resultState;
        if (!_isLearningQuiz) {
          unawaited(
            _enqueueQuizStateSave(_QuizSlot.summary, resultState),
          );
        }
      }

      unawaited(
        _analytics.logQuizAnswer(
          correct: isCorrect,
          category: _isLearningQuiz ? 'learning' : 'summary',
          questionIndex: s.index + 1,
          source: _quizOfferSource,
          quizFormat: question.quizFormat,
          srsInterval: question.srsInterval,
          responseMs: responseTimer?.elapsedMilliseconds,
        ),
      );
    } finally {
      _isAnswering = false;
    }
  }

  /// 回答結果画面から次の問題へ進む、または最終問題ならサマリーへ遷移する
  Future<void> nextQuestion() => _pending.track(_nextQuestion());

  Future<void> _nextQuestion() async {
    if (_isAdvancing || state is! QuizShowResult) return;
    final s = state as QuizShowResult;
    _isAdvancing = true;
    try {
      final nextIndex = s.index + 1;

      if (nextIndex >= s.questions.length) {
        await _showSummary(s);
      } else {
        final answeringState = QuizAnswering(
          s.questions,
          nextIndex,
          s.answers,
          s.selectedIndices,
          s.hintLevels ?? const [],
          s.sentenceReviewFlags ?? const [],
        );
        state = answeringState;
        _questionResponseTimer = Stopwatch()..start();
        if (!_isLearningQuiz) {
          unawaited(
            _enqueueQuizStateSave(_QuizSlot.summary, answeringState),
          );
        }
      }
    } finally {
      _isAdvancing = false;
    }
  }

  /// 全問回答後のサマリー画面を表示する。
  ///
  /// まとめクイズの場合、保留中のUVM更新をすべて待ってから遷移する。
  /// これにより、サマリー後にホーム画面に戻ったときの語彙スコア表示が
  /// 最新の状態になることを保証する。
  /// quiz_statsテーブルのセッション統計も更新する。
  Future<void> _showSummary(QuizShowResult s) async {
    // まとめクイズでは全UVM更新の完了を待ってからサマリーを表示
    if (!_isLearningQuiz && _pendingUvmUpdates.isNotEmpty) {
      await Future.wait(List<Future<void>>.of(_pendingUvmUpdates));
    }

    final totalCorrect = s.answers.where((a) => a).length;
    final today = _todayString();

    // 累積の正答率にはコツ問題を入れない（例文のクイズの成績だけを残す）。
    var statsCorrect = 0;
    var statsTotal = 0;
    for (var i = 0; i < s.questions.length; i++) {
      if (s.questions[i].isTip) continue;
      statsTotal++;
      if (i < s.answers.length && s.answers[i]) statsCorrect++;
    }

    // quiz_statsテーブルの累積統計を更新（連続日数の計算含む）
    await _db.updateQuizStats(
      sessionCorrect: statsCorrect,
      sessionTotal: statsTotal,
      quizDate: today,
    );
    // ほかの端末にも伝える。表示は上の端末側の値で済むので待たない。
    unawaited(QuizStatsSync.instance.recordSession(QuizSessionDelta(
      correct: statsCorrect,
      total: statsTotal,
      date: today,
    )));

    final cachedStats = await _db.getCachedQuizStats();

    final summaryState = QuizSummary(
      s.questions,
      s.answers,
      totalCorrect,
      cachedStats ?? {},
      s.selectedIndices,
      s.hintLevels,
      s.sentenceReviewFlags,
    );

    // 学習クイズはconfirmationキーに、まとめクイズはsummaryキーに保存
    if (_isLearningQuiz) {
      final sid = _preparedSentenceId;
      if (sid != null && sid.isNotEmpty) {
        unawaited(
          _enqueueQuizStateSave(_QuizSlot.confirmation, summaryState,
              sentenceId: sid),
        );
      }
      unawaited(_enqueueQuizStateClear(_QuizSlot.summary));
    } else {
      unawaited(
        _enqueueQuizStateSave(_QuizSlot.summary, summaryState),
      );
    }

    state = summaryState;
  }

  /// 同じ問題でやり直し
  void retryQuiz() {
    if (state is! QuizSummary) return;
    final questions = (state as QuizSummary).questions;
    _enterAnswering(questions);
  }

  String _todayString() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  // ==========================================================================
  // 永続化
  //
  // クイズの進行を、カーソル・段と同じ学習レコードへ保存・復元する。
  // アプリがバックグラウンドで終了された場合でも、途中から再開できる。
  // 確認クイズとまとめクイズは同じレコードの別の枠（_QuizSlot）に入る。
  // ==========================================================================

  Future<void> _enqueueQuizStateWrite(
    Future<void> Function() operation,
  ) {
    if (detached) return Future.value();
    final queued = _quizStateWriteQueue.then<void>((_) async {
      try {
        await operation();
      } catch (error, stackTrace) {
        debugPrint('クイズ状態の保存エラー: $error');
        debugPrintStack(stackTrace: stackTrace);
      }
    });
    _quizStateWriteQueue = queued;
    return queued;
  }

  Future<void> _enqueueQuizStateSave(
    _QuizSlot slot,
    QuizState quizState, {
    String? sentenceId,
  }) {
    return _enqueueQuizStateWrite(
      () => _saveQuizState(slot, quizState, sentenceId: sentenceId),
    );
  }

  /// クイズの保存・消去と同じ順番で学習レコードを書き換える。
  ///
  /// まとめクイズの前の矢印（summaryQuizTipsHeld）は、開始直前の reset() が
  /// 積んだ消去より後に書かないと、消去に上書きされて再起動で戻らない。
  Future<void> updateProgressInOrder(
    LearningProgressRecord Function(LearningProgressRecord) change,
  ) {
    return _enqueueQuizStateWrite(() => _progress.update(change));
  }

  Future<void> _enqueueQuizStateClear(_QuizSlot slot) {
    return _enqueueQuizStateWrite(() => _clearQuizState(slot));
  }

  Future<void> _waitForQuizStateWrites() => _quizStateWriteQueue;

  /// 保存完了を待つ。学習データの掃除もこの待ち行列の後で行う。
  Future<void> waitForSavedQuizWrites() => _waitForQuizStateWrites();

  static bool _containsTip(QuizState quizState) {
    final questions = switch (quizState) {
      QuizAnswering s => s.questions,
      QuizShowResult s => s.questions,
      QuizSummary s => s.questions,
      _ => const <QuizQuestion>[],
    };
    return questions.any((q) => q.isTip);
  }

  /// 現在のクイズ状態を学習レコードへ保存する。
  Future<void> _saveQuizState(
    _QuizSlot slot,
    QuizState quizState, {
    String? sentenceId,
  }) async {
    final snapshot = switch (quizState) {
      QuizAnswering s => {
          'phase': 'answering',
          if (sentenceId != null) 'sentence_id': sentenceId,
          'questions':
              s.questions.map((question) => question.toJson()).toList(),
          'index': s.index,
          'answers': s.answers,
          'selected_indices': s.selectedIndices,
          'hint_levels': s.hintLevels ?? const <int>[],
          'sentence_review_flags': s.sentenceReviewFlags ?? const <bool>[],
        },
      QuizShowResult s => {
          'phase': 'result',
          if (sentenceId != null) 'sentence_id': sentenceId,
          'questions':
              s.questions.map((question) => question.toJson()).toList(),
          'index': s.index,
          'answers': s.answers,
          'selected_indices': s.selectedIndices,
          'hint_levels': s.hintLevels ?? const <int>[],
          'sentence_review_flags': s.sentenceReviewFlags ?? const <bool>[],
        },
      QuizSummary s => {
          'phase': 'summary',
          if (sentenceId != null) 'sentence_id': sentenceId,
          'questions':
              s.questions.map((question) => question.toJson()).toList(),
          'answers': s.answers,
          'total_correct': s.totalCorrect,
          'stats': s.stats,
          'selected_indices': s.selectedIndices,
          'hint_levels': s.hintLevels ?? const <int>[],
          'sentence_review_flags': s.sentenceReviewFlags ?? const <bool>[],
        },
      _ => null,
    };
    if (snapshot == null) return;
    await _progress.update(
      (current) => switch (slot) {
        _QuizSlot.confirmation => current.copyWith(confirmationQuiz: snapshot),
        _QuizSlot.summary => current.copyWith(summaryQuiz: snapshot),
      },
    );
    // コツ問題を含むクイズは別端末へ送らない。旧版のアプリが受け取ると、
    // コツ問題を穴埋めとして描いてしまう。
    if (slot == _QuizSlot.summary && !_containsTip(quizState)) {
      _onSummaryQuizSaved?.call(snapshot);
    }
    if (slot == _QuizSlot.confirmation &&
        sentenceId != null &&
        snapshot['phase'] == 'summary') {
      _onConfirmationQuizAnswered?.call(sentenceId, snapshot);
    }
  }

  Future<void> _clearQuizState(_QuizSlot slot) async {
    await _progress.update(
      (current) => switch (slot) {
        _QuizSlot.confirmation => current.copyWith(clearConfirmation: true),
        _QuizSlot.summary => current.copyWith(clearSummaryQuiz: true),
      },
    );
  }

  /// 学習レコードからクイズ状態を復元する。
  ///
  /// 保存はカーソルと同じレコードにあり、読む1本が変わった時点で落とされる。
  /// ここで持ち主を突き合わせるのは確認クイズだけで、比べる相手も同じレコードの
  /// カーソル（[LearningProgressRecord.set]）にする。表示中の例文がカーソルから
  /// 外れている経路（起動失敗時の最新例文フォールバックなど）で、別の1本の
  /// クイズを開かないため。
  ///
  /// 復元時のフェーズ別処理:
  ///   - summary: そのままQuizSummaryとして復元
  ///   - result: 回答結果画面をスキップし、次の問題（または最終問題ならサマリー）に進める
  ///   - answering: そのままQuizAnsweringとして復元
  ///
  /// データの整合性チェック（問題数・回答数の一致、選択肢バリデーション）を行い、
  /// 不整合があればnullを返して新規生成にフォールバックさせる。
  Future<QuizState?> _loadQuizState(
    _QuizSlot slot, {
    String? sentenceId,
  }) async {
    if (detached) return null;
    try {
      await _waitForQuizStateWrites();
      final record = await _progress.load();
      final data = switch (slot) {
        _QuizSlot.confirmation => record.confirmationQuiz,
        _QuizSlot.summary => record.summaryQuiz,
      };
      if (data == null || data.isEmpty) return null;
      // 確認クイズだけは持ち主を保存に添える。まとめクイズと違い、カーソルの
      // 外にある1本（起動失敗時の最新例文フォールバックなど）にも付きうるので、
      // セットのカーソルからは導けない。
      if (slot == _QuizSlot.confirmation && data['sentence_id'] != sentenceId) {
        return null;
      }

      final phase = data['phase'];
      final rawQuestions = data['questions'];
      if (rawQuestions is! List) return null;

      final questions = rawQuestions
          .whereType<Map>()
          .map((json) => QuizQuestion.fromJson(Map<String, dynamic>.from(json)))
          .toList();
      if (questions.isEmpty || _hasInvalidQuizChoices(questions)) return null;

      // 初期版の1問確認クイズは phase を持たず、sentence_id と questions
      // だけを保存していた。未回答として移行する。
      if (phase == null) {
        if (slot != _QuizSlot.confirmation || sentenceId == null) return null;
        return QuizAnswering(questions, 0, const []);
      }

      final selectedIndices = _toIntList(data['selected_indices']);
      final hintLevels = _toIntList(data['hint_levels']);
      final sentenceReviewFlags = _toBoolList(data['sentence_review_flags']);

      if (phase == 'summary') {
        final answers = _toBoolList(data['answers']);
        if (answers.length != questions.length) return null;
        return QuizSummary(
          questions,
          answers,
          data['total_correct'] is int ? data['total_correct'] as int : 0,
          data['stats'] is Map
              ? Map<String, dynamic>.from(data['stats'] as Map)
              : <String, dynamic>{},
          selectedIndices,
          hintLevels,
          sentenceReviewFlags,
        );
      }

      // result状態で保存された場合、回答結果画面はスキップして次に進める
      if (phase == 'result') {
        final index = data['index'] is int ? data['index'] as int : 0;
        if (index < 0 || index >= questions.length) return null;
        final answers = _toBoolList(data['answers']);
        final resumeIndex = index + 1;
        if (answers.length != resumeIndex) return null;
        // 最終問題の結果だった場合はサマリーに変換
        if (resumeIndex >= questions.length) {
          final totalCorrect = answers.where((a) => a).length;
          final cachedStats = await _db.getCachedQuizStats();
          return QuizSummary(
            questions,
            answers,
            totalCorrect,
            cachedStats ?? {},
            selectedIndices,
            hintLevels,
            sentenceReviewFlags,
          );
        }
        return QuizAnswering(
          questions,
          resumeIndex,
          answers,
          selectedIndices,
          hintLevels,
          sentenceReviewFlags,
        );
      }

      // answering状態の復元
      final index = data['index'] is int ? data['index'] as int : 0;
      final answers = _toBoolList(data['answers']);
      if (index < 0 || index >= questions.length || answers.length != index) {
        return null;
      }
      return QuizAnswering(
        questions,
        index,
        answers,
        selectedIndices,
        hintLevels,
        sentenceReviewFlags,
      );
    } catch (e) {
      debugPrint('クイズ状態の読み込みエラー ($slot): $e');
      return null;
    }
  }

  List<int> _toIntList(dynamic value) {
    if (value is! List) return const [];
    return value.whereType<int>().toList();
  }

  List<bool> _toBoolList(dynamic value) {
    if (value is! List) return const [];
    return value.whereType<bool>().toList();
  }
}

// =============================================================================
// Riverpodプロバイダー定義
// =============================================================================

/// クイズコントローラーのプロバイダー。
/// UIはこのプロバイダーを通じてクイズの状態を監視し、操作を行う。
final _quizGenerationQueueProvider = Provider((ref) => QuizGenerationQueue());

/// 学習タブの流れの外で開いた例文（通知・復習タブ）の確認クイズ。
///
/// 下に残した学習タブのクイズと状態を分け、途中の問題を消さないようにする。
final detachedQuizControllerProvider =
    StateNotifierProvider<QuizController, QuizState>((ref) {
  return QuizController(
    BackendApiService(lang: () => ref.read(appLanguageProvider).code),
    ref.watch(analyticsServiceProvider),
    () => ref.read(l10nProvider),
    progressStore: ref.read(learningProgressStoreProvider),
    generationQueue: ref.read(_quizGenerationQueueProvider),
    detached: true,
  );
});

final quizControllerProvider =
    StateNotifierProvider<QuizController, QuizState>((ref) {
  return QuizController(
    BackendApiService(lang: () => ref.read(appLanguageProvider).code),
    ref.watch(analyticsServiceProvider),
    () => ref.read(l10nProvider),
    // カーソル・段と同じインスタンスを共有する。別々に持つと、同じレコードへの
    // 読み書きが二重の待ち行列になる。
    progressStore: ref.read(learningProgressStoreProvider),
    onSummaryQuizSaved: (quiz) =>
        ref.read(dailySetProvider.notifier).pushSummaryQuiz(quiz),
    onConfirmationQuizAnswered: (sentenceId, quiz) => ref
        .read(dailySetProvider.notifier)
        .pushConfirmationQuiz(sentenceId, quiz),
    isFirstSet: () => ref.read(dailySetProvider).isFirstSet,
    generationQueue: ref.read(_quizGenerationQueueProvider),
  );
});

/// クイズ累積統計のプロバイダー。
/// quiz_statsテーブルから取得した統計データ（総回答数、正答率、連続日数）を提供する。
/// ホーム画面やサマリー画面の学習進捗表示で使用。
final quizStatsProvider = FutureProvider<QuizStatsData>((ref) async {
  // ほかの端末で解いたぶんを取り込む。通信が遅くても端末の値で表示する。
  await QuizStatsSync.instance
      .pull()
      .timeout(const Duration(seconds: 3), onTimeout: () {});
  final row = await DatabaseHelper.instance.getCachedQuizStats();
  return QuizStatsData.fromDatabase(row);
});
