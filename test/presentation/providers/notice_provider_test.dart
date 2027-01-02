import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thai_memo/data/models/notice.dart';
import 'package:thai_memo/l10n/app_localizations.dart';
import 'package:thai_memo/presentation/providers/notice_provider.dart';
import 'package:thai_memo/presentation/screens/notice_list_screen.dart';
import 'package:thai_memo/presentation/widgets/notice_sheet.dart';

Notice _notice(
  int day, {
  NoticeKind kind = NoticeKind.update,
  String? version = '1.4.53',
  List<String> platforms = const ['ios', 'android'],
}) =>
    Notice(
      id: '$day',
      kind: kind,
      publishedAt: DateTime(2027, 1, day),
      version: version,
      platforms: platforms,
      title: {'ja': '見出し$day'},
    );

Future<ProviderContainer> _container(
  List<Notice> notices, {
  String version = '1.4.52',
  Stream<List<Notice>>? personal,
}) async {
  final container = ProviderContainer(overrides: [
    noticeFeedProvider.overrideWith((ref) => Stream.value(notices)),
    personalNoticeFeedProvider
        .overrideWith((ref) => personal ?? Stream.value(const [])),
    appVersionProvider.overrideWith((ref) async => version),
  ]);
  addTearDown(container.dispose);
  container.listen(hasUnreadNoticeProvider, (_, __) {});
  await container.read(noticeFeedProvider.future);
  await container.read(appVersionProvider.future);
  await pumpEventQueue();
  return container;
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
  });
  tearDown(() => debugDefaultTargetPlatformOverride = null);

  test('版は数字として比べる', () {
    expect(isOlderVersion('1.4.9', '1.4.52'), isTrue);
    expect(isOlderVersion('1.4.52', '1.4.52'), isFalse);
    expect(isOlderVersion('1.5.0', '1.4.52'), isFalse);
  });

  test('送信時刻の無い doc は読まない', () {
    expect(
        Notice.fromMap('a', {
          'title': {'ja': 'あ'}
        }),
        isNull);
    final notice = Notice.fromMap('a', {
      'kind': 'update',
      'published_at': Timestamp(1, 0),
      'version': '1.4.53',
      'platforms': ['ios'],
      'title': {'ja': 'あ', 'en': 'a'},
    })!;
    expect(notice.kind, NoticeKind.update);
    expect(notice.platforms, ['ios']);
    expect(notice.titleFor('ko'), 'a');
  });

  test('古い版の人には、一覧を開くまで赤い点を付ける', () async {
    final c = await _container([_notice(3), _notice(2)]);
    expect(c.read(hasUnreadNoticeProvider), isTrue);
    await c.read(noticeReadProvider.notifier).markOpened(['3', '2']);
    expect(c.read(hasUnreadNoticeProvider), isFalse);

    final restarted = await _container([_notice(3)]);
    expect(restarted.read(hasUnreadNoticeProvider), isFalse);
    final next = await _container([_notice(4), _notice(3)]);
    expect(next.read(hasUnreadNoticeProvider), isTrue);
  });

  test('更新した人には赤い点を付けない（一覧には残る）', () async {
    final c = await _container([_notice(3)], version: '1.4.53');
    expect(c.read(hasUnreadNoticeProvider), isFalse);
    expect(c.read(noticesProvider), hasLength(1));
  });

  test('ふつうのお知らせは、版に関係なく赤い点を付ける', () async {
    final c = await _container(
      [_notice(3, kind: NoticeKind.info, version: null)],
      version: '1.4.99',
    );
    expect(c.read(hasUnreadNoticeProvider), isTrue);
  });

  test('行の赤い点は、中身を開いたものだけ消える', () async {
    final c = await _container([_notice(3), _notice(2)]);
    final read = c.read(noticeReadProvider.notifier);
    await read.markOpened(['3', '2']);
    expect(c.read(unreadNoticeIdsProvider), {'3', '2'});
    await read.markRead('3');
    expect(c.read(unreadNoticeIdsProvider), {'2'});

    final restarted = await _container([_notice(3), _notice(2)]);
    expect(restarted.read(unreadNoticeIdsProvider), {'2'});
  });

  test('入れる前に配信されたぶんは未読にしない', () async {
    final c = await _container([_notice(3), _notice(1)]);
    await c.read(noticeReadProvider.notifier).startFrom(DateTime(2027, 1, 2));
    expect(c.read(unreadNoticeIdsProvider), {'3'});
    expect(c.read(hasUnreadNoticeProvider), isTrue);
  });

  test('本人宛てを、全員宛てと新しい順に混ぜる', () async {
    final c = await _container([_notice(4), _notice(2)],
        personal: Stream.value([_notice(3)]));
    expect([for (final n in c.read(noticesProvider)) n.id], ['4', '3', '2']);
  });

  test('一覧を開いたあとに古い本人宛てが届いても、赤い点を付ける', () async {
    final personal = StreamController<List<Notice>>();
    addTearDown(personal.close);
    final c = await _container([_notice(4)], personal: personal.stream);
    await c.read(noticeReadProvider.notifier).markOpened(['4']);
    expect(c.read(hasUnreadNoticeProvider), isFalse);
    personal.add([_notice(3)]);
    await pumpEventQueue();
    expect([for (final n in c.read(noticesProvider)) n.id], ['4', '3']);
    expect(c.read(hasUnreadNoticeProvider), isTrue);
  });

  test('本人宛てを読めなくても、全員宛ては出す', () async {
    final c = await _container([_notice(4)],
        personal: Stream.error(StateError('permission-denied')));
    expect([for (final n in c.read(noticesProvider)) n.id], ['4']);
  });

  test('アカウントを替えた直後に、前の人宛てを出さない', () async {
    final uid = StateProvider((ref) => 'a');
    final next = StreamController<List<Notice>>();
    addTearDown(next.close);
    final c = ProviderContainer(overrides: [
      noticeFeedProvider.overrideWith((ref) => Stream.value([_notice(4)])),
      personalNoticeFeedProvider.overrideWith((ref) =>
          ref.watch(uid) == 'a' ? Stream.value([_notice(3)]) : next.stream),
    ]);
    addTearDown(c.dispose);
    c.listen(noticesProvider, (_, __) {});
    await pumpEventQueue();
    expect([for (final n in c.read(noticesProvider)) n.id], ['4', '3']);
    c.read(uid.notifier).state = 'b';
    await pumpEventQueue();
    expect([for (final n in c.read(noticesProvider)) n.id], ['4']);
  });

  test('ほかの OS 向けは出さない', () async {
    final c = await _container([
      _notice(3, platforms: const ['android'])
    ]);
    expect(c.read(noticesProvider), isEmpty);
    expect(c.read(hasUnreadNoticeProvider), isFalse);
  });

  for (final lang in ['ja', 'en', 'ko']) {
    testWidgets('一覧から開き、×で閉じる（$lang）', (tester) async {
      final c = await tester.runAsync(() => _container([
            _notice(3),
            _notice(2, version: '1.4.52'),
          ]));
      await tester.pumpWidget(UncontrolledProviderScope(
        container: c!,
        child: MaterialApp(
          locale: Locale(lang),
          localizationsDelegates: L10n.localizationsDelegates,
          supportedLocales: L10n.supportedLocales,
          home: const NoticeListScreen(),
        ),
      ));
      await tester.runAsync(pumpEventQueue);
      await tester.pump();
      expect(c.read(hasUnreadNoticeProvider), isFalse);

      // 2（もう入っている版）には付かず、3 だけが未読。
      expect(find.byType(Badge), findsOneWidget);
      // 古い版の人には更新のリンクが付く。
      await tester.tap(find.text('見出し3'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(TextButton), findsOneWidget);
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byIcon(Icons.close_rounded), findsNothing);

      await tester.runAsync(pumpEventQueue);
      await tester.pump();
      expect(find.byType(Badge), findsNothing);

      // もう入っている版のお知らせには付かない。
      await tester.tap(find.text('見出し2'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(NoticeKindChip), findsNWidgets(3));
      expect(find.byType(TextButton), findsNothing);
      await tester.pumpWidget(const SizedBox());
      debugDefaultTargetPlatformOverride = null;
    });
  }
}
