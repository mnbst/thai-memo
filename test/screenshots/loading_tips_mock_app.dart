// =============================================================================
// loading_tips_mock_app.dart
// 読み込み中の Tips の動きを確かめるモック（Firebase なし）。
// 本体と同じウィジェット（LoadingCard）を使う。
//
//   flutter run -t test/screenshots/loading_tips_mock_app.dart
//   （足した・直した分だけ見るなら --dart-define=CHANGED_ONLY=true）
//
// 言語・待っているもの（例文／まとめクイズ）・読み込み時間を選んで始める。
// Tips はタップで次へ。読み込みが終わると、くるくるの位置に右矢印のボタンが出て、
// 押すまで閉じない（Tips を読み切れるように）。
// =============================================================================

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:thai_memo/core/constants/loading_tips.dart';
import 'package:thai_memo/core/theme/app_theme.dart';
import 'package:thai_memo/l10n/app_localizations.dart';
import 'package:thai_memo/presentation/providers/settings_provider.dart';
import 'package:thai_memo/presentation/widgets/loading_tip_carousel.dart';

void main() => runApp(const _MockApp());

class _MockApp extends StatefulWidget {
  const _MockApp();

  @override
  State<_MockApp> createState() => _MockAppState();
}

class _MockAppState extends State<_MockApp> {
  Locale _locale = const Locale('ja');

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: _locale,
        localizationsDelegates: L10n.localizationsDelegates,
        supportedLocales: L10n.supportedLocales,
        theme: buildAppLightTheme(ThaiFont.sarabun),
        // --dart-define=CHANGED_ONLY=true で、足した・直した Tips の一覧から始める。
        home: const bool.fromEnvironment('CHANGED_ONLY')
            ? const _ChangedTips()
            : _Screen(
                locale: _locale,
                onLocale: (l) => setState(() => _locale = l),
              ),
      );
}

enum _Wait { sentence, quiz }

class _Screen extends StatefulWidget {
  const _Screen({required this.locale, required this.onLocale});

  final Locale locale;
  final ValueChanged<Locale> onLocale;

  @override
  State<_Screen> createState() => _ScreenState();
}

class _ScreenState extends State<_Screen> {
  Duration _load = const Duration(milliseconds: 300);
  _Wait _wait = _Wait.sentence;
  int _vocabScore = 0;

  /// null＝始める前、true＝読み込み中、false＝読み込み済み。
  bool? _loading;
  int _run = 0;

  /// 読み込みが終わった回。終わってもボタンが押されるまでカードを残す。
  int _loadedRun = -1;
  Timer? _timer;

  void _start() {
    setState(() {
      _loading = true;
      _run++;
    });
    final run = _run;
    _timer = Timer(_load, () {
      if (mounted) setState(() => _loadedRun = run);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final loading = _loading;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navLearn)),
      body: loading == null
          ? _settings(Theme.of(context))
          : loading
              ? LoadingCard(
                  key: ValueKey(_run),
                  vocabScore: _vocabScore,
                  message: _wait == _Wait.sentence
                      ? l10n.sentencePreparing
                      : l10n.quizGenerating,
                  continueLabel: _wait == _Wait.sentence
                      ? l10n.loadingReadSentence
                      : l10n.loadingStartSummaryQuiz,
                  onContinue: _loadedRun == _run
                      ? () => setState(() => _loading = false)
                      : null,
                )
              : Center(
                  child: FilledButton.tonal(
                    onPressed: () => setState(() => _loading = null),
                    child: const Text('（読み込み後の画面）最初に戻る'),
                  ),
                ),
    );
  }

  Widget _settings(ThemeData theme) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('言語', style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: 'ja', label: Text('日本語')),
            ButtonSegment(value: 'en', label: Text('English')),
            ButtonSegment(value: 'ko', label: Text('한국어')),
          ],
          selected: {widget.locale.languageCode},
          onSelectionChanged: (s) => widget.onLocale(Locale(s.first)),
        ),
        const SizedBox(height: 24),
        Text('待っているもの', style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        SegmentedButton<_Wait>(
          segments: const [
            ButtonSegment(value: _Wait.sentence, label: Text('例文')),
            ButtonSegment(value: _Wait.quiz, label: Text('まとめクイズ')),
          ],
          selected: {_wait},
          onSelectionChanged: (s) => setState(() => _wait = s.first),
        ),
        const SizedBox(height: 24),
        Text('語彙スコア', style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        SegmentedButton<int>(
          segments: const [
            ButtonSegment(value: 0, label: Text('0〜')),
            ButtonSegment(value: 100, label: Text('100〜')),
            ButtonSegment(value: 300, label: Text('300〜')),
          ],
          selected: {_vocabScore},
          onSelectionChanged: (s) => setState(() => _vocabScore = s.first),
        ),
        const SizedBox(height: 24),
        Text('読み込み時間', style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        SegmentedButton<Duration>(
          segments: const [
            ButtonSegment(
                value: Duration(milliseconds: 300), label: Text('一瞬')),
            ButtonSegment(value: Duration(seconds: 3), label: Text('3秒')),
            ButtonSegment(value: Duration(seconds: 12), label: Text('12秒')),
          ],
          selected: {_load},
          onSelectionChanged: (s) => setState(() => _load = s.first),
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: _start,
          child: const Text('読み込みを始める'),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const _AllTips()),
          ),
          child: Text('Tips を全件並べる（${LoadingTips.count}件）'),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const _ChangedTips()),
          ),
          child: const Text('เลย・ก็・ด้วย・ให้・แล้วกัน の追加と修正（14件）'),
        ),
      ],
    );
  }
}

/// 全件を、読み込み画面のカードと同じ幅で縦に並べる。
class _AllTips extends StatelessWidget {
  const _AllTips();

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text('全件（${LoadingTips.count}件）')),
      body: ListView.builder(
        // LoadingCard の余白（16）＋カルーセルの外枠に合わせる。
        padding: const EdgeInsets.fromLTRB(32, 16, 32, 32),
        itemCount: LoadingTips.count,
        itemBuilder: (context, i) => Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${i + 1}（段階${LoadingTips.at(l10n, i).level}）',
                  style: theme.textTheme.labelSmall),
              const SizedBox(height: 4),
              LoadingTipPreview(tip: LoadingTips.at(l10n, i)),
            ],
          ),
        ),
      ),
    );
  }
}

/// เลย・ก็・ด้วย・ให้・แล้วกัน で足した13件と、直した cluster だけを並べる（見出しで探す）。
class _ChangedTips extends StatelessWidget {
  const _ChangedTips();

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final theme = Theme.of(context);
    final picked = <(String, String)>[
      ('追加', l10n.loadTip_penAs_head),
      ('追加', l10n.loadTip_penInto_head),
      ('追加', l10n.loadTip_paiToo_head),
      ('追加', l10n.loadTip_paiGone_head),
      ('追加', l10n.loadTip_khuen_head),
      ('追加', l10n.loadTip_long_head),
      ('追加', l10n.loadTip_waiKeep_head),
      ('追加', l10n.loadTip_taeOnly_head),
      ('追加', l10n.loadTip_tang_head),
      ('追加', l10n.loadTip_eengOnly_head),
      ('追加', l10n.loadTip_eengSelf_head),
    ];
    final all = [
      for (var i = 0; i < LoadingTips.count; i++) LoadingTips.at(l10n, i),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('足した・直した Tips')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(32, 16, 32, 32),
        children: [
          for (final (label, head) in picked)
            Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: theme.textTheme.labelSmall),
                  const SizedBox(height: 4),
                  LoadingTipPreview(
                    tip: all.firstWhere((t) => t.head == head),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
