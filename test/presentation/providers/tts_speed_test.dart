import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thai_memo/core/config/app_config.dart';
import 'package:thai_memo/presentation/providers/tts_provider.dart';
import 'package:thai_memo/services/tts_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('選んだ速度を、開き直しても引き継ぐ', () async {
    SharedPreferences.setMockInitialValues({});
    final first = ProviderContainer();
    addTearDown(first.dispose);
    await first.read(ttsSpeedProvider.notifier).cycle();
    expect(first.read(ttsSpeedProvider), TtsSpeed.slight);

    final second = ProviderContainer();
    addTearDown(second.dispose);
    second.read(ttsSpeedProvider);
    await pumpEventQueue();
    expect(second.read(ttsSpeedProvider), TtsSpeed.slight);
  });

  test('保存した値が読めなければ 1.0x にする', () async {
    SharedPreferences.setMockInitialValues(
        {AppConfig.prefKeyTtsSpeed: 'unknown'});
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(ttsSpeedProvider);
    await pumpEventQueue();
    expect(container.read(ttsSpeedProvider), TtsSpeed.normal);
  });
}
