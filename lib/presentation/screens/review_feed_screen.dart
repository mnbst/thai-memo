// =============================================================================
// review_feed_screen.dart
// 復習タブで選んだ語の例文を、学習タブと同じ全画面の縦スワイプで見る画面。
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/thai_sentence.dart';
import '../../data/models/vocab_word.dart';
import '../../l10n/app_localizations.dart';
import '../../services/learning_progress_store.dart';
import '../providers/learning_stage_provider.dart';
import '../widgets/confirmation_quiz_sheet.dart';
import '../widgets/sentence_feed.dart';

class ReviewFeedScreen extends ConsumerWidget {
  /// 語の画面だった頃からの計測を途切れさせないため、名前は変えない。
  static const routeName = 'vocab_word';

  const ReviewFeedScreen({super.key, required this.entry});

  final VocabEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    // 出題の状態は学習タブのまとめクイズと共用なので、途中なら触らない。
    final quizBusy =
        ref.watch(learningStageProvider) == LearningStage.summaryQuiz;
    Future<bool> startQuiz(ThaiSentence sentence, bool isLast) =>
        showConfirmationQuizSheet(
          context,
          sentence: sentence,
          nextLabel: isLast ? l10n.commonClose : l10n.learnNextSentence,
        );
    return Scaffold(
      body: SentenceFeed(
        sentences: entry.sentences,
        index: 0,
        source: 'review',
        onStartQuiz: quizBusy ? null : startQuiz,
        onBack: () => Navigator.of(context).pop(),
      ),
    );
  }
}
