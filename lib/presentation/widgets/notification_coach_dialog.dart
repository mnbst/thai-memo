import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/config/app_config.dart';
import '../../core/constants/mascot_lines.dart';
import '../../core/notify_slots.dart';
import '../../l10n/app_localizations.dart';
import '../../services/push_notification_service.dart';
import '../providers/analytics_provider.dart';
import '../providers/remaining_quota_provider.dart';
import '../providers/settings_provider.dart';
import 'mascot.dart';
import 'notify_hour_sheet.dart';

/// 毎日例文通知を「継続をサポートする機能」として紹介するコーチングダイアログ。
///
/// スースーが通知をすすめ、届く時刻をその場で選んでもらう。主ボタンを押すと
/// 選んだ時刻を返し、呼び出し側が通知時刻に保存してからOSの許可要求を出す。
/// 以前は設定画面のトグルまで自分で辿らせていたが、承諾した人がトグルに到達せず
/// トークン登録まで届いていなかった（2026-08時点でアクティブの23%しか登録なし）。
/// iOSの許可ダイアログは一度拒否されると二度と出せないため、何のための通知かを
/// このダイアログで伝えてから聞く、という順序自体は変えない。
///
/// 時刻の初期値は [initialHour]（呼び出し側は今の時刻を渡す）。案内はクイズを
/// 終えた直後に出るので、今まさに勉強できている時間をそのまま提案する。
class NotificationCoachDialog extends StatefulWidget {
  const NotificationCoachDialog({super.key, required this.initialHour});

  final int initialHour;

  @override
  State<NotificationCoachDialog> createState() =>
      _NotificationCoachDialogState();
}

class _NotificationCoachDialogState extends State<NotificationCoachDialog> {
  late int _hour = widget.initialHour;

  Future<void> _pickHour() async {
    final picked = await showNotifyHourSheet(context, initial: _hour);
    if (picked != null && mounted) setState(() => _hour = picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final theme = Theme.of(context);
    final time = formatNotifyHour(_hour);
    final tone = notifyHourTone(_hour);
    return AlertDialog(
      // 端末の文字サイズを大きくしている場合でも溢れないようにする。
      scrollable: true,
      // 吹き出しを1行10字超に広げるため、画面の左右の余白を既定（40）より詰める。
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      contentPadding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      actionsPadding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 時刻を変えるたびに作り直し、出てきたときの動きをもう一度流す。
          MascotSpeech(
            key: ValueKey(_hour),
            mood: tone.mood,
            line: MascotLines.notifCoach,
            size: 84,
          ),
          const SizedBox(height: 14),
          OutlinedButton(
            onPressed: _pickHour,
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
              side: BorderSide(color: theme.colorScheme.primary, width: 2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('${l10n.notifCoachEvery} ',
                    style: theme.textTheme.titleMedium),
                Text(
                  time,
                  style: theme.textTheme.headlineMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.expand_more_rounded),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _NotificationPreview(tone: tone),
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(
              l10n.notifCoachChangeLater,
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 11,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.85),
              ),
            ),
          ),
        ],
      ),
      actions: [
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: () => Navigator.pop(context, _hour),
            child: Text(l10n.notifCoachEnableAt(time)),
          ),
        ),
        SizedBox(
          width: double.infinity,
          child: TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.notifCoachLater),
          ),
        ),
      ],
    );
  }
}

/// 届く時刻の時間帯ごとの、通知タイトル（スースーのひとこと）と表情。
/// 区切りはサーバーと同じ（5〜10時が朝、11〜16時が昼、それ以外が夜）。
({MascotLine title, MascotMood mood}) notifyHourTone(int hour) =>
    switch (hour) {
      >= 5 && <= 10 => (
          title: MascotLines.notifTitleMorning,
          mood: MascotMood.cheer
        ),
      >= 11 && <= 16 => (
          title: MascotLines.notifTitleNoon,
          mood: MascotMood.normal
        ),
      _ => (title: MascotLines.notifTitleNight, mood: MascotMood.happy),
    };

/// 実際に届く通知の見本（ロック画面風）。
///
/// タイトルは時間帯のスースーのひとこと、右にスースーの絵、本文は
/// タイ文 /（発音）/ → 訳 の3行。通知の文面（Cloud Functions の
/// BuildNotificationText）を変えたらここも揃える。OSごとに実物の見た目は
/// 違うため、スクリーンショットではなくアプリのテーマで描いて
/// 「何が書かれた通知か」だけを伝える。
class _NotificationPreview extends StatelessWidget {
  const _NotificationPreview({required this.tone});

  final ({MascotLine title, MascotMood mood}) tone;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    // ロック画面の通知は白地なので、テーマに関わらず黒い字で描く。
    // タイ文字は声調記号が上下に付くため、行高は詰めすぎない。
    const ink = TextStyle(color: Colors.black87, fontSize: 12, height: 1.35);
    final subdued = ink.copyWith(color: Colors.black54);
    Widget line(String text, TextStyle style) => Text(
          text,
          style: style,
          // 見本は「こういうものが届く」が伝われば足りるので1行ずつに収める。
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        );
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1B2440), Color(0xFF2A4C8F)],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(7),
              child: Image.asset('assets/appicon.png', width: 30, height: 30),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        // 実機の通知は幅が広く1行に収まるので、見本では切らずに縮める。
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            tone.title.of(Localizations.localeOf(context)),
                            maxLines: 1,
                            style: ink.copyWith(
                                fontSize: 13, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                      Text(l10n.notifCoachNow, style: subdued),
                    ],
                  ),
                  line('ขอบคุณสำหรับกาแฟนะครับ', ink),
                  line('（khop khun samrap kafae na khrap）', subdued),
                  line(l10n.notifCoachSampleBody, ink),
                ],
              ),
            ),
            const SizedBox(width: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(7),
              child: Container(
                width: 40,
                height: 40,
                color: const Color(0xFFE8EEF9),
                child: Image.asset(tone.mood.asset, fit: BoxFit.contain),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// コーチングダイアログを表示し、選ばれた通知時刻を返す。
///
/// 「今はしない」やバリアタップなど、主ボタン以外で閉じた場合は null
/// （許可要求を出さない）。[initialHour] を省くと今の時刻から始める。
Future<int?> showNotificationCoachDialog(
  BuildContext context, {
  int? initialHour,
}) {
  return showDialog<int>(
    context: context,
    builder: (context) => NotificationCoachDialog(
      initialHour: initialHour ?? DateTime.now().hour,
    ),
  );
}

/// コーチングダイアログを出すべきか。
///
/// [permissionGranted] はバナー・音つきの配信が許可されているかで、null は
/// 判定不能（取得失敗）。既に許可済みなら紹介する必要がなく、判定不能なら
/// 出さずに次の機会へ回す。
/// アプリ内設定 `dailyReminderEnabled` は既定オンで、OSが未許可でも
/// syncPushRegistration がオフに倒すまで true のままなので判定には使わない。
///
/// 一度出した人には、[repromptVersion]（このリリースの再案内の印）が
/// [repromptedVersion]（端末に記録した印）と違うときだけもう一度出す。
/// OSの許可を一度も求めていない（[canRequestPermission] が true）人に限る。
/// 拒否済みの人に出しても iOS は許可ダイアログを出せない。
bool shouldShowNotificationCoach({
  required bool coachShown,
  required bool? permissionGranted,
  bool? canRequestPermission,
  String? repromptVersion,
  String? repromptedVersion,
}) {
  if (permissionGranted != false) return false;
  if (!coachShown) return true;
  return canRequestPermission == true &&
      repromptVersion != null &&
      repromptVersion != repromptedVersion;
}

/// 通知の再案内A/Bの群。
enum NotificationRepromptArm {
  /// 再案内を出す群
  show,

  /// 再案内を出さない群（比較対照）
  holdout,
}

/// 再案内A/Bの実験ID。リリースの印ごとに別の実験として扱う。
String notificationRepromptExperimentId(String version) =>
    'notif_reprompt_$version';

/// uid と実験IDから群を決める。
///
/// 端末の乱数ではなく uid のハッシュで決めるので、再インストールしても群が
/// 変わらず、分析側（scripts/notif_reprompt_experiment.py）でも同じ計算で
/// 再現できる。ハッシュは FNV-1a 32bit（UTF-8 バイト列）。
NotificationRepromptArm assignNotificationRepromptArm(
  String uid,
  String experimentId,
) {
  var hash = 0x811c9dc5;
  for (final byte in utf8.encode('$uid:$experimentId')) {
    hash ^= byte;
    hash = (hash * 0x01000193) & 0xffffffff;
  }
  return hash.isEven
      ? NotificationRepromptArm.show
      : NotificationRepromptArm.holdout;
}

/// 毎日例文通知を継続サポート機能として紹介する。出したら true。
///
/// 出す場面は [trigger] で記録する。初回のまとめクイズのあと、ペイウォールを
/// 閉じて次のセットを読み込んでいる間（after_first_set）だけ。プレミアムは
/// ペイウォールなしで同じ場面に出す。初回導線を過ぎた人には出さない。
/// 2026-11 に一度、ペイウォールと重ねないよう設定タブ（settings_tab）へ移したが、
/// 承諾率が下がる場面なので、ペイウォールを閉じた後に出す形にした（2026-11）。
/// 2026-10-29〜 は確認クイズのあと（次の例文が出たとき）にも初回だけ出して
/// いたが、読み始めた2本目をさえぎるうえ、まとめクイズまでの導線は最初の例文の
/// 「学習の手順」カードに任せることにしたのでやめた（2026-11）。
///
/// 体験する前に出すと通知そのものを断られやすい（iOSでは一度拒否されると
/// 二度と要求できない）ため、インストール直後には出さない。設定タブを開いた
/// ときに出していた期間（2026-08-24〜）は承諾率が12%で、まとめクイズ完了時に
/// 出していた期間（45%）より大きく下がったため、ここへ戻した。
/// 「通知をオンにする」を押したらその場でOSの許可要求まで出す。
/// 断った人への再案内はリリースごとに [AppConfig.notificationCoachRepromptVersion] で決める。
Future<bool> maybeShowNotificationCoach(
  BuildContext context,
  WidgetRef ref, {
  required String trigger,
}) async {
  final controller = ref.read(settingsControllerProvider.notifier);
  // 初期化前の state は「表示済み」側の既定値なので、読む前に必ず待つ。
  await controller.initialized;
  if (!context.mounted) return false;

  final settings = ref.read(settingsControllerProvider);
  final coachShown = settings.notificationCoachShown;
  const repromptVersion = AppConfig.notificationCoachRepromptVersion;
  final permissionGranted =
      await controller.hasProminentNotificationPermission();
  // 再案内の候補になるときだけ OS の状態を聞く。
  final canRequest = coachShown &&
          permissionGranted == false &&
          repromptVersion != null &&
          repromptVersion != settings.notificationCoachRepromptedVersion
      ? await controller.canRequestNotificationPermission()
      : null;
  if (!shouldShowNotificationCoach(
    coachShown: coachShown,
    permissionGranted: permissionGranted,
    canRequestPermission: canRequest,
    repromptVersion: repromptVersion,
    repromptedVersion: settings.notificationCoachRepromptedVersion,
  )) {
    // 許可済みだと確認できたときだけ、紹介不要として記録する。判定不能（null）
    // で記録すると、一度の取得失敗でそのユーザーが恒久的に案内対象から外れる。
    if (!coachShown && permissionGranted == true) {
      await controller.markNotificationCoachShown();
    }
    return false;
  }
  // 前面に別の画面がある間は出さない。ここで出さなくても表示済みフラグは
  // 立たないため、次に設定タブを開いたときに出し直される。
  if (!context.mounted || ModalRoute.of(context)?.isCurrent != true) {
    return false;
  }

  final analytics = ref.read(analyticsServiceProvider);
  final source = coachShown ? 'reprompt' : 'first';

  // 再案内は半分の人にだけ出し、出さない群と継続率を比べる（A/B）。
  // 出さない群も対象になった時点で記録し、同じリリースでは判定し直さない。
  if (coachShown && repromptVersion != null) {
    final uid = controller.currentUid;
    // uid が無いと群を再現できないので、実験に入れず今回は見送る。
    if (uid == null) return false;
    final experimentId = notificationRepromptExperimentId(repromptVersion);
    final arm = assignNotificationRepromptArm(uid, experimentId);
    unawaited(
      controller.recordNotificationRepromptExperiment(
        experimentId: experimentId,
        arm: arm.name,
      ),
    );
    if (arm == NotificationRepromptArm.holdout) {
      unawaited(
        analytics.logNotificationCoach(
            action: 'holdout', source: source, trigger: trigger),
      );
      await controller.markNotificationCoachReprompted(repromptVersion);
      return false;
    }
  }
  unawaited(analytics.logNotificationCoach(
      action: 'shown', source: source, trigger: trigger));

  final hour = await showNotificationCoachDialog(context);
  final accepted = hour != null;
  unawaited(
    analytics.logNotificationCoach(
      action: accepted ? 'accepted' : 'dismissed',
      source: source,
      trigger: trigger,
    ),
  );
  // 出したら結果に関わらず記録する。初回もこのリリースの再案内を済ませた
  // 扱いにし、断った直後に同じリリースの再案内が続かないようにする。
  await controller.markNotificationCoachShown();
  if (repromptVersion != null) {
    await controller.markNotificationCoachReprompted(repromptVersion);
  }
  if (hour == null || !context.mounted) return true;

  // 選んだ時刻を先に通知時刻へ保存する。許可を断られても時刻は残り、
  // あとで設定からオンにしたときにその時刻で届く。枠の数は設定画面を開くまで
  // プランに合わせ直されないので、ここでも先に合わせる。
  // 保存（サーバーへの書き込み）に失敗しても許可要求は続ける。案内は表示済みに
  // なっているので、ここで止めると通知をオンにする機会が無くなる。
  try {
    await controller.syncNotifySlotsPlan(
        premium: ref.read(effectivePremiumProvider));
    await controller.setNotifySlots(withPrimaryNotifyHour(
        ref.read(settingsControllerProvider).notifySlots, hour));
  } catch (_) {}
  if (!context.mounted) return true;

  // ここでOSの許可ダイアログが出る。答えるまで下の await は返らないため、
  // 要求に入ったこと自体を先に記録する。これが無いと「ダイアログを放置して
  // アプリを離れた」と「許可後の登録が終わらなかった」を後から区別できない。
  unawaited(analytics.logNotificationCoach(
      action: 'requesting', source: source, trigger: trigger));
  final result = await controller.setDailyReminderEnabled(true);
  unawaited(
    analytics.logNotificationCoach(
        action: result?.name ?? 'denied', source: source, trigger: trigger),
  );
  if (!context.mounted) return true;
  // pending は許可が取れているので、登録待ちでも成功として伝える。
  // quiet（昇格を断られた）は「届きます」と言うと嘘になるので分ける。
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(switch (result) {
        PushEnableResult.denied =>
          L10n.of(context).settingsAllowNotificationInOsSettings,
        PushEnableResult.quiet => L10n.of(context).notifCoachStillQuiet,
        _ => L10n.of(context).notifCoachEnabled,
      }),
    ),
  );
  return true;
}
