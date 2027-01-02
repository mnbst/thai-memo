import 'dart:math' as math;

/// 語彙テストの1往復ぶんの応答（startVocabTest / submitVocabTest）。
///
/// 出題は1段ずつ返り、答えを送ると次の段か最終結果が返る。
/// 1段の問題数はサーバー側の定数（uvm.TestItemsPerStage）で決まる。
/// 正解はサーバーにしか無いので、採点結果はここに入らない。
class VocabTestStep {
  const VocabTestStep({
    required this.done,
    this.stage = 0,
    this.totalStages = 0,
    this.questions = const [],
    this.vocab = 0,
    this.asked = 0,
    this.freeCapped = false,
    this.answered,
    this.measured = true,
  });

  /// 出題が終わったか。真なら vocab が測定結果。
  final bool done;

  /// いま出ている段（0 起点）と全段数。進捗表示に使う。
  final int stage;
  final int totalStages;

  final List<VocabTestQuestion> questions;

  /// 測定した語彙数（done のときだけ意味がある）。
  final int vocab;

  /// 出題した語数。
  final int asked;

  /// free に落ちると上限で切り下がる値か。結果画面の注意書きに使う。
  final bool freeCapped;

  /// この段より前に答えた問題数。段が飛ぶ（階段 V2）ので、何問目かは
  /// 段の添字からではなくこれで出す。古いサーバーは送らないので null。
  final int? answered;

  /// 測れたか。1段も通過せずに「ここで終える」と偽（結果は出さない）。
  final bool measured;

  factory VocabTestStep.fromJson(Map<String, dynamic> json) {
    return VocabTestStep(
      done: json['done'] as bool? ?? false,
      stage: (json['stage'] as num?)?.toInt() ?? 0,
      totalStages: (json['total_stages'] as num?)?.toInt() ?? 0,
      questions: (json['questions'] as List<dynamic>? ?? [])
          .map((e) =>
              VocabTestQuestion.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      vocab: (json['vocab'] as num?)?.toInt() ?? 0,
      asked: (json['asked'] as num?)?.toInt() ?? 0,
      freeCapped: json['free_capped'] as bool? ?? false,
      answered: (json['answered'] as num?)?.toInt(),
      measured: json['measured'] as bool? ?? true,
    );
  }
}

/// 語彙テストがあと最大で何段続くかを、届いた段の並びから数える。進捗バー用。
///
/// 段の位置（stage / totalStages）をバーにすると、段を飛ばして上がった人は
/// すぐ満杯近くになり、飛ばした段へ戻っている間ずっと動かない。残りの最大で
/// 測れば、上がるほど・戻りに入るほど縮み、巻き戻ることもない。
///
/// 段の進み方はサーバーの uvm.TestLadder と同じ。
class VocabTestRemaining {
  /// 階段 V2 の段数。V1（11段）は段を飛ばさない。
  static const _skippingLadderStages = 15;

  int _top = -1;
  int? _current;

  /// いまの段を含めて、残りうる段数の最大。
  int stages = 0;

  void update(VocabTestStep step) {
    final stage = step.stage;
    if (stage == 0) {
      _top = -1;
    } else if (stage == _current) {
      return; // 送り直しで同じ段が返った
    }
    _current = stage;
    if (stage < _top) {
      // 飛んだ先で落ち、飛ばした段を下から出し直している。
      stages = _top - stage;
      return;
    }
    stages = _max(stage, stage - _top - 1, step.totalStages);
    _top = stage;
  }

  /// [stage] を出すときの残りの最大。[skipped] は直前に飛ばした段数で、
  /// 落ちるとその数だけ戻る。
  static int _max(int stage, int skipped, int total) {
    var rest = skipped;
    final skips = total == _skippingLadderStages ? const [1, 2] : const [0];
    for (final skip in skips) {
      // 最上段を越えるぶんは飛ばさない。
      final actual = skip.clamp(0, math.max(0, total - stage - 2)).toInt();
      final next = stage + 1 + actual;
      if (next < total) rest = math.max(rest, _max(next, actual, total));
    }
    return 1 + rest;
  }
}

/// 4択1問。
class VocabTestQuestion {
  const VocabTestQuestion({required this.word, required this.choices});

  final String word;
  final List<String> choices;

  factory VocabTestQuestion.fromJson(Map<String, dynamic> json) {
    return VocabTestQuestion(
      word: json['word'] as String? ?? '',
      choices: (json['choices'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
    );
  }
}
