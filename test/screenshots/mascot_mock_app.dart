// =============================================================================
// mascot_mock_app.dart
// マスコット「スースー」を、本物の QuizScreen（まとめクイズ）の正誤の欄に出して
// 確かめるモック。Firebase なし。
//
//   flutter run -t test/screenshots/mascot_mock_app.dart
//   flutter run -t test/screenshots/mascot_mock_app.dart --dart-define=LANG=en
//   --dart-define=CASE=summary で結果画面から始める（correct / incorrect / summary / moods）。
//
// 下の切り替えで、正解（その場に正誤を重ねる欄）・不正解（結果画面）・まとめクイズの
// 結果（押すたびに正解数とスコアの伸びが替わる）・表情の一覧。
// 選び直すと画面を作り直すので、出てくるときの動きをもう一度見られる。
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thai_memo/core/theme/app_theme.dart';
import 'package:thai_memo/data/models/quiz_question.dart';
import 'package:thai_memo/l10n/app_localizations.dart';
import 'package:thai_memo/presentation/providers/analytics_provider.dart';
import 'package:thai_memo/presentation/providers/auth_provider.dart';
import 'package:thai_memo/presentation/providers/quiz_provider.dart';
import 'package:thai_memo/presentation/providers/remaining_quota_provider.dart';
import 'package:thai_memo/presentation/providers/review_prompt_provider.dart';
import 'package:thai_memo/presentation/providers/settings_provider.dart';
import 'package:thai_memo/presentation/providers/tts_provider.dart';
import 'package:thai_memo/presentation/providers/vocab_stats_provider.dart';
import 'package:thai_memo/presentation/screens/quiz_screen.dart';
import 'package:thai_memo/presentation/widgets/mascot.dart';
import 'package:thai_memo/services/analytics_service.dart';
import 'package:thai_memo/services/review_prompt_service.dart';
import 'package:thai_memo/services/tts_service.dart';

import 'store_mock_data.dart';

const _lang = String.fromEnvironment('LANG', defaultValue: 'ja');

void main() => runApp(const _MockApp());

enum _Case { correct, incorrect, summary, moods }

/// 結果を押すたびに回す（5問中の正解数, スコアの伸び）。
const _summaryCases = [(5, 12), (4, 3), (5, 0), (3, 0), (1, 0)];
const _vocabAfter = 642;

class _MockApp extends StatelessWidget {
  const _MockApp();

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: const Locale(_lang),
        localizationsDelegates: L10n.localizationsDelegates,
        supportedLocales: L10n.supportedLocales,
        theme: buildAppLightTheme(ThaiFont.sarabun),
        home: const _Home(),
      );
}

class _Home extends StatefulWidget {
  const _Home();

  @override
  State<_Home> createState() => _HomeState();
}

class _HomeState extends State<_Home> {
  _Case _case = _Case.values.firstWhere(
    (c) => c.name == const String.fromEnvironment('CASE'),
    orElse: () => _Case.correct,
  );
  int _round = 0;
  int _summaryStep = 0;

  @override
  void initState() {
    super.initState();
    _seedScoreBefore();
  }

  /// 結果画面はセット開始時に控えたスコアと今のスコアの差を出す。その控えを置く。
  void _seedScoreBefore() {
    final (_, gain) = _summaryCases[_summaryStep % _summaryCases.length];
    SharedPreferences.setMockInitialValues(
        {'summary_quiz_vocab_before': _vocabAfter - gain});
  }

  void _select(_Case c) => setState(() {
        if (c == _Case.summary && _case == _Case.summary) _summaryStep++;
        _case = c;
        _round++;
        _seedScoreBefore();
      });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: switch (_case) {
        _Case.moods => _Moods(key: ValueKey(_round)),
        _Case.summary => _QuizCase(
            key: ValueKey(_round),
            isCorrect: true,
            summary: _summaryCases[_summaryStep % _summaryCases.length],
          ),
        _ => _QuizCase(
            key: ValueKey(_round),
            isCorrect: _case == _Case.correct,
          ),
      },
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: SegmentedButton<_Case>(
            segments: [
              const ButtonSegment(value: _Case.correct, label: Text('正解')),
              const ButtonSegment(value: _Case.incorrect, label: Text('不正解')),
              ButtonSegment(
                value: _Case.summary,
                label: Text(_summaryLabel(
                    _summaryCases[_summaryStep % _summaryCases.length])),
              ),
              const ButtonSegment(value: _Case.moods, label: Text('表情')),
            ],
            selected: {_case},
            showSelectedIcon: false,
            // 同じものを押しても出し直せるよう、空の選択も受けて作り直す。
            emptySelectionAllowed: true,
            onSelectionChanged: (s) => _select(s.isEmpty ? _case : s.first),
          ),
        ),
      ),
    );
  }
}

/// まとめクイズの3問目に答えた直後。正解はその場に正誤の欄を重ね、
/// 不正解は結果画面へ（QuizScreen._buildShowResultState と同じ分かれ方）。
class _QuizCase extends StatelessWidget {
  const _QuizCase({
    super.key,
    required this.isCorrect,
    this.summary,
  });

  final bool isCorrect;

  /// 指定するとまとめクイズを終えた結果画面（5問中の正解数, スコアの伸び）。
  final (int, int)? summary;

  @override
  Widget build(BuildContext context) {
    final quiz = QuizQuestion.fromJson(storeQuizJson(_lang));
    final correctIndex = quiz.choices.indexOf(quiz.correctAnswer);
    final selected = isCorrect ? correctIndex : (correctIndex + 1) % 4;
    return ProviderScope(
      overrides: [
        analyticsServiceProvider.overrideWithValue(_NoopAnalytics()),
        reviewPromptServiceProvider.overrideWithValue(_NoopReviewPrompt()),
        quizStatsProvider.overrideWith((ref) async => const QuizStatsData()),
        ttsServiceProvider.overrideWithValue(_SilentTtsService()),
        authControllerProvider.overrideWith((ref) => _StubAuthController()),
        effectivePremiumProvider.overrideWithValue(true),
        planStatusProvider
            .overrideWithValue(const AsyncValue.data(PlanStatus.premium)),
        vocabStatsProvider.overrideWith(
          (ref) => Stream.value(const VocabStats(estimatedVocab: _vocabAfter)),
        ),
        quizControllerProvider.overrideWith(
          (ref) => _StubQuizController(
            summary != null
                // 本物と同じく、最後の問題の答え合わせから結果画面へ移す
                // （クラッカーは結果画面に切り替わった瞬間に鳴る）。
                ? QuizShowResult(
                    List.filled(5, quiz),
                    4,
                    List.generate(5, (i) => i < summary!.$1),
                    correctIndex,
                    summary!.$1 == 5,
                  )
                : QuizShowResult(
                    List.filled(5, quiz),
                    2,
                    [true, true, isCorrect],
                    selected,
                    isCorrect,
                  ),
            then: summary == null
                ? null
                : QuizSummary(
                    List.filled(5, quiz),
                    List.generate(5, (i) => i < summary!.$1),
                    summary!.$1,
                    const {},
                  ),
          ),
        ),
      ],
      child: QuizScreen(
        title: L10n.of(context).learnSummaryQuizTitle,
        // 結果画面のスコアの欄（とスースーのスコアのセリフ）を出す。
        showVocabScoreTransition: summary != null,
      ),
    );
  }
}

/// 表情5種。タップでその表情の動きをもう一度流す。
class _Moods extends StatefulWidget {
  const _Moods({super.key});

  @override
  State<_Moods> createState() => _MoodsState();
}

class _MoodsState extends State<_Moods> {
  final _rounds = {for (final m in MascotMood.values) m: 0};

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Wrap(
          spacing: 16,
          runSpacing: 16,
          alignment: WrapAlignment.center,
          children: [
            for (final mood in MascotMood.values)
              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => setState(() => _rounds[mood] = _rounds[mood]! + 1),
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    children: [
                      Mascot(
                        key: ValueKey('${mood.name}_${_rounds[mood]}'),
                        mood: mood,
                        size: 96,
                      ),
                      const SizedBox(height: 4),
                      Text(mood.name),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _StubAuthController extends StateNotifier<AuthState>
    implements AuthController {
  _StubAuthController() : super(const AuthState(isLinked: true));

  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

class _StubQuizController extends StateNotifier<QuizState>
    implements QuizController {
  _StubQuizController(super.state, {QuizState? then}) {
    if (then != null) {
      Future<void>.delayed(const Duration(milliseconds: 400), () {
        if (mounted) state = then;
      });
    }
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

class _SilentTtsService extends Fake implements TtsService {
  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();

  @override
  void dispose() {}
}

class _NoopAnalytics extends Fake implements AnalyticsService {
  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

class Fake {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

String _summaryLabel((int, int) c) =>
    c.$2 > 0 ? '結果${c.$1}/5 +${c.$2}' : '結果${c.$1}/5';

class _NoopReviewPrompt implements ReviewPromptService {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      Future<ReviewPromptOutcome>.value(ReviewPromptOutcome.values.first);
}
