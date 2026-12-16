import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/l10n_provider.dart';
import '../../l10n/app_localizations.dart';
import '../../data/datasources/local/database_helper.dart';
import '../../data/datasources/local/secure_storage_service.dart';
import '../../data/datasources/backend_api_service.dart';
import '../../data/models/thai_sentence.dart';
import '../../data/sentence_repository.dart';
import '../../domain/delete_sentence_usecase.dart';
import '../../domain/generate_sentence_usecase.dart';
import '../../domain/get_sentences_usecase.dart';
import '../../services/analytics_service.dart';
import '../../services/firebase_auth_service.dart';
import '../../services/pending_operations.dart';
import '../../services/sentence_view_marker.dart';
import 'analytics_provider.dart';
import 'remaining_quota_provider.dart';
import 'settings_provider.dart';

typedef GenerateSentenceCallback = Future<List<ThaiSentence>> Function({
  Map<String, String?> generationParams,
  int count,
});

/// 1セットの本数。例文 → 確認クイズ →（learningSetSize本）→ まとめクイズ で一巡。
///
/// 毎日配信もアプリからの生成もこの本数でまとめる。サーバー側の
/// `internal/sentence.SetSize` と必ず一致させること。
const int learningSetSize = 5;

/// [learningSetSize] へ戻す語彙スコア。
const int beginnerRampVocab = 50;

/// ヒアリング（interview.level）ごとの最初のセットの本数。載っていない回答
/// （chars / conv / 未回答）は最初から [learningSetSize]。サーバーの
/// `beginnerStartSizes` と同じ値にすること。
const Map<String, int> beginnerStartSetSizes = {
  'none': 2, // まったく初めて
  'words': 3, // 単語や挨拶はわかる
};

/// そのユーザーの1セットの本数。users/{uid} の中身から決める。
///
/// サーバーの `internal/sentence.SetSizeFor` と必ず同じ式にすること。生成・配信の
/// 本数はサーバーが決めるので、こちらは「読みかけの長いセットを縮める」ためだけに
/// 使う（DailySetController.shrinkActiveSet）。
/// 入門者は [beginnerStartSetSizes] の本数から始め、語彙スコア
/// [beginnerRampVocab] で [learningSetSize] に届くよう等間隔に増やす。
/// none は 0〜16 → 2本、17〜33 → 3本、34〜49 → 4本。words は 0〜24 → 3本、
/// 25〜49 → 4本。
int learningSetSizeFor(Map<String, dynamic>? userData) {
  final interview = userData?['interview'];
  final level = interview is Map ? interview['level'] : null;
  final start = beginnerStartSetSizes[level];
  if (start == null) return learningSetSize;
  final raw = userData?['estimated_vocab'];
  final vocab = raw is num ? raw.toInt().clamp(0, beginnerRampVocab) : 0;
  if (vocab >= beginnerRampVocab) return learningSetSize;
  return start + vocab * (learningSetSize - start) ~/ beginnerRampVocab;
}

typedef GetMostRecentSentenceCallback = Future<ThaiSentence?> Function();

// ==================== Repository Provider ====================

/// Provider for sentence repository
final sentenceRepositoryProvider = Provider<SentenceRepository>((ref) {
  return SentenceRepository(
    databaseHelper: DatabaseHelper.instance,
    apiService: BackendApiService(
      lang: () => ref.read(appLanguageProvider).code,
    ),
    secureStorage: SecureStorageService.instance,
    authService: FirebaseAuthService.instance,
  );
});

// ==================== Use Case Providers ====================

/// Provider for generate sentence use case
final generateSentenceUseCaseProvider =
    Provider<GenerateSentenceUseCase>((ref) {
  final repository = ref.watch(sentenceRepositoryProvider);
  return GenerateSentenceUseCase(repository);
});

/// Provider for get sentences use case
final getSentencesUseCaseProvider = Provider<GetSentencesUseCase>((ref) {
  final repository = ref.watch(sentenceRepositoryProvider);
  return GetSentencesUseCase(repository);
});

/// Provider for delete sentence use case
final deleteSentenceUseCaseProvider = Provider<DeleteSentenceUseCase>((ref) {
  final repository = ref.watch(sentenceRepositoryProvider);
  return DeleteSentenceUseCase(repository);
});

// ==================== State Providers ====================

/// Provider for all sentences
final allSentencesProvider = FutureProvider<List<ThaiSentence>>((ref) async {
  final useCase = ref.watch(getSentencesUseCaseProvider);
  return await useCase.execute();
});

/// Provider for sentence count
final sentenceCountProvider = FutureProvider<int>((ref) async {
  final useCase = ref.watch(getSentencesUseCaseProvider);
  return await useCase.getCount();
});

// ==================== Sentence Controller ====================

/// Controller for managing sentence operations
class SentenceController extends StateNotifier<SentenceState> {
  final _pending = PendingOperations();
  Future<void> settleForLearningReset() => _pending.settle();
  final GenerateSentenceUseCase _generateUseCase;
  final GetSentencesUseCase _getUseCase;
  final DeleteSentenceUseCase _deleteUseCase;
  final AnalyticsService _analytics;
  final String Function() _currentTier;
  final String? Function() _currentTopic;
  final bool Function() _isTrialActive;

  /// 文言は言語設定に追従させたいので、値ではなく都度引く関数を持つ。
  final L10n Function() _l10n;
  final GenerateSentenceCallback? _generateSentenceOverride;
  final GetMostRecentSentenceCallback? _getMostRecentSentenceOverride;

  /// 表示した例文をサーバーへ既読として返す。まとめクイズが未読の例文を
  /// 出さないために要る（sentence_view_marker.dart）。
  final SentenceViewMarker _viewMarker;

  SentenceController(
    this._generateUseCase,
    this._getUseCase,
    this._deleteUseCase,
    this._analytics,
    this._currentTier,
    this._currentTopic,
    this._isTrialActive,
    this._l10n, {
    GenerateSentenceCallback? generateSentence,
    GetMostRecentSentenceCallback? getMostRecentSentence,
    SentenceViewMarker? viewMarker,
  })  : _generateSentenceOverride = generateSentence,
        _getMostRecentSentenceOverride = getMostRecentSentence,
        _viewMarker = viewMarker ?? SentenceViewMarker.instance,
        // 起動直後は「まだ読み込んでいない」＝読み込み中。区別しても画面の
        // 出し分けは同じで、分岐が1つ増えるだけだった。
        super(const SentenceStateLoading());

  /// トライアル中（free かつトライアル有効）か
  bool get _trialActive => _currentTier() != 'premium' && _isTrialActive();

  /// Generate a new sentence
  ///
  /// テーマ（topic）の扱いは tier で決まる:
  /// free = おまかせ / premium・トライアル中 = ユーザー設定を反映。
  /// [count] 本をまとめて作る（1セット）。既定は1本。
  Future<void> generateSentence({
    Map<String, String?> generationParams = const {},
    int count = 1,
  }) async {
    state = const SentenceStateLoading();
    await _generate(
      generationParams: generationParams,
      source: count > 1 ? 'manual_set' : 'manual_single',
      count: count,
    );
  }

  /// tier 判定・トライアル消費後処理を共通化した生成本体。
  /// 呼び出し側で Loading 状態にしておくこと。
  ///
  /// [fallbackToRecentOnError] が true の場合、想定外エラー時はエラー表示ではなく
  /// 既存の最新例文（なければ空状態）にフォールバックする。自動生成経路で
  /// 起動直後にエラー画面を出さないための挙動。
  Future<void> _generate({
    required Map<String, String?> generationParams,
    required String source,
    bool fallbackToRecentOnError = false,
    int count = 1,
  }) async {
    final trialActive = _trialActive;

    try {
      final requestFirstSet = count > 1 && await _hasNoLocalSentence();
      final sentences = await _executeGenerateSentence(
        generationParams: {
          ..._effectiveGenerationParams(generationParams, trialActive),
          if (requestFirstSet) 'first_set': 'true',
        },
        count: count,
      );
      // 表示するのは1本目。残りはセットとして状態に載せ、消化カーソル
      // （dailySetProvider）が拾う。
      _show(
        sentences.first,
        generated: true,
        generatedSet: sentences,
        firstSet: sentences.first.isFirstSet,
      );
      _logGenerateSentence(
        count: sentences.length,
        source: source,
        topicApplied: trialActive,
      );
    } on GenerateSentenceException catch (e) {
      state = SentenceStateError(e.getUserMessage(_l10n()));
    } catch (e) {
      if (!fallbackToRecentOnError) {
        state = SentenceStateError(_l10n().errUnexpected('$e'));
        return;
      }
      // 生成失敗時は既存の最新例文を表示、なければサンプル表示
      final recent = await _executeGetMostRecentSentence();
      if (recent != null) {
        _show(recent);
      } else {
        state = const SentenceStateEmpty();
      }
    }
  }

  /// 端末に例文がまだ1つも無いか。
  ///
  /// このときだけ、初めて使う人の最初の1セット（例文1つ）をサーバーに頼む。
  /// 再インストールなどでも空になるので、本当に初めてかはサーバーが決め、
  /// 違えば普段の本数が返る。
  Future<bool> _hasNoLocalSentence() async {
    try {
      return await _executeGetMostRecentSentence() == null;
    } catch (_) {
      return false;
    }
  }

  // サーバー側 (_effective_generation_params) でも同じフィルタあり
  Map<String, String?> _effectiveGenerationParams(
    Map<String, String?> generationParams,
    bool premiumTrial,
  ) {
    // トライアル中は premium 相当の扱い（テーマ維持＋フラグ送信）
    if (premiumTrial) {
      final trialParams = Map<String, String?>.from(generationParams);
      trialParams['premium_trial'] = 'true';
      return trialParams;
    }
    if (_currentTier() == 'premium') {
      return generationParams;
    }
    final effectiveParams = Map<String, String?>.from(generationParams);
    effectiveParams.remove('topic');
    return effectiveParams;
  }

  /// ロードのやり直しを宣言する。
  ///
  /// 読み込み元（配信の取り込み・Firestore フラグ）を確かめる前に立てる。
  /// 前回の表示・エラーを残したまま待たせると、いま何を待っているのか
  /// 画面から分からない。
  void markLoading() {
    state = const SentenceStateLoading();
  }

  /// Load the most recent sentence
  Future<void> loadMostRecent() async {
    state = const SentenceStateLoading();

    try {
      final sentence = await _executeGetMostRecentSentence();
      if (sentence != null) {
        _show(sentence);
      } else {
        state = const SentenceStateEmpty();
      }
    } catch (e) {
      state = SentenceStateError(_l10n().errLoadFailed);
    }
  }

  /// Firestoreフラグに基づき、未生成なら1件自動生成、済みなら最新を表示
  ///
  /// [resumeFirstSet] は、最初の1セットを作ったのに応答が届かず、例文だけが
  /// 同期で端末に入ったとき。その1本を最初のセットとして始める。
  Future<void> loadOrGenerateToday({
    required bool dailySentenceGenerated,
    Map<String, String?> generationParams = const {},
    bool resumeFirstSet = false,
  }) async {
    state = const SentenceStateLoading();

    try {
      if (dailySentenceGenerated) {
        // 今日生成済み → 最新を表示
        final recent = await _executeGetMostRecentSentence();
        if (recent != null) {
          if (resumeFirstSet) {
            _show(
              recent,
              generated: true,
              generatedSet: [recent],
              firstSet: true,
            );
          } else {
            _show(recent);
          }
          return;
        }
        // ローカルDBが空（再インストール等） → フラグを無視して生成を試みる
      }

      // 未生成 → 1セット生成
      await _generate(
        generationParams: generationParams,
        source: 'daily_auto',
        fallbackToRecentOnError: true,
        count: learningSetSize,
      );
    } catch (e) {
      state = SentenceStateError(_l10n().errLoadFailed);
    }
  }

  /// 通知から受け取った例文を直接表示する
  void showSentence(ThaiSentence sentence) {
    _show(sentence);
  }

  /// 例文を画面へ載せ、既読として記録する。
  ///
  /// 表示するのは常に1本だけ。[generatedSet] の残りは待機列へ回るので
  /// 既読にはしない（読む番が来たときにここを通る）。
  void _show(
    ThaiSentence sentence, {
    bool generated = false,
    List<ThaiSentence> generatedSet = const [],
    bool firstSet = false,
  }) {
    state = SentenceStateSuccess(
      sentence,
      generated: generated,
      generatedSet: generatedSet,
      firstSet: firstSet,
    );
    _viewMarker.markViewed(sentence.id);
  }

  void reset() => state = const SentenceStateEmpty();

  /// Delete a sentence
  Future<void> deleteSentence(String id) async {
    try {
      await _deleteUseCase.execute(id);
      // If the deleted sentence is the current one, clear the state
      if (state is SentenceStateSuccess) {
        final current = (state as SentenceStateSuccess).sentence;
        if (current.id == id) {
          state = const SentenceStateEmpty();
        }
      }
    } on DeleteSentenceException catch (e) {
      throw Exception(e.message);
    }
  }

  /// Delete all sentences
  Future<void> deleteAllSentences() async {
    try {
      await _deleteUseCase.deleteAll();
      state = const SentenceStateEmpty();
    } on DeleteSentenceException catch (e) {
      throw Exception(e.message);
    }
  }

  Future<List<ThaiSentence>> _executeGenerateSentence({
    Map<String, String?> generationParams = const {},
    int count = 1,
  }) {
    final generate = _generateSentenceOverride ?? _generateUseCase.execute;
    return _pending
        .track(generate(generationParams: generationParams, count: count));
  }

  Future<ThaiSentence?> _executeGetMostRecentSentence() {
    final getMostRecent =
        _getMostRecentSentenceOverride ?? _getUseCase.getMostRecent;
    return _pending.track(getMostRecent());
  }

  /// [topicApplied] はトライアル適用で free ユーザーにもテーマが効いたか。
  /// premium 判定だけで絞るとトライアル分の topic が欠測するため明示的に渡す。
  void _logGenerateSentence({
    required int count,
    required String source,
    bool topicApplied = false,
  }) {
    // provider 側で tier/topic を読むことで、UI からイベント文脈を組み立てなくて済む。
    final tier = _currentTier();
    unawaited(
      _analytics.logGenerateSentence(
        tier: tier,
        topic: (tier == 'premium' || topicApplied) ? _currentTopic() : null,
        source: source,
        count: count,
      ),
    );
  }
}

/// Provider for sentence controller
final sentenceControllerProvider =
    StateNotifierProvider<SentenceController, SentenceState>((ref) {
  final generateUseCase = ref.watch(generateSentenceUseCaseProvider);
  final getUseCase = ref.watch(getSentencesUseCaseProvider);
  final deleteUseCase = ref.watch(deleteSentenceUseCaseProvider);
  final analytics = ref.watch(analyticsServiceProvider);

  return SentenceController(
    generateUseCase,
    getUseCase,
    deleteUseCase,
    analytics,
    () => ref.read(effectivePremiumProvider) ? 'premium' : 'free',
    () => ref.read(generationParamsProvider)['topic'],
    () => ref.read(trialActiveProvider),
    () => ref.read(l10nProvider),
  );
});

// ==================== Sentence State ====================

/// State for sentence operations
abstract class SentenceState {
  const SentenceState();
}

/// Loading state
class SentenceStateLoading extends SentenceState {
  const SentenceStateLoading();
}

/// Success state with sentence
class SentenceStateSuccess extends SentenceState {
  final ThaiSentence sentence;
  final bool generated;

  /// 今回まとめて生成した全部（1本目が [sentence]）。生成以外の経路では空。
  final List<ThaiSentence> generatedSet;

  /// [generatedSet] が、初めて使う人の最初の1セット（例文1つ）か。
  final bool firstSet;

  const SentenceStateSuccess(
    this.sentence, {
    this.generated = false,
    this.generatedSet = const [],
    this.firstSet = false,
  });
}

/// Error state
class SentenceStateError extends SentenceState {
  final String message;

  const SentenceStateError(this.message);
}

/// Empty state (no sentences)
class SentenceStateEmpty extends SentenceState {
  const SentenceStateEmpty();
}
