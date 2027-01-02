// =============================================================================
// sentence_repository.dart
// 例文リポジトリ。
// ローカルDB（SQLite）とリモートAPI（Cloud Functions）の間を仲介するリポジトリ層。
// Clean Architectureにおけるデータ層の中心。
//
// 主な責務:
//   - バックエンドAPIから例文を生成し、ローカルDBに保存
//   - ローカルDBからの例文取得（全件、最新）
//   - 例文の削除
//   - 生成ログの記録（成功/失敗）
//   - 最終生成タイムスタンプの更新
// =============================================================================

import 'package:uuid/uuid.dart';

import '../../services/firebase_auth_service.dart';
import '../../services/sentence_remote_state.dart';
import 'datasources/local/database_helper.dart';
import 'datasources/local/secure_storage_service.dart';
import 'datasources/backend_api_service.dart';
import 'models/thai_sentence.dart';
import 'models/word_breakdown.dart';

/// タイ語例文のリポジトリ
///
/// ローカルDB（SQLite）とリモートAPI（Cloud Functions）を統合的に管理する。
/// UUIDを生成して例文・単語分解にIDを付与する。
class SentenceRepository {
  final DatabaseHelper _databaseHelper;
  final BackendApiService _apiService;
  final SecureStorageService _secureStorage;
  final FirebaseAuthService _authService;
  final SentenceRemoteState _remoteState;
  final Uuid _uuid = const Uuid();

  SentenceRepository({
    DatabaseHelper? databaseHelper,
    BackendApiService? apiService,
    SecureStorageService? secureStorage,
    FirebaseAuthService? authService,
    SentenceRemoteState? remoteState,
  })  : _databaseHelper = databaseHelper ?? DatabaseHelper.instance,
        _apiService = apiService ?? BackendApiService(),
        _secureStorage = secureStorage ?? SecureStorageService.instance,
        _authService = authService ?? FirebaseAuthService.instance,
        _remoteState = remoteState ?? SentenceRemoteState();

  // ==================== Remote Operations ====================

  /// Generate a set of sentences from backend API and save them to database
  ///
  /// [count] 本をまとめて作る（1セット）。クォータ不足なら取れるぶんだけ返る。
  Future<List<ThaiSentence>> generateAndSaveSentences({
    Map<String, String?> generationParams = const {},
    int count = 1,
  }) async {
    try {
      // Ensure user is authenticated
      await _authService.ensureAuthenticated();

      // Generate sentences from backend API (no API key needed)
      final sentences = await _apiService.generateSentences(
        generationParams: generationParams,
        count: count,
      );

      final saved = <ThaiSentence>[];
      for (final sentence in sentences) {
        // 主キーはサーバーの doc ID を使う。既読（viewed）を書き戻す宛先が
        // 同じIDでないと、読んだ例文をサーバー側で既読にできない。
        // 返ってこない場合（旧サーバー）だけ端末でUUIDを振る。
        final serverId = sentence.id;
        final sentenceId =
            (serverId != null && serverId.isNotEmpty) ? serverId : _uuid.v4();
        final finalSentence = sentence.copyWith(
          id: sentenceId,
          wordBreakdowns: sentence.wordBreakdowns
              .map((wb) => wb.copyWith(id: _uuid.v4(), sentenceId: sentenceId))
              .toList(),
        );

        saved.add(finalSentence);
      }

      // サーバーはセット全体のクォータを一括消費するため、ローカルも同じ
      // トランザクション境界で保存する。途中失敗で1〜4本だけ残さない。
      await _databaseHelper.insertSentencesWithWordBreakdowns([
        for (final sentence in saved)
          (
            sentence: sentence.toDatabase(),
            wordBreakdowns:
                sentence.wordBreakdowns.map((wb) => wb.toDatabase()).toList(),
          ),
      ]);

      // Update last generation timestamp
      await _secureStorage.saveLastGenerationTimestamp(DateTime.now());

      // Log successful generation
      await _logGeneration(success: true, tokensUsed: null);

      return saved;
    } on BackendApiException catch (e) {
      // Log failed generation
      await _logGeneration(
        success: false,
        errorMessage: e.message,
        tokensUsed: null,
      );
      rethrow;
    } catch (e) {
      // Log failed generation
      await _logGeneration(
        success: false,
        errorMessage: e.toString(),
        tokensUsed: null,
      );
      throw RepositoryException('Failed to generate sentence: $e');
    }
  }

  // ==================== Local Database Operations ====================

  /// Save a sentence to the database
  Future<void> saveSentence(ThaiSentence sentence) async {
    try {
      await _databaseHelper.insertSentenceWithWordBreakdowns(
        sentence: sentence.toDatabase(),
        wordBreakdowns:
            sentence.wordBreakdowns.map((wb) => wb.toDatabase()).toList(),
      );
    } catch (e) {
      throw RepositoryException('Failed to save sentence: $e');
    }
  }

  /// Check whether a sentence is already stored locally
  Future<bool> sentenceExists(String id) async {
    try {
      return await _databaseHelper.sentenceExists(id);
    } catch (e) {
      throw RepositoryException('Failed to check sentence: $e');
    }
  }

  /// ユーザーが消した例文か（Firestore から取り込み直さない）
  Future<bool> isSentenceDeleted(String id) async {
    try {
      return await _databaseHelper.isSentenceDeleted(id);
    } catch (e) {
      throw RepositoryException('Failed to check deleted sentence: $e');
    }
  }

  /// 端末に例文が1件も無いか
  Future<bool> hasNoSentences() async {
    try {
      return !await _databaseHelper.hasAnySentence();
    } catch (e) {
      throw RepositoryException('Failed to check sentences: $e');
    }
  }

  /// 例文も削除記録も無い、まっさらな端末か（再インストール・アカウント切替の直後）。
  Future<bool> hasNoLocalHistory() async {
    try {
      return !await _databaseHelper.hasAnySentence() &&
          !await _databaseHelper.hasAnyDeletedSentence();
    } catch (e) {
      throw RepositoryException('Failed to check sentences: $e');
    }
  }

  /// Get a sentence by ID from the local database
  Future<ThaiSentence?> getSentenceById(String id) async {
    try {
      final sentenceMap = await _databaseHelper.getSentenceById(id);
      if (sentenceMap == null) return null;

      final wordBreakdownMaps =
          await _databaseHelper.getWordBreakdownsBySentenceId(id);
      final wordBreakdowns = wordBreakdownMaps
          .map((map) => WordBreakdown.fromDatabase(map))
          .toList();

      return ThaiSentence.fromDatabase(sentenceMap, wordBreakdowns);
    } catch (e) {
      throw RepositoryException('Failed to get sentence by ID: $e');
    }
  }

  /// 進行位置の再構成用。クイズに答えた記録のある例文IDを絞り込む。
  Future<Set<String>> answeredSentenceIds(List<String> ids) async {
    try {
      return await _databaseHelper.answeredSentenceIds(ids);
    } catch (e) {
      // 推定に使うだけなので、読めなければ「答えた記録なし」で先へ進める。
      return const {};
    }
  }

  /// クイズに1度でも正解した例文のID。
  Future<Set<String>> clearedSentenceIds() =>
      _databaseHelper.clearedSentenceIds();

  /// Get all sentences from the database
  Future<List<ThaiSentence>> getAllSentences() async {
    try {
      final sentenceMaps = await _databaseHelper.getAllSentences();
      if (sentenceMaps.isEmpty) return [];
      final wordsBySentence = <String, List<WordBreakdown>>{};
      for (final row in await _databaseHelper.getAllWordBreakdowns()) {
        final word = WordBreakdown.fromDatabase(row);
        final owner = word.sentenceId;
        if (owner != null) {
          (wordsBySentence[owner] ??= []).add(word);
        }
      }
      final sentences = <ThaiSentence>[];

      for (var sentenceMap in sentenceMaps) {
        final sentenceId = sentenceMap['id'] as String;
        final wordBreakdowns = wordsBySentence[sentenceId] ?? [];

        sentences.add(ThaiSentence.fromDatabase(sentenceMap, wordBreakdowns));
      }

      return sentences;
    } catch (e) {
      throw RepositoryException('Failed to get sentences: $e');
    }
  }

  /// Get the most recent sentence
  Future<ThaiSentence?> getMostRecentSentence() async {
    try {
      final sentenceMap = await _databaseHelper.getMostRecentSentence();
      if (sentenceMap == null) return null;

      final sentenceId = sentenceMap['id'] as String;
      final wordBreakdownMaps =
          await _databaseHelper.getWordBreakdownsBySentenceId(sentenceId);
      final wordBreakdowns = wordBreakdownMaps
          .map((map) => WordBreakdown.fromDatabase(map))
          .toList();

      return ThaiSentence.fromDatabase(sentenceMap, wordBreakdowns);
    } catch (e) {
      throw RepositoryException('Failed to get most recent sentence: $e');
    }
  }

  /// Delete a sentence
  ///
  /// ほかの端末でも消えるよう Firestore にも削除を書く。
  Future<void> deleteSentence(String id) async {
    await applyRemoteDeletion(id);
    _remoteState.markDeleted([id]);
  }

  /// ほかの端末で消された例文を端末からも消す。Firestore には書き戻さない。
  Future<void> applyRemoteDeletion(String id) async {
    try {
      await _databaseHelper.deleteSentence(id);
    } catch (e) {
      throw RepositoryException('Failed to delete sentence: $e');
    }
  }

  /// Toggle favorite status
  ///
  /// ほかの端末にも伝わるよう Firestore にも書く。
  Future<void> toggleFavorite(String id, bool isFavorite) async {
    await applyRemoteFavorite(id, isFavorite);
    _remoteState.markFavorite(id, isFavorite);
  }

  /// ほかの端末で付け外ししたお気に入りを端末に写す。Firestore には書き戻さない。
  Future<void> applyRemoteFavorite(String id, bool isFavorite) async {
    try {
      await _databaseHelper.updateSentenceFavorite(id, isFavorite);
    } catch (e) {
      throw RepositoryException('Failed to toggle favorite: $e');
    }
  }

  /// Delete all sentences
  Future<void> deleteAllSentences() async {
    final List<String> ids;
    try {
      ids = await _databaseHelper.getAllSentenceIds();
      await _databaseHelper.deleteAllSentences();
    } catch (e) {
      throw RepositoryException('Failed to delete all sentences: $e');
    }
    _remoteState.markDeleted(ids);
  }

  /// Get total sentence count
  Future<int> getSentenceCount() async {
    try {
      return await _databaseHelper.getSentenceCount();
    } catch (e) {
      throw RepositoryException('Failed to get sentence count: $e');
    }
  }

  /// Log a generation attempt
  Future<void> _logGeneration({
    required bool success,
    String? errorMessage,
    int? tokensUsed,
  }) async {
    try {
      final log = {
        'id': _uuid.v4(),
        'generated_at': DateTime.now().millisecondsSinceEpoch,
        'success': success ? 1 : 0,
        'error_message': errorMessage,
        'api_tokens_used': tokensUsed,
      };
      await _databaseHelper.insertGenerationLog(log);
    } catch (e) {
      // Ignore logging errors
    }
  }

  // ==================== Cleanup ====================

  /// Clean up resources
  void dispose() {
    _apiService.dispose();
  }
}

/// Custom exception for repository operations
class RepositoryException implements Exception {
  final String message;

  RepositoryException(this.message);

  @override
  String toString() => 'RepositoryException: $message';
}
