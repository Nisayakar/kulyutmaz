import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/core/utils/fingerprint.dart';
import 'package:kulyutmaz/models/analysis_record.dart';
import 'package:kulyutmaz/models/analysis_source.dart';
import 'package:kulyutmaz/services/detection_engine.dart';
import 'package:kulyutmaz/services/report_draft.dart';

import 'fixtures/demo_messages.dart';
import 'fixtures/detection_test_set.dart';
import 'helpers/test_rule_set.dart';

AnalysisRecord _record(String text) => AnalysisRecord(
  id: '1',
  analyzedAt: DateTime(2026, 12, 20),
  source: AnalysisSource.manual,
  text: text,
  result: const DetectionEngine().analyze(text, buildTestRuleSet()),
);

void main() {
  test('Demo A taslağı', () {
    final record = _record(demoA);
    final draft = buildReportDraft(record);
    final params = draft.params;

    expect(draft.maskedText, demoAMasked);
    expect(draft.maskedCount, 2);
    expect(params['p_masked_text'], demoAMasked);
    expect(params['p_skeleton'], demoSkeleton);
    expect(params['p_fingerprint_hash'], fingerprintHash(demoSkeleton));
    expect(params['p_primary_domain'], 'ptt-kargo-takip.xyz');
    expect(params['p_risk_score'], record.result.score);
    expect(params['p_risk_level'], record.result.level.code);
    expect(params['p_source'], 'manual');
    expect(params['p_brand_id'], 2);
    expect(params['p_category_id'], 1);
    final hits = params['p_rule_hits'] as List<dynamic>;
    expect(hits.length, record.result.hits.length);
    for (final hit in hits) {
      expect((hit as Map).keys, ['rule_id', 'points']);
    }
  });

  test('uzayan şablon sunucu sınırında kesilir', () {
    final draft = buildReportDraft(_record('1; ' * 600));
    final skeleton = draft.params['p_skeleton'] as String;
    expect(skeleton.length, 2000);
    expect(draft.params['p_fingerprint_hash'], fingerprintHash(skeleton));
  });

  test('canReport', () {
    expect(canReport(_record(demoA)), isTrue);
    expect(canReport(_record(detectionTestSet[23].message)), isFalse);
    expect(
      canReport(_record(demoA).withReportedAt(DateTime(2026, 12, 20))),
      isFalse,
    );
  });
}
