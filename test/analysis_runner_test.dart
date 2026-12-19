import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/core/errors/app_exception.dart';
import 'package:kulyutmaz/models/analysis_source.dart';
import 'package:kulyutmaz/services/analysis_history_store.dart';
import 'package:kulyutmaz/services/analysis_runner.dart';
import 'package:kulyutmaz/services/detection_engine.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fixtures/detection_test_set.dart';
import 'helpers/test_rule_set.dart';

void main() {
  final store = AnalysisHistoryStore();
  final runner = AnalysisRunner(store, const DetectionEngine());

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('analiz sonucu geçmişe kaydedilir', () async {
    final record = await runner.run(
      text: '  ${detectionTestSet[0].message}  ',
      source: AnalysisSource.manual,
      ruleSet: buildTestRuleSet(),
    );
    expect(record.result.score, 90);
    expect(record.source, AnalysisSource.manual);
    expect(record.text, detectionTestSet[0].message);
    expect((await store.loadAll()).single.id, record.id);
  });

  test('boş metin AppException fırlatır', () async {
    await expectLater(
      runner.run(
        text: '   ',
        source: AnalysisSource.manual,
        ruleSet: buildTestRuleSet(),
      ),
      throwsA(isA<AppException>()),
    );
    expect(await store.loadAll(), isEmpty);
  });
}
