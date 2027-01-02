import 'package:flutter_test/flutter_test.dart';
import 'package:thai_memo/data/models/thai_sentence.dart';
import 'package:thai_memo/data/models/vocab_word.dart';
import 'package:thai_memo/data/models/word_breakdown.dart';
import 'package:thai_memo/presentation/screens/vocab_history_screen.dart';

VocabWord _w(String word, int rank, {double p = 0.4, bool answered = false}) =>
    VocabWord(word: word, rank: rank, p: p, answered: answered);

void main() {
  group('mastery', () {
    test('未回答は P に関わらず見ただけ', () {
      expect(_w('ก', 1).mastery, VocabMastery.seen);
    });
    test('回答済みは 0.5 を超えると覚えた', () {
      expect(_w('ก', 1, p: 0.5, answered: true).mastery, VocabMastery.learning);
      expect(_w('ก', 1, p: 0.51, answered: true).mastery, VocabMastery.learned);
    });
    test('不正解で下がった語は覚えかけ', () {
      expect(
          _w('ก', 1, p: 0.15, answered: true).mastery, VocabMastery.learning);
    });
  });

  group('gauge', () {
    test('未回答は空', () => expect(_w('ก', 1).gauge, 0));
    test('P の範囲を 0〜1 に換算する', () {
      expect(_w('ก', 1, p: 0.15, answered: true).gauge, 0);
      expect(_w('ก', 1, p: 0.99, answered: true).gauge, 1);
      expect(_w('ก', 1, p: 0.8, answered: true).gauge, closeTo(0.774, 0.001));
    });
  });

  test('build はランクの大きい順で、ランク無しを最後にし、例文の情報を引く', () {
    final sentence = ThaiSentence(
      thaiText: 'ไปตลาด',
      pronunciation: 'pai ta-làat',
      japaneseTranslation: '市場へ行く',
      targetWords: const ['ไม่มี', 'น้ำ'],
      wordBreakdowns: [
        WordBreakdown(wordText: 'ไป', pronunciation: 'pai', meaning: '行く'),
      ],
    );
    final entries = VocabEntry.build(
      [_w('ไม่มี', 0), _w('ไป', 8), _w('น้ำ', 23)],
      [sentence],
    );
    expect(entries.map((e) => e.progress.word), ['น้ำ', 'ไป', 'ไม่มี']);
    final pai = entries[1];
    expect(pai.pronunciation, 'pai');
    expect(pai.meaning, '行く');
    expect(pai.sentences, [sentence]);
  });

  test('build は端末に例文が無い語を載せない', () {
    final sentence = ThaiSentence(
      thaiText: 'ไปตลาด',
      pronunciation: 'pai ta-làat',
      japaneseTranslation: '市場へ行く',
      wordBreakdowns: [
        WordBreakdown(wordText: 'ไป', pronunciation: 'pai', meaning: '行く'),
      ],
    );
    final entries = VocabEntry.build(
      [_w('ไป', 8), _w('อะไร', 14)],
      [sentence],
    );
    expect(entries.map((e) => e.progress.word), ['ไป']);
  });

  group('quizScoreBand', () {
    test('未受験はスコアの下50と上8', () {
      expect(quizScoreBand(score: 30, tested: 0, premium: true), (0, 38));
      expect(quizScoreBand(score: 300, tested: 0, premium: true), (250, 308));
    });
    test('受験者は測定値より下を出さない', () {
      expect(quizScoreBand(score: 320, tested: 300, premium: true), (300, 328));
    });
    test('free は100語で頭打ちにする', () {
      expect(quizScoreBand(score: 95, tested: 500, premium: false), (100, 100));
      expect(quizScoreBand(score: 50, tested: 0, premium: false), (0, 58));
    });
    test('測定値の上限に達した人は key_word の帯の上端まで', () {
      expect(
        quizScoreBand(score: 4000, tested: 3000, premium: true),
        (3950, 4060),
      );
    });
  });

  group('splitByQuizBand', () {
    List<VocabEntry> list(List<(int, double)> words) => [
          for (final (r, p) in words)
            VocabEntry(progress: _w('w$r', r, p: p, answered: true)),
        ];
    List<int> ranks(List<VocabEntry> l) => [for (final e in l) e.progress.rank];

    test('範囲内は覚え具合の低い順。範囲外と覚えた語は元の並びのまま', () {
      final (likely, others) = splitByQuizBand(
        list([(342, .2), (308, .9), (296, .3), (250, .5), (240, .1), (0, .2)]),
        (250, 308),
      );
      expect(ranks(likely), [296, 250]);
      expect(ranks(others), [342, 308, 240, 0]);
    });
    test('範囲が分からなければ分けない', () {
      final (likely, others) = splitByQuizBand(list([(3, .2)]), null);
      expect(likely, isEmpty);
      expect(ranks(others), [3]);
    });
  });
}
