import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/models/thai_sentence.dart';
import 'sentence_audio_cache.dart';
import 'tts_service.dart';

/// 「聞く」ボタン1つでお手本を鳴らす。
///
/// 押すと鳴り、読み込み中か再生中にもう一度押すと止まる。頭出しや
/// リピートが要る場面では SentenceAudioPlayer を使う。
class SentenceListenController extends ChangeNotifier {
  SentenceListenController({
    required TtsService tts,
    required TtsSpeed Function() speed,
    this.onPlay,
  })  : _tts = tts,
        _speed = speed;

  final TtsService _tts;
  final TtsSpeed Function() _speed;

  /// 再生を始めたとき（計測用）。
  final void Function(ThaiSentence sentence)? onPlay;

  String? _active;
  bool _loading = false;
  bool _disposed = false;
  int _request = 0;

  /// [sentence] の音声を取りに行っていて、まだ鳴っていない。
  bool isLoading(ThaiSentence sentence) =>
      _loading && _active == sentence.thaiText;

  /// [sentence] を鳴らしている。
  bool isPlaying(ThaiSentence sentence) =>
      !_loading && _active == sentence.thaiText;

  Future<void> toggle(ThaiSentence sentence) => _start(
        sentence,
        stopOnly: _active == sentence.thaiText,
      );

  /// [sentence] を読み込み中か再生中なら、いまの速度で頭から鳴らし直す。
  Future<void> restartIfActive(ThaiSentence sentence) async {
    if (_active == sentence.thaiText) await _start(sentence, stopOnly: false);
  }

  Future<void> _start(ThaiSentence sentence, {required bool stopOnly}) async {
    final request = ++_request;
    _set(stopOnly ? null : sentence.thaiText);
    await _tts.stopAll();
    if (stopOnly || request != _request) return;
    onPlay?.call(sentence);
    try {
      await _tts.speakSentence(
        SentenceAudioSource.of(sentence),
        speed: _speed(),
        stillWanted: () => request == _request,
        onLoading: (loading) {
          if (request == _request) _set(sentence.thaiText, loading: loading);
        },
      );
    } finally {
      if (request == _request) _set(null);
    }
  }

  void stop() {
    if (_active == null) return;
    _request++;
    _set(null);
    unawaited(_tts.stopAll());
  }

  void _set(String? active, {bool loading = false}) {
    if (_active == active && _loading == loading) return;
    _active = active;
    _loading = loading;
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    stop();
    super.dispose();
  }
}
