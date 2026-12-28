import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thai_memo/core/config/app_config.dart';
import 'package:thai_memo/data/datasources/local/database_helper.dart';
import 'package:thai_memo/presentation/providers/streak_provider.dart';
import 'package:thai_memo/services/streak_sync.dart';

class _Db extends Fake implements DatabaseHelper {
  _Db([Iterable<String> dates = const []]) : done = {...dates};
  final Set<String> done;
  final Set<String> rescued = {};

  @override
  Future<List<String>> getGenerationDates() async => done.toList()..sort();
  @override
  Future<List<String>> getRescuedDates() async => rescued.toList()..sort();
  @override
  Future<void> markGenerationDone(String date, {String? rescuedDate}) async {
    done.add(date);
    if (rescuedDate != null) rescued.add(rescuedDate);
  }

  @override
  Future<void> addStreakDates({
    required Iterable<String> done,
    required Iterable<String> rescued,
  }) async {
    this.done.addAll(done);
    this.rescued.addAll(rescued);
  }
}

class _Remote implements StreakRemote {
  StreakDates dates = const StreakDates();
  bool offline = false;
  Completer<void>? fetchGate;
  Completer<void>? mergeGate;

  @override
  Future<StreakDates> merge(String uid, StreakDates local) async {
    await mergeGate?.future;
    if (offline) throw StateError('offline');
    return dates = dates.union(local).trimmed();
  }

  @override
  Future<StreakDates> fetch(String uid) async {
    final result = dates;
    await fetchGate?.future;
    if (offline) throw StateError('offline');
    return result;
  }
}

void main() {
  late _Remote remote;
  String? uid;

  StreakSync sync(_Db db) =>
      StreakSync(remote: remote, database: db, currentUid: () => uid);

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    remote = _Remote();
    uid = 'u1';
  });

  test('別の端末で解いた日を取り込むと、連続がつながる', () async {
    remote.dates = const StreakDates(done: {'2026-10-15'});
    final db = _Db(['2026-10-13', '2026-10-14']);
    final c = StreakController(db,
        clock: () => DateTime(2026, 10, 16, 20), sync: sync(db));
    await c.syncFromCloud();
    expect(c.state.current, 3);
    await c.markToday();
    await pumpEventQueue();
    expect(c.state.current, 4);
    expect(remote.dates.done, contains('2026-10-16'));
    c.dispose();
  });

  test('過去の記録を送るのは1回だけ。別の端末のリセットを巻き戻さない', () async {
    final db = _Db(['2026-10-13', '2026-10-14']);
    final s = sync(db);
    await s.pull();
    expect(remote.dates.done, {'2026-10-13', '2026-10-14'});
    remote.dates = const StreakDates();
    await s.pull();
    await s.record('2026-10-16');
    expect(remote.dates.done, {'2026-10-16'});
  });

  test('圏外で解いた日は溜めて、次の同期で送る', () async {
    final s = sync(_Db());
    await s.pull();
    remote.offline = true;
    await s.record('2026-10-16', rescuedDate: '2026-10-15');
    expect(remote.dates.isEmpty, isTrue);
    remote.offline = false;
    await s.pull();
    expect(remote.dates.done, {'2026-10-16'});
    expect(remote.dates.rescued, {'2026-10-15'});
  });

  test('送っているあいだに解いた日も失わない', () async {
    final s = sync(_Db());
    await s.pull();
    remote.mergeGate = Completer();
    final first = s.record('2026-10-15');
    await pumpEventQueue();
    final second = s.record('2026-10-16');
    await pumpEventQueue();
    remote.mergeGate!.complete();
    await Future.wait([first, second]);
    expect(remote.dates.done, {'2026-10-15', '2026-10-16'});
  });

  test('消去が始まったら、取得済みの古い日付を書き戻さない', () async {
    remote.dates = const StreakDates(done: {'2026-10-15'});
    remote.fetchGate = Completer();
    final db = _Db();
    final s = sync(db);
    final pulling = s.pull();
    await pumpEventQueue();
    final paused = s.pause();
    remote.fetchGate!.complete();
    await paused;
    expect(await pulling, isFalse);
    expect(db.done, isEmpty);
    expect(await s.pull(), isFalse);
    s.resume();
    expect(await s.pull(), isTrue);
    expect(db.done, {'2026-10-15'});
  });

  test('端末の記録が前のアカウントのものなら、送らず取り込まない', () async {
    SharedPreferences.setMockInitialValues(
        {AppConfig.prefKeyLocalDataOwnerUid: 'other'});
    remote.dates = const StreakDates(done: {'2026-10-15'});
    final db = _Db(['2026-10-01']);
    expect(await sync(db).pull(), isFalse);
    expect(remote.dates.done, {'2026-10-15'});
    expect(db.done, {'2026-10-01'});
  });

  test('サーバーに持つ日付は新しい方から上限まで', () {
    final all = {
      for (var i = 0; i < streakDatesLimit + 3; i++)
        streakDateKey(DateTime(2026, 1, 1 + i)),
    };
    final t = StreakDates(done: all).trimmed();
    expect(t.done, hasLength(streakDatesLimit));
    expect(t.done, isNot(contains('2026-01-03')));
  });
}
