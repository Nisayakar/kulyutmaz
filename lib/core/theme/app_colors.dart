import 'package:flutter/material.dart';

import '../../widgets/kul_mascot.dart';

class AppColors {
  AppColors._();

  static const Color brandOrange = Color(0xFFE2551B);

  /// Sesli modun tema ne olursa olsun koyu olan zemini.
  static const Color voiceStageTop = Color(0xFF1E1D1B);
  static const Color voiceStageBottom = Color(0xFF2B2622);

  static const Color lightPrimary = Color(0xFFC9470F);
  static const Color lightOnPrimary = Color(0xFFFFFFFF);
  static const Color lightPrimaryContainer = Color(0xFFFFE7D6);
  static const Color lightOnPrimaryContainer = Color(0xFFB4440F);
  static const Color lightBackground = Color(0xFFFBF6EF);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightChip = Color(0xFFF4ECE1);
  static const Color lightOutline = Color(0xFFEFE4D6);
  static const Color lightText = Color(0xFF1E1916);
  static const Color lightMutedText = Color(0xFF5E554C);

  static const Color darkPrimary = Color(0xFFE8784B);
  static const Color darkOnPrimary = Color(0xFF1E1916);
  static const Color darkPrimaryContainer = Color(0xFF45342B);
  static const Color darkOnPrimaryContainer = Color(0xFFF0A07A);
  static const Color darkBackground = Color(0xFF262624);
  static const Color darkCard = Color(0xFF30302E);
  static const Color darkChip = Color(0xFF3A3936);
  static const Color darkOutline = Color(0xFF3F3E3B);
  static const Color darkText = Color(0xFFF5F4EE);
  static const Color darkMutedText = Color(0xFFB3B0A6);

  static const Color heroDark = Color(0xFF3A2A22);
  static const Color heroDarkBorder = Color(0xFF5A3E30);

  /// `#78481E`, yaklaşık %12 saydamlık.
  static const Color cardShadow = Color(0x1F78481E);
}

/// Kül maskotunun renkleri; iki temada da aynıdır.
abstract final class KulPalette {
  static const Color body = Color(0xFF4A3A31);
  static const Color wing = Color(0xFF3E2F27);
  static const Color belly = Color(0xFFF4E4CF);
  static const Color feather = Color(0xFFD9C2A5);
  static const Color eyeWhite = Color(0xFFFFFFFF);
  static const Color iris = Color(0xFFF5A524);
  static const Color pupil = Color(0xFF1E1916);
  static const Color beak = Color(0xFFE2551B);
  static const Color brow = Color(0xFF2A1F1A);
  static const Color cheek = Color(0xFFF28B6B);
  static const Color glass = Color(0xFFE6F4FF);
  static const Color zLight = Color(0xFF6E5F53);
  static const Color zDark = Color(0xFFB3B0A6);

  /// Koyu temada gövdenin zeminden ayrılması için kenar çizgisi.
  static const Color rimDark = Color(0xFF7A6253);

  /// Kül'ün arkasındaki dairenin rengi.
  static Color halo(KulMood mood, Brightness brightness) {
    final color = switch (mood) {
      KulMood.calm => const Color(0xFFDDF3E8),
      KulMood.scan => const Color(0xFFFFE7D6),
      KulMood.alert => const Color(0xFFFFF0C7),
      KulMood.alarm => const Color(0xFFFFDCD8),
      KulMood.happy => const Color(0xFFFFE7D6),
      KulMood.sleepy => const Color(0xFFEFE7DD),
    };
    return brightness == Brightness.dark
        ? color.withValues(alpha: 0.16)
        : color;
  }
}
