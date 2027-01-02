import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../services/learning_progress_store.dart';
import 'loading_hold_provider.dart';
import 'sentence_provider.dart';

/// 学習タブのいまの段（例文 / まとめクイズ）。
final learningStageProvider =
    StateProvider<LearningStage>((ref) => LearningStage.sentence);

/// 学習タブに全画面の例文が出ているか。
///
/// 読み込み中・エラー・まとめクイズは明るい紙の面なので、下のタブの
/// 見た目（暗いガラス / 明るいガラス）をこれで切り替える。
final learnFeedVisibleProvider = Provider<bool>((ref) {
  if (ref.watch(learningStageProvider) != LearningStage.sentence) return false;
  final state = ref.watch(sentenceControllerProvider);
  final hold = ref.watch(tipsHoldProvider);
  return state is SentenceStateSuccess &&
      hold != null &&
      !hold.holdsSentence(state.sentence.id);
});
