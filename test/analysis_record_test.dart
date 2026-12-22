import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/models/analysis_record.dart';
import 'package:kulyutmaz/models/analysis_source.dart';
import 'package:kulyutmaz/services/detection_engine.dart';

import 'fixtures/detection_test_set.dart';
import 'helpers/test_rule_set.dart';

void main() {
  test('JSON gidiş dönüşünde tüm alanlar korunur', () {
    // 1. mesajda marka vardır, 24. mesajda brandId null'dır.
    for (final index in [0, 23]) {
      final record = AnalysisRecord(
        id: '1',
        analyzedAt: DateTime(2026, 12, 19, 10, 30),
        source: AnalysisSource.share,
        text: detectionTestSet[index].message,
        result: const DetectionEngine().analyze(
          detectionTestSet[index].message,
          buildTestRuleSet(),
        ),
      );
      final json = jsonEncode(record.toJson());
      final restored = AnalysisRecord.fromJson(
        jsonDecode(json) as Map<String, dynamic>,
      );
      expect(jsonEncode(restored.toJson()), json);
      expect(restored.analyzedAt, record.analyzedAt);
      expect(restored.source, AnalysisSource.share);
      expect(restored.result.level, record.result.level);
      expect(restored.result.brandId, record.result.brandId);
    }
  });

  test('reportedAt yalnızca doluysa JSON\'a yazılır', () {
    final record = AnalysisRecord(
      id: '1',
      analyzedAt: DateTime(2026, 12, 19),
      source: AnalysisSource.manual,
      text: 'mesaj',
      result: const DetectionEngine().analyze('mesaj', buildTestRuleSet()),
    );
    expect(record.toJson().containsKey('reported_at'), isFalse);
    expect(AnalysisRecord.fromJson(record.toJson()).reportedAt, isNull);

    final at = DateTime(2026, 12, 20, 11, 45);
    final restored = AnalysisRecord.fromJson(
      jsonDecode(jsonEncode(record.withReportedAt(at).toJson()))
          as Map<String, dynamic>,
    );
    expect(restored.reportedAt, at);
  });

  test('appealedAt JSON gidiş dönüşü ve diğer işaretle birlikte korunur', () {
    final record = AnalysisRecord(
      id: '1',
      analyzedAt: DateTime(2026, 12, 19),
      source: AnalysisSource.manual,
      text: 'mesaj',
      result: const DetectionEngine().analyze('mesaj', buildTestRuleSet()),
    );
    expect(record.toJson().containsKey('appealed_at'), isFalse);
    expect(AnalysisRecord.fromJson(record.toJson()).appealedAt, isNull);

    final appealAt = DateTime(2026, 12, 20, 11, 45);
    final reportAt = DateTime(2026, 12, 21, 8);
    final restored = AnalysisRecord.fromJson(
      jsonDecode(jsonEncode(record.withAppealedAt(appealAt).toJson()))
          as Map<String, dynamic>,
    );
    expect(restored.appealedAt, appealAt);
    expect(restored.reportedAt, isNull);

    expect(
      record.withAppealedAt(appealAt).withReportedAt(reportAt).appealedAt,
      appealAt,
    );
    expect(
      record.withReportedAt(reportAt).withAppealedAt(appealAt).reportedAt,
      reportAt,
    );
  });

  test('AnalysisSource.fromCode', () {
    expect(AnalysisSource.fromCode('manual'), AnalysisSource.manual);
    expect(AnalysisSource.fromCode('share'), AnalysisSource.share);
    expect(AnalysisSource.fromCode('sms'), AnalysisSource.sms);
    expect(AnalysisSource.fromCode('x'), AnalysisSource.manual);
  });
}
