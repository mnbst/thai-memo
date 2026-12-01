import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thai_memo/services/remote_copy.dart';

void main() {
  final copy = RemoteCopy.fromMap({
    'version': 'v1',
    'texts': {
      'ja': {
        'paywallTitle': '全体の見出し',
        'paywallTrialCta': '{days}日タダで試す',
        'quotaUpsellBody': '{price}で続ける',
        'empty': '  ',
      },
    },
    'sources': {
      'onboarding': {
        'ja': {'paywallTitle': '初回の見出し', 'paywallLead': 'ようこそ'},
      },
    },
  });

  group('RemoteCopy.text', () {
    test('サーバーに無いキー・言語は ARB の文言', () {
      expect(copy.text('paywallPurchaseCta', 'ARB', lang: 'ja'), 'ARB');
      expect(copy.text('paywallTitle', 'ARB', lang: 'en'), 'ARB');
      expect(copy.text('empty', 'ARB', lang: 'ja'), 'ARB');
    });

    test('入口ごとの上書きが全体より優先する', () {
      expect(copy.text('paywallTitle', 'ARB', lang: 'ja'), '全体の見出し');
      expect(
        copy.text('paywallTitle', 'ARB', lang: 'ja', source: 'onboarding'),
        '初回の見出し',
      );
      expect(
        copy.text('paywallTitle', 'ARB', lang: 'ja', source: 'settings_plan'),
        '全体の見出し',
      );
    });

    test('差し込みを埋める。埋まらなければ ARB の文言', () {
      expect(
        copy.text('paywallTrialCta', 'ARB', lang: 'ja', args: {'days': 7}),
        '7日タダで試す',
      );
      expect(copy.text('paywallTrialCta', 'ARB', lang: 'ja'), 'ARB');
      expect(copy.text('quotaUpsellBody', 'ARB', lang: 'ja'), 'ARB');
    });

    test('サーバー専用の文言は無ければ null', () {
      expect(
        copy.optional('paywallLead', lang: 'ja', source: 'onboarding'),
        'ようこそ',
      );
      expect(copy.optional('paywallLead', lang: 'ja'), isNull);
    });

    test('\\n を改行にする', () {
      expect(RemoteCopy.fill(r'1行目\n2行目', const {}), '1行目\n2行目');
    });
  });

  group('RemoteCopyController', () {
    test('控えが1日以内ならサーバーを読まずに控えを出す', () async {
      final now = DateTime(2026, 12, 1, 12);
      SharedPreferences.setMockInitialValues({
        'remote_copy_paywall': jsonEncode(copy.toMap()),
        'remote_copy_paywall_fetched_at': now
            .subtract(const Duration(hours: 23))
            .millisecondsSinceEpoch,
      });
      // 読みに行かなかったことは、fetched_at が書き換わらないことで確かめる。
      final controller = RemoteCopyController(
        now: () => now,
        autoLoad: false,
      );
      await controller.load();
      expect(controller.state.version, 'v1');
      final prefs = await SharedPreferences.getInstance();
      expect(
        prefs.getInt('remote_copy_paywall_fetched_at'),
        now.subtract(const Duration(hours: 23)).millisecondsSinceEpoch,
      );
    });
  });
}
