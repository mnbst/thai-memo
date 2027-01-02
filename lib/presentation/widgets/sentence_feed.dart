// =============================================================================
// sentence_feed.dart
// 例文を1画面に1本ずつ出し、縦スワイプで送る画面。学習タブの今日のセットと、
// 復習タブから開いた例文で使う。
//
// 右側の親指が届く位置に操作を並べる（解説・保存・発音・確認クイズ・聞く）。
// 確認クイズは任意で、解かずに次へ送ってもよい。
// =============================================================================

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../data/models/thai_sentence.dart';
import '../../data/models/word_breakdown.dart';
import '../../l10n/app_localizations.dart';
import '../../services/sentence_listen_controller.dart';
import '../../services/tts_service.dart';
import '../providers/analytics_provider.dart';
import '../providers/sentence_marks_provider.dart';
import '../providers/tts_provider.dart';
import 'explanation_sheet.dart';
import 'first_set_cycle_bar.dart';
import 'first_set_steps.dart';
import 'floating_actions_layout.dart';
import 'mascot.dart';
import 'next_arrow_button.dart';
import 'pronunciation_sheet.dart';
import 'thai_highlight.dart';
import 'topic_picker.dart';
import 'topic_style.dart';

/// 例文の次のページ。まとめクイズ、または次のセットへ送る。
class FeedEndPage {
  const FeedEndPage({
    required this.title,
    required this.buttonLabel,
    required this.swipeHint,
    required this.onPressed,
    this.isGoal = true,
  });

  final String title;

  /// 右矢印のボタンの読み上げ。
  final String buttonLabel;

  /// 最後の例文の下に出す「上にスワイプで…」。
  final String swipeHint;
  final VoidCallback onPressed;

  /// セットの到達点（まとめクイズ）か。上のバーに旗を足す。
  final bool isGoal;
}

class SentenceFeed extends ConsumerStatefulWidget {
  const SentenceFeed({
    super.key,
    required this.sentences,
    required this.index,
    required this.source,
    this.endPage,
    this.showProgress = false,
    this.isFirstSet = false,
    this.notices = const [],
    this.onPageShown,
    this.onStartQuiz,
    this.onBack,
    this.backInRail = false,
  });

  final List<ThaiSentence> sentences;

  /// 開く位置。学習タブでは読み進めた位置で、先へ動いたらその1本へ送る。
  final int index;

  /// 計測に載せる出どころ（`today`・`review`）。
  final String source;

  final FeedEndPage? endPage;

  /// 上に本数ぶんのバーを出すか。
  final bool showProgress;

  /// 最初の1セット（例文1つ）か。バーの代わりに流れを出す。
  final bool isFirstSet;

  /// 最初に開いた1本の、例文の上に出す知らせ。
  final List<Widget> notices;

  /// 例文が出たとき。
  final ValueChanged<int>? onPageShown;

  /// 確認クイズを開く。「次へ」で閉じたら true。null ならボタンを出さない。
  final Future<bool> Function(ThaiSentence sentence, bool isLast)? onStartQuiz;

  /// 左上の戻る。null なら出さない。
  final VoidCallback? onBack;

  /// 戻るを左上でなく、右の操作の列のいちばん下に出すか。
  final bool backInRail;

  @override
  ConsumerState<SentenceFeed> createState() => _SentenceFeedState();
}

class _SentenceFeedState extends ConsumerState<SentenceFeed> {
  late final PageController _controller =
      PageController(initialPage: widget.index);
  late final SentenceListenController _listen;
  late final int _noticePage = widget.index;
  late int _page = widget.index;
  bool _firstStepsLogged = false;

  List<ThaiSentence> get _sentences => widget.sentences;

  @override
  void initState() {
    super.initState();
    final analytics = ref.read(analyticsServiceProvider);
    _listen = SentenceListenController(
      tts: ref.read(ttsServiceProvider),
      speed: () => ref.read(ttsSpeedProvider),
      onPlay: (sentence) => unawaited(analytics.logPlayTts(
        contentType: 'sentence',
        text: sentence.thaiText,
        sentenceId: sentence.id,
        source: '${widget.source}_sentence',
      )),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onPageShown?.call(_page);
    });
  }

  @override
  void didUpdateWidget(SentenceFeed oldWidget) {
    super.didUpdateWidget(oldWidget);
    // 別端末の進み具合を取り込んだときなど、外から先へ動いたら合わせる。
    // 手前へは戻さない（続けてスワイプした分の記録が遅れて届くことがある）。
    if (oldWidget.index != widget.index && widget.index > _page) {
      final target = widget.index;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _controller.hasClients && target > _page) {
          _controller.jumpToPage(target);
        }
      });
    }
  }

  @override
  void dispose() {
    _listen.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onPageChanged(int page) {
    _listen.stop();
    setState(() => _page = page);
    if (page < _sentences.length) widget.onPageShown?.call(page);
  }

  Future<void> _goTo(int page) => _controller.animateToPage(
        page,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOut,
      );

  void _explain(ThaiSentence sentence) {
    _listen.stop();
    unawaited(showExplanationSheet(
      context,
      sentence,
      source: widget.source,
      showActions: false,
    ));
  }

  void _practise(ThaiSentence sentence) {
    _listen.stop();
    unawaited(showPronunciationSheet(context, sentence));
  }

  Future<void> _quiz(ThaiSentence sentence, int index) async {
    _listen.stop();
    final next = await widget.onStartQuiz!(
      sentence,
      index == _sentences.length - 1,
    );
    if (!mounted || !next) return;
    if (index + 1 < _pageCount) await _goTo(index + 1);
  }

  int get _pageCount => _sentences.length + (widget.endPage == null ? 0 : 1);

  Set<String> get _cleared =>
      ref.watch(clearedSentenceIdsProvider).valueOrNull ?? const {};

  @override
  Widget build(BuildContext context) {
    final cleared = _cleared;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Material(
        color: Colors.black,
        child: Stack(
          children: [
            PageView.builder(
              controller: _controller,
              scrollDirection: Axis.vertical,
              onPageChanged: _onPageChanged,
              itemCount: _pageCount,
              itemBuilder: (_, i) => i < _sentences.length
                  ? _sentencePage(_sentences[i], i, cleared)
                  : _endPage(widget.endPage!),
            ),
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: widget.onBack != null && !widget.backInRail
                    ? Align(
                        alignment: AlignmentDirectional.topStart,
                        child: BackButton(
                          color: Colors.white,
                          onPressed: widget.onBack,
                        ),
                      )
                    : widget.isFirstSet
                        ? FirstSetCycleBar(step: _firstSetStep(cleared))
                        : widget.showProgress
                            ? _progress(cleared)
                            : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---- 上のバー ----

  /// 解いた文は緑、いま見ている文は白。まとめクイズは例文と種類が違うので、
  /// 金色のバーと旗で分ける。
  Widget _progress(Set<String> cleared) {
    final goal = _sentences.length;
    final hasGoal = widget.endPage?.isGoal ?? false;
    final goalAlpha = _page == goal ? 1.0 : .7;
    final l10n = L10n.of(context);
    return Semantics(
      container: true,
      label: _page < goal
          ? l10n.learnDailySetProgress(_page + 1, goal)
          : widget.endPage?.title,
      child: ExcludeSemantics(
        child: Row(
          children: [
            for (final (i, sentence) in _sentences.indexed)
              Expanded(
                child: _segment(
                  i,
                  cleared.contains(sentence.id)
                      ? AppColors.cleared
                      : i == _page
                          ? Colors.white
                          : Colors.white38,
                ),
              ),
            if (hasGoal) ...[
              const SizedBox(width: 4),
              Expanded(
                child: _segment(
                  goal,
                  AppColors.goldBright.withValues(alpha: goalAlpha),
                ),
              ),
              const SizedBox(width: 2),
              Icon(
                Icons.flag_rounded,
                size: 18,
                color: AppColors.goldBright.withValues(alpha: goalAlpha),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// バー1本。読み進めた所までは押して移れる。まだ読んでいない例文や、
  /// 最後の例文より手前でのまとめクイズへは飛ばさない。
  Widget _segment(int page, Color color) {
    final reached = page <= widget.index ||
        (page == _sentences.length && widget.index == _sentences.length - 1);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: reached ? () => unawaited(_goTo(page)) : null,
      child: SizedBox(
        height: 32,
        child: Center(
          child: Container(
            height: page == _page ? 7 : 4,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
      ),
    );
  }

  // ---- 最初の例文の案内 ----

  /// 次にすること。最初の例文でなければ null。
  _GuideStep? _guideStep(ThaiSentence sentence, Set<String> cleared) {
    // 案内は学習タブでだけ出す（重ねて開いた画面では、次へ送れない）。
    if (widget.onBack != null ||
        widget.onStartQuiz == null ||
        !isFirstSentence(ref, sentence.id)) {
      return null;
    }
    final done = ref.watch(firstStepsDoneProvider);
    if (cleared.contains(sentence.id) || done.contains(FirstSetStep.quiz)) {
      return _GuideStep.swipe;
    }
    return done.contains(FirstSetStep.openDetail)
        ? _GuideStep.quiz
        : _GuideStep.explain;
  }

  int _firstSetStep(Set<String> cleared) {
    if (_page >= _sentences.length) return 2;
    return switch (_guideStep(_sentences.first, cleared)) {
      _GuideStep.swipe => 2,
      _GuideStep.quiz => 1,
      _ => 0,
    };
  }

  void _logFirstStepsShown() {
    if (_firstStepsLogged) return;
    _firstStepsLogged = true;
    unawaited(ref
        .read(analyticsServiceProvider)
        .logCoachMark(id: 'first_steps', action: 'shown'));
  }

  Widget _guide(_GuideStep step, String swipeHint) {
    _logFirstStepsShown();
    final l10n = L10n.of(context);
    final (icon, text) = switch (step) {
      _GuideStep.explain => (Icons.menu_book_rounded, l10n.feedStepExplain),
      _GuideStep.quiz => (Icons.quiz_rounded, l10n.feedStepCheck),
      _GuideStep.swipe => (Icons.keyboard_arrow_up_rounded, swipeHint),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20, color: AppColors.goldInk),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 16.5,
                fontWeight: FontWeight.w700,
                color: AppColors.indigo,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---- ページ ----

  Widget _endPage(FeedEndPage end) => ColoredBox(
        color: AppColors.indigo,
        child: SafeArea(
          child: Center(
            child: _FitHeight(
              padding: const EdgeInsets.fromLTRB(28, 56, 28, 16),
              child: Column(
                children: [
                  const Mascot(mood: MascotMood.cheer, size: 160),
                  const SizedBox(height: 20),
                  Text(
                    end.title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 32),
                  NextArrowButton(
                    key: const ValueKey('feed_end_button'),
                    label: end.buttonLabel,
                    onPressed: end.onPressed,
                    size: 72,
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.indigo,
                  ),
                ],
              ),
            ),
          ),
        ),
      );

  Widget _sentencePage(
    ThaiSentence sentence,
    int index,
    Set<String> cleared,
  ) {
    final l10n = L10n.of(context);
    final topic = sentence.context?.topic;
    final guide = _guideStep(sentence, cleared);
    final isLast = index == _sentences.length - 1;
    final hint = !isLast
        ? l10n.feedSwipeNext
        : widget.endPage?.swipeHint ??
            (_sentences.length > 1 ? l10n.feedLast : null);
    final targets = sentence.targetWords ?? const <String>[];
    return DecoratedBox(
      decoration: topicDecoration(topic),
      child: Stack(
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 56, 20, 12),
              child: Column(
                children: [
                  Expanded(
                    child: Padding(
                      // 右の操作の列と重ねない。
                      padding: const EdgeInsets.only(right: _quizSize + 12),
                      child: Center(
                        child: _FitHeight(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (index == _noticePage) ...widget.notices,
                              if (topic != null && topic.isNotEmpty) ...[
                                Row(
                                  children: [
                                    Icon(topicStyle(topic).icon,
                                        size: 16, color: Colors.white70),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        topicShortLabel(l10n, topic),
                                        style: const TextStyle(
                                          fontSize: 16.5,
                                          color: Colors.white70,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                              ],
                              Text.rich(
                                buildHighlightedThaiText(
                                  sentence.thaiText,
                                  targets,
                                  const TextStyle(
                                    fontSize: 36,
                                    height: 1.55,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.white,
                                  ),
                                  const Color(0xFFF3CF86),
                                  words: sentence.wordBreakdowns,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                sentence.pronunciation,
                                style: const TextStyle(
                                  fontSize: 18.5,
                                  color: Colors.white70,
                                ),
                              ),
                              const SizedBox(height: 20),
                              Text(
                                sentence.japaneseTranslation,
                                style: const TextStyle(
                                  fontSize: 20,
                                  height: 1.5,
                                  color: Colors.white,
                                ),
                              ),
                              if (targets.isNotEmpty) ...[
                                const SizedBox(height: 24),
                                _WordCard(sentence: sentence, words: targets),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (guide != null)
                    _guide(guide, hint ?? l10n.feedSwipeNext)
                  else if (hint != null)
                    Text(
                      hint,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 14.5,
                        color: Colors.white70,
                      ),
                    ),
                ],
              ),
            ),
          ),
          ..._actions(sentence, index, cleared, guide),
        ],
      ),
    );
  }

  // ---- 右側の操作 ----

  /// 確認クイズのボタンの直径。
  static const _quizSize = 80.0;

  /// 確認クイズを親指の位置に固定し、ほかをその上下に置く。
  List<Widget> _actions(
    ThaiSentence sentence,
    int index,
    Set<String> cleared,
    _GuideStep? guide,
  ) {
    final l10n = L10n.of(context);
    final quizTop =
        MediaQuery.sizeOf(context).height * ThumbSpot.centerY - _quizSize / 2;
    final favorite = watchIsFavorite(ref, sentence);
    const right = ThumbSpot.centerRight - _quizSize / 2;
    // 位置を画面の高さで決めているので、文字の拡大は収まる範囲に抑える。
    Widget clamped(Widget child) =>
        MediaQuery.withClampedTextScaling(maxScaleFactor: 1.2, child: child);
    return [
      // 枠の下端にそろえ、確認クイズのすぐ上から積み上げる。
      Positioned(
        right: right,
        width: _quizSize,
        top: 0,
        height: quizTop - 8,
        child: clamped(Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            _RailButton(
              icon: Icons.menu_book_rounded,
              label: l10n.feedExplain,
              highlighted: guide == _GuideStep.explain,
              onTap: () => _explain(sentence),
            ),
            if (sentence.id != null)
              _RailButton(
                icon: favorite
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                label: l10n.feedSave,
                color: favorite ? AppColors.heart : Colors.white,
                selected: favorite,
                onTap: () => unawaited(toggleSentenceFavorite(ref, sentence)),
              ),
            if (canPractisePronunciation(sentence))
              _RailButton(
                icon: Icons.mic_rounded,
                label: l10n.feedSpeak,
                onTap: () => _practise(sentence),
              ),
          ],
        )),
      ),
      if (widget.onStartQuiz != null)
        Positioned(
          right: right,
          top: quizTop,
          child: clamped(_quizButton(
            sentence,
            index,
            cleared: cleared.contains(sentence.id),
            highlighted: guide == _GuideStep.quiz,
          )),
        ),
      Positioned(
        right: right,
        width: _quizSize,
        top: quizTop + (widget.onStartQuiz != null ? _quizSize + 8 : 0),
        child: clamped(Column(
          children: [
            ListenableBuilder(
              listenable: _listen,
              builder: (_, __) => _RailButton(
                icon: _listen.isPlaying(sentence)
                    ? Icons.stop_rounded
                    : Icons.volume_up_rounded,
                label: l10n.feedListen,
                loading: _listen.isLoading(sentence),
                onTap: () => unawaited(_listen.toggle(sentence)),
              ),
            ),
            _SpeedButton(
              speed: ref.watch(ttsSpeedProvider),
              onTap: () {
                unawaited(ref.read(ttsSpeedProvider.notifier).cycle());
                unawaited(_listen.restartIfActive(sentence));
              },
            ),
            if (widget.onBack case final back? when widget.backInRail)
              _RailButton(
                icon: Icons.undo_rounded,
                label: l10n.feedBack,
                onTap: back,
              ),
          ],
        )),
      ),
    ];
  }

  Widget _quizButton(
    ThaiSentence sentence,
    int index, {
    required bool cleared,
    required bool highlighted,
  }) {
    final l10n = L10n.of(context);
    final foreground = cleared ? Colors.white : AppColors.indigo;
    return Semantics(
      button: true,
      label: cleared ? l10n.feedCheckAgainLabel : l10n.feedCheckLabel,
      excludeSemantics: true,
      onTap: () => unawaited(_quiz(sentence, index)),
      child: Material(
        key: const ValueKey('feed_quiz_button'),
        color: cleared ? AppColors.cleared : Colors.white,
        shape: CircleBorder(
          side: highlighted
              ? const BorderSide(color: AppColors.goldBright, width: 5)
              : BorderSide.none,
        ),
        elevation: 4,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () => unawaited(_quiz(sentence, index)),
          child: SizedBox.square(
            dimension: _quizSize,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  cleared ? Icons.check_rounded : Icons.quiz_rounded,
                  size: 32,
                  color: foreground,
                ),
                Text(
                  cleared ? l10n.feedCheckAgain : l10n.feedCheck,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: foreground,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 最初の例文で案内する、次の一手。
enum _GuideStep { explain, quiz, swipe }

class _RailButton extends StatelessWidget {
  const _RailButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color = Colors.white,
    this.loading = false,
    this.highlighted = false,
    this.selected,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;
  final bool loading;

  /// 最初の例文で、次に押すボタン。金の枠を付ける。
  final bool highlighted;

  /// 付け外しのある操作で、付いているか（読み上げ用）。
  final bool? selected;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        toggled: selected,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            width: 72,
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: highlighted ? AppColors.goldBright : Colors.transparent,
                width: 3,
              ),
            ),
            child: Column(
              children: [
                SizedBox.square(
                  dimension: 32,
                  child: loading
                      ? Padding(
                          padding: const EdgeInsets.all(4),
                          child: CircularProgressIndicator(
                            strokeWidth: 3,
                            color: Colors.white,
                            semanticsLabel: L10n.of(context).feedAudioLoading,
                          ),
                        )
                      : Icon(icon, size: 32, color: color),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: const TextStyle(fontSize: 13, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

/// 「聞く」の速さ。押すたびに次の段へ変わる。
class _SpeedButton extends StatelessWidget {
  const _SpeedButton({required this.speed, required this.onTap});

  final TtsSpeed speed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: L10n.of(context).audioSpeed,
        value: speed.label,
        onTap: onTap,
        excludeSemantics: true,
        child: InkWell(
          key: const ValueKey('feed_speed_button'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          // 見た目は小さくし、押せる範囲は 44 以上を取る。
          child: SizedBox(
            width: 72,
            height: 46,
            child: Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  speed.label,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}

/// 学習単語。文中の色だけでは覚える語だと伝わらないので、面を分けて
/// 語・読み・意味をまとめて出す。文中の同じ語と金色で結び付ける。
class _WordCard extends StatelessWidget {
  const _WordCard({required this.sentence, required this.words});

  final ThaiSentence sentence;
  final List<String> words;

  /// 分解から語を引く。「ๆ」の有無の揺れは同じ語として扱う。
  WordBreakdown? _breakdown(String word) {
    final plain = word.replaceAll('ๆ', '').trim();
    return sentence.wordBreakdowns
            .where((w) => w.wordText == word)
            .firstOrNull ??
        sentence.wordBreakdowns
            .where((w) => w.wordText.replaceAll('ๆ', '').trim() == plain)
            .firstOrNull;
  }

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
        decoration: BoxDecoration(
          color: AppColors.paper,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              L10n.of(context).todaysWords(words.length),
              style: const TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: Color(0xFF6E7286),
              ),
            ),
            for (final word in words) ..._word(word, _breakdown(word)),
          ],
        ),
      );

  List<Widget> _word(String word, WordBreakdown? breakdown) => [
        Wrap(
          spacing: 10,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              word,
              style: const TextStyle(
                fontSize: 44,
                height: 1.5,
                fontWeight: FontWeight.w600,
                color: AppColors.goldInk,
              ),
            ),
            if (breakdown != null)
              Text(
                breakdown.pronunciation,
                style: const TextStyle(
                  fontSize: 20,
                  color: AppColors.goldInk,
                ),
              ),
          ],
        ),
        if (breakdown != null)
          Text(
            breakdown.meaning,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: AppColors.indigo,
            ),
          ),
      ];
}

/// 高さに収まらないときだけ中身を縮める。
///
/// 中でスクロールさせると、縦スワイプを先に取られて次の例文へ進めなくなる。
class _FitHeight extends StatelessWidget {
  const _FitHeight({required this.child, this.padding = EdgeInsets.zero});

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Padding(
        padding: padding,
        child: LayoutBuilder(
          builder: (_, constraints) => FittedBox(
            fit: BoxFit.scaleDown,
            child: SizedBox(width: constraints.maxWidth, child: child),
          ),
        ),
      );
}
