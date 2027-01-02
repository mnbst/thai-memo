import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/config/app_config.dart';
import '../../core/constants/mascot_lines.dart';
import '../../l10n/app_localizations.dart';
import '../../services/interview_reporter.dart';
import '../providers/analytics_provider.dart';
import '../widgets/mascot.dart';
import '../widgets/sign_in_sheet.dart';
import '../widgets/floating_actions_layout.dart';
import '../widgets/next_arrow_button.dart';

/// 初回起動で最初に出す、タイ語との距離のヒアリング。
///
/// 前置きの1枚に「アカウントをお持ちの方」を置く。別の端末で使っていた人は
/// ここで入り、設問・語彙テストを飛ばす（[onExistingAccount]）。
/// 以前は前に機能紹介3枚があったが、英語圏では16%がそこで降り、33%が
/// 読まずに飛ばしていたので外した（2026-11-14）。
///
/// 設問を3問続けて聞き、最後に1画面だけ返す。1問ごとに応答を挟むと画面数が
/// 倍になり、読ませたい肝心の1画面に届く前に離脱する。返す内容も、答えに
/// 寄せた「考え方」だけに絞る。
///
/// 最初に「3つ質問させてください」の1枚を挟む。前置きなしに設問へ入ると、
/// 何のために聞かれているのか分からないまま答えさせることになる。
///
/// スキップは置かない。3問とも答えてから最後の1画面へ進む。
///
/// 回答は端末に残し、users doc にも送る。使い道は次のとおり。
/// - level: 入門者の1セットの本数（サーバーの SetSizeFor）と、「まったく初めて」なら
///   語彙テストを省くかどうか。語彙スコアには一切入れない（測るのは語彙テスト、
///   以後動かすのはクイズの正誤）。
/// - goal: 例文のテーマ。premium は端末がテーマ設定に入れ、free はサーバーが
///   用途に合う在庫を優先する（同じ学習単語にその場面の文が無ければ別の場面）。
/// - struggle: 下の考え方の1行の出し分けだけ。
/// 目的は、考え方を本人の状況に寄せて伝えることと、「自分に合わせて
/// 作られる」という前提をここで納得してもらうこと。
class InterviewScreen extends ConsumerStatefulWidget {
  static const routeName = 'interview';

  const InterviewScreen({
    super.key,
    required this.onComplete,
    this.onExistingAccount,
  });

  final VoidCallback onComplete;

  /// 前置きから既存アカウントにサインインして抜けたとき。null なら入口を出さない。
  final VoidCallback? onExistingAccount;

  @override
  ConsumerState<InterviewScreen> createState() => _InterviewScreenState();
}

/// ヒアリングの設問。回答値は分析でそのまま使うので英字で持つ。
class _Question {
  const _Question({
    required this.key,
    required this.textOf,
    required this.options,
  });

  final String key;
  final String Function(L10n) textOf;
  final List<_Option> options;
}

class _Option {
  const _Option(
      {required this.value, required this.labelOf, required this.icon});

  final String value;
  final String Function(L10n) labelOf;
  final IconData icon;
}

const _questions = <_Question>[
  _Question(
    key: 'level',
    textOf: _qLevel,
    options: [
      _Option(value: 'none', labelOf: _oLevelNone, icon: Icons.egg_outlined),
      _Option(value: 'chars', labelOf: _oLevelChars, icon: Icons.abc),
      _Option(value: 'words', labelOf: _oLevelWords, icon: Icons.translate),
      _Option(value: 'conv', labelOf: _oLevelConv, icon: Icons.forum_outlined),
    ],
  ),
  _Question(
    key: 'goal',
    textOf: _qGoal,
    options: [
      _Option(
          value: 'travel', labelOf: _oGoalTravel, icon: Icons.flight_takeoff),
      _Option(value: 'work', labelOf: _oGoalWork, icon: Icons.work_outline),
      _Option(value: 'live', labelOf: _oGoalLive, icon: Icons.home_outlined),
      _Option(
          value: 'culture', labelOf: _oGoalCulture, icon: Icons.movie_outlined),
    ],
  ),
  _Question(
    key: 'struggle',
    textOf: _qStruggle,
    options: [
      _Option(
          value: 'none',
          labelOf: _oStruggleNone,
          icon: Icons.sentiment_satisfied_alt),
      _Option(
          value: 'script', labelOf: _oStruggleScript, icon: Icons.text_fields),
      _Option(value: 'tone', labelOf: _oStruggleTone, icon: Icons.graphic_eq),
      _Option(
          value: 'vocab',
          labelOf: _oStruggleVocab,
          icon: Icons.psychology_outlined),
    ],
  ),
];

String _qLevel(L10n l) => l.interviewLevelQuestion;
String _oLevelNone(L10n l) => l.interviewLevelNone;
String _oLevelChars(L10n l) => l.interviewLevelChars;
String _oLevelWords(L10n l) => l.interviewLevelWords;
String _oLevelConv(L10n l) => l.interviewLevelConv;
String _qGoal(L10n l) => l.interviewGoalQuestion;
String _oGoalTravel(L10n l) => l.interviewGoalTravel;
String _oGoalWork(L10n l) => l.interviewGoalWork;
String _oGoalLive(L10n l) => l.interviewGoalLive;
String _oGoalCulture(L10n l) => l.interviewGoalCulture;
String _qStruggle(L10n l) => l.interviewStruggleQuestion;
String _oStruggleNone(L10n l) => l.interviewStruggleNone;
String _oStruggleScript(L10n l) => l.interviewStruggleScript;
String _oStruggleTone(L10n l) => l.interviewStruggleTone;
String _oStruggleVocab(L10n l) => l.interviewStruggleVocab;

class _InterviewScreenState extends ConsumerState<InterviewScreen> {
  /// 設問キー → 選んだ値。スキップした設問は入らない。
  final Map<String, String> _answers = {};

  /// いま扱っている設問の位置。
  int _index = 0;

  /// 前置きを読み終えて設問に入ったか。
  bool _started = false;

  /// 設問が終わり、最後の1画面（考え方）を出しているか。
  bool _finished = false;

  bool _completing = false;

  /// 回答の保存・送信。最後の設問に答えた時点で1度だけ started。
  Future<void>? _submission;

  @override
  void initState() {
    super.initState();
    unawaited(ref.read(analyticsServiceProvider).logInterview(action: 'start'));
  }

  void _select(String questionKey, String value) {
    setState(() {
      _answers[questionKey] = value;
      // 応答は挟まず、そのまま次の設問へ送る。
      if (_index >= _questions.length - 1) {
        _finished = true;
      } else {
        _index++;
      }
    });
    // 考え方の画面へ移るのと同時に保存・送信を始める。読んでいる間に
    // サーバー側の生成が進むので、閉じた先で待たされる時間が短くなる。
    if (_finished) unawaited(_submission ??= _submit());
    unawaited(
      ref.read(analyticsServiceProvider).logInterview(
            action: 'answer',
            question: questionKey,
            answer: value,
          ),
    );
  }

  /// 回答を端末と users doc へ書き、書き終えたことを親へ知らせる。
  Future<void> _submit() async {
    final prefs = await SharedPreferences.getInstance();
    for (final entry in _answers.entries) {
      await prefs.setString(
        '${AppConfig.prefKeyInterviewPrefix}${entry.key}',
        entry.value,
      );
    }
    // 全問スキップでも立てる。答えなかったことも分析の対象。
    await prefs.setBool(AppConfig.prefKeyInterviewCompleted, true);
    unawaited(
      ref.read(analyticsServiceProvider).logInterview(
            action: 'complete',
            answeredCount: _answers.length,
          ),
    );
    unawaited(
      ref
          .read(analyticsServiceProvider)
          .setUserInterviewLevel(_answers['level'] ?? 'skipped'),
    );
    // 回答は users doc にも送る（属性 × 定着の分析と、端末を経由しない
    // 毎日配信のテーマ決定に使う）。例文のテーマは端末側で決めるので、
    // 生成はこの書き込みの着地を待たない。
    unawaited(InterviewReporter().report());
  }

  /// 別の端末で使っていたアカウントで入る。
  ///
  /// 新しい端末は匿名で始まるので、ここで入らないと、ヒアリングと語彙テストを
  /// 捨てアカウントでやり直し、そのあいだの学習もサインイン時に捨てることになる。
  /// 既存アカウント専用で入る。未登録ならアカウントは作られず、シートが
  /// 利用記録の無い旨を出して導入画面に戻る（何も言わずに留めると、
  /// サインインしたのに入口へ戻されたように見える。審査で却下された）。
  Future<void> _signInExisting() async {
    // 設問へ進まずに抜けるので、離脱と見分けられるよう記録する。
    final analytics = ref.read(analyticsServiceProvider);
    unawaited(analytics.logInterview(action: 'have_account'));
    final signedIn = await showSignInSheet(context, existingOnly: true);
    if (signedIn) {
      unawaited(analytics.logInterview(action: 'have_account_ok'));
    }
    if (!mounted || !signedIn) return;
    widget.onExistingAccount?.call();
  }

  Future<void> _complete() async {
    if (_completing) return;
    _completing = true;
    // 最後の設問に答えた時点で始まっているのが普通。考え方の画面を読まずに
    // すぐ閉じた場合だけここが起点になる。閉じる操作は待たせない。
    unawaited(_submission ??= _submit());
    widget.onComplete();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final question = _questions[_index];

    // 戻るは置かない。設問へ引き返す意味がなく、初回導線から抜けさせない。
    return PopScope(
      canPop: false,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          automaticallyImplyLeading: false,
          title: !_started || _finished
              ? null
              : Text(
                  l10n.interviewStepLabel(_index + 1, _questions.length),
                  style: Theme.of(context).textTheme.labelLarge,
                ),
          centerTitle: false,
        ),
        body: SafeArea(
          // 前置きの画面は下端まで使い、ボタンの後ろに中身を通す。
          bottom: _started,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 260),
            child: switch ((_started, _finished)) {
              (false, _) => _IntroView(
                  key: const ValueKey('intro'),
                  onStart: () => setState(() => _started = true),
                  onHaveAccount:
                      widget.onExistingAccount == null ? null : _signInExisting,
                ),
              (_, true) => _PhilosophyView(
                  key: const ValueKey('philosophy'),
                  answers: _answers,
                  onStart: _complete,
                ),
              _ => _QuestionView(
                  key: ValueKey(question.key),
                  question: question,
                  selected: _answers[question.key],
                  onSelect: (value) => _select(question.key, value),
                ),
            },
          ),
        ),
      ),
    );
  }
}

/// 設問に入る前の前置き。何問あるか、何のために聞くかだけを伝える。
class _IntroView extends StatelessWidget {
  const _IntroView({super.key, required this.onStart, this.onHaveAccount});

  final VoidCallback onStart;
  final VoidCallback? onHaveAccount;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return FloatingActionsLayout(
      // 小さい画面・文字拡大でも収まるよう、溢れたらスクロールする。
      builder: (bottomInset) => Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(24, 16, 24, 16 + bottomInset),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 最初の画面でスースーに名乗らせる（クイズの反応と同じ子だと分かるように）。
              const MascotSpeech(
                mood: MascotMood.happy,
                line: MascotLines.interviewIntro,
              ),
              const SizedBox(height: 24),
              Text(
                l10n.interviewIntroTitle,
                style: theme.textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Text(
                l10n.interviewIntroBody,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: cs.onSurfaceVariant,
                  height: 1.6,
                ),
              ),
            ],
          ),
        ),
      ),
      actions: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FilledButton(
                onPressed: onStart,
                child: Text(l10n.interviewIntroStart),
              ),
              if (onHaveAccount != null) ...[
                const SizedBox(height: 8),
                TextButton(
                  style: TextButton.styleFrom(
                    backgroundColor: theme.scaffoldBackgroundColor,
                  ),
                  onPressed: onHaveAccount,
                  child: Text(l10n.interviewHaveAccount),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _QuestionView extends StatelessWidget {
  const _QuestionView({
    super.key,
    required this.question,
    required this.selected,
    required this.onSelect,
  });

  final _Question question;
  final String? selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 24),
          Text(
            question.textOf(l10n),
            style: theme.textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 32),
          Expanded(
            child: ListView.separated(
              itemCount: question.options.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final option = question.options[index];
                final isSelected = option.value == selected;
                return Material(
                  color: isSelected
                      ? cs.primaryContainer
                      : cs.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => onSelect(option.value),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 18,
                      ),
                      child: Row(
                        children: [
                          Icon(option.icon, color: cs.primary),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Text(
                              option.labelOf(l10n),
                              style: theme.textTheme.titleMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// ヒアリングの最後に1度だけ出す画面。回答に寄せて、アプリの考え方を伝える。
///
/// 出すのは箇条書き5点だけ。5点とも本文で、見出しは付けない。
/// 「今日の1文から」のような要約はそれ自体が何も言っておらず、読む対象が
/// 増えるだけだった。
///
/// 5点のうち3点（今の学習段階・使う場面・つまずき）は回答で切り替わる。残る
/// 2点は例文の作り（key_word）と最初のセットで、誰にも共通なので固定。
/// 使う場面の1行は「優先して届ける」と書き、「最初の例文はこの場面」と言い切らない。
/// 場面に絞れるのは premium のテーマ選択なので、それも添える。
/// free は学習単語を先に決めて場面は在庫から優先するだけなので、最初の1文が
/// 回答の場面になるのは 6〜8割（2026-12-30 prod）。
/// 1日に取れる時間の設問と、それに応じた1行は 2026-12-30 に外した
/// （回答が継続と結びつかず、アプリの動きも変えていなかったため）。
///
/// 上から順に1項目ずつフェードインさせる。5点を一度に出すと文字の壁になり、
/// どこから読むのか分からない。順に現れれば、上から1つずつ読む形になる。
class _PhilosophyView extends StatefulWidget {
  const _PhilosophyView({
    super.key,
    required this.answers,
    required this.onStart,
  });

  final Map<String, String> answers;
  final VoidCallback onStart;

  @override
  State<_PhilosophyView> createState() => _PhilosophyViewState();
}

class _PhilosophyViewState extends State<_PhilosophyView>
    with SingleTickerProviderStateMixin {
  /// 1項目ぶんの出現にかける時間と、次の項目までの間。
  static const _fade = Duration(milliseconds: 380);
  static const _stagger = Duration(milliseconds: 220);

  /// 見出し + 箇条書き5点 + ボタン。
  static const _itemCount = 7;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _stagger * (_itemCount - 1) + _fade,
  )..forward();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// [index] 番目の項目を、順番が来たらフェードインさせる。
  /// [tag] は同じ順番で出す部品が2つあるときに key を分けるためのもの。
  Widget _staggered(int index, Widget child, {String tag = ''}) {
    final total = _controller.duration!.inMilliseconds;
    final begin = (_stagger.inMilliseconds * index) / total;
    final end =
        ((_stagger.inMilliseconds * index + _fade.inMilliseconds) / total)
            .clamp(0.0, 1.0);
    final animation = CurvedAnimation(
      parent: _controller,
      curve: Interval(begin, end, curve: Curves.easeOut),
    );
    return FadeTransition(
      key: ValueKey('philosophy_stagger_$index$tag'),
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.12),
          end: Offset.zero,
        ).animate(animation),
        child: child,
      ),
    );
  }

  String _levelLine(L10n l) => switch (widget.answers['level']) {
        'chars' => l.philosophy1Chars,
        'words' => l.philosophy1Words,
        'conv' => l.philosophy1Conv,
        _ => l.philosophy1None,
      };

  String? _goalLine(L10n l) => switch (widget.answers['goal']) {
        'travel' => l.philosophyGoalTravel,
        'work' => l.philosophyGoalWork,
        'live' => l.philosophyGoalLive,
        'culture' => l.philosophyGoalCulture,
        _ => null,
      };

  String _struggleLine(L10n l) => switch (widget.answers['struggle']) {
        'script' => l.philosophy2Script,
        'tone' => l.philosophy2Tone,
        'vocab' => l.philosophy2Vocab,
        _ => l.philosophy2None,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    final bullets = <({IconData icon, String body})>[
      (icon: Icons.looks_one_outlined, body: _levelLine(l10n)),
      if (_goalLine(l10n) case final goal?)
        (icon: Icons.place_outlined, body: goal),
      (icon: Icons.key_outlined, body: l10n.philosophyKeyWord),
      (icon: Icons.flag_outlined, body: l10n.philosophyFirstSet),
      (icon: Icons.auto_fix_high_outlined, body: _struggleLine(l10n)),
    ];

    // スースーはボタンのすぐ上に固定し、箇条書きが長くても見切れさせない。
    // 文字を大きくしている人は、固定すると箇条書きの読める高さが無くなるので
    // 箇条書きの続きに置いて一緒にスクロールさせる。
    final pinMascot = MediaQuery.textScalerOf(context).scale(1) <= 1.3;
    final mascot = _staggered(
      _itemCount - 1,
      tag: '_mascot',
      // 出てきてから跳ねるよう、フェードインが終わるまで待つ。
      MascotSpeech(
        mood: MascotMood.cheer,
        line: MascotLines.interviewOutro,
        size: 72,
        delay: _controller.duration!,
      ),
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ListView(
              children: [
                _staggered(
                  0,
                  Text(
                    l10n.philosophyHeading,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: cs.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                for (final (index, bullet) in bullets.indexed) ...[
                  const SizedBox(height: 24),
                  _staggered(
                    index + 1,
                    _PhilosophyItem(icon: bullet.icon, body: bullet.body),
                  ),
                ],
                if (!pinMascot) ...[const SizedBox(height: 32), mascot],
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (pinMascot) ...[mascot, const SizedBox(height: 16)],
          _staggered(
            _itemCount - 1,
            Center(
              child: NextArrowButton(
                label: l10n.philosophyStart,
                onPressed: widget.onStart,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 文中の `**…**` で囲んだ部分を強調して描く。
///
/// 強調する語は言語ごとに変わる（語順も切れ目も違う）ので、位置は文言側
/// （arb）で持たせる。画面側で部分文字列を探すと、訳文を直すたびに強調が
/// 外れて気づけない。
class _HighlightedText extends StatelessWidget {
  const _HighlightedText(this.text, {required this.style});

  final String text;
  final TextStyle? style;

  static final _marker = RegExp(r'\*\*(.+?)\*\*');

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final spans = <InlineSpan>[];
    var index = 0;
    for (final match in _marker.allMatches(text)) {
      if (match.start > index) {
        spans.add(TextSpan(text: text.substring(index, match.start)));
      }
      spans.add(
        TextSpan(
          text: match.group(1),
          style: TextStyle(
            color: cs.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
      index = match.end;
    }
    if (index < text.length) {
      spans.add(TextSpan(text: text.substring(index)));
    }
    return Text.rich(TextSpan(style: style, children: spans));
  }
}

class _PhilosophyItem extends StatelessWidget {
  const _PhilosophyItem({
    required this.icon,
    required this.body,
  });

  final IconData icon;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: cs.primaryContainer,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 22, color: cs.onPrimaryContainer),
        ),
        const SizedBox(width: 16),
        Expanded(
          // 見出しが無いぶん、本文を読める大きさで出す。
          child: _HighlightedText(
            body,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: cs.onSurface,
              height: 1.6,
            ),
          ),
        ),
      ],
    );
  }
}
