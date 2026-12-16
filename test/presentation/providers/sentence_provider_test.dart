import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/widgets.dart';
import 'package:thai_memo/l10n/app_localizations.dart';
import 'package:thai_memo/data/models/thai_sentence.dart';
import 'package:thai_memo/data/sentence_repository.dart';
import 'package:thai_memo/domain/delete_sentence_usecase.dart';
import 'package:thai_memo/domain/generate_sentence_usecase.dart';
import 'package:thai_memo/domain/get_sentences_usecase.dart';
import 'package:thai_memo/presentation/providers/sentence_provider.dart';

import '../../helpers/fake_firebase.dart';

class _FakeSentenceRepository extends Fake implements SentenceRepository {}

ThaiSentence _sentence({bool isFirstSet = false}) => ThaiSentence(
      isFirstSet: isFirstSet,
      id: 'sentence-1',
      thaiText: 'สวัสดี',
      pronunciation: 'sawatdi',
      japaneseTranslation: 'こんにちは',
      wordBreakdowns: const [],
    );

void main() {
  late String tier;
  late bool trialActive;
  late Map<String, String?>? capturedParams;
  late int? capturedCount;
  late FakeAnalyticsService analytics;

  SentenceController createController({
    Future<List<ThaiSentence>> Function({
      Map<String, String?> generationParams,
      int count,
    })? generate,
    Future<ThaiSentence?> Function()? getMostRecent,
  }) {
    final repo = _FakeSentenceRepository();
    return SentenceController(
      GenerateSentenceUseCase(repo),
      GetSentencesUseCase(repo),
      DeleteSentenceUseCase(repo),
      analytics,
      () => tier,
      () => '旅行',
      () => trialActive,
      () => lookupL10n(const Locale('ja')),
      generateSentence: generate ??
          ({
            Map<String, String?> generationParams = const {},
            int count = 1,
          }) async {
            capturedParams = generationParams;
            capturedCount = count;
            return [for (var i = 0; i < count; i++) _sentence()];
          },
      getMostRecentSentence: getMostRecent ?? () async => null,
    );
  }

  setUp(() {
    tier = 'free';
    trialActive = false;
    capturedParams = null;
    capturedCount = null;
    analytics = FakeAnalyticsService();
  });

  group('markLoading', () {
    test('起動直後は読み込み中から始まる', () async {
      // 起動時は配信の取り込みと Firestore の読みで待たされる。ここが空状態
      // だと、読み込み前なのにサンプル例文が出てしまう。
      expect(createController().state, isA<SentenceStateLoading>());
    });

    test('表示中の例文があってもローディングへ戻す', () async {
      final controller = createController()..showSentence(_sentence());

      controller.markLoading();

      expect(controller.state, isA<SentenceStateLoading>());
    });
  });

  test('freeでもトライアル中ならtopicを維持してpremium_trialを送る', () async {
    trialActive = true;
    final controller = createController();

    await controller.generateSentence(
      generationParams: const {'topic': '旅行', 'style': '丁寧'},
    );

    expect(capturedParams, {
      'topic': '旅行',
      'style': '丁寧',
      'premium_trial': 'true',
    });
    expect(controller.state, isA<SentenceStateSuccess>());
  });

  test('freeかつトライアルなしならtopicを送らない', () async {
    final controller = createController();

    await controller.generateSentence(
      generationParams: const {'topic': '旅行', 'style': '丁寧'},
    );

    expect(capturedParams, {'style': '丁寧'});
  });

  test('premiumならtopicを維持しpremium_trialは送らない', () async {
    tier = 'premium';
    final controller = createController();

    await controller.generateSentence(
      generationParams: const {'topic': '旅行', 'style': '丁寧'},
    );

    expect(capturedParams, {'topic': '旅行', 'style': '丁寧'});
  });

  group('セット生成', () {
    test('本数を指定するとその本数をまとめて作り、1本目を表示する', () async {
      final controller = createController();

      await controller.generateSentence(count: learningSetSize);

      expect(capturedCount, learningSetSize);
      final state = controller.state as SentenceStateSuccess;
      expect(state.generated, isTrue);
      expect(state.generatedSet.length, learningSetSize);
      expect(state.sentence, same(state.generatedSet.first));
    });

    test('既定は1本（本数を指定しない呼び出しの挙動を変えない）', () async {
      final controller = createController();

      await controller.generateSentence();

      expect(capturedCount, 1);
      expect((controller.state as SentenceStateSuccess).generatedSet.length, 1);
    });

    test('自動生成（起動時）もセットで作る', () async {
      final controller = createController();

      await controller.loadOrGenerateToday(dailySentenceGenerated: false);

      expect(capturedCount, learningSetSize);
    });

    test('生成本数を analytics に記録する', () async {
      final controller = createController();

      await controller.generateSentence(count: learningSetSize);

      expect(analytics.generateSentenceEvents.single['count'], learningSetSize);
      expect(analytics.generateSentenceEvents.single['source'], 'manual_set');
    });
  });

  group('analytics', () {
    test('トライアル生成はtier=freeでもtopicを記録する', () async {
      trialActive = true;
      final controller = createController();

      await controller.generateSentence(
        generationParams: const {'topic': '旅行'},
      );

      expect(analytics.generateSentenceEvents.single, {
        'tier': 'free',
        'topic': '旅行',
        'source': 'manual_single',
        'count': 1,
      });
    });

    test('トライアルなしのfree生成はtopicを記録しない', () async {
      final controller = createController();

      await controller.generateSentence(
        generationParams: const {'topic': '旅行'},
      );

      expect(analytics.generateSentenceEvents.single['topic'], isNull);
    });
  });

  // 当初のバグ（自動生成経路だけ tier フィルタを通らず topic が落ちる）の回帰テスト
  group('最初の1セット', () {
    test('端末に例文が無ければ目印を送り、1本返れば最初のセットとして載せる', () async {
      final controller = createController(
        generate: ({generationParams = const {}, count = 1}) async {
          capturedParams = generationParams;
          return [_sentence(isFirstSet: true)];
        },
      );

      await controller.loadOrGenerateToday(dailySentenceGenerated: false);

      expect(capturedParams, {'first_set': 'true'});
      expect((controller.state as SentenceStateSuccess).firstSet, isTrue);
    });

    test('サーバーが普段の本数を返したら、ふつうのセットとして扱う', () async {
      final controller = createController();

      await controller.loadOrGenerateToday(dailySentenceGenerated: false);

      expect((controller.state as SentenceStateSuccess).firstSet, isFalse);
    });

    test('目印の無い1本は、最初のセットとして扱わない', () async {
      final controller = createController(
        generate: ({generationParams = const {}, count = 1}) async =>
            [_sentence()],
      );

      await controller.loadOrGenerateToday(dailySentenceGenerated: false);

      expect((controller.state as SentenceStateSuccess).firstSet, isFalse);
    });

    test('応答が届かず同期で入った最初の1本は、最初のセットとして始める', () async {
      final controller = createController(
        getMostRecent: () async => _sentence(),
      );

      await controller.loadOrGenerateToday(
        dailySentenceGenerated: true,
        resumeFirstSet: true,
      );

      final state = controller.state as SentenceStateSuccess;
      expect(state.firstSet, isTrue);
      expect(state.generatedSet, hasLength(1));
      expect(capturedParams, isNull);
    });

    test('例文を持っている人には目印を送らない', () async {
      final controller = createController(
        getMostRecent: () async => _sentence(),
      );

      await controller.generateSentence(count: learningSetSize);

      expect(capturedParams, isEmpty);
      expect((controller.state as SentenceStateSuccess).firstSet, isFalse);
    });
  });

  group('loadOrGenerateToday', () {
    test('未生成のfreeユーザーはtopicを送らずdaily_autoで記録する', () async {
      final controller = createController(
        getMostRecent: () async => _sentence(),
      );

      await controller.loadOrGenerateToday(
        dailySentenceGenerated: false,
        generationParams: const {'topic': '旅行', 'style': '丁寧'},
      );

      expect(capturedParams, {'style': '丁寧'});
      expect(analytics.generateSentenceEvents.single['source'], 'daily_auto');
      expect(controller.state, isA<SentenceStateSuccess>());
    });

    test('未生成のpremiumユーザーは設定のtopicを反映する', () async {
      tier = 'premium';
      final controller = createController(
        getMostRecent: () async => _sentence(),
      );

      await controller.loadOrGenerateToday(
        dailySentenceGenerated: false,
        generationParams: const {'topic': '旅行'},
      );

      expect(capturedParams, {'topic': '旅行'});
    });

    test('未生成のトライアル中ユーザーはtopic維持＋premium_trialを送る', () async {
      trialActive = true;
      final controller = createController(
        getMostRecent: () async => _sentence(),
      );

      await controller.loadOrGenerateToday(
        dailySentenceGenerated: false,
        generationParams: const {'topic': '旅行'},
      );

      expect(capturedParams, {'topic': '旅行', 'premium_trial': 'true'});
    });

    test('生成済みなら最新を表示し生成しない', () async {
      final controller = createController(
        getMostRecent: () async => _sentence(),
      );

      await controller.loadOrGenerateToday(
        dailySentenceGenerated: true,
        generationParams: const {'topic': '旅行'},
      );

      expect(capturedParams, isNull);
      expect(analytics.generateSentenceEvents, isEmpty);
      expect(controller.state, isA<SentenceStateSuccess>());
    });

    test('生成済みでもローカルDBが空なら生成にフォールバックする', () async {
      final controller = createController();

      await controller.loadOrGenerateToday(
        dailySentenceGenerated: true,
        generationParams: const {'topic': '旅行'},
      );

      expect(capturedParams, isNotNull);
    });

    test('生成失敗時は既存の最新例文を表示する', () async {
      final controller = createController(
        generate: ({
          Map<String, String?> generationParams = const {},
          int count = 1,
        }) async {
          throw StateError('boom');
        },
        getMostRecent: () async => _sentence(),
      );

      await controller.loadOrGenerateToday(dailySentenceGenerated: false);

      expect(controller.state, isA<SentenceStateSuccess>());
    });

    test('生成失敗かつ既存例文もなければ空状態になる', () async {
      final controller = createController(
        generate: ({
          Map<String, String?> generationParams = const {},
          int count = 1,
        }) async {
          throw StateError('boom');
        },
      );

      await controller.loadOrGenerateToday(dailySentenceGenerated: false);

      expect(controller.state, isA<SentenceStateEmpty>());
    });
  });

  group('learningSetSizeFor', () {
    Map<String, dynamic> beginner(Object? vocab) => {
          'interview': {'level': 'none'},
          'estimated_vocab': vocab,
        };

    test('サーバーの SetSizeFor と同じ段階で増える', () {
      expect(learningSetSizeFor(null), learningSetSize);
      expect(
        learningSetSizeFor({
          'interview': {'level': 'chars'},
          'estimated_vocab': 0,
        }),
        learningSetSize,
      );
      expect(learningSetSizeFor(beginner(null)), 2);
      expect(learningSetSizeFor(beginner(16)), 2);
      expect(learningSetSizeFor(beginner(17)), 3);
      expect(learningSetSizeFor(beginner(33)), 3);
      expect(learningSetSizeFor(beginner(34)), 4);
      expect(learningSetSizeFor(beginner(49.0)), 4);
      expect(learningSetSizeFor(beginner(50)), learningSetSize);
      expect(learningSetSizeFor(beginner(300)), learningSetSize);
      Map<String, dynamic> words(int vocab) => {
            'interview': {'level': 'words'},
            'estimated_vocab': vocab,
          };
      expect(learningSetSizeFor(words(0)), 3);
      expect(learningSetSizeFor(words(24)), 3);
      expect(learningSetSizeFor(words(25)), 4);
      expect(learningSetSizeFor(words(49)), 4);
      expect(learningSetSizeFor(words(50)), learningSetSize);
    });
  });
}
