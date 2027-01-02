import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../l10n/app_localizations.dart';

/// 下のタブ。画面の下に浮かせた半透明のカプセルで、後ろがぼけて透ける。
///
/// Scaffold の extendBody と組で使う。画面側は MediaQuery の下の余白で
/// この高さを避ける。
class FloatingTabBar extends StatelessWidget {
  const FloatingTabBar({
    super.key,
    required this.index,
    required this.dark,
    required this.onSelect,
  });

  final int index;

  /// 暗い面（全画面の例文）の上に置くか。
  final bool dark;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final cs = Theme.of(context).colorScheme;
    final lightGlass = !dark && cs.brightness == Brightness.light;
    final on = lightGlass ? AppColors.indigo : Colors.white;
    final tabs = [
      (Icons.school_outlined, Icons.school, l10n.navLearn),
      (Icons.menu_book_outlined, Icons.menu_book, l10n.navHistory),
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
                color: Colors.white.withValues(alpha: lightGlass ? .68 : .14),
                borderRadius: radius,
                border: Border.all(
                  color: Colors.white.withValues(alpha: lightGlass ? .8 : .22),
                ),
              ),
              // 高さが決まっているので、文字の拡大は収まる範囲に抑える。
              child: MediaQuery.withClampedTextScaling(
                maxScaleFactor: 1.2,
                child: Row(
                  children: [
                    for (final (i, tab) in tabs.indexed)
                      Expanded(child: _tab(i, tab, on, lightGlass)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _tab(
    int i,
    (IconData, IconData, String) tab,
    Color on,
    bool lightGlass,
  ) {
    final (icon, selectedIcon, label) = tab;
    final selected = i == index;
    final color = selected ? on : on.withValues(alpha: .72);
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onSelect(i),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: on.withValues(alpha: selected ? (lightGlass ? .1 : .2) : 0),
            borderRadius: BorderRadius.circular(27),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(selected ? selectedIcon : icon, size: 24, color: color),
              Text(
                label,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 13,
                  height: 1.4,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
