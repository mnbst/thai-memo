// =============================================================================
// loading_tips_levels_app.dart
// 読み込み中の Tips を段階（語彙スコア）ごとに一覧するモック（Firebase なし）。
//
//   flutter run -t test/screenshots/loading_tips_levels_app.dart
//
// 上のタブで段階、右上で言語を切り替える。各タブはその段階で増える分だけを並べる。
// =============================================================================

import 'package:flutter/material.dart';
import 'package:thai_memo/core/constants/loading_tips.dart';
import 'package:thai_memo/core/theme/app_theme.dart';
import 'package:thai_memo/l10n/app_localizations.dart';
import 'package:thai_memo/presentation/providers/settings_provider.dart';
import 'package:thai_memo/presentation/widgets/loading_tip_carousel.dart';

void main() => runApp(const _LevelsApp());

class _LevelsApp extends StatefulWidget {
  const _LevelsApp();

  @override
  State<_LevelsApp> createState() => _LevelsAppState();
}

class _LevelsAppState extends State<_LevelsApp> {
  static const _scores = {1: '0〜', 2: '100〜', 3: '300〜'};

  String _lang = 'ja';

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: Locale(_lang),
        localizationsDelegates: L10n.localizationsDelegates,
        supportedLocales: L10n.supportedLocales,
        theme: buildAppLightTheme(ThaiFont.sarabun),
        home: Builder(builder: (context) {
          final tips = LoadingTips.all(L10n.of(context));
          List<LoadingTip> at(int level) =>
              tips.where((t) => t.level == level).toList();
          return DefaultTabController(
            length: _scores.length,
            child: Scaffold(
              appBar: AppBar(
                title: const Text('段階ごとの Tips'),
                actions: [
                  for (final lang in ['ja', 'en', 'ko'])
                    TextButton(
                      onPressed: () => setState(() => _lang = lang),
                      child: Text(lang,
                          style: TextStyle(
                              fontWeight:
                                  lang == _lang ? FontWeight.bold : null)),
                    ),
                ],
                bottom: TabBar(
                  labelPadding: EdgeInsets.zero,
                  tabs: [
                    for (final e in _scores.entries)
                      Tab(text: '${e.value}（${at(e.key).length}件）'),
                  ],
                ),
              ),
              body: TabBarView(
                children: [
                  for (final level in _scores.keys) _TipList(tips: at(level)),
                ],
              ),
            ),
          );
        }),
      );
}

class _TipList extends StatelessWidget {
  const _TipList({required this.tips});

  final List<LoadingTip> tips;

  @override
  Widget build(BuildContext context) => ListView.builder(
        // LoadingCard の余白（16）＋カルーセルの外枠に合わせる。
        padding: const EdgeInsets.fromLTRB(32, 16, 32, 32),
        itemCount: tips.length,
        itemBuilder: (context, i) => Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // id は直してほしい Tips を伝えるときの目印。
              Text('${i + 1}  ${tips[i].id}',
                  style: Theme.of(context).textTheme.labelSmall),
              const SizedBox(height: 4),
              LoadingTipPreview(tip: tips[i]),
            ],
          ),
        ),
      );
}
