import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'quiz_provider.dart';
import 'sentence_provider.dart';

/// 読み込み中の Tips を、読み込みが終わっても右矢印が押されるまで残すかどうか。
///
/// 例文の生成とまとめクイズの生成で使う。Tips を出した（読み込みを見せた）回は
/// 立て、右矢印で下ろす。画面を作り直しても、アプリを再起動しても同じ状態に
/// 戻れるよう、端末に保存する。
enum LoadingHoldKind {
  sentence('loading_hold_sentence'),
  summaryQuiz('loading_hold_summary_quiz');

  const LoadingHoldKind(this.prefsKey);

  final String prefsKey;
}

/// 立っているか。端末から読み終わるまでは null（呼び出し側は待ちの面のまま）。
class LoadingHoldController extends FamilyNotifier<bool?, LoadingHoldKind> {
  @override
  bool? build(LoadingHoldKind kind) {
    switch (kind) {
      case LoadingHoldKind.sentence:
        // 立てるのはサーバーで生成した例文が届いたときだけ。起動時に端末から
        // 読むだけの読み込みでは立てない（開くたびに矢印が出るため）。
        ref.listen<SentenceState>(sentenceControllerProvider, (prev, next) {
          if (prev is SentenceStateLoading &&
              next is SentenceStateSuccess &&
              next.generated) {
            _set(true);
          } else if (next is SentenceStateError || next is SentenceStateEmpty) {
            _set(false);
          }
        });
      case LoadingHoldKind.summaryQuiz:
        // 確認クイズも同じコントローラーで生成するので、答えを1問見た時点・
        // 結果に着いた時点でも下ろす（途中から再開したまとめクイズに残さない）。
        ref.listen<QuizState>(quizControllerProvider, (_, next) {
          if (next is QuizGenerating) {
            _set(true);
          } else if (next is QuizShowResult ||
              next is QuizSummary ||
              next is QuizError ||
              next is QuizNoSentences) {
            _set(false);
          }
        });
    }
    // まとめクイズの生成が始まってから初めて見られた回も、Tips を出している
    // 最中なので立てる。
    if (kind == LoadingHoldKind.summaryQuiz &&
        ref.read(quizControllerProvider) is QuizGenerating) {
      _save(true);
      return true;
    }
    _load();
    return null;
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    // 読み終わる前に読み込みが始まっていたら、そちらを優先する。
    state ??= prefs.getBool(arg.prefsKey) ?? false;
  }

  /// 右矢印が押された。
  void release() => _set(false);

  void _set(bool value) {
    if (state == value) return;
    state = value;
    _save(value);
  }

  void _save(bool value) {
    SharedPreferences.getInstance().then((p) => p.setBool(arg.prefsKey, value));
  }
}

final loadingHoldProvider =
    NotifierProvider.family<LoadingHoldController, bool?, LoadingHoldKind>(
  LoadingHoldController.new,
);
