import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../../l10n/app_localizations.dart';

/// 下のタブ。画面の下に浮かせた半透明のカプセルで、後ろがぼけて透ける。
///
/// Scaffold の extendBody と組で使う。画面側は MediaQuery の下の余白で
/// この高さを避ける。
///
/// 触れている間はタブ全体が少しふくらみ、選択の面は次のタブへ滑って移る。
/// 指で横になぞると面が付いてきて、離した所のタブを選ぶ。
class FloatingTabBar extends StatefulWidget {
  const FloatingTabBar({
    super.key,
    required this.index,
    required this.dark,
    required this.onSelect,
    this.settingsBadge = false,
  });

  final int index;

  /// 暗い面（全画面の例文）の上に置くか。
  final bool dark;
  final ValueChanged<int> onSelect;

  /// 設定タブに赤い点を付けるか（読んでいないお知らせがある）。
  final bool settingsBadge;

  @override
  State<FloatingTabBar> createState() => _FloatingTabBarState();
}

class _FloatingTabBarState extends State<FloatingTabBar>
    with SingleTickerProviderStateMixin {
  static const _count = 4;

  /// 少しだけ行き過ぎて戻る。
  static final _spring = SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: 420,
    ratio: .78,
  );

  /// 選択の面の位置。タブの番号と同じ目盛りで、途中は小数になる。
  late final AnimationController _position =
      AnimationController.unbounded(vsync: this, value: widget.index + .0);

  bool _pressed = false;
  bool _dragging = false;

  @override
  void didUpdateWidget(FloatingTabBar old) {
    super.didUpdateWidget(old);
    if (old.index != widget.index && !_dragging) _moveTo(widget.index);
  }

  @override
  void dispose() {
    _position.dispose();
    super.dispose();
  }

  void _moveTo(int index) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _position.value = index + .0;
      return;
    }
    unawaited(_position.animateWith(SpringSimulation(
      _spring,
      _position.value,
      index + .0,
      _position.velocity,
      snapToEnd: true,
    )));
  }

  void _select(int index) {
    if (index != widget.index) unawaited(HapticFeedback.selectionClick());
    widget.onSelect(index);
    // 呼び出し側がタブを変えなかったときは、元の位置へ戻す。
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_dragging) _moveTo(widget.index);
    });
  }

  void _drag(double dx, double slot) =>
      _position.value = (dx / slot - .5).clamp(0, _count - 1).toDouble();

  void _endDrag() {
    if (!_dragging) return;
    _dragging = false;
    _select(_position.value.round());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final cs = Theme.of(context).colorScheme;
    final lightGlass = !widget.dark && cs.brightness == Brightness.light;
    final on = lightGlass ? AppColors.indigo : Colors.white;
    final tabs = [
      (Icons.school_outlined, Icons.school, l10n.navLearn),
      (Icons.menu_book_outlined, Icons.menu_book, l10n.navHistory),
      (Icons.lightbulb_outline, Icons.lightbulb, l10n.settingsGuideSection),
      (Icons.settings_outlined, Icons.settings, l10n.navSettings),
    ];
    const radius = BorderRadius.all(Radius.circular(32));
    return Padding(
      padding: EdgeInsets.fromLTRB(
        32,
        0,
        32,
        // ホームバーに少し重ねて低く置く。ホームボタンの端末では下端から離す。
        math.max(MediaQuery.viewPaddingOf(context).bottom - 12, 12),
      ),
      child: Listener(
        onPointerDown: (_) => setState(() => _pressed = true),
        onPointerUp: (_) => setState(() => _pressed = false),
        onPointerCancel: (_) => setState(() => _pressed = false),
        child: AnimatedScale(
          scale: _pressed ? 1.05 : 1,
          duration: Duration(milliseconds: _pressed ? 140 : 320),
          curve: _pressed ? Curves.easeOut : Curves.easeOutBack,
          child: DecoratedBox(
            decoration: const BoxDecoration(
              borderRadius: radius,
              boxShadow: [
                BoxShadow(
                  color: Color(0x33000000),
                  blurRadius: 20,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: radius,
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: Container(
                  height: 64,
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color:
                        Colors.white.withValues(alpha: lightGlass ? .68 : .14),
                    borderRadius: radius,
                    border: Border.all(
                      color:
                          Colors.white.withValues(alpha: lightGlass ? .8 : .22),
                    ),
                  ),
                  // 高さが決まっているので、文字の拡大は収まる範囲に抑える。
                  child: MediaQuery.withClampedTextScaling(
                    maxScaleFactor: 1.2,
                    child: LayoutBuilder(
                      builder: (_, constraints) => _content(
                          tabs, on, lightGlass, constraints.maxWidth / _count),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(
    List<(IconData, IconData, String)> tabs,
    Color on,
    bool lightGlass,
    double slot,
  ) =>
      GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTapUp: (d) =>
            _select((d.localPosition.dx ~/ slot).clamp(0, _count - 1)),
        onHorizontalDragStart: (d) {
          _dragging = true;
          _drag(d.localPosition.dx, slot);
        },
        onHorizontalDragUpdate: (d) => _drag(d.localPosition.dx, slot),
        onHorizontalDragEnd: (_) => _endDrag(),
        onHorizontalDragCancel: _endDrag,
        child: AnimatedBuilder(
          animation: _position,
          builder: (_, __) {
            // 速く動いている間は、進む向きに少し伸びる。
            final stretch =
                _dragging ? 0.0 : math.min(_position.velocity.abs() * 2, 22.0);
            return Stack(
              // 端で行き過ぎた面の丸みを切らない。外側はカプセルの形で切れる。
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: _position.value * slot - stretch / 2,
                  width: slot + stretch,
                  top: 0,
                  bottom: 0,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: on.withValues(alpha: lightGlass ? .1 : .2),
                      borderRadius: BorderRadius.circular(27),
                    ),
                  ),
                ),
                Row(
                  children: [
                    for (final (i, tab) in tabs.indexed)
                      Expanded(child: _tab(i, tab, on)),
                  ],
                ),
              ],
            );
          },
        ),
      );

  Widget _tab(int i, (IconData, IconData, String) tab, Color on) {
    final (icon, selectedIcon, label) = tab;
    // 面が重なっているほど濃く、少し大きく見せる。
    final near = (1 - (_position.value - i).abs()).clamp(0.0, 1.0);
    final color = on.withValues(alpha: .72 + .28 * near);
    return Semantics(
      button: true,
      selected: i == widget.index,
      onTap: () => _select(i),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Transform.scale(
            scale: 1 + .08 * near,
            child: Badge(
              isLabelVisible: widget.settingsBadge && i == _count - 1,
              smallSize: 9,
              child:
                  Icon(near > .5 ? selectedIcon : icon, size: 24, color: color),
            ),
          ),
          Text(
            label,
            maxLines: 1,
            style: TextStyle(
              fontSize: 13,
              height: 1.4,
              fontWeight: near > .5 ? FontWeight.w700 : FontWeight.w500,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
