import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../core/config/app_config.dart';
import '../../l10n/app_localizations.dart';
import 'guide_screen.dart';
import 'pronunciation_guide_screen.dart';
import 'thai_script_guide_screen.dart';
import 'tone_guide_screen.dart';
import 'word_order_guide_screen.dart';

typedef _Guide = ({
  List<Color> colors,
  IconData icon,
  String title,
  String subtitle,
  String routeName,
  Widget screen,
});

/// ガイドタブ。読み物を色付きのカードで並べる。
class GuideListScreen extends StatelessWidget {
  const GuideListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final guides = <_Guide>[
      (
        colors: const [Color(0xFF3A4D7A), Color(0xFF16243F)],
        icon: Icons.menu_book_rounded,
        title: l10n.guideTitle,
        subtitle: l10n.guideSettingsSubtitle,
        routeName: GuideScreen.routeName,
        screen: const GuideScreen(),
      ),
      (
        colors: const [Color(0xFFA86A1E), Color(0xFF4A2B0C)],
        icon: Icons.translate_rounded,
        title: l10n.settingsThaiScriptGuide,
        subtitle: l10n.settingsThaiScriptGuideSubtitle,
        routeName: ThaiScriptGuideScreen.routeName,
        screen: const ThaiScriptGuideScreen(),
      ),
      (
        colors: const [Color(0xFF1F6A80), Color(0xFF10303F)],
        icon: Icons.record_voice_over_rounded,
        title: l10n.settingsPronGuide,
        subtitle: l10n.settingsPronGuideSubtitle,
        routeName: PronunciationGuideScreen.routeName,
        screen: const PronunciationGuideScreen(),
      ),
      (
        colors: const [Color(0xFF94415F), Color(0xFF431B30)],
        icon: Icons.graphic_eq_rounded,
        title: l10n.settingsToneGuide,
        subtitle: l10n.settingsToneGuideSubtitle,
        routeName: ToneGuideScreen.routeName,
        screen: const ToneGuideScreen(),
      ),
      (
        colors: const [Color(0xFF3F6B52), Color(0xFF1A3126)],
        icon: Icons.swap_horiz_rounded,
        title: l10n.settingsWordOrderGuide,
        subtitle: l10n.settingsWordOrderGuideSubtitle,
        routeName: WordOrderGuideScreen.routeName,
        screen: const WordOrderGuideScreen(),
      ),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsGuideSection)),
      body: ListView.separated(
        padding: EdgeInsets.fromLTRB(
          AppConfig.screenPadding,
          4,
          AppConfig.screenPadding,
          // 下のタブは画面に重ねてあるので、その高さを空ける。
          AppConfig.screenPadding + MediaQuery.paddingOf(context).bottom,
        ),
        itemCount: guides.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, i) => _GuideCard(guide: guides[i]),
      ),
    );
  }
}

class _GuideCard extends StatelessWidget {
  const _GuideCard({required this.guide});

  final _Guide guide;

  @override
  Widget build(BuildContext context) => Material(
        clipBehavior: Clip.antiAlias,
        borderRadius: BorderRadius.circular(20),
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: guide.colors,
            ),
          ),
          child: InkWell(
            // Cupertino ルートにすると Android でも右スワイプで戻れる。
            onTap: () => Navigator.push(
              context,
              CupertinoPageRoute<void>(
                settings: RouteSettings(name: guide.routeName),
                builder: (_) => guide.screen,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 22, 14, 22),
              child: Row(
                children: [
                  Icon(guide.icon, size: 34, color: Colors.white),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          guide.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          guide.subtitle,
                          style: const TextStyle(
                            color: Color(0xD9FFFFFF),
                            fontSize: 14,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: Color(0xB3FFFFFF)),
                ],
              ),
            ),
          ),
        ),
      );
}
