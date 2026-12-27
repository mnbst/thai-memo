// =============================================================================
// pronunciation_result_mock_app.dart
// 発音採点の結果画面を、Firebase なしでシミュレーターに出す見た目確認用のモック。
// 中身は本体と同じ PronunciationPractice。
//
//   flutter run -t test/screenshots/pronunciation_result_mock_app.dart
//
// 上のボタンで点数・例文・外し方・言語を切り替える。
// 録音はせず、合成した声の高さを本物の採点に通す。点数だけは切替の値に差し替える。
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thai_memo/core/pronunciation/pronunciation_analyzer.dart';
import 'package:thai_memo/core/pronunciation/pronunciation_scorer.dart';
import 'package:thai_memo/core/pronunciation/transcript_match.dart';
import 'package:thai_memo/core/pronunciation/word_verdict.dart';
import 'package:thai_memo/core/thai_tone_analyzer.dart';
import 'package:thai_memo/core/theme/app_colors.dart';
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
import 'package:thai_memo/services/tts_service.dart';

import '../helpers/f0_synthesizer.dart';

void main() => runApp(const _MockApp());

WordBreakdown _word(String text, String roman, String meaning,
        [List<String>? syllables]) =>
    WordBreakdown(
      wordText: text,
      pronunciation: roman,
      meaning: meaning,
      syllables: [
        for (final s in syllables ?? [text]) Syllable.fromText(s)
      ],
    );

/// 例文。missed は、わざと別の声調で言ったことにする音節。
enum _Sentence {
  short('短い文', 'ขออีกจานครับ', 'もう一皿お願いします。', 1, 1),
  long('長い文', 'ร้านนี้อร่อยมากเลยนะ', 'このお店、本当においしいね。', 3, 2);

  const _Sentence(this.label, this.thai, this.ja, this.missed, this.missedWord);
  final String label;
  final String thai;
  final String ja;
  final int missed;

  /// missed を含む語。発音ずれでは、この語が通じなかったことにする。
  final int missedWord;

  List<WordBreakdown> get words => switch (this) {
        short => [
            _word('ขอ', 'khɔ̌ɔ', '〜を求める'),
            _word('อีก', 'ìik', 'もう〜'),
            _word('จาน', 'jaan', '皿'),
            _word('ครับ', 'khráp', 'です・ます'),
          ],
        long => [
            _word('ร้าน', 'ráan', '店'),
            _word('นี้', 'níi', 'この'),
            _word('อร่อย', 'à-rɔ̀i', 'おいしい', ['อ', 'ร่อย']),
            _word('มาก', 'mâak', 'とても'),
            _word('เลย', 'ləəi', '本当に'),
            _word('นะ', 'ná', '〜ね'),
          ],
      };
}

/// どこを外したことにするか。
enum _Miss {
  tone('声調ずれ'),
  speech('発音ずれ'),
  both('両方');

  const _Miss(this.label);
  final String label;
}

const _scores = [96, 84, 72];
const PronunciationKey _key = (sentenceId: 'mock', scope: 'detail');

class _MockApp extends StatefulWidget {
  const _MockApp();

  @override
  State<_MockApp> createState() => _MockAppState();
}

class _MockAppState extends State<_MockApp> {
  String _lang = 'ja';
  int _score = _scores.first;
  _Sentence _sentence = _Sentence.short;
  _Miss _miss = _Miss.tone;

  @override
  Widget build(BuildContext context) {
    final words = _sentence.words;
    return ProviderScope(
      // 切り替えのたびに作り直す（結果を入れ直し、演出を頭から流すため）。
      key: ValueKey('$_score$_sentence$_miss$_lang'),
      overrides: [
        ttsServiceProvider.overrideWithValue(_SilentTts()),
        effectivePremiumProvider.overrideWithValue(true),
        pronunciationTodayCountProvider.overrideWith((ref) async => 0),
        pronunciationControllerProvider.overrideWith(
          (ref, key) => _ResultController(key, _sentence, _score, _miss),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: Locale(_lang),
        localizationsDelegates: L10n.localizationsDelegates,
        supportedLocales: L10n.supportedLocales,
        theme: buildAppLightTheme(ThaiFont.sarabun),
        home: Scaffold(
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Wrap(
                  spacing: 6,
                  children: [
                    for (final s in _scores)
                      ChoiceChip(
                        label: Text('$s点'),
                        selected: _score == s,
                        onSelected: (_) => setState(() => _score = s),
                      ),
                    for (final s in _Sentence.values)
                      ChoiceChip(
                        label: Text(s.label),
                        selected: _sentence == s,
                        onSelected: (_) => setState(() => _sentence = s),
                      ),
                    for (final m in _Miss.values)
                      ChoiceChip(
                        label: Text(m.label),
                        selected: _miss == m,
                        onSelected: (_) => setState(() => _miss = m),
                      ),
                    for (final l in const ['ja', 'en', 'ko'])
                      ChoiceChip(
                        label: Text(l),
                        selected: _lang == l,
                        onSelected: (_) => setState(() => _lang = l),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                _SentenceCard(_sentence),
                const SizedBox(height: 20),
                PronunciationPractice(
                  sentenceId: _key.sentenceId,
                  scope: _key.scope,
                  words: words,
                  thaiText: _sentence.thai,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SentenceCard extends StatelessWidget {
  const _SentenceCard(this.sentence);

  final _Sentence sentence;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.indigo,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            sentence.thai,
            style: text.headlineSmall?.copyWith(color: AppColors.paper),
          ),
          const SizedBox(height: 6),
          Text(
            sentence.ja,
            style: text.bodyMedium?.copyWith(color: AppColors.paper),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 差し込み
// ---------------------------------------------------------------------------

/// 最初に開いておく「次に直す語」。選び方は本番の _ScoreHeader と同じで、
/// 「ずれている」を優先し、無ければ「惜しい」。全部合っていれば null。
int? _focusWord(
  PronunciationResult result,
  SentenceToneSpans spans,
  List<WordRecognition> recognition,
) {
  final verdicts = [
    for (var i = 0; i < spans.words.length; i++)
      combinedWordVerdict(
        toneVerdictOfWord(
          result.syllables
              .where((s) => spans.words[i].contains(s.syllableIndex)),
        ),
        recognition[i],
      ),
  ];
  for (final v in const [ToneVerdict.wrong, ToneVerdict.close]) {
    if (verdicts.contains(v)) return verdicts.indexOf(v);
  }
  return null;
}

/// 録音せず、最初から判定結果の状態にいるコントローラ。
class _ResultController extends PronunciationController {
  _ResultController(
      PronunciationKey key, _Sentence sentence, int score, _Miss miss)
      : super(
          database: DatabaseHelper.instance,
          analytics: _NoopAnalytics(),
          tts: _SilentTts(),
          sentenceId: key.sentenceId,
          scope: key.scope,
        ) {
    final spans =
        buildSentenceToneSpans(sentence.words, thaiText: sentence.thai);
    final recognition =
        List.filled(spans.words.length, WordRecognition.recognized);
    if (miss != _Miss.tone) {
      recognition[sentence.missedWord] = WordRecognition.missing;
    }
    final result = analyzePronunciation(
      f0Hz: synthesizeF0(
        tones: spans.tones,
        shortSyllables: spans.shortSyllables,
        syllablePoints: spans.syllablePoints,
        substitutions: {
          if (miss != _Miss.speech) sentence.missed: ThaiTone.rising,
        },
        unvoicedOnsetFrames: 3,
      ),
      tones: spans.tones,
      shortSyllables: spans.shortSyllables,
      syllablePoints: spans.syllablePoints,
      clauseStarts: spans.clauseStarts,
      recognition: recognition,
    );
    state = PronunciationState(
      phase: PronunciationPhase.result,
      result: PronunciationResult(
        syllables: result.syllables,
        overallScore: score.toDouble(),
        failure: result.failure,
      ),
      recognition: recognition,
      recognitionStatus: 'ok',
      selectedWordIndex: _focusWord(result, spans, recognition),
    );
  }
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
