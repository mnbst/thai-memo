import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thai_memo/core/config/app_config.dart';
import 'package:thai_memo/services/reinstall_detector.dart';

void main() {
  Future<String?> detect({
    String? stored,
    String? instanceId = 'new',
    bool isFirstLaunch = true,
    bool signedInThisLaunch = false,
  }) async {
    SharedPreferences.setMockInitialValues({
      if (stored != null) AppConfig.prefKeyAnalyticsInstanceId: stored,
    });
    return detectReinstall(
      prefs: await SharedPreferences.getInstance(),
      instanceId: instanceId,
      isFirstLaunch: isFirstLaunch,
      signedInThisLaunch: signedInThisLaunch,
    );
  }

  test('まったくの新規は入れ直しにしない', () async {
    expect(await detect(signedInThisLaunch: true), isNull);
  });

  test('設定が消えてサインインだけ残っていれば auth_kept', () async {
    expect(await detect(), 'auth_kept');
  });

  test('設定が戻ってIDが変わっていれば backup_restored', () async {
    expect(
        await detect(stored: 'old', isFirstLaunch: false), 'backup_restored');
  });

  test('ヒアリングの途中で閉じて開き直した人は入れ直しにしない', () async {
    expect(await detect(stored: 'new'), isNull);
  });

  test('IDを覚える前からの利用者は null で、次から比べられるよう覚える', () async {
    expect(await detect(isFirstLaunch: false), isNull);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(AppConfig.prefKeyAnalyticsInstanceId), 'new');
  });

  test('IDが取れなければ何もしない', () async {
    expect(await detect(stored: 'old', instanceId: null), isNull);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(AppConfig.prefKeyAnalyticsInstanceId), 'old');
  });
}
