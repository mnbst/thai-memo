import '../../l10n/app_localizations.dart';

// 読み込み中に出す Tips。X に投稿している Tips（tools/x_post/study_posts.json
// の kind=tip）と同じ文言で、段落を 見出し（末尾の絵文字は emoji へ）・タイ語・要点
// に分けたもの。読み込み後は右矢印を押すまで残るので、縮めずに全文を出す。
// 文言は lib/l10n/app_*.arb の loadTip_*（ja・en は X の text・text_en と同じ。
// ko は X に無いので別）。X 側を直したら揃える。

/// 1件分の Tips。
class LoadingTip {
  const LoadingTip({
    required this.emoji,
    required this.head,
    required this.thai,
    required this.point,
  });

  /// 見出しの前に出す絵文字。見出しの途中に絵文字がある Tips は空。
  final String emoji;

  /// 何の話か（1行）。
  final String head;

  /// タイ語と読み（と訳）。改行で行を分けることがある。
  final String thai;

  /// 要点（1行）。
  final String point;
}

class LoadingTips {
  LoadingTips._();

  /// 件数。表示順を決めるだけなら文言を解決する必要はない。
  static const int count = 126;

  /// 添字で1件だけ解決する。
  static LoadingTip at(L10n l10n, int index) => all(l10n)[index];

  /// 全件。文言は言語設定に追従するため、定数ではなく都度組み立てる。
  static List<LoadingTip> all(L10n l10n) => [
        LoadingTip(
          emoji: '😇',
          head: l10n.loadTip_toneSuay_head,
          thai: l10n.loadTip_toneSuay_thai,
          point: l10n.loadTip_toneSuay_point,
        ),
        LoadingTip(
          emoji: '🙏',
          head: l10n.loadTip_maiPenRai_head,
          thai: l10n.loadTip_maiPenRai_thai,
          point: l10n.loadTip_maiPenRai_point,
        ),
        LoadingTip(
          emoji: '🤫',
          head: l10n.loadTip_silentMark_head,
          thai: l10n.loadTip_silentMark_thai,
          point: l10n.loadTip_silentMark_point,
        ),
        LoadingTip(
          emoji: '🔢',
          head: l10n.loadTip_number11_head,
          thai: l10n.loadTip_number11_thai,
          point: l10n.loadTip_number11_point,
        ),
        LoadingTip(
          emoji: '📏',
          head: l10n.loadTip_classifier_head,
          thai: l10n.loadTip_classifier_thai,
          point: l10n.loadTip_classifier_point,
        ),
        LoadingTip(
          emoji: '🛍',
          head: l10n.loadTip_price_head,
          thai: l10n.loadTip_price_thai,
          point: l10n.loadTip_price_point,
        ),
        LoadingTip(
          // 絵文字が見出しの途中にあるので、見出しのまま出す。
          emoji: '',
          head: l10n.loadTip_wai_head,
          thai: l10n.loadTip_wai_thai,
          point: l10n.loadTip_wai_point,
        ),
        LoadingTip(
          emoji: '🤔',
          head: l10n.loadTip_finalEight_head,
          thai: l10n.loadTip_finalEight_thai,
          point: l10n.loadTip_finalEight_point,
        ),
        LoadingTip(
          emoji: '👫',
          head: l10n.loadTip_pronoun_head,
          thai: l10n.loadTip_pronoun_thai,
          point: l10n.loadTip_pronoun_point,
        ),
        LoadingTip(
          emoji: '⚠️',
          head: l10n.loadTip_politeEnding_head,
          thai: l10n.loadTip_politeEnding_thai,
          point: l10n.loadTip_politeEnding_point,
        ),
        LoadingTip(
          emoji: '✍️',
          head: l10n.loadTip_aiTwoLetters_head,
          thai: l10n.loadTip_aiTwoLetters_thai,
          point: l10n.loadTip_aiTwoLetters_point,
        ),
        LoadingTip(
          emoji: '🔢',
          head: l10n.loadTip_thaiDigits_head,
          thai: l10n.loadTip_thaiDigits_thai,
          point: l10n.loadTip_thaiDigits_point,
        ),
        LoadingTip(
          emoji: '🍚',
          head: l10n.loadTip_kinKhaaw_head,
          thai: l10n.loadTip_kinKhaaw_thai,
          point: l10n.loadTip_kinKhaaw_point,
        ),
        LoadingTip(
          emoji: '😋',
          head: l10n.loadTip_aroi_head,
          thai: l10n.loadTip_aroi_thai,
          point: l10n.loadTip_aroi_point,
        ),
        LoadingTip(
          emoji: '🙇',
          head: l10n.loadTip_khothot_head,
          thai: l10n.loadTip_khothot_thai,
          point: l10n.loadTip_khothot_point,
        ),
        LoadingTip(
          emoji: '🙆',
          head: l10n.loadTip_chaiMai_head,
          thai: l10n.loadTip_chaiMai_thai,
          point: l10n.loadTip_chaiMai_point,
        ),
        LoadingTip(
          emoji: '🎵',
          head: l10n.loadTip_maiEkTho_head,
          thai: l10n.loadTip_maiEkTho_thai,
          point: l10n.loadTip_maiEkTho_point,
        ),
        LoadingTip(
          emoji: '🍛',
          head: l10n.loadTip_eating_head,
          thai: l10n.loadTip_eating_thai,
          point: l10n.loadTip_eating_point,
        ),
        LoadingTip(
          emoji: '🛕',
          head: l10n.loadTip_temple_head,
          thai: l10n.loadTip_temple_thai,
          point: l10n.loadTip_temple_point,
        ),
        LoadingTip(
          emoji: '🎉',
          head: l10n.loadTip_songkran_head,
          thai: l10n.loadTip_songkran_thai,
          point: l10n.loadTip_songkran_point,
        ),
        LoadingTip(
          emoji: '🏮',
          head: l10n.loadTip_loyKrathong_head,
          thai: l10n.loadTip_loyKrathong_thai,
          point: l10n.loadTip_loyKrathong_point,
        ),
        LoadingTip(
          emoji: '🐟',
          head: l10n.loadTip_cluster_head,
          thai: l10n.loadTip_cluster_thai,
          point: l10n.loadTip_cluster_point,
        ),
        LoadingTip(
          emoji: '🌀',
          head: l10n.loadTip_ueaVowel_head,
          thai: l10n.loadTip_ueaVowel_thai,
          point: l10n.loadTip_ueaVowel_point,
        ),
        LoadingTip(
          emoji: '💬',
          head: l10n.loadTip_tha_head,
          thai: l10n.loadTip_tha_thai,
          point: l10n.loadTip_tha_point,
        ),
        LoadingTip(
          emoji: '😂',
          head: l10n.loadTip_555_head,
          thai: l10n.loadTip_555_thai,
          point: l10n.loadTip_555_point,
        ),
        LoadingTip(
          emoji: '🔁',
          head: l10n.loadTip_maiYamok_head,
          thai: l10n.loadTip_maiYamok_thai,
          point: l10n.loadTip_maiYamok_point,
        ),
        LoadingTip(
          emoji: '📝',
          head: l10n.loadTip_noSpaces_head,
          thai: l10n.loadTip_noSpaces_thai,
          point: l10n.loadTip_noSpaces_point,
        ),
        LoadingTip(
          emoji: '🔤',
          head: l10n.loadTip_finalR_head,
          thai: l10n.loadTip_finalR_thai,
          point: l10n.loadTip_finalR_point,
        ),
        LoadingTip(
          emoji: '🐍',
          head: l10n.loadTip_fourS_head,
          thai: l10n.loadTip_fourS_thai,
          point: l10n.loadTip_fourS_point,
        ),
        LoadingTip(
          emoji: '🙏',
          head: l10n.loadTip_krengJai_head,
          thai: l10n.loadTip_krengJai_thai,
          point: l10n.loadTip_krengJai_point,
        ),
        LoadingTip(
          emoji: '👋',
          head: l10n.loadTip_paiNaiMaa_head,
          thai: l10n.loadTip_paiNaiMaa_thai,
          point: l10n.loadTip_paiNaiMaa_point,
        ),
        LoadingTip(
          emoji: '⏳',
          head: l10n.loadTip_diao_head,
          thai: l10n.loadTip_diao_thai,
          point: l10n.loadTip_diao_point,
        ),
        LoadingTip(
          emoji: '🏷️',
          head: l10n.loadTip_nickname_head,
          thai: l10n.loadTip_nickname_thai,
          point: l10n.loadTip_nickname_point,
        ),
        LoadingTip(
          emoji: '📅',
          head: l10n.loadTip_buddhistYear_head,
          thai: l10n.loadTip_buddhistYear_thai,
          point: l10n.loadTip_buddhistYear_point,
        ),
        LoadingTip(
          emoji: '🕰️',
          head: l10n.loadTip_thaiTime_head,
          thai: l10n.loadTip_thaiTime_thai,
          point: l10n.loadTip_thaiTime_point,
        ),
        LoadingTip(
          emoji: '🤔',
          head: l10n.loadTip_rue_head,
          thai: l10n.loadTip_rue_thai,
          point: l10n.loadTip_rue_point,
        ),
        LoadingTip(
          emoji: '🫙',
          head: l10n.loadTip_oAng_head,
          thai: l10n.loadTip_oAng_thai,
          point: l10n.loadTip_oAng_point,
        ),
        LoadingTip(
          emoji: '👀',
          head: l10n.loadTip_similarLetters_head,
          thai: l10n.loadTip_similarLetters_thai,
          point: l10n.loadTip_similarLetters_point,
        ),
        LoadingTip(
          emoji: '🐶',
          head: l10n.loadTip_hoNam_head,
          thai: l10n.loadTip_hoNam_thai,
          point: l10n.loadTip_hoNam_point,
        ),
        LoadingTip(
          emoji: '4️⃣',
          head: l10n.loadTip_oNam_head,
          thai: l10n.loadTip_oNam_thai,
          point: l10n.loadTip_oNam_point,
        ),
        LoadingTip(
          emoji: '😌',
          head: l10n.loadTip_sabaai_head,
          thai: l10n.loadTip_sabaai_thai,
          point: l10n.loadTip_sabaai_point,
        ),
        LoadingTip(
          emoji: '❤️',
          head: l10n.loadTip_jaiWords_head,
          thai: l10n.loadTip_jaiWords_thai,
          point: l10n.loadTip_jaiWords_point,
        ),
        LoadingTip(
          emoji: '🌸',
          head: l10n.loadTip_na_head,
          thai: l10n.loadTip_na_thai,
          point: l10n.loadTip_na_point,
        ),
        LoadingTip(
          emoji: '🙋',
          head: l10n.loadTip_khrapReply_head,
          thai: l10n.loadTip_khrapReply_thai,
          point: l10n.loadTip_khrapReply_point,
        ),
        LoadingTip(
          emoji: '💬',
          head: l10n.loadTip_jaa_head,
          thai: l10n.loadTip_jaa_thai,
          point: l10n.loadTip_jaa_point,
        ),
        LoadingTip(
          emoji: '👫',
          head: l10n.loadTip_phiNong_head,
          thai: l10n.loadTip_phiNong_thai,
          point: l10n.loadTip_phiNong_point,
        ),
        LoadingTip(
          emoji: '💰',
          head: l10n.loadTip_baht_head,
          thai: l10n.loadTip_baht_thai,
          point: l10n.loadTip_baht_point,
        ),
        LoadingTip(
          emoji: '🍜',
          head: l10n.loadTip_order_head,
          thai: l10n.loadTip_order_thai,
          point: l10n.loadTip_order_point,
        ),
        LoadingTip(
          emoji: '🍳',
          head: l10n.loadTip_khaiDao_head,
          thai: l10n.loadTip_khaiDao_thai,
          point: l10n.loadTip_khaiDao_point,
        ),
        LoadingTip(
          emoji: '🥡',
          head: l10n.loadTip_klapBaan_head,
          thai: l10n.loadTip_klapBaan_thai,
          point: l10n.loadTip_klapBaan_point,
        ),
        LoadingTip(
          emoji: '🌈',
          head: l10n.loadTip_dayColors_head,
          thai: l10n.loadTip_dayColors_thai,
          point: l10n.loadTip_dayColors_point,
        ),
        LoadingTip(
          emoji: '🛺',
          head: l10n.loadTip_tuktuk_head,
          thai: l10n.loadTip_tuktuk_thai,
          point: l10n.loadTip_tuktuk_point,
        ),
        LoadingTip(
          emoji: '🍳',
          head: l10n.loadTip_penCan_head,
          thai: l10n.loadTip_penCan_thai,
          point: l10n.loadTip_penCan_point,
        ),
        LoadingTip(
          emoji: '🤔',
          head: l10n.loadTip_thamPen_head,
          thai: l10n.loadTip_thamPen_thai,
          point: l10n.loadTip_thamPen_point,
        ),
        LoadingTip(
          emoji: '🗺️',
          head: l10n.loadTip_klai_head,
          thai: l10n.loadTip_klai_thai,
          point: l10n.loadTip_klai_point,
        ),
        LoadingTip(
          emoji: '🍚📰',
          head: l10n.loadTip_khaaw_head,
          thai: l10n.loadTip_khaaw_thai,
          point: l10n.loadTip_khaaw_point,
        ),
        LoadingTip(
          emoji: '🐯👕',
          head: l10n.loadTip_suea_head,
          thai: l10n.loadTip_suea_thai,
          point: l10n.loadTip_suea_point,
        ),
        LoadingTip(
          emoji: '🔥',
          head: l10n.loadTip_maiMai_head,
          thai: l10n.loadTip_maiMai_thai,
          point: l10n.loadTip_maiMai_point,
        ),
        LoadingTip(
          emoji: '🦀👴',
          head: l10n.loadTip_puu_head,
          thai: l10n.loadTip_puu_thai,
          point: l10n.loadTip_puu_point,
        ),
        LoadingTip(
          emoji: '🌳',
          head: l10n.loadTip_paa_head,
          thai: l10n.loadTip_paa_thai,
          point: l10n.loadTip_paa_point,
        ),
        LoadingTip(
          emoji: '💳',
          head: l10n.loadTip_checkBin_head,
          thai: l10n.loadTip_checkBin_thai,
          point: l10n.loadTip_checkBin_point,
        ),
        LoadingTip(
          emoji: '🌶️',
          head: l10n.loadTip_maiPhet_head,
          thai: l10n.loadTip_maiPhet_thai,
          point: l10n.loadTip_maiPhet_point,
        ),
        LoadingTip(
          emoji: '🚻',
          head: l10n.loadTip_hongNaam_head,
          thai: l10n.loadTip_hongNaam_thai,
          point: l10n.loadTip_hongNaam_point,
        ),
        LoadingTip(
          emoji: '🤷',
          head: l10n.loadTip_araiKorDai_head,
          thai: l10n.loadTip_araiKorDai_thai,
          point: l10n.loadTip_araiKorDai_point,
        ),
        LoadingTip(
          emoji: '💪',
          head: l10n.loadTip_suuSuu_head,
          thai: l10n.loadTip_suuSuu_thai,
          point: l10n.loadTip_suuSuu_point,
        ),
        LoadingTip(
          emoji: '👏',
          head: l10n.loadTip_keng_head,
          thai: l10n.loadTip_keng_thai,
          point: l10n.loadTip_keng_point,
        ),
        LoadingTip(
          emoji: '💭',
          head: l10n.loadTip_khitThueng_head,
          thai: l10n.loadTip_khitThueng_thai,
          point: l10n.loadTip_khitThueng_point,
        ),
        LoadingTip(
          emoji: '🤝',
          head: l10n.loadTip_yinDii_head,
          thai: l10n.loadTip_yinDii_thai,
          point: l10n.loadTip_yinDii_point,
        ),
        LoadingTip(
          emoji: '💧',
          head: l10n.loadTip_naam_head,
          thai: l10n.loadTip_naam_thai,
          point: l10n.loadTip_naam_point,
        ),
        LoadingTip(
          emoji: '🍛',
          head: l10n.loadTip_khaawPhat_head,
          thai: l10n.loadTip_khaawPhat_thai,
          point: l10n.loadTip_khaawPhat_point,
        ),
        LoadingTip(
          emoji: '🔢',
          head: l10n.loadTip_yiiSip_head,
          thai: l10n.loadTip_yiiSip_thai,
          point: l10n.loadTip_yiiSip_point,
        ),
        LoadingTip(
          emoji: '💰',
          head: l10n.loadTip_bigNumbers_head,
          thai: l10n.loadTip_bigNumbers_thai,
          point: l10n.loadTip_bigNumbers_point,
        ),
        LoadingTip(
          emoji: '⏰',
          head: l10n.loadTip_kiiMoong_head,
          thai: l10n.loadTip_kiiMoong_thai,
          point: l10n.loadTip_kiiMoong_point,
        ),
        LoadingTip(
          emoji: '🍐',
          head: l10n.loadTip_farang_head,
          thai: l10n.loadTip_farang_thai,
          point: l10n.loadTip_farang_point,
        ),
        LoadingTip(
          emoji: '✨',
          head: l10n.loadTip_fin_head,
          thai: l10n.loadTip_fin_thai,
          point: l10n.loadTip_fin_point,
        ),
        LoadingTip(
          emoji: '💥',
          head: l10n.loadTip_pang_head,
          thai: l10n.loadTip_pang_thai,
          point: l10n.loadTip_pang_point,
        ),
        LoadingTip(
          emoji: '😎',
          head: l10n.loadTip_chill_head,
          thai: l10n.loadTip_chill_thai,
          point: l10n.loadTip_chill_point,
        ),
        LoadingTip(
          emoji: '💔',
          head: l10n.loadTip_thee_head,
          thai: l10n.loadTip_thee_thai,
          point: l10n.loadTip_thee_point,
        ),
        LoadingTip(
          emoji: '💑',
          head: l10n.loadTip_faen_head,
          thai: l10n.loadTip_faen_thai,
          point: l10n.loadTip_faen_point,
        ),
        LoadingTip(
          emoji: '🙅',
          head: l10n.loadTip_headFeet_head,
          thai: l10n.loadTip_headFeet_thai,
          point: l10n.loadTip_headFeet_point,
        ),
        LoadingTip(
          emoji: '☀️🌧️',
          head: l10n.loadTip_seasons_head,
          thai: l10n.loadTip_seasons_thai,
          point: l10n.loadTip_seasons_point,
        ),
        LoadingTip(
          emoji: '🏪',
          head: l10n.loadTip_convenience_head,
          thai: l10n.loadTip_convenience_thai,
          point: l10n.loadTip_convenience_point,
        ),
        LoadingTip(
          emoji: '🙂',
          head: l10n.loadTip_khopJai_head,
          thai: l10n.loadTip_khopJai_thai,
          point: l10n.loadTip_khopJai_point,
        ),
        LoadingTip(
          emoji: '👵👴',
          head: l10n.loadTip_paaLung_head,
          thai: l10n.loadTip_paaLung_thai,
          point: l10n.loadTip_paaLung_point,
        ),
        LoadingTip(
          emoji: '🔤',
          head: l10n.loadTip_rorHan_head,
          thai: l10n.loadTip_rorHan_thai,
          point: l10n.loadTip_rorHan_point,
        ),
        LoadingTip(
          emoji: '💐',
          head: l10n.loadTip_weddingCongrats_head,
          thai: l10n.loadTip_weddingCongrats_thai,
          point: l10n.loadTip_weddingCongrats_point,
        ),
        LoadingTip(
          emoji: '🕯️',
          head: l10n.loadTip_condolence_head,
          thai: l10n.loadTip_condolence_thai,
          point: l10n.loadTip_condolence_point,
        ),
        LoadingTip(
          emoji: '👶',
          head: l10n.loadTip_babyNaaKliat_head,
          thai: l10n.loadTip_babyNaaKliat_thai,
          point: l10n.loadTip_babyNaaKliat_point,
        ),
        LoadingTip(
          emoji: '🎂',
          head: l10n.loadTip_elderBlessing_head,
          thai: l10n.loadTip_elderBlessing_thai,
          point: l10n.loadTip_elderBlessing_point,
        ),
        LoadingTip(
          emoji: '🏠',
          head: l10n.loadTip_newHouse_head,
          thai: l10n.loadTip_newHouse_thai,
          point: l10n.loadTip_newHouse_point,
        ),
        LoadingTip(
          emoji: '🙏',
          head: l10n.loadTip_anumodana_head,
          thai: l10n.loadTip_anumodana_thai,
          point: l10n.loadTip_anumodana_point,
        ),
        LoadingTip(
          emoji: '🛕',
          head: l10n.loadTip_saathu_head,
          thai: l10n.loadTip_saathu_thai,
          point: l10n.loadTip_saathu_point,
        ),
        LoadingTip(
          emoji: '😏',
          head: l10n.loadTip_diaoSuay_head,
          thai: l10n.loadTip_diaoSuay_thai,
          point: l10n.loadTip_diaoSuay_point,
        ),
        LoadingTip(
          emoji: '💔',
          head: l10n.loadTip_mot_head,
          thai: l10n.loadTip_mot_thai,
          point: l10n.loadTip_mot_point,
        ),
        LoadingTip(
          emoji: '🌿',
          head: l10n.loadTip_maiAo_head,
          thai: l10n.loadTip_maiAo_thai,
          point: l10n.loadTip_maiAo_point,
        ),
        LoadingTip(
          emoji: '💬',
          head: l10n.loadTip_khaoTone_head,
          thai: l10n.loadTip_khaoTone_thai,
          point: l10n.loadTip_khaoTone_point,
        ),
        LoadingTip(
          emoji: '☔',
          head: l10n.loadTip_leiSo_head,
          thai: l10n.loadTip_leiSo_thai,
          point: l10n.loadTip_leiSo_point,
        ),
        LoadingTip(
          emoji: '🌂',
          head: l10n.loadTip_kooLei_head,
          thai: l10n.loadTip_kooLei_thai,
          point: l10n.loadTip_kooLei_point,
        ),
        LoadingTip(
          emoji: '💡',
          head: l10n.loadTip_phro_head,
          thai: l10n.loadTip_phro_thai,
          point: l10n.loadTip_phro_point,
        ),
        LoadingTip(
          emoji: '👌',
          head: l10n.loadTip_daiLeei_head,
          thai: l10n.loadTip_daiLeei_thai,
          point: l10n.loadTip_daiLeei_point,
        ),
        LoadingTip(
          emoji: '🍽️',
          head: l10n.loadTip_leiInvite_head,
          thai: l10n.loadTip_leiInvite_thai,
          point: l10n.loadTip_leiInvite_point,
        ),
        LoadingTip(
          emoji: '🚕',
          head: l10n.loadTip_leiPass_head,
          thai: l10n.loadTip_leiPass_thai,
          point: l10n.loadTip_leiPass_point,
        ),
        LoadingTip(
          emoji: '🤷',
          head: l10n.loadTip_leiTaamLeei_head,
          thai: l10n.loadTip_leiTaamLeei_thai,
          point: l10n.loadTip_leiTaamLeei_point,
        ),
        LoadingTip(
          emoji: '🙋',
          head: l10n.loadTip_meToo_head,
          thai: l10n.loadTip_meToo_thai,
          point: l10n.loadTip_meToo_point,
        ),
        LoadingTip(
          emoji: '😐',
          head: l10n.loadTip_korDai_head,
          thai: l10n.loadTip_korDai_thai,
          point: l10n.loadTip_korDai_point,
        ),
        LoadingTip(
          emoji: '🤝',
          head: l10n.loadTip_duayKan_head,
          thai: l10n.loadTip_duayKan_thai,
          point: l10n.loadTip_duayKan_point,
        ),
        LoadingTip(
          emoji: '✋',
          head: l10n.loadTip_duayWith_head,
          thai: l10n.loadTip_duayWith_thai,
          point: l10n.loadTip_duayWith_point,
        ),
        LoadingTip(
          emoji: '🆘',
          head: l10n.loadTip_duayPlease_head,
          thai: l10n.loadTip_duayPlease_thai,
          point: l10n.loadTip_duayPlease_point,
        ),
        LoadingTip(
          emoji: '🔀',
          head: l10n.loadTip_thaaKor_head,
          thai: l10n.loadTip_thaaKor_thai,
          point: l10n.loadTip_thaaKor_point,
        ),
        LoadingTip(
          emoji: '😤',
          head: l10n.loadTip_korExcuse_head,
          thai: l10n.loadTip_korExcuse_thai,
          point: l10n.loadTip_korExcuse_point,
        ),
        LoadingTip(
          emoji: '🎁',
          head: l10n.loadTip_hai_head,
          thai: l10n.loadTip_hai_thai,
          point: l10n.loadTip_hai_point,
        ),
        LoadingTip(
          emoji: '👉',
          head: l10n.loadTip_haiLet_head,
          thai: l10n.loadTip_haiLet_thai,
          point: l10n.loadTip_haiLet_point,
        ),
        LoadingTip(
          emoji: '🤲',
          head: l10n.loadTip_haiFor_head,
          thai: l10n.loadTip_haiFor_thai,
          point: l10n.loadTip_haiFor_point,
        ),
        LoadingTip(
          emoji: '👍',
          head: l10n.loadTip_laewKan_head,
          thai: l10n.loadTip_laewKan_thai,
          point: l10n.loadTip_laewKan_point,
        ),
        LoadingTip(
          emoji: '🧑‍🏫',
          head: l10n.loadTip_penAs_head,
          thai: l10n.loadTip_penAs_thai,
          point: l10n.loadTip_penAs_point,
        ),
        LoadingTip(
          emoji: '🔄',
          head: l10n.loadTip_penInto_head,
          thai: l10n.loadTip_penInto_thai,
          point: l10n.loadTip_penInto_point,
        ),
        LoadingTip(
          emoji: '💸',
          head: l10n.loadTip_paiToo_head,
          thai: l10n.loadTip_paiToo_thai,
          point: l10n.loadTip_paiToo_point,
        ),
        LoadingTip(
          emoji: '💨',
          head: l10n.loadTip_paiGone_head,
          thai: l10n.loadTip_paiGone_thai,
          point: l10n.loadTip_paiGone_point,
        ),
        LoadingTip(
          emoji: '📈',
          head: l10n.loadTip_khuen_head,
          thai: l10n.loadTip_khuen_thai,
          point: l10n.loadTip_khuen_point,
        ),
        LoadingTip(
          emoji: '📉',
          head: l10n.loadTip_long_head,
          thai: l10n.loadTip_long_thai,
          point: l10n.loadTip_long_point,
        ),
        LoadingTip(
          emoji: '📌',
          head: l10n.loadTip_waiKeep_head,
          thai: l10n.loadTip_waiKeep_thai,
          point: l10n.loadTip_waiKeep_point,
        ),
        LoadingTip(
          emoji: '🍬',
          head: l10n.loadTip_taeOnly_head,
          thai: l10n.loadTip_taeOnly_thai,
          point: l10n.loadTip_taeOnly_point,
        ),
        LoadingTip(
          emoji: '😲',
          head: l10n.loadTip_tang_head,
          thai: l10n.loadTip_tang_thai,
          point: l10n.loadTip_tang_point,
        ),
        LoadingTip(
          emoji: '🪙',
          head: l10n.loadTip_eengOnly_head,
          thai: l10n.loadTip_eengOnly_thai,
          point: l10n.loadTip_eengOnly_point,
        ),
        LoadingTip(
          emoji: '🤏',
          head: l10n.loadTip_khae_head,
          thai: l10n.loadTip_khae_thai,
          point: l10n.loadTip_khae_point,
        ),
        LoadingTip(
          emoji: '🙋',
          head: l10n.loadTip_eengSelf_head,
          thai: l10n.loadTip_eengSelf_thai,
          point: l10n.loadTip_eengSelf_point,
        ),
      ];
}
