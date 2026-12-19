import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/core/theme/app_colors.dart';
import 'package:kulyutmaz/core/theme/app_theme.dart';
import 'package:kulyutmaz/core/theme/risk_colors.dart';

void main() {
  test('parlaklık temaya uygundur', () {
    expect(AppTheme.light.brightness, Brightness.light);
    expect(AppTheme.dark.brightness, Brightness.dark);
  });

  test('iki temada da yazı tipi Poppins', () {
    for (final theme in [AppTheme.light, AppTheme.dark]) {
      expect(theme.textTheme.bodyMedium?.fontFamily, 'Poppins');
      expect(theme.textTheme.titleLarge?.fontFamily, 'Poppins');
    }
  });

  test('risk renkleri uzantısı temaya uygundur', () {
    expect(AppTheme.light.extension<RiskColors>(), RiskColors.light);
    expect(AppTheme.dark.extension<RiskColors>(), RiskColors.dark);
  });

  test('ana renkler tasarımdaki değerlerdir', () {
    expect(AppTheme.light.colorScheme.primary, AppColors.lightPrimary);
    expect(AppTheme.dark.colorScheme.primary, AppColors.darkPrimary);
    expect(AppColors.lightPrimary, const Color(0xFFC2410C));
    expect(AppColors.darkPrimary, const Color(0xFFFB923C));
  });
}
