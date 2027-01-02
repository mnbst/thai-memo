import 'package:cloud_firestore/cloud_firestore.dart';

enum NoticeKind { update, info }

/// 手動で配信するお知らせ1件。全員宛ては Firestore の notices/{id}、1人宛ては
/// users/{uid}/notices/{id}。
///
/// 送信は scripts/notice.py。文面は日・英・韓をまとめて持つ。
class Notice {
  const Notice({
    required this.id,
    required this.kind,
    required this.publishedAt,
    required this.title,
    this.body = const {},
    this.version,
    this.platforms = const ['ios', 'android'],
  });

  /// 送信時刻や見出しが無い doc は null（画面に出しようがない）。
  static Notice? fromMap(String id, Map<String, dynamic> data) {
    final publishedAt = data['published_at'];
    final title = _texts(data['title']);
    if (publishedAt is! Timestamp || title.isEmpty) return null;
    final version = data['version'];
    final platforms = data['platforms'];
    return Notice(
      id: id,
      kind: NoticeKind.values.asNameMap()[data['kind']] ?? NoticeKind.info,
      publishedAt: publishedAt.toDate(),
      title: title,
      body: _texts(data['body']),
      version: version is String ? version : null,
      platforms: platforms is List
          ? platforms.whereType<String>().toList()
          : const ['ios', 'android'],
    );
  }

  static Map<String, String> _texts(Object? value) => value is Map
      ? {
          for (final e in value.entries)
            if (e.key is String && e.value is String)
              e.key as String: e.value as String,
        }
      : const {};

  final String id;
  final NoticeKind kind;
  final DateTime publishedAt;

  /// 言語コード → 文面。
  final Map<String, String> title;
  final Map<String, String> body;

  /// アップデートのお知らせなら、その版。
  final String? version;

  /// 出す相手（StorePlatform.id）。
  final List<String> platforms;

  String titleFor(String lang) => _pick(title, lang);
  String bodyFor(String lang) => _pick(body, lang);

  static String _pick(Map<String, String> texts, String lang) =>
      texts[lang] ?? texts['en'] ?? texts['ja'] ?? '';

  /// [appVersion] のアプリに、更新のボタンを出すか。
  bool needsUpdate(String? appVersion) =>
      kind == NoticeKind.update &&
      version != null &&
      appVersion != null &&
      isOlderVersion(appVersion, version!);

  /// 未読に数える（赤い点を付ける）相手か。更新を促すお知らせは、もう更新した
  /// 人には用がない。
  bool concerns(String? appVersion) =>
      kind != NoticeKind.update || needsUpdate(appVersion);
}

/// 「1.4.9」と「1.4.52」のような版を、数字として比べる。
bool isOlderVersion(String a, String b) {
  List<int> parse(String v) =>
      [for (final part in v.split('.')) int.tryParse(part) ?? 0];
  final left = parse(a);
  final right = parse(b);
  for (var i = 0; i < left.length || i < right.length; i++) {
    final l = i < left.length ? left[i] : 0;
    final r = i < right.length ? right[i] : 0;
    if (l != r) return l < r;
  }
  return false;
}
