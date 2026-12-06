// =============================================================================
// recognition_notice_mock_app.dart
// 発音練習で子音・母音を判定できなかったときの案内を、シミュレーターで
// 確かめるモック（Firebase なし）。本体と同じ PronunciationPractice を
// 判定結果の状態で描く。
//
//   flutter run -t test/screenshots/recognition_notice_mock_app.dart
//
// 上のボタンで端末（iPhone／Android）・状態・言語を切り替える。
// Android の端末内認識への問い合わせとダウンロードの結果はモックが返す
// （「押すと〜」で選ぶ）。「設定を開く」は本物の処理を呼ぶ。
// =============================================================================

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thai_memo/core/pronunciation/pronunciation_analyzer.dart';
import 'package:thai_memo/core/pronunciation/transcript_match.dart';
import 'package:thai_memo/core/theme/app_theme.dart';
import 'package:thai_memo/data/datasources/local/database_helper.dart';
import 'package:thai_memo/data/models/syllable.dart';
import 'package:thai_memo/data/models/word_breakdown.dart';
import 'package:thai_memo/domain/sentence_tone_spans.dart';
import 'package:thai_memo/l10n/app_localizations.dart';
import 'package:thai_memo/presentation/providers/pronunciation_provider.dart';
import 'package:thai_memo/presentation/providers/remaining_quota_provider.dart';
import 'package:thai_memo/presentation/providers/settings_provider.dart';
import 'package:thai_memo/presentation/providers/tts_provider.dart';
import 'package:thai_memo/presentation/widgets/pronunciation_practice.dart';
import 'package:thai_memo/services/analytics_service.dart';
import 'package:thai_memo/services/speech_capture_service.dart';
import 'package:thai_memo/services/tts_service.dart';

import '../helpers/f0_synthesizer.dart';

void main() => runApp(const _MockApp());

enum _Case {
  iosAuthDenied('iPhone 許可なし', TargetPlatform.iOS, 'auth_denied'),
  iosNoAsset('iPhone 音声入力なし', TargetPlatform.iOS, 'no_on_device_asset'),
  androidDownloadable('Android 入れられる', TargetPlatform.android,
      'no_on_device_asset', 'downloadable'),
  androidPending('Android ダウンロード中', TargetPlatform.android,
      'no_on_device_asset', 'pending'),
  androidUnsupported(
      'Android タイ語非対応', TargetPlatform.android, 'language_unsupported');

  const _Case(this.label, this.platform, this.status, [this.support = '']);
  final String label;
  final TargetPlatform platform;
  final String status;

  /// Android で端末内認識に聞いたときの答え（モックが返す）。
  final String support;
}

/// ダウンロードを押したときにモックが返す結果。
enum _Download { started, success, scheduled, requested, failed }

/// 「ขอบคุณ ครับ」。音節は本体と同じく文字列から声調を解析して作る。
final _words = [
  WordBreakdown(
    wordText: 'ขอบคุณ',
    pronunciation: 'khɔ̀ɔp-khun',
    meaning: 'ありがとう',
    syllables: [Syllable.fromText('ขอบ'), Syllable.fromText('คุณ')],
  ),
  WordBreakdown(
    wordText: 'ครับ',
    pronunciation: 'khráp',
    meaning: '（丁寧）',
    syllables: [Syllable.fromText('ครับ')],
  ),
];
const _thai = 'ขอบคุณครับ';

class _MockApp extends StatefulWidget {
  const _MockApp();

  @override
  State<_MockApp> createState() => _MockAppState();
}

class _MockAppState extends State<_MockApp> {
  _Case _case = _Case.iosAuthDenied;
  Locale _locale = const Locale('ja');
  _Download _download = _Download.started;

  @override
  Widget build(BuildContext context) {
    // StorePlatform.current（文言の出し分け・ボタン）が見る値。
    debugDefaultTargetPlatformOverride = _case.platform;
    final theme = buildAppLightTheme(ThaiFont.sarabun);
    return ProviderScope(
      // 切り替えのたびに作り直す（コントローラの状態を入れ直すため）。
      key: ValueKey('$_case$_locale$_download'),
      overrides: [
        ttsServiceProvider.overrideWithValue(_SilentTts()),
        speechCaptureServiceProvider
            .overrideWithValue(_FakeCapture(_case.support, _download.name)),
        effectivePremiumProvider.overrideWithValue(true),
        pronunciationTodayCountProvider.overrideWith((ref) async => 0),
        pronunciationControllerProvider.overrideWith(
          (ref, key) => _ResultController(key, _case.status),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: _locale,
        localizationsDelegates: L10n.localizationsDelegates,
        supportedLocales: L10n.supportedLocales,
        theme: theme.copyWith(platform: _case.platform),
        home: Scaffold(
          appBar: AppBar(title: const Text('判定できないときの案内')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final c in _Case.values)
                    ChoiceChip(
                      label: Text(c.label),
                      selected: _case == c,
                      onSelected: (_) => setState(() => _case = c),
                    ),
                  if (_case.platform == TargetPlatform.android)
                    for (final d in _Download.values)
                      ChoiceChip(
                        label: Text('押すと ${d.name}'),
                        selected: _download == d,
                        onSelected: (_) => setState(() => _download = d),
                      ),
                  for (final l in const ['ja', 'en', 'ko'])
                    ChoiceChip(
                      label: Text(l),
                      selected: _locale.languageCode == l,
                      onSelected: (_) => setState(() => _locale = Locale(l)),
                    ),
                ],
              ),
              const Divider(height: 32),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: PronunciationPractice(
                    sentenceId: 'mock',
                    words: _words,
                    thaiText: _thai,
                    scope: 'detail',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 録音せず、最初から判定結果の状態にいるコントローラ。
class _ResultController extends PronunciationController {
  _ResultController(PronunciationKey key, String status)
      : super(
          database: DatabaseHelper.instance,
          analytics: _NoopAnalytics(),
          tts: _SilentTts(),
          sentenceId: key.sentenceId,
          scope: key.scope,
        ) {
    final spans = buildSentenceToneSpans(_words, thaiText: _thai);
    // お手本どおりの声の高さを合成して、本物の採点に通す。
    final recognition =
        List.filled(spans.words.length, WordRecognition.unavailable);
    final result = analyzePronunciation(
      f0Hz: synthesizeF0(
        tones: spans.tones,
        shortSyllables: spans.shortSyllables,
        syllablePoints: spans.syllablePoints,
      ),
      tones: spans.tones,
      shortSyllables: spans.shortSyllables,
      syllablePoints: spans.syllablePoints,
      clauseStarts: spans.clauseStarts,
      recognition: recognition,
    );
    state = PronunciationState(
      phase: PronunciationPhase.result,
      result: result,
      recognition: recognition,
      recognitionStatus: status,
    );
  }
}

class _FakeCapture extends SpeechCaptureService {
  _FakeCapture(this.support, this.download);

  final String support;
  final String download;

  @override
  Future<String> recognitionSupport({String localeId = 'th-TH'}) async =>
      support;

  @override
  Future<String> downloadRecognitionModel({String localeId = 'th-TH'}) async =>
      download;
}

class _SilentTts extends _Fake implements TtsService {
  @override
  void dispose() {}
}

class _NoopAnalytics extends _Fake implements AnalyticsService {}

class _Fake {
  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}
