// =============================================================================
// server_recognition_mock_app.dart
// iOS で端末内のタイ語認識データが入らない人向けに、Apple のサーバーで
// 音声認識する方式の画面案。本番コードには触れず、見た目だけを出す。
//
//   flutter run -t test/screenshots/server_recognition_mock_app.dart
//
// 上の切替で状態を見比べる。
//   未同意   : 判定できない案内＋「Apple のサーバーで判定する」ボタン
//   同意確認 : ボタンを押すと出る同意シート
//   同意後   : 結果の下に「Apple のサーバーで判定」と小さく出す
//   通信失敗 : オフライン等で認識できなかったとき
//   設定     : 設定画面のスイッチ（同意の取り消し）
// =============================================================================

import 'package:flutter/material.dart';
import 'package:thai_memo/core/theme/app_theme.dart';
import 'package:thai_memo/l10n/app_localizations.dart';
import 'package:thai_memo/presentation/providers/settings_provider.dart';

void main() => runApp(const _MockApp());

class _MockApp extends StatelessWidget {
  const _MockApp();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: const Locale('ja'),
      localizationsDelegates: L10n.localizationsDelegates,
      supportedLocales: L10n.supportedLocales,
      theme: buildAppLightTheme(ThaiFont.sarabun),
      home: const _MockHome(),
    );
  }
}

enum _State { notConsented, consentSheet, consented, failed, settings }

extension on _State {
  String get label => switch (this) {
        _State.notConsented => '未同意',
        _State.consentSheet => '同意確認',
        _State.consented => '同意後',
        _State.failed => '通信失敗',
        _State.settings => '設定',
      };
}

class _MockHome extends StatefulWidget {
  const _MockHome();

  @override
  State<_MockHome> createState() => _MockHomeState();
}

class _MockHomeState extends State<_MockHome> {
  _State _state = _State.notConsented;
  bool _serverOn = false;

  Future<void> _openConsent() async {
    final agreed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const ServerRecognitionConsentSheet(),
    );
    if (!mounted) return;
    setState(() {
      if (agreed == true) {
        _serverOn = true;
        _state = _State.consented;
      } else {
        _state = _State.notConsented;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('サーバー認識の画面案')),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: SegmentedButton<_State>(
              showSelectedIcon: false,
              segments: [
                for (final s in _State.values)
                  ButtonSegment(value: s, label: Text(s.label)),
              ],
              selected: {_state},
              onSelectionChanged: (v) {
                setState(() => _state = v.first);
                if (v.first == _State.consentSheet) _openConsent();
              },
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: _state == _State.settings
                ? _SettingsMock(
                    value: _serverOn,
                    onChanged: (v) => setState(() => _serverOn = v),
                  )
                : _ResultMock(
                    state: _state,
                    onUseServer: _openConsent,
                  ),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// 発音練習の結果（外形だけ）
// -----------------------------------------------------------------------------

class _ResultMock extends StatelessWidget {
  const _ResultMock({required this.state, required this.onUseServer});

  final _State state;
  final VoidCallback onUseServer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final showWords = state == _State.consented;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('สวัสดีครับ', style: theme.textTheme.headlineSmall),
        const SizedBox(height: 4),
        Text('sà-wàt-dii khráp', style: theme.textTheme.bodyMedium),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('声調', style: theme.textTheme.titleSmall),
                const SizedBox(height: 8),
                const _FakeContour(),
                const SizedBox(height: 16),
                Text('子音・母音', style: theme.textTheme.titleSmall),
                const SizedBox(height: 8),
                if (showWords)
                  const Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _WordChip('สวัสดี', ok: true),
                      _WordChip('ครับ', ok: false),
                    ],
                  ),
                if (showWords) const SizedBox(height: 8),
                switch (state) {
                  _State.consented => const _ServerBadge(),
                  _State.failed => const ServerRecognitionFailedNotice(),
                  _ => NoAssetNotice(onUseServer: onUseServer),
                },
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// 今の「データが入っていない」案内に、サーバー判定のボタンを足したもの。
class NoAssetNotice extends StatelessWidget {
  const NoAssetNotice({super.key, required this.onUseServer});

  final VoidCallback onUseServer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'この端末にタイ語の音声入力が入っていないため、発音（子音・母音）は'
          '判定できません。声調だけを見ています',
          style: style,
        ),
        const SizedBox(height: 2),
        Text(
          '「設定」→「一般」→「キーボード」でタイ語のキーボードを追加し、'
          '「音声入力」をオンにすると使えるようになります。',
          style: style,
        ),
        const SizedBox(height: 8),
        Text('ダウンロードが終わらないときは', style: style),
        TextButton.icon(
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            visualDensity: VisualDensity.compact,
          ),
          icon: const Icon(Icons.cloud_outlined, size: 18),
          label: const Text('Apple のサーバーで判定する'),
          onPressed: onUseServer,
        ),
      ],
    );
  }
}

/// 同意後、結果の下に小さく出す。どこで判定したかを本人が分かるように。
class _ServerBadge extends StatelessWidget {
  const _ServerBadge();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    return Row(
      children: [
        Icon(Icons.cloud_done_outlined, size: 14, color: color),
        const SizedBox(width: 4),
        Text(
          'Apple のサーバーで判定しました',
          style: theme.textTheme.bodySmall?.copyWith(color: color),
        ),
      ],
    );
  }
}

/// サーバー判定にしていて、通信できず認識できなかったとき。
class ServerRecognitionFailedNotice extends StatelessWidget {
  const ServerRecognitionFailedNotice({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      '通信できなかったため、発音（子音・母音）は判定できませんでした。'
      '声調だけを見ています。電波のよいところでもう一度録音してください',
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// 同意シート
// -----------------------------------------------------------------------------

class ServerRecognitionConsentSheet extends StatelessWidget {
  const ServerRecognitionConsentSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Apple のサーバーで判定しますか？',
                style: theme.textTheme.titleLarge),
            const SizedBox(height: 16),
            const _Point(
              icon: Icons.mic_none,
              text: '録音した声を Apple の音声認識に送り、子音・母音を判定します',
            ),
            const _Point(
              icon: Icons.lock_outline,
              text: 'まいにちタイ語のサーバーには送りません。保存もしません',
            ),
            const _Point(
              icon: Icons.wifi,
              text: 'インターネットにつながっているときだけ使えます',
            ),
            const _Point(
              icon: Icons.settings_outlined,
              text: '「設定」からいつでもやめられます。端末にタイ語のデータが入れば、'
                  '自動で端末内の判定に戻ります',
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Apple のサーバーで判定する'),
              ),
            ),
            const SizedBox(height: 4),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('今はしない'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Point extends StatelessWidget {
  const _Point({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// 設定画面のスイッチ
// -----------------------------------------------------------------------------

class _SettingsMock extends StatelessWidget {
  const _SettingsMock({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        const ListTile(title: Text('発音練習')),
        SwitchListTile(
          value: value,
          onChanged: onChanged,
          title: const Text('Apple のサーバーで判定する'),
          subtitle: const Text(
            '端末にタイ語の音声入力データがないときだけ、録音した声を Apple に送って'
            '子音・母音を判定します。まいにちタイ語のサーバーには送りません',
          ),
        ),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// 外形用の部品
// -----------------------------------------------------------------------------

class _WordChip extends StatelessWidget {
  const _WordChip(this.word, {required this.ok});

  final String word;
  final bool ok;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Chip(
      avatar: Icon(
        ok ? Icons.check_circle : Icons.help_outline,
        size: 18,
        color: ok ? Colors.green : scheme.error,
      ),
      label: Text(word),
    );
  }
}

class _FakeContour extends StatelessWidget {
  const _FakeContour();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      alignment: Alignment.center,
      child: const Text('（声調カーブ）'),
    );
  }
}
