// =============================================================================
// streak_rescue_notifier.dart
// 1日休んだとき「今日の12時までに解けば連続が続く」と知らせる端末内通知。
//
// サーバーは使わない。解いた時点で「2日後の朝」に予約しておき、次に解いたら
// 予約し直す。休まなければ届かない。予約時刻は streakRescueNoticeAt が決める。
// =============================================================================

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../l10n/app_localizations.dart';

class StreakRescueNotifier {
  StreakRescueNotifier._();
  static final StreakRescueNotifier instance = StreakRescueNotifier._();

  static const int _notificationId = 7001;
  static const String _channelId = 'streak_rescue';

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  Future<void> _tail = Future.value();

  /// 通知をタップしてアプリへ戻ったとき。終了していた場合は呼ばれないが、
  /// 起動すると学習タブから始まるので扱わなくてよい。
  VoidCallback? onTap;

  /// 予約を [at] に置き換える。null なら予約と表示済みの通知を消す。
  ///
  /// 続けて呼ばれても、最後の呼び出しの内容が残るよう順に処理する。
  Future<void> update({DateTime? at, int days = 0, L10n? l10n}) =>
      _tail = _tail.then((_) => _update(at, days, l10n));

  Future<void> cancel() => update();

  Future<void> _update(DateTime? at, int days, L10n? l10n) async {
    try {
      await _ensureInitialized();
      await _plugin.cancel(id: _notificationId);
      if (at == null || l10n == null || !at.isAfter(DateTime.now())) return;
      await _plugin.zonedSchedule(
        id: _notificationId,
        // 端末の現地時刻をそのまま瞬間として渡す（タイムゾーンDBは要らない）。
        scheduledDate: tz.TZDateTime.from(at, tz.UTC),
        title: l10n.streakRescueNoticeTitle,
        body: l10n.streakRescueNoticeBody(days),
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            l10n.streakRescueChannelName,
            channelDescription: l10n.streakRescueChannelDescription,
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: const DarwinNotificationDetails(),
        ),
        // 正確なアラームは権限の申告が要る。期限まで3時間あるので多少の遅れは許す。
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } catch (e) {
      // 案内だけの通知なので、予約できなくても学習は止めない。
      debugPrint('StreakRescueNotifier: update failed: $e');
    }
  }

  Future<void> _ensureInitialized() async {
    if (_initialized) return;
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
        // 許可は毎日例文の通知の案内で取る。ここでは求めない。
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (_) => onTap?.call(),
    );
    _initialized = true;
  }
}
