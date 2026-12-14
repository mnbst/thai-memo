// =============================================================================
// speech_capture_service.dart
// ネイティブ側のマイク収録との橋渡し。
//
// マイクを握るのはネイティブの1箇所だけにしてある。録音プラグインと音声認識
// プラグインを並べると2つがマイクを奪い合い、片方しか動かないため。ネイティブ側で
// 1本の音声を「ピッチ解析用のPCM」と「音声認識」の両方へ分岐させている。
//
// 音声認識はどちらも端末内実行だけを使う。Android は 13（API 33）以降で、
// 端末内認識にタイ語が入っている場合に限る。それ以外は transcriptAvailable =
// false が返り、声調だけを判定する。
// =============================================================================


import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 収録1回ぶんの生の結果。
class SpeechCaptureResult {
  /// PCM16 / 16kHz / mono のバイト列。
  final Uint8List pcm16;

  /// 音声認識の結果。認識できなかった場合や非対応端末では空文字。
  final String transcript;

  /// この端末で音声認識まで行えたか。
  ///
  /// false のときは「発音が通じなかった」ではなく「判定していない」。
  /// UIで混同させないために分けている。
  final bool transcriptAvailable;

  /// 認識が使えなかった理由。実機での切り分け用。
  ///
  /// ok / ok_server（iOS：Apple のサーバーで認識した）/ server_failed（iOS：
  /// サーバー認識で通信できなかった）/ auth_denied / no_recognizer_for_locale /
  /// recognizer_unavailable / no_on_device_asset / language_unsupported
  /// （Android：端末内認識がタイ語を扱えない）/ android_unsupported / not_started。
  ///
  /// **シミュレータでは必ず no_on_device_asset になる**（端末内認識のアセットが
  /// 無いため）。実機でも、その端末にタイ語の認識アセットが入っていなければ同じ。
  /// 壊れているのか非対応なのかを区別できるようにこの値を返している。
  final String recognitionStatus;

  /// 変換前、マイクから届いた音声の最大振幅（0.0〜1.0）。
  ///
  /// 変換後のPCMが無音だったときに、マイクが無音なのか変換が壊しているのかを
  /// 切り分けるための計測。
  final double inputPeak;

  const SpeechCaptureResult({
    required this.pcm16,
    required this.transcript,
    required this.transcriptAvailable,
    this.recognitionStatus = 'not_started',
    this.inputPeak = 0,
  });

}

class SpeechCaptureService {
  static const MethodChannel _channel =
      MethodChannel('thai_memo/speech_capture');

  /// マイク（と音声認識）の使用許可。未許可なら要求ダイアログが出る。
  /// 現在の許可状態を返すだけ。ダイアログは出さない。
  ///
  /// iOS では、マイクが許可済みでも音声認識をまだ聞いていなければ false
  /// （[requestPermission] で聞かせるため）。
  Future<bool> hasPermission() async {
    final granted = await _channel.invokeMethod<bool>('hasPermission');
    return granted ?? false;
  }

  /// 許可ダイアログを出す。マイクが許可されたら true。
  ///
  /// iOS では音声認識の許可も続けて聞く（拒否されてもピッチ判定はできるので
  /// 戻り値には含めない）。
  Future<bool> requestPermission() async {
    final granted = await _channel.invokeMethod<bool>('requestPermission');
    return granted ?? false;
  }

  /// [localeId] の端末内認識がこの端末でどうなっているか（Android 13 以上）。
  ///
  /// installed／pending（ダウンロード中）／downloadable（入れれば使える）／
  /// unsupported（この端末では使えない）／unknown（調べられなかった）。
  Future<String> recognitionSupport({String localeId = 'th-TH'}) async {
    final status = await _channel
        .invokeMethod<String>('recognitionSupport', {'localeId': localeId});
    return status ?? 'unknown';
  }

  /// [localeId] の端末内認識の言語データを OS にダウンロードしてもらう。
  ///
  /// started／success／scheduled（あとで落とす）／requested（頼んだが結果は
  /// 分からない。Android 13）／failed。
  Future<String> downloadRecognitionModel({String localeId = 'th-TH'}) async {
    final status = await _channel.invokeMethod<String>(
        'downloadRecognitionModel', {'localeId': localeId});
    return status ?? 'failed';
  }

  /// 収録を開始する。
  ///
  /// [allowServerRecognition] が真なら、端末内で認識できないときに Apple の
  /// サーバーで認識する（iOS のみ。Android は無視する）。
  Future<void> start({
    String localeId = 'th-TH',
    bool allowServerRecognition = false,
  }) =>
      _channel.invokeMethod<void>('start', {
        'localeId': localeId,
        'allowServerRecognition': allowServerRecognition,
      });

  /// 収録を止め、PCMと認識結果を受け取る。
  Future<SpeechCaptureResult> stop() async {
    final raw = await _channel.invokeMapMethod<String, dynamic>('stop');
    if (raw == null) {
      return SpeechCaptureResult(
        pcm16: Uint8List(0),
        transcript: '',
        transcriptAvailable: false,
      );
    }

    return SpeechCaptureResult(
      pcm16: raw['pcm'] as Uint8List? ?? Uint8List(0),
      transcript: raw['transcript'] as String? ?? '',
      transcriptAvailable: raw['transcriptAvailable'] as bool? ?? false,
      recognitionStatus: raw['recognitionStatus'] as String? ?? 'not_started',
      inputPeak: (raw['inputPeak'] as num?)?.toDouble() ?? 0,
    );
  }

  /// 収録を破棄する。
  Future<void> cancel() => _channel.invokeMethod<void>('cancel');
}

/// 案内のボタンから使う。モックで差し替えられるようにプロバイダにする。
final speechCaptureServiceProvider =
    Provider<SpeechCaptureService>((ref) => SpeechCaptureService());
