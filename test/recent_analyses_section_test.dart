import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:kulyutmaz/core/theme/app_theme.dart';
import 'package:kulyutmaz/models/analysis_record.dart';
import 'package:kulyutmaz/models/analysis_result.dart';
import 'package:kulyutmaz/models/analysis_source.dart';
import 'package:kulyutmaz/models/risk_level.dart';
import 'package:kulyutmaz/providers/analysis_provider.dart';
import 'package:kulyutmaz/screens/analysis/recent_analyses_section.dart';
import 'package:kulyutmaz/widgets/kul_bubble.dart';

AnalysisRecord _record(int index) => AnalysisRecord(
  id: '$index',
  analyzedAt: DateTime(2026, 12, 26, 10, index),
  source: AnalysisSource.manual,
  text: 'mesaj $index',
  result: const AnalysisResult(
    score: 10,
    level: RiskLevel.low,
    hits: [],
    linkHosts: [],
    brandId: null,
    categoryId: null,
    ruleSetVersion: 1,
  ),
);

Future<void> _pump(WidgetTester tester, List<AnalysisRecord> records) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [analysisHistoryProvider.overrideWith((ref) async => records)],
      child: MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(body: RecentAnalysesSection()),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() => initializeDateFormatting('tr_TR'));

  testWidgets('kayıt yokken Kül balonu yerine ipucu kartı', (tester) async {
    await _pump(tester, []);

    expect(
      find.text('Henüz bir mesaja bakmadık. Şüphelendiğin ilk mesajı göster.'),
      findsOneWidget,
    );
    expect(find.text('Henüz analiz yok'), findsOneWidget);
    expect(find.byType(KulBubble), findsNothing);
    expect(find.byIcon(Icons.manage_search_rounded), findsOneWidget);
  });

  testWidgets('5 kayıtta yalnızca 3 satır ve toplam sayı görünür', (
    tester,
  ) async {
    await _pump(tester, [for (var i = 0; i < 5; i++) _record(i)]);

    expect(find.byType(ListTile), findsNWidgets(3));
    expect(find.text('5 analiz'), findsOneWidget);
  });
}
