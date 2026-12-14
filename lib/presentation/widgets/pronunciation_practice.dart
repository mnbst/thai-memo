// =============================================================================
// pronunciation_practice.dart
// 例文詳細画面の発音練習セクション。
//
// お手本を聞いたあとに自分で発声し、音節ごとに声調が合っているかを返す。
// 端末TTSからは再生位置が取れないため、お手本と同時に歌うカラオケ型ではなく
// 「聞く → 録音 → 重ねて比較」の逐次型。横軸は時間ではなく音節。
//
// 結果は語ごとに集約して見せる。文が20〜30音節になると音節をそのまま並べても
// 読めないため。語をタップするとその語のカーブを開く。
// =============================================================================

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/platform/store_platform.dart';
import '../../core/pronunciation/pass_tier.dart';
import '../../core/pronunciation/pronunciation_analyzer.dart';
import '../../core/pronunciation/pronunciation_coach.dart';
import '../../core/pronunciation/pronunciation_scorer.dart';
import '../../core/pronunciation/segment_coach.dart';
import '../../core/pronunciation/transcript_match.dart';
import '../../core/pronunciation/word_verdict.dart';
import '../../core/thai_tone_analyzer.dart';
import '../../data/models/word_breakdown.dart';
import '../../domain/sentence_tone_spans.dart';
import '../../l10n/app_localizations.dart';
import '../../services/speech_capture_service.dart';
import '../../core/theme/app_colors.dart';
import '../providers/pronunciation_provider.dart';
import '../providers/remaining_quota_provider.dart';
import '../providers/server_recognition_provider.dart';
import '../screens/paywall_screen.dart';
import '../providers/tts_provider.dart';
import 'server_recognition_consent_sheet.dart';

/// 判定の3段階に対応する色。
///
/// 「惜しい」を必ず用意する。合っている／違うの2値だと挫折するため。
Color verdictColor(ToneVerdict verdict, ColorScheme scheme) {
  switch (verdict) {
    case ToneVerdict.correct:
      return const Color(0xFF2E7D32);
    case ToneVerdict.close:
      return const Color(0xFFEF6C00);
    case ToneVerdict.wrong:
      return scheme.error;
    case ToneVerdict.unscored:
      return scheme.outline;
  }
}

String _verdictLabel(ToneVerdict verdict, L10n l10n) {
  switch (verdict) {
    case ToneVerdict.correct:
      return l10n.pronunciationVerdictCorrect;
    case ToneVerdict.close:
      return l10n.pronunciationVerdictClose;
    case ToneVerdict.wrong:
      return l10n.pronunciationVerdictWrong;
    case ToneVerdict.unscored:
      return l10n.pronunciationVerdictUnscored;
  }
}

/// 語をタップしたときに出す「通じたか」の一行。帯には出さない。
String? _recognitionLabel(WordRecognition recognition, L10n l10n) {
  switch (recognition) {
    case WordRecognition.recognized:
      return l10n.pronunciationSpeechRecognized;
    case WordRecognition.missing:
      return l10n.pronunciationSpeechMissing;
    case WordRecognition.unavailable:
      // 判定していない。判定して駄目だったことと混同させない。
      return null;
  }
}

class PronunciationPractice extends ConsumerWidget {
  const PronunciationPractice({
    super.key,
    required this.sentenceId,
    required this.words,
    required this.scope,
    this.thaiText = '',
    this.showHeader = true,
  });

  /// 保存済み例文のID。未保存（null）の例文では練習させない。
  final String? sentenceId;
  final List<WordBreakdown> words;

  /// 例文のタイ語。空白（節の切れ目）の位置を声調のお手本に反映するために要る。
  final String thaiText;

  /// 「発音してみる」の見出し行を出すか。
  /// マイクボタンから開く場合は入口の直下に出るので見出しは重複する。
  final bool showHeader;

  /// 置き場所の識別子（例: 'home_card' / 'detail'）。
  /// 同じ例文でもここが違えば判定結果は共有されない。
  final String scope;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = sentenceId;
    if (id == null) return const SizedBox.shrink();

    final spans = buildSentenceToneSpans(words, thaiText: thaiText);
    // 音節データが無い例文では練習できない。導線ごと出さない。
    if (spans.isEmpty) return const SizedBox.shrink();

    final l10n = L10n.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showHeader) ...[
          Row(
            children: [
              Icon(
                Icons.mic_none,
                size: 16,
                color: Theme.of(context).colorScheme.secondary,
              ),
              const SizedBox(width: 6),
              Text(
                l10n.pronunciationTitle,
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
        _PracticeBody(
          sentenceId: id,
          scope: scope,
          spans: spans,
          l10n: l10n,
        ),
      ],
    );
  }
}

class _PracticeBody extends ConsumerWidget {
  const _PracticeBody({
    required this.sentenceId,
    required this.scope,
    required this.spans,
    required this.l10n,
  });

  final String sentenceId;
  final String scope;
  final SentenceToneSpans spans;
  final L10n l10n;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = pronunciationControllerProvider(
      (sentenceId: sentenceId, scope: scope),
    );
    final state = ref.watch(provider);
    final controller = ref.read(provider.notifier);

    if (state.phase == PronunciationPhase.permissionDenied) {
      return _PermissionNotice(l10n: l10n);
    }

    final result =
        state.phase == PronunciationPhase.result ? state.result : null;

    // free の1日の採点回数。数え終わるまでは制限しない（押せない一瞬を作らない）。
    final isPremium = ref.watch(effectivePremiumProvider);
    final usedToday = ref.watch(pronunciationTodayCountProvider).valueOrNull;
    final remaining = isPremium || usedToday == null
        ? null
        : (freePronunciationDailyLimit - usedToday).clamp(0, 1 << 30);
    final capped = remaining == 0;

    // 結果を畳むのは「もう一度」を押したときだけにする。押しっぱなしの録音と
    // 同じボタンに載せると、押した瞬間に結果が畳まれてボタンごと動き、
    // 指を離していないのに離した扱いになる。畳む操作と話す操作は分ける。
    void collapseResult() {
      controller.reset();
      // 結果を畳むと画面が縮んで、直前まで見ていた位置が例文から大きくずれる。
      // 言い直すには例文をもう一度見たいので先頭へ戻す。
      Scrollable.maybeOf(context)?.position.animateTo(
            0,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
    }

    Widget speakButton() {
      return _RecordButton(
        recording: state.phase == PronunciationPhase.recording,
        label: l10n.pronunciationHoldToSpeak,
        onStart: controller.startRecording,
        onStop: () async {
          await controller.stopAndAnalyze(
            tones: spans.tones,
            shortSyllables: spans.shortSyllables,
            syllablePoints: spans.syllablePoints,
            clauseStarts: spans.clauseStarts,
            syllableLabels: spans.syllableLabels,
            expectedWords: spans.words.map((w) => w.wordText).toList(),
          );
          if (!context.mounted) return;
          ref.invalidate(pronunciationTodayCountProvider);
        },
        l10n: l10n,
      );
    }

    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      alignment: Alignment.topCenter,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (result != null) ...[
            _ResultView(
              result: result,
              recognition: state.recognition,
              recognitionStatus: state.recognitionStatus,
              previousBestScore: state.previousBestScore,
              spans: spans,
              selectedWordIndex: state.selectedWordIndex,
              onSelectWord: controller.toggleWord,
              l10n: l10n,
            ),
            const SizedBox(height: 12),
          ],
          // 判定中はボタンの位置のまま回す。灰色の一行に差し替えると、
          // 押しても何も起きなかったように見える。
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            child: switch (state.phase) {
              PronunciationPhase.analyzing => _AnalyzingBar(l10n: l10n),
              // 結果を見ている間は、まず畳ませる。畳んでから押しっぱなしで話す。
              PronunciationPhase.result => _CollapseResultButton(
                  label: l10n.pronunciationRetry,
                  onTap: collapseResult,
                ),
              // 録音中に上限へ変わることはない（数えるのは採点のあと）。
              _ when capped => _PronunciationCapCard(l10n: l10n),
              _ => speakButton(),
            },
          ),
          if (remaining != null &&
              remaining > 0 &&
              remaining <= _remainingNoticeFrom &&
              state.phase != PronunciationPhase.result) ...[
            const SizedBox(height: 6),
            Center(
              child: Text(
                l10n.pronunciationRemainingToday(remaining),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// free の残り回数を録音ボタンの下に出し始める残数。最初から出すと練習の邪魔になる。
const int _remainingNoticeFrom = 3;

/// free が今日の採点回数を使い切ったとき、録音ボタンの位置に出すカード。
/// お手本の再生は上限の外なので、ここでは録音だけを止める。
class _PronunciationCapCard extends StatelessWidget {
  const _PronunciationCapCard({required this.l10n});

  final L10n l10n;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.gold.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.45)),
      ),
      child: Column(
        children: [
          const Icon(Icons.mic_off_outlined, color: AppColors.gold, size: 28),
          const SizedBox(height: 6),
          Text(
            l10n.pronunciationCapTitle(freePronunciationDailyLimit),
            textAlign: TextAlign.center,
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.pronunciationCapBody(freePronunciationDailyLimit),
            textAlign: TextAlign.center,
            style:
                textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.gold,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: () =>
                  PaywallScreen.show(context, source: 'pronunciation_cap'),
              child: Text(
                l10n.pronunciationCapCta,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 押しっぱなしで録音するボタン。
///
/// 無音での自動停止は入れない。タイ語は語間に無音が入りにくく、
/// 途中で切れて誤判定になる。
/// 押している間だけ録音するボタン。
///
/// 録音中は波形バーと枠の明滅で「今拾っている」ことを見せる。端末からは
/// 入力レベルが取れないので波形は実測ではなく一定周期のアニメーション。
/// 意味は「録音中」であって音量ではない。
class _RecordButton extends StatefulWidget {
  const _RecordButton({
    required this.recording,
    required this.label,
    required this.onStart,
    required this.onStop,
    required this.l10n,
  });

  final bool recording;

  /// 押していないときの文言。判定のあとは「もう一度」に変わる。
  final String label;
  final Future<void> Function() onStart;
  final Future<void> Function() onStop;
  final L10n l10n;

  @override
  State<_RecordButton> createState() => _RecordButtonState();
}

class _RecordButtonState extends State<_RecordButton>
    with SingleTickerProviderStateMixin {
  /// 波形と枠の明滅を回す。録音していない間は止めて再描画も起こさない。
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  /// アイコンと波形の置き場。切り替えで文字がずれないよう幅を固定する。
  static const double _indicatorWidth = 26;
  static const double _indicatorHeight = 18;
  static const int _barCount = 5;

  @override
  void initState() {
    super.initState();
    if (widget.recording) _pulse.repeat();
  }

  @override
  void didUpdateWidget(_RecordButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.recording == oldWidget.recording) return;
    if (widget.recording) {
      _pulse.repeat();
    } else {
      _pulse.stop();
      _pulse.value = 0;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final label =
        widget.recording ? widget.l10n.pronunciationRecording : widget.label;

    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTapDown: (_) => widget.onStart(),
        onTapUp: (_) => widget.onStop(),
        onTapCancel: () => widget.onStop(),
        child: AnimatedBuilder(
          animation: _pulse,
          builder: (context, _) {
            // 0→1→0 を1周期でなぞる明滅の位相。
            final wave = 0.5 + 0.5 * math.sin(_pulse.value * 2 * math.pi);
            return Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: widget.recording
                    ? scheme.error.withValues(alpha: 0.10 + 0.08 * wave)
                    : scheme.primary,
                borderRadius: BorderRadius.circular(14),
                // 枠は常に敷く。録音中だけ足すと高さが変わって跳ねる。
                border: Border.all(
                  width: 1.5,
                  color: widget.recording
                      ? scheme.error.withValues(alpha: 0.25 + 0.4 * wave)
                      : Colors.transparent,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: _indicatorWidth,
                    height: _indicatorHeight,
                    child: widget.recording
                        ? _buildBars(scheme)
                        : Center(
                            child: Icon(
                              Icons.mic,
                              size: 18,
                              color: scheme.onPrimary,
                            ),
                          ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    label,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: widget.recording
                              ? scheme.error
                              : scheme.onPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  /// 録音中の波形バー。バーごとに位相をずらして左から波が流れて見えるようにする。
  Widget _buildBars(ColorScheme scheme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: List.generate(_barCount, (index) {
        final phase = _pulse.value * 2 * math.pi + index * 0.8;
        final level = 0.5 + 0.5 * math.sin(phase);
        return Container(
          width: 3,
          height: 5 + (_indicatorHeight - 5) * level,
          decoration: BoxDecoration(
            color: scheme.error,
            borderRadius: BorderRadius.circular(2),
          ),
        );
      }),
    );
  }
}

/// 結果を畳んで、話せる状態へ戻すボタン。
///
/// 録音ボタンと同じ形・同じ位置に置く。ここを押すと結果が閉じ、押しっぱなしで
/// 話せる状態に戻る。
class _CollapseResultButton extends StatelessWidget {
  const _CollapseResultButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: scheme.primary,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(width: 1.5, color: Colors.transparent),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.refresh, size: 18, color: scheme.onPrimary),
              const SizedBox(width: 8),
              Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: scheme.onPrimary,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 判定中の表示。録音ボタンと同じ形・同じ位置に置き換わる。
class _AnalyzingBar extends StatelessWidget {
  const _AnalyzingBar({required this.l10n});

  final L10n l10n;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(width: 1.5, color: Colors.transparent),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: scheme.primary,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            l10n.pronunciationAnalyzing,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

class _PermissionNotice extends StatelessWidget {
  const _PermissionNotice({required this.l10n});

  final L10n l10n;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.pronunciationPermissionTitle,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 4),
        Text(
          l10n.pronunciationPermissionBody,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _ResultView extends StatelessWidget {
  const _ResultView({
    required this.result,
    required this.recognition,
    required this.recognitionStatus,
    required this.previousBestScore,
    required this.spans,
    required this.selectedWordIndex,
    required this.onSelectWord,
    required this.l10n,
  });

  final PronunciationResult result;
  final List<WordRecognition> recognition;

  /// 発音の判定が使えなかった理由コード。案内の出し分けに使う。
  final String recognitionStatus;

  /// この結果より前の、同じ例文での最高点。初めて段に届いた回かの判定に使う。
  final double? previousBestScore;
  final SentenceToneSpans spans;
  final int? selectedWordIndex;
  final void Function(int) onSelectWord;
  final L10n l10n;

  /// 音声認識まで行えた端末か。1語でも判定できていれば真。
  bool get _hasRecognition =>
      recognition.any((r) => r != WordRecognition.unavailable);

  String? get _failureMessage {
    switch (result.failure) {
      case PronunciationFailure.tooQuiet:
        return l10n.pronunciationTooQuiet;
      case PronunciationFailure.noSpeakerRange:
        return l10n.pronunciationNoSpeakerRange;
      case PronunciationFailure.noSyllables:
        return l10n.pronunciationNoSyllables;
      case PronunciationFailure.captureFailed:
        return l10n.pronunciationCaptureFailed;
      case PronunciationFailure.none:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final failure = _failureMessage;
    if (failure != null) {
      return Text(failure, style: theme.textTheme.bodySmall);
    }

    final selected = selectedWordIndex;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 抑揚が無いときは点数を出さない。平坦に読むと中平声だけが偶然合って
        // 点数が伸びるため、数字より「何をすべきか」を返す。
        if (result.isMonotone)
          Text(
            l10n.pronunciationMonotone,
            style: theme.textTheme.bodyMedium,
          )
        else
          _ScoreHeader(
            // 結果ごとに作り直して演出を1回だけ流す。語のタップで
            // 組み直されても同じ結果なら流し直さない。
            key: ObjectKey(result),
            result: result,
            previousBestScore: previousBestScore,
            recognition: recognition,
            spans: spans,
            l10n: l10n,
          ),
        const SizedBox(height: 12),
        _WordChips(
          result: result,
          recognition: recognition,
          spans: spans,
          selectedWordIndex: selectedWordIndex,
          onSelectWord: onSelectWord,
        ),
        // 判定できる端末では、色の意味は結果ヘッダの内訳が兼ねる。
        // ここに文章を足すと同じことを二度言うだけになる。
        if (!_hasRecognition) ...[
          const SizedBox(height: 8),
          RecognitionNotice(l10n: l10n, recognitionStatus: recognitionStatus),
        ],
        // サーバーで判定したときだけ、どこで判定したかを小さく添える。
        if (_hasRecognition && recognitionStatus == 'ok_server') ...[
          const SizedBox(height: 8),
          _ServerRecognitionBadge(l10n: l10n),
        ],
        if (selected != null)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),
              _WordContourCard(
                word: selected < spans.words.length
                    ? spans.words[selected]
                    : null,
                scores: _scoresOfWord(result, spans, selected),
                romans: spans.syllableRomans,
                recognition: selected < recognition.length
                    ? recognition[selected]
                    : WordRecognition.unavailable,
                l10n: l10n,
              ),
              // 声調の直し方は初回の結果には出さない。玄人向けの細かさ
              // なので、語をタップして自分から中を開いた人にだけ、
              // その語の分を1つ出す。
              if (!result.isMonotone) ...[
                const SizedBox(height: 8),
                _CoachCard(
                  tip: _coachingTipOfWord(
                    result,
                    spans,
                    recognition,
                    selected,
                  ),
                  l10n: l10n,
                ),
              ],
            ],
          )
        else ...[
          const SizedBox(height: 8),
          Text(
            l10n.pronunciationTapWordHintDetail,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}

/// 語ごとの最終判定（声調と発音を合わせたもの）を語順で返す。
List<ToneVerdict> _wordVerdicts(
  PronunciationResult result,
  SentenceToneSpans spans,
  List<WordRecognition> recognition,
) =>
    List.generate(
      spans.words.length,
      (index) => combinedWordVerdict(
        toneVerdictOfWord(_scoresOfWord(result, spans, index)),
        index < recognition.length
            ? recognition[index]
            : WordRecognition.unavailable,
      ),
    );

/// 点数のリングと、語ごとの内訳を1行にまとめた結果の見出し。
///
/// 数字だけでは「何語通じたのか」「次にどこを直すのか」が分からない。
/// 点数・通じた語数・次の1語を、この1ブロックで返す。
///
/// 出たときに一度だけ、リングを点数まで伸ばす。80点（合格）・90点
/// （タイ人レベル）に届いていれば、伸び切ったところで称号を出す。
/// その例文で初めて届いた回だけ、リングを膨らませて振動を返す。
class _ScoreHeader extends StatefulWidget {
  const _ScoreHeader({
    super.key,
    required this.result,
    required this.previousBestScore,
    required this.recognition,
    required this.spans,
    required this.l10n,
  });

  final PronunciationResult result;
  final double? previousBestScore;
  final List<WordRecognition> recognition;
  final SentenceToneSpans spans;
  final L10n l10n;

  @override
  State<_ScoreHeader> createState() => _ScoreHeaderState();
}

class _ScoreHeaderState extends State<_ScoreHeader>
    with SingleTickerProviderStateMixin {
  // 0〜0.5: リングが伸びる / 0.5〜: 称号と、初めて届いた回の演出
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  late final bool _eligible =
      canEarnPassTier(widget.result, widget.recognition);
  late final PassTier _tier =
      _eligible ? passTierOf(widget.result.overallScore) : PassTier.none;
  late final bool _firstReach = _tier != PassTier.none &&
      passTierOf(widget.previousBestScore ?? 0).index < _tier.index;

  bool _hapticFired = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onTick);
    _controller.forward();
  }

  void _onTick() {
    if (_hapticFired || _tier == PassTier.none || _controller.value < 0.5) {
      return;
    }
    _hapticFired = true;
    if (_tier == PassTier.native) {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.lightImpact();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = widget.l10n;
    final spans = widget.spans;
    final verdicts = _wordVerdicts(widget.result, spans, widget.recognition);

    int countOf(ToneVerdict verdict) =>
        verdicts.where((v) => v == verdict).length;
    final correct = countOf(ToneVerdict.correct);
    final close = countOf(ToneVerdict.close);
    final wrong = countOf(ToneVerdict.wrong);

    // 次に直す語は「ずれている」を優先し、無ければ「惜しい」を拾う。
    final focusIndex = verdicts.contains(ToneVerdict.wrong)
        ? verdicts.indexOf(ToneVerdict.wrong)
        : verdicts.indexOf(ToneVerdict.close);

    final shown = widget.result.overallScore.round();
    final goal = _goalMessage(shown, l10n);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;
        // 称号は伸び切った直後に下から出し、一言はその後に重ねる。
        final badgeIn = _interval(t, 0.55, 0.75, Curves.easeOutBack);
        final goalIn = _interval(t, 0.7, 0.85, Curves.linear);

        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _ScoreRing(
              score: widget.result.overallScore,
              t: t,
              tier: _tier,
              firstReach: _firstReach,
              marker: _eligible ? _nextLine : null,
              l10n: l10n,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_tier != PassTier.none) ...[
                    Opacity(
                      opacity: badgeIn.clamp(0.0, 1.0),
                      child: Transform.translate(
                        offset: Offset(0, 10 * (1 - badgeIn)),
                        child: _PassBadge(
                          tier: _tier,
                          prominent: _firstReach,
                          l10n: l10n,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                  ],
                  Text(
                    l10n.pronunciationSummaryRecognized(
                      correct,
                      verdicts.length,
                    ),
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  if (focusIndex >= 0) ...[
                    const SizedBox(height: 2),
                    Text(
                      l10n.pronunciationNextFocus(
                        spans.words[focusIndex].wordText,
                      ),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                  if (goal != null) ...[
                    const SizedBox(height: 2),
                    Opacity(
                      opacity: goalIn,
                      child: Text(
                        goal,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: _tier == PassTier.native
                              ? scheme.onSurfaceVariant
                              : scheme.tertiary,
                          fontWeight:
                              _tier == PassTier.native ? null : FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 10,
                    runSpacing: 2,
                    children: [
                      if (correct > 0)
                        _CountChip(
                          color: verdictColor(ToneVerdict.correct, scheme),
                          label: l10n.pronunciationCountCorrect,
                          count: correct,
                        ),
                      if (close > 0)
                        _CountChip(
                          color: verdictColor(ToneVerdict.close, scheme),
                          label: l10n.pronunciationCountClose,
                          count: close,
                        ),
                      if (wrong > 0)
                        _CountChip(
                          color: verdictColor(ToneVerdict.wrong, scheme),
                          label: l10n.pronunciationCountWrong,
                          count: wrong,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  /// 次に目指す点数。タイ人レベルに届いていれば無い。
  int? get _nextLine => switch (_tier) {
        PassTier.none => kPassScore,
        PassTier.pass => kNativeScore,
        PassTier.native => null,
      };

  /// 次の段までの残りか、タイ人レベルに届いたことの一言。
  /// 称号を出せない端末では、届かない目標を見せないよう何も出さない。
  String? _goalMessage(int shown, L10n l10n) {
    if (!_eligible) return null;
    return switch (_tier) {
      PassTier.none => l10n.pronunciationToPass(kPassScore - shown),
      PassTier.pass => l10n.pronunciationToNative(kNativeScore - shown),
      PassTier.native => _firstReach
          ? l10n.pronunciationNativeFirst(kNativeScore)
          : l10n.pronunciationNativeAgain,
    };
  }
}

double _interval(double t, double begin, double end, Curve curve) =>
    curve.transform(((t - begin) / (end - begin)).clamp(0.0, 1.0));

/// 合格・タイ人レベルの称号。
///
/// 合格は淡い翡翠、タイ人レベルは金で格を分ける。その例文で初めて届いた回は
/// 面を塗り、2回目以降は線だけにして控えめにする。語のチップ（角丸の四角）と
/// 見分けられるよう、丸い札にして背を低くする。
class _PassBadge extends StatelessWidget {
  const _PassBadge({
    required this.tier,
    required this.prominent,
    required this.l10n,
  });

  final PassTier tier;
  final bool prominent;
  final L10n l10n;

  static const _jadeInk = Color(0xFF2F6A58);
  static const _jadeLine = Color(0xFF9DB5A6);
  static const _jadeFace = Color(0xFFE2E8DF);
  static const _jadeInkDark = Color(0xFF9CCBB8);
  static const _goldLight = Color(0xFFD9B86A);
  static const _gold = Color(0xFFC39A4E);
  static const _goldDeep = Color(0xFFA8823C);
  static const _navy = Color(0xFF16243F);

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final native = tier == PassTier.native;
    final filledNative = native && prominent;

    final Color fg;
    if (native) {
      fg = filledNative ? _navy : _gold;
    } else {
      fg = dark ? _jadeInkDark : _jadeInk;
    }

    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: filledNative ? 12 : 10,
        vertical: filledNative ? 4 : 2,
      ),
      decoration: BoxDecoration(
        gradient: filledNative
            ? const LinearGradient(colors: [_goldLight, _gold, _goldDeep])
            : null,
        color: prominent && !native
            ? (dark ? _jadeInkDark.withValues(alpha: 0.14) : _jadeFace)
            : null,
        border: filledNative
            ? null
            : Border.all(
                color: native ? _gold : (dark ? _jadeInkDark : _jadeLine),
              ),
        borderRadius: BorderRadius.circular(999),
        boxShadow: filledNative
            ? const [
                BoxShadow(
                  color: Color(0x55C39A4E),
                  blurRadius: 10,
                  offset: Offset(0, 3),
                ),
              ]
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            native
                ? Icons.workspace_premium_rounded
                : Icons.check_circle_outline_rounded,
            size: filledNative ? 18 : 15,
            color: fg,
          ),
          const SizedBox(width: 4),
          Text(
            native ? l10n.pronunciationTierNative : l10n.pronunciationTierPass,
            style: (native ? textTheme.labelLarge : textTheme.labelMedium)
                ?.copyWith(
              color: fg,
              fontWeight: native ? FontWeight.w800 : FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _CountChip extends StatelessWidget {
  const _CountChip({
    required this.color,
    required this.label,
    required this.count,
  });

  final Color color;
  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          '$label $count',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
      ],
    );
  }
}

/// 点数をリングで見せる。数字だけの1行より、良し悪しが一目で分かる。
///
/// [t] は見出しの演出の進み（0〜1）。前半でリングと数字を点数まで伸ばす。
/// タイ人レベルでは後半でリングを太らせて金の濃淡で塗り、初めて届いた回は
/// 膨らませて光の粒を散らす。合格の初回は小さく膨らむだけ。
class _ScoreRing extends StatelessWidget {
  const _ScoreRing({
    required this.score,
    required this.t,
    required this.tier,
    required this.firstReach,
    required this.marker,
    required this.l10n,
  });

  final double score;
  final double t;
  final PassTier tier;
  final bool firstReach;

  /// 次に目指す点数の目盛り。無ければ打たない。
  final int? marker;
  final L10n l10n;

  static const _size = 62.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final rounded = score.round();
    final native = tier == PassTier.native;
    final reached = tier != PassTier.none;

    final fill = _interval(t, 0, 0.5, Curves.easeOutCubic);
    final shown = score * fill;

    final shine = native ? _interval(t, 0.5, 0.7, Curves.linear) : 0.0;
    final pulse = reached && firstReach
        ? math.sin(math.pi * _interval(t, 0.5, 0.72, Curves.linear))
        : 0.0;
    final scale = 1 + (native ? 0.15 : 0.07) * pulse;
    final sparkle =
        native && firstReach ? _interval(t, 0.5, 0.95, Curves.easeOut) : 0.0;
    final glowPeak = native && firstReach
        ? math.sin(math.pi * _interval(t, 0.5, 0.85, Curves.linear))
        : 0.0;
    final glow = math.max(glowPeak * 0.7, 0.3 * shine);

    return Semantics(
      label: l10n.pronunciationScore(rounded),
      child: SizedBox(
        width: _size,
        height: _size,
        child: Transform.scale(
          scale: scale,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: native
                  ? scheme.tertiary.withValues(alpha: 0.06 * shine)
                  : null,
              boxShadow: [
                if (glow > 0)
                  BoxShadow(
                    color: scheme.tertiary.withValues(alpha: glow),
                    blurRadius: 10 + 18 * glowPeak,
                    spreadRadius: 2 * glowPeak,
                  ),
              ],
            ),
            child: CustomPaint(
              painter: _ScoreRingPainter(
                progress: (shown / 100).clamp(0.0, 1.0),
                trackColor: scheme.outlineVariant,
                color: scheme.tertiary,
                shine: shine,
                marker: marker,
                markerColor: scheme.primary,
                sparkle: sparkle,
              ),
              child: Center(
                child: Text(
                  '${shown.round()}',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: Color.lerp(
                      scheme.onSurface,
                      const Color(0xFFA8823C),
                      shine,
                    ),
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ScoreRingPainter extends CustomPainter {
  _ScoreRingPainter({
    required this.progress,
    required this.trackColor,
    required this.color,
    required this.shine,
    required this.marker,
    required this.markerColor,
    required this.sparkle,
  });

  final double progress;
  final Color trackColor;
  final Color color;

  /// 0〜1。タイ人レベルで、太さと金の濃淡を足す量。
  final double shine;
  final int? marker;
  final Color markerColor;

  /// 0〜1。光の粒の進み。0 と 1 では描かない。
  final double sparkle;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = 5.0 + 2.5 * shine;
    final rect = Offset(stroke / 2, stroke / 2) &
        Size(size.width - stroke, size.height - stroke);

    canvas.drawArc(
      rect,
      0,
      math.pi * 2,
      false,
      Paint()
        ..color = trackColor
        ..strokeWidth = stroke
        ..style = PaintingStyle.stroke,
    );

    final arc = Paint()
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    if (shine > 0) {
      arc.shader = SweepGradient(
        colors: [
          Color.lerp(color, const Color(0xFFF0D58C), shine)!,
          color,
          Color.lerp(color, const Color(0xFFA8823C), shine)!,
        ],
        transform: const GradientRotation(-math.pi / 2),
      ).createShader(rect);
    } else {
      arc.color = color;
    }
    canvas.drawArc(rect, -math.pi / 2, math.pi * 2 * progress, false, arc);

    final center = size.center(Offset.zero);
    final radius = rect.width / 2;

    if (marker case final line?) {
      final angle = -math.pi / 2 + math.pi * 2 * line / 100;
      final direction = Offset(math.cos(angle), math.sin(angle));
      canvas.drawLine(
        center + direction * (radius - 5),
        center + direction * (radius + 5),
        Paint()
          ..color = markerColor
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round,
      );
    }

    // リングの縁から外へ飛んで消える光の粒。枠の外まで描く。
    if (sparkle > 0 && sparkle < 1) {
      final paint = Paint()..color = color.withValues(alpha: 1 - sparkle);
      for (var i = 0; i < 10; i++) {
        final angle = -math.pi / 2 + i * math.pi / 5 + 0.15;
        final distance = radius + 4 + 12 * sparkle + (i.isEven ? 2 : -2);
        final p = center + Offset(math.cos(angle), math.sin(angle)) * distance;
        final s = (i.isEven ? 4.0 : 2.6) * (1 - 0.5 * sparkle);
        canvas.drawPath(
          Path()
            ..moveTo(p.dx, p.dy - s)
            ..quadraticBezierTo(p.dx, p.dy, p.dx + s, p.dy)
            ..quadraticBezierTo(p.dx, p.dy, p.dx, p.dy + s)
            ..quadraticBezierTo(p.dx, p.dy, p.dx - s, p.dy)
            ..quadraticBezierTo(p.dx, p.dy, p.dx, p.dy - s),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_ScoreRingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.color != color ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.shine != shine ||
      oldDelegate.marker != marker ||
      oldDelegate.markerColor != markerColor ||
      oldDelegate.sparkle != sparkle;
}

List<SyllableScore> _scoresOfWord(
  PronunciationResult result,
  SentenceToneSpans spans,
  int wordIndex,
) {
  if (wordIndex >= spans.words.length) return const [];
  final span = spans.words[wordIndex];
  return result.syllables.where((s) => span.contains(s.syllableIndex)).toList();
}

/// 選んだ語だけの助言を1つ選ぶ。
///
/// 文全体で最多の外しではなく、**開いた語の中の**外しを見る。カーブと助言が
/// 別の語を指していると、どこを直せばいいのか分からなくなる。
CoachingTip? _coachingTipOfWord(
  PronunciationResult result,
  SentenceToneSpans spans,
  List<WordRecognition> recognition,
  int wordIndex,
) {
  if (wordIndex >= spans.words.length) return null;
  final word = spans.words[wordIndex];
  return coachingTipOf(
    _scoresOfWord(result, spans, wordIndex),
    // 語1つ分に切り出して渡す。助言側は語順の列として扱うので、
    // 添字0がこの語になる。
    recognition:
        wordIndex < recognition.length ? [recognition[wordIndex]] : const [],
    wordTexts: [word.wordText],
    // 音節の表記は文全体の音節順で引く（SyllableScore.syllableIndex が全体の順）。
    toneMarks: spans.toneMarks,
    romans: spans.syllableRomans,
    // 声調が合っているのに通じなかった語では、子音・母音のうち
    // 日本語話者が外しやすい点を、観点のグループごとに1つずつ出す。
    segmentPointsOfWord: (_) => spans.segmentPointsOfWord(wordIndex),
  );
}

/// 次の1回で直す点を出す。直すところが無ければ何も描かない。
///
/// 声調は1つだけ。子音・母音は観点のグループごとに1行ずつ並べる
/// （[SegmentGroup]）。同じ観点を並べても直せないが、観点が違えば直す場所も
/// 違うので、末子音だけで埋まらないようにする。
class _CoachCard extends StatelessWidget {
  const _CoachCard({required this.tip, required this.l10n});

  final CoachingTip? tip;
  final L10n l10n;

  /// 助言の本文。子音・母音は観点ごとに1行ずつ並べる。
  List<String> _lines(CoachingTip tip) {
    switch (tip.issue) {
      case CoachIssue.notRecognized:
        // どの音を外したかは分からない。グループごとに選んだ点が取れたときだけ、
        // その音の直し方を出す。取れなければ語を名指しするだけに留める。
        if (tip.segments.isNotEmpty) {
          return [
            for (final segment in tip.segments)
              _segmentText(segment, tip.wordText ?? '', l10n),
          ];
        }
        return [l10n.pronunciationCoachNotRecognized(tip.wordText ?? '')];
      case CoachIssue.shape:
        switch (tip.tone) {
          case ThaiTone.mid:
            return [l10n.pronunciationCoachShapeMid];
          case ThaiTone.low:
            return [l10n.pronunciationCoachShapeLow];
          case ThaiTone.falling:
            return [l10n.pronunciationCoachShapeFalling];
          case ThaiTone.high:
            return [l10n.pronunciationCoachShapeHigh];
          case ThaiTone.rising:
            return [l10n.pronunciationCoachShapeRising];
          case ThaiTone.unknown:
          case null:
            // coachingTipOf が除外しているので到達しない。
            return const [''];
        }
      case CoachIssue.step:
        final tone = tip.tone!.displayName(l10n);
        return [
          switch (tip.stepAdvice) {
            CoachStepAdvice.up => l10n.pronunciationCoachStepUp(tone),
            CoachStepAdvice.down => l10n.pronunciationCoachStepDown(tone),
            CoachStepAdvice.same => l10n.pronunciationCoachStepSame(tone),
            CoachStepAdvice.riseFromLow => l10n.pronunciationCoachStepRising,
          },
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final tip = this.tip;
    if (tip == null) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: cs.primaryContainer.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lightbulb_outline, size: 18, color: cs.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      l10n.pronunciationCoachLead,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                    // ローマ字を優先する。声調記号（◌้）は表記の知識が要るが、
                    // ローマ字は声調が母音の上に直接乗るので、どの音をどう
                    // 動かすのかがそのまま読める。取れない語では記号に落ちる。
                    if (_syllableLabel(tip).isNotEmpty) ...[
                      const SizedBox(width: 6),
                      _ToneMarkChip(label: _syllableLabel(tip)),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                for (final line in _lines(tip))
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      line,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: cs.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 子音・母音の直し方を1行にする。
///
/// 2音節以上の語では**音節を名指しする**（[SegmentPoint.syllableText]）。
/// 語だけを指すと、どの音節のことか分からない。
String _segmentText(SegmentPoint point, String wordText, L10n l10n) {
  final word = point.syllableText.isEmpty ? wordText : point.syllableText;
  switch (point.issue) {
    case SegmentIssue.unaspirated:
      return l10n.pronunciationSegmentUnaspirated(
        word,
        point.label,
        point.aspirated,
      );
    case SegmentIssue.finalStop:
      switch (point.sound) {
        case 'p':
          return l10n.pronunciationSegmentFinalP(word);
        case 'k':
          return l10n.pronunciationSegmentFinalK(word);
        default:
          return l10n.pronunciationSegmentFinalT(word);
      }
    case SegmentIssue.ngInitial:
      return l10n.pronunciationSegmentNgInitial(word);
    case SegmentIssue.finalNasal:
      switch (point.sound) {
        case 'ng':
          return l10n.pronunciationSegmentFinalNg(word);
        case 'm':
          return l10n.pronunciationSegmentFinalM(word);
        default:
          return l10n.pronunciationSegmentFinalN(word);
      }
    case SegmentIssue.thaiVowel:
      switch (point.vowel) {
        case ThaiVowelSound.ae:
          return l10n.pronunciationSegmentVowelAe(word);
        case ThaiVowelSound.oe:
          return l10n.pronunciationSegmentVowelOe(word);
        case ThaiVowelSound.aw:
          return l10n.pronunciationSegmentVowelAw(word);
        case ThaiVowelSound.ue:
        case null:
          return l10n.pronunciationSegmentVowelUe(word);
      }
  }
}

/// コーチングが指した音節をどう見せるか。
///
/// ローマ字が取れていればそれ。無ければタイ文字の声調記号を点線円（U+25CC）に
/// 載せる（結合文字なので、単独で置くと土台を失って崩れる）。
String _syllableLabel(CoachingTip tip) {
  if (tip.roman.isNotEmpty) return tip.roman;
  if (tip.toneMark.isNotEmpty) return '◌${tip.toneMark}';
  return '';
}

/// コーチングが指した音節を1つ表示する。
class _ToneMarkChip extends StatelessWidget {
  const _ToneMarkChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelMedium?.copyWith(color: cs.primary),
      ),
    );
  }
}

/// 語ごとの判定をチップで並べる。
///
/// 判定色は面と枠に出す。3pxの帯だけでは「押せる」ことも「どの語のことか」も
/// 伝わらない。
class _WordChips extends StatelessWidget {
  const _WordChips({
    required this.result,
    required this.recognition,
    required this.spans,
    required this.selectedWordIndex,
    required this.onSelectWord,
  });

  final PronunciationResult result;
  final List<WordRecognition> recognition;
  final SentenceToneSpans spans;
  final int? selectedWordIndex;
  final void Function(int) onSelectWord;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final verdicts = _wordVerdicts(result, spans, recognition);

    return Wrap(
      spacing: 7,
      runSpacing: 7,
      children: List.generate(spans.words.length, (index) {
        final span = spans.words[index];
        final color = verdictColor(verdicts[index], scheme);
        final selected = selectedWordIndex == index;

        return InkWell(
          onTap: () => onSelectWord(index),
          borderRadius: BorderRadius.circular(11),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.fromLTRB(10, 6, 10, 7),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(11),
              color: color.withValues(alpha: selected ? 0.18 : 0.08),
              border: Border.all(
                color: color.withValues(alpha: selected ? 1 : 0.4),
                width: selected ? 1.5 : 1,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(span.wordText, style: theme.textTheme.bodyLarge),
                // 発音表記。色で「直せ」と言われても、読み方が出ていなければ
                // 何を直すのか分からない。
                if (span.pronunciation.isNotEmpty)
                  Text(
                    span.pronunciation,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
        );
      }),
    );
  }
}

/// 発音（子音・母音）を判定できなかった端末への案内。
///
/// **直せるものは直し方まで出す。** タイ語の音声入力が入っていない端末が
/// 大半で、これは端末の設定で直る。「非対応です」で終わらせると、直せる人まで
/// 諦める。
@visibleForTesting
class RecognitionNotice extends ConsumerStatefulWidget {
  const RecognitionNotice({
    super.key,
    required this.l10n,
    required this.recognitionStatus,
  });

  final L10n l10n;
  final String recognitionStatus;

  @override
  ConsumerState<RecognitionNotice> createState() => _RecognitionNoticeState();
}

class _RecognitionNoticeState extends ConsumerState<RecognitionNotice> {
  /// Android でタイ語の端末内認識がどうなっているか。調べ終わるまで null。
  ///
  /// 機種ごとに認識サービスが違い、タイ語を持たないものもある。ダウンロードで
  /// 直らない端末にボタンを出さないため、案内の前に聞く。
  String? _support;

  L10n get l10n => widget.l10n;

  bool get _androidNoAsset =>
      widget.recognitionStatus == 'no_on_device_asset' &&
      StorePlatform.current == StorePlatform.googlePlay;

  /// iOS で端末内のタイ語認識データが無く、サーバー判定にまだ同意していない。
  /// ダウンロードが iOS 側で止まったまま進まない人がいるため、逃げ道を出す。
  bool get _offerServer =>
      widget.recognitionStatus == 'no_on_device_asset' &&
      StorePlatform.current == StorePlatform.appStore &&
      ref.watch(serverRecognitionProvider) != true;

  /// ダウンロードを頼んでいる最中。二度押しで依頼を重ねないため。
  bool _downloading = false;

  @override
  void initState() {
    super.initState();
    _checkSupport();
  }

  @override
  void didUpdateWidget(RecognitionNotice oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.recognitionStatus != widget.recognitionStatus) {
      _support = null;
      _checkSupport();
    }
  }

  Future<void> _checkSupport() async {
    if (!_androidNoAsset) return;
    String support;
    try {
      support =
          await ref.read(speechCaptureServiceProvider).recognitionSupport();
    } catch (_) {
      support = 'unknown';
    }
    if (mounted) setState(() => _support = support);
  }

  /// 文言と、手順（無ければ null）。
  (String, String?) get _notice {
    switch (widget.recognitionStatus) {
      case 'no_on_device_asset' when _androidNoAsset:
        return switch (_support) {
          // 調べ終わるまでは、ボタンを指す手順を出さない。
          null => (l10n.pronunciationSpeechNoAsset, null),
          'unsupported' => (l10n.pronunciationSpeechThaiUnsupported, null),
          'pending' => (
              l10n.pronunciationSpeechNoAsset,
              l10n.pronunciationSpeechDownloadPending
            ),
          'installed' => (l10n.pronunciationSpeechReady, null),
          // downloadable／unknown。unknown でも試せるようにボタンは出す。
          _ => (
              l10n.pronunciationSpeechNoAsset,
              l10n.pronunciationSpeechNoAssetHow(StorePlatform.current.id),
            ),
        };
      case 'no_on_device_asset':
        return (
          l10n.pronunciationSpeechNoAsset,
          l10n.pronunciationSpeechNoAssetHow(StorePlatform.current.id),
        );
      case 'server_failed':
        return (l10n.pronunciationServerFailed, null);
      case 'language_unsupported':
        return (l10n.pronunciationSpeechThaiUnsupported, null);
      case 'auth_denied':
        // 音声認識だけの許可があるのは iOS だけ。
        return (
          l10n.pronunciationSpeechAuthDenied,
          l10n.pronunciationSpeechAuthDeniedHow,
        );
      case 'android_unsupported':
        return (l10n.pronunciationSpeechAndroid, null);
      default:
        return (l10n.pronunciationSpeechUnavailable, null);
    }
  }

  /// 案内の下に出すボタン。設定の場所を文で探させず、押せば済むようにする。
  (String, Future<void> Function())? get _action {
    if (widget.recognitionStatus == 'auth_denied') {
      return (l10n.pronunciationPermissionOpenSettings, _openSettings);
    }
    if (_offerServer) {
      return (l10n.pronunciationServerUse, _useServer);
    }
    if (_androidNoAsset &&
        (_support == 'downloadable' || _support == 'unknown')) {
      return (l10n.pronunciationSpeechDownload, _downloadModel);
    }
    return null;
  }

  Future<void> _openSettings() async {
    try {
      await launchUrl(Uri.parse('app-settings:'));
    } catch (_) {
      // 開けなくても手順は文で出している。
    }
  }

  Future<void> _useServer() async {
    final messenger = ScaffoldMessenger.of(context);
    final agreed = await showServerRecognitionConsentSheet(context);
    if (!agreed) return;
    await ref.read(serverRecognitionProvider.notifier).set(true);
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.pronunciationServerEnabled)),
    );
  }

  Future<void> _downloadModel() async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _downloading = true);
    String status;
    try {
      status = await ref
          .read(speechCaptureServiceProvider)
          .downloadRecognitionModel();
    } catch (_) {
      status = 'failed';
    }
    if (mounted) setState(() => _downloading = false);
    final message = switch (status) {
      'success' => l10n.pronunciationSpeechDownloadDone,
      'scheduled' => l10n.pronunciationSpeechDownloadScheduled,
      'started' || 'requested' => l10n.pronunciationSpeechDownloadStarted,
      _ => l10n.pronunciationSpeechDownloadFailed,
    };
    messenger.showSnackBar(SnackBar(content: Text(message)));
    if (!mounted || status == 'failed') return;
    // 頼めたらボタンを引っ込め、ダウンロード中の案内に替える。
    setState(() => _support = status == 'success' ? 'installed' : 'pending');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final (message, how) = _notice;
    final action = _action;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(message, style: style),
        if (how != null) ...[
          const SizedBox(height: 2),
          Text(how, style: style),
        ],
        if (_offerServer) ...[
          const SizedBox(height: 8),
          Text(l10n.pronunciationServerOffer, style: style),
        ],
        if (action != null)
          TextButton.icon(
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              visualDensity: VisualDensity.compact,
            ),
            icon: _offerServer
                ? const Icon(Icons.cloud_outlined, size: 18)
                : null,
            onPressed: _downloading ? null : action.$2,
            label: Text(action.$1),
          ),
      ],
    );
  }
}

/// サーバーで判定した結果に添える小さな表示。端末内で判定したときは出さない。
class _ServerRecognitionBadge extends StatelessWidget {
  const _ServerRecognitionBadge({required this.l10n});

  final L10n l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    return Row(
      children: [
        Icon(Icons.cloud_done_outlined, size: 14, color: color),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            l10n.pronunciationServerBadge,
            style: theme.textTheme.bodySmall?.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}

/// 声調の形を1文字で示す。カーブだけでは「下降声」と読めないため、
/// 音節ごとの見出しに声調名と並べて出す。
String _toneArrow(ThaiTone tone) {
  switch (tone) {
    case ThaiTone.mid:
      return '→';
    case ThaiTone.low:
      return '↘';
    case ThaiTone.falling:
      return '⤵';
    case ThaiTone.high:
      return '↗';
    case ThaiTone.rising:
      return '⤴';
    case ThaiTone.unknown:
      return '';
  }
}

/// 選択した語のお手本カーブと自分のカーブを重ねて出す。
///
/// 図だけでは「どこがどう違うのか」までしか分からないので、同じカードから
/// お手本を聞けるようにする。耳で確かめられると判定に納得できる。
class _WordContourCard extends ConsumerWidget {
  const _WordContourCard({
    required this.word,
    required this.scores,
    required this.romans,
    required this.recognition,
    required this.l10n,
  });

  /// 開いている語。読み上げと見出しに使う。
  final WordToneSpan? word;
  final List<SyllableScore> scores;

  /// 文全体の音節ローマ字（[SyllableScore.syllableIndex] で引く）。
  final List<String> romans;
  final WordRecognition recognition;
  final L10n l10n;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (scores.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final recognitionLabel = _recognitionLabel(recognition, l10n);
    final text = word?.wordText ?? '';

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text.rich(
                  TextSpan(
                    text: text,
                    children: [
                      if ((word?.pronunciation ?? '').isNotEmpty)
                        TextSpan(
                          text: '  ${word!.pronunciation}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                  style: theme.textTheme.titleSmall,
                ),
              ),
              if (text.isNotEmpty)
                TextButton.icon(
                  onPressed: () => unawaited(
                    ref.read(ttsServiceProvider).speak(text),
                  ),
                  icon: const Icon(Icons.volume_up, size: 18),
                  label: Text(l10n.pronunciationListenModelWord),
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              _LegendDot(
                  color: scheme.outline, label: l10n.pronunciationReference),
              const SizedBox(width: 12),
              _LegendDot(color: scheme.primary, label: l10n.pronunciationYours),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 80,
            width: double.infinity,
            child: CustomPaint(
              painter: _ContourPainter(
                scores: scores,
                referenceColor: scheme.outline,
                userColor: scheme.primary,
              ),
            ),
          ),
          const SizedBox(height: 6),
          // 音節ごとの見出し。カーブの列と横位置を合わせる。
          Row(
            children: scores.map((score) {
              final roman = score.syllableIndex < romans.length
                  ? romans[score.syllableIndex]
                  : '';
              final arrow = _toneArrow(score.tone);
              return Expanded(
                child: Column(
                  children: [
                    if (roman.isNotEmpty)
                      Text(
                        roman,
                        style: theme.textTheme.labelSmall
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    Text(
                      '${score.tone.displayName(l10n)}'
                      '${arrow.isEmpty ? '' : ' $arrow'}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      _verdictLabel(score.verdict, l10n),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: verdictColor(score.verdict, scheme),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
          // 判定は1つにまとめてあるので、どちらの軸を外したかはここで分ける。
          if (recognitionLabel != null) ...[
            const SizedBox(height: 6),
            Text(
              recognitionLabel,
              style: theme.textTheme.bodySmall?.copyWith(
                color: recognition == WordRecognition.missing
                    ? scheme.error
                    : scheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 10, height: 3, color: color),
        const SizedBox(width: 4),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

/// 音節を横に並べ、お手本と録音のピッチを重ねて描く。
///
/// 横軸は時間ではなく音節。TTSから再生位置が取れないため、時間軸で並べても
/// お手本と揃わない。
class _ContourPainter extends CustomPainter {
  _ContourPainter({
    required this.scores,
    required this.referenceColor,
    required this.userColor,
  });

  final List<SyllableScore> scores;
  final Color referenceColor;
  final Color userColor;

  /// 縦軸に取るピッチの範囲（正規化済みの単位）。
  static const double _yRange = 1.5;

  /// 上下に空ける余白。範囲の端まで出た線は枠の外へ半分はみ出して切れて見える。
  /// 線の太さ分だけ内側に寄せる。
  static const double _yInset = 4;

  @override
  void paint(Canvas canvas, Size size) {
    if (scores.isEmpty) return;

    final syllableWidth = size.width / scores.length;
    final usableHeight = math.max(0.0, size.height - _yInset * 2);

    double yOf(double value) {
      final clamped = value.clamp(-_yRange, _yRange);
      return _yInset + usableHeight * (0.5 - clamped / (_yRange * 2));
    }

    // 中心線。
    final centerPaint = Paint()
      ..color = referenceColor.withValues(alpha: 0.25)
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(0, yOf(0)),
      Offset(size.width, yOf(0)),
      centerPaint,
    );

    for (var i = 0; i < scores.length; i++) {
      final left = syllableWidth * i;

      // 音節の区切り線。
      if (i > 0) {
        canvas.drawLine(
          Offset(left, 0),
          Offset(left, size.height),
          Paint()
            ..color = referenceColor.withValues(alpha: 0.2)
            ..strokeWidth = 1,
        );
      }

      _drawSeries(
        canvas,
        scores[i].referenceValues,
        left,
        syllableWidth,
        yOf,
        Paint()
          ..color = referenceColor
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round,
      );
      _drawSeries(
        canvas,
        scores[i].queryValues,
        left,
        syllableWidth,
        yOf,
        Paint()
          ..color = userColor
          ..strokeWidth = 2.5
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  void _drawSeries(
    Canvas canvas,
    List<double> values,
    double left,
    double width,
    double Function(double) yOf,
    Paint paint,
  ) {
    if (values.length < 2) return;

    // 音節1つぶんの幅に、点数によらず均等に割り付ける。録音側は
    // 対応づいたフレーム数が音節ごとに違うため、正規化した位置で描く。
    final path = Path();
    for (var i = 0; i < values.length; i++) {
      final x = left + width * (i / (values.length - 1));
      // 端が枠線と重ならないように少しだけ内側に寄せる。
      final inset = math.min(2.0, width / 4);
      final adjusted = left + inset + (x - left) * (width - inset * 2) / width;
      final y = yOf(values[i]);
      if (i == 0) {
        path.moveTo(adjusted, y);
      } else {
        path.lineTo(adjusted, y);
      }
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_ContourPainter oldDelegate) =>
      oldDelegate.scores != scores ||
      oldDelegate.referenceColor != referenceColor ||
      oldDelegate.userColor != userColor;
}
