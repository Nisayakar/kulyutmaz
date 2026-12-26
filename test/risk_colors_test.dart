import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/core/theme/app_theme.dart';
import 'package:kulyutmaz/core/theme/risk_colors.dart';
import 'package:kulyutmaz/models/risk_level.dart';

void main() {
  final cases = {
    'açık': (
      AppTheme.light,
      const [Color(0xFF11643F), Color(0xFF7A5200), Color(0xFFA3231B)],
      const [Color(0xFFDDF3E8), Color(0xFFFFF0C7), Color(0xFFFFDCD8)],
    ),
    'koyu': (
      AppTheme.dark,
      const [Color(0xFF6FD49E), Color(0xFFF3C04F), Color(0xFFFF8A7A)],
      const [Color(0xFF1F3B2D), Color(0xFF3D3218), Color(0xFF4A2420)],
    ),
  };

  for (final MapEntry(key: name, value: (theme, expected, containers))
      in cases.entries) {
    testWidgets('$name temada risk renkleri', (tester) async {
      late List<Color> colors;
      late List<Color> containerColors;
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Builder(
            builder: (context) {
              colors = [
                for (final level in RiskLevel.values)
                  riskLevelColor(context, level),
              ];
              containerColors = [
                for (final level in RiskLevel.values)
                  riskLevelContainerColor(context, level),
              ];
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(colors, expected);
      expect(containerColors, containers);
    });
  }

  test('risk sembolleri', () {
    expect(RiskLevel.values.map(riskLevelSymbol), ['●', '▲', '■']);
  });
}
