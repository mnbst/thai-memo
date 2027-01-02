// =============================================================================
// vocab_history_screen.dart
// 復習タブ。出会った語をサムネイルで並べ、覚え具合（P）を円グラフで示す。
// まとめクイズに出やすい語を先に置く。
// 語をタップするとその語の例文（ReviewFeedScreen）、右上のアイコンから
// 全例文の一覧（HistoryScreen）へ。
// =============================================================================

import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/vocab_word.dart';
import '../../l10n/app_localizations.dart';
import '../providers/analytics_provider.dart';
import '../providers/remaining_quota_provider.dart';
import '../providers/streak_provider.dart';
import '../providers/vocab_progress_provider.dart';
import '../providers/vocab_stats_provider.dart';
import '../widgets/topic_style.dart';
import '../widgets/vocab_gauge.dart';
import '../widgets/vocab_guide_card.dart';
import 'history_screen.dart';
import 'review_feed_screen.dart';

/// まとめクイズのスコア枠（low〜high）。サーバーの uvm.QuizScoreBand と同じ計算。
/// サーバーから枠を取れなかったとき（通信失敗・旧サーバー）だけ使う。
///
/// 復習枠・苦手枠は範囲外からも出るので、画面では目安として見せる。
@visibleForTesting
(int, int) quizScoreBand({
  required int score,
  required int tested,
  required bool premium,
}) {
  const freeLimit = 100;
  const testCeiling = 3000;
  final floor = premium ? tested : min(tested, freeLimit);
  final current = max(score, floor);
  final low = max(floor, current - 50);

  // free の key_word 帯は測定値で平行移動しない。
  final shift = premium ? floor : 0;
  final e = max(score - shift, 0);
  var keyWordHigh = e + max(8.0, 20 - e / 5).toInt() + shift;
  if (shift >= testCeiling) {
    keyWordHigh = max(keyWordHigh, score + (0.015 * score).toInt());
  }
  if (!premium) keyWordHigh = min(keyWordHigh, freeLimit);
  if (shift >= testCeiling) return (low, keyWordHigh);
  return (low, min(current + 8, keyWordHigh));
}

/// 一覧を「クイズに出やすい単語」と「そのほか」に分ける。
///
/// 出やすい語は覚え具合の低い順（クイズもその順に選ぶ）。覚えた語は、ほかの語が
/// 足りないときにしか出ないので「そのほか」に入れる。そのほかは元の並びのまま。
@visibleForTesting
(List<VocabEntry> likely, List<VocabEntry> others) splitByQuizBand(
  List<VocabEntry> entries,
  (int, int)? band,
) {
  final likely = <VocabEntry>[], others = <VocabEntry>[];
  for (final e in entries) {
    final rank = e.progress.rank;
    final isLikely = band != null &&
        rank > 0 &&
        rank >= band.$1 &&
        rank <= band.$2 &&
        e.progress.mastery != VocabMastery.learned;
    (isLikely ? likely : others).add(e);
  }
  likely.sort((a, b) => a.progress.p.compareTo(b.progress.p));
  return (likely, others);
}

class VocabHistoryScreen extends ConsumerStatefulWidget {
  static const routeName = 'vocab_history';

  const VocabHistoryScreen({super.key});

  @override
  ConsumerState<VocabHistoryScreen> createState() => _VocabHistoryScreenState();
}

class _VocabHistoryScreenState extends ConsumerState<VocabHistoryScreen> {
  final TextEditingController _searchController = TextEditingController();

  /// 絞り込み。null なら「すべて」。
  VocabMastery? _filter;
  bool _searching = false;
  String _query = '';
  bool _showGuide = false;

  @override
  void initState() {
    super.initState();
    unawaited(_loadGuide());
  }

  Future<void> _loadGuide() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _showGuide =
          !(prefs.getBool(AppConfig.prefKeyVocabGuideDismissed) ?? false);
    });
  }

  Future<void> _closeGuide() async {
    setState(() => _showGuide = false);
    unawaited(ref
        .read(analyticsServiceProvider)
        .logCoachMark(id: 'vocab_guide', action: 'dismiss'));
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConfig.prefKeyVocabGuideDismissed, true);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _closeSearch() {
    _searchController.clear();
    setState(() {
      _searching = false;
      _query = '';
    });
  }

  void _logReview(String action, {String? value}) {
    unawaited(
      ref
          .read(analyticsServiceProvider)
          .logReviewTab(action: action, value: value),
    );
  }

  void _openAllSentences() {
    _logReview('all_sentences');
    Navigator.push(
      context,
      MaterialPageRoute(
        settings: const RouteSettings(name: HistoryScreen.routeName),
        builder: (_) => const HistoryScreen(),
      ),
    );
  }

  void _openWord(VocabEntry entry) {
    _logReview('word_open', value: entry.progress.mastery.name);
    Navigator.push(
      context,
      MaterialPageRoute(
        settings: const RouteSettings(name: ReviewFeedScreen.routeName),
        builder: (_) => ReviewFeedScreen(entry: entry),
      ),
    );
  }

  List<VocabEntry> _visible(List<VocabEntry> all) => all.where((e) {
        if (_filter != null && e.progress.mastery != _filter) return false;
        if (_query.isEmpty) return true;
        return e.progress.word.contains(_query) ||
            e.pronunciation.toLowerCase().contains(_query) ||
            e.meaning.toLowerCase().contains(_query);
      }).toList();

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final entriesAsync = ref.watch(vocabEntriesProvider);
    final all = entriesAsync.valueOrNull ?? const <VocabEntry>[];
    final stats = ref.watch(vocabStatsProvider).valueOrNull;
    final score = stats?.estimatedVocab ?? 0;
    final premium = ref.watch(effectivePremiumProvider);
    final band = ref.watch(quizBandProvider).valueOrNull ??
        (stats == null
            ? null
            : quizScoreBand(
                score: score,
                tested: stats.testedVocab,
                premium: premium,
              ));
    final visible = _visible(all);
    final (likely, others) = splitByQuizBand(visible, band);

    return Scaffold(
      appBar: AppBar(
        title: _searching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: InputDecoration(hintText: l10n.vocabSearchHint),
                onChanged: (v) =>
                    setState(() => _query = v.trim().toLowerCase()),
              )
            : Text(l10n.historyTitle),
        actions: [
          IconButton(
            icon: Icon(_searching ? Icons.close : Icons.search),
            tooltip: l10n.vocabSearchHint,
            onPressed: _searching
                ? _closeSearch
                : () {
                    _logReview('search');
                    setState(() => _searching = true);
                  },
          ),
          IconButton(
            icon: const Icon(Icons.article_outlined),
            tooltip: l10n.vocabAllSentences,
            onPressed: _openAllSentences,
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppConfig.screenPadding, 0, AppConfig.screenPadding, 14),
            child: _Summary(
              entries: all,
              score: score,
              streak: ref.watch(streakProvider).current,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: AppConfig.screenPadding - 3),
            child: Row(
              children: [
                _chip(l10n.vocabFilterAll, null),
                for (final m in VocabMastery.values) _chip(m.label(l10n), m),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(vocabProgressProvider);
                await ref.read(vocabEntriesProvider.future);
              },
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  if (_showGuide)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: AppConfig.screenPadding),
                        child: VocabGuideCard(onClose: _closeGuide),
                      ),
                    ),
                  if (visible.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: all.isEmpty && entriesAsync.isLoading
                            ? const CircularProgressIndicator()
                            : Text(all.isEmpty
                                ? l10n.vocabEmpty
                                : l10n.vocabSearchEmpty),
                      ),
                    ),
                  if (likely.isNotEmpty) ...[
                    _header(l10n.vocabQuizLikely),
                    _grid(likely),
                  ],
                  if (others.isNotEmpty) ...[
                    // 出やすい語が1つも無ければ、分けて見せる意味がない。
                    if (likely.isNotEmpty) _header(l10n.vocabQuizOthers),
                    _grid(others),
                  ],
                  // 下のタブは画面に重ねてあるので、その高さを空ける。
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: MediaQuery.paddingOf(context).bottom + 16,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 絞り込み。色の点が円グラフの凡例を兼ねる。
  Widget _chip(String label, VocabMastery? value) {
    final cs = Theme.of(context).colorScheme;
    final selected = _filter == value;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: Semantics(
          selected: selected,
          child: Material(
            color: selected ? cs.outlineVariant : cs.surface,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                _logReview('filter', value: value?.name ?? 'all');
                setState(() => _filter = value);
              },
              child: Container(
                constraints: const BoxConstraints(minHeight: 44),
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    children: [
                      if (value != null) ...[
                        Icon(Icons.circle, size: 9, color: value.chartColor),
                        const SizedBox(width: 4),
                      ],
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: cs.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(String title) => SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
              AppConfig.screenPadding, 12, AppConfig.screenPadding, 10),
          child: Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
      );

  Widget _grid(List<VocabEntry> entries) => SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        sliver: SliverGrid.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 2,
            crossAxisSpacing: 2,
            childAspectRatio: 3 / 4,
          ),
          itemCount: entries.length,
          itemBuilder: (_, i) => _Thumbnail(
            key: ValueKey(entries[i].progress.word),
            entry: entries[i],
            onTap: () => _openWord(entries[i]),
          ),
        ),
      );
}

/// 上部の集計。出会った語数・連続日数・語彙スコアと、状態ごとの割合の帯。
class _Summary extends StatelessWidget {
  const _Summary({
    required this.entries,
    required this.score,
    required this.streak,
  });

  final List<VocabEntry> entries;
  final int score;
  final int streak;

  int _count(VocabMastery m) =>
      entries.where((e) => e.progress.mastery == m).length;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final cs = Theme.of(context).colorScheme;
    final strong = TextStyle(
      color: cs.onSurface,
      fontSize: 15,
      fontWeight: FontWeight.w700,
    );
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text('${entries.length}', style: strong.copyWith(fontSize: 26)),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                l10n.vocabWordsMet,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: cs.onSurface, fontSize: 15),
              ),
            ),
            if (streak > 0) ...[
              // 学習タブは例文だけの画面なので、連続日数はここで見せる。
              Text.rich(
                TextSpan(children: [
                  const WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: Icon(
                      Icons.local_fire_department,
                      size: 20,
                      color: AppColors.vermilion,
                    ),
                  ),
                  TextSpan(text: ' ${l10n.streakChipDays(streak)}'),
                ]),
                semanticsLabel: l10n.streakTitle(streak),
                style: strong,
              ),
              const SizedBox(width: 12),
            ],
            Text(
              l10n.vocabScoreValue(score),
              style: strong.copyWith(
                color: VocabMastery.learning.inkColor(context),
              ),
            ),
          ],
        ),
        if (entries.isNotEmpty) ...[
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: SizedBox(
              height: 10,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final m in VocabMastery.values.reversed)
                    if (_count(m) > 0)
                      Expanded(
                        flex: _count(m),
                        child: ColoredBox(color: m.chartColor),
                      ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// 1語のサムネイル。読みと意味を添える。背景は、その語が出たいちばん新しい例文の
/// テーマの色。
class _Thumbnail extends StatelessWidget {
  const _Thumbnail({super.key, required this.entry, required this.onTap});

  final VocabEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final word = entry.progress;
    final topic = entry.sentences.firstOrNull?.context?.topic;
    return Semantics(
      button: true,
      label: '${word.word} ${entry.meaning} '
          '${word.mastery.label(L10n.of(context))}',
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        onTap: onTap,
        child: DecoratedBox(
          decoration: topicDecoration(topic),
          // 枠の大きさが決まっているので、文字の拡大は収まる範囲に抑える。
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.2,
            child: Stack(
              children: [
                Positioned(
                  left: 8,
                  top: 9,
                  child: Icon(
                    topicStyle(topic).icon,
                    size: 16,
                    color: Colors.white70,
                  ),
                ),
                Positioned.fill(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8, 34, 8, 8),
                    child: Column(
                      children: [
                        Expanded(
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                word.word,
                                style: const TextStyle(
                                  fontSize: 30,
                                  height: 1.5,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                        for (final text in [entry.pronunciation, entry.meaning])
                          SizedBox(
                            height: 23,
                            child: Text(
                              text,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 14,
                                height: 1.4,
                                color: Colors.white,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  right: 6,
                  top: 6,
                  child: VocabPie(word: word),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
