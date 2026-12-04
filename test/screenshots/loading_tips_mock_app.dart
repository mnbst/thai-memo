// =============================================================================
// loading_tips_mock_app.dart
// 読み込み中の Tips（X 投稿の Tips を流用）をふわっと出す見せ方と、
// 読み込み後に次の行動のボタンを出して待つ動きを確かめるモック（Firebase なし）。
//
//   flutter run -t test/screenshots/loading_tips_mock_app.dart
//
// 待っているもの（例文／まとめクイズ）と読み込み時間を選んで始める。
// 読み込みが終わると「例文を読む」「まとめクイズを解く」が出て、押すまで閉じない。
// =============================================================================

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:thai_memo/core/theme/app_theme.dart';
import 'package:thai_memo/presentation/providers/settings_provider.dart';

void main() => runApp(const _MockApp());

class _MockApp extends StatelessWidget {
  const _MockApp();

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildAppLightTheme(ThaiFont.sarabun),
        home: const _Screen(),
      );
}

/// X の Tips（study_posts.json の kind=tip）を、2秒で要点がつかめる3行に縮めたもの。
/// 見出し（何の話か）→ タイ語の例 → 要点、の順に少しずつずらして出す。
typedef _Tip = ({String emoji, String head, String thai, String point});

const _tips = <_Tip>[
  (
    emoji: '😇',
    head: '「キレイ」と「ついてない」',
    thai: 'สวย sǔai ↗ 美しい\nซวย suai → ついてない',
    point: '違いは声調だけ',
  ),
  (
    emoji: '🙏',
    head: 'タイで一番聞く言葉',
    thai: 'ไม่เป็นไร mâi pen rai',
    point: '大丈夫・気にしないで・どういたしまして',
  ),
  (
    emoji: '🤫',
    head: '読まない文字の印',
    thai: 'จันทร์ jan（月）',
    point: '◌์ の付いた文字は読まない',
  ),
  (
    emoji: '🔢',
    head: '末尾の1は「エット」',
    thai: 'สิบเอ็ด sìp èt ＝ 11',
    point: '2桁以上の末尾の1は เอ็ด èt',
  ),
  (
    emoji: '📏',
    head: 'タイ語にも「〜匹」がある',
    thai: 'หมาสองตัว mǎa sɔ̌ɔng tua\n＝ 犬2匹',
    point: '数のあとに類別詞を置く',
  ),
  (
    emoji: '🛍',
    head: '市場で一番使うひとこと',
    thai: 'อันนี้เท่าไร an-níi thâw rài\n＝ これいくら？',
    point: 'ครับ khráp／คะ khá で丁寧に',
  ),
  (
    emoji: '👫',
    head: '「私」は男女で違う',
    thai: 'ผม phǒm（男性）\nดิฉัน dì-chǎn（女性）',
    point: 'くだけた場面は ฉัน chǎn',
  ),
];

/// 何を待っているか。待ちの文言と、終わったあとのボタン名が変わる。
enum _Wait {
  sentence('例文', '例文を準備中…', '例文を読む'),
  summaryQuiz('まとめクイズ', 'まとめクイズを準備中…', 'まとめクイズを解く');

  const _Wait(this.label, this.message, this.action);
  final String label;
  final String message;
  final String action;
}

class _Screen extends StatefulWidget {
  const _Screen();

  @override
  State<_Screen> createState() => _ScreenState();
}

class _ScreenState extends State<_Screen> {
  /// 読み込みにかかる時間（モックの切り替え）。
  Duration _load = const Duration(milliseconds: 300);
  _Wait _wait = _Wait.sentence;
  bool _showing = false;
  bool _loaded = false;
  Timer? _loadTimer;

  void _start() {
    setState(() {
      _showing = true;
      _loaded = false;
    });
    _loadTimer = Timer(_load, () {
      if (mounted) setState(() => _loaded = true);
    });
  }

  void _finish() {
    _loadTimer?.cancel();
    setState(() => _showing = false);
  }

  @override
  void dispose() {
    _loadTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('学習')),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: _showing
            ? _LoadingView(
                key: const ValueKey('loading'),
                wait: _wait,
                loaded: _loaded,
                onDone: _finish,
              )
            : ListView(
                key: const ValueKey('idle'),
                padding: const EdgeInsets.all(16),
                children: [
                  Text('待っているもの', style: theme.textTheme.titleSmall),
                  const SizedBox(height: 8),
                  SegmentedButton<_Wait>(
                    segments: [
                      for (final w in _Wait.values)
                        ButtonSegment(value: w, label: Text(w.label)),
                    ],
                    selected: {_wait},
                    onSelectionChanged: (s) => setState(() => _wait = s.first),
                  ),
                  const SizedBox(height: 24),
                  Text('読み込み時間', style: theme.textTheme.titleSmall),
                  const SizedBox(height: 8),
                  SegmentedButton<Duration>(
                    segments: const [
                      ButtonSegment(
                          value: Duration(milliseconds: 300),
                          label: Text('一瞬')),
                      ButtonSegment(
                          value: Duration(seconds: 3), label: Text('3秒')),
                      ButtonSegment(
                          value: Duration(seconds: 12), label: Text('12秒')),
                    ],
                    selected: {_load},
                    onSelectionChanged: (s) => setState(() => _load = s.first),
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: _start,
                    child: const Text('読み込みを始める'),
                  ),
                ],
              ),
      ),
    );
  }
}

/// 待っている間は Tips を流し、終わったら次の行動のボタンを出して押されるまで待つ。
class _LoadingView extends StatelessWidget {
  const _LoadingView({
    super.key,
    required this.wait,
    required this.loaded,
    required this.onDone,
  });

  final _Wait wait;
  final bool loaded;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const _FloatingTips(),
                const SizedBox(height: 20),
                // 待っている間はくるくると文言、終わったらボタンに替える。
                SizedBox(
                  height: 56,
                  width: double.infinity,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 400),
                    switchInCurve: Curves.easeOutCubic,
                    transitionBuilder: (child, anim) => FadeTransition(
                      opacity: anim,
                      child: ScaleTransition(
                        scale: Tween(begin: 0.96, end: 1.0).animate(anim),
                        child: child,
                      ),
                    ),
                    child: loaded
                        ? Center(
                            key: const ValueKey('done'),
                            child: IconButton.filled(
                              onPressed: onDone,
                              tooltip: wait.action,
                              iconSize: 28,
                              style: IconButton.styleFrom(
                                minimumSize: const Size(56, 56),
                              ),
                              icon: const Icon(Icons.arrow_forward_rounded),
                            ),
                          )
                        : Row(
                            key: const ValueKey('wait'),
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const SizedBox(
                                width: 18,
                                height: 18,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2.5),
                              ),
                              const SizedBox(width: 10),
                              Text(wait.message,
                                  style: theme.textTheme.bodyMedium),
                            ],
                          ),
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

/// Tips を下からふわっと浮かせて出す。自動では替えず、タップで次へ。
class _FloatingTips extends StatefulWidget {
  const _FloatingTips();

  @override
  State<_FloatingTips> createState() => _FloatingTipsState();
}

class _FloatingTipsState extends State<_FloatingTips> {
  static List<int> _order = _shuffled();
  static int _next = 0;
  static List<int> _shuffled() =>
      List<int>.generate(_tips.length, (i) => i)..shuffle();

  late int _current = _pick();

  int _pick() {
    if (_next >= _order.length) {
      _order = _shuffled();
      _next = 0;
    }
    return _order[_next++];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => _current = _pick()),
      // 次へ進めることは、文字ではなく右端の薄い山かっこで示す。
      child: Stack(
        alignment: Alignment.centerRight,
        children: [
          _switcher(),
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: Icon(Icons.chevron_right_rounded,
                size: 22,
                color:
                    theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.45)),
          ),
        ],
      ),
    );
  }

  Widget _switcher() {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 700),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      layoutBuilder: (current, previous) => Stack(
        alignment: Alignment.topCenter,
        children: [...previous, if (current != null) current],
      ),
      transitionBuilder: (child, anim) => FadeTransition(
        opacity: anim,
        child: SlideTransition(
          position: Tween(begin: const Offset(0, 0.06), end: Offset.zero)
              .animate(anim),
          child: ScaleTransition(
            scale: Tween(begin: 0.97, end: 1.0).animate(anim),
            child: child,
          ),
        ),
      ),
      child: _TipBody(key: ValueKey(_current), tip: _tips[_current]),
    );
  }
}

/// 3行を 0.15秒ずつずらして、下からふわっと出す。
class _TipBody extends StatefulWidget {
  const _TipBody({super.key, required this.tip});

  final _Tip tip;

  @override
  State<_TipBody> createState() => _TipBodyState();
}

class _TipBodyState extends State<_TipBody>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  )..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Widget _rise(int i, Widget child) {
    final start = i * 0.15;
    final anim = CurvedAnimation(
      parent: _c,
      curve: Interval(start, start + 0.6, curve: Curves.easeOutCubic),
    );
    return FadeTransition(
      opacity: anim,
      child: SlideTransition(
        position:
            Tween(begin: const Offset(0, 0.4), end: Offset.zero).animate(anim),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tip = widget.tip;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 18),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          _rise(
            0,
            Text('${tip.emoji} ${tip.head}',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 12),
          _rise(
            1,
            _styledLine(
              tip.thai,
              theme.textTheme.titleLarge?.copyWith(height: 1.4),
              cs,
            ),
          ),
          const SizedBox(height: 10),
          _rise(
            2,
            _styledLine(
              tip.point,
              theme.textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
              cs,
            ),
          ),
        ],
      ),
    );
  }
}

/// タイ文字の並び（読まない印の説明に使う ◌ も含む）と、
/// 読みのローマ字（声調記号付きのラテン文字の並び）。
final _scriptRun = RegExp(r"([\u0E00-\u0E7F\u25CC]+)"
    r"|([A-Za-z\u00C0-\u02AF][A-Za-z\u00C0-\u02AF\u0300-\u036F-]*"
    r"(?: [A-Za-z\u00C0-\u02AF][A-Za-z\u00C0-\u02AF\u0300-\u036F-]*)*)");

/// 文字の種類で色を分ける。タイ語＝紺、読み＝小さめの薄いグレー、日本語＝グレー。
/// どの行でも同じ決まりにして、「紺はタイ語」と一目で分かるようにする。
Widget _styledLine(String text, TextStyle? base, ColorScheme cs) {
  final thai = base?.copyWith(color: cs.primary);
  final roman = base?.copyWith(
    color: cs.onSurfaceVariant.withValues(alpha: 0.9),
    fontSize: (base.fontSize ?? 14) * 0.85 + 2.1,
    fontWeight: FontWeight.normal,
  );
  final spans = <TextSpan>[];
  var last = 0;
  for (final m in _scriptRun.allMatches(text)) {
    if (m.start > last) {
      spans.add(TextSpan(text: text.substring(last, m.start)));
    }
    spans.add(TextSpan(text: m[0], style: m[1] != null ? thai : roman));
    last = m.end;
  }
  if (last < text.length) spans.add(TextSpan(text: text.substring(last)));
  return Text.rich(
    TextSpan(
        style: base?.copyWith(color: cs.onSurfaceVariant), children: spans),
    textAlign: TextAlign.center,
  );
}
