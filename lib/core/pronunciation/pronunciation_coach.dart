// =============================================================================
// pronunciation_coach.dart
// 採点結果から「次の1回で何を直すか」を1つだけ選ぶ。
//
// 外した音節を全部並べても直せない。人が1回の言い直しで意識できるのは1点なので、
// **最も多く外している (声調 × 外し方) を1つだけ返す**。
//
// 外し方の軸は採点が使っている2つ（形・入り方）をそのまま使う。ここで新しい
// 基準を作ると、帯の色と助言が食い違う。
// =============================================================================

import '../thai_tone_analyzer.dart';
import 'pronunciation_scorer.dart';
import 'segment_coach.dart';
import 'transcript_match.dart';

/// 何を外しているか。
enum CoachIssue {
  /// 声調の形（上がる／下がる）が出ていない。
  shape,

  /// 直前の音節からの入り方（高く入るか低く入るか）が逆。
  step,

  /// 声調は外していないが、その語が聞き取られなかった。
  notRecognized,
}

/// [CoachIssue.step] で何と言うか。
enum CoachStepAdvice {
  /// 直前の音より高いところから入る。
  up,

  /// 直前の音より低いところから入る。
  down,

  /// 直前の音と同じくらいの高さから入る。
  same,

  /// 低いところから入って上げ切る（上昇声）。
  riseFromLow,
}

/// 次の1回で直す点。
class CoachingTip {
  const CoachingTip({
    required this.issue,
    this.tone,
    this.syllableIndex,
    this.stepUp = false,
    this.stepFlat = false,
    this.wordText,
    this.toneMark = '',
    this.roman = '',
    this.segments = const [],
  });

  final CoachIssue issue;

  /// 直す対象の声調。[CoachIssue.notRecognized] では null。
  final ThaiTone? tone;

  /// 代表として選んだ音節（同点なら文の先頭に近いもの）。
  /// [CoachIssue.notRecognized] では null。
  final int? syllableIndex;

  /// [CoachIssue.step] のとき、お手本が直前より高く入るなら true。
  /// 他の [issue] では意味を持たない。
  final bool stepUp;

  /// [CoachIssue.step] のとき、お手本の段差が同じ入り方とみなす幅に収まるなら true。
  final bool stepFlat;

  /// 段差は音節の中心で測るので、向きをそのまま「入り方」とは言えないことがある。
  ///
  /// 上昇声は声域の底へ沈むので、向きが「下がる」以外はどれも低く入ると言う。
  /// 直前が低声でも、それより高く入れという助言にはしない。
  /// 差が小さければ、符号で上下を言い切らず同じくらいの高さと言う。
  CoachStepAdvice get stepAdvice {
    if (tone == ThaiTone.rising && (stepUp || stepFlat)) {
      return CoachStepAdvice.riseFromLow;
    }
    if (stepFlat) return CoachStepAdvice.same;
    return stepUp ? CoachStepAdvice.up : CoachStepAdvice.down;
  }

  /// [CoachIssue.notRecognized] で名指しする語。他では null。
  final String? wordText;

  /// [syllableIndex] の音節に実際に書かれている声調記号。無ければ空文字。
  ///
  /// **声調から引いた記号ではない。** 無記号でも声調は決まるので、
  /// 空文字は正常な状態であって、欠損ではない。
  final String toneMark;

  /// [syllableIndex] の音節の、声調記号付きローマ字。取れなければ空文字。
  final String roman;

  /// [CoachIssue.notRecognized] のとき、子音・母音のどこを直すか。
  ///
  /// 観点のグループごとに1つずつ（[SegmentGroup]）。**空のことがある**
  /// （優先順位に載っている音を1つも含まない語）。
  /// そのときは語を名指しするだけに留める。
  final List<SegmentPoint> segments;
}

/// 採点結果から助言を1つ選ぶ。直すところが無ければ null。
///
/// 声調を先に見る。声調は音節ごとに形と入り方まで分かるので**どう直すか**を
/// 言えるが、音声認識は「通じなかった」しか返さず、原因を特定できない。
/// 具体的に直せる方を優先する。
///
/// `wrong` を優先し、無ければ `close` を見る。全部合っている回に「ここを直せ」
/// と出すと、判定そのものを信用されなくなる。
///
/// [recognition] と [wordTexts] は語順で対応する同じ長さの列。省略すると
/// 声調だけを見る。
///
/// [toneMarks] と [romans] は音節順（[SyllableScore.syllableIndex] で引く）。
CoachingTip? coachingTipOf(
  Iterable<SyllableScore> scores, {
  List<WordRecognition> recognition = const [],
  List<String> wordTexts = const [],
  List<String> toneMarks = const [],
  List<String> romans = const [],
  List<ThaiTone> tones = const [],
  List<SegmentPoint> Function(int wordIndex)? segmentPointsOfWord,
}) {
  final list = scores.toList();

  final tip = _tipAmong(list, ToneVerdict.wrong, tones) ??
      _tipAmong(list, ToneVerdict.close, tones);
  if (tip != null) return _withSyllableLabels(tip, toneMarks, romans);

  // 声調は通っているのに帯が赤い場合がここ。**帯が赤いのに助言が空**という
  // 状態を作らないために、言えることだけ言う（語を名指しして言い直しを促す）。
  final notRecognized =
      _notRecognizedTip(recognition, wordTexts, segmentPointsOfWord);
  if (notRecognized == null) return null;
  return _withSyllableLabels(notRecognized, toneMarks, romans);
}

/// 代表音節の表記（声調記号・ローマ字）を載せる。取れないものは空のまま。
CoachingTip _withSyllableLabels(
  CoachingTip tip,
  List<String> toneMarks,
  List<String> romans,
) {
  final index = tip.syllableIndex;
  if (index == null || index < 0) return tip;

  String at(List<String> source) => index < source.length ? source[index] : '';

  return CoachingTip(
    issue: tip.issue,
    tone: tip.tone,
    syllableIndex: index,
    stepUp: tip.stepUp,
    stepFlat: tip.stepFlat,
    wordText: tip.wordText,
    toneMark: at(toneMarks),
    roman: at(romans),
    segments: tip.segments,
  );
}

/// 聞き取られなかった最初の語を指す。
///
/// どの音を外したかは音声認識からは分からないので、[segmentPointsOfWord] が
/// あればその語に含まれる音のうち**日本語話者が外しやすいもの**を、
/// 観点のグループごとに1つずつ出す。
CoachingTip? _notRecognizedTip(
  List<WordRecognition> recognition,
  List<String> wordTexts,
  List<SegmentPoint> Function(int wordIndex)? segmentPointsOfWord,
) {
  final count = recognition.length < wordTexts.length
      ? recognition.length
      : wordTexts.length;
  for (var i = 0; i < count; i++) {
    if (recognition[i] != WordRecognition.missing) continue;
    final text = wordTexts[i].trim();
    if (text.isEmpty) continue;
    final segments = segmentPointsOfWord?.call(i) ?? const <SegmentPoint>[];
    return CoachingTip(
      issue: CoachIssue.notRecognized,
      wordText: text,
      segments: segments,
      // 見出しのローマ字は、指す音節が1つに定まるときだけ付ける。
      // 別々の音節を指す行が並ぶ回に1つだけ載せると、他の行と食い違う。
      syllableIndex: _sharedSyllableIndex(segments),
    );
  }
  return null;
}

/// 全ての点が同じ音節を指すならその添字。指す音節が割れていれば null。
int? _sharedSyllableIndex(List<SegmentPoint> segments) {
  if (segments.isEmpty) return null;
  final first = segments.first.syllableIndex;
  for (final segment in segments) {
    if (segment.syllableIndex != first) return null;
  }
  return first;
}

CoachingTip? _tipAmong(
  List<SyllableScore> scores,
  ToneVerdict verdict,
  List<ThaiTone> tones,
) {
  // (声調, 外し方) ごとに、件数と代表の音節を集める。
  final counts = <String, int>{};
  final firstOf = <String, SyllableScore>{};
  final issueOf = <String, CoachIssue>{};

  for (final s in scores) {
    if (s.verdict != verdict) continue;
    // 声調が決まらない音節に助言はできない。
    if (s.tone == ThaiTone.unknown) continue;

    final issue = _issueOf(s);
    if (issue == null) continue;

    final key = '${s.tone.name}:${issue.name}';
    counts[key] = (counts[key] ?? 0) + 1;
    if (!firstOf.containsKey(key)) {
      firstOf[key] = s;
      issueOf[key] = issue;
    }
  }

  if (counts.isEmpty) return null;

  // 最多。同数なら文の先頭に近い方を採る（言い直すとき最初に来る）。
  var bestKey = counts.keys.first;
  for (final key in counts.keys) {
    final better = counts[key]! > counts[bestKey]! ||
        (counts[key] == counts[bestKey] &&
            firstOf[key]!.syllableIndex < firstOf[bestKey]!.syllableIndex);
    if (better) bestKey = key;
  }

  final representative = firstOf[bestKey]!;
  return CoachingTip(
    tone: representative.tone,
    issue: issueOf[bestKey]!,
    syllableIndex: representative.syllableIndex,
    stepUp: representative.referenceStep > 0,
    stepFlat: _isFlatStep(representative, tones),
  );
}

/// お手本が「直前と同じくらいの高さ」で出す音節か。
///
/// 採点（`rawStepAgrees`）と同じ場合分けにする。採点が上下の向きを求めた段差を
/// 「同じくらい」と言うと、外した理由と助言が食い違う。逆に、同じ位置どうし
/// （平声→平声など）の段差は文全体の下がりや正規化で出るだけなので、上下を言わない。
bool _isFlatStep(SyllableScore score, List<ThaiTone> tones) {
  final step = score.referenceStep;
  final index = score.syllableIndex;
  if (index <= 0 || index >= tones.length) {
    return stepDirectionOf(step) == ToneDirection.flat;
  }
  return !positionsDiffer(tones[index - 1], score.tone) ||
      step.abs() < kMinStepToCount;
}

/// この音節が外しているのはどちらの軸か。
///
/// 形を先に見る。形は声調そのものの動きで、入り方は前の音節との関係なので、
/// **形が出ていないなら、まずそこ**。両方 null（測れていない）なら助言しない。
CoachIssue? _issueOf(SyllableScore score) {
  if (score.shapeAgrees == false) return CoachIssue.shape;
  if (score.stepAgrees == false) return CoachIssue.step;
  return null;
}
