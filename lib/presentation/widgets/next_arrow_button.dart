import 'package:flutter/material.dart';

/// 先へ進むボタン。どの画面でも同じ、丸い矢印にそろえる。
///
/// 使うのは進む先が1つのときだけ。「あとで」など別の選択肢が並ぶ所では、
/// 何を選ぶのか分かるように文字のボタンにする。
///
/// 行き先（「次の問題へ」など）は [label] で読み上げと長押しに出す。
class NextArrowButton extends StatelessWidget {
  const NextArrowButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.size = 56,
    this.backgroundColor,
    this.foregroundColor,
    this.loading = false,
    this.down = false,
  });

  final String? label;
  final VoidCallback? onPressed;
  final double size;
  final Color? backgroundColor;
  final Color? foregroundColor;

  /// 押したあとの処理中。矢印の代わりにくるくるを出す。
  final bool loading;

  /// 下向きにするか。次の中身が下から出てくる所（縦に送る例文）で使う。
  final bool down;

  @override
  Widget build(BuildContext context) => IconButton.filled(
        onPressed: loading ? null : onPressed,
        tooltip: label,
        iconSize: size / 2,
        style: IconButton.styleFrom(
          fixedSize: Size.square(size),
          backgroundColor: backgroundColor,
          foregroundColor: foregroundColor,
        ),
        icon: loading
            ? const SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Icon(
                down
                    ? Icons.arrow_downward_rounded
                    : Icons.arrow_forward_rounded,
              ),
      );
}
