import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/app_config.dart';
import '../../core/constants/generation_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/constants/generation_labels.dart';
import '../../l10n/app_localizations.dart';
import '../providers/remaining_quota_provider.dart';
import '../providers/settings_provider.dart';
import '../screens/paywall_screen.dart';
import 'topic_style.dart';

/// テーマ文字列から表示用の短いラベル（括弧前の名称）を返す。null は「おまかせ」。
String topicShortLabel(L10n l10n, String? topic) {
  if (topic == null) return l10n.settingsTopicRandom;
  return topicLabel(l10n, topic).name;
}

/// 次の例文のテーマを文脈付きで表示し、変更導線を提供する。課金導線として全ユーザーに表示。
/// Free: 「おまかせ」表示＋「テーマを選ぶ」でペイウォール / Premium・トライアル中: 「変更」で選択。
class NextSentenceTopicLabel extends ConsumerWidget {
  /// ペイウォール計測用のソース名。
  final String paywallSource;

  /// 横いっぱいの帯で出すか（まとめクイズの結果画面）。false ならチップ。
  /// 中身の出し分けは同じで、器だけが違う。例文画面には出さない（テーマは
  /// 例文カードのタグに出ている）。
  final bool banner;

  const NextSentenceTopicLabel({
    super.key,
    this.paywallSource = 'next_topic',
    this.banner = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canSelect = ref.watch(effectivePremiumProvider);
    final currentTopic = ref.watch(generationParamsProvider)['topic'];
    final l10n = L10n.of(context);
    final label = canSelect
        ? topicShortLabel(l10n, currentTopic)
        : l10n.settingsTopicRandom;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    final onTap = canSelect
        ? () => showTopicPicker(context, ref)
        : () => PaywallScreen.show(context, source: paywallSource);

    if (banner) {
      return _buildBanner(context, l10n, label, canSelect, onTap);
    }

    return Align(
      alignment: Alignment.centerLeft,
      child: ActionChip(
        onPressed: onTap,
        avatar: Icon(
          canSelect ? Icons.palette_outlined : Icons.lock,
          size: 18,
          color: cs.primary,
        ),
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${l10n.nextTopicPrefix}: ',
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: cs.onSurfaceVariant),
            ),
            Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: cs.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (canSelect) ...[
              const SizedBox(width: 4),
              Icon(Icons.edit_outlined, size: 14, color: cs.onSurfaceVariant),
            ],
          ],
        ),
        shape: StadiumBorder(side: BorderSide(color: cs.outlineVariant)),
        backgroundColor: Colors.transparent,
      ),
    );
  }

  Widget _buildBanner(
    BuildContext context,
    L10n l10n,
    String label,
    bool canSelect,
    VoidCallback onTap,
  ) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    // 「次のセットへ」の手前で選べることに気づけるよう、白い面に金の枠と
    // 「選ぶ」を置く。進むボタン（紺の塗り）よりは控えめにする。
    return Material(
      color: cs.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConfig.cardBorderRadius),
        side: const BorderSide(color: AppColors.gold, width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              // 英語や大きい文字では1行に入りきらないので、まとめて省略する。
              Expanded(
                child: Text.rich(
                  TextSpan(children: [
                    TextSpan(
                      text: l10n.nextTopicPrefix,
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(color: cs.onSurfaceVariant),
                    ),
                    const WidgetSpan(child: SizedBox(width: 10)),
                    TextSpan(
                      text: label,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: cs.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ]),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              // 鍵は「押せばペイウォール」の合図。
              if (!canSelect) ...[
                const Icon(Icons.lock, size: 15, color: AppColors.goldInk),
                const SizedBox(width: 5),
              ],
              Text(
                l10n.nextTopicChoose,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: AppColors.goldInk,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// テーマ選択のシートを表示し、選択結果を設定に保存する。
/// Premium / トライアル中のユーザー向け。
Future<void> showTopicPicker(BuildContext context, WidgetRef ref) async {
  final currentTopic = ref.read(generationParamsProvider)['topic'];

  final selected = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: .9,
      maxChildSize: 1,
      builder: (_, controller) => _TopicGrid(
        current: currentTopic,
        controller: controller,
      ),
    ),
  );

  if (selected != null) {
    await ref.read(settingsControllerProvider.notifier).setGenerationParam(
          'topic',
          selected.isEmpty ? null : selected,
        );
  }
}

/// 例文の背景と同じ色のタイルでテーマを並べる。押すとテーマ（おまかせは空文字）を返す。
class _TopicGrid extends StatelessWidget {
  const _TopicGrid({required this.current, required this.controller});

  final String? current;
  final ScrollController controller;

  /// おまかせ。どのテーマも出るので、テーマの色を横に並べる。
  static final _randomGradient = LinearGradient(
    colors: [
      for (final topic in const [0, 4, 13, 6, 5, 16])
        topicStyle(GenerationConstants.topics[topic]).colors.first,
    ],
  );

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final topics = GenerationConstants.pickerTopicsFor(
        Localizations.localeOf(context).languageCode);
    final textScaler = MediaQuery.textScalerOf(context);
    return CustomScrollView(
      controller: controller,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
          sliver: SliverToBoxAdapter(
            child: Text(
              l10n.topicPickerTitle,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          sliver: SliverToBoxAdapter(
            child: _TopicTile(
              gradient: _randomGradient,
              icon: Icons.shuffle_rounded,
              name: l10n.settingsTopicRandom,
              selected: current == null,
              onTap: () => Navigator.pop(context, ''),
            ),
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(
              16, 0, 16, 24 + MediaQuery.paddingOf(context).bottom),
          sliver: SliverGrid.builder(
            gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 240,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              // アイコン・名前2行・説明2行が収まる高さ。文字の拡大に合わせて伸ばす。
              mainAxisExtent: 62 + textScaler.scale(82),
            ),
            itemCount: topics.length,
            itemBuilder: (context, i) {
              final topic = topics[i];
              final label = topicLabel(l10n, topic);
              return _TopicTile(
                gradient: topicDecoration(topic).gradient!,
                icon: topicStyle(topic).icon,
                name: label.name,
                sub: label.sub,
                selected: topic == current,
                onTap: () => Navigator.pop(context, topic),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _TopicTile extends StatelessWidget {
  const _TopicTile({
    required this.gradient,
    required this.icon,
    required this.name,
    required this.selected,
    required this.onTap,
    this.sub = '',
  });

  final Gradient gradient;
  final IconData icon;
  final String name;
  final String sub;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.all(Radius.circular(16));
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: BoxDecoration(gradient: gradient, borderRadius: radius),
          child: InkWell(
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.all(14),
              // 枠は中身の上に描き、選んでも大きさを変えない。
              foregroundDecoration: selected
                  ? BoxDecoration(
                      borderRadius: radius,
                      border: Border.all(color: AppColors.goldBright, width: 3),
                    )
                  : null,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Icon(icon, size: 24, color: Colors.white),
                      const Spacer(),
                      if (selected)
                        const Icon(Icons.check_circle_rounded,
                            size: 24, color: AppColors.goldBright),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 17,
                      height: 1.25,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  if (sub.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Flexible(
                      child: Text(
                        sub,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          height: 1.35,
                          color: Colors.white70,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
