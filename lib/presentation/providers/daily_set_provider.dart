// =============================================================================
// daily_set_provider.dart
// 配信された例文セット（1.4.8以降は5本）の消化カーソル。
//
// サーバーは1回の配信で複数本を書き込み、通知は1通だけ送る（設計
// docs/design_daily_sentence_batch.md）。クライアントはそれを1サイクル
// （例文→確認クイズ→…→最後の1本のあとにまとめクイズ）として順に消化する。
//
// 進行位置は端末（learning_progress レコードの set 部分）と Firestore（端末間の
// 正本）の両方に、DailySetProgressSnapshot という同じ形で持つ。保存するのは
// 例文IDと位置だけで、本文はローカルDBか配信docから引き直す。
//
// 端末側は段・クイズと同じ1レコードなので、読む1本が変わったときに、その1本に
// 属していたクイズの保存を一緒に落とせる（_saveLocal）。
// =============================================================================

import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/thai_sentence.dart';
import '../../data/sentence_repository.dart';
import '../../services/daily_set_progress_store.dart';
import '../../services/learning_progress_store.dart';
import 'sentence_provider.dart';

/// 待機列に置く配信セットの上限。
///
/// サーバーは配信のたびに「1本も読まれなかったセット」を消すので
/// （deliver_daily_sentence.go: purgeUnreadDeliveredSets）、未読の在庫は
/// 常に最新1セットだけになる。取り込み済みで端末に残ったぶんも同じ上限で
/// 揃え、古い順に何セットも読まされる状態を作らない。
/// 溢れたセットは捨てるが、例文そのものはローカルDB（履歴）に残る。
const int maxPendingSets = 1;

class PendingDailySet {
  const PendingDailySet({required this.setId, required this.sentences});

  final String setId;
  final List<ThaiSentence> sentences;
}

class DailySetState {
  const DailySetState({
    this.setId,
    this.sentences = const [],
    this.index = 0,
    this.pendingSets = const [],
  });

  /// 配信セットの識別子。アプリ内生成では先頭例文のIDを使う。
  final String? setId;

  /// 配信順（daily_set_index の昇順）。空ならセットを消化していない。
  final List<ThaiSentence> sentences;

  /// いま何本目か（0 始まり）。
  final int index;

  /// 進行中セットを終えたあとに表示する配信セット。
  ///
  /// 溜めるのは1セットまで（maxPendingSets）。積み上げると、無視していた日数ぶん
  /// 古い例文が先に出て、いまのレベルに合った最新セットが最後尾へ回る。
  final List<PendingDailySet> pendingSets;

  /// セットを消化中か。
  bool get isActive => sentences.isNotEmpty && index < sentences.length;

  /// 「2 / 5」の分子。
  int get position => index + 1;

  int get total => sentences.length;

  /// 次の1本がセットに残っているか。残っていなければ従来どおり生成へ落ちる。
  bool get hasNext => index + 1 < sentences.length;

  /// セットの最後の1本か。ここの確認クイズの後は必ずまとめクイズへ進む。
  ///
  /// 1本だけのもの（旧形式の配信・クォータ残1）はセットの締めとして扱わない。
  /// 1本読んだだけでまとめクイズへ送られてしまう。例外は [isFirstSet]。
  bool get isLast =>
      isActive && !hasNext && (sentences.length > 1 || isFirstSet);

  /// 初めて使う人の最初の1セットか。例文1つで確認クイズとまとめクイズまで進む。
  ///
  /// 印はセットIDの末尾に持つ。IDは端末にも Firestore にも保存されるので、
  /// 再起動や別端末でも同じ扱いになる。
  bool get isFirstSet => setId?.endsWith(firstSetIdSuffix) ?? false;

  static const firstSetIdSuffix = '~1';

  ThaiSentence? get current => isActive ? sentences[index] : null;
}

class DailySetController extends StateNotifier<DailySetState> {
  DailySetController(this._ref, this._readProgressStore, this._progress)
      : super(const DailySetState());

  final Ref _ref;
  final DailySetProgressStore Function() _readProgressStore;

  /// 端末側の学習レコード（セット・段・クイズ）。
  final LearningProgressStore _progress;
  List<String> _completedSetIds = const [];

  /// 待機列から溢れて捨てたセット。端末の中だけで持ち、Firestore へは送らない。
  List<String> _droppedSetIds = const [];
  Future<void>? _remoteSyncFuture;
  bool _remoteSyncDirty = false;
  bool _syncPaused = false;

  /// 次のクラウド同期で、読んでいる位置もクラウド側に合わせるか。
  bool _adoptNextRemote = false;
  Future<void> _operationTail = Future.value();

  DailySetProgressStore get _progressStore => _readProgressStore();

  /// 外から今の状態を読むための入口（StateNotifier の state は protected）。
  DailySetState get currentState => state;

  /// 復元のときだけ使う。ここで解決を遅らせるのは、進捗表示（DailySetProgress）が
  /// 状態を watch するだけで Firebase 依存のリポジトリまで作られないようにするため。
  SentenceRepository get _repository => _ref.read(sentenceRepositoryProvider);

  /// 起動時に前回の続きを復元する。何度呼んでも最初の1回を共有する。
  ///
  /// 復元前のカーソルは「セット無し」と区別がつかない。起動時に誰がいつ聞いても
  /// 同じ答えになるよう、待ち合わせ先をここに1本持つ。
  Future<void> restore() => _restoreFuture ??= _serialized(_restore);

  /// カーソルの復元が終わるまで待つ。始まっていなければここで始める。
  Future<void> get restored => restore();

  Future<void>? _restoreFuture;

  Future<void> _restore() async {
    final snapshot = (await _progress.load()).set;
    await _apply(snapshot);
    if (!mounted) return;
    // 進行中セットが残っていなければ、待機列の先頭を今日のセットに繰り上げる。
    if (!state.isActive) await _promotePendingIfAny();
    if (!mounted) return;
    // 端末の記録がまるごと無いときだけ、配信docから組み直す。
    if (!state.isActive && snapshot.isEmpty) await _reconstructFromDelivery();
    if (!mounted) return;
    await _persist();
  }

  /// 進行位置を失った端末で、直近の配信セットとカーソルを組み直す。
  ///
  /// 1.4.9 以前の分割キーを読み落としたビルドを経由すると、端末の記録だけが
  /// 消えて例文はローカルDBに残る。この状態は取り込み経路からは救えない
  /// （DailySentenceService は未取り込みの配信しか返さない）ので、配信docを
  /// 直接引き直す。
  ///
  /// 対象は「例文がすべてローカルDBに揃っているセット」だけに絞る。新規
  /// インストールはDBが空なので、ここでは何もせず通常の取り込みへ落ちる。
  Future<void> _reconstructFromDelivery() async {
    final repository = _repository;
    final ref = await _progressStore.fetchLatestDeliveredSet();
    if (ref == null || !mounted) return;

    final sentences = <ThaiSentence>[];
    for (final id in ref.sentenceIds) {
      final local = await repository.getSentenceById(id);
      // 1本でも欠けていれば、このセットは「読んだ記録が残っている過去の
      // セット」ではない。取り込み経路に任せる。
      if (local == null) return;
      sentences.add(local);
    }
    if (sentences.length < 2 || !mounted) return;

    // どこまで読んだかはクイズの記録から推す。確認クイズを受けた最後の1本の
    // 次が、次に読むべき1本。
    final answered = await repository.answeredSentenceIds(ref.sentenceIds);
    if (!mounted) return;
    final resumeAt = resumeIndexFromAnswers(ref.sentenceIds, answered);
    if (resumeAt >= sentences.length) {
      // 最後まで受け終わっている。完了として覚え、復活させない。
      _markCompleted(ref.setId);
      return;
    }

    state = DailySetState(
      setId: ref.setId,
      sentences: sentences,
      index: resumeAt,
      pendingSets: state.pendingSets,
    );
  }

  /// Firestore の正本を取り込み、別端末で進んだカーソルや待機セットを反映する。
  ///
  /// [adopt] が true なら、読んでいるセットと位置もクラウド側（先へ進んだ端末）に
  /// 合わせ、まとめクイズの途中経過も引き継ぐ。アプリを開いた直後のように、
  /// 本人がまだ何も操作していないときだけ使う。false のままだと、読んでいる
  /// 1本は動かさない（読んでいる最中に例文が差し替わらないように）。
  Future<void> syncFromCloud({bool adopt = false}) async {
    if (adopt) _adoptNextRemote = true;
    _scheduleRemoteSync();
    await settled;
  }

  /// 予約済みの Firestore 同期まで含めて落ち着くのを待つ。
  Future<void> get settled async {
    while (true) {
      await _operationTail;
      final remote = _remoteSyncFuture;
      if (remote != null) {
        await remote;
        continue;
      }
      await _operationTail;
      if (_remoteSyncFuture == null) return;
    }
  }

  /// 新しいセットの消化を1本目から始める。
  ///
  /// 配信で届いたセットと、アプリから生成したセットのどちらも同じ入口を通る。
  Future<void> start(List<ThaiSentence> sentences, {String? setId}) =>
      _serialized(() => _start(sentences, setId: setId));

  Future<void> _start(List<ThaiSentence> sentences, {String? setId}) async {
    final nextSetId = sentences.isEmpty ? null : (setId ?? sentences.first.id);
    if (state.setId != nextSetId) _markCompleted(state.setId);
    if (sentences.isEmpty) {
      state = DailySetState(pendingSets: state.pendingSets);
      await _persist();
      return;
    }
    state = DailySetState(
      setId: nextSetId,
      sentences: sentences,
      pendingSets: state.pendingSets,
    );
    await _persist();
  }

  /// 新着配信を受け取る。進行中なら表示を奪わず、次のセットとして保存する。
  ///
  /// 戻り値は、その場で新着を表示できる状態になったときだけ true。
  Future<bool> acceptDeliveredSet({
    required String setId,
    required List<ThaiSentence> sentences,
  }) =>
      _serialized(
        () => _acceptDeliveredSet(setId: setId, sentences: sentences),
      );

  Future<bool> _acceptDeliveredSet({
    required String setId,
    required List<ThaiSentence> sentences,
  }) async {
    if (sentences.isEmpty) return false;
    if (_completedSetIds.contains(setId) ||
        _droppedSetIds.contains(setId) ||
        state.setId == setId ||
        state.pendingSets.any((pending) => pending.setId == setId)) {
      return false;
    }
    if (!state.isActive) {
      // 1本しか無い配信（旧prod・旧形式doc・通信断のfallback、free のクォータ残1）
      // もセットとして開始する。載せないと進行位置が残らず、再起動や別端末で
      // 「読んだのにまた出る／読まずに消える」になる。まとめクイズへ強制遷移
      // させないための除外は isLast 側で行う。
      await _start(sentences, setId: setId);
      return true;
    }

    state = DailySetState(
      setId: state.setId,
      sentences: state.sentences,
      index: state.index,
      pendingSets: _trimPending([
        ...state.pendingSets,
        PendingDailySet(setId: setId, sentences: sentences),
      ]),
    );
    await _persist();
    return false;
  }

  /// アプリ内で生成したセットを受け取る。配信と同じく、消化中のセットは
  /// 奪わず次のセットとして待たせる。表示を戻すのは呼び出し側。
  ///
  /// 戻り値は、その場で表示に切り替えてよいときだけ true。
  ///
  /// [firstSet] は初めて使う人の最初の1セット（例文1つ）。
  Future<bool> acceptGeneratedSet(
    List<ThaiSentence> sentences, {
    bool firstSet = false,
  }) =>
      _serialized(() => _acceptGeneratedSet(sentences, firstSet: firstSet));

  Future<bool> _acceptGeneratedSet(
    List<ThaiSentence> sentences, {
    required bool firstSet,
  }) async {
    if (sentences.isEmpty) return false;
    final setId = sentences.first.id;
    if (setId == null) {
      // ID が無いものは待機列に積んでも復元できない。従来どおり即開始する。
      await _start(sentences);
      return true;
    }
    return _acceptDeliveredSet(
      setId: firstSet ? '$setId${DailySetState.firstSetIdSuffix}' : setId,
      sentences: sentences,
    );
  }

  /// 縮める前のセットID。縮めたセットは同じセットの続きとして扱う
  /// （まとめクイズの語彙スコアの起点など）。
  static String baseSetId(String setId) => setId.split('~').first;

  /// 読みかけのセットを [size] 本まで縮める。縮めたら true。
  ///
  /// 入門者のセット本数を減らす前に配られた5本セットの途中で止まっている人を、
  /// 新しい本数のまとめクイズへ早く届かせるため。読んだ例文といま読んでいる
  /// 1本は残し、その先だけを落とす（落とした例文も履歴には残る）。
  ///
  /// 縮めたセットには新しい ID を振り、元のセットは完了として記録する。
  /// 同じ ID のままだと、マージが長いほうの並びを採るので（mergeDailySetProgress）
  /// 次の同期で元の本数に戻ってしまう。
  Future<bool> shrinkActiveSet(int size) =>
      _serialized(() => _shrinkActiveSet(size));

  Future<bool> _shrinkActiveSet(int size) async {
    final setId = state.setId;
    if (!state.isActive || setId == null) return false;
    final length = math.max(state.index + 1, size);
    // 2本未満にはしない（isLast が立たず、まとめクイズへ進めなくなる）。
    if (length < 2 || length >= state.sentences.length) return false;
    _markCompleted(setId);
    state = DailySetState(
      setId: '$setId~$length',
      sentences: state.sentences.sublist(0, length),
      index: state.index,
      pendingSets: state.pendingSets,
    );
    await _persist();
    return true;
  }

  /// 次の1本へ進む。セットを使い切っていたら null を返す（生成へ落とす合図）。
  Future<ThaiSentence?> advance() => _serialized(_advance);

  Future<ThaiSentence?> _advance() async {
    if (!state.hasNext) {
      return _promotePendingIfAny();
    }
    state = DailySetState(
      setId: state.setId,
      sentences: state.sentences,
      index: state.index + 1,
      pendingSets: state.pendingSets,
    );
    await _persist();
    return state.current;
  }

  /// [setId] のセットの [index] 本目（0 始まり）まで読んだことにする。
  ///
  /// 例文を縦スワイプで送る画面から呼ぶ。続けて送られても1本ずつ数えずに
  /// 済むよう、行き先の番号で受け取る。戻る方向には動かさず、別のセットに
  /// 替わっていたら何もしない。
  Future<void> advanceTo(String setId, int index) => _serialized(() async {
        if (state.setId != setId ||
            index <= state.index ||
            index >= state.sentences.length) {
          return;
        }
        state = DailySetState(
          setId: setId,
          sentences: state.sentences,
          index: index,
          pendingSets: state.pendingSets,
        );
        await _persist();
      });

  Future<void> clear() => _serialized(_clear);

  /// リセット中に古い進捗をサーバーへ書き戻さない。開始済みの同期は先に完了させる。
  Future<void> pauseSync() async {
    _syncPaused = true;
    _remoteSyncDirty = false;
    await settled;
  }

  void resumeSync() => _syncPaused = false;

  Future<void> _clear() async {
    state = const DailySetState();
    _completedSetIds = const [];
    _droppedSetIds = const [];
    await _progress.clear();
  }

  Future<T> _serialized<T>(Future<T> Function() operation) async {
    final previous = _operationTail;
    final done = Completer<void>();
    _operationTail = done.future;
    await previous;
    try {
      return await operation();
    } finally {
      done.complete();
    }
  }

  Future<ThaiSentence?> _promotePendingIfAny() async {
    _markCompleted(state.setId);
    if (state.pendingSets.isEmpty) {
      state = const DailySetState();
      await _persist();
      return null;
    }

    final next = state.pendingSets.first;
    final remaining = state.pendingSets.skip(1).toList();
    state = DailySetState(
      setId: next.setId,
      sentences: next.sentences,
      pendingSets: remaining,
    );
    await _persist();
    return next.sentences.first;
  }

  /// 待機列を上限（maxPendingSets）まで詰める。残すのは新しいほう。
  ///
  /// 落としたセットは「捨てた」として端末にだけ記録する。記録しないと、
  /// Firestore に残った同じセットが次の同期でまた積み直される。完了として
  /// 記録してはいけない。完了は全端末に効くので、落としたのが別端末の
  /// 読みかけセットだと、その続きが全端末から消える。
  List<PendingDailySet> _trimPending(List<PendingDailySet> pending) {
    if (pending.length <= maxPendingSets) return pending;
    final dropped = pending.take(pending.length - maxPendingSets);
    for (final set in dropped) {
      _markDropped(set.setId);
    }
    return pending.skip(pending.length - maxPendingSets).toList();
  }

  void _markDropped(String setId) {
    if (_droppedSetIds.contains(setId)) return;
    _droppedSetIds = trimCompletedSetIds([..._droppedSetIds, setId]);
  }

  /// セットから抜けるときは必ず完了として記録する。記録が漏れると、Firestore に
  /// 残った同じセットが merge で未完了の正本と見なされ、いま開始したセットを
  /// 待機側へ押しやってカーソルが巻き戻る。
  void _markCompleted(String? setId) {
    if (setId == null || _completedSetIds.contains(setId)) return;
    _completedSetIds = trimCompletedSetIds([..._completedSetIds, setId]);
  }

  /// いまの状態を、ローカルと Firestore で共通の形に落とす。
  DailySetProgressSnapshot _snapshot() => DailySetProgressSnapshot(
        active: state.isActive && state.setId != null
            ? DailySetRef.fromSentences(state.setId!, state.sentences)
            : null,
        // 位置の正本は「いま読んでいる例文のID」。番号は並びから引き直す。
        activeSentenceId: state.current?.id,
        pending: [
          for (final pending in state.pendingSets)
            DailySetRef.fromSentences(pending.setId, pending.sentences),
        ],
        completedSetIds: _completedSetIds,
        droppedSetIds: _droppedSetIds,
      );

  /// 端末の続きを確定させる。Firestore は待たない。
  ///
  /// 正本は端末のローカル状態として扱い、Firestore との突き合わせは後ろで回す。
  /// 通信を待って表示を止めると、機内・低速回線で「開いたのに例文が出ない」
  /// になり、待った末にカーソルが動いて画面が切り替わる。
  Future<void> _persist() async {
    await _saveLocal();
    _scheduleRemoteSync();
  }

  /// Firestore とのマージを1本だけ予約する。予約済みなら重ねない。
  void _scheduleRemoteSync() {
    if (_syncPaused || !mounted) return;
    if (_remoteSyncFuture != null) {
      _remoteSyncDirty = true;
      return;
    }
    late final Future<void> future;
    future = _mergeRemote().whenComplete(() {
      if (identical(_remoteSyncFuture, future)) _remoteSyncFuture = null;
      if (_remoteSyncDirty && mounted) {
        _remoteSyncDirty = false;
        _scheduleRemoteSync();
      }
    });
    _remoteSyncFuture = future;
  }

  /// ローカルの状態を Firestore の正本とマージして反映する。
  ///
  /// マージに失敗しても端末側の続きは保存済みなので、学習は止まらない。
  Future<void> _mergeRemote() async {
    // 破棄後に走ることがある（アプリ終了・テストの後始末）。ここから先は
    // provider を読むので、生きているときだけ進める。
    if (!mounted) return;
    // provider の参照と送信状態は await をまたぐ前に取る。通信中に進んだ
    // ローカル状態は、完了後の foreground merge で重ね直す。
    final store = _progressStore;
    final adopt = _adoptNextRemote;
    _adoptNextRemote = false;
    final localAtRequest = _snapshot();
    final merged = await store.merge(localAtRequest);
    if (merged == null || !mounted) return;
    // 通信中も advance/start は止めない。反映だけをローカル操作と直列化し、
    // その時点で学習中のセットとカーソルは維持する。
    var adopted = false;
    await _serialized(() async {
      if (!mounted) return;
      final localNow = _snapshot();
      // クラウド側に合わせるのは、通信中にこの端末で何も進めていないときだけ。
      // 進めていれば、その操作のほうが新しい。
      adopted = adopt &&
          jsonEncode(localNow.toJson()) == jsonEncode(localAtRequest.toJson());
      final reconciled = adopted
          ? merged
          : mergeDailySetProgressPreservingLocalActive(merged, localNow);
      await _apply(reconciled);
      if (mounted) await _saveLocal();
    });
    if (adopted) {
      await _adoptRemoteSummaryQuiz(store);
      await _adoptRemoteConfirmationQuiz(store);
    }
  }

  /// 別端末で答え終えた確認クイズを、この端末のレコードへ取り込む。
  ///
  /// 取り込むのは、いま読んでいる1本のものだけ。これで「次へ」がこの端末でも
  /// 進めるようになり、同じ1本の確認クイズを出し直さない（答えを二重に
  /// 語彙スコアへ送らない）。
  Future<void> _adoptRemoteConfirmationQuiz(
    DailySetProgressStore store,
  ) async {
    final currentId = state.current?.id;
    if (!mounted || currentId == null) return;
    final remote = await store.fetchConfirmationQuiz();
    if (remote == null || !mounted) return;
    await _serialized(() async {
      if (!mounted || state.current?.id != remote.sentenceId) return;
      await _progress.update((current) {
        if (current.confirmationQuizSentenceId == remote.sentenceId &&
            current.confirmationQuiz?['phase'] == 'summary') {
          return current;
        }
        return current.copyWith(
          confirmationQuizSentenceId: remote.sentenceId,
          confirmationQuiz: remote.quiz,
        );
      });
    });
  }

  /// 答え終えた確認クイズを別端末へ送る。持ち主はいま読んでいる1本。
  void pushConfirmationQuiz(String sentenceId, Map<String, dynamic> quiz) {
    if (_syncPaused || !mounted || state.current?.id != sentenceId) return;
    unawaited(_progressStore.saveConfirmationQuiz(sentenceId, quiz));
  }

  /// 別端末で解きかけたまとめクイズを、この端末のレコードへ取り込む。
  ///
  /// 取り込むのは、同じセットの最後の1本にいて、別端末のほうが先まで
  /// 答えているときだけ。画面をまとめクイズへ切り替えるのは呼び出し側。
  Future<void> _adoptRemoteSummaryQuiz(DailySetProgressStore store) async {
    if (!mounted || !state.isLast) return;
    final remote = await store.fetchSummaryQuiz();
    if (remote == null || !mounted) return;
    await _serialized(() async {
      if (!mounted || !state.isLast || state.setId != remote.setId) return;
      await _progress.update((current) {
        if (summaryQuizProgress(remote.quiz) <=
            summaryQuizProgress(current.summaryQuiz)) {
          return current;
        }
        return current.copyWith(summaryQuiz: remote.quiz);
      });
    });
  }

  /// まとめクイズの途中経過を別端末へ送る。持ち主は進行中のセット。
  ///
  /// まとめクイズはセットの最後の1本のあとで解くので、そこにいないときの
  /// 保存（セットを消化していない自発のまとめクイズ）は送らない。
  void pushSummaryQuiz(Map<String, dynamic> quiz) {
    if (_syncPaused || !mounted || !state.isLast) return;
    final setId = state.setId;
    if (setId == null) return;
    unawaited(_progressStore.saveSummaryQuiz(setId, quiz));
  }

  Future<void> _saveLocal() async {
    if (!mounted) return;
    // state は await をまたぐ前に写し取る。破棄後に読むと例外になるうえ、
    // 待っているあいだに進んだ位置を書き戻してしまう。
    final snapshot = _snapshot();
    await _progress.update((current) {
      final sentenceChanged =
          current.set.activeSentenceId != snapshot.activeSentenceId;
      final setChanged = current.set.active?.setId != snapshot.active?.setId;
      if (!sentenceChanged && !setChanged) {
        return current.copyWith(set: snapshot);
      }
      // 読む1本が変わったら、その1本の確認クイズ（受けた記録と、描き直す材料）は
      // 連れて行かない。セットごと変わったならまとめクイズも同じ。持ち主を保存へ
      // 添えて毎回突き合わせる代わりに、捨てる場所をここ1か所にする。
      return current.copyWith(
        set: snapshot,
        clearConfirmation: true,
        clearSummaryQuiz: setChanged,
      );
    });
  }

  /// スナップショットの例文IDを実体へ解決して state に反映する。
  /// ローカル保存とクラウド正本のどちらも同じ経路を通る。
  Future<void> _apply(DailySetProgressSnapshot? snapshot) async {
    if (snapshot == null || !mounted) return;
    // 解決中に provider が破棄されても ref を読み直さないよう、依存先を先に取る。
    final repository = _repository;
    final progressStore = _progressStore;
    _completedSetIds = snapshot.completedSetIds;
    // クラウドの正本は捨てたセットを持たない。端末の記録と合わせて持ち続ける。
    _droppedSetIds = trimCompletedSetIds(
      {..._droppedSetIds, ...snapshot.droppedSetIds},
    );

    final pending = <PendingDailySet>[];
    for (final ref in snapshot.pending) {
      // この端末が捨てたセットは待機列へ戻さない。読んでいるセット（active）は
      // 別端末で読みかけのものかもしれないので、ここでは弾かない。
      if (_droppedSetIds.contains(ref.setId)) continue;
      final sentences = await _resolve(
        ref.sentenceIds,
        repository,
        progressStore,
      );
      if (sentences.isNotEmpty) {
        pending.add(PendingDailySet(setId: ref.setId, sentences: sentences));
      }
    }
    // 別端末や旧ビルドが積んだぶんも、ここで上限まで詰める。
    final trimmed = _trimPending(pending);

    final activeRef = snapshot.active;
    // 読んでいた1本（snapshot.activeIndex が指す位置）より前に何本残ったかが、
    // そのまま復元後の位置になる。消えた例文（履歴から削除された等）は詰めて
    // 扱い、読んでいた1本自体が消えていれば次に残っている1本を指す。
    final anchorAt = snapshot.activeIndex;
    var index = 0;
    final active = <ThaiSentence>[];
    if (activeRef != null) {
      for (var i = 0; i < activeRef.sentenceIds.length; i++) {
        final sentence = await _fetch(
          activeRef.sentenceIds[i],
          repository,
          progressStore,
        );
        if (sentence == null) continue;
        if (i < anchorAt) index++;
        active.add(sentence);
      }
    }

    // 例文の解決はローカルDBとFirestoreをまたぐので、この間に画面が破棄される
    // ことがある。dispose 後に state を代入すると StateNotifier が例外を投げる。
    if (!mounted) return;
    if (active.isEmpty) {
      state = DailySetState(pendingSets: trimmed);
      return;
    }
    state = DailySetState(
      setId: activeRef!.setId,
      sentences: active,
      index: index.clamp(0, active.length - 1),
      pendingSets: trimmed,
    );
  }

  Future<List<ThaiSentence>> _resolve(
    List<String> ids,
    SentenceRepository repository,
    DailySetProgressStore progressStore,
  ) async {
    final sentences = <ThaiSentence>[];
    for (final id in ids) {
      final sentence = await _fetch(id, repository, progressStore);
      if (sentence != null) sentences.add(sentence);
    }
    return sentences;
  }

  /// ローカルDBを先に見る。別端末で受け取った例文だけ配信docから引き直し、
  /// 引けたらローカルにも入れて以後の復元を通信なしで済ませる。
  Future<ThaiSentence?> _fetch(
    String id,
    SentenceRepository repository,
    DailySetProgressStore progressStore,
  ) async {
    final local = await repository.getSentenceById(id);
    if (local != null) return local;
    final remote = await progressStore.fetchSentence(id);
    if (remote != null) await repository.saveSentence(remote);
    return remote;
  }
}

/// 答えた記録のある最後の1本の「次」を、再開位置として返す。
///
/// 記録が飛び飛びでも、いちばん先の1本を基準にする（途中の1本だけ答えずに
/// 進んでいることがある）。1本も無ければ先頭から。
@visibleForTesting
int resumeIndexFromAnswers(List<String> sentenceIds, Set<String> answered) {
  var furthest = -1;
  for (var i = 0; i < sentenceIds.length; i++) {
    if (answered.contains(sentenceIds[i])) furthest = i;
  }
  return furthest + 1;
}

final dailySetProgressStoreProvider = Provider<DailySetProgressStore>((ref) {
  return FirestoreDailySetProgressStore();
});

/// 端末側の学習レコード。セット・段・クイズの書き手が共有する。
final learningProgressStoreProvider = Provider<LearningProgressStore>((ref) {
  return LearningProgressStore();
});

final dailySetProvider =
    StateNotifierProvider<DailySetController, DailySetState>((ref) {
  final controller = DailySetController(
    ref,
    () => ref.read(dailySetProgressStoreProvider),
    ref.read(learningProgressStoreProvider),
  );
  // アプリからの生成もセット単位。生成経路が複数あるので、呼び出し側それぞれで
  // カーソルを立てるのではなく、生成結果を1か所で拾う。
  ref.listen<SentenceState>(sentenceControllerProvider, (_, next) {
    if (next is! SentenceStateSuccess || !next.generated) return;
    final generated = next.generatedSet;
    if (generated.isEmpty) return;
    // 消化中のセットは奪わない。日付が変わった朝の自動生成（クォータ復活・
    // daily_sentence_generated=false）はセットの途中でも走るので、ここで
    // start すると残りが履歴にしか残らず「飛ばされた」ように見える。
    controller
        .acceptGeneratedSet(generated, firstSet: next.firstSet)
        .then((accepted) {
      if (accepted) return;
      // 待機列へ回したぶんを表示したままにすると、進捗（2/5）と本文がずれる。
      // 消化中の1本へ戻す。
      final current = controller.currentState.current;
      if (current != null) {
        ref.read(sentenceControllerProvider.notifier).showSentence(current);
      }
    });
  });
  return controller;
});
