import 'package:flutter/material.dart';

/// 片手で持ったとき、親指の腹が自然に乗る位置。例文の「確認」と、まとめクイズの
/// 矢印をここに置く。下端からの距離で置くと端末の大きさでずれるので、中心の高さは
/// 画面の高さに対する割合で持つ。
abstract final class ThumbSpot {
  static const double centerY = .62;

  /// 右端から中心までの距離。
  static const double centerRight = 60;
}

/// 中身の上の、親指の位置（[ThumbSpot]）にボタンを1つ浮かせる。
///
/// 画面の下端まで広がる所で使う。隠れた中身をボタンより上まで送れるよう、
/// [builder] に渡す高さを中身の下の余白に足す。
class ThumbActionLayout extends StatelessWidget {
  const ThumbActionLayout({
    super.key,
    required this.builder,
    required this.action,
  });

  static const double actionSize = 64;

  final Widget Function(double bottomInset) builder;

  /// 直径 [actionSize] のボタン。無ければ中身だけ。
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.sizeOf(context).height * (1 - ThumbSpot.centerY) -
        actionSize / 2;
    return Stack(
      children: [
        Positioned.fill(
          child: builder(
            action == null
                ? MediaQuery.paddingOf(context).bottom
                : bottom + actionSize,
          ),
        ),
        if (action case final action?)
          Positioned(
            right: ThumbSpot.centerRight - actionSize / 2,
            bottom: bottom,
            child: action,
          ),
      ],
    );
  }
}

/// スクロールする中身の上に、下端のボタン（[actions]）を浮かせる。
///
/// 中身は画面の下端まで続き、ボタンの後ろを通る。最後まで送ったときボタンに
/// 隠れないよう、[builder] に渡す高さを中身の下の余白に足す。ボタンの高さは
/// Scaffold が測るので、文字を大きくしてもずれない。
///
/// [actions] は下の安全領域（重ねたタブを含む）を自分で空けること。
/// 背景の無い文字は後ろの中身と重なって読めないので、ボタンには地色を付ける。
class FloatingActionsLayout extends StatelessWidget {
  const FloatingActionsLayout({
    super.key,
    required this.builder,
    required this.actions,
  });

  final Widget Function(double bottomInset) builder;
  final Widget? actions;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.transparent,
        primary: false,
        extendBody: true,
        resizeToAvoidBottomInset: false,
        bottomNavigationBar: actions,
        body: Builder(
          builder: (context) => builder(MediaQuery.paddingOf(context).bottom),
        ),
      );
}
