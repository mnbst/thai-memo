import 'package:flutter/material.dart';

import '../../core/constants/loading_tips.dart';
import '../../l10n/app_localizations.dart';

/// 生成待ちの面。待っている画面はどれもこの1枚に揃える。
///
/// 待ち時間の見た目が画面ごとに違うと、同じ「生成中」でも別のことが
/// 起きているように見える。上に Tips、下に何を待っているか。
/// 読み込みが終わったら、呼び出し側は中身へ切り替えるか、[onContinue] を渡して
/// くるくるを右矢印のボタンに替え、押されるまで Tips を残す（読み切れるように）。
/// 同じ位置に置き直せば Tips はそのまま残る。
class LoadingCard extends StatelessWidget {
  const LoadingCard({
    super.key,
    required this.message,
    this.onContinue,
    this.continueLabel,
  });

  /// 何を待っているか（「例文を準備中…」など）。
  final String message;

  /// 読み込み済み。渡すとくるくるの代わりに右矢印のボタンを出す。
  final VoidCallback? onContinue;

  /// ボタンが何をするか（読み上げとツールチップ。「例文を読む」など）。
  final String? continueLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const LoadingTipCarousel(),
                const SizedBox(height: 20),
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
                    child: onContinue != null
                        ? Center(
                            key: const ValueKey('done'),
                            child: IconButton.filled(
                              onPressed: onContinue,
                              tooltip: continueLabel,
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
                              Flexible(
                                child: Text(message,
                                    style: theme.textTheme.bodyMedium),
                              ),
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

/// 読み込み中の Tips。自動では替えず、タップで次へ。
///
/// 下からふわっと浮かせて出す。表示順は起動中で共有し、一巡するまで重ねない。
class LoadingTipCarousel extends StatefulWidget {
  const LoadingTipCarousel({super.key});

  @override
  State<LoadingTipCarousel> createState() => _LoadingTipCarouselState();
}

class _LoadingTipCarouselState extends State<LoadingTipCarousel> {
  static List<int> _order = _shuffledOrder();
  static int _next = 0;

  static List<int> _shuffledOrder() =>
      List<int>.generate(LoadingTips.count, (i) => i)..shuffle();

  late int _current = _pick();

  int _pick() {
    if (_next >= _order.length) {
      _order = _shuffledOrder();
      _next = 0;
    }
    return _order[_next++];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tip = LoadingTips.at(L10n.of(context), _current);
    return Semantics(
      button: true,
      label: L10n.of(context).loadingNextTip,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _current = _pick()),
        // 次へ進めることは、文字ではなく右端の薄い山かっこで示す。
        child: Stack(
          alignment: Alignment.centerRight,
          children: [
            AnimatedSwitcher(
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
                  position:
                      Tween(begin: const Offset(0, 0.06), end: Offset.zero)
                          .animate(anim),
                  child: ScaleTransition(
                    scale: Tween(begin: 0.97, end: 1.0).animate(anim),
                    child: child,
                  ),
                ),
              ),
              child: _TipBody(key: ValueKey(_current), tip: tip),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Icon(Icons.chevron_right_rounded,
                  size: 22,
                  color: theme.colorScheme.onSurfaceVariant
                      .withValues(alpha: 0.45)),
            ),
          ],
        ),
      ),
    );
  }
}

/// 見出し → タイ語 → 要点を 0.15秒ずつずらして、下からふわっと出す。
class _TipBody extends StatefulWidget {
  const _TipBody({super.key, required this.tip});

  final LoadingTip tip;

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
            _HeadText(
              tip.emoji.isEmpty ? tip.head : '${tip.emoji} ${tip.head}',
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 12),
          _rise(
            1,
            _styledLine(
              breakBeforeMeaning(
                tip.thai,
                japanese: Localizations.localeOf(context).languageCode == 'ja',
              ),
              theme.textTheme.titleLarge?.copyWith(height: 1.4),
              cs,
            ),
          ),
          const SizedBox(height: 10),
          // 補足は文章なので左揃えにし、文ごとの改行もしない（折り返しに任せる）。
          _rise(
            2,
            SizedBox(
              width: double.infinity,
              child: _styledLine(
                joinSentences(tip.point),
                theme.textTheme.bodyMedium,
                cs,
                align: TextAlign.start,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// タイ文字の並び（読まない印の説明に使う ◌ も含む）と、
/// 読みのローマ字（声調記号付きのラテン文字の並び）。
final _scriptRun = RegExp(r"([฀-๿◌]+)"
    r"|([A-Za-zÀ-ʯ][A-Za-zÀ-ʯ̀-ͯ-]*"
    r"(?: [A-Za-zÀ-ʯ][A-Za-zÀ-ʯ̀-ͯ-]*)*)");

/// 文字の種類で色を分ける。タイ語＝紺、読み＝小さめの薄いグレー、それ以外＝グレー。
/// どの行でも同じ決まりにして、「紺はタイ語」と一目で分かるようにする。
///
/// 英語の訳もラテン文字なので、英語表示では訳も読みと同じ見た目になる
/// （紺のタイ語との区別は保たれる）。
Widget _styledLine(
  String text,
  TextStyle? base,
  ColorScheme cs, {
  TextAlign align = TextAlign.center,
}) {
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
    textAlign: align,
  );
}

final _thaiChar = RegExp(r'[฀-๿]');
final _latinStart = RegExp(r'[A-Za-zÀ-ʯ]');

/// タイ語の行を「タイ語 読み」と「意味」の2行に分ける（表示だけ。文言は X と同じ）。
///
///   สวย sǔai（上がる）＝美しい → สวย sǔai（上がる）／＝美しい
///   คน khon 人               → คน khon／人（日本語表示だけ。英語は訳も
///                               ラテン文字で、読みとの境目が分からない）
///
/// 区切るのは、タイ文字より後ろで括弧の外にある最初の「＝」（英語は「=」）。
/// 無ければ、日本語表示に限り、読みの直後の空白。
@visibleForTesting
String breakBeforeMeaning(String text, {required bool japanese}) {
  return text.split('\n').map((line) => _breakLine(line, japanese)).join('\n');
}

String _breakLine(String line, bool japanese) {
  final firstThai = line.indexOf(_thaiChar);
  if (firstThai < 0) return line;
  var depth = 0;
  for (var i = firstThai; i < line.length; i++) {
    final c = line[i];
    if (c == '（' || c == '(') depth++;
    if (c == '）' || c == ')') depth--;
    if (depth == 0 &&
        (c == '＝' || c == '=') &&
        !line.substring(i).contains(_thaiChar)) {
      return '${line.substring(0, i).trimRight()}\n${line.substring(i)}';
    }
  }
  if (!japanese) return line;
  for (final m in _scriptRun.allMatches(line, firstThai)) {
    if (m[2] == null) continue;
    final before = line.substring(0, m.start);
    final open =
        '（('.split('').fold<int>(0, (n, p) => n + p.allMatches(before).length);
    final close =
        '）)'.split('').fold<int>(0, (n, p) => n + p.allMatches(before).length);
    if (open != close) return line;
    final rest = line.substring(m.end);
    if (!rest.startsWith(' ') || rest.length < 2) return line;
    final next = rest[1];
    // 意味の側にもタイ語がある行（「ดี dii 良い・ตา taa 目」）は分けない。
    if ('（(→'.contains(next) ||
        _latinStart.hasMatch(next) ||
        rest.contains(_thaiChar)) {
      return line;
    }
    return '${line.substring(0, m.end)}\n${rest.substring(1)}';
  }
  return line;
}

/// 見出し。2行に折り返すとき、語や「」の途中で切らない。
///
/// 日本語は字の間ならどこでも折り返されるので、句読点・空白の後と、
/// 「」・タイ語（読み・括弧書きまで）の前だけで切れるよう、塊に分けて並べる。
/// 1つの塊が1行に収まらないときだけ、塊の中で折り返す。
class _HeadText extends StatelessWidget {
  const _HeadText(this.text, {this.style});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      children: [
        for (final chunk in headChunks(text))
          Text(chunk, style: style, textAlign: TextAlign.center),
      ],
    );
  }
}

final _headUnit = RegExp(
  r'[฀-๿◌]+(?: [A-Za-zÀ-ʯ][A-Za-zÀ-ʯ̀-ͯ-]*)*(?: ?[（(][^）)]*[）)])?',
);
final _headQuote = RegExp(r'「[^」]*」');
final _particle = RegExp(r'^[ぁ-ん]{1,3}$');

/// 見出しを、間で折り返してよい塊に分ける。
@visibleForTesting
List<String> headChunks(String text) {
  final quotes = _headQuote.allMatches(text).toList();
  final units = _headUnit.allMatches(text).toList();
  // 「」の中と、タイ語・読み・括弧書きの間では切らない。
  bool inside(int i) =>
      [...quotes, ...units].any((m) => m.start < i && i < m.end);

  final breaks = <int>{};
  for (final m in [...units, ...quotes]) {
    if (m.start > 0 && !inside(m.start)) breaks.add(m.start);
  }
  for (var i = 0; i < text.length - 1; i++) {
    if ('、。！？ '.contains(text[i]) && !inside(i + 1)) {
      breaks.add(i + 1);
    }
  }
  final sorted = breaks.toList()..sort();
  final chunks = <String>[];
  var last = 0;
  for (final b in [...sorted, text.length]) {
    if (b <= last) continue;
    final piece = text.substring(last, b);
    // 助詞だけの塊（「は」「で」等）は行頭に来ないよう、前の塊に付ける。
    if (chunks.isNotEmpty && _particle.hasMatch(piece.trim())) {
      chunks[chunks.length - 1] += piece;
    } else {
      chunks.add(piece);
    }
    last = b;
  }
  return chunks;
}

/// 補足の文ごとの改行を外す。文で終わっていない行（語の一覧など）は残す。
@visibleForTesting
String joinSentences(String text) {
  final lines = text.split('\n');
  final out = StringBuffer(lines.first);
  for (var i = 1; i < lines.length; i++) {
    final prev = lines[i - 1].trimRight();
    if (prev.isEmpty || lines[i].trim().isEmpty) {
      out.write('\n${lines[i]}');
    } else if (RegExp(r'[。！？]$').hasMatch(prev)) {
      out.write(lines[i]);
    } else if (RegExp(r'[.!?]$').hasMatch(prev)) {
      out.write(' ${lines[i]}');
    } else {
      out.write('\n${lines[i]}');
    }
  }
  return out.toString();
}
