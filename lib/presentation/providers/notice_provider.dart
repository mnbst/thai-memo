import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/config/app_config.dart';
import '../../core/platform/store_platform.dart';
import '../../data/models/notice.dart';
import 'remaining_quota_provider.dart';

/// 一覧に出す件数。
const int noticeLimit = 20;

/// 全員へのお知らせ（新しい順）。送信した瞬間に開いているアプリへも届くよう、
/// 購読し続ける。
final noticeFeedProvider = StreamProvider<List<Notice>>((ref) {
  final uid = ref.watch(authUidProvider).valueOrNull;
  if (uid == null) return Stream.value(const []);
  return _watch(FirebaseFirestore.instance.collection('notices'));
});

/// ログイン中の本人だけに宛てたお知らせ（新しい順）。
final personalNoticeFeedProvider = StreamProvider<List<Notice>>((ref) {
  final uid = ref.watch(authUidProvider).valueOrNull;
  if (uid == null) return Stream.value(const []);
  return _watch(FirebaseFirestore.instance
      .collection('users')
      .doc(uid)
      .collection('notices'));
});

Stream<List<Notice>> _watch(
        CollectionReference<Map<String, dynamic>> notices) =>
    notices
        .orderBy('published_at', descending: true)
        .limit(noticeLimit)
        .snapshots()
        .map((snapshot) => [
              for (final doc in snapshot.docs)
                if (Notice.fromMap(doc.id, doc.data()) case final notice?)
                  notice,
            ]);

/// 動いているアプリの版。
final appVersionProvider = FutureProvider<String>(
    (ref) async => (await PackageInfo.fromPlatform()).version);

/// お知らせの既読。[opened] は一覧で見たもの、[ids] は中身を開いたもの。[since] は
/// これより前に送られたものを未読にしない時刻（ミリ秒）。
///
/// [opened] を時刻で持つと、本人宛てがあとから届いたり、アカウントを替えたりした
/// ときに、まだ見ていないものまで見たことになる。
typedef NoticeRead = ({Set<String> opened, int since, Set<String> ids});

/// 端末に残っている記録を読み終えるまでは null。
final noticeReadProvider =
    StateNotifierProvider<NoticeReadController, NoticeRead?>(
        (ref) => NoticeReadController());

class NoticeReadController extends StateNotifier<NoticeRead?> {
  NoticeReadController() : super(null) {
    _loaded = _load();
  }

  late final Future<void> _loaded;

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    state = (
      opened: {...?prefs.getStringList(AppConfig.prefKeyNoticeOpenedIds)},
      since: prefs.getInt(AppConfig.prefKeyNoticeSince) ?? 0,
      ids: {...?prefs.getStringList(AppConfig.prefKeyNoticeReadIds)},
    );
  }

  /// 初めて使う人に、入れる前のお知らせを未読として見せない。
  Future<void> startFrom(DateTime at) async {
    final ms = at.millisecondsSinceEpoch;
    await _update((now) => (opened: now.opened, since: ms, ids: now.ids));
  }

  /// [ids] が並んだ一覧を開いた。
  Future<void> markOpened(Iterable<String> ids) =>
      _update((now) => now.opened.containsAll(ids)
          ? now
          : (opened: {...now.opened, ...ids}, since: now.since, ids: now.ids));

  /// 中身を開いた。
  Future<void> markRead(String id) => _update((now) => now.ids.contains(id)
      ? now
      : (opened: now.opened, since: now.since, ids: {...now.ids, id}));

  Future<void> _update(NoticeRead Function(NoticeRead now) change) async {
    await _loaded;
    if (!mounted) return;
    final next = change(state!);
    if (next == state) return;
    state = next;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
        AppConfig.prefKeyNoticeOpenedIds, next.opened.toList());
    await prefs.setInt(AppConfig.prefKeyNoticeSince, next.since);
    await prefs.setStringList(
        AppConfig.prefKeyNoticeReadIds, next.ids.toList());
  }
}

/// この端末（iOS / Android）に向けたお知らせ。全員宛てと本人宛てを新しい順に混ぜる。
final noticesProvider = Provider<List<Notice>>((ref) {
  final store = StorePlatform.current.id;
  final notices = [
    for (final feed in [
      ref.watch(noticeFeedProvider),
      ref.watch(personalNoticeFeedProvider),
    ])
      // アカウントを替えた直後は、読み込み中のまま前の人の値が残っている。
      if (!feed.isLoading && !feed.hasError)
        for (final notice in feed.requireValue)
          if (notice.platforms.contains(store)) notice,
  ]..sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
  return notices.take(noticeLimit).toList();
});

/// まだ中身を開いていないお知らせの id（一覧の行に赤い点を付ける）。
final unreadNoticeIdsProvider = Provider<Set<String>>((ref) {
  final read = ref.watch(noticeReadProvider);
  final version = ref.watch(appVersionProvider).valueOrNull;
  if (read == null || version == null) return const {};
  return {
    for (final notice in ref.watch(noticesProvider))
      if (notice.publishedAt.millisecondsSinceEpoch > read.since &&
          !read.ids.contains(notice.id) &&
          notice.concerns(version))
        notice.id,
  };
});

/// 一覧を開くまで、設定タブと「お知らせ」の行に付けておく赤い点。
final hasUnreadNoticeProvider = Provider<bool>((ref) {
  final opened = ref.watch(noticeReadProvider)?.opened ?? const {};
  final unread = ref.watch(unreadNoticeIdsProvider);
  return unread.any((id) => !opened.contains(id));
});
