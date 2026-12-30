// =============================================================================
// first_run_flow_mock_app.dart
// 初回ユーザーの動線を、最初から通しで触れるモック。Firebase なし。
//   ヒアリング → 使い方 → 1例文 → 確認クイズ → まとめクイズ（単語1問＋コツ1問）
//   → ペイウォール → 通知の案内 → 2セット目（2例文、綴り問題あり）
// 画面と文言は本物（InterviewScreen / QuickGuideScreen / TodayScreen / QuizScreen /
// PaywallScreen）を使い、データだけ差し替える。
// 語彙テストの出題・階段・採点は本番と同じ式を手元で動かす。まとめクイズでの
// スコアの伸びは見せかけの値。
// 保存はメモリ上だけで、起動し直すと最初に戻る。
//
//   scripts/run_mock.sh test/screenshots/first_run_flow_mock_app.dart
//   （保存するたびにホットリロードされる）
//   START= で途中から始める: guide（使い方）/ vocab（語彙テスト）/ learn（例文）/
//   set2（2セット目）/ confirm・confirm-wrong（確認クイズに正解・不正解した結果）/
//   paywall（--dart-define）。
//   PAYWALL_SET=1 で、ペイウォールを1セット目のまとめクイズのあとに出す（既定）。2 は語彙テスト100語超の人の順。
//   「最初からもう一度」はいつもヒアリングへ戻る。
// =============================================================================

import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thai_memo/core/config/app_config.dart';
import 'package:thai_memo/core/constants/tips_quiz.dart';
import 'package:thai_memo/core/theme/app_theme.dart';
import 'package:thai_memo/data/datasources/backend_api_service.dart';
import 'package:thai_memo/data/datasources/local/database_helper.dart';
import 'package:thai_memo/data/models/quiz_question.dart';
import 'package:thai_memo/data/models/thai_sentence.dart';
import 'package:thai_memo/data/models/vocab_test_step.dart';
import 'package:thai_memo/l10n/app_localizations.dart';
import 'package:thai_memo/presentation/providers/analytics_provider.dart';
import 'package:thai_memo/presentation/providers/auth_provider.dart';
import 'package:thai_memo/presentation/providers/daily_set_provider.dart';
import 'package:thai_memo/presentation/providers/loading_hold_provider.dart';
import 'package:thai_memo/presentation/providers/quiz_provider.dart';
import 'package:thai_memo/presentation/providers/remaining_quota_provider.dart';
import 'package:thai_memo/presentation/providers/review_prompt_provider.dart';
import 'package:thai_memo/presentation/providers/sentence_provider.dart';
import 'package:thai_memo/presentation/providers/settings_provider.dart';
import 'package:thai_memo/presentation/providers/streak_provider.dart';
import 'package:thai_memo/presentation/providers/subscription_provider.dart';
import 'package:thai_memo/presentation/providers/tts_provider.dart';
import 'package:thai_memo/presentation/providers/vocab_stats_provider.dart';
import 'package:thai_memo/presentation/screens/interview_screen.dart';
import 'package:thai_memo/presentation/screens/paywall_screen.dart';
import 'package:thai_memo/presentation/screens/quick_guide_screen.dart';
import 'package:thai_memo/presentation/screens/quiz_screen.dart';
import 'package:thai_memo/presentation/screens/today_screen.dart';
import 'package:thai_memo/presentation/screens/vocab_test_screen.dart';
import 'package:thai_memo/presentation/widgets/first_set_cycle_bar.dart';
import 'package:thai_memo/presentation/widgets/first_set_steps.dart';
import 'package:thai_memo/presentation/widgets/learning_app_bar.dart';
import 'package:thai_memo/presentation/widgets/notification_coach_dialog.dart';
import 'package:thai_memo/presentation/widgets/streak_widgets.dart';
import 'package:thai_memo/services/analytics_service.dart';
import 'package:thai_memo/services/daily_sentence_service.dart';
import 'package:thai_memo/services/purchase_service.dart';
import 'package:thai_memo/services/review_prompt_service.dart';
import 'package:thai_memo/services/sentence_audio_cache.dart';
import 'package:thai_memo/services/tts_service.dart';

import 'vocab_test_mock_items.dart';

const _start = String.fromEnvironment('START', defaultValue: 'interview');

// ペイウォールを出すセット（1 か 2）。
const _paywallSet = int.fromEnvironment('PAYWALL_SET', defaultValue: 1);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // 実機の保存領域（入っているアプリの設定・進み具合）に触れない。
  // ignore: invalid_use_of_visible_for_testing_member
  SharedPreferences.setMockInitialValues({});
  runApp(const _MockApp());
}

// ---------------------------------------------------------------------------
// 見本データ（ホットリロードで反映されるよう、final でなく getter で持つ）
// ---------------------------------------------------------------------------

Map<String, dynamic> _w(String word, String pron, String meaning, String role,
        [String notes = '']) =>
    {
      'word': word,
      'pronunciation': pron,
      'syllables': [word],
      'meaning': meaning,
      'grammatical_role': role,
      'notes': notes,
    };

ThaiSentence _sentence(
  String id, {
  required String thai,
  required String pron,
  required String ja,
  required String keyWord,
  required List<Map<String, dynamic>> words,
  required String usage,
}) =>
    DailySentenceService.toSentence(id, {
      'thai_text': thai,
      'pronunciation': pron,
      'japanese_translation': ja,
      'word_breakdown': words,
      'context': {
        'topic': '食べ物・料理',
        'style': '日常の口語',
        'emotion': '自然・ふつう',
        'usage_scenarios': usage,
        'cultural_notes': '',
      },
      'key_word': keyWord,
      'generation_tier': 'free',
      'lang': 'ja',
      'created_at': '2026-12-16T09:41:00+09:00',
    });

ThaiSentence get _s1 => _sentence(
      'mock-1',
      thai: 'อาหารอร่อยมาก',
      pron: 'aa-hǎan à-rɔ̀i mâak',
      ja: '料理がとてもおいしいです。',
      keyWord: 'อร่อย',
      words: [
        _w('อาหาร', 'aa-hǎan', '料理', '名詞'),
        _w('อร่อย', 'à-rɔ̀i', 'おいしい', '形容詞', '食べ物の味をほめる基本の言葉。'),
        _w('มาก', 'mâak', 'とても', '副詞'),
      ],
      usage: '食堂や屋台で、料理の感想を伝えるとき。',
    );

ThaiSentence get _s2 => _sentence(
      'mock-2',
      thai: 'ขอน้ำหน่อยครับ',
      pron: 'khɔ̌ɔ náam nɔ̀i khráp',
      ja: 'お水をください。',
      keyWord: 'น้ำ',
      words: [
        _w('ขอ', 'khɔ̌ɔ', '〜をください', '動詞'),
        _w('น้ำ', 'náam', '水', '名詞', '飲み水のほか、液体全般にも使う。'),
        _w('หน่อย', 'nɔ̀i', 'ちょっと（やわらげる）', '副詞'),
        _w('ครับ', 'khráp', '〜です（男性の丁寧語）', '文末詞'),
      ],
      usage: '食堂で水を頼むとき。',
    );

ThaiSentence get _s3 => _sentence(
      'mock-3',
      thai: 'ร้านนี้ไม่แพง',
      pron: 'ráan níi mâi phɛɛng',
      ja: 'このお店は高くないです。',
      keyWord: 'แพง',
      words: [
        _w('ร้าน', 'ráan', '店', '名詞'),
        _w('นี้', 'níi', 'この', '限定詞'),
        _w('ไม่', 'mâi', '〜ない', '副詞'),
        _w('แพง', 'phɛɛng', '（値段が）高い', '形容詞', '値段が高いことを表す。背や山の高さには使わない。'),
      ],
      usage: '友達に手ごろな店をすすめるとき。',
    );

/// 確認クイズ（意味4択）。
QuizQuestion _meaning(
  ThaiSentence s,
  String word,
  String pron,
  String meaning,
  List<String> choices,
  String explanation,
) =>
    QuizQuestion(
      sentenceId: s.id!,
      thaiText: s.thaiText,
      blankText: s.thaiText.replaceFirst(word, '___'),
      correctAnswer: word,
      correctAnswerMeaning: meaning,
      choices: choices,
      pronunciation: pron,
      explanation: explanation,
      japaneseTranslation: s.japaneseTranslation,
      sentencePronunciation: s.pronunciation,
      sentenceDetail: s,
      quizFormat: QuizQuestion.meaningChoiceFormat,
    );

Map<String, QuizQuestion> get _confirmations => {
      'mock-1': _meaning(_s1, 'อร่อย', 'à-rɔ̀i', 'おいしい',
          const ['とても', 'おいしい', '料理', '高い'], '食べ物や飲み物の味をほめるときの、いちばん基本の言葉です。'),
      'mock-2': _meaning(_s2, 'น้ำ', 'náam', '水',
          const ['水', '店', 'ちょっと', 'この'], '飲み水を指します。「ขอ＋もの」で「〜をください」と頼めます。'),
      'mock-3': _meaning(
          _s3,
          'แพง',
          'phɛɛng',
          '（値段が）高い',
          const ['おいしい', 'この', '（値段が）高い', '〜ない'],
          '値段が高いことを表します。ไม่แพง で「高くない」です。'),
    };

/// 1セット目のまとめクイズ。綴りは問わず、読んだ例文の穴埋めにする。
List<QuizQuestion> get _summary1 => [
      QuizQuestion(
        sentenceId: 'mock-1',
        thaiText: _s1.thaiText,
        blankText: 'อาหาร___มาก',
        correctAnswer: 'อร่อย',
        correctAnswerMeaning: 'おいしい',
        choices: const ['น้ำ', 'อร่อย', 'ร้าน', 'ขอ'],
        choicePronunciations: const ['náam', 'à-rɔ̀i', 'ráan', 'khɔ̌ɔ'],
        pronunciation: 'à-rɔ̀i',
        explanation: '「料理」と「とても」の間に入り、味をほめる言葉です。',
        japaneseTranslation: _s1.japaneseTranslation,
        sentencePronunciation: _s1.pronunciation,
        blankSentencePronunciation: 'aa-hǎan ___ mâak',
        sentenceDetail: _s1,
      ),
    ];

/// 2セット目のまとめクイズ。ここから綴り問題を混ぜる。
List<QuizQuestion> get _summary2 => [
      QuizQuestion(
        sentenceId: 'mock-2',
        thaiText: _s2.thaiText,
        blankText: 'ขอ___หน่อยครับ',
        correctAnswer: 'น้ำ',
        correctAnswerMeaning: '水',
        choices: const ['แพง', 'อร่อย', 'น้ำ', 'มาก'],
        choicePronunciations: const ['phɛɛng', 'à-rɔ̀i', 'náam', 'mâak'],
        pronunciation: 'náam',
        explanation: 'ขอ の後ろには、頼みたいものが入ります。',
        japaneseTranslation: _s2.japaneseTranslation,
        sentencePronunciation: _s2.pronunciation,
        blankSentencePronunciation: 'khɔ̌ɔ ___ nɔ̀i khráp',
        sentenceDetail: _s2,
      ),
      QuizQuestion(
        sentenceId: 'mock-3',
        thaiText: _s3.thaiText,
        blankText: 'ร้านนี้ไม่___',
        correctAnswer: 'แพง',
        correctAnswerMeaning: '（値段が）高い',
        choices: const ['แพน', 'แพง', 'แบง', 'พแง'],
        pronunciation: 'phɛɛng',
        explanation: '値段が高いことを表します。',
        japaneseTranslation: _s3.japaneseTranslation,
        sentencePronunciation: _s3.pronunciation,
        sentenceDetail: _s3,
        quizFormat: QuizQuestion.spellingChoiceFormat,
      ),
    ];

// ---------------------------------------------------------------------------
// アプリ
// ---------------------------------------------------------------------------

final _vocabProvider = StateProvider<int>((ref) => 0);

class _MockApp extends StatefulWidget {
  const _MockApp();

  @override
  State<_MockApp> createState() => _MockAppState();
}

class _MockAppState extends State<_MockApp> {
  int _run = 0;

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      key: ValueKey(_run),
      overrides: [
        analyticsServiceProvider.overrideWithValue(_NoopAnalytics()),
        ttsServiceProvider.overrideWithValue(_DeviceTts()),
        reviewPromptServiceProvider.overrideWithValue(_NoopReviewPrompt()),
        authControllerProvider.overrideWith((ref) => _StubAuth()),
        effectivePremiumProvider.overrideWithValue(false),
        planStatusProvider
            .overrideWithValue(const AsyncValue.data(PlanStatus.free)),
        userDocSnapshotProvider.overrideWith((ref) => Stream.value(
            const UserDocSnapshot(data: null, isFromCache: false))),
        generationParamsProvider.overrideWithValue(const {}),
        quizStatsProvider.overrideWith((ref) async => const QuizStatsData()),
        vocabStatsProvider.overrideWith((ref) => Stream.value(
            VocabStats(estimatedVocab: ref.watch(_vocabProvider)))),
        sentenceControllerProvider.overrideWith((ref) => _StubSentence()),
        // 端末に残った学習記録を読まず、毎回「0日」で始める。1問答えたら
        // 1日になる条件は本番（streak_provider.dart）と同じ。
        streakProvider.overrideWith((ref) {
          final controller = StreakController(
            _MemoryStreakDb(),
            onExtended: () =>
                ref.read(streakCelebrationProvider.notifier).state++,
          );
          ref.listen<QuizState>(quizControllerProvider, (prev, next) {
            final answered =
                (next is QuizShowResult && prev is! QuizShowResult) ||
                    (next is QuizSummary && prev is QuizAnswering);
            if (answered) controller.markToday();
          });
          return controller;
        }),
        dailySetProvider.overrideWith((ref) => _StubDailySet()),
        quizControllerProvider.overrideWith((ref) => _StubQuiz()),
        subscriptionControllerProvider.overrideWith((ref) => _StubStore()),
        firstSentenceIdProvider
            .overrideWith((ref) => FirstSentenceIdController.fixed('mock-1')),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: const Locale('ja'),
        localizationsDelegates: L10n.localizationsDelegates,
        supportedLocales: L10n.supportedLocales,
        theme: buildAppLightTheme(ThaiFont.sarabun),
        home: _Flow(
          start: _run == 0 ? _start : 'interview',
          onRestart: () => setState(() => _run++),
        ),
      ),
    );
  }
}

enum _Stage { interview, guide, sentence, confirm, summary, done }

class _Flow extends ConsumerStatefulWidget {
  const _Flow({required this.start, required this.onRestart});

  final String start;

  final VoidCallback onRestart;

  @override
  ConsumerState<_Flow> createState() => _FlowState();
}

class _FlowState extends ConsumerState<_Flow> {
  _Stage _stage = _Stage.interview;
  bool _beginner = true;

  /// 何セット目か（1 / 2）と、そのセットの何本目か。
  int _set = 1;
  int _index = 0;
  bool _busy = false;

  List<ThaiSentence> get _sentences => _set == 1 ? [_s1] : [_s2, _s3];
  ThaiSentence get _current => _sentences[_index];
  bool get _isLast => _index == _sentences.length - 1;

  _StubQuiz get _quiz => ref.read(quizControllerProvider.notifier) as _StubQuiz;

  @override
  void initState() {
    super.initState();
    final start = widget.start;
    if (start == 'learn' || start == 'set2') {
      _stage = _Stage.sentence;
      WidgetsBinding.instance
          .addPostFrameCallback((_) => _openSet(start == 'set2' ? 2 : 1));
    } else if (start == 'confirm' || start == 'confirm-wrong') {
      // 1例文目の確認クイズに答えたところ（結果画面）から始める。
      _stage = _Stage.sentence;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        await _openSet(1);
        if (!mounted) return;
        _startConfirm();
        // 問題の画面が出そろってから答える（すぐだと選択が捨てられることがある）。
        await Future<void>.delayed(const Duration(milliseconds: 1200));
        if (!mounted) return;
        final q = _confirmations[_current.id]!;
        final right = q.choices.indexOf(q.correctChoice);
        await _quiz.answerQuestion(
            start == 'confirm' ? right : (right + 1) % q.choices.length);
      });
    } else if (start == 'guide') {
      _stage = _Stage.guide;
    } else if (start == 'vocab') {
      _stage = _Stage.guide;
      _beginner = false;
      WidgetsBinding.instance.addPostFrameCallback((_) => _openVocabTest());
    } else if (start == 'paywall') {
      _stage = _Stage.done;
      _set = _paywallSet;
      WidgetsBinding.instance.addPostFrameCallback((_) => _afterSummary());
    }
  }

  Future<void> _afterInterview() async {
    final prefs = await SharedPreferences.getInstance();
    final level = prefs.getString('${AppConfig.prefKeyInterviewPrefix}level');
    if (!mounted) return;
    setState(() {
      _beginner = level == null || level == 'none';
      _stage = _Stage.guide;
    });
  }

  /// 語彙テスト。本番と同じく使い方の上に重ね、閉じたら1セット目へ進む。
  Future<void> _openVocabTest() async {
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (context) => VocabTestScreen(
        source: 'mock',
        api: _StubVocabTestApi(),
        onFinished: (vocab) {
          // 無料の語彙スコアは100で止まる。
          ref.read(_vocabProvider.notifier).state = min(vocab ?? 0, 100);
          Navigator.pop(context);
        },
      ),
    ));
    if (mounted) await _openSet(1);
  }

  /// まとめクイズでのスコアの伸び（仮の値。無料の上限100で止める）。
  int _gain = 4;

  void _raiseScore() {
    final score = ref.read(_vocabProvider);
    final next = min(score + (_set == 1 ? 2 : 4), 100);
    _gain = next - score;
    ref.read(_vocabProvider.notifier).state = next;
  }

  /// セットを読み込む。本番と同じく読み込み中は Tips を出す。
  Future<void> _openSet(int set) async {
    setState(() {
      _set = set;
      _index = 0;
      _stage = _Stage.sentence;
    });
    // 登録のお願いは、1セット終えたあとから出す。
    (ref.read(authControllerProvider.notifier) as _StubAuth)
        .setLinked(set == 1);
    final sentence =
        ref.read(sentenceControllerProvider.notifier) as _StubSentence;
    sentence.show(const SentenceStateLoading());
    _syncSet();
    await Future<void>.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    sentence.show(SentenceStateSuccess(_current, generated: true));
  }

  void _syncSet() =>
      (ref.read(dailySetProvider.notifier) as _StubDailySet).show(DailySetState(
          setId: _set == 1
              ? 'mock-set-1${DailySetState.firstSetIdSuffix}'
              : 'mock-set-2',
          sentences: _sentences,
          index: _index));

  void _startConfirm() {
    _quiz.startLearning(_confirmations[_current.id]!);
    setState(() => _stage = _Stage.confirm);
  }

  Future<void> _afterConfirm() async {
    if (!_isLast) {
      setState(() {
        _index++;
        _stage = _Stage.sentence;
      });
      _syncSet();
      (ref.read(sentenceControllerProvider.notifier) as _StubSentence)
          .show(SentenceStateSuccess(_current));
      return;
    }
    setState(() => _stage = _Stage.summary);
    final base = _set == 1 ? _summary1 : _summary2;
    await _quiz.startSummary(
      () => TipQuizPicker.fill(base, base.length + 1),
      onFinished: _raiseScore,
    );
  }

  Future<void> _afterSummary() async {
    if (_busy) return;
    _busy = true;
    try {
      if (_set != _paywallSet) {
        if (_set == 1) {
          await _openSet(2);
        } else {
          setState(() => _stage = _Stage.done);
        }
        return;
      }
      await Navigator.of(context).push(MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => PaywallScreen(
            source: 'mock',
            lead: _gain > 0
                ? L10n.of(context).paywallLeadScoreUp(_gain)
                : L10n.of(context).paywallLeadSetsLeft(3 - _set)),
      ));
      if (!mounted) return;
      await showNotificationCoachDialog(context);
      if (!mounted) return;
      if (_set == 1) {
        await _openSet(2);
      } else {
        setState(() => _stage = _Stage.done);
      }
    } finally {
      _busy = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    // 読み込み中（Tips を出している間）は、現在地を隠す。
    final sentenceState = ref.watch(sentenceControllerProvider);
    final hold = ref.watch(tipsHoldProvider);
    final sentenceVisible = sentenceState is SentenceStateSuccess &&
        hold != null &&
        !hold.holdsSentence(sentenceState.sentence.id);
    final summaryLoading = summaryQuizTipsShowing(
        ref.watch(tipsHoldProvider), ref.watch(quizControllerProvider));
    return switch (_stage) {
      _Stage.interview => InterviewScreen(
          onComplete: _afterInterview,
          onExistingAccount: () {},
        ),
      _Stage.guide => QuickGuideScreen(
          measureNext: !_beginner,
          onDone: () => _beginner ? _openSet(1) : _openVocabTest(),
        ),
      _Stage.sentence => _learnTab(
          0,
          loading: !sentenceVisible,
          TodayScreen(onStartQuiz: (_, __) => _startConfirm()),
        ),
      _Stage.confirm => _learnTab(
          1,
          Scaffold(
            appBar: LearningAppBar(title: l10n.learnQuizTitle),
            body: Column(
              children: [
                // 本番の LearningScreen と同じく、確認クイズの間も進み具合を出す。
                const DailySetProgress(),
                Expanded(
                  child: QuizScreen(
                    key: ValueKey('confirm-${_current.id}'),
                    showAppBar: false,
                    learningSentence: _current,
                    onBackToLearningStart: () =>
                        setState(() => _stage = _Stage.sentence),
                    nextButtonLabel: _isLast
                        ? l10n.learnGoToSummaryQuiz
                        : l10n.learnNextSentence,
                    onNextSentence: _afterConfirm,
                  ),
                ),
              ],
            ),
          ),
        ),
      _Stage.summary => _learnTab(
          2,
          loading: summaryLoading,
          _quizScaffold(
            summaryLoading ? null : l10n.learnSummaryQuizTitle,
            QuizScreen(
              key: ValueKey('summary-$_set'),
              showAppBar: false,
              showVocabScoreTransition: true,
              holdAfterLoading: true,
              nextButtonLabel: l10n.learnNextSet,
              onNextSentence: _afterSummary,
            ),
          ),
        ),
      _Stage.done => _Placeholder(
          title: '動線はここまで',
          body: 'このあとは3セット目（無料は今日あと1セット）へ続きます。',
          button: '最初からもう一度',
          onPressed: widget.onRestart,
        ),
    };
  }

  Widget _quizScaffold(String? title, Widget body) => Scaffold(
        appBar: title == null
            ? null
            : AppBar(title: Text(title), automaticallyImplyLeading: false),
        body: body,
      );

  /// 学習タブの枠。下のタブは本番（HomeScreen）と同じ見た目で、押しても動かない。
  /// 最初のセットの間だけ、いまどこかを上に出す（まとめクイズの間は出さない）。
  Widget _learnTab(int step, Widget child, {bool loading = false}) {
    final l10n = L10n.of(context);
    final showCycle = _set == 1 && !loading && step < 2;
    return Scaffold(
      body: Column(
        children: [
          if (showCycle)
            SafeArea(bottom: false, child: FirstSetCycleBar(step: step)),
          Expanded(
            key: const ValueKey('learn-body'),
            // Scaffold の中の context で外す。外側の context だと、タブの
            // 下で消えたはずの下端の余白（ホームバーの分）が戻ってしまう。
            child: Builder(
              builder: (context) => MediaQuery.removePadding(
                context: context,
                removeTop: showCycle,
                // 本番の LearningScreen と同じく、その日の1問目で炎を出す。
                child: StreakCelebrator(child: child),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.school),
            label: l10n.navLearn,
          ),
          NavigationDestination(
            icon: const Icon(Icons.menu_book_outlined),
            label: l10n.navHistory,
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            label: l10n.navSettings,
          ),
        ],
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({
    required this.title,
    required this.body,
    required this.button,
    required this.onPressed,
  });

  final String title;
  final String body;
  final String button;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(body, textAlign: TextAlign.center),
                const SizedBox(height: 24),
                FilledButton(onPressed: onPressed, child: Text(button)),
              ],
            ),
          ),
        ),
      );
}

// ---------------------------------------------------------------------------
// 差し替え
// ---------------------------------------------------------------------------

class _StubQuiz extends StateNotifier<QuizState> implements QuizController {
  _StubQuiz() : super(const QuizInitial());

  bool _learning = false;
  VoidCallback? _onFinished;

  @override
  bool get isSummaryQuiz => !_learning;

  void startLearning(QuizQuestion question) {
    _learning = true;
    state = QuizAnswering([question], 0, const []);
  }

  Future<void> startSummary(
    Future<List<QuizQuestion>> Function() build, {
    required VoidCallback onFinished,
  }) async {
    _learning = false;
    _onFinished = onFinished;
    state = const QuizGenerating();
    final questions = await build();
    await Future<void>.delayed(const Duration(seconds: 2));
    if (mounted) state = QuizAnswering(questions, 0, const []);
  }

  @override
  Future<void> answerQuestion(int choiceIndex,
      {int hintLevel = 0, bool reviewedSentence = false}) async {
    final s = state;
    if (s is! QuizAnswering) return;
    final q = s.questions[s.index];
    final correct = q.choices[choiceIndex] == q.correctChoice;
    final result = QuizShowResult(
      s.questions,
      s.index,
      [...s.answers, correct],
      choiceIndex,
      correct,
      [...s.selectedIndices, choiceIndex],
      [...?s.hintLevels, hintLevel],
      [...?s.sentenceReviewFlags, reviewedSentence],
    );
    _learning ? _finish(result) : state = result;
  }

  @override
  Future<void> nextQuestion() async {
    final s = state;
    if (s is! QuizShowResult) return;
    if (s.index + 1 < s.questions.length) {
      state = QuizAnswering(s.questions, s.index + 1, s.answers,
          s.selectedIndices, s.hintLevels, s.sentenceReviewFlags);
    } else {
      _onFinished?.call();
      _finish(s);
    }
  }

  void _finish(QuizShowResult s) => state = QuizSummary(
        s.questions,
        s.answers,
        s.answers.where((a) => a).length,
        const {},
        s.selectedIndices,
        s.hintLevels,
        s.sentenceReviewFlags,
      );

  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

class _StubSentence extends StateNotifier<SentenceState>
    implements SentenceController {
  _StubSentence() : super(const SentenceStateLoading());

  void show(SentenceState next) => state = next;

  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

class _StubDailySet extends StateNotifier<DailySetState>
    implements DailySetController {
  _StubDailySet() : super(const DailySetState());

  void show(DailySetState next) => state = next;

  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

/// 連続日数の記録をメモリだけに持つ。
class _MemoryStreakDb implements DatabaseHelper {
  final _dates = <String>{};

  @override
  Future<List<String>> getGenerationDates() async => [..._dates];

  @override
  Future<List<String>> getRescuedDates() async => const [];

  @override
  Future<void> markGenerationDone(String date, {String? rescuedDate}) async =>
      _dates.add(date);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// 語彙テストのサーバー役。階段の進み方と採点は本番
/// （functions/go/internal/uvm/vocabtest.go の TestLadderV2）と同じ式。
/// 単語の写しが3000位までなので、本番の15段のうち上の2段は無い。
class _StubVocabTestApi implements BackendApiService {
  static const _stages = [
    (1, 50),
    (51, 150),
    (151, 300),
    (301, 450),
    (451, 600),
    (601, 800),
    (801, 1000),
    (1001, 1250),
    (1251, 1500),
    (1501, 1800),
    (1801, 2100),
    (2101, 2500),
    (2501, 3000),
  ];
  static const _perStage = 6;
  static const _pass = 5;
  static const _chance = 0.35;

  final _random = Random();

  /// 段ごとの正答数（答えた順）。
  final _history = <(int stage, int correct)>[];
  List<int> _correct = const [];
  int _stage = 0;
  List<int> _skipped = const [];
  List<int> _backfill = const [];

  @override
  Future<VocabTestStep> startVocabTest() => _serve(0);

  @override
  Future<VocabTestStep> submitVocabTest(List<int> answers, {int? stage}) {
    var correct = 0;
    for (final (i, answer) in _correct.indexed) {
      if (i < answers.length && answers[i] == answer) correct++;
    }
    _history.add((_stage, correct));
    final next = _next(correct);
    return next == null ? _finish(_score()) : _serve(next);
  }

  @override
  Future<VocabTestStep> quitVocabTest({int? stage}) async {
    final vocab = _passedHigh();
    return _finish(vocab, measured: vocab > 0);
  }

  /// 次の段。終わりなら null。
  int? _next(int correct) {
    final passed = correct >= _pass;
    if (_backfill.isNotEmpty) {
      _backfill = _backfill.sublist(1);
      return passed && _backfill.isNotEmpty ? _backfill.first : null;
    }
    if (passed) {
      final skip = correct == _perStage ? 2 : 1;
      _skipped = [
        for (var k = 1; k <= skip && _stage + k + 1 < _stages.length; k++)
          _stage + k,
      ];
      final next = _stage + 1 + _skipped.length;
      return next < _stages.length ? next : null;
    }
    if (_skipped.isEmpty) return null;
    _backfill = _skipped;
    _skipped = const [];
    return _backfill.first;
  }

  int _passedHigh() => _history
      .where((r) => r.$2 >= _pass)
      .fold(0, (high, r) => max(high, _stages[r.$1].$2));

  int _score() {
    final failed = _history.where((r) => r.$2 < _pass).toList()
      ..sort((a, b) => a.$1.compareTo(b.$1));
    if (failed.isEmpty) return _passedHigh();
    final (stage, correct) = failed.first;
    final (low, high) = _stages[stage];
    final rate = ((correct / _perStage - _chance) / (1 - _chance)).clamp(0, 1);
    return max(low - 1 + (rate * (high - low + 1)).round(), _passedHigh());
  }

  Future<VocabTestStep> _serve(int stage) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    _stage = stage;
    final (low, high) = _stages[stage];
    final band = [
      for (final item in vocabTestMockItems)
        if (item.$1 >= low && item.$1 <= high) item,
    ]..shuffle(_random);
    final correct = <int>[];
    final questions = [
      for (final (_, word, gloss) in band.take(_perStage))
        () {
          final others = {
            for (final item in band)
              if (item.$3 != gloss) item.$3,
          }.toList()
            ..shuffle(_random);
          final choices = [gloss, ...others.take(3)]..shuffle(_random);
          correct.add(choices.indexOf(gloss));
          return VocabTestQuestion(word: word, choices: choices);
        }(),
    ];
    _correct = correct;
    return VocabTestStep(
      done: false,
      stage: stage,
      totalStages: _stages.length,
      questions: questions,
      answered: _history.length * _perStage,
    );
  }

  Future<VocabTestStep> _finish(int vocab, {bool measured = true}) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    return VocabTestStep(
      done: true,
      vocab: vocab,
      asked: _history.length * _perStage,
      freeCapped: vocab > 100,
      measured: measured,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

class _StubAuth extends StateNotifier<AuthState> implements AuthController {
  _StubAuth() : super(const AuthState(isLinked: true));

  void setLinked(bool linked) => state = AuthState(isLinked: linked);

  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

class _StubStore extends SubscriptionController {
  _StubStore()
      : super(
            analytics: _NoopAnalytics(),
            l10n: () => lookupL10n(const Locale('ja'))) {
    final monthly = _product('premium_monthly', 'プレミアム（月額）', '¥600', 600);
    final yearly = _product('premium_annual', 'プレミアム（年額）', '¥4,800', 4800);
    state = SubscriptionState(
      product: monthly,
      yearlyProduct: yearly,
      // ストアの設定と同じ、初回だけの7日間無料。
      trials: {
        PremiumPlan.monthly: StoreTrial(product: monthly, days: 7),
        PremiumPlan.yearly: StoreTrial(product: yearly, days: 7),
      },
      lifetimeProduct:
          _product('premium_lifetime', 'プレミアム 買い切り', '¥5,800', 5800),
    );
  }

  static ProductDetails _product(
          String id, String title, String price, double rawPrice) =>
      ProductDetails(
        id: id,
        title: title,
        description: title,
        price: price,
        rawPrice: rawPrice,
        currencyCode: 'JPY',
      );
}

/// 端末の読み上げで鳴らす（サーバーの音声は使わない）。
class _DeviceTts implements TtsService {
  final _tts = FlutterTts()
    ..setLanguage('th-TH')
    ..awaitSpeakCompletion(true);

  @override
  int get session => 0;

  @override
  Stream<void> get thaiVoiceMissing => const Stream.empty();

  Future<void> _say(String text) async {
    await _tts.speak(text);
    // 声が入っていない端末でもループ再生が空回りしないように間を置く。
    await Future<void>.delayed(const Duration(seconds: 1));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) {
    switch (invocation.memberName) {
      case #speakSentence:
        final source =
            invocation.positionalArguments.first as SentenceAudioSource;
        return _say(source.text).then<bool>((_) => true);
      case #speak:
        return _say(invocation.positionalArguments.first as String);
      case #stopAll || #stop:
        return _tts.stop().then<void>((_) {});
    }
    return Future<void>.value();
  }

  @override
  void dispose() => unawaited(_tts.stop());
}

class _NoopReviewPrompt implements ReviewPromptService {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      Future<ReviewPromptOutcome>.value(ReviewPromptOutcome.values.first);
}

class _NoopAnalytics implements AnalyticsService {
  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}
