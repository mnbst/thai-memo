// =============================================================================
// first_run_flow_mock_app.dart
// 初回ユーザーの動線を、最初から通しで触れるモック。Firebase なし。
//   ヒアリング → 使い方 → 1例文（解説・確認クイズ） → まとめクイズ（単語1問＋コツ1問）
//   → ペイウォール → 通知の案内 → 2セット目（5例文、綴り問題あり）
// 画面と文言はすべて本物（InterviewScreen / QuickGuideScreen / TodayScreen /
// QuizScreen / PaywallScreen / VocabHistoryScreen）で、データだけ差し替える。
// 下のタブの「復習」「設定」も押せる（設定はテーマの選択だけ反映する）。発音練習は録音せず、点は見せかけ。
// 語彙テストの出題・階段・採点は本番と同じ式を手元で動かす。まとめクイズでの
// スコアの伸びは見せかけの値。
// 保存はメモリ上だけで、起動し直すと最初に戻る。
//
//   scripts/run_mock.sh test/screenshots/first_run_flow_mock_app.dart
//   （保存するたびにホットリロードされる）
//   START= で途中から始める: guide（使い方）/ vocab（語彙テスト）/ learn（例文）/
//   settings（設定タブ。お知らせの見本もここ。プレミアム扱いでテーマも選べる）/
//   set2（2セット目）/ long（長い例文・長い学習単語の見え方）/ notify（まとめクイズの途中で通知が届く）/ unread（通知を
//   タップせず、まとめクイズの途中のアプリを開く）/ paywall（--dart-define）。
//   PAYWALL_SET=1 で、ペイウォールを1セット目のまとめクイズのあとに出す（既定）。2 は語彙テスト100語超の人の順。
//   VOCAB_HINT=true で、語彙テストの正解に ✓ を付ける。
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
import 'package:thai_memo/core/pronunciation/pronunciation_analyzer.dart';
import 'package:thai_memo/core/pronunciation/transcript_match.dart';
import 'package:thai_memo/core/thai_tone_analyzer.dart';
import 'package:thai_memo/core/theme/app_theme.dart';
import 'package:thai_memo/presentation/screens/settings_screen.dart';
import 'package:thai_memo/presentation/providers/leaderboard_provider.dart';
import 'package:thai_memo/data/datasources/backend_api_service.dart';
import 'package:thai_memo/data/datasources/local/database_helper.dart';
import 'package:thai_memo/data/models/quiz_question.dart';
import 'package:thai_memo/data/models/thai_sentence.dart';
import 'package:thai_memo/data/models/vocab_test_step.dart';
import 'package:thai_memo/data/models/vocab_word.dart';
import 'package:thai_memo/data/sentence_repository.dart';
import 'package:thai_memo/l10n/app_localizations.dart';
import 'package:thai_memo/presentation/providers/analytics_provider.dart';
import 'package:thai_memo/presentation/providers/auth_provider.dart';
import 'package:thai_memo/presentation/providers/daily_set_provider.dart';
import 'package:thai_memo/presentation/providers/learning_stage_provider.dart';
import 'package:thai_memo/presentation/providers/loading_hold_provider.dart';
import 'package:thai_memo/presentation/providers/pronunciation_provider.dart';
import 'package:thai_memo/presentation/providers/quiz_provider.dart';
import 'package:thai_memo/presentation/providers/remaining_quota_provider.dart';
import 'package:thai_memo/presentation/providers/review_prompt_provider.dart';
import 'package:thai_memo/presentation/providers/sentence_marks_provider.dart';
import 'package:thai_memo/presentation/providers/sentence_provider.dart';
import 'package:thai_memo/presentation/providers/settings_provider.dart';
import 'package:thai_memo/presentation/providers/streak_provider.dart';
import 'package:thai_memo/presentation/providers/subscription_provider.dart';
import 'package:thai_memo/presentation/providers/notice_provider.dart';
import 'package:thai_memo/presentation/providers/tts_provider.dart';
import 'package:thai_memo/data/models/notice.dart';
import 'package:thai_memo/presentation/providers/vocab_progress_provider.dart';
import 'package:thai_memo/presentation/providers/vocab_stats_provider.dart';
import 'package:thai_memo/presentation/screens/guide_list_screen.dart';
import 'package:thai_memo/presentation/screens/interview_screen.dart';
import 'package:thai_memo/presentation/screens/notified_sentence_screen.dart';
import 'package:thai_memo/presentation/screens/paywall_screen.dart';
import 'package:thai_memo/presentation/screens/quick_guide_screen.dart';
import 'package:thai_memo/presentation/screens/quiz_screen.dart';
import 'package:thai_memo/presentation/screens/today_screen.dart';
import 'package:thai_memo/presentation/screens/vocab_history_screen.dart';
import 'package:thai_memo/presentation/screens/vocab_test_screen.dart';
import 'package:thai_memo/presentation/widgets/confirmation_quiz_sheet.dart';
import 'package:thai_memo/presentation/widgets/first_set_steps.dart';
import 'package:thai_memo/presentation/widgets/floating_tab_bar.dart';
import 'package:thai_memo/presentation/widgets/notification_coach_dialog.dart';
import 'package:thai_memo/presentation/widgets/streak_widgets.dart';
import 'package:thai_memo/services/analytics_service.dart';
import 'package:thai_memo/services/daily_sentence_service.dart';
import 'package:thai_memo/services/learning_progress_store.dart';
import 'package:thai_memo/services/purchase_service.dart';
import 'package:thai_memo/services/review_prompt_service.dart';
import 'package:thai_memo/services/sentence_audio_cache.dart';
import 'package:thai_memo/services/tts_service.dart';

import '../helpers/f0_synthesizer.dart';
import 'vocab_test_mock_items.dart';

/// お知らせの見本。文面は scripts/notice.py の定型と同じ。
final _notices = [
  Notice(
    id: 'update',
    kind: NoticeKind.update,
    publishedAt: DateTime(2027, 1, 2, 12),
    version: '1.4.52',
    title: const {
      'ja': '新しいバージョンがあります',
      'en': 'A new version is available',
      'ko': '새 버전이 나왔어요',
    },
    body: const {
      'ja': 'アップデートして、新しくなった\nまいにちタイ語を使ってみてください。',
      'en': 'Update the app to get the latest features and improvements.',
      'ko': '업데이트하고 새로워진 앱을 사용해 보세요.',
    },
  ),
  Notice(
    id: 'info',
    kind: NoticeKind.info,
    publishedAt: DateTime(2026, 12, 28, 12),
    title: const {'ja': 'タイ文字ガイドを公開しました'},
    body: const {'ja': '文字の形と声調の決まりを、\n順番に読めるようにまとめました。'},
  ),
];

const _start = String.fromEnvironment('START', defaultValue: 'interview');

// ペイウォールを出すセット（1 か 2）。
const _paywallSet = int.fromEnvironment('PAYWALL_SET', defaultValue: 1);

/// 語彙テストの正解に ✓ を付ける（段の進み方やバーの動きを試すとき用）。
const _vocabHint = bool.fromEnvironment('VOCAB_HINT');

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
        [String notes = '', List<String>? syllables]) =>
    {
      'word': word,
      'pronunciation': pron,
      'syllables': syllables ?? [word],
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
  String topic = '食べ物',
  String createdAt = '2026-12-16T09:41:00+09:00',
}) =>
    DailySentenceService.toSentence(id, {
      'thai_text': thai,
      'pronunciation': pron,
      'japanese_translation': ja,
      'word_breakdown': words,
      'context': {
        'topic': topic,
        'style': '日常の口語',
        'emotion': '自然・ふつう',
        'usage_scenarios': usage,
        'cultural_notes': '',
      },
      'key_word': keyWord,
      'generation_tier': 'free',
      'lang': 'ja',
      'created_at': createdAt,
    });

ThaiSentence get _s1 => _sentence(
      'mock-1',
      thai: 'อาหารอร่อยมาก',
      pron: 'aa-hǎan à-rɔ̀i mâak',
      ja: '料理がとてもおいしいです。',
      keyWord: 'อร่อย',
      words: [
        _w('อาหาร', 'aa-hǎan', '料理', '名詞', '', ['อา', 'หาร']),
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

ThaiSentence get _s4 => _sentence(
      'mock-4',
      topic: 'タイ旅行',
      thai: 'โรงแรมอยู่ใกล้สถานี',
      pron: 'roong-rɛɛm yùu klâi sà-thǎa-nii',
      ja: 'ホテルは駅の近くにあります。',
      keyWord: 'ใกล้',
      words: [
        _w('โรงแรม', 'roong-rɛɛm', 'ホテル', '名詞', '', ['โรง', 'แรม']),
        _w('อยู่', 'yùu', '〜にある', '動詞', '', ['อ', 'ยู่']),
        _w('ใกล้', 'klâi', '近い', '形容詞', '「遠い」は ไกล（klai）。声調だけが違う。'),
        _w('สถานี', 'sà-thǎa-nii', '駅', '名詞', '', ['ส', 'ถา', 'นี']),
      ],
      usage: '宿の場所を説明するとき。',
    );

ThaiSentence get _s5 => _sentence(
      'mock-5',
      topic: '仕事',
      thai: 'วันนี้มีประชุมตอนบ่าย',
      pron: 'wan-níi mii prà-chum tɔɔn bàai',
      ja: '今日は午後に会議があります。',
      keyWord: 'ประชุม',
      words: [
        _w('วันนี้', 'wan-níi', '今日', '名詞', '', ['วัน', 'นี้']),
        _w('มี', 'mii', 'ある', '動詞'),
        _w('ประชุม', 'prà-chum', '会議', '名詞', '', ['ประ', 'ชุม']),
        _w('ตอนบ่าย', 'tɔɔn bàai', '午後に', '名詞', '', ['ตอน', 'บ่าย']),
      ],
      usage: '同僚に予定を伝えるとき。',
    );

ThaiSentence get _s6 => _sentence(
      'mock-6',
      topic: '恋愛・男女関係',
      thai: 'ฉันคิดถึงเธอ',
      pron: 'chǎn khít-thʉ̌ng thəə',
      ja: 'あなたが恋しい。',
      keyWord: 'คิดถึง',
      words: [
        _w('ฉัน', 'chǎn', '私', '代名詞'),
        _w('คิดถึง', 'khít-thʉ̌ng', '恋しく思う', '動詞', '', ['คิด', 'ถึง']),
        _w('เธอ', 'thəə', 'あなた', '代名詞'),
      ],
      usage: '離れている相手に気持ちを伝えるとき。',
    );

/// 長い例文・長い学習単語の折り返しを見るための見本（START=long）。
List<ThaiSentence> get _longSentences => [
      _sentence(
        'mock-long-1',
        topic: 'タイ旅行',
        thai: 'พี่สาวของฉันเรียนอยู่ที่มหาวิทยาลัยใกล้สถานีรถไฟฟ้า',
        pron: 'phîi-sǎao khɔ̌ɔng chǎn rian yùu thîi '
            'má-hǎa-wít-thá-yaa-lai klâi sà-thǎa-nii rót-fai-fáa',
        ja: '私の姉は電車の駅の近くの大学に通っています。',
        keyWord: 'มหาวิทยาลัย',
        words: [
          _w('พี่สาว', 'phîi-sǎao', '姉', '名詞', '', ['พี่', 'สาว']),
          _w('ของ', 'khɔ̌ɔng', '〜の', '前置詞'),
          _w('ฉัน', 'chǎn', '私', '代名詞'),
          _w('เรียน', 'rian', '学ぶ', '動詞'),
          _w('อยู่', 'yùu', '〜している', '助動詞'),
          _w('ที่', 'thîi', '〜で', '前置詞'),
          _w('มหาวิทยาลัย', 'má-hǎa-wít-thá-yaa-lai', '大学', '名詞', '',
              ['ม', 'หา', 'วิท', 'ยา', 'ลัย']),
          _w('ใกล้', 'klâi', '近い', '形容詞'),
          _w('สถานี', 'sà-thǎa-nii', '駅', '名詞', '', ['ส', 'ถา', 'นี']),
          _w('รถไฟฟ้า', 'rót-fai-fáa', '電車', '名詞', '', ['รถ', 'ไฟ', 'ฟ้า']),
        ],
        usage: '家族のことを話すとき。',
      ),
      _sentence(
        'mock-long-2',
        topic: '日常生活',
        thai: 'ช่วยปิดเครื่องปรับอากาศก่อนออกจากห้องด้วยนะครับ '
            'เพราะค่าไฟเดือนนี้แพงมาก',
        pron: 'chûai pìt khrʉ̂ang-pràp-aa-kàat kɔ̀ɔn ɔ̀ɔk càak hɔ̂ng dûai '
            'ná khráp phrɔ́ khâa-fai dʉan níi phɛɛng mâak',
        ja: '今月は電気代がとても高いので、部屋を出る前にエアコンを消してくださいね。',
        keyWord: 'เครื่องปรับอากาศ',
        words: [
          _w('ช่วย', 'chûai', '〜してください', '動詞'),
          _w('ปิด', 'pìt', '消す', '動詞'),
          _w('เครื่องปรับอากาศ', 'khrʉ̂ang-pràp-aa-kàat', 'エアコン（空気を調整する機械）',
              '名詞', '', ['เครื่อง', 'ปรับ', 'อา', 'กาศ']),
          _w('ก่อน', 'kɔ̀ɔn', '〜の前に', '前置詞'),
          _w('ออกจาก', 'ɔ̀ɔk càak', '〜を出る', '動詞', '', ['ออก', 'จาก']),
          _w('ห้อง', 'hɔ̂ng', '部屋', '名詞'),
          _w('ด้วย', 'dûai', '〜も', '副詞'),
          _w('นะ', 'ná', '〜ね', '文末詞'),
          _w('ครับ', 'khráp', '〜です（男性の丁寧語）', '文末詞'),
          _w('เพราะ', 'phrɔ́', '〜なので', '接続詞'),
          _w('ค่าไฟ', 'khâa-fai', '電気代', '名詞', '', ['ค่า', 'ไฟ']),
          _w('เดือน', 'dʉan', '月', '名詞'),
          _w('นี้', 'níi', 'この', '限定詞'),
          _w('แพง', 'phɛɛng', '（値段が）高い', '形容詞'),
          _w('มาก', 'mâak', 'とても', '副詞'),
        ],
        usage: '一緒に住む人に頼むとき。',
      ),
      _sentence(
        'mock-long-3',
        thai: 'แวะซูเปอร์มาร์เก็ตก่อนกลับบ้าน',
        pron: 'wɛ́ suu-pə̂ə-maa-kèt kɔ̀ɔn klàp bâan',
        ja: '家に帰る前にスーパーに寄ります。',
        keyWord: 'ซูเปอร์มาร์เก็ต',
        words: [
          _w('แวะ', 'wɛ́', '立ち寄る', '動詞'),
          _w('ซูเปอร์มาร์เก็ต', 'suu-pə̂ə-maa-kèt', 'スーパーマーケット', '名詞', '',
              ['ซู', 'เปอร์', 'มาร์', 'เก็ต']),
          _w('ก่อน', 'kɔ̀ɔn', '〜の前に', '前置詞'),
          _w('กลับบ้าน', 'klàp bâan', '家に帰る', '動詞', '', ['กลับ', 'บ้าน']),
        ],
        usage: '帰りの予定を伝えるとき。',
      ),
    ];

/// 復習タブの語。P と回答の有無は見た目の確認用の値。
List<VocabEntry> get _reviewEntries => VocabEntry.build(
      const [
        VocabWord(word: 'อาหาร', rank: 30, p: .62, answered: true),
        VocabWord(word: 'อร่อย', rank: 45, p: .38, answered: true),
        VocabWord(word: 'มาก', rank: 8, p: .91, answered: true),
        VocabWord(word: 'น้ำ', rank: 22, p: .55, answered: true),
        VocabWord(word: 'แพง', rank: 52, p: .24, answered: true),
        VocabWord(word: 'ร้าน', rank: 41, p: .35, answered: false),
        VocabWord(word: 'โรงแรม', rank: 90, p: .3, answered: false),
        VocabWord(word: 'สถานี', rank: 130, p: .25, answered: false),
        VocabWord(word: 'ประชุม', rank: 75, p: .28, answered: false),
        VocabWord(word: 'คิดถึง', rank: 61, p: .72, answered: true),
      ],
      [_s6, _s5, _s4, _s3, _s2, _s1],
    );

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

final _vocabProvider =
    StateProvider<int>((ref) => _start == 'settings' ? 320 : 0);

/// 確認クイズに正解した例文。
final _clearedProvider = StateProvider<Set<String>>((ref) => const {});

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
        noticeFeedProvider.overrideWith((ref) => Stream.value(_notices)),
        personalNoticeFeedProvider
            .overrideWith((ref) => Stream.value(const [])),
        appVersionProvider.overrideWith((ref) async => '1.4.51'),
        ttsServiceProvider.overrideWithValue(_DeviceTts()),
        reviewPromptServiceProvider.overrideWithValue(_NoopReviewPrompt()),
        authControllerProvider.overrideWith((ref) => _StubAuth()),
        effectivePremiumProvider.overrideWithValue(_start == 'settings'),
        planStatusProvider.overrideWithValue(AsyncValue.data(
            _start == 'settings' ? PlanStatus.premium : PlanStatus.free)),
        settingsControllerProvider.overrideWith((ref) => _StubSettings()),
        lifetimeMigrationOfferedProvider.overrideWith((ref) async => false),
        myNicknameProvider.overrideWith((ref) => Stream.value('ソムチャイ')),
        userDocSnapshotProvider.overrideWith((ref) => Stream.value(
            const UserDocSnapshot(data: null, isFromCache: false))),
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
        sentenceRepositoryProvider.overrideWithValue(_StubRepository()),
        allSentencesProvider
            .overrideWith((ref) async => [_s6, _s5, _s4, _s3, _s2, _s1]),
        clearedSentenceIdsProvider
            .overrideWith((ref) async => ref.watch(_clearedProvider)),
        vocabEntriesProvider.overrideWith((ref) async => _reviewEntries),
        quizBandProvider.overrideWith((ref) async => (0, 60)),
        quizControllerProvider.overrideWith(
          (ref) => _StubQuiz(
            onCleared: (id) => ref
                .read(_clearedProvider.notifier)
                .update((ids) => {...ids, id}),
          ),
        ),
        detachedQuizControllerProvider.overrideWith(
          (ref) => _StubQuiz(
            onCleared: (id) => ref
                .read(_clearedProvider.notifier)
                .update((ids) => {...ids, id}),
          ),
        ),
        subscriptionControllerProvider.overrideWith((ref) => _StubStore()),
        pronunciationTodayCountProvider.overrideWith((ref) async => 0),
        pronunciationControllerProvider
            .overrideWith((ref, key) => _MockPronunciation(key)),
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

enum _Stage { interview, guide, sentence, summary, done }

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

  /// 何セット目か（1 / 2）。
  int _set = 1;
  bool _busy = false;
  int _tab = _start == 'settings' ? 3 : 0;

  /// 通知の見本を出しているか。
  bool _notified = false;

  List<ThaiSentence> get _sentences => _start == 'long'
      ? _longSentences
      : _set == 1
          ? [_s1]
          : [_s2, _s3, _s4, _s5, _s6];

  _StubQuiz get _quiz => ref.read(quizControllerProvider.notifier) as _StubQuiz;

  @override
  void initState() {
    super.initState();
    final start = widget.start;
    if (start == 'learn' ||
        start == 'set2' ||
        start == 'long' ||
        start == 'settings') {
      _stage = _Stage.sentence;
      WidgetsBinding.instance
          .addPostFrameCallback((_) => _openSet(start == 'learn' ? 1 : 2));
    } else if (start == 'notify' || start == 'unread') {
      _stage = _Stage.summary;
      _set = 2;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        _syncSet();
        await _startSummary();
        await Future<void>.delayed(const Duration(seconds: 2));
        if (!mounted) return;
        if (start == 'unread') {
          _openNotified();
        } else {
          setState(() => _notified = true);
        }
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

  void _openNotified() => Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => NotifiedSentenceScreen(sentence: Future.value(_s4)),
      ));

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
      _stage = _Stage.sentence;
    });
    ref.read(learningStageProvider.notifier).state = LearningStage.sentence;
    // 登録のお願いは、1セット終えたあとから出す。
    (ref.read(authControllerProvider.notifier) as _StubAuth)
        .setLinked(set == 1);
    final sentence =
        ref.read(sentenceControllerProvider.notifier) as _StubSentence;
    sentence.show(const SentenceStateLoading());
    _syncSet();
    await Future<void>.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    sentence.show(SentenceStateSuccess(_sentences.first, generated: true));
  }

  void _syncSet() =>
      (ref.read(dailySetProvider.notifier) as _StubDailySet).show(DailySetState(
          setId: _set == 1
              ? 'mock-set-1${DailySetState.firstSetIdSuffix}'
              : 'mock-set-2',
          sentences: _sentences));

  Future<void> _startSummary() async {
    setState(() => _stage = _Stage.summary);
    ref.read(learningStageProvider.notifier).state = LearningStage.summaryQuiz;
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
    final summaryLoading = summaryQuizTipsShowing(
        ref.watch(tipsHoldProvider), ref.watch(quizControllerProvider));
    final page = switch (_stage) {
      _Stage.interview => InterviewScreen(
          onComplete: _afterInterview,
          onExistingAccount: () {},
        ),
      _Stage.guide => QuickGuideScreen(
          measureNext: !_beginner,
          onDone: () => _beginner ? _openSet(1) : _openVocabTest(),
        ),
      _Stage.sentence => _tabs(TodayScreen(
          onStartQuiz: (sentence, {required isLast, offerSource}) =>
              showConfirmationQuizSheet(
            context,
            sentence: sentence,
            nextLabel:
                isLast ? l10n.learnGoToSummaryQuiz : l10n.learnNextSentence,
          ),
          onStartSummaryQuiz: () => unawaited(_startSummary()),
        )),
      _Stage.summary => _tabs(Scaffold(
          appBar: summaryLoading
              ? null
              : AppBar(
                  title: Text(l10n.learnSummaryQuizTitle),
                  automaticallyImplyLeading: false,
                ),
          body: SafeArea(
            top: summaryLoading,
            bottom: false,
            child: QuizScreen(
              key: ValueKey('summary-$_set'),
              showAppBar: false,
              showVocabScoreTransition: true,
              holdAfterLoading: true,
              nextButtonLabel: l10n.learnNextSet,
              onNextSentence: _afterSummary,
            ),
          ),
        )),
      _Stage.done => _Placeholder(
          title: '動線はここまで',
          body: 'このあとは3セット目（無料は今日あと1セット）へ続きます。',
          button: '最初からもう一度',
          onPressed: widget.onRestart,
        ),
    };
    return Stack(children: [
      page,
      if (_notified)
        _NotificationBanner(
          sentence: _s4,
          onTap: () {
            setState(() => _notified = false);
            _openNotified();
          },
        ),
    ]);
  }

  /// 本番の HomeScreen と同じ、下のタブの枠。
  Widget _tabs(Widget learn) => Scaffold(
        extendBody: true,
        // 本番の LearningScreen と同じく、その日の1問目で炎を出す。
        body: IndexedStack(
          index: _tab,
          children: [
            TickerMode(
              enabled: _tab == 0,
              child: StreakCelebrator(child: learn),
            ),
            const VocabHistoryScreen(),
            const GuideListScreen(),
            const SettingsScreen(),
          ],
        ),
        bottomNavigationBar: FloatingTabBar(
          index: _tab,
          dark: _tab == 0 && ref.watch(learnFeedVisibleProvider),
          settingsBadge: ref.watch(hasUnreadNoticeProvider),
          onSelect: (i) => setState(() => _tab = i),
        ),
      );
}

/// 端末の通知の見本（本物は OS が出す）。
class _NotificationBanner extends StatelessWidget {
  const _NotificationBanner({required this.sentence, required this.onTap});

  final ThaiSentence sentence;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Card(
              elevation: 12,
              color: const Color(0xFFF2F2F7),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22)),
              child: ListTile(
                onTap: onTap,
                leading: const Icon(Icons.notifications_rounded, size: 34),
                title: Text(sentence.thaiText),
                subtitle: Text(sentence.japaneseTranslation),
              ),
            ),
          ),
        ),
      );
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
  _StubQuiz({required this.onCleared}) : super(const QuizInitial());

  final ValueChanged<String> onCleared;
  VoidCallback? _onFinished;
  bool _learning = false;

  @override
  bool get isSummaryQuiz => !_learning;

  /// 確認クイズ。学習単語の意味を問う。
  @override
  Future<void> startLearningQuiz(ThaiSentence sentence,
      {String? offerSource}) async {
    _learning = true;
    state = const QuizGenerating();
    await Future<void>.delayed(const Duration(milliseconds: 500));
    final word = sentence.wordBreakdowns
        .firstWhere((w) => sentence.targetWords!.contains(w.wordText));
    final choices = {word.meaning, '水', '店', '速い', '会う'}.take(4).toList()
      ..shuffle();
    state = QuizAnswering(
        [
          QuizQuestion(
            sentenceId: sentence.id!,
            thaiText: sentence.thaiText,
            blankText: '',
            correctAnswer: word.wordText,
            correctAnswerMeaning: word.meaning,
            choices: choices,
            pronunciation: word.pronunciation,
            explanation: '',
            quizFormat: QuizQuestion.meaningChoiceFormat,
          ),
        ],
        0,
        const []);
  }

  Future<void> startSummary(
    Future<List<QuizQuestion>> Function() build, {
    required VoidCallback onFinished,
  }) async {
    _onFinished = onFinished;
    _learning = false;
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
    if (_learning) {
      if (correct) onCleared(q.sentenceId);
      _finish(result);
    } else {
      state = result;
    }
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
  Future<void> showSentence(ThaiSentence sentence) async =>
      state = SentenceStateSuccess(sentence);

  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

class _StubDailySet extends StateNotifier<DailySetState>
    implements DailySetController {
  _StubDailySet() : super(const DailySetState());

  void show(DailySetState next) => state = next;

  @override
  Future<void> advanceTo(String setId, int index) async => state =
      DailySetState(setId: setId, sentences: state.sentences, index: index);

  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

class _StubRepository implements SentenceRepository {
  @override
  Future<void> toggleFavorite(String id, bool isFavorite) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// 発音練習を録音なしで動かす。
class _MockPronunciation extends PronunciationController {
  _MockPronunciation(PronunciationKey key)
      : super(
          database: DatabaseHelper.instance,
          analytics: _NoopAnalytics(),
          tts: _DeviceTts(),
          sentenceId: key.sentenceId,
          scope: key.scope,
        );

  static const _scores = [72.0, 84.0, 96.0];
  int _attempt = 0;

  @override
  Future<void> startRecording() async =>
      state = const PronunciationState(phase: PronunciationPhase.recording);

  @override
  Future<void> stopAndAnalyze({
    required List<ThaiTone> tones,
    required List<bool> shortSyllables,
    required List<int> syllablePoints,
    required List<String> expectedWords,
    List<int> clauseStarts = const [],
    List<String> syllableLabels = const [],
    int? Function(PronunciationResult, List<WordRecognition>)? initialWord,
  }) async {
    if (state.phase != PronunciationPhase.recording) return;
    state = const PronunciationState(phase: PronunciationPhase.analyzing);
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;

    final n = min(_attempt++, _scores.length - 1);
    final recognition =
        List.filled(expectedWords.length, WordRecognition.recognized);
    // 1回目だけ、最後の語が聞き取れなかったことにする。
    if (n == 0) recognition.last = WordRecognition.missing;
    final result = analyzePronunciation(
      f0Hz: synthesizeF0(
        tones: tones,
        shortSyllables: shortSyllables,
        syllablePoints: syllablePoints,
        // 2回目までは、2音節目を別の声調で言ったことにする。
        substitutions: {
          if (n < 2)
            1: tones[1] == ThaiTone.rising ? ThaiTone.falling : ThaiTone.rising,
        },
        unvoicedOnsetFrames: 3,
      ),
      tones: tones,
      shortSyllables: shortSyllables,
      syllablePoints: syllablePoints,
      clauseStarts: clauseStarts,
      recognition: recognition,
    );
    final scored = PronunciationResult(
      syllables: result.syllables,
      overallScore: _scores[n],
      failure: result.failure,
    );
    state = PronunciationState(
      phase: PronunciationPhase.result,
      result: scored,
      recognition: recognition,
      recognitionStatus: 'ok',
      previousBestScore: n == 0 ? null : _scores[n - 1],
      selectedWordIndex: initialWord?.call(scored, recognition),
    );
  }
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
    (3001, 3500),
    (3501, 4000),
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
          return VocabTestQuestion(word: word, choices: [
            for (final c in choices) _vocabHint && c == gloss ? '✓ $c' : c,
          ]);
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

/// 設定。テーマの選択だけを覚え、ほかの操作は何もしない。
class _StubSettings extends StateNotifier<SettingsState>
    implements SettingsController {
  _StubSettings()
      : super(SettingsState.initial().copyWith(isFirstLaunch: false));

  @override
  Future<void> setGenerationParam(String key, String? value,
          {bool logChange = true}) async =>
      state = state
          .copyWith(generationParams: {...state.generationParams, key: value});

  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}
