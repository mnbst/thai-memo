import 'package:flutter_test/flutter_test.dart';
import 'package:thai_memo/core/pronunciation/pronunciation_coach.dart';
import 'package:thai_memo/core/pronunciation/segment_coach.dart';
import 'package:thai_memo/core/pronunciation/pronunciation_scorer.dart';
import 'package:thai_memo/core/pronunciation/transcript_match.dart';
import 'package:thai_memo/core/thai_tone_analyzer.dart';

SyllableScore _score({
  required int index,
  required ThaiTone tone,
  required ToneVerdict verdict,
  bool? shapeAgrees,
  bool? stepAgrees,
  double referenceStep = 0,
}) =>
    SyllableScore(
      syllableIndex: index,
      tone: tone,
      verdict: verdict,
      shapeAgrees: shapeAgrees,
      stepAgrees: stepAgrees,
      referenceStep: referenceStep,
    );

void main() {
  group('coachingTipOf', () {
    test('直すところが無ければ返さない', () {
      expect(
        coachingTipOf([
          _score(
            index: 0,
            tone: ThaiTone.mid,
            verdict: ToneVerdict.correct,
            shapeAgrees: true,
            stepAgrees: true,
          ),
        ]),
        isNull,
      );
    });

    test('最も多く外している声調と軸を選ぶ', () {
      final tip = coachingTipOf([
        _score(
          index: 0,
          tone: ThaiTone.high,
          verdict: ToneVerdict.wrong,
          shapeAgrees: false,
          stepAgrees: false,
        ),
        _score(
          index: 1,
          tone: ThaiTone.falling,
          verdict: ToneVerdict.wrong,
          shapeAgrees: false,
          stepAgrees: false,
        ),
        _score(
          index: 2,
          tone: ThaiTone.falling,
          verdict: ToneVerdict.wrong,
          shapeAgrees: false,
          stepAgrees: false,
        ),
      ]);

      expect(tip!.tone, ThaiTone.falling);
      expect(tip.issue, CoachIssue.shape);
      expect(tip.syllableIndex, 1);
    });

    test('形が合っていれば入り方を指す', () {
      final tip = coachingTipOf([
        _score(
          index: 3,
          tone: ThaiTone.low,
          verdict: ToneVerdict.wrong,
          shapeAgrees: true,
          stepAgrees: false,
          referenceStep: -0.4,
        ),
      ]);

      expect(tip!.issue, CoachIssue.step);
      expect(tip.stepUp, isFalse);
    });

    test('お手本が上がって入るなら stepUp', () {
      final tip = coachingTipOf([
        _score(
          index: 1,
          tone: ThaiTone.high,
          verdict: ToneVerdict.wrong,
          shapeAgrees: true,
          stepAgrees: false,
          referenceStep: 0.5,
        ),
      ]);

      expect(tip!.stepUp, isTrue);
    });

    group('入り方の助言', () {
      CoachStepAdvice adviceOf(ThaiTone tone, double referenceStep) =>
          coachingTipOf([
            _score(
              index: 1,
              tone: tone,
              verdict: ToneVerdict.wrong,
              shapeAgrees: true,
              stepAgrees: false,
              referenceStep: referenceStep,
            ),
          ])!
              .stepAdvice;

      test('差がはっきりしていれば向きをそのまま言う', () {
        expect(adviceOf(ThaiTone.high, 0.84), CoachStepAdvice.up);
        expect(adviceOf(ThaiTone.low, -0.47), CoachStepAdvice.down);
      });

      test('差が小さければ同じくらいの高さと言う', () {
        expect(adviceOf(ThaiTone.falling, -0.25), CoachStepAdvice.same);
        expect(adviceOf(ThaiTone.high, 0.02), CoachStepAdvice.same);
      });

      test('上昇声は下がって入るとき以外、低く入ると言う', () {
        expect(adviceOf(ThaiTone.rising, 0.14), CoachStepAdvice.riseFromLow);
        expect(adviceOf(ThaiTone.rising, -0.09), CoachStepAdvice.riseFromLow);
        expect(adviceOf(ThaiTone.rising, 0.4), CoachStepAdvice.riseFromLow);
        expect(adviceOf(ThaiTone.rising, -0.49), CoachStepAdvice.down);
      });
    });

    test('wrong が無ければ close を見る', () {
      final tip = coachingTipOf([
        _score(
          index: 0,
          tone: ThaiTone.rising,
          verdict: ToneVerdict.close,
          shapeAgrees: false,
          stepAgrees: true,
        ),
      ]);

      expect(tip!.tone, ThaiTone.rising);
      expect(tip.issue, CoachIssue.shape);
    });

    test('wrong があれば close より優先する', () {
      final tip = coachingTipOf([
        _score(
          index: 0,
          tone: ThaiTone.rising,
          verdict: ToneVerdict.close,
          shapeAgrees: false,
          stepAgrees: true,
        ),
        _score(
          index: 1,
          tone: ThaiTone.mid,
          verdict: ToneVerdict.wrong,
          shapeAgrees: false,
          stepAgrees: false,
        ),
      ]);

      expect(tip!.tone, ThaiTone.mid);
    });

    test('測れていない音節（両軸 null）には助言しない', () {
      expect(
        coachingTipOf([
          _score(index: 0, tone: ThaiTone.mid, verdict: ToneVerdict.wrong),
        ]),
        isNull,
      );
    });

    test('代表音節に書かれている声調記号を載せる', () {
      final tip = coachingTipOf(
        [
          _score(
            index: 1,
            tone: ThaiTone.falling,
            verdict: ToneVerdict.wrong,
            shapeAgrees: false,
            stepAgrees: false,
          ),
        ],
        toneMarks: const ['', '้', '่'],
      );

      expect(tip!.toneMark, '้');
    });

    test('無記号の音節では記号を出さない', () {
      final tip = coachingTipOf(
        [
          _score(
            index: 0,
            tone: ThaiTone.rising,
            verdict: ToneVerdict.wrong,
            shapeAgrees: false,
            stepAgrees: false,
          ),
        ],
        toneMarks: const [''],
      );

      expect(tip!.toneMark, isEmpty);
    });

    test('記号列が音節数より短くても落ちない', () {
      final tip = coachingTipOf(
        [
          _score(
            index: 5,
            tone: ThaiTone.high,
            verdict: ToneVerdict.wrong,
            shapeAgrees: false,
            stepAgrees: false,
          ),
        ],
        toneMarks: const ['่'],
      );

      expect(tip!.toneMark, isEmpty);
    });

    test('代表音節のローマ字を載せる', () {
      final tip = coachingTipOf(
        [
          _score(
            index: 1,
            tone: ThaiTone.low,
            verdict: ToneVerdict.wrong,
            shapeAgrees: false,
            stepAgrees: false,
          ),
        ],
        toneMarks: const ['', '่', ''],
        romans: const ['sa', 'wàt', 'dii'],
      );

      expect(tip!.roman, 'wàt');
      expect(tip.toneMark, '่');
    });

    test('声調が全部合っていても、聞き取られなかった語があれば名指しする', () {
      final tip = coachingTipOf(
        [
          _score(
            index: 0,
            tone: ThaiTone.mid,
            verdict: ToneVerdict.correct,
            shapeAgrees: true,
            stepAgrees: true,
          ),
        ],
        recognition: const [
          WordRecognition.recognized,
          WordRecognition.missing,
        ],
        wordTexts: const ['ผม', 'ครับ'],
      );

      expect(tip!.issue, CoachIssue.notRecognized);
      expect(tip.wordText, 'ครับ');
    });

    test('聞き取られなかった語には、子音・母音の直す点をグループごとに載せる', () {
      final tip = coachingTipOf(
        [
          _score(
            index: 0,
            tone: ThaiTone.mid,
            verdict: ToneVerdict.correct,
            shapeAgrees: true,
            stepAgrees: true,
          ),
        ],
        recognition: const [WordRecognition.missing],
        wordTexts: const ['ปาก'],
        romans: const ['pàak'],
        segmentPointsOfWord: (index) => index == 0
            ? const [
                SegmentPoint(
                  issue: SegmentIssue.unaspirated,
                  syllableIndex: 0,
                  label: 'ป',
                  aspirated: 'พ',
                ),
                SegmentPoint(
                  issue: SegmentIssue.finalStop,
                  syllableIndex: 0,
                  label: 'ก',
                  sound: 'k',
                ),
              ]
            : const [],
      );

      expect(tip!.issue, CoachIssue.notRecognized);
      expect(
        tip.segments.map((s) => s.issue),
        [SegmentIssue.unaspirated, SegmentIssue.finalStop],
      );
      // 指した音節のローマ字が載る（声調の助言と同じ見せ方にするため）。
      expect(tip.roman, 'pàak');
    });

    test('直す点が取れなければ語を名指しするだけ', () {
      final tip = coachingTipOf(
        [
          _score(
            index: 0,
            tone: ThaiTone.mid,
            verdict: ToneVerdict.correct,
            shapeAgrees: true,
            stepAgrees: true,
          ),
        ],
        recognition: const [WordRecognition.missing],
        wordTexts: const ['มา'],
        segmentPointsOfWord: (_) => const [],
      );

      expect(tip!.issue, CoachIssue.notRecognized);
      expect(tip.segments, isEmpty);
    });

    test('声調の助言がある回は認識より優先する', () {
      final tip = coachingTipOf(
        [
          _score(
            index: 0,
            tone: ThaiTone.falling,
            verdict: ToneVerdict.wrong,
            shapeAgrees: false,
            stepAgrees: false,
          ),
        ],
        recognition: const [WordRecognition.missing],
        wordTexts: const ['ครับ'],
      );

      expect(tip!.issue, CoachIssue.shape);
    });

    test('音声認識に非対応の端末では認識を根拠にしない', () {
      expect(
        coachingTipOf(
          const <SyllableScore>[],
          recognition: const [WordRecognition.unavailable],
          wordTexts: const ['ครับ'],
        ),
        isNull,
      );
    });

    test('声調が決まらない音節は対象外', () {
      expect(
        coachingTipOf([
          _score(
            index: 0,
            tone: ThaiTone.unknown,
            verdict: ToneVerdict.wrong,
            shapeAgrees: false,
            stepAgrees: false,
          ),
        ]),
        isNull,
      );
    });
  });

  group('入り方の助言は採点と同じ場合分けにする', () {
    CoachingTip tip(ThaiTone previous, ThaiTone tone, double step) =>
        coachingTipOf(
          [
            SyllableScore(
              syllableIndex: 1,
              tone: tone,
              verdict: ToneVerdict.close,
              stepAgrees: false,
              referenceStep: step,
            ),
          ],
          tones: [previous, tone],
        )!;

    test('同じ位置の声調どうしは、段差があっても「同じくらい」', () {
      expect(tip(ThaiTone.mid, ThaiTone.mid, 0.7).stepAdvice,
          CoachStepAdvice.same);
    });

    test('採点が向きを求める小さい段差は「同じくらい」と言わない', () {
      expect(tip(ThaiTone.high, ThaiTone.low, -0.2).stepAdvice,
          CoachStepAdvice.down);
    });
  });
}
