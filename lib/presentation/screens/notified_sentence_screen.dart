// =============================================================================
// notified_sentence_screen.dart
// 通知をタップしたときに、いまの画面の上に重ねて開く例文の画面。
// 下のボタンで閉じると、重ねる前の画面（クイズの途中など）がそのまま出る。
// =============================================================================

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/thai_sentence.dart';
import '../../l10n/app_localizations.dart';
import '../../services/learning_progress_store.dart';
import '../../services/sentence_view_marker.dart';
import '../providers/learning_stage_provider.dart';
import '../widgets/sentence_feed.dart';

class NotifiedSentenceScreen extends ConsumerStatefulWidget {
  static const routeName = 'notified_sentence';

  const NotifiedSentenceScreen({super.key, required this.sentence});

  /// 端末にまだ無ければ、取り込みが終わるまで待つ。取れなければ null。
  final Future<ThaiSentence?> sentence;

  @override
  ConsumerState<NotifiedSentenceScreen> createState() =>
      _NotifiedSentenceScreenState();
}

class _NotifiedSentenceScreenState
    extends ConsumerState<NotifiedSentenceScreen> {
  ThaiSentence? _sentence;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final sentence = await widget.sentence;
    if (!mounted) return;
    setState(() {
      _sentence = sentence;
      _failed = sentence == null;
    });
  }

  void _close() => Navigator.of(context).pop();

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final inQuiz =
        ref.watch(learningStageProvider) == LearningStage.summaryQuiz;
    final returnLabel = inQuiz ? l10n.feedReturnQuiz : l10n.feedReturnLearning;
    final sentence = _sentence;
    if (sentence == null) {
      return Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Column(
              children: [
                Expanded(
                  child: Center(
                    child: _failed
                        ? Text(l10n.errLoadFailed, textAlign: TextAlign.center)
                        : const CircularProgressIndicator(),
                  ),
                ),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(56),
                  ),
                  onPressed: _close,
                  icon: const Icon(Icons.undo_rounded),
                  label: Text(returnLabel),
                ),
              ],
            ),
          ),
        ),
      );
    }
    // 確認クイズは出さない。出題の状態を、下に残したクイズと共用しているため。
    return Scaffold(
      body: SentenceFeed(
        sentences: [sentence],
        index: 0,
        source: 'notification',
        returnLabel: returnLabel,
        onBack: _close,
        // 見た例文として記録する（まとめクイズに出してよい）。
        onPageShown: (_) => SentenceViewMarker.instance.markViewed(sentence.id),
      ),
    );
  }
}
