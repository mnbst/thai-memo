// =============================================================================
// review_feed_screen.dart
// 復習タブで選んだ語の例文を、学習タブと同じ全画面の縦スワイプで見る画面。
// =============================================================================

import 'package:flutter/material.dart';

import '../../data/models/thai_sentence.dart';
import '../../data/models/vocab_word.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/confirmation_quiz_sheet.dart';
import '../widgets/sentence_feed.dart';
import '../widgets/swipe_back.dart';

class ReviewFeedScreen extends StatelessWidget {
  /// 語の画面だった頃からの計測を途切れさせないため、名前は変えない。
  static const routeName = 'vocab_word';

  const ReviewFeedScreen({super.key, required this.entry});

  final VocabEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    Future<bool> startQuiz(ThaiSentence sentence, bool isLast) =>
        showConfirmationQuizSheet(
          context,
          sentence: sentence,
          nextLabel: isLast ? null : l10n.learnNextSentence,
          detached: true,
        );
    return Scaffold(
      body: SwipeBack(
        child: SentenceFeed(
          sentences: entry.sentences,
          index: 0,
          source: 'review',
          onStartQuiz: startQuiz,
          onBack: () => Navigator.of(context).pop(),
        ),
      ),
    );
  }
}
