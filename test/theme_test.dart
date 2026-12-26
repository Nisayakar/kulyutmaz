import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/core/theme/app_theme.dart';
import 'package:kulyutmaz/core/theme/risk_colors.dart';

void main() {
  test('parlaklık temaya uygundur', () {
    expect(AppTheme.light.brightness, Brightness.light);
    expect(AppTheme.dark.brightness, Brightness.dark);
  });

  test('iki temada da yazı tipi PlusJakartaSans', () {
    for (final theme in [AppTheme.light, AppTheme.dark]) {
      expect(theme.textTheme.bodyMedium?.fontFamily, 'PlusJakartaSans');
      expect(theme.textTheme.titleLarge?.fontFamily, 'PlusJakartaSans');
    }
  });

  test('risk renkleri uzantısı temaya uygundur', () {
    expect(AppTheme.light.extension<RiskColors>(), RiskColors.light);
    expect(AppTheme.dark.extension<RiskColors>(), RiskColors.dark);
  });

  test('ana renkler tasarımdaki değerlerdir', () {
    expect(AppTheme.light.colorScheme.primary, const Color(0xFFC9470F));
    expect(AppTheme.dark.colorScheme.primary, const Color(0xFFE8784B));
  });

  test('zemin renkleri tasarımdaki değerlerdir', () {
    for (final (theme, color) in [
      (AppTheme.light, const Color(0xFFFBF6EF)),
      (AppTheme.dark, const Color(0xFF262624)),
    ]) {
      expect(theme.scaffoldBackgroundColor, color);
      expect(theme.colorScheme.surface, color);
    }
  });
}
