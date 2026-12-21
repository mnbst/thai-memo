import 'package:flutter/material.dart';

import '../../core/constants/loading_tips.dart';
import '../../core/loading_tip_deck.dart';
import '../../l10n/app_localizations.dart';
import 'tone_shift_tip_table.dart';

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
    required this.vocabScore,
    this.onContinue,
    this.continueLabel,
  });

  /// 何を待っているか（「例文を準備中…」など）。
  final String message;

  /// 語彙スコア。これに合う難しさまでの Tips を出す（未取得は 0）。
  final int vocabScore;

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
                LoadingTipCarousel(vocabScore: vocabScore),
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
/// 下からふわっと浮かせて出す。出す順は [LoadingTipDeck] が決める。
class LoadingTipCarousel extends StatefulWidget {
  const LoadingTipCarousel({super.key, required this.vocabScore});

  final int vocabScore;

  @override
  State<LoadingTipCarousel> createState() => _LoadingTipCarouselState();
}

class _LoadingTipCarouselState extends State<LoadingTipCarousel> {
  String? _currentId;

  String _pick(List<LoadingTip> tips) =>
      LoadingTipDeck.instance.pick(tips, widget.vocabScore);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tips = LoadingTips.all(L10n.of(context));
    final id = _currentId ??= _pick(tips);
    final tip = tips.firstWhere((t) => t.id == id);
    return Semantics(
      button: true,
      label: L10n.of(context).loadingNextTip,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _currentId = _pick(tips)),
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
              child: _TipBody(key: ValueKey(id), tip: tip),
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

/// 1件の Tips を、カルーセルと同じ見た目で出す（モックで全件を並べるため）。
@visibleForTesting
class LoadingTipPreview extends StatelessWidget {
  const LoadingTipPreview({super.key, required this.tip});

  final LoadingTip tip;

  @override
  Widget build(BuildContext context) => _TipBody(tip: tip);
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
    final rows = ToneShiftTipRow.parse(widget.tip.thai);
    if (rows == null) return _card(context, null);
    // 狭い端末や大きい文字では表の列が収まらないので、文字の並びに戻す。
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
        final fits =
            constraints.maxWidth - 44 >= ToneShiftTipTable.minWidth * scale;
        return _card(context, fits ? rows : null);
      },
    );
  }

  Widget _card(BuildContext context, List<ToneShiftTipRow>? toneRows) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tip = widget.tip;
    final textStyle = (theme.textTheme.bodyMedium ?? const TextStyle())
        .copyWith(color: cs.onSurfaceVariant);
    return Container(
      width: double.infinity,
      // 表は端の欄に余白があるので、そのぶん枠を広く使う。
      padding: EdgeInsets.symmetric(
          horizontal: toneRows == null ? 28 : 22, vertical: 18),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          _rise(
            0,
            _HeadText(
              tip.head,
              emoji: tip.emoji,
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 12),
          // タイ語の行も補足と同じく左揃え。意味は収まらないときだけ、意味ごと次の行へ。
          _rise(
            1,
            SizedBox(
              width: double.infinity,
              child: toneRows != null
                  ? ToneShiftTipTable(
                      rows: toneRows,
                      thaiStyle:
                          (theme.textTheme.titleLarge ?? const TextStyle())
                              .copyWith(color: cs.primary, height: 1.4),
                      textStyle: textStyle,
                      toneStyle: textStyle.copyWith(
                          color: cs.onSurface, fontWeight: FontWeight.bold),
                    )
                  : _ThaiLines(
                      tip.thai,
                      style: theme.textTheme.titleLarge?.copyWith(height: 1.4),
                      japanese:
                          Localizations.localeOf(context).languageCode == 'ja',
                    ),
            ),
          ),
          const SizedBox(height: 10),
          // 補足は文章なので左揃えにし、文ごとの改行もしない（折り返しに任せる）。
          _rise(
            2,
            Container(
              width: double.infinity,
              padding:
                  EdgeInsets.symmetric(horizontal: toneRows == null ? 0 : 6),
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

/// タイ語の行。日本語表示では「タイ語 読み」と「意味」を塊にして並べ、
/// 1行に収まらないときは意味の途中で切らずに、意味ごと次の行へ送る。
class _ThaiLines extends StatelessWidget {
  const _ThaiLines(this.text, {this.style, required this.japanese});

  final String text;
  final TextStyle? style;
  final bool japanese;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final line in text.split('\n'))
          if (!japanese || line.trim().isEmpty)
            _styledLine(line, style, cs, align: TextAlign.start)
          else
            Wrap(
              spacing: 6,
              children: [
                for (final part in splitMeaning(line))
                  _styledLine(part, style, cs, align: TextAlign.start),
              ],
            ),
      ],
    );
  }
}

/// 「ทำอาหารเป็น tham aahǎan pen 料理ができる」を、最後の読みの後で
/// 「タイ語 読み」と「意味」に分ける。意味が無い・意味にタイ語がある行は分けない。
@visibleForTesting
List<String> splitMeaning(String line) {
  final runs = _scriptRun.allMatches(line).toList();
  if (runs.isEmpty || runs.last[2] == null) return [line];
  final cut = runs.last.end;
  final head = line.substring(0, cut).trimRight();
  final rest = line.substring(cut).trim();
  if (rest.isEmpty || head.isEmpty) return [line];
  return [head, rest];
}

/// 見出し。2行に折り返すとき、語や「」の途中で切らない。
///
/// 日本語は字の間ならどこでも折り返されるので、句読点・空白の後と、
/// 「」・タイ語（読み・括弧書きまで）の前だけで切れるよう、塊に分けて並べる。
/// 1つの塊が1行に収まらないときは、字を小さくして（最小 0.8 倍）1行に収める。
/// それでも収まらないときだけ、塊の中で折り返す。
/// 絵文字は最初の塊に付け、絵文字だけが1行目に残らないようにする。
class _HeadText extends StatelessWidget {
  const _HeadText(this.text, {this.emoji = '', this.style});

  final String text;
  final String emoji;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final chunks = headChunks(text);
    if (emoji.isNotEmpty) chunks[0] = '$emoji ${chunks[0]}';
    return LayoutBuilder(builder: (context, constraints) {
      final scaler = MediaQuery.textScalerOf(context);
      var widest = 0.0;
      for (final c in chunks) {
        final tp = TextPainter(
          text: TextSpan(text: c, style: style),
          textDirection: TextDirection.ltr,
          textScaler: scaler,
        )..layout();
        if (tp.width > widest) widest = tp.width;
      }
      final fit = widest > constraints.maxWidth
          ? (constraints.maxWidth / widest).clamp(0.8, 1.0)
          : 1.0;
      final fitted = fit < 1.0
          ? style?.copyWith(fontSize: (style?.fontSize ?? 16) * fit - 0.1)
          : style;
      return Wrap(
        alignment: WrapAlignment.center,
        children: [
          for (final c in chunks)
            Text(c, style: fitted, textAlign: TextAlign.center),
        ],
      );
    });
  }
}

final _headUnit = RegExp(
  r'[฀-๿◌]+(?: [A-Za-zÀ-ʯ][A-Za-zÀ-ʯ̀-ͯ-]*)*(?: ?[（(][^）)]*[）)])?',
);
final _headQuote = RegExp(r'「[^」]*」');
final _afterParticle = RegExp(r'[一-龯々ァ-ヶー「฀-๿]');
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
    // 助詞の後でも切れる（次が漢字・カタカナ・「・タイ文字のときだけ。
    // 「ほぼ」「ある」のような、ひらがなの続きでは切らない）。
    if ('はがをにでもやとへ'.contains(text[i]) &&
        _afterParticle.hasMatch(text[i + 1]) &&
        !inside(i + 1)) {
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
