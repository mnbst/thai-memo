import 'package:shared_preferences/shared_preferences.dart';

import '../core/config/app_config.dart';

/// first_open が付くのに初回ではない人（入れ直し・機種変更）を見分ける。
///
/// 端末に覚えた Analytics のインスタンスIDと今のIDを比べる。IDは入れ直しや
/// 機種変更で変わるが、shared_preferences はバックアップから戻ることがある。
///
/// 戻り値（どちらでもなければ null）:
///   auth_kept       — 設定は消えたがサインインが残っていた（iOS の Keychain）。
///                     ヒアリングから始まる
///   backup_restored — 設定がバックアップから戻った。ヒアリングは出ない
///
/// IDを覚えていない端末の2回目以降の起動（この記録を足す前からの利用者）は
/// 見分けられないので、覚えるだけで null を返す。
Future<String?> detectReinstall({
  required SharedPreferences prefs,
  required String? instanceId,
  required bool isFirstLaunch,
  required bool signedInThisLaunch,
}) async {
  // 計測が切られている端末では取れない。
  if (instanceId == null || instanceId.isEmpty) return null;
  final stored = prefs.getString(AppConfig.prefKeyAnalyticsInstanceId);
  if (stored == instanceId) return null;
  await prefs.setString(AppConfig.prefKeyAnalyticsInstanceId, instanceId);
  if (stored != null) return 'backup_restored';
  return isFirstLaunch && !signedInThisLaunch ? 'auth_kept' : null;
}
