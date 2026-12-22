// =============================================================================
// notify_hour_sheet.dart
// 毎日例文の通知時刻を1時間単位で選ぶシート。設定の通知時刻一覧と、
// 通知をオンにする案内ダイアログ（NotificationCoachDialog）で使う。
// =============================================================================

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

/// 通知時刻の表示（07:00）。
String formatNotifyHour(int hour) => '${hour.toString().padLeft(2, '0')}:00';

/// 時刻を選ぶシートを出し、保存された時刻を返す。キャンセルは null。
/// [taken] は他の枠が使っている時刻で、選ぶと保存できない。
Future<int?> showNotifyHourSheet(
  BuildContext context, {
  required int initial,
  Set<int> taken = const {},
}) {
  return showModalBottomSheet<int>(
    context: context,
    builder: (_) => _HourSheet(initial: initial, taken: taken),
  );
}

class _HourSheet extends StatefulWidget {
  const _HourSheet({required this.initial, required this.taken});

  final int initial;
  final Set<int> taken;

  @override
  State<_HourSheet> createState() => _HourSheetState();
}

class _HourSheetState extends State<_HourSheet> {
  late int _hour = widget.initial;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final theme = Theme.of(context);
    final taken = widget.taken.contains(_hour);
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(l10n.commonCancel),
              ),
              Expanded(
                child: Text(
                  l10n.notifyScheduleChangeTime,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium,
                ),
              ),
              TextButton(
                onPressed: taken ? null : () => Navigator.pop(context, _hour),
                child: Text(l10n.notifyScheduleSave),
              ),
            ],
          ),
          SizedBox(
            height: 216,
            child: CupertinoPicker(
              itemExtent: 40,
              scrollController:
                  FixedExtentScrollController(initialItem: widget.initial),
              onSelectedItemChanged: (h) => setState(() => _hour = h),
              children: [
                for (var h = 0; h < 24; h++)
                  Center(
                    child: Text(
                      formatNotifyHour(h),
                      style: TextStyle(
                        fontSize: 22,
                        color: widget.taken.contains(h)
                            ? theme.colorScheme.outline
                            : null,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(
            height: 28,
            child: taken
                ? Text(
                    l10n.notifyScheduleTimeTaken,
                    style: TextStyle(color: theme.colorScheme.error),
                  )
                : null,
          ),
        ],
      ),
    );
  }
}
