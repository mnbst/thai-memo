import 'package:shared_preferences/shared_preferences.dart';

import '../core/config/app_config.dart';

/// 端末内でタイ語を認識できないとき、Apple のサーバーで認識してよいかの同意（iOS）。
///
/// 端末に保存するだけで、サーバーには持たない。録音のたびに見るので、
/// 設定で取り消せば次の録音から端末内だけに戻る。
///
/// 一度読んだ値は覚えておく。録音の開始で毎回ストレージを待つと、押してすぐ
/// 離したときに離した合図より先に録音が始まらず、録音が止まらなくなるため。
class ServerRecognitionConsent {
  const ServerRecognitionConsent._();

  static bool _loaded = false;
  static bool? _value;

  /// null：一度も同意していない／true：同意している／false：取り消した。
  static Future<bool?> load() async {
    if (_loaded) return _value;
    final prefs = await SharedPreferences.getInstance();
    _value = prefs.getBool(AppConfig.prefKeyServerRecognition);
    _loaded = true;
    return _value;
  }

  /// 読み込み済みなら待たずに返す。未読み込みなら null。
  static bool? get cachedAllowed => _loaded ? (_value ?? false) : null;

  static Future<bool> isAllowed() async => await load() ?? false;

  static Future<void> save(bool allowed) async {
    _value = allowed;
    _loaded = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConfig.prefKeyServerRecognition, allowed);
  }

  /// 同意を消して「一度も同意していない」に戻す。
  ///
  /// 同意は端末に1つなので、アカウントが替わったら消す。残すと、同意していない
  /// 次の人の声まで Apple へ送ってしまう。
  static Future<void> clear() async {
    _value = null;
    _loaded = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConfig.prefKeyServerRecognition);
  }
}
