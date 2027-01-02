import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thai_memo/core/config/app_config.dart';
import 'package:thai_memo/data/models/thai_sentence.dart';
import 'package:thai_memo/presentation/providers/tts_provider.dart';
import 'package:thai_memo/services/sentence_listen_controller.dart';
import 'package:thai_memo/services/tts_service.dart';

class _RecordingTts extends Fake implements TtsService {
  final speeds = <TtsSpeed>[];

  @override
  Future<void> stopAll() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #speakSentence) {
      speeds.add(invocation.namedArguments[#speed] as TtsSpeed);
      // 鳴り続けている間として、終わらない Future を返す。
      return Future<bool>.delayed(const Duration(days: 1), () => true);
    }
    return super.noSuchMethod(invocation);
  }
}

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

  testWidgets('鳴っている例文だけ、新しい速度で鳴らし直す', (tester) async {
    final sentence = ThaiSentence(
      id: 's',
      thaiText: 'ขอน้ำหน่อย',
      pronunciation: '',
      japaneseTranslation: '',
      wordBreakdowns: const [],
    );
    final tts = _RecordingTts();
    var speed = TtsSpeed.normal;
    final listen = SentenceListenController(tts: tts, speed: () => speed);

    await listen.restartIfActive(sentence);
    expect(tts.speeds, isEmpty);

    listen.toggle(sentence);
    await tester.pump();
    speed = TtsSpeed.slow;
    listen.restartIfActive(sentence);
    await tester.pump();
    expect(tts.speeds, [TtsSpeed.normal, TtsSpeed.slow]);
    expect(listen.isPlaying(sentence), isTrue);

    listen.dispose();
    await tester.pump(const Duration(days: 2));
  });
}
