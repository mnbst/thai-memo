import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../presentation/widgets/whats_new_dialog.dart';

/// 起動時に一度だけ出すアップデート内容。
///
/// アプリのバージョンが [version] と一致する起動でだけ出す。次のリリースで
/// 中身を差し替えないまま出すと古いお知らせを見せてしまうので、出したい
/// リリースごとに version と items を書き換える。出さないリリースは
/// version を古いままにしておけばよい。
WhatsNew currentWhatsNew(L10n l10n) => WhatsNew(
      version: '1.4.50',
      items: [
        WhatsNewItem(
          kind: WhatsNewKind.improvement,
          icon: Icons.local_fire_department_outlined,
          title: l10n.whatsNew1450StreakTitle,
          body: l10n.whatsNew1450StreakBody,
        ),
      ],
    );
