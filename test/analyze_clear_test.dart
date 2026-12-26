import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/core/theme/app_theme.dart';
import 'package:kulyutmaz/screens/analysis/analyze_screen.dart';

void main() {
  testWidgets('Temizle yalnızca metin varken etkindir ve alanı boşaltır', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(theme: AppTheme.light, home: const AnalyzeScreen()),
      ),
    );
    final button = find.ancestor(
      of: find.text('Temizle'),
      matching: find.byWidgetPredicate((widget) => widget is OutlinedButton),
    );
    bool enabled() => tester.widget<OutlinedButton>(button).enabled;
    expect(enabled(), isFalse);

    await tester.enterText(find.byType(TextFormField), 'şüpheli mesaj');
    await tester.pump();
    expect(enabled(), isTrue);

    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pump();

    expect(find.text('şüpheli mesaj'), findsNothing);
    expect(enabled(), isFalse);
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus,
      isTrue,
    );
  });
}
