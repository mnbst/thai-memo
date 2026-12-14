import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../services/server_recognition_consent.dart';

/// Apple のサーバーで認識してよいかの同意（iOS）。
///
/// null：一度も同意していない／true：同意している／false：取り消した。
/// 設定画面のスイッチは、一度でも同意した人（null 以外）にだけ出す。
final serverRecognitionProvider =
    StateNotifierProvider<ServerRecognitionController, bool?>(
  (ref) => ServerRecognitionController(),
);

class ServerRecognitionController extends StateNotifier<bool?> {
  ServerRecognitionController() : super(null) {
    _load();
  }

  Future<void> _load() async {
    final value = await ServerRecognitionConsent.load();
    if (mounted) state = value;
  }

  Future<void> set(bool allowed) async {
    state = allowed;
    await ServerRecognitionConsent.save(allowed);
  }
}
