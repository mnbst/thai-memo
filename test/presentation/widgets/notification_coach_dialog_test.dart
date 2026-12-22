import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thai_memo/l10n/app_localizations.dart';
import 'package:thai_memo/presentation/widgets/notification_coach_dialog.dart';

/// ダイアログを開くだけの土台。戻り値を検証するため結果を保持する。
Widget _host({required void Function(int?) onResult}) {
  return MaterialApp(
    // テストは日本語の文言を検証する。実行環境のロケール（en）に
    // 引きずられないよう明示的に ja で描画する。
    locale: const Locale('ja'),
    localizationsDelegates: L10n.localizationsDelegates,
    supportedLocales: L10n.supportedLocales,
    home: Scaffold(
      body: Builder(
        builder: (context) => TextButton(
          onPressed: () async => onResult(
              await showNotificationCoachDialog(context, initialHour: 14)),
          child: const Text('open'),
        ),
      ),
    ),
  );
}

void main() {
  group('shouldShowNotificationCoach', () {
    test('表示済みなら出さない', () {
      expect(
        shouldShowNotificationCoach(coachShown: true, permissionGranted: false),
        isFalse,
      );
      expect(
        shouldShowNotificationCoach(coachShown: true, permissionGranted: true),
        isFalse,
      );
    });

    test('既にOS許可済みなら出さない', () {
      expect(
        shouldShowNotificationCoach(coachShown: false, permissionGranted: true),
        isFalse,
      );
    });

    test('許可状態が判定不能なら出さない（既読にもしないので次の機会に回る）', () {
      expect(
        shouldShowNotificationCoach(coachShown: false, permissionGranted: null),
        isFalse,
      );
    });

    test('未表示かつ未許可のときだけ出す', () {
      expect(
        shouldShowNotificationCoach(
            coachShown: false, permissionGranted: false),
        isTrue,
      );
    });

    group('断った人への再案内', () {
      bool reprompt({
        bool? canRequest = true,
        String? version = '1.4.17',
        String? reprompted,
        bool? permissionGranted = false,
      }) =>
          shouldShowNotificationCoach(
            coachShown: true,
            permissionGranted: permissionGranted,
            canRequestPermission: canRequest,
            repromptVersion: version,
            repromptedVersion: reprompted,
          );

      test('このリリースでまだ再案内していなければ出す', () {
        expect(reprompt(), isTrue);
        expect(reprompt(reprompted: '1.4.16'), isTrue);
      });

      test('同じリリースでは二度出さない', () {
        expect(reprompt(reprompted: '1.4.17'), isFalse);
      });

      test('再案内の印が無いリリースでは出さない', () {
        expect(reprompt(version: null), isFalse);
      });

      test('OSで拒否済み・判定不能なら出さない（iOSは再要求できない）', () {
        expect(reprompt(canRequest: false), isFalse);
        expect(reprompt(canRequest: null), isFalse);
      });

      test('OS許可済みなら出さない', () {
        expect(reprompt(permissionGranted: true), isFalse);
      });
    });
  });

  group('assignNotificationRepromptArm', () {
    const exp = 'notif_reprompt_1.4.17';

    test('分析スクリプト（Python）と同じ群になる', () {
      // scripts/notif_reprompt_experiment.py の arm() で計算した値。
      expect(assignNotificationRepromptArm('uid-a', exp),
          NotificationRepromptArm.holdout);
      expect(assignNotificationRepromptArm('uid-b', exp),
          NotificationRepromptArm.show);
      expect(assignNotificationRepromptArm('uid-c', exp),
          NotificationRepromptArm.holdout);
      expect(assignNotificationRepromptArm('uid-d', exp),
          NotificationRepromptArm.show);
    });

    test('おおむね半々に分かれる', () {
      final shown = List.generate(1000, (i) => 'user-$i')
          .where((uid) =>
              assignNotificationRepromptArm(uid, exp) ==
              NotificationRepromptArm.show)
          .length;
      expect(shown, inInclusiveRange(450, 550));
    });
  });

  group('NotificationCoachDialog', () {
    testWidgets('スースーの案内・時刻・見本・操作を出す', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('ja'),
          localizationsDelegates: L10n.localizationsDelegates,
          supportedLocales: L10n.supportedLocales,
          home: const Scaffold(body: NotificationCoachDialog(initialHour: 7)),
        ),
      );
      await tester.pump(const Duration(seconds: 2));

      expect(find.text('通知設定してみない？\n自動で1セット届くよ'), findsOneWidget);
      expect(find.text('07:00'), findsOneWidget);
      expect(find.text('ขอบคุณสำหรับกาแฟนะครับ'), findsOneWidget);
      // 朝の時刻なので、見本のタイトルは朝のひとこと。
      expect(find.text('サワッディー！'), findsOneWidget);
      expect(find.text('時間はあとから設定で変えられます。'), findsOneWidget);

      // 主導線でその場でOS許可要求まで進む。設定画面へ辿らせる導線は持たない。
      expect(
          find.widgetWithText(FilledButton, '毎日 07:00 に届けて'), findsOneWidget);
      expect(find.widgetWithText(TextButton, '今はしない'), findsOneWidget);
    });
  });

  group('showNotificationCoachDialog', () {
    testWidgets('主ボタンで選んだ時刻を返す', (tester) async {
      int? result;
      await tester.pumpWidget(_host(onResult: (r) => result = r));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('毎日 14:00 に届けて'));
      await tester.pumpAndSettle();

      expect(result, 14);
      expect(find.byType(NotificationCoachDialog), findsNothing);
    });

    testWidgets('時刻を変えるとボタンと戻り値が変わる', (tester) async {
      int? result;
      await tester.pumpWidget(_host(onResult: (r) => result = r));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('14:00'));
      await tester.pumpAndSettle();
      // ピッカーを1段（1時間）進めて保存する。
      await tester.drag(find.text('14:00').last, const Offset(0, -40));
      await tester.pumpAndSettle();
      await tester.tap(find.text('保存'));
      await tester.pumpAndSettle();

      expect(find.text('毎日 15:00 に届けて'), findsOneWidget);
      // 昼の時間帯なので、見本のタイトルも昼のひとことになる。
      expect(find.text('休憩ついでにタイ語をどうぞ！'), findsOneWidget);
      await tester.tap(find.text('毎日 15:00 に届けて'));
      await tester.pumpAndSettle();
      expect(result, 15);
    });

    testWidgets('「今はしない」で null（許可要求を出さない）', (tester) async {
      int? result = -1;
      await tester.pumpWidget(_host(onResult: (r) => result = r));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('今はしない'));
      await tester.pumpAndSettle();

      expect(result, isNull);
      expect(find.byType(NotificationCoachDialog), findsNothing);
    });

    testWidgets('バリアタップで閉じた場合も null（許可要求を出さない）', (tester) async {
      int? result = -1;
      await tester.pumpWidget(_host(onResult: (r) => result = r));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      // ダイアログ外（バリア）をタップ
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      expect(result, isNull);
      expect(find.byType(NotificationCoachDialog), findsNothing);
    });
  });
}
