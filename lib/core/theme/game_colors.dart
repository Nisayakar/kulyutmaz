import 'package:flutter/material.dart';

/// Gece Nöbeti her iki temada da gece sahnesidir; renkler sabittir.
abstract final class GameColors {
  static const sky = Color(0xFF262624);
  static const skyline = Color(0xFF30302E);
  static const ground = Color(0xFF3A2A22);
  static const branch = Color(0xFF5A3E30);
  static const moon = Color(0xFFF4E4CF);
  static const crater = Color(0xFFD9C2A5);
  static const window = Color(0xFFF5A524);
  static const star = Color(0xFFF5F4EE);
  static const chip = Color(0xFF3A3936);
  static const cardBorder = Color(0xFF3F3E3B);
  static const text = Color(0xFFF5F4EE);
  static const mutedText = Color(0xFFB3B0A6);
  static const domainCard = Color(0xFFFFFFFF);
  static const domainText = Color(0xFF1E1916);
  static const domainShadow = Color(0xFF1A1917);
  static const badge = Color(0xFFFFE7D6);
  static const badgeIcon = Color(0xFFB4440F);
  static const trickBg = Color(0xFFFFDCD8);
  static const trickText = Color(0xFFA3231B);
  static const accent = Color(0xFFE8784B);
  static const accentDark = Color(0xFFB4440F);
  static const magnifierBg = Color(0xFF45342B);
  static const magnifierIcon = Color(0xFFF0A07A);
  static const good = Color(0xFF6FD49E);
  static const bad = Color(0xFFFF8A7A);
  static const score = Color(0xFFF3C04F);
  static const dangerBadge = Color(0xFF4A2420);
}

/// Ana sayfa kartı oyun ekranından farklı olarak temaya uyar.
class GameCardColors {
  const GameCardColors._({
    required this.ground,
    required this.star,
    required this.moonHalo,
    required this.moon,
    required this.domainShadow,
    required this.title,
    required this.subtitle,
    required this.button,
    required this.buttonText,
    required this.buttonShadow,
    required this.bestBg,
    required this.bestText,
    required this.starSize,
  });

  static const light = GameCardColors._(
    ground: Color(0xFFFFE7D6),
    star: Color(0xFFE8784B),
    moonHalo: Color(0xFFFFD2B5),
    moon: Color(0xFFFFF8F0),
    domainShadow: Color(0xFFF0C3A5),
    title: Color(0xFF1E1916),
    subtitle: Color(0xFF5E554C),
    button: Color(0xFFC9470F),
    buttonText: Color(0xFFFFFFFF),
    buttonShadow: Color(0xFF8F300A),
    bestBg: Color(0xFFFFFFFF),
    bestText: Color(0xFF7A5200),
    starSize: 3,
  );

  static const dark = GameCardColors._(
    ground: Color(0xFF30302E),
    star: Color(0xFFF5F4EE),
    moonHalo: Color(0xFF3A2A22),
    moon: Color(0xFFF4E4CF),
    domainShadow: Color(0xFF1A1917),
    title: Color(0xFFF5F4EE),
    subtitle: Color(0xFFB3B0A6),
    button: Color(0xFFE8784B),
    buttonText: Color(0xFF1E1916),
    buttonShadow: Color(0xFFB4440F),
    bestBg: Color(0xFF3A3936),
    bestText: Color(0xFFF3C04F),
    starSize: 2,
  );

  final Color ground;
  final Color star;
  final Color moonHalo;
  final Color moon;
  final Color domainShadow;
  final Color title;
  final Color subtitle;
  final Color button;
  final Color buttonText;
  final Color buttonShadow;
  final Color bestBg;
  final Color bestText;
  final double starSize;
}
