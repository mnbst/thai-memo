import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'constants/loading_tips.dart';

/// 次に出す Tips を選ぶ。
///
/// 語彙スコアに合う段階までの中から、まだ見ていないものを出す。段階が
/// 上がった直後に新しい分が目に入るよう、いちばん上の段階を多めに出す。
/// 見た Tips は端末に残し、一巡したら最初から。
class LoadingTipDeck {
  LoadingTipDeck();

  static final instance = LoadingTipDeck();

  static const _seenKey = 'loading_tips_seen';

  /// まだ見ていない Tips のうち、いちばん上の段階から選ぶ割合。
  static const _topLevelRate = 0.7;

  final _random = Random();
  final _seen = <String>{};
  SharedPreferences? _prefs;
  String? _last;

  /// 見た Tips を端末から読む。読めなくても Tips は出せるので失敗は無視する。
  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _seen.addAll(prefs.getStringList(_seenKey) ?? const []);
      _prefs = prefs;
    } catch (e) {
      debugPrint('見た Tips の読み込みに失敗: $e');
    }
  }

  /// 次に出す Tips の id。選んだものは見たことにする。
  String pick(List<LoadingTip> tips, int vocabScore) {
    final level = LoadingTips.levelFor(vocabScore);
    final open = tips.where((t) => t.level <= level).toList();
    var unseen = open.where((t) => !_seen.contains(t.id)).toList();
    if (unseen.isEmpty) {
      _seen.removeAll(open.map((t) => t.id));
      unseen = open.where((t) => t.id != _last).toList();
    }
    final top = unseen.where((t) => t.level == level).toList();
    final from =
        top.isNotEmpty && _random.nextDouble() < _topLevelRate ? top : unseen;
    final id = from[_random.nextInt(from.length)].id;
    _last = id;
    _seen.add(id);
    unawaited(_save());
    return id;
  }

  /// 保存できなくても次の起動で同じ Tips が出るだけなので、失敗は無視する。
  Future<void> _save() async {
    try {
      await _prefs?.setStringList(_seenKey, _seen.toList());
    } catch (e) {
      debugPrint('見た Tips の保存に失敗: $e');
    }
  }
}
