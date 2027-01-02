import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/backend_api_service.dart';
import '../../data/models/vocab_test_step.dart';
import '../../l10n/app_localizations.dart';
import '../providers/analytics_provider.dart';
import '../providers/remaining_quota_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/vocab_cap_sheet.dart';
import '../widgets/next_arrow_button.dart';

/// 語彙テスト。4択でいまの語彙量を測り、estimated_vocab の出発点を決める。
///
/// 出題は1段（6問）ずつサーバーが返す。全員1段目から始め、通過すれば上の段へ
/// 進む（正答数によって1〜2段飛ばし、飛んだ先で落ちたら飛ばした段へ戻る。
/// サーバーの uvm.TestLadderV2）。初心者は1段目で落ちて6問で終わる。
/// 長いと最初の例文に辿り着く前に離脱するので、「ここで終える」でいつでも
/// 止められ、それまでに通過した段で測る。
///
/// ヒアリングの申告レベルは渡さない。語彙スコアは測定だけで決める。
///
/// 正解はサーバーにしか無い。選んだ index を送り返して採点してもらう。
class VocabTestScreen extends ConsumerStatefulWidget {
  static const routeName = 'vocab_test';

  const VocabTestScreen({
    super.key,
    required this.source,
    this.onFinished,
    this.api,
  });

  /// 分析用の入口（onboarding / settings）。
  final String source;

  /// 閉じるときに一度だけ呼ぶ。測った語彙数（受けずに閉じたら null）。
  final void Function(int? vocab)? onFinished;

  /// 差し替え用（テスト）。既定はこの画面が自分で作る。
  final BackendApiService? api;

  @override
  ConsumerState<VocabTestScreen> createState() => _VocabTestScreenState();
}

enum _Phase { intro, loading, question, result, error }

class _VocabTestScreenState extends ConsumerState<VocabTestScreen> {
  late final BackendApiService _api = widget.api ??
      BackendApiService(lang: () => ref.read(appLanguageProvider).code);

  _Phase _phase = _Phase.intro;
  VocabTestStep? _step;

  /// 上限シートを結果画面で一度だけ出す。
  bool _capSheetScheduled = false;

  /// いま出している設問の位置（段の中）。
  int _index = 0;

  /// 段の回答。選んだ選択肢の index。「わからない」は -1。
  final List<int> _answers = [];

  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    unawaited(_log('start'));
  }

  Future<void> _log(String action, {int? value}) => ref
      .read(analyticsServiceProvider)
      .logVocabTest(action: action, source: widget.source, value: value);

  Future<void> _start() => _call(() => _api.startVocabTest());

  /// 「ここで終える」。いまの段は採点せず、通過した段までで測ってもらう。
  bool _quitting = false;

  Future<void> _quit() {
    if (_phase != _Phase.question) return Future.value();
    _quitting = true;
    final stage = _step?.stage;
    return _call(() => _api.quitVocabTest(stage: stage));
  }

  Future<void> _submit() {
    final answers = List<int>.from(_answers);
    final stage = _step?.stage;
    return _call(() => _api.submitVocabTest(answers, stage: stage));
  }

  /// 直前に失敗した通信。エラー画面の再試行で同じものを送り直す。
  ///
  /// 以前は再試行が常に _start だったので、段の送信が通信断で落ちただけでも
  /// テストが最初からやり直しになり、月1回の受験権まで1つ消えていた。
  Future<VocabTestStep> Function()? _retry;

  /// 通信と状態遷移。段が返れば設問へ、done なら結果へ。
  Future<void> _call(Future<VocabTestStep> Function() request) async {
    setState(() => _phase = _Phase.loading);
    try {
      final step = await request();
      if (!mounted) return;
      // 1段も通過せずに終えた。測れていないので結果は出さずに閉じる。
      if (step.done && !step.measured) {
        _leaveLogged = true;
        unawaited(_log('quit', value: 0));
        widget.onFinished?.call(null);
        return;
      }
      setState(() {
        _step = step;
        _index = 0;
        _answers.clear();
        _phase = step.done ? _Phase.result : _Phase.question;
      });
      if (step.done) {
        unawaited(_log(_quitting ? 'quit' : 'complete', value: step.vocab));
      } else {
        unawaited(_log('stage', value: step.stage));
      }
    } on VocabTestUnavailableException catch (e) {
      // プレミアム限定・月1回・セッション切れ。送り直しても同じ結果にしか
      // ならないので再試行は出さない。サーバーの理由は日本語だけなので、
      // ほかの言語ではコードから訳す。
      _fail(_unavailableMessage(e), retry: null);
    } catch (e) {
      debugPrint('語彙テストのエラー: $e');
      _fail('', retry: request);
    }
  }

  String _unavailableMessage(VocabTestUnavailableException e) {
    if (!mounted) return '';
    final l10n = L10n.of(context);
    if (Localizations.localeOf(context).languageCode == 'ja' &&
        e.message.isNotEmpty) {
      return e.message;
    }
    return switch (e.code) {
      'permission-denied' => l10n.vocabTestPremiumOnly,
      'resource-exhausted' => l10n.vocabTestLimitReached,
      'failed-precondition' => l10n.vocabTestSessionExpired,
      _ => '',
    };
  }

  /// [message] が空なら [L10n.vocabTestError] を出す。
  void _fail(String message,
      {required Future<VocabTestStep> Function()? retry}) {
    if (!mounted) return;
    setState(() {
      _errorMessage = message;
      _retry = retry;
      _phase = _Phase.error;
    });
    unawaited(_log('error'));
  }

  /// 回答を1つ記録する。段の最後なら送信する。
  void _answer(int choice) {
    // 2本指で選択肢を同時に叩くと、同じフレームで2回呼ばれて段の問数を超える。
    // 超えた分だけ _submit が重なり、2本目は「次の段の設問を前の段の回答で
    // 採点する」ことになる。設問が出ている間だけ受け付ける。
    if (_phase != _Phase.question) return;
    _answers.add(choice);
    final total = _step?.questions.length ?? 0;
    if (_answers.length >= total) {
      unawaited(_submit());
      return;
    }
    setState(() => _index = _answers.length);
  }

  /// 画面を出るときのイベントを一度だけ送る。
  ///
  /// 出口は「ボタンで閉じる」と「戻る（PopScope）」の2つあり、前者は後者を
  /// 誘発する（onFinished の実体が Navigator.pop）。両方で送ると完了1回が
  /// skip としても数えられ、離脱率が読めなくなる。
  ///
  /// complete / error は到達した時点で送っているので、ここでは足さない。
  bool _leaveLogged = false;

  void _logLeave() {
    if (_leaveLogged) return;
    _leaveLogged = true;
    final event = switch (_phase) {
      _Phase.intro => 'skip', // 測らずに離脱
      _Phase.question || _Phase.loading => 'abandon', // 測っている途中で離脱
      _Phase.result || _Phase.error => null, // 到達時に記録済み
    };
    if (event != null) unawaited(_log(event));
  }

  void _close({int? vocab}) {
    _logLeave();
    widget.onFinished?.call(vocab);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) _logLeave();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.vocabTestTitle),
          // 前の画面へ戻るのではなくテストをやめて閉じるので ✕ にする。
          // 結果では「閉じる」ボタンと重なり、結果や上限シートを見ずに
          // 抜けられてしまうので出さない。
          automaticallyImplyLeading: false,
          leading: _phase == _Phase.result
              ? null
              : IconButton(
                  icon: const Icon(Icons.close),
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  onPressed: () => Navigator.maybePop(context),
                ),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            // どの画面も Spacer で上下に寄せる作りなので、そのままだと
            // 小さい端末や文字サイズを上げた設定で RenderFlex overflow になる。
            // 縦に収まるうちは今までどおり寄せ、溢れたらスクロールへ逃がす。
            child: _fitOrScroll(switch (_phase) {
              _Phase.intro => _buildIntro(l10n),
              _Phase.loading =>
                const Center(child: CircularProgressIndicator()),
              _Phase.question => _buildQuestion(l10n),
              _Phase.result => _buildResult(l10n),
              _Phase.error => _buildError(l10n),
            }),
          ),
        ),
      ),
    );
  }

  /// 画面いっぱいに収まるならそのまま、溢れるならスクロールさせる。
  ///
  /// ConstrainedBox の minHeight で「最低でも画面の高さ」を与えるので、
  /// 中の Spacer は今までどおり効く。中身がそれを超えたぶんだけ伸びる。
  Widget _fitOrScroll(Widget child) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: IntrinsicHeight(child: child),
        ),
      ),
    );
  }

  Widget _buildIntro(L10n l10n) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Spacer(),
        Icon(Icons.straighten, size: 48, color: theme.colorScheme.primary),
        const SizedBox(height: 24),
        Text(l10n.vocabTestIntroBody, style: theme.textTheme.bodyLarge),
        const SizedBox(height: 16),
        Text(
          l10n.vocabTestIntroNote,
          style: theme.textTheme.bodySmall
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        const Spacer(),
        FilledButton(
          onPressed: _start,
          child: Text(l10n.vocabTestStart),
        ),
        // オンボーディングでも受けずに進める。必須にすると途中でアプリごと
        // 閉じられ、初回の例文まで届かない人が出ていた。
        TextButton(
          onPressed: _close,
          child: Text(l10n.commonLater),
        ),
      ],
    );
  }

  Widget _buildQuestion(L10n l10n) {
    final step = _step;
    if (step == null || _index >= step.questions.length) {
      return const Center(child: CircularProgressIndicator());
    }
    return _questionBody(l10n, step, step.questions[_index]);
  }

  /// 進捗は段をまたいで通しで数える。
  ///
  /// 段の中（1〜6問目）で出すと、段が変わるたびにバーが満杯からゼロへ戻る。
  /// 段は最大 TestStages 段あり、実力があるほど多くの段を通るので、上の層ほど
  /// 巻き戻しを何度も見ることになる。stage と totalStages はサーバーから
  /// 届いているので、それで全体の中の位置を出す。
  ///
  /// 分子を段から作るのは、通信のやり直しで段が再送されても値が戻らない
  /// ようにするため（画面側でカウンタを持つとそこでずれる）。
  ///
  /// 段を飛ばしたあと落ちると、飛ばした段へ戻る。そのままだとバーが
  /// 巻き戻るので、それまでの最大より下げない。
  double _progress(VocabTestStep step) {
    final perStage = step.questions.length;
    if (perStage == 0) return 0;
    final within = (_index + 1) / perStage;
    if (step.totalStages <= 0) return within;
    final value = ((step.stage + within) / step.totalStages).clamp(0.0, 1.0);
    _maxProgress = value > _maxProgress ? value : _maxProgress;
    return _maxProgress;
  }

  double _maxProgress = 0;

  Widget _questionBody(
      L10n l10n, VocabTestStep step, VocabTestQuestion question) {
    final theme = Theme.of(context);
    // 何問目かも通し。段の中の番号だと 1〜6 を何度も繰り返すことになる。
    // 段が飛ぶので、サーバーが数えた「これまでに答えた数」を使う。
    final asked =
        (step.answered ?? step.stage * step.questions.length) + _index + 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LinearProgressIndicator(value: _progress(step)),
        const SizedBox(height: 8),
        Text(
          l10n.vocabTestProgress(asked),
          style: theme.textTheme.bodySmall
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 32),
        Text(
          l10n.vocabTestQuestion,
          style: theme.textTheme.bodyMedium
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 12),
        Text(
          question.word,
          style: theme.textTheme.displaySmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 32),
        for (var i = 0; i < question.choices.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: OutlinedButton(
              onPressed: () => _answer(i),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(question.choices[i]),
              ),
            ),
          ),
        const Spacer(),
        // 当てずっぽうを誘わない。推測は測定値を押し上げるだけで本人が損をする。
        TextButton(
          onPressed: () => _answer(-1),
          child: Text(l10n.vocabTestDontKnow),
        ),
        TextButton(
          onPressed: _quit,
          style: TextButton.styleFrom(
            foregroundColor: theme.colorScheme.onSurfaceVariant,
          ),
          child: Text(l10n.vocabTestQuit),
        ),
      ],
    );
  }

  Widget _buildResult(L10n l10n) {
    final theme = Theme.of(context);
    final step = _step;
    final vocab = step?.vocab ?? 0;

    // free_capped はサーバーが測定値だけで立てるので、プレミアムには出さない。
    // free は直後の同期でスコアが100へ下がるため、まとめクイズ後と同じ
    // 上限シート（テスト版）を結果の上に重ねて、見落とされない形で伝える。
    if (!_capSheetScheduled &&
        (step?.freeCapped ?? false) &&
        !ref.watch(effectivePremiumProvider)) {
      _capSheetScheduled = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          unawaited(VocabCapSheet.showIfDue(context, testedVocab: vocab));
        }
      });
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Spacer(),
        Text(
          l10n.vocabTestResultTitle,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.vocabTestResultVocab(vocab),
          textAlign: TextAlign.center,
          style: theme.textTheme.displaySmall
              ?.copyWith(color: theme.colorScheme.primary),
        ),
        const SizedBox(height: 24),
        Text(l10n.vocabTestResultBody, style: theme.textTheme.bodyMedium),
        // 上のシートを閉じたあとも、スコアが100に下がることを結果に残す。
        if ((step?.freeCapped ?? false) &&
            !ref.watch(effectivePremiumProvider)) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.secondaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline,
                    size: 20, color: theme.colorScheme.onSecondaryContainer),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.vocabTestResultFreeCap(vocab),
                    style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSecondaryContainer),
                  ),
                ),
              ],
            ),
          ),
        ],
        const Spacer(),
        // 初回は最初の例文へ続く。設定から受けたときは元の画面に戻るだけ。
        if (widget.source == 'onboarding')
          Center(
            child: NextArrowButton(
              label: l10n.quickGuideStartLearning,
              onPressed: () => _close(vocab: vocab),
            ),
          )
        else
          FilledButton(
            onPressed: () => _close(vocab: vocab),
            child: Text(l10n.vocabTestResultClose),
          ),
      ],
    );
  }

  Widget _buildError(L10n l10n) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Spacer(),
        Icon(Icons.error_outline, size: 40, color: theme.colorScheme.error),
        const SizedBox(height: 16),
        Text(
          _errorMessage.isEmpty ? l10n.vocabTestError : _errorMessage,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium,
        ),
        const Spacer(),
        if (_retry case final retry?)
          FilledButton(
            onPressed: () => _call(retry),
            child: Text(l10n.vocabTestRetry),
          ),
        TextButton(
          onPressed: _close,
          child: Text(l10n.vocabTestResultClose),
        ),
      ],
    );
  }
}
