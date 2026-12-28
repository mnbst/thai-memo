// =============================================================================
// streak_sync.dart
// 連続記録（解いた日・救済した日）を端末間で共有する。
//
// 正本は users/{uid}/learning_state/streak。日数は持たず、日付だけを合わせて
// 端末側で数え直す（StreakSummary.compute）。
//
// quiz_stats に足さないのは、旧版が doc を丸ごと書き直すため。知らない項目は
// 消えてしまう。旧版の端末や、この機能より前に解いた日は quiz_stats の
// recent_dates から補う。
//
// 端末にある過去の記録を送るのは端末・uid ごとに1回だけ。毎回送ると、別の端末で
// 学習データをリセットしても、こちらの古い記録で復活する。
// =============================================================================

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/config/app_config.dart';
import '../data/datasources/local/database_helper.dart';

/// サーバーに持つ日付の上限。firestore.rules の上限と合わせる。
const int streakDatesLimit = 400;

/// 解いた日と救済した日（yyyy-MM-dd）。
@immutable
class StreakDates {
  const StreakDates({this.done = const {}, this.rescued = const {}});

  factory StreakDates.fromFirestore(Map<String, dynamic>? data) => StreakDates(
        done: _strings(data?['dates']),
        rescued: _strings(data?['rescued_dates']),
      );

  final Set<String> done;
  final Set<String> rescued;

  bool get isEmpty => done.isEmpty && rescued.isEmpty;

  StreakDates union(StreakDates other) => StreakDates(
        done: {...done, ...other.done},
        rescued: {...rescued, ...other.rescued},
      );

  /// 新しい方から [streakDatesLimit] 件だけ残す。
  StreakDates trimmed() =>
      StreakDates(done: _latest(done), rescued: _latest(rescued));

  bool containsAll(StreakDates other) =>
      done.containsAll(other.done) && rescued.containsAll(other.rescued);

  static Set<String> _strings(Object? value) =>
      value is List ? value.whereType<String>().toSet() : const {};

  static Set<String> _latest(Set<String> dates) {
    final sorted = dates.toList()..sort();
    return sorted.length <= streakDatesLimit
        ? sorted.toSet()
        : sorted.sublist(sorted.length - streakDatesLimit).toSet();
  }
}

/// サーバー側の読み書き。テストで差し替える。
abstract class StreakRemote {
  /// [local] を足して書き、足したあとの内容を返す。
  Future<StreakDates> merge(String uid, StreakDates local);

  /// 正本と、旧版が書く quiz_stats の日付を合わせて返す。
  Future<StreakDates> fetch(String uid);
}

class FirestoreStreakRemote implements StreakRemote {
  static const _timeout = Duration(seconds: 10);

  CollectionReference<Map<String, dynamic>> _states(String uid) =>
      FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('learning_state');

  @override
  Future<StreakDates> merge(String uid, StreakDates local) {
    final ref = _states(uid).doc('streak');
    return FirebaseFirestore.instance.runTransaction((transaction) async {
      final server =
          StreakDates.fromFirestore((await transaction.get(ref)).data());
      final next = server.union(local).trimmed();
      if (server.containsAll(next)) return server;
      transaction.set(ref, {
        'dates': next.done.toList(),
        'rescued_dates': next.rescued.toList(),
        'updated_at': FieldValue.serverTimestamp(),
      });
      return next;
    }, timeout: _timeout).timeout(_timeout);
  }

  @override
  Future<StreakDates> fetch(String uid) async {
    // 端末のキャッシュは使わない。リセット前の古い日付が戻ることがある。
    const options = GetOptions(source: Source.server);
    final docs = await Future.wait([
      _states(uid).doc('streak').get(options),
      _states(uid).doc('quiz_stats').get(options),
    ]).timeout(_timeout);
    final recent = docs[1].data()?['recent_dates'];
    return StreakDates.fromFirestore(docs[0].data())
        .union(StreakDates.fromFirestore({'dates': recent}));
  }
}

class StreakSync {
  StreakSync({
    StreakRemote? remote,
    DatabaseHelper? database,
    String? Function()? currentUid,
  })  : _remote = remote ?? FirestoreStreakRemote(),
        _database = database ?? DatabaseHelper.instance,
        _currentUid =
            currentUid ?? (() => FirebaseAuth.instance.currentUser?.uid);

  static final StreakSync instance = StreakSync();

  static String pendingDoneKey(String uid) => 'streak_pending_done_$uid';
  static String pendingRescuedKey(String uid) => 'streak_pending_rescued_$uid';

  /// この端末の過去の記録をサーバーへ送ったか。
  static String mergedKey(String uid) => 'streak_merged_$uid';

  final StreakRemote _remote;
  final DatabaseHelper _database;
  final String? Function() _currentUid;

  Future<void> _tail = Future.value();
  int _pauses = 0;

  /// 学習データを消しているあいだ止める。走っている同期が終わるのを待つ。
  /// 止めないと、消した直後に取得済みの古い日付を書き戻す。
  Future<void> pause() {
    _pauses++;
    return _tail;
  }

  void resume() => _pauses--;

  /// 解いた日（と救済した日）を送る。端末の記録は呼び出し側で済ませておく。
  ///
  /// 順番を待つあいだに終了しても失わないよう、先に溜めてから送る。
  Future<void> record(String date, {String? rescuedDate}) async {
    try {
      final uid = _currentUid();
      if (uid == null) return;
      final prefs = await SharedPreferences.getInstance();
      if (!_ownsLocalData(prefs, uid)) return;
      await _addPending(prefs, pendingDoneKey(uid), date);
      if (rescuedDate != null) {
        await _addPending(prefs, pendingRescuedKey(uid), rescuedDate);
      }
    } catch (e) {
      debugPrint('StreakSync: record failed: $e');
      return;
    }
    await _run((prefs, uid) async {
      await _flush(prefs, uid);
      return false;
    });
  }

  /// ほかの端末の日付を端末へ取り込む。端末の記録が増えたら true。
  Future<bool> pull() => _run((prefs, uid) async {
        await _flush(prefs, uid);
        final remote = await _remote.fetch(uid);
        // 待っているあいだにアカウントが変わるか、消去が始まったら書かない。
        if (_pauses > 0 || !_ownsLocalData(prefs, uid)) return false;
        final local = await _localDates();
        if (local.containsAll(remote)) return false;
        await _database.addStreakDates(
          done: remote.done.difference(local.done),
          rescued: remote.rescued.difference(local.rescued),
        );
        return true;
      });

  /// 送っていない日付を捨てる。学習データの消去で呼ぶ。
  Future<void> clear(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(pendingDoneKey(uid));
    await prefs.remove(pendingRescuedKey(uid));
  }

  /// 1つずつ順に実行する。失敗しても学習は止めない（溜めた分は次に送る）。
  Future<bool> _run(
    Future<bool> Function(SharedPreferences prefs, String uid) operation,
  ) {
    final next = _tail.then((_) async {
      if (_pauses > 0) return false;
      try {
        final uid = _currentUid();
        if (uid == null) return false;
        final prefs = await SharedPreferences.getInstance();
        if (!_ownsLocalData(prefs, uid)) return false;
        return await operation(prefs, uid);
      } catch (e) {
        debugPrint('StreakSync: failed: $e');
        return false;
      }
    });
    _tail = next.then((_) {});
    return next;
  }

  /// 端末の記録が [uid] のものか。切り替えの途中は前のアカウントの記録が残る。
  bool _ownsLocalData(SharedPreferences prefs, String uid) {
    final owner = prefs.getString(AppConfig.prefKeyLocalDataOwnerUid);
    return _currentUid() == uid && (owner == null || owner == uid);
  }

  Future<StreakDates> _localDates() async => StreakDates(
        done: (await _database.getGenerationDates()).toSet(),
        rescued: (await _database.getRescuedDates()).toSet(),
      );

  Future<void> _addPending(
    SharedPreferences prefs,
    String key,
    String date,
  ) =>
      prefs.setStringList(key, {...?prefs.getStringList(key), date}.toList());

  Future<void> _removePending(
    SharedPreferences prefs,
    String key,
    Set<String> sent,
  ) async {
    final rest = {...?prefs.getStringList(key)}.difference(sent);
    if (rest.isEmpty) {
      await prefs.remove(key);
    } else {
      await prefs.setStringList(key, rest.toList());
    }
  }

  Future<void> _flush(SharedPreferences prefs, String uid) async {
    var dates = StreakDates(
      done: {...?prefs.getStringList(pendingDoneKey(uid))},
      rescued: {...?prefs.getStringList(pendingRescuedKey(uid))},
    );
    final firstTime = prefs.getBool(mergedKey(uid)) != true;
    if (firstTime) dates = dates.union(await _localDates());
    if (!dates.isEmpty) await _remote.merge(uid, dates);
    // 送っているあいだに溜まった日付は残す。
    await _removePending(prefs, pendingDoneKey(uid), dates.done);
    await _removePending(prefs, pendingRescuedKey(uid), dates.rescued);
    if (firstTime) await prefs.setBool(mergedKey(uid), true);
  }
}
