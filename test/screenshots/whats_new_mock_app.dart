// =============================================================================
// whats_new_mock_app.dart
// アップデート内容ダイアログ（WhatsNewDialog）を Firebase なしでシミュレーターに
// 出すモック。中身は lib/core/constants/whats_new.dart。起動すると自動で開く。
//
//   flutter run -t test/screenshots/whats_new_mock_app.dart
// =============================================================================

import 'package:flutter/material.dart';
import 'package:thai_memo/core/constants/whats_new.dart';
import 'package:thai_memo/core/theme/app_theme.dart';
import 'package:thai_memo/l10n/app_localizations.dart';
import 'package:thai_memo/presentation/providers/settings_provider.dart';
import 'package:thai_memo/presentation/widgets/whats_new_dialog.dart';

/// 言語を変えて確かめるときは ja / en / ko を指定する。
const _lang = String.fromEnvironment('LANG', defaultValue: 'ja');

void main() => runApp(MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildAppLightTheme(ThaiFont.sarabun),
      locale: const Locale(_lang),
      localizationsDelegates: L10n.localizationsDelegates,
      supportedLocales: L10n.supportedLocales,
      home: const _Home(),
    ));

class _Home extends StatefulWidget {
  const _Home();

  @override
  State<_Home> createState() => _HomeState();
}

class _HomeState extends State<_Home> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _open());
  }

  Future<void> _open() =>
      showWhatsNewDialog(context, currentWhatsNew(L10n.of(context)));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('アップデートのお知らせ')),
      body: Center(
        child: FilledButton(
          onPressed: _open,
          child: const Text('ダイアログを開く'),
        ),
      ),
    );
  }
}
