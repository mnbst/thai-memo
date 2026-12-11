import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

/// アップデート項目の種類。項目の見出しの上に札として出す。
enum WhatsNewKind {
  feature,
  improvement,
  bugFix;

  String label(L10n l10n) => switch (this) {
        feature => l10n.whatsNewKindFeature,
        improvement => l10n.whatsNewKindImprovement,
        bugFix => l10n.whatsNewKindBugFix,
      };
}

/// アップデート内容の1項目。
class WhatsNewItem {
  const WhatsNewItem({
    required this.kind,
    required this.icon,
    required this.title,
    required this.body,
  });

  final WhatsNewKind kind;
  final IconData icon;
  final String title;
  final String body;
}

/// あるバージョンのアップデート内容。
class WhatsNew {
  const WhatsNew({required this.version, required this.items});

  final String version;
  final List<WhatsNewItem> items;
}

/// アップデート内容を知らせるダイアログ。
class WhatsNewDialog extends StatelessWidget {
  const WhatsNewDialog({super.key, required this.whatsNew});

  final WhatsNew whatsNew;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return AlertDialog(
      icon: Icon(Icons.auto_awesome_rounded, color: cs.primary, size: 32),
      iconPadding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
      title: Column(
        children: [
          Text(l10n.whatsNewTitle),
          const SizedBox(height: 4),
          Text(
            l10n.whatsNewVersion(whatsNew.version),
            style:
                theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
          ),
        ],
      ),
      titlePadding: const EdgeInsets.symmetric(horizontal: 24),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, item) in whatsNew.items.indexed) ...[
            if (i > 0) const SizedBox(height: 14),
            _Item(item: item),
          ],
        ],
      ),
      scrollable: true,
      contentPadding: const EdgeInsets.fromLTRB(24, 16, 24, 12),
      actionsPadding: const EdgeInsets.fromLTRB(24, 4, 24, 20),
      actions: [
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.whatsNewOk),
          ),
        ),
      ],
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({required this.item});

  final WhatsNewItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: cs.primaryContainer,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(item.icon, size: 18, color: cs.onPrimaryContainer),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _KindChip(kind: item.kind),
              const SizedBox(height: 4),
              Text(
                item.title,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 2),
              Text(
                item.body,
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: cs.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _KindChip extends StatelessWidget {
  const _KindChip({required this.kind});

  final WhatsNewKind kind;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final (bg, fg) = switch (kind) {
      WhatsNewKind.bugFix => (cs.errorContainer, cs.onErrorContainer),
      _ => (cs.secondaryContainer, cs.onSecondaryContainer),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        kind.label(L10n.of(context)),
        style: theme.textTheme.labelSmall
            ?.copyWith(color: fg, fontWeight: FontWeight.w600),
      ),
    );
  }
}

/// アップデート内容のダイアログを表示する。
Future<void> showWhatsNewDialog(BuildContext context, WhatsNew whatsNew) {
  return showDialog<void>(
    context: context,
    builder: (context) => WhatsNewDialog(whatsNew: whatsNew),
  );
}
