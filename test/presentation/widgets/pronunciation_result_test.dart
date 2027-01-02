// 発音練習の結果画面。録音の代わりに合成したピッチを返し、採点から表示までを通す。

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thai_memo/core/thai_tone_analyzer.dart';
import 'package:thai_memo/data/datasources/local/database_helper.dart';
import 'package:thai_memo/data/models/syllable.dart';
import 'package:thai_memo/data/models/thai_sentence.dart';
import 'package:thai_memo/data/models/word_breakdown.dart';
import 'package:thai_memo/domain/sentence_tone_spans.dart';
import 'package:thai_memo/l10n/app_localizations.dart';
import 'package:thai_memo/presentation/providers/analytics_provider.dart';
import 'package:thai_memo/presentation/providers/pronunciation_provider.dart';
import 'package:thai_memo/presentation/providers/remaining_quota_provider.dart';
import 'package:thai_memo/presentation/providers/review_prompt_provider.dart';
import 'package:thai_memo/presentation/providers/tts_provider.dart';
import 'package:thai_memo/presentation/widgets/pronunciation_practice.dart';
import 'package:thai_memo/presentation/widgets/pronunciation_sheet.dart';
import 'package:thai_memo/services/analytics_service.dart';
import 'package:thai_memo/services/pitch_recorder_service.dart';
import 'package:thai_memo/services/review_prompt_service.dart';
import 'package:thai_memo/services/tts_service.dart';

import '../../helpers/f0_synthesizer.dart';

const _thai = 'ขออีกจานครับ';
final _words = [
  for (final (text, roman) in const [
    ('ขอ', 'khɔ̌ɔ'),
    ('อีก', 'ìik'),
    ('จาน', 'jaan'),
    ('ครับ', 'khráp'),
  ])
    WordBreakdown(
      wordText: text,
      pronunciation: roman,
      meaning: '',
      syllables: [Syllable.fromText(text)],
    ),
];

void main() {
  final l10n = lookupL10n(const Locale('ja'));

  List<Override> overrides(
    Map<int, ThaiTone> substitutions,
    String transcript,
  ) =>
      [
        ttsServiceProvider.overrideWithValue(_SilentTts()),
        effectivePremiumProvider.overrideWithValue(true),
        pronunciationTodayCountProvider.overrideWith((ref) async => 0),
        // 初合格のあとのレビュー依頼は端末の保存と OS ダイアログに触れるので止める。
        reviewPromptServiceProvider.overrideWithValue(_NoReviewPrompt()),
        analyticsServiceProvider.overrideWithValue(_NoopAnalytics()),
        pronunciationControllerProvider.overrideWith(
          (ref, key) => PronunciationController(
            recorder: _Recorder(substitutions, transcript),
            database: _NoopDatabase(),
            analytics: _NoopAnalytics(),
            tts: _SilentTts(),
            sentenceId: key.sentenceId,
            scope: key.scope,
          ),
        ),
      ];

  Future<void> speak(
    WidgetTester tester, {
    Map<int, ThaiTone> substitutions = const {},
    String transcript = _thai,
  }) async {
    await tester.pumpWidget(ProviderScope(
      overrides: overrides(substitutions, transcript),
      child: MaterialApp(
        locale: const Locale('ja'),
        localizationsDelegates: L10n.localizationsDelegates,
        supportedLocales: L10n.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: PronunciationPractice(
              sentenceId: 's',
              scope: 'detail',
              words: _words,
              thaiText: _thai,
            ),
          ),
        ),
      ),
    ));
    final hold = find.text(l10n.pronunciationHoldToSpeak);
    final gesture = await tester.startGesture(tester.getCenter(hold));
    await tester.pump(const Duration(milliseconds: 600));
    await gesture.up();
    await tester
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
    // 初めて合格に届いた回は、称号の演出（2秒）を待ってからレビューを頼む。
    // その待ちを済ませておかないと、テストの終わりにタイマーが残る。
    await tester.pump(const Duration(seconds: 2));
  }

  testWidgets('シートが画面いっぱいに伸びても、×は上端の安全領域にかからない', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(402, 260);
    tester.view.padding = const FakeViewPadding(top: 62);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: overrides(const {}, _thai),
      child: MaterialApp(
        locale: const Locale('ja'),
        localizationsDelegates: L10n.localizationsDelegates,
        supportedLocales: L10n.supportedLocales,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => showPronunciationSheet(
              context,
              ThaiSentence(
                id: 's',
                thaiText: _thai,
                pronunciation: '',
                japaneseTranslation: '',
                wordBreakdowns: _words,
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.byIcon(Icons.close)).dy, greaterThan(62));
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.close), findsNothing);
  });

  testWidgets('全部合っていれば何も開かず、押した語だけ開く', (tester) async {
    await speak(tester);
    expect(find.text(l10n.pronunciationTierNative), findsOneWidget);
    expect(find.text(l10n.pronunciationReference), findsNothing);

    await tester.tap(find.text('จาน'));
    await tester.pumpAndSettle();
    expect(find.text(l10n.pronunciationReference), findsOneWidget);
    expect(find.text('jaan'), findsOneWidget);

    await tester.tap(find.text('จาน'));
    await tester.pumpAndSettle();
    expect(find.text(l10n.pronunciationReference), findsNothing);
  });

  testWidgets('声調を外した語は、比較と直し方が最初から開いている', (tester) async {
    await speak(tester, substitutions: {1: ThaiTone.rising});
    expect(find.text(l10n.pronunciationReference), findsOneWidget);
    expect(find.text('ìik'), findsOneWidget);
    expect(find.text('ìik  ${ThaiTone.low.displayName(l10n)}'), findsOneWidget);
    expect(find.text(l10n.pronunciationSpeechMissing), findsNothing);
  });

  testWidgets('発音だけ通じなかった語は、直し方だけを出して比較は出さない', (tester) async {
    await speak(tester, transcript: 'ขอจานครับ');
    expect(find.text(l10n.pronunciationSpeechMissing), findsOneWidget);
    expect(
      find.text(l10n.pronunciationSegmentFinalK('อีก')),
      findsOneWidget,
    );
    expect(find.text(l10n.pronunciationReference), findsNothing);
  });
}

class _NoReviewPrompt extends Fake implements ReviewPromptService {
  @override
  Future<ReviewPromptOutcome> maybeRequestAfterPronunciationScored({
    required bool firstPass,
  }) async =>
      ReviewPromptOutcome.skippedUnsupportedPlatform;
}

class _Recorder extends Fake implements PitchRecorderService {
  _Recorder(this.substitutions, this.transcript);

  final Map<int, ThaiTone> substitutions;
  final String transcript;

  @override
  Future<bool> hasPermission() async => true;

  @override
  Future<void> start({VoidCallback? onLimit}) async {}

  @override
  Future<PronunciationCapture> stopAndExtract() async {
    final spans = buildSentenceToneSpans(_words, thaiText: _thai);
    return PronunciationCapture(
      f0Hz: synthesizeF0(
        tones: spans.tones,
        shortSyllables: spans.shortSyllables,
        syllablePoints: spans.syllablePoints,
        substitutions: substitutions,
        unvoicedOnsetFrames: 3,
      ),
      transcript: transcript,
      transcriptAvailable: true,
      recognitionStatus: 'ok',
    );
  }

  @override
  Future<void> cancel() async {}

  @override
  Future<void> dispose() async {}
}

class _NoopDatabase extends Fake implements DatabaseHelper {
  @override
  Future<Map<String, dynamic>?> getSpeakerPitchProfile() async => null;

  @override
  Future<double?> getBestPronunciationScore(String sentenceId) async => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

class _SilentTts extends Fake implements TtsService {
  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

class _NoopAnalytics extends Fake implements AnalyticsService {
  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}
