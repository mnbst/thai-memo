// =============================================================================
// database_helper.dart
// SQLiteデータベースの管理クラス。
// アプリのローカルデータ（例文、単語分解、生成ログ、クイズ結果、クイズ統計）を管理する。
// シングルトンパターンで1つのDBインスタンスを共有。
// テーブル定義はDatabaseConstantsクラスに集約されている。
//
// テーブル構成:
//   - sentences: タイ語例文
//   - word_breakdowns: 例文の単語分解（sentencesにFK、CASCADE DELETE）
//   - generation_logs: 例文生成の成功/失敗ログ
//   - quiz_results: クイズの回答結果
//   - quiz_stats: クイズ統計のキャッシュ（1行のみ）
//
// マイグレーション履歴:
//   v1→v2: syllables_jsonカラム追加
//   v2→v3: DB全体リビルド（声調データ修正）
//   v3→v4: situation→topicリネーム、styleカラム追加
//   v4→v5: quiz_resultsテーブル追加
//   v5→v6: quiz_statsテーブル追加
//   v7→v8: generation_tierカラム追加
//   v8→v9: target_wordsカラム追加
//   v9→v10: word_breakdowns.notesカラム追加
//   v15→v16: daily_activity.rescuedカラム追加
// =============================================================================

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../../../core/config/app_config.dart';
import '../../../core/database_constants.dart';

/// SQLiteデータベースのCRUD操作を管理するヘルパークラス（シングルトン）
class DatabaseHelper {
  DatabaseHelper._privateConstructor();
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  static Database? _database;

  /// Get database instance (singleton)
  Future<Database> get database async {
    if (_database != null) {
      await _ensureLatestSchema(_database!);
      return _database!;
    }
    _database = await _initDatabase();
    await _ensureLatestSchema(_database!);
    return _database!;
  }

  /// Initialize the database
  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), AppConfig.databaseName);
    return await openDatabase(
      path,
      version: AppConfig.databaseVersion,
      onCreate: _onCreate,
      onConfigure: _onConfigure,
      onUpgrade: _onUpgrade,
    );
  }

  /// 例文が1件でも存在するか（アップデート時の既存ユーザー判定に使用）
  Future<bool> hasAnySentence() async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT EXISTS(SELECT 1 FROM ${DatabaseConstants.tableSentences}) AS e',
    );
    return (result.first['e'] as int? ?? 0) == 1;
  }

  Future<bool> hasAnyDeletedSentence() async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT EXISTS(SELECT 1 FROM ${DatabaseConstants.tableDeletedSentences}) AS e',
    );
    return (result.first['e'] as int? ?? 0) == 1;
  }

  /// Configure database (enable foreign keys)
  Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  /// Create tables when database is first created
  Future<void> _onCreate(Database db, int version) async {
    // Create all tables
    for (String statement in DatabaseConstants.createTableStatements) {
      await db.execute(statement);
    }

    // Create all indexes
    for (String statement in DatabaseConstants.createIndexStatements) {
      await db.execute(statement);
    }
  }

  /// Handle database upgrades
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Migrate from version 1 to 2: Add syllables_json column
    if (oldVersion < 2) {
      await db.execute('''
        ALTER TABLE ${DatabaseConstants.tableWordBreakdowns}
        ADD COLUMN ${DatabaseConstants.columnSyllablesJson} TEXT
      ''');
    }

    // Migrate from version 2 to 3: Rebuild database (maiTri/maiChattawa cleanup)
    if (oldVersion < 3) {
      await db.execute(
          'DROP TABLE IF EXISTS ${DatabaseConstants.tableWordBreakdowns}');
      await db
          .execute('DROP TABLE IF EXISTS ${DatabaseConstants.tableSentences}');
      await db.execute(
          'DROP TABLE IF EXISTS ${DatabaseConstants.tableGenerationLogs}');
      await db.execute('DROP TABLE IF EXISTS app_settings');

      for (String statement in DatabaseConstants.createTableStatements) {
        await db.execute(statement);
      }
      for (String statement in DatabaseConstants.createIndexStatements) {
        await db.execute(statement);
      }
      // createTableStatements is always the latest schema — skip all further migrations
      return;
    }

    // Migrate from version 3 to 4: Rename situation→topic, add style column
    if (oldVersion < 4) {
      await db.execute('''
        ALTER TABLE ${DatabaseConstants.tableSentences}
        RENAME COLUMN situation TO ${DatabaseConstants.columnTopic}
      ''');
      await db.execute('''
        ALTER TABLE ${DatabaseConstants.tableSentences}
        ADD COLUMN ${DatabaseConstants.columnStyle} TEXT
      ''');
    }

    // Migrate from version 4 to 5: Add quiz_results table
    if (oldVersion < 5) {
      await db.execute(DatabaseConstants.createQuizResultsTable);
      await db.execute(DatabaseConstants.createIndexQuizResultsAnsweredAt);
    }

    // Migrate from version 5 to 6: Add quiz_stats table
    if (oldVersion < 6) {
      await db.execute(DatabaseConstants.createQuizStatsTable);
    }

    // Migrate from version 6 to 7: Add daily_activity + streak_stats tables
    if (oldVersion < 7) {
      await db.execute(DatabaseConstants.createDailyActivityTable);
      await db.execute(DatabaseConstants.createStreakStatsTable);
    }

    // Migrate from version 7 to 8: Add per-sentence generation tier
    if (oldVersion < 8) {
      await _addColumnIfMissing(
        db,
        DatabaseConstants.tableSentences,
        DatabaseConstants.columnGenerationTier,
        'TEXT',
      );
    }

    // Migrate from version 8 to 9: Add target_words column
    if (oldVersion < 9) {
      await _addColumnIfMissing(
        db,
        DatabaseConstants.tableSentences,
        DatabaseConstants.columnTargetWords,
        'TEXT',
      );
    }

    // Migrate from version 9 to 10: Add notes column for target word explanations
    if (oldVersion < 10) {
      await _addColumnIfMissing(
        db,
        DatabaseConstants.tableWordBreakdowns,
        DatabaseConstants.columnWordNotes,
        'TEXT',
      );
    }

    // Migrate from version 10 to 11: Add is_favorite column
    if (oldVersion < 11) {
      await _addColumnIfMissing(
        db,
        DatabaseConstants.tableSentences,
        DatabaseConstants.columnIsFavorite,
        'INTEGER DEFAULT 0',
      );
    }

    // Migrate from version 11 to 12: Add pronunciation practice tables
    if (oldVersion < 12) {
      await db.execute(
        DatabaseConstants.createPronunciationAttemptsTable
            .replaceFirst('CREATE TABLE', 'CREATE TABLE IF NOT EXISTS'),
      );
      await db.execute(
        DatabaseConstants.createToneStatsTable
            .replaceFirst('CREATE TABLE', 'CREATE TABLE IF NOT EXISTS'),
      );
      await db.execute(
        DatabaseConstants.createSpeakerPitchProfileTable
            .replaceFirst('CREATE TABLE', 'CREATE TABLE IF NOT EXISTS'),
      );
      await db.execute(
        DatabaseConstants.createIndexPronunciationAttemptedAt
            .replaceFirst('CREATE INDEX', 'CREATE INDEX IF NOT EXISTS'),
      );
    }

    // Migrate from version 12 to 13: Add deleted_sentences table
    if (oldVersion < 13) {
      await db.execute(
        DatabaseConstants.createDeletedSentencesTable
            .replaceFirst('CREATE TABLE', 'CREATE TABLE IF NOT EXISTS'),
      );
    }

    // Migrate from version 13 to 14: Add vocab_progress table
    if (oldVersion < 14) {
      await db.execute(
        DatabaseConstants.createVocabProgressTable
            .replaceFirst('CREATE TABLE', 'CREATE TABLE IF NOT EXISTS'),
      );
    }

    // Migrate from version 14 to 15: 保存済みの例文の読みを直す
    if (oldVersion < 15) {
      await _fixPronunciations(db, _pronunciationFixesV15);
    }

    // Migrate from version 15 to 16: 連続日数の救済日
    if (oldVersion < 16) {
      await _addColumnIfMissing(
        db,
        DatabaseConstants.tableDailyActivity,
        DatabaseConstants.columnRescued,
        'INTEGER NOT NULL DEFAULT 0',
      );
    }
  }

  /// v15 で直す読み（語・旧・新）。サーバーの読み変換が ภูมิ の連結母音を
  /// 読まず phuum-sàat と出していた（2026-11-29 に修正、音声は phuu-mí-sàat）。
  static const _pronunciationFixesV15 = [
    ('ภูมิศาสตร์', 'phuum-sàat', 'phuu-mí-sàat'),
  ];

  /// 語の読みと、その語を含む文の読みの中の旧表記を置き換える。
  Future<void> _fixPronunciations(
    Database db,
    List<(String, String, String)> fixes,
  ) async {
    for (final (word, oldPron, newPron) in fixes) {
      await db.update(
        DatabaseConstants.tableWordBreakdowns,
        {DatabaseConstants.columnWordPronunciation: newPron},
        where: '${DatabaseConstants.columnWordText} = ? AND '
            '${DatabaseConstants.columnWordPronunciation} = ?',
        whereArgs: [word, oldPron],
      );
      await db.rawUpdate(
        'UPDATE ${DatabaseConstants.tableSentences} '
        'SET ${DatabaseConstants.columnPronunciation} = '
        'REPLACE(${DatabaseConstants.columnPronunciation}, ?, ?) '
        'WHERE ${DatabaseConstants.columnThaiText} LIKE ?',
        [oldPron, newPron, '%$word%'],
      );
    }
  }

  // ==================== Vocab Progress ====================

  Future<List<Map<String, dynamic>>> getVocabProgress() async {
    final db = await database;
    return db.query(DatabaseConstants.tableVocabProgress);
  }

  Future<void> upsertVocabProgress(List<Map<String, dynamic>> rows) async {
    if (rows.isEmpty) return;
    final db = await database;
    final batch = db.batch();
    for (final row in rows) {
      batch.insert(
        DatabaseConstants.tableVocabProgress,
        row,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<void> clearVocabProgress() async {
    final db = await database;
    await db.delete(DatabaseConstants.tableVocabProgress);
  }

  // ==================== Sentences CRUD Operations ====================

  Future<void> _addColumnIfMissing(
    Database db,
    String table,
    String column,
    String definition,
  ) async {
    final columns = await db.rawQuery('PRAGMA table_info($table)');
    final exists = columns.any((row) => row['name'] == column);
    if (exists) return;

    await db.execute('ALTER TABLE $table ADD COLUMN $column $definition');
  }

  Future<void> _ensureLatestSchema(Database db) async {
    await _addColumnIfMissing(
      db,
      DatabaseConstants.tableSentences,
      DatabaseConstants.columnGenerationTier,
      'TEXT',
    );
    await _addColumnIfMissing(
      db,
      DatabaseConstants.tableSentences,
      DatabaseConstants.columnTargetWords,
      'TEXT',
    );
    await _addColumnIfMissing(
      db,
      DatabaseConstants.tableWordBreakdowns,
      DatabaseConstants.columnWordNotes,
      'TEXT',
    );
    await _addColumnIfMissing(
      db,
      DatabaseConstants.tableSentences,
      DatabaseConstants.columnIsFavorite,
      'INTEGER DEFAULT 0',
    );
  }

  /// Insert a new sentence
  Future<int> insertSentence(Map<String, dynamic> sentence) async {
    final db = await database;
    return await db.insert(
      DatabaseConstants.tableSentences,
      sentence,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Get all sentences ordered by creation date (newest first)
  Future<List<Map<String, dynamic>>> getAllSentences() async {
    final db = await database;
    return await db.query(
      DatabaseConstants.tableSentences,
      orderBy: '${DatabaseConstants.columnCreatedAt} DESC',
    );
  }

  /// Get a sentence by ID
  Future<Map<String, dynamic>?> getSentenceById(String id) async {
    final db = await database;
    final results = await db.query(
      DatabaseConstants.tableSentences,
      where: '${DatabaseConstants.columnSentenceId} = ?',
      whereArgs: [id],
      limit: 1,
    );
    return results.isNotEmpty ? results.first : null;
  }

  /// Get the most recent sentence
  Future<Map<String, dynamic>?> getMostRecentSentence() async {
    final db = await database;
    final results = await db.query(
      DatabaseConstants.tableSentences,
      orderBy: '${DatabaseConstants.columnCreatedAt} DESC',
      limit: 1,
    );
    return results.isNotEmpty ? results.first : null;
  }

  /// Delete a sentence (and its word breakdowns due to CASCADE)
  ///
  /// 消したIDは残す。Firestore には例文が残るので、取り込みで復活させないため。
  Future<int> deleteSentence(String id) async {
    final db = await database;
    return await db.transaction((txn) async {
      await txn.insert(
        DatabaseConstants.tableDeletedSentences,
        {DatabaseConstants.columnDeletedSentenceId: id},
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
      return await txn.delete(
        DatabaseConstants.tableSentences,
        where: '${DatabaseConstants.columnSentenceId} = ?',
        whereArgs: [id],
      );
    });
  }

  Future<List<String>> getAllSentenceIds() async {
    final db = await database;
    final rows = await db.query(
      DatabaseConstants.tableSentences,
      columns: [DatabaseConstants.columnSentenceId],
    );
    return [
      for (final row in rows) row[DatabaseConstants.columnSentenceId] as String
    ];
  }

  /// Delete all sentences (and their word breakdowns due to CASCADE)
  Future<int> deleteAllSentences() async {
    final db = await database;
    return await db.transaction((txn) async {
      await txn.execute(
        'INSERT OR IGNORE INTO ${DatabaseConstants.tableDeletedSentences} '
        '(${DatabaseConstants.columnDeletedSentenceId}) '
        'SELECT ${DatabaseConstants.columnSentenceId} '
        'FROM ${DatabaseConstants.tableSentences}',
      );
      return await txn.delete(DatabaseConstants.tableSentences);
    });
  }

  /// ユーザーが消した例文か
  Future<bool> isSentenceDeleted(String id) async {
    final db = await database;
    final rows = await db.query(
      DatabaseConstants.tableDeletedSentences,
      where: '${DatabaseConstants.columnDeletedSentenceId} = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  /// Get total sentence count
  Future<int> getSentenceCount() async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM ${DatabaseConstants.tableSentences}',
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  /// Update favorite status for a sentence
  Future<void> updateSentenceFavorite(String id, bool isFavorite) async {
    final db = await database;
    await db.update(
      DatabaseConstants.tableSentences,
      {DatabaseConstants.columnIsFavorite: isFavorite ? 1 : 0},
      where: '${DatabaseConstants.columnSentenceId} = ?',
      whereArgs: [id],
    );
  }

  // ==================== Word Breakdowns CRUD Operations ====================

  /// Insert a new word breakdown
  Future<int> insertWordBreakdown(Map<String, dynamic> wordBreakdown) async {
    final db = await database;
    return await db.insert(
      DatabaseConstants.tableWordBreakdowns,
      wordBreakdown,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Insert multiple word breakdowns in a transaction
  Future<void> insertWordBreakdowns(
      List<Map<String, dynamic>> wordBreakdowns) async {
    final db = await database;
    final batch = db.batch();
    for (var wordBreakdown in wordBreakdowns) {
      batch.insert(
        DatabaseConstants.tableWordBreakdowns,
        wordBreakdown,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  /// 履歴一覧用に全単語を一括取得する。各例文内の単語順を保つ。
  Future<List<Map<String, dynamic>>> getAllWordBreakdowns() async {
    final db = await database;
    return db.query(
      DatabaseConstants.tableWordBreakdowns,
      orderBy: '${DatabaseConstants.columnWordSentenceId} ASC, '
          '${DatabaseConstants.columnWordOrder} ASC',
    );
  }

  /// Get word breakdowns for a sentence
  Future<List<Map<String, dynamic>>> getWordBreakdownsBySentenceId(
      String sentenceId) async {
    final db = await database;
    return await db.query(
      DatabaseConstants.tableWordBreakdowns,
      where: '${DatabaseConstants.columnWordSentenceId} = ?',
      whereArgs: [sentenceId],
      orderBy: '${DatabaseConstants.columnWordOrder} ASC',
    );
  }

  // ==================== Generation Logs CRUD Operations ====================

  /// Insert a new generation log
  Future<int> insertGenerationLog(Map<String, dynamic> log) async {
    final db = await database;
    return await db.insert(
      DatabaseConstants.tableGenerationLogs,
      log,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // ==================== Quiz Results CRUD Operations ====================

  /// Insert a quiz result
  Future<int> insertQuizResult(Map<String, dynamic> result) async {
    final db = await database;
    return await db.insert(
      DatabaseConstants.tableQuizResults,
      result,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// [ids] のうち、クイズに答えた記録が残っている例文ID。
  ///
  /// 端末の進行位置を失ったときに「どこまで読んだか」を推定するために使う。
  /// 確認クイズを受けた＝その1本は読み終えている、という対応で辿る。
  Future<Set<String>> answeredSentenceIds(List<String> ids) async {
    if (ids.isEmpty) return const {};
    final db = await database;
    final placeholders = List.filled(ids.length, '?').join(',');
    final rows = await db.rawQuery(
      'SELECT DISTINCT ${DatabaseConstants.columnQuizSentenceId} AS id '
      'FROM ${DatabaseConstants.tableQuizResults} '
      'WHERE ${DatabaseConstants.columnQuizSentenceId} IN ($placeholders)',
      ids,
    );
    return {for (final row in rows) row['id'] as String};
  }

  /// クイズに1度でも正解した例文のID。
  Future<Set<String>> clearedSentenceIds() async {
    final db = await database;
    final rows = await db.rawQuery(
      'SELECT DISTINCT ${DatabaseConstants.columnQuizSentenceId} AS id '
      'FROM ${DatabaseConstants.tableQuizResults} '
      'WHERE ${DatabaseConstants.columnQuizIsCorrect} = 1',
    );
    return {for (final row in rows) row['id'] as String};
  }

  /// Get quiz stats (total answers and correct count)
  Future<Map<String, int>> getQuizStats() async {
    final db = await database;
    final total = await db.rawQuery(
      'SELECT COUNT(*) as count FROM ${DatabaseConstants.tableQuizResults}',
    );
    final correct = await db.rawQuery(
      'SELECT COUNT(*) as count FROM ${DatabaseConstants.tableQuizResults} '
      'WHERE ${DatabaseConstants.columnQuizIsCorrect} = 1',
    );
    return {
      'total': Sqflite.firstIntValue(total) ?? 0,
      'correct': Sqflite.firstIntValue(correct) ?? 0,
    };
  }

  // ==================== Quiz Stats CRUD Operations ====================

  /// Get cached quiz stats (single row)
  Future<Map<String, dynamic>?> getCachedQuizStats() async {
    final db = await database;
    final results = await db.query(
      DatabaseConstants.tableQuizStats,
      where: '${DatabaseConstants.columnStatsId} = ?',
      whereArgs: [1],
      limit: 1,
    );
    return results.isNotEmpty ? results.first : null;
  }

  /// Update quiz stats cache after a quiz session
  Future<void> updateQuizStats({
    required int sessionCorrect,
    required int sessionTotal,
    required String quizDate,
  }) async {
    final db = await database;
    final existing = await getCachedQuizStats();
    final now = DateTime.now().millisecondsSinceEpoch;

    if (existing == null) {
      // First entry
      await db.insert(DatabaseConstants.tableQuizStats, {
        DatabaseConstants.columnStatsId: 1,
        DatabaseConstants.columnStatsTotalAnswered: sessionTotal,
        DatabaseConstants.columnStatsTotalCorrect: sessionCorrect,
        DatabaseConstants.columnStatsCurrentStreak: 1,
        DatabaseConstants.columnStatsBestStreak: 1,
        DatabaseConstants.columnStatsLastQuizDate: quizDate,
        DatabaseConstants.columnStatsUpdatedAt: now,
      });
      return;
    }

    final prevDate =
        existing[DatabaseConstants.columnStatsLastQuizDate] as String?;
    final prevStreak =
        existing[DatabaseConstants.columnStatsCurrentStreak] as int? ?? 0;
    final prevBest =
        existing[DatabaseConstants.columnStatsBestStreak] as int? ?? 0;

    // Calculate streak
    int newStreak;
    if (prevDate == null) {
      newStreak = 1;
    } else if (_isConsecutiveDay(prevDate, quizDate)) {
      newStreak = prevStreak + 1;
    } else if (prevDate == quizDate) {
      newStreak = prevStreak; // Same day, don't increment
    } else {
      newStreak = 1; // Streak broken
    }

    final newBest = newStreak > prevBest ? newStreak : prevBest;

    await db.update(
      DatabaseConstants.tableQuizStats,
      {
        DatabaseConstants.columnStatsTotalAnswered:
            (existing[DatabaseConstants.columnStatsTotalAnswered] as int? ??
                    0) +
                sessionTotal,
        DatabaseConstants.columnStatsTotalCorrect:
            (existing[DatabaseConstants.columnStatsTotalCorrect] as int? ?? 0) +
                sessionCorrect,
        DatabaseConstants.columnStatsCurrentStreak: newStreak,
        DatabaseConstants.columnStatsBestStreak: newBest,
        DatabaseConstants.columnStatsLastQuizDate: quizDate,
        DatabaseConstants.columnStatsUpdatedAt: now,
      },
      where: '${DatabaseConstants.columnStatsId} = ?',
      whereArgs: [1],
    );
  }

  /// quiz_stats をサーバーの値で置き換える（端末間共有。QuizStatsSync から呼ぶ）。
  Future<void> replaceQuizStats({
    required int totalAnswered,
    required int totalCorrect,
    required int currentStreak,
    required int bestStreak,
    required String? lastQuizDate,
  }) async {
    final db = await database;
    await db.insert(
      DatabaseConstants.tableQuizStats,
      {
        DatabaseConstants.columnStatsId: 1,
        DatabaseConstants.columnStatsTotalAnswered: totalAnswered,
        DatabaseConstants.columnStatsTotalCorrect: totalCorrect,
        DatabaseConstants.columnStatsCurrentStreak: currentStreak,
        DatabaseConstants.columnStatsBestStreak: bestStreak,
        DatabaseConstants.columnStatsLastQuizDate: lastQuizDate,
        DatabaseConstants.columnStatsUpdatedAt:
            DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Check if two date strings (yyyy-MM-dd) are consecutive days
  bool _isConsecutiveDay(String prev, String current) {
    try {
      final prevDate = DateTime.parse(prev);
      final currDate = DateTime.parse(current);
      final diff = currDate.difference(prevDate).inDays;
      return diff == 1;
    } catch (_) {
      return false;
    }
  }

  // ==================== Pronunciation Practice Operations ====================

  /// Record one pronunciation attempt.
  Future<void> insertPronunciationAttempt({
    required String id,
    required String sentenceId,
    required double overallScore,
  }) async {
    final db = await database;
    await db.insert(DatabaseConstants.tablePronunciationAttempts, {
      DatabaseConstants.columnPronunciationId: id,
      DatabaseConstants.columnPronunciationSentenceId: sentenceId,
      DatabaseConstants.columnPronunciationAttemptedAt:
          DateTime.now().millisecondsSinceEpoch,
      DatabaseConstants.columnPronunciationScore: overallScore,
    });
  }

  /// [since] 以降に採点できた発音練習の回数（例文を問わない）。
  Future<int> countPronunciationAttemptsSince(DateTime since) async {
    final db = await database;
    final rows = await db.rawQuery(
      'SELECT COUNT(*) AS n '
      'FROM ${DatabaseConstants.tablePronunciationAttempts} '
      'WHERE ${DatabaseConstants.columnPronunciationAttemptedAt} >= ?',
      [since.millisecondsSinceEpoch],
    );
    return (rows.first['n'] as int?) ?? 0;
  }

  /// この例文でこれまでに出した最高点。まだ1回も記録が無ければ null。
  Future<double?> getBestPronunciationScore(String sentenceId) async {
    final db = await database;
    final rows = await db.rawQuery(
      'SELECT MAX(${DatabaseConstants.columnPronunciationScore}) AS best '
      'FROM ${DatabaseConstants.tablePronunciationAttempts} '
      'WHERE ${DatabaseConstants.columnPronunciationSentenceId} = ?',
      [sentenceId],
    );
    return (rows.first['best'] as num?)?.toDouble();
  }

  /// Accumulate per-tone outcomes.
  ///
  /// 声調ごとの試行数と正解数を積み上げる。「上昇声が苦手」レポートの原資。
  Future<void> accumulateToneStats(
    Map<String, ({int attempts, int correct})> outcomes,
  ) async {
    if (outcomes.isEmpty) return;
    final db = await database;
    final now = DateTime.now().millisecondsSinceEpoch;

    await db.transaction((txn) async {
      for (final entry in outcomes.entries) {
        await txn.rawInsert(
          '''
          INSERT INTO ${DatabaseConstants.tableToneStats} (
            ${DatabaseConstants.columnToneStatsTone},
            ${DatabaseConstants.columnToneStatsAttempts},
            ${DatabaseConstants.columnToneStatsCorrect},
            ${DatabaseConstants.columnToneStatsUpdatedAt}
          ) VALUES (?, ?, ?, ?)
          ON CONFLICT(${DatabaseConstants.columnToneStatsTone}) DO UPDATE SET
            ${DatabaseConstants.columnToneStatsAttempts} =
              ${DatabaseConstants.columnToneStatsAttempts} + ?,
            ${DatabaseConstants.columnToneStatsCorrect} =
              ${DatabaseConstants.columnToneStatsCorrect} + ?,
            ${DatabaseConstants.columnToneStatsUpdatedAt} = ?
          ''',
          [
            entry.key,
            entry.value.attempts,
            entry.value.correct,
            now,
            entry.value.attempts,
            entry.value.correct,
            now,
          ],
        );
      }
    });
  }

  /// 例文を作った（受け取った）日として [date]（yyyy-MM-dd）を記録する。
  ///
  /// [rescuedDate] を渡すと、その日を「休んだがつないだ日」として一緒に残す。
  Future<void> markGenerationDone(String date, {String? rescuedDate}) async {
    final db = await database;
    // UPSERT 構文は古い Android の SQLite に無いので、挿入と更新に分ける。
    await db.transaction((txn) async {
      await txn.insert(
        DatabaseConstants.tableDailyActivity,
        {DatabaseConstants.columnActivityDate: date},
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
      await txn.update(
        DatabaseConstants.tableDailyActivity,
        {DatabaseConstants.columnGenerationDone: 1},
        where: '${DatabaseConstants.columnActivityDate} = ?',
        whereArgs: [date],
      );
      if (rescuedDate == null) return;
      await txn.insert(
        DatabaseConstants.tableDailyActivity,
        {DatabaseConstants.columnActivityDate: rescuedDate},
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
      await txn.update(
        DatabaseConstants.tableDailyActivity,
        {DatabaseConstants.columnRescued: 1},
        where: '${DatabaseConstants.columnActivityDate} = ?',
        whereArgs: [rescuedDate],
      );
    });
  }

  /// ほかの端末の「解いた日」「救済した日」をまとめて足す（StreakSync から呼ぶ）。
  Future<void> addStreakDates({
    required Iterable<String> done,
    required Iterable<String> rescued,
  }) async {
    final db = await database;
    await db.transaction((txn) async {
      for (final (column, dates) in [
        (DatabaseConstants.columnGenerationDone, done),
        (DatabaseConstants.columnRescued, rescued),
      ]) {
        for (final date in dates) {
          await txn.insert(
            DatabaseConstants.tableDailyActivity,
            {DatabaseConstants.columnActivityDate: date},
            conflictAlgorithm: ConflictAlgorithm.ignore,
          );
          await txn.update(
            DatabaseConstants.tableDailyActivity,
            {column: 1},
            where: '${DatabaseConstants.columnActivityDate} = ?',
            whereArgs: [date],
          );
        }
      }
    });
  }

  /// 例文を作った日（yyyy-MM-dd）の一覧。昇順。
  Future<List<String>> getGenerationDates() =>
      _activityDates(DatabaseConstants.columnGenerationDone);

  /// 休んだが連続をつないだ日（yyyy-MM-dd）の一覧。昇順。
  Future<List<String>> getRescuedDates() =>
      _activityDates(DatabaseConstants.columnRescued);

  Future<List<String>> _activityDates(String flagColumn) async {
    final db = await database;
    final rows = await db.query(
      DatabaseConstants.tableDailyActivity,
      columns: [DatabaseConstants.columnActivityDate],
      where: '$flagColumn = 1',
      orderBy: '${DatabaseConstants.columnActivityDate} ASC',
    );
    return [
      for (final row in rows)
        row[DatabaseConstants.columnActivityDate] as String,
    ];
  }

  /// Per-tone accuracy so far.
  Future<List<Map<String, dynamic>>> getToneStats() async {
    final db = await database;
    return db.query(DatabaseConstants.tableToneStats);
  }

  /// Stored speaker pitch profile (single row), or null on first use.
  Future<Map<String, dynamic>?> getSpeakerPitchProfile() async {
    final db = await database;
    final results = await db.query(
      DatabaseConstants.tableSpeakerPitchProfile,
      where: '${DatabaseConstants.columnProfileId} = ?',
      whereArgs: [1],
      limit: 1,
    );
    return results.isNotEmpty ? results.first : null;
  }

  /// Persist the speaker pitch profile.
  Future<void> saveSpeakerPitchProfile({
    required double medianSemitone,
    required double rangeSemitone,
    required int sampleCount,
  }) async {
    final db = await database;
    await db.insert(
      DatabaseConstants.tableSpeakerPitchProfile,
      {
        DatabaseConstants.columnProfileId: 1,
        DatabaseConstants.columnProfileMedianSemitone: medianSemitone,
        DatabaseConstants.columnProfileRangeSemitone: rangeSemitone,
        DatabaseConstants.columnProfileSampleCount: sampleCount,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // ==================== Transaction Support ====================

  /// Check whether a sentence with the given id is already stored
  Future<bool> sentenceExists(String id) async {
    final db = await database;
    final rows = await db.query(
      DatabaseConstants.tableSentences,
      columns: [DatabaseConstants.columnSentenceId],
      where: '${DatabaseConstants.columnSentenceId} = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  /// Insert a complete sentence with word breakdowns in a transaction
  Future<void> insertSentenceWithWordBreakdowns({
    required Map<String, dynamic> sentence,
    required List<Map<String, dynamic>> wordBreakdowns,
  }) async {
    await insertSentencesWithWordBreakdowns([
      (sentence: sentence, wordBreakdowns: wordBreakdowns),
    ]);
  }

  /// Insert a complete sentence set in one transaction.
  ///
  /// The backend consumes quota for the whole set atomically. Mirroring that
  /// boundary locally prevents a failed write from leaving only part of a set.
  Future<void> insertSentencesWithWordBreakdowns(
    List<
            ({
              Map<String, dynamic> sentence,
              List<Map<String, dynamic>> wordBreakdowns,
            })>
        records,
  ) async {
    if (records.isEmpty) return;
    final db = await database;
    await db.transaction((txn) async {
      for (final record in records) {
        await txn.insert(
          DatabaseConstants.tableSentences,
          record.sentence,
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
        for (final wordBreakdown in record.wordBreakdowns) {
          await txn.insert(
            DatabaseConstants.tableWordBreakdowns,
            wordBreakdown,
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      }
    });
  }

  // ==================== Utility Methods ====================

  /// Delete the entire database (for testing or reset)
  Future<void> deleteDatabase() async {
    String path = join(await getDatabasesPath(), AppConfig.databaseName);
    await databaseFactory.deleteDatabase(path);
    _database = null;
  }
}
