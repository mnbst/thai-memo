import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:thai_memo/data/datasources/local/database_helper.dart';
import 'package:thai_memo/presentation/providers/streak_provider.dart';

void main() {
  final today = DateTime(2026, 10, 16, 21, 30);

  group('StreakSummary.compute', () {
    test('記録がなければ0日・最長0・記録前', () {
      final s = StreakSummary.compute(const [], today);
      expect(s.current, 0);
      expect(s.best, 0);
      expect(s.hasHistory, isFalse);
      expect(s.nextMilestone, 7);
    });

    test('今日まで続いていれば今日を含めて数える', () {
      final s = StreakSummary.compute(
          const ['2026-10-14', '2026-10-15', '2026-10-16'], today);
      expect(s.current, 3);
      expect(s.best, 3);
    });

    test('今日がまだでも昨日まで続いていれば途切れていない', () {
      final s =
          StreakSummary.compute(const ['2026-10-14', '2026-10-15'], today);
      expect(s.current, 2);
    });

    test('昨日も未達なら0日、最長は残る', () {
      final s = StreakSummary.compute(
          const ['2026-10-10', '2026-10-11', '2026-10-12', '2026-10-14'],
          today);
      expect(s.current, 0);
      expect(s.best, 3);
      expect(s.hasHistory, isTrue);
    });

    test('重複・順不同でも正しく数える', () {
      final s = StreakSummary.compute(
          const ['2026-10-16', '2026-10-15', '2026-10-16'], today);
      expect(s.current, 2);
      expect(s.doneDates, {'2026-10-15', '2026-10-16'});
    });

    test('月またぎ・年またぎも連続として数える', () {
      final s = StreakSummary.compute(
          const ['2025-12-31', '2026-01-01'], DateTime(2026, 1, 1));
      expect(s.current, 2);
    });

    test('次の節目は 7・14・30、30日以上は null', () {
      List<String> run(int n) => [
            for (var i = n - 1; i >= 0; i--)
              streakDateKey(DateTime(2026, 10, 16).subtract(Duration(days: i))),
          ];
      expect(StreakSummary.compute(run(7), today).nextMilestone, 14);
      expect(StreakSummary.compute(run(29), today).nextMilestone, 30);
      expect(StreakSummary.compute(run(30), today).nextMilestone, isNull);
    });

    test('isDone は日付キーで判定する', () {
      final s = StreakSummary.compute(const ['2026-10-16'], today);
      expect(s.isDone(DateTime(2026, 10, 16)), isTrue);
      expect(s.isDone(DateTime(2026, 10, 15)), isFalse);
      expect(streakDateKey(DateTime(2026, 1, 5)), '2026-01-05');
    });
  });

  group('救済（1日空いても翌日12時まで）', () {
    const run = ['2026-10-12', '2026-10-13', '2026-10-14'];
    DateTime at(int day, int hour, [int minute = 0]) =>
        DateTime(2026, 10, day, hour, minute);

    test('12時前は日数が残り、12時からは0日', () {
      final before = StreakSummary.compute(run, at(16, 11, 59));
      expect(before.current, 3);
      expect(before.pendingRescueDate, DateTime(2026, 10, 15));
      final after = StreakSummary.compute(run, at(16, 12));
      expect(after.current, 0);
      expect(after.pendingRescueDate, isNull);
    });

    test('2日空いたら救済しない', () {
      expect(StreakSummary.compute(run, at(17, 9)).current, 0);
    });

    test('救済日は日数に数えず、つなぐだけ', () {
      final s = StreakSummary.compute([...run, '2026-10-16'], at(16, 20),
          rescued: const ['2026-10-15']);
      expect(s.current, 4);
      expect(s.best, 4);
      expect(s.isDone(DateTime(2026, 10, 15)), isFalse);
      expect(s.isRescued(DateTime(2026, 10, 15)), isTrue);
    });

    test('救済は7日に1回まで', () {
      bool pending(String rescued) =>
          StreakSummary.compute(run, at(16, 9), rescued: [rescued])
              .pendingRescueDate !=
          null;
      expect(pending('2026-10-09'), isFalse); // 6日前
      expect(pending('2026-10-08'), isTrue); // 7日前
    });

    test('案内は最後に解いた日の2日後の9時', () {
      DateTime? notice(DateTime now, {List<String> rescued = const []}) =>
          streakRescueNoticeAt(
              StreakSummary.compute(run, now, rescued: rescued), now);
      expect(notice(at(14, 21)), at(16, 9));
      expect(notice(at(16, 8)), at(16, 9));
      expect(notice(at(16, 10)), isNull);
      expect(notice(at(14, 21), rescued: const ['2026-10-10']), isNull);
    });

    test('2日連続までは案内しない', () {
      final now = at(14, 21);
      expect(
          streakRescueNoticeAt(
              StreakSummary.compute(const ['2026-10-13', '2026-10-14'], now),
              now),
          isNull);
    });

    test('ほかの端末で解いていた日は、救済を使ったことにしない', () {
      final s =
          StreakSummary.compute(run, at(16, 9), rescued: const ['2026-10-13']);
      expect(s.rescuedDates, isEmpty);
      expect(s.pendingRescueDate, DateTime(2026, 10, 15));
    });

    test('時計がずれた端末の先の日付は数えない', () {
      final s = StreakSummary.compute([...run, '2030-01-01'], at(14, 20));
      expect(s.current, 3);
      expect(s.lastDate, DateTime(2026, 10, 14));
    });

    test('settled は書き込み中の記録を待つ', () async {
      final db = _Db(run)..markGate = Completer();
      final c = StreakController(db, clock: () => at(15, 9));
      unawaited(c.markToday());
      var done = false;
      final settled = c.settled.then((_) => done = true);
      await pumpEventQueue();
      expect(done, isFalse);
      db.markGate!.complete();
      await settled;
      expect(db.dates, contains('2026-10-15'));
      c.dispose();
    });

    test('次に数え直すのは12時か0時', () {
      expect(nextStreakBoundary(at(16, 11, 59)), at(16, 12));
      expect(nextStreakBoundary(at(16, 12)), at(17, 0));
      expect(
          nextStreakBoundary(DateTime(2026, 12, 31, 23)), DateTime(2027, 1, 1));
    });

    test('期限前に解くと昨日を救済し、期限後は1日から', () async {
      for (final (now, days, rescued) in [
        (at(16, 11), 4, ['2026-10-15']),
        (at(16, 13), 1, <String>[]),
      ]) {
        final db = _Db(run);
        var extended = 0;
        final c = StreakController(db,
            clock: () => now, onExtended: () => extended++);
        await c.markToday();
        await c.markToday();
        expect(c.state.current, days);
        expect(db.rescued, rescued);
        expect(extended, 1);
        c.dispose();
      }
    });
  });
}

class _Db implements DatabaseHelper {
  _Db(Iterable<String> dates) : dates = [...dates];

  final List<String> dates;
  final List<String> rescued = [];
  Completer<void>? markGate;

  @override
  Future<List<String>> getGenerationDates() async => [...dates];

  @override
  Future<List<String>> getRescuedDates() async => [...rescued];

  @override
  Future<void> markGenerationDone(String date, {String? rescuedDate}) async {
    await markGate?.future;
    dates.add(date);
    if (rescuedDate != null) rescued.add(rescuedDate);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
