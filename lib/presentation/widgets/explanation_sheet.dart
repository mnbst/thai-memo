// =============================================================================
// explanation_sheet.dart
// 例文の解説。下から出るシートで、上へ引くと全体に広がる。
//
// 使い方（文体・トーン・場面・文化）、単語ごとの意味、語順ガイドへの入口を出す。
// 単語を押すと、声調と文字の解説（ToneExplanationDialog）が開く。
// =============================================================================

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/generation_labels.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/thai_sentence.dart';
import '../../data/models/word_breakdown.dart';
import '../../l10n/app_localizations.dart';
import '../../services/sentence_listen_controller.dart';
import '../../services/sentence_view_marker.dart';
import '../providers/analytics_provider.dart';
import '../providers/sentence_marks_provider.dart';
import '../providers/tts_provider.dart';
import '../screens/word_order_guide_screen.dart';
import '../tone_explanation_dialog.dart';
import 'first_set_steps.dart';

/// 解説の画面名（計測用。全画面だったころの詳細と同じ名前で数える）。
const explanationRouteName = 'detail';

/// [sentence] の解説を開く。閉じるまで待つ。
///
/// 例文画面の上に出すときは「保存」が後ろにあるので [showFavorite] を切る。
/// クイズの結果など、ほかの場所から開くときは例文の横に置く。
Future<void> showExplanationSheet(
  BuildContext context,
  ThaiSentence sentence, {
  required String source,
  bool showFavorite = true,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    routeSettings: const RouteSettings(name: explanationRouteName),
    builder: (_) => ExplanationSheet(
      sentence: sentence,
      source: source,
      showFavorite: showFavorite,
    ),
  );
}

class ExplanationSheet extends ConsumerStatefulWidget {
  const ExplanationSheet({
    super.key,
    required this.sentence,
    required this.source,
    this.showFavorite = true,
  });

  final ThaiSentence sentence;
  final String source;
  final bool showFavorite;

  @override
  ConsumerState<ExplanationSheet> createState() => _ExplanationSheetState();
}

class _ExplanationSheetState extends ConsumerState<ExplanationSheet> {
  /// 本文の文字の大きさ。アプリのほかの画面の本文と同じ。
  static const _bodySize = 16.5;

  late final SentenceListenController _listen;
  bool _copied = false;
  Timer? _copiedTimer;

  ThaiSentence get _sentence => widget.sentence;

  @override
  void initState() {
    super.initState();
    final analytics = ref.read(analyticsServiceProvider);
    _listen = SentenceListenController(
      tts: ref.read(ttsServiceProvider),
      onPlay: (sentence) => unawaited(analytics.logPlayTts(
        contentType: 'sentence',
        text: sentence.thaiText,
        sentenceId: sentence.id,
        source: 'detail_sentence',
      )),
    );
    unawaited(
      analytics.logViewDetail(sentenceId: _sentence.id, source: widget.source),
    );
    // 履歴から開いた例文もここで既読になる（学習タブ以外の読み口）。
    SentenceViewMarker.instance.markViewed(_sentence.id);
    // 最初の例文の手順①（解説を開いた）。provider を書き換えるので、
    // 画面を組み立て終えてから。
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) markFirstStep(ref, _sentence.id, FirstSetStep.openDetail);
    });
  }

  @override
  void dispose() {
    _copiedTimer?.cancel();
    _listen.dispose();
    super.dispose();
  }

  TextStyle get _muted => TextStyle(
        fontSize: _bodySize,
        height: 1.5,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      );

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final words = _sentence.wordBreakdowns;
    final usage = _usageCard(l10n);
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: .72,
      minChildSize: .4,
      maxChildSize: 1,
      builder: (context, controller) => ListView(
        controller: controller,
        padding: EdgeInsets.fromLTRB(
          16,
          0,
          16,
          MediaQuery.paddingOf(context).bottom + 20,
        ),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  _sentence.thaiText,
                  style: const TextStyle(
                    fontSize: 26,
                    height: 1.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              _listenButton(l10n),
              if (widget.showFavorite && _sentence.id != null)
                _favoriteButton(l10n),
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(_sentence.japaneseTranslation, style: _muted),
                ),
              ),
              _shareButton(l10n),
            ],
          ),
          const SizedBox(height: 16),
          if (usage != null) ...[
            _heading(l10n.detailUsageSection),
            usage,
            const SizedBox(height: 20),
          ],
          if (words.isNotEmpty) ...[
            _heading(l10n.detailWordsSection),
            Card(
              margin: EdgeInsets.zero,
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (final (i, word) in words.indexed) ...[
                    if (i > 0) const Divider(height: 1, indent: 16),
                    _wordRow(l10n, word),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
          Card(
            margin: EdgeInsets.zero,
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              leading: const Icon(Icons.swap_horiz, color: AppColors.gold),
              title: Text(
                l10n.settingsWordOrderGuide,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  settings:
                      const RouteSettings(name: WordOrderGuideScreen.routeName),
                  builder: (_) => const WordOrderGuideScreen(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _listenButton(L10n l10n) => ListenableBuilder(
        listenable: _listen,
        builder: (_, __) => IconButton(
          tooltip: l10n.sentenceListenModel,
          onPressed: () => unawaited(_listen.toggle(_sentence)),
          icon: _listen.isLoading(_sentence)
              ? SizedBox.square(
                  dimension: 24,
                  child: Padding(
                    padding: const EdgeInsets.all(2),
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      semanticsLabel: l10n.feedAudioLoading,
                    ),
                  ),
                )
              : Icon(
                  _listen.isPlaying(_sentence)
                      ? Icons.stop_rounded
                      : Icons.volume_up_rounded,
                ),
        ),
      );

  Widget _favoriteButton(L10n l10n) {
    final favorite = watchIsFavorite(ref, _sentence);
    return IconButton(
      tooltip: favorite ? l10n.detailFavoriteRemove : l10n.detailFavoriteAdd,
      onPressed: () => unawaited(toggleSentenceFavorite(ref, _sentence)),
      icon: Icon(
        favorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
        color: favorite ? AppColors.vermilion : null,
      ),
    );
  }

  /// 例文・読み・訳をコピーする。知らせ（SnackBar）はシートの後ろに隠れて
  /// しまうので、ボタン自身をチェックに変えて伝える。
  Widget _shareButton(L10n l10n) => IconButton(
        tooltip: _copied ? l10n.detailCopied : l10n.detailShare,
        onPressed: () {
          unawaited(Clipboard.setData(ClipboardData(
            text: '${_sentence.thaiText}\n${_sentence.pronunciation}\n\n'
                '${_sentence.japaneseTranslation}\n',
          )));
          setState(() => _copied = true);
          _copiedTimer?.cancel();
          _copiedTimer = Timer(const Duration(seconds: 2), () {
            if (mounted) setState(() => _copied = false);
          });
        },
        icon: Icon(
          _copied ? Icons.check_rounded : Icons.share,
          size: 20,
          color: _copied
              ? AppColors.jade
              : Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      );

  Widget _heading(String label) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          label,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
      );

  /// 使い方。中身が何も無い例文では null。
  Widget? _usageCard(L10n l10n) {
    final info = _sentence.context;
    if (info == null) return null;
    String? filled(String? value) =>
        value == null || value.trim().isEmpty ? null : value.trim();
    final style = filled(info.style);
    final tone = filled(info.emotion);
    final scene = filled(info.usageScenarios);
    final culture = filled(info.culturalNotes);
    final rows = [
      if (style != null || tone != null)
        Wrap(spacing: 8, runSpacing: 8, children: [
          if (style != null) _tag(styleLabel(l10n, style)),
          if (tone != null) _tag(tone),
        ]),
      if (scene != null)
        Text(scene, style: const TextStyle(fontSize: _bodySize, height: 1.5)),
      if (culture != null)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 2),
              child: Icon(
                Icons.lightbulb_outline_rounded,
                size: 18,
                color: AppColors.goldInk,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(child: Text(culture, style: _muted)),
          ],
        ),
    ];
    if (rows.isEmpty) return null;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, row) in rows.indexed) ...[
              if (i > 0) const SizedBox(height: 12),
              row,
            ],
          ],
        ),
      ),
    );
  }

  Widget _tag(String label) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(label, style: _muted),
      );

  /// 単語1つ。押すと声調・文字の解説が開く。
  Widget _wordRow(L10n l10n, WordBreakdown word) {
    final isTarget = _sentence.targetWords?.contains(word.wordText) ?? false;
    final notes = word.notes?.trim() ?? '';
    return InkWell(
      onTap: () => unawaited(ToneExplanationDialog.show(
        context,
        word.wordText,
        wordBreakdown: word,
      )),
      child: Container(
        // 学習単語の行は、左の金の線と語の金で示す。
        decoration: isTarget
            ? const BoxDecoration(
                border: Border(
                  left: BorderSide(color: AppColors.goldInk, width: 3),
                ),
              )
            : null,
        padding: EdgeInsets.fromLTRB(isTarget ? 13 : 16, 10, 4, 10),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Semantics(
                        // 色と線でしか出していないので、読み上げにも乗せる。
                        label: isTarget
                            ? '${word.wordText}、${l10n.todaysWords(1)}'
                            : null,
                        child: Text(
                          word.wordText,
                          style: TextStyle(
                            fontSize: 20,
                            height: 1.5,
                            fontWeight: FontWeight.w600,
                            color: isTarget ? AppColors.goldInk : null,
                          ),
                        ),
                      ),
                      Text(word.pronunciation, style: _muted),
                      if (word.grammaticalRole != null)
                        _RoleTag(word.grammaticalRole!),
                    ],
                  ),
                  Text(
                    word.meaning,
                    style: const TextStyle(fontSize: _bodySize),
                  ),
                  if (notes.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(notes, style: _muted),
                  ],
                ],
              ),
            ),
            IconButton(
              tooltip: l10n.quizPlayWord,
              onPressed: () {
                _listen.stop();
                unawaited(ref.read(analyticsServiceProvider).logPlayTts(
                      contentType: 'word',
                      text: word.wordText,
                      sentenceId: _sentence.id,
                      source: 'detail_word',
                    ));
                unawaited(ref
                    .read(ttsServiceProvider)
                    .speak(word.wordText, slow: true));
              },
              icon: const Icon(Icons.volume_up_rounded, size: 20),
            ),
            const Icon(Icons.chevron_right, size: 20),
            const SizedBox(width: 8),
          ],
        ),
      ),
    );
  }
}

/// 品詞。英語では読みと同じラテン文字が並んで見分けにくいので、色の付いた札にする。
class _RoleTag extends StatelessWidget {
  const _RoleTag(this.role);

  final String role;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: cs.primaryContainer,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        role,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: cs.onPrimaryContainer,
        ),
      ),
    );
  }
}
