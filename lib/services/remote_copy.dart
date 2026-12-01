// =============================================================================
// remote_copy.dart
// 課金導線の文言をサーバー（Firestore の app_copy/paywall）から差し替える。
//
// アプリを出し直さずに文言を試すためのもの。サーバーに無い文言・読めないとき・
// 差し込み（{days} など）が合わないときは、ARB の文言をそのまま使う。
// 値段とトライアル日数はストアから取った値をアプリが差し込む。規約・自動更新・
// 解約の説明はストア審査の都合で ARB に固定し、ここでは差し替えない。
//
// doc の形:
//   version: "2026-12-01a"                 // paywall_view の copy_version に載る
//   texts:   { ja: { <ARBキー>: "文言" }, en: {...}, ko: {...} }
//   sources: { <source>: { ja: { <ARBキー>: "文言" } } }   // 入口ごとの上書き
// 入口ごとの上書きが全体より優先する。ペイウォール見出しの上に出す一言は
// キー paywallLead（ARB に無い、サーバー専用の文言）。
// =============================================================================

import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/app_localizations.dart';

/// サーバーから届いた課金導線の文言。
@immutable
class RemoteCopy {
  const RemoteCopy({
    this.version,
    this.texts = const {},
    this.sources = const {},
  });

  static const empty = RemoteCopy();

  /// 文言の版。計測で文言ごとの購入率を比べるのに使う。
  final String? version;

  /// 言語 → キー → 文言。
  final Map<String, Map<String, String>> texts;

  /// 入口（source）→ 言語 → キー → 文言。
  final Map<String, Map<String, Map<String, String>>> sources;

  factory RemoteCopy.fromMap(Map<String, dynamic> data) {
    Map<String, Map<String, String>> byLang(Object? raw) {
      if (raw is! Map) return const {};
      final out = <String, Map<String, String>>{};
      raw.forEach((lang, keys) {
        if (lang is! String || keys is! Map) return;
        final m = <String, String>{};
        keys.forEach((k, v) {
          if (k is String && v is String && v.trim().isNotEmpty) m[k] = v;
        });
        if (m.isNotEmpty) out[lang] = m;
      });
      return out;
    }

    final sources = <String, Map<String, Map<String, String>>>{};
    final rawSources = data['sources'];
    if (rawSources is Map) {
      rawSources.forEach((source, langs) {
        if (source is! String) return;
        final m = byLang(langs);
        if (m.isNotEmpty) sources[source] = m;
      });
    }
    final version = data['version'];
    return RemoteCopy(
      version: version is String && version.isNotEmpty ? version : null,
      texts: byLang(data['texts']),
      sources: sources,
    );
  }

  Map<String, dynamic> toMap() => {
    'version': version,
    'texts': texts,
    'sources': sources,
  };

  /// [key] の文言。サーバーに無ければ [fallback]（ARB で組み立て済みの文言）。
  ///
  /// [args] は文言中の `{name}` に差し込む値。サーバーの文言に [args] に無い
  /// 差し込みが残ったら、壊れた文を出さないよう [fallback] を使う。
  String text(
    String key,
    String fallback, {
    required String lang,
    String? source,
    Map<String, Object> args = const {},
  }) {
    final raw = _lookup(key, lang: lang, source: source);
    if (raw == null) return fallback;
    return fill(raw, args) ?? fallback;
  }

  /// サーバーにしかない文言（ARB に対応が無いもの）。無ければ null。
  String? optional(
    String key, {
    required String lang,
    String? source,
    Map<String, Object> args = const {},
  }) {
    final raw = _lookup(key, lang: lang, source: source);
    return raw == null ? null : fill(raw, args);
  }

  String? _lookup(String key, {required String lang, String? source}) {
    if (source != null) {
      final bySource = sources[source]?[lang]?[key];
      if (bySource != null) return bySource;
    }
    return texts[lang]?[key];
  }

  static final _placeholder = RegExp(r'\{(\w+)\}');

  /// `{name}` を [args] で埋める。埋まらないものが残れば null。
  @visibleForTesting
  static String? fill(String raw, Map<String, Object> args) {
    var missing = false;
    final out = raw.replaceAllMapped(_placeholder, (m) {
      final v = args[m.group(1)];
      if (v == null) {
        missing = true;
        return m.group(0)!;
      }
      return '$v';
    });
    return missing ? null : out.replaceAll(r'\n', '\n');
  }
}

/// app_copy/paywall を読み、端末にも残す。控えが1日以内なら読みに行かない。
///
/// 端末の控えを先に出すので、オフラインや読み込み前でも前回の文言が出る。
class RemoteCopyController extends StateNotifier<RemoteCopy> {
  RemoteCopyController({
    FirebaseFirestore? firestore,
    DateTime Function()? now,
    bool autoLoad = true,
  }) : _firestore = firestore,
       _now = now ?? DateTime.now,
       super(RemoteCopy.empty) {
    if (autoLoad) _load();
  }

  static const _prefsKey = 'remote_copy_paywall';
  static const collection = 'app_copy';
  static const docId = 'paywall';

  static const _fetchedAtKey = 'remote_copy_paywall_fetched_at';

  /// 端末の控えを使い続ける長さ。
  static const cacheTtl = Duration(days: 1);

  final FirebaseFirestore? _firestore;
  final DateTime Function() _now;

  /// テストで呼ぶ。読み込みが終わるまで待てる。
  @visibleForTesting
  Future<void> load() => _load();

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cached = prefs.getString(_prefsKey);
      if (cached != null && mounted) {
        state = RemoteCopy.fromMap(
          (jsonDecode(cached) as Map).cast<String, dynamic>(),
        );
      }
      // 控えが1日以内なら読みに行かない。文言の差し替えは翌日までに届けば足りる。
      final fetchedAt = prefs.getInt(_fetchedAtKey);
      final now = _now().millisecondsSinceEpoch;
      if (cached != null &&
          fetchedAt != null &&
          now - fetchedAt >= 0 &&
          now - fetchedAt < cacheTtl.inMilliseconds) {
        return;
      }
      final snap = await (_firestore ?? FirebaseFirestore.instance)
          .collection(collection)
          .doc(docId)
          .get();
      final next = snap.exists
          ? RemoteCopy.fromMap(snap.data() ?? const {})
          : RemoteCopy.empty;
      if (!mounted) return;
      state = next;
      await prefs.setString(_prefsKey, jsonEncode(next.toMap()));
      await prefs.setInt(_fetchedAtKey, now);
    } catch (e) {
      // 読めなければ ARB の文言で出す。学習も課金も止めない。
      debugPrint('RemoteCopy load failed: $e');
    }
  }
}

final remoteCopyProvider =
    StateNotifierProvider<RemoteCopyController, RemoteCopy>(
      (ref) => RemoteCopyController(),
    );

/// 画面から文言を引く近道。言語はアプリの表示言語に合わせる。
///
/// build の中では watch して、文言が届いたら描き直す。ボタンの処理など
/// build の外では [listen] を false にする（read で引く）。
extension RemoteCopyRef on WidgetRef {
  RemoteCopy _remote(bool listen) =>
      listen ? watch(remoteCopyProvider) : read(remoteCopyProvider);

  String copy(
    BuildContext context,
    String key,
    String fallback, {
    String? source,
    Map<String, Object> args = const {},
    bool listen = true,
  }) => _remote(listen).text(
    key,
    fallback,
    lang: _lang(context),
    source: source,
    args: args,
  );

  /// サーバーにしかない文言。無ければ null。
  String? copyOptional(
    BuildContext context,
    String key, {
    String? source,
    Map<String, Object> args = const {},
    bool listen = true,
  }) => _remote(
    listen,
  ).optional(key, lang: _lang(context), source: source, args: args);
}

String _lang(BuildContext context) =>
    L10n.of(context).localeName.split(RegExp('[_-]')).first;
