// =============================================================================
// notify_mascot_mock_app.dart
// 毎日例文の通知にマスコット「スースー」を出す案を、ロック画面風に並べて見比べるモック。
//
//   scripts/run_mock.sh test/screenshots/notify_mascot_mock_app.dart
//
// 上のチップで案を、下で時間帯と「前の通知を開かなかった回数」を切り替える。
// 「いま」は現行の文面（functions/go/internal/dailysentence/notification.go）。
//
// 実装するときのメモ:
// - 絵は FCM の Notification.ImageURL で付ける。Android はそのまま大きい画像、
//   iOS は Notification Service Extension を足さないと出ない（右の小さい画像）。
// - 開かなかった回数はサーバーに users/{uid}.notify_tier_misses があるので使える。
// =============================================================================

import 'package:flutter/material.dart';
import 'package:thai_memo/core/theme/app_theme.dart';
import 'package:thai_memo/presentation/providers/settings_provider.dart';
import 'package:thai_memo/presentation/widgets/mascot.dart';

void main() => runApp(const _MockApp());

/// 通知の見本（1本目の例文）。5本セットで届く想定。
const _word = 'กิน（食べる）';
const _sentence = 'ฉันกินข้าวแล้ว\n（chǎn kin khâaw lɛ́ɛw）\n→ もうご飯を食べた';

/// 訳の代わりに使う場面（例文の context.usage_scenarios）を出す本文。
const _scene = 'ฉันกินข้าวแล้ว\n（chǎn kin khâaw lɛ́ɛw）\n💬 食事に誘われて、もう食べたと伝えるとき';
const _rest = 4;

enum _TimeOfDay {
  morning('朝 7:00', '07:00'),
  noon('昼 12:00', '12:00'),
  night('夜 21:00', '21:00');

  const _TimeOfDay(this.label, this.clock);
  final String label;
  final String clock;
}

/// 案ごとに変わる条件。
class _Ctx {
  _TimeOfDay time = _TimeOfDay.morning;

  /// 前の通知を開かなかった回数（notify_tier_misses）。
  int misses = 0;
}

class _Notif {
  const _Notif({
    required this.title,
    required this.body,
    this.mood,
  });
  final String title;
  final String body;

  /// 添付画像として出すスースーの表情。null なら画像なし。
  final MascotMood? mood;
}

/// 時間帯のひとこと。セリフは mascot_lines.dart と同じ口調（タイ語の決まり文句は音のまま）。
String _greeting(_TimeOfDay t) => switch (t) {
      _TimeOfDay.morning => 'サワッディー！',
      _TimeOfDay.noon => '休憩ついでにのぞいてみない？',
      _TimeOfDay.night => 'おつかれ！',
    };

MascotMood _greetingMood(_TimeOfDay t) => switch (t) {
      _TimeOfDay.morning => MascotMood.cheer,
      _TimeOfDay.noon => MascotMood.normal,
      _TimeOfDay.night => MascotMood.happy,
    };

/// 開かなかった回数で変える、呼び戻しのひとこと。
({String line, MascotMood mood}) _comeback(_Ctx c) => switch (c.misses) {
      0 => (line: _greeting(c.time), mood: _greetingMood(c.time)),
      1 => (line: '今日はどんな文かな？', mood: MascotMood.normal),
      2 => (line: 'ちょっとのぞいてみない？', mood: MascotMood.cheer),
      _ => (line: 'ひさしぶり！', mood: MascotMood.surprised),
    };

class _Variant {
  const _Variant(this.label, this.note, this.build);
  final String label;
  final String note;
  final _Notif Function(_Ctx c) build;
}

final _variants = <_Variant>[
  _Variant(
      'いま',
      '現行。スースーなし',
      (c) => const _Notif(
            title: '🇹🇭 $_word ほか$_rest本',
            body: _sentence,
          )),
  _Variant(
      '絵だけ',
      'タイトルはそのまま。絵を足し、訳の代わりに使う場面',
      (c) => _Notif(
            title: '🇹🇭 $_word ほか$_rest本',
            body: _scene,
            mood: _greetingMood(c.time),
          )),
  _Variant(
      'ひとこと',
      'タイトルを短いセリフに。本文は例文だけ',
      (c) => _Notif(
            title: _greeting(c.time),
            body: _scene,
            mood: _greetingMood(c.time),
          )),
  _Variant('呼び戻し', '開かなかった回数で表情とセリフが変わる', (c) {
    final m = _comeback(c);
    return _Notif(
      title: m.line,
      body: _scene,
      mood: m.mood,
    );
  }),
];

class _MockApp extends StatelessWidget {
  const _MockApp();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildAppLightTheme(ThaiFont.sarabun),
      home: const _MockHome(),
    );
  }
}

class _MockHome extends StatefulWidget {
  const _MockHome();

  @override
  State<_MockHome> createState() => _MockHomeState();
}

class _MockHomeState extends State<_MockHome> {
  final _ctx = _Ctx();
  int _selected = 3;
  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('通知にスースーを出す案'),
        actions: [
          TextButton(
            onPressed: () => setState(() => _showAll = !_showAll),
            child: Text(_showAll ? '1つずつ' : '全部並べる'),
          ),
        ],
      ),
      body: Column(
        children: [
          if (!_showAll) _chips(),
          Expanded(child: _lockScreen()),
          _controls(),
        ],
      ),
    );
  }

  Widget _chips() => SizedBox(
        height: 52,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          children: [
            for (var i = 0; i < _variants.length; i++)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: ChoiceChip(
                  label: Text(_variants[i].label),
                  selected: _selected == i,
                  onSelected: (_) => setState(() => _selected = i),
                ),
              ),
          ],
        ),
      );

  Widget _lockScreen() {
    final shown =
        _showAll ? List.generate(_variants.length, (i) => i) : [_selected];
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1B2440), Color(0xFF3A2F4F)],
        ),
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(12, 16, 12, 16),
        children: [
          if (!_showAll)
            Padding(
              padding: const EdgeInsets.only(top: 24, bottom: 32),
              child: Text(_ctx.time.clock,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 72,
                      fontWeight: FontWeight.w300)),
            ),
          for (final i in shown) ...[
            _caption('${_variants[i].label} — ${_variants[i].note}'),
            _notification(_variants[i].build(_ctx)),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }

  Widget _caption(String text) => Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
        child: Text(text,
            style: const TextStyle(color: Colors.white70, fontSize: 12)),
      );

  Widget _notification(_Notif n) {
    final icon = ClipRRect(
      borderRadius: BorderRadius.circular(9),
      child: Image.asset('assets/appicon.png', width: 38, height: 38),
    );
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.82),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          icon,
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(n.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 15)),
                    ),
                    const Text('今',
                        style: TextStyle(color: Colors.black54, fontSize: 12)),
                  ],
                ),
                const SizedBox(height: 2),
                Text(n.body,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 14, height: 1.3)),
              ],
            ),
          ),
          // 添付画像（右の小さい画像）。
          if (n.mood != null) ...[
            const SizedBox(width: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Container(
                width: 52,
                height: 52,
                color: const Color(0xFFE8EEF9),
                child: Image.asset(n.mood!.asset, fit: BoxFit.contain),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _controls() => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SegmentedButton<_TimeOfDay>(
                segments: [
                  for (final t in _TimeOfDay.values)
                    ButtonSegment(value: t, label: Text(t.label)),
                ],
                selected: {_ctx.time},
                onSelectionChanged: (s) => setState(() => _ctx.time = s.first),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Text('開かなかった回数'),
                  Expanded(
                    child: Slider(
                      value: _ctx.misses.toDouble(),
                      max: 3,
                      divisions: 3,
                      label: _ctx.misses >= 3 ? '3回以上' : '${_ctx.misses}回',
                      onChanged: (v) => setState(() => _ctx.misses = v.round()),
                    ),
                  ),
                  SizedBox(
                    width: 56,
                    child: Text(_ctx.misses >= 3 ? '3回以上' : '${_ctx.misses}回',
                        textAlign: TextAlign.right),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
}
