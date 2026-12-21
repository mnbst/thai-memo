import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

/// 声調変化の Tips の1行（記号なし กิน kin 食べる → 平ら）。
class ToneShiftTipRow {
  const ToneShiftTipRow({
    required this.label,
    required this.thai,
    required this.roman,
    required this.meaning,
    required this.tone,
  });

  /// 声調記号そのもの、または「記号なし」「短母音＋-p・-t・-k」などの条件。
  final String label;
  final String thai;
  final String roman;
  final String meaning;
  final String tone;

  bool get isMark => _mark.hasMatch(label);

  static final _mark = RegExp(r'^[\u0E48-\u0E4B]$');
  static final _line =
      RegExp(r'^(.+?)\s+([ก-ฮเ-ไ][\u0E00-\u0E7F]*) (\S+) (.+) → (.+)$');

  /// 全部の行が「条件 タイ語 読み 意味 → 声調」で、声調記号の行があるときだけ
  /// 表の行にする。それ以外の文は null（今までどおり文字で出す）。
  static List<ToneShiftTipRow>? parse(String text) {
    final rows = <ToneShiftTipRow>[];
    for (final line in text.trim().split('\n')) {
      final m = _line.firstMatch(line.trim());
      if (m == null) return null;
      rows.add(ToneShiftTipRow(
        label: m[1]!,
        thai: m[2]!,
        roman: m[3]!,
        meaning: m[4]!,
        tone: m[5]!,
      ));
    }
    return rows.any((r) => r.isMark) ? rows : null;
  }
}

/// 声調変化の Tips を 記号・例・声調 の表で出す。
/// 読み込み中の Tips と、TikTok・YouTube ショートのカード画像で共用する。
class ToneShiftTipTable extends StatelessWidget {
  const ToneShiftTipTable({
    super.key,
    required this.rows,
    required this.thaiStyle,
    required this.textStyle,
    required this.toneStyle,
  });

  /// 標準の文字サイズで3列が収まる幅。文字を大きくしたらその倍率を掛ける。
  static const double minWidth = 230;

  final List<ToneShiftTipRow> rows;
  final TextStyle thaiStyle;

  /// 見出し・条件・読み・意味。
  final TextStyle textStyle;
  final TextStyle toneStyle;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return Table(
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      columnWidths: const {
        0: IntrinsicColumnWidth(),
        1: FlexColumnWidth(),
        2: IntrinsicColumnWidth(),
      },
      border: TableBorder(
        horizontalInside: BorderSide(color: Theme.of(context).dividerColor),
      ),
      children: [
        TableRow(children: [
          for (final h in [
            l10n.tipToneMark,
            l10n.tipToneExample,
            l10n.tipToneResult,
          ])
            _cell(Text(h, style: textStyle)),
        ]),
        for (final r in rows)
          TableRow(children: [
            _cell(_label(r)),
            _cell(Wrap(
              spacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(r.thai, style: thaiStyle),
                Text(r.roman, style: textStyle),
                Text(r.meaning, style: textStyle),
              ],
            )),
            _cell(Text(r.tone, style: toneStyle)),
          ]),
      ],
    );
  }

  static Widget _cell(Widget child) => Padding(
        padding: const EdgeInsets.all(6),
        child: child,
      );

  Widget _label(ToneShiftTipRow row) {
    if (row.isMark) {
      final size = (thaiStyle.fontSize ?? 22) * 1.36;
      // ◌ は Sarabun だと □ に見えるので、空白に記号だけを載せて大きめに出す。
      // 記号は字の上端に付くので、行の中央まで下げる。
      return Transform.translate(
        offset: Offset(size * 0.33, size * 0.43),
        child: Text('\u00A0${row.label}',
            style: thaiStyle.copyWith(fontSize: size, height: 1)),
      );
    }
    // 見出しが「記号」なので「なし」だけでよい。
    // 長い条件は -p・-t・-k の前後で折り返し、例の列を広く取る。
    final text = row.label
        .replaceFirst('記号なし', 'なし')
        .replaceFirst(RegExp(r'(?<=＋)| (?=-p)'), '\n')
        .replaceFirst(RegExp(r'(?<=-k) '), '\n');
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: (textStyle.fontSize ?? 14) * 6.8),
      child: Text(text, style: textStyle),
    );
  }
}
