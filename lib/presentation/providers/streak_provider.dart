import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/local/database_helper.dart';
import '../../services/streak_sync.dart';
import 'quiz_provider.dart';

/// 連続日数。数えるのは「クイズを1問でも解いた日」。
///
/// 1日空いても、翌日の [streakRescueHour] 時までに1問解けば続きになる（救済）。
/// 休んだ日は日数に数えず、つなぐだけ。救済は [streakRescueIntervalDays] 日に1回。
///
/// 記録は端末の daily_activity に持ち、StreakSync がほかの端末と日付を合わせる。
/// 学習データのリセットで DB ごと消える。
class StreakSummary {
  const StreakSummary({
    required this.current,
    required this.best,
    required this.doneDates,
    required this.firstDate,
    required this.today,
    this.rescuedDates = const {},
    this.lastDate,
    this.pendingRescueDate,
  });

  static StreakSummary empty(DateTime today) => StreakSummary(
        current: 0,
        best: 0,
        doneDates: const {},
        firstDate: null,
        today: _dateOnly(today),
      );

  /// 今日まで（今日が未達なら昨日まで）続いている日数。昨日も未達なら0。
  /// ただし救済の期限前（[pendingRescueDate] あり）は、途切れる前の日数のまま。
  final int current;
  final int best;
  final Set<String> doneDates;

  /// 初めて記録した日。これより前の日は「未達」ではなく「記録前」として見せる。
  final DateTime? firstDate;
  final DateTime today;

  /// 休んだが連続をつないだ日。
  final Set<String> rescuedDates;

  /// 最後に解いた日。
  final DateTime? lastDate;

  /// いま1問解けば救済される日（＝昨日）。救済できる状態でなければ null。
  final DateTime? pendingRescueDate;

  bool get hasHistory => firstDate != null;
  bool isDone(DateTime day) => doneDates.contains(streakDateKey(day));
  bool isRescued(DateTime day) => rescuedDates.contains(streakDateKey(day));

  /// [missed] を休んだとき救済できるか。直前の救済から間が空いているかを見る。
  bool canRescue(DateTime missed) => _canRescue(rescuedDates, missed);

  /// 次の節目（7・14・30日）。30日を超えたら null。
  int? get nextMilestone {
    for (final m in streakMilestones) {
      if (current < m) return m;
    }
    return null;
  }

  /// [dates]・[rescued] は yyyy-MM-dd。並びは問わない。
  static StreakSummary compute(
    Iterable<String> dates,
    DateTime now, {
    Iterable<String> rescued = const [],
  }) {
    final today = _dateOnly(now);
    // 時計がずれた端末から届いた先の日付は数えない（連続が1日に固定される）。
    // 時差のある端末どうしがあるので、明日までは認める。
    final tomorrow = _addDays(today, 1);
    final days = {for (final d in dates) DateTime.tryParse(d)}
        .whereType<DateTime>()
        .map(_dateOnly)
        .where((d) => !d.isAfter(tomorrow))
        .toList()
      ..sort();
    if (days.isEmpty) return empty(now);

    // 休んだと思って救済した日でも、ほかの端末で解いていれば救済は使っていない。
    final rescuedDates =
        rescued.toSet().difference({for (final d in days) streakDateKey(d)});
    var best = 0;
    var run = 0;
    DateTime? prev;
    for (final day in days) {
      final step = prev == null ? null : _daysBetween(prev, day);
      final connected = step == 1 ||
          (step == 2 &&
              rescuedDates.contains(streakDateKey(_addDays(day, -1))));
      run = connected ? run + 1 : 1;
      if (run > best) best = run;
      prev = day;
    }

    // 最後の記録が今日か昨日なら、その連続がまだ生きている。
    final gap = _daysBetween(days.last, today);
    // 昨日だけ空いたときは、期限までなら救済できる。
    final yesterday = _addDays(today, -1);
    final pendingRescue = gap == 2 &&
        now.hour < streakRescueHour &&
        _canRescue(rescuedDates, yesterday);
    final current = gap <= 1 || pendingRescue ? run : 0;

    return StreakSummary(
      current: current,
      best: best,
      doneDates: {for (final d in days) streakDateKey(d)},
      firstDate: days.first,
      today: today,
      rescuedDates: rescuedDates,
      lastDate: days.last,
      pendingRescueDate: pendingRescue ? yesterday : null,
    );
  }
}

const streakMilestones = [7, 14, 30];

/// 1日空いたとき、翌日の何時までに解けば続きになるか（端末の時刻）。
const streakRescueHour = 12;

/// 救済は、前の救済日からこの日数が経つまで使えない。
const streakRescueIntervalDays = 7;

/// 救済の案内を送る時刻（休んだ翌日、端末の時刻）と、対象にする最短の連続日数。
const streakRescueNoticeHour = 9;
const streakRescueNoticeMinDays = 3;

/// 次に休んだ場合の、救済の案内を送る時刻。送らないなら null。
///
/// 解くたびに予約し直すので、毎日解いている人には届かない。
DateTime? streakRescueNoticeAt(StreakSummary summary, DateTime now) {
  final last = summary.lastDate;
  if (last == null || summary.current < streakRescueNoticeMinDays) return null;
  if (!summary.canRescue(_addDays(last, 1))) return null;
  final at =
      DateTime(last.year, last.month, last.day + 2, streakRescueNoticeHour);
  return at.isAfter(now) ? at : null;
}

/// 連続日数の表示が変わりうる次の時刻（0時か、救済の期限）。
DateTime nextStreakBoundary(DateTime now) => now.hour < streakRescueHour
    ? DateTime(now.year, now.month, now.day, streakRescueHour)
    : DateTime(now.year, now.month, now.day + 1);

bool _canRescue(Set<String> rescuedDates, DateTime missed) => rescuedDates
    .map(DateTime.tryParse)
    .whereType<DateTime>()
    .every((d) => _daysBetween(d, missed).abs() >= streakRescueIntervalDays);

String streakDateKey(DateTime day) {
  String two(int v) => v.toString().padLeft(2, '0');
  return '${day.year}-${two(day.month)}-${two(day.day)}';
}

DateTime _dateOnly(DateTime t) => DateTime(t.year, t.month, t.day);
DateTime _addDays(DateTime d, int days) =>
    DateTime(d.year, d.month, d.day + days);

/// 夏時間で1日が23・25時間になっても日数がずれないよう、UTC の日付で数える。
int _daysBetween(DateTime a, DateTime b) => DateTime.utc(b.year, b.month, b.day)
    .difference(DateTime.utc(a.year, a.month, a.day))
    .inDays;

class StreakController extends StateNotifier<StreakSummary> {
  StreakController(
    this._db, {
    DateTime Function()? clock,
    this.onExtended,
    StreakSync? sync,
  })  : _clock = clock ?? DateTime.now,
        _sync = sync,
        super(StreakSummary.empty((clock ?? DateTime.now)())) {
    refresh();
  }

  final DatabaseHelper _db;
  final DateTime Function() _clock;
  final StreakSync? _sync;
  Future<void> _marking = Future.value();

  /// 受け付けた記録を端末へ書き終えるまで待つ。学習データを消す前に呼ぶ。
  /// 待たないと、消したあとに直前の回答の日付が書き戻る。
  Future<void> get settled => _marking;

  /// 今日が未達から達成に変わったとき（＝連続が伸びたとき）に呼ぶ。
  final void Function()? onExtended;

  Future<void> refresh() async {
    try {
      final summary = await _load(_clock());
      if (mounted) state = summary;
    } catch (_) {
      // 表示用の数字なので、読めなければ前の値のままにする。
    }
  }

  /// ほかの端末で解いた日を取り込む。通信できなければ端末の記録のまま。
  Future<void> syncFromCloud() async {
    if (await _sync?.pull() ?? false) await refresh();
  }

  Future<StreakSummary> _load(DateTime now) async => StreakSummary.compute(
        await _db.getGenerationDates(),
        now,
        rescued: await _db.getRescuedDates(),
      );

  /// 今日を「学習した日」として記録する。昨日を休んで期限前なら、昨日を救済する。
  Future<void> markToday() => _marking = _marking.then((_) => _markToday());

  Future<void> _markToday() async {
    final now = _clock();
    bool already;
    try {
      // state は起動直後だと読み込み前の空なので、DB を見て判定する。
      final before = await _load(now);
      already = before.isDone(now);
      if (!already) {
        final rescue = before.pendingRescueDate;
        final date = streakDateKey(now);
        final rescued = rescue == null ? null : streakDateKey(rescue);
        await _db.markGenerationDone(date, rescuedDate: rescued);
        // 送信は待たない。圏外なら溜めておき、次の同期で送る。
        unawaited(_sync?.record(date, rescuedDate: rescued));
      }
    } catch (_) {
      return;
    }
    if (already) return;
    await refresh();
    if (mounted) onExtended?.call();
  }
}

final streakProvider =
    StateNotifierProvider<StreakController, StreakSummary>((ref) {
  final controller = StreakController(
    DatabaseHelper.instance,
    sync: StreakSync.instance,
    onExtended: () => ref.read(streakCelebrationProvider.notifier).state++,
  );
  // 1問答えたら（確認クイズ・まとめクイズとも）今日を記録する。
  // 確認クイズは1問なので、回答すると結果を経ずに直接サマリーへ移る。
  ref.listen<QuizState>(quizControllerProvider, (prev, next) {
    final answered = (next is QuizShowResult && prev is! QuizShowResult) ||
        (next is QuizSummary && prev is QuizAnswering);
    if (answered) controller.markToday();
  });
  return controller;
});

/// 連続が伸びたときの演出を出す合図。値が変わるたびに学習画面のチップが祝う。
final streakCelebrationProvider = StateProvider<int>((ref) => 0);

/// チップが祝い終えた合図の値。クイズ中はチップが見えていないので、
/// 学習画面へ戻ったときに未消化の合図を祝う。
final streakCelebrationSeenProvider = StateProvider<int>((ref) => 0);
