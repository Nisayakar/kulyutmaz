import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/core/theme/app_theme.dart';
import 'package:kulyutmaz/core/theme/risk_colors.dart';
import 'package:kulyutmaz/models/risk_level.dart';

void main() {
  final cases = {
    'açık': (
      AppTheme.light,
      const [Color(0xFF15803D), Color(0xFFA16207), Color(0xFFB91C1C)],
    ),
    'koyu': (
      AppTheme.dark,
      const [Color(0xFF4ADE80), Color(0xFFFACC15), Color(0xFFF87171)],
    ),
  };

  for (final MapEntry(key: name, value: (theme, expected)) in cases.entries) {
    testWidgets('$name temada risk renkleri', (tester) async {
      late List<Color> colors;
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Builder(
            builder: (context) {
              colors = [
                for (final level in RiskLevel.values)
                  riskLevelColor(context, level),
              ];
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(colors, expected);
    });
  }
}
