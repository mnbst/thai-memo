import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/config/app_config.dart';
import '../providers/analytics_provider.dart';

/// 最初の例文でだけ案内する手順（解説を開く → 確認クイズを解く）の状態。
///
/// 1本目で止まる人が多い（prod 10月: 止まった人の6割）。読み物や暗幕の案内は
/// 読まれても次の操作につながらなかったので、次の一手を1つずつ出す
/// （表示は SentenceFeed）。
enum FirstSetStep { openDetail, quiz }

/// 最初の例文の ID を端末に1つだけ決めて持つ。
///
/// 決めるのは学習タブに初めて例文が出たとき。確認クイズを解いたことがある人
/// （アップデートした既存ユーザー・別端末）は空文字を入れて、どの例文にも
/// 出さない。null はまだ決めていない。
class FirstSentenceIdController extends StateNotifier<String?> {
  FirstSentenceIdController({bool load = true}) : super(null) {
    if (load) unawaited(_load());
  }

  /// モック・テスト用。最初から [state] を最初の例文として持つ。
  FirstSentenceIdController.fixed(super.state);

  bool _decided = false;

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(AppConfig.prefKeyFirstSentenceId);
    if (saved != null && mounted) {
      _decided = true;
      state = saved;
    }
  }

  /// [sentenceId] を最初の例文にしてよいか確かめて決める。既に決まっていれば何もしない。
  Future<void> claim(
    String sentenceId, {
    required Future<bool> Function() isNewLearner,
  }) async {
    if (_decided || state != null) return;
    _decided = true;
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(AppConfig.prefKeyFirstSentenceId);
    final value = saved ?? (await isNewLearner() ? sentenceId : '');
    if (saved == null) {
      await prefs.setString(AppConfig.prefKeyFirstSentenceId, value);
    }
    if (mounted) state = value;
  }
}

final firstSentenceIdProvider =
    StateNotifierProvider<FirstSentenceIdController, String?>(
  (ref) => FirstSentenceIdController(),
);

/// 済んだ手順。端末に残し、翌日開いてもチェックはそのまま。
class FirstStepsDoneController extends StateNotifier<Set<FirstSetStep>> {
  FirstStepsDoneController({bool load = true}) : super(const {}) {
    if (load) unawaited(_load());
  }

  /// モック・テスト用。
  FirstStepsDoneController.fixed(super.done);

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final names = prefs.getStringList(AppConfig.prefKeyFirstStepsDone) ?? [];
    if (!mounted) return;
    state = {
      ...state,
      for (final step in FirstSetStep.values)
        if (names.contains(step.name)) step,
    };
  }

  /// 済んだことにする。初めて済んだときだけ true。
  Future<bool> mark(FirstSetStep step) async {
    if (state.contains(step)) return false;
    state = {...state, step};
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      AppConfig.prefKeyFirstStepsDone,
      [for (final s in state) s.name],
    );
    return true;
  }
}

final firstStepsDoneProvider =
    StateNotifierProvider<FirstStepsDoneController, Set<FirstSetStep>>(
  (ref) => FirstStepsDoneController(),
);

/// [sentenceId] が最初の例文か。
bool isFirstSentence(WidgetRef ref, String? sentenceId) {
  final first = ref.watch(firstSentenceIdProvider);
  return sentenceId != null && first != null && first == sentenceId;
}

/// 最初の例文のとき、[step] を済んだことにして計測する。
void markFirstStep(WidgetRef ref, String? sentenceId, FirstSetStep step) {
  final first = ref.read(firstSentenceIdProvider);
  if (sentenceId == null || first != sentenceId) return;
  // mark の完了時には画面が閉じていることがある。ref はその前に読んでおく。
  final analytics = ref.read(analyticsServiceProvider);
  unawaited(
    ref.read(firstStepsDoneProvider.notifier).mark(step).then((isNew) {
      if (isNew) {
        unawaited(analytics.logCoachMark(id: 'first_steps', action: step.name));
      }
    }),
  );
}
