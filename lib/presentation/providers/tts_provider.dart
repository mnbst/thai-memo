import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/config/app_config.dart';
import '../../services/sentence_audio_cache.dart';
import '../../services/tts_service.dart';

final ttsServiceProvider = Provider<TtsService>((ref) {
  final service = TtsService(audioCache: SentenceAudioCache());
  ref.onDispose(() => service.dispose());
  return service;
});

/// 発音練習のお手本の再生速度。例文をまたいで引き継ぎ、端末に覚えておく。
/// 例文画面・解説の「聞く」には効かせない（いつも1倍）。
final ttsSpeedProvider =
    NotifierProvider<TtsSpeedNotifier, TtsSpeed>(TtsSpeedNotifier.new);

class TtsSpeedNotifier extends Notifier<TtsSpeed> {
  bool _changed = false;

  @override
  TtsSpeed build() {
    unawaited(_restore());
    return TtsSpeed.normal;
  }

  Future<void> _restore() async {
    final prefs = await SharedPreferences.getInstance();
    final saved =
        TtsSpeed.values.asNameMap()[prefs.getString(AppConfig.prefKeyTtsSpeed)];
    // 読み終わる前に押されていたら、押したほうを残す。
    if (saved != null && !_changed) state = saved;
  }

  /// 次の段に進める。
  Future<void> cycle() async {
    _changed = true;
    final next = state = state.next;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConfig.prefKeyTtsSpeed, next.name);
  }
}
