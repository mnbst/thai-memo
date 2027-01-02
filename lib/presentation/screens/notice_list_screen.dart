import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/notice.dart';
import '../../l10n/app_localizations.dart';
import '../providers/notice_provider.dart';
import '../widgets/notice_sheet.dart';

/// これまでのお知らせ。設定タブのいちばん上から開く。開くとタブの赤い点が消え、
/// 行の赤い点は中身を開くまで残る。
class NoticeListScreen extends ConsumerStatefulWidget {
  static const routeName = 'notice_list';

  const NoticeListScreen({super.key});

  @override
  ConsumerState<NoticeListScreen> createState() => _NoticeListScreenState();
}

class _NoticeListScreenState extends ConsumerState<NoticeListScreen> {
  @override
  void initState() {
    super.initState();
    // 開いている間に届いたぶんも、見たことにする。
    ref.listenManual(noticesProvider, (_, notices) {
      if (notices.isEmpty) return;
      final ids = [for (final n in notices) n.id];
      Future.microtask(() {
        if (mounted) ref.read(noticeReadProvider.notifier).markOpened(ids);
      });
    }, fireImmediately: true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final notices = ref.watch(noticesProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsNotices)),
      body: notices.isEmpty
          ? Center(
              child: Text(
                l10n.noticeEmpty,
                style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [for (final n in notices) _NoticeTile(notice: n)],
            ),
    );
  }
}

class _NoticeTile extends ConsumerWidget {
  const _NoticeTile({required this.notice});

  final Notice notice;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread = ref.watch(unreadNoticeIdsProvider).contains(notice.id);
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall
        ?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final lang = Localizations.localeOf(context).languageCode;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
        onTap: () {
          ref.read(noticeReadProvider.notifier).markRead(notice.id);
          showNoticeSheet(context, notice);
        },
        title: Row(children: [
          NoticeKindChip(kind: notice.kind),
          const SizedBox(width: 10),
          Text(
            MaterialLocalizations.of(context)
                .formatShortMonthDay(notice.publishedAt.toLocal()),
            style: muted,
          ),
          if (unread) ...[
            const SizedBox(width: 8),
            const Badge(smallSize: 10),
          ],
        ]),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(notice.titleFor(lang),
                  style: theme.textTheme.bodyLarge
                      ?.copyWith(fontWeight: FontWeight.w600)),
              if (notice.version case final version?)
                Text(L10n.of(context).noticeVersion(version), style: muted),
            ],
          ),
        ),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
