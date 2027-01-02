import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/platform/store_platform.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/notice.dart';
import '../../l10n/app_localizations.dart';
import '../providers/notice_provider.dart';
import 'mascot.dart';

/// お知らせを下から出す。右上の×で閉じる。
Future<void> showNoticeSheet(BuildContext context, Notice notice) =>
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _NoticeSheet(notice: notice),
    );

class _NoticeSheet extends ConsumerWidget {
  const _NoticeSheet({required this.notice});

  final Notice notice;

  static const double _mascotSize = 104;
  static const double _cardTop = 52;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final l10n = L10n.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final body = notice.bodyFor(lang);
    final needsUpdate =
        notice.needsUpdate(ref.watch(appVersionProvider).valueOrNull);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(top: _cardTop),
              constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(context).height * .7),
              decoration: BoxDecoration(
                color: cs.surface,
                borderRadius: BorderRadius.circular(28),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 56, 24, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    NoticeKindChip(kind: notice.kind),
                    const SizedBox(height: 10),
                    Text(
                      notice.titleFor(lang),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    if (notice.version case final version?)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          l10n.noticeVersion(version),
                          style: theme.textTheme.bodyMedium
                              ?.copyWith(color: cs.onSurfaceVariant),
                        ),
                      ),
                    if (body.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text(
                          body,
                          textAlign: TextAlign.center,
                          style:
                              theme.textTheme.bodyLarge?.copyWith(height: 1.6),
                        ),
                      ),
                    if (needsUpdate)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: TextButton(
                          onPressed: () => _openStore(context),
                          style: TextButton.styleFrom(
                            foregroundColor: cs.primary,
                            minimumSize: const Size(120, 48),
                            textStyle: theme.textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          child: Text(l10n.noticeUpdateButton),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const Mascot(mood: MascotMood.happy, size: _mascotSize),
            PositionedDirectional(
              top: _cardTop + 8,
              end: 8,
              child: IconButton(
                onPressed: () => Navigator.pop(context),
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                icon: const Icon(Icons.close_rounded),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openStore(BuildContext context) async {
    final navigator = Navigator.of(context);
    final opened = await launchUrl(
      Uri.parse(StorePlatform.current.updateUrl),
      mode: LaunchMode.externalApplication,
    );
    if (opened && navigator.mounted) navigator.pop();
  }
}

class NoticeKindChip extends StatelessWidget {
  const NoticeKindChip({super.key, required this.kind});

  final NoticeKind kind;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final (color, label) = switch (kind) {
      NoticeKind.update => (AppColors.jade, l10n.noticeKindUpdate),
      NoticeKind.info => (AppColors.goldInk, l10n.settingsNotices),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(label,
          style: TextStyle(
              color: color, fontSize: 13, fontWeight: FontWeight.w700)),
    );
  }
}
