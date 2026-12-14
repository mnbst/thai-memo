import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

/// Apple のサーバーで発音を判定してよいかを聞くシート（iOS）。
///
/// 端末内にタイ語の認識データが入らない人にだけ出す。同意したら true を返す。
Future<bool> showServerRecognitionConsentSheet(BuildContext context) async {
  final agreed = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const _ConsentSheet(),
  );
  return agreed ?? false;
}

class _ConsentSheet extends StatelessWidget {
  const _ConsentSheet();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = L10n.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.pronunciationServerConsentTitle,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            _Point(
              icon: Icons.mic_none,
              text: l10n.pronunciationServerConsentSend,
            ),
            _Point(
              icon: Icons.lock_outline,
              text: l10n.pronunciationServerConsentNotOurs,
            ),
            _Point(
              icon: Icons.wifi,
              text: l10n.pronunciationServerConsentOnline,
            ),
            _Point(
              icon: Icons.settings_outlined,
              text: l10n.pronunciationServerConsentRevoke,
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(l10n.pronunciationServerUse),
              ),
            ),
            const SizedBox(height: 4),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(l10n.pronunciationServerConsentLater),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Point extends StatelessWidget {
  const _Point({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }
}
