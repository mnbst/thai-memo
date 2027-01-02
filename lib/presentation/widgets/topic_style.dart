import 'package:flutter/material.dart';

import '../../core/constants/generation_labels.dart';

/// 全画面の例文とサムネイルの背景。テーマごとに色とアイコンを決める。
typedef TopicStyle = ({List<Color> colors, IconData icon});

const _rose = [Color(0xFF94415F), Color(0xFF431B30)];
const _violet = [Color(0xFF6A4A91), Color(0xFF2C1D45)];
const _terracotta = [Color(0xFF9A4A2C), Color(0xFF4A1F16)];
const _teal = [Color(0xFF1F6A80), Color(0xFF10303F)];
const _navy = [Color(0xFF3A4D7A), Color(0xFF16243F)];
const _olive = [Color(0xFF6A6B30), Color(0xFF2B2C14)];
const _moss = [Color(0xFF3F6B52), Color(0xFF1A3126)];
const _sky = [Color(0xFF4B6C8F), Color(0xFF1E3048)];
const _saffron = [Color(0xFFA86A1E), Color(0xFF4A2B0C)];

const _styles = <String, TopicStyle>{
  'blDrama': (colors: _rose, icon: Icons.theaters_rounded),
  'romance': (colors: _rose, icon: Icons.local_florist_rounded),
  'oshi': (colors: _violet, icon: Icons.star_rounded),
  'hobbies': (colors: _violet, icon: Icons.music_note_rounded),
  'food': (colors: _terracotta, icon: Icons.restaurant_rounded),
  'travel': (colors: _teal, icon: Icons.flight_rounded),
  'thaiTravel': (colors: _teal, icon: Icons.flight_rounded),
  'transport': (colors: _teal, icon: Icons.directions_bus_rounded),
  'work': (colors: _navy, icon: Icons.work_rounded),
  'school': (colors: _navy, icon: Icons.school_rounded),
  'shopping': (colors: _olive, icon: Icons.shopping_bag_rounded),
  'family': (colors: _moss, icon: Icons.home_rounded),
  'life': (colors: _moss, icon: Icons.home_rounded),
  'greetings': (colors: _moss, icon: Icons.waving_hand_rounded),
  'etiquette': (colors: _moss, icon: Icons.handshake_rounded),
  'health': (colors: _sky, icon: Icons.medical_services_rounded),
  'weather': (colors: _sky, icon: Icons.wb_sunny_rounded),
  'religion': (colors: _saffron, icon: Icons.temple_buddhist_rounded),
  'festivals': (colors: _saffron, icon: Icons.celebration_rounded),
};

/// テーマの無い例文・知らないテーマ。
const TopicStyle _unknown = (
  colors: [Color(0xFF5B6270), Color(0xFF272B34)],
  icon: Icons.chat_bubble_rounded,
);

TopicStyle topicStyle(String? topic) =>
    (topic == null ? null : _styles[topicKey(topic)]) ?? _unknown;

/// テーマの色の背景。
BoxDecoration topicDecoration(String? topic) => BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: topicStyle(topic).colors,
      ),
    );
