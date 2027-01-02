import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/thai_sentence.dart';
import 'sentence_provider.dart';

/// クイズに1度でも正解した例文のID（例文の上の緑のバーとサムネイル）。
final clearedSentenceIdsProvider = FutureProvider<Set<String>>(
  (ref) => ref.watch(sentenceRepositoryProvider).clearedSentenceIds(),
);

/// この起動で付け外ししたお気に入り。
///
/// セットの例文は読み込んだ時点の写しなので、付け外しはここを重ねて見る。
final favoriteOverridesProvider =
    StateProvider<Map<String, bool>>((ref) => const {});

/// [sentence] をお気に入りにしているか。
bool watchIsFavorite(WidgetRef ref, ThaiSentence sentence) =>
    ref.watch(favoriteOverridesProvider.select((m) => m[sentence.id])) ??
    sentence.isFavorite;

/// お気に入りを付け外しする。保存に失敗したら見た目を戻す。
Future<void> toggleSentenceFavorite(
    WidgetRef ref, ThaiSentence sentence) async {
  final id = sentence.id;
  if (id == null) return;
  // 保存を待つあいだに画面が閉じることがあるので、先に取っておく。
  final overrides = ref.read(favoriteOverridesProvider.notifier);
  final repository = ref.read(sentenceRepositoryProvider);
  final container = ProviderScope.containerOf(ref.context, listen: false);
  final before = overrides.state[id] ?? sentence.isFavorite;
  overrides.state = {...overrides.state, id: !before};
  try {
    await repository.toggleFavorite(id, !before);
    container.invalidate(allSentencesProvider);
  } catch (e) {
    debugPrint('failed to update favorite: $e');
    overrides.state = {...overrides.state, id: before};
  }
}
