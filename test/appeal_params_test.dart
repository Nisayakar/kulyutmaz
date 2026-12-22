import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/core/constants/rule_codes.dart';
import 'package:kulyutmaz/models/analysis_record.dart';
import 'package:kulyutmaz/models/analysis_source.dart';
import 'package:kulyutmaz/models/risk_level.dart';
import 'package:kulyutmaz/services/appeal_params.dart';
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
  test('demoAppeal tespit sonucu', () {
    final result = _record(demoAppeal).result;
    expect(result.score, 45);
    expect(result.level, RiskLevel.medium);
    expect(
      {for (final hit in result.hits) hit.code: hit.points},
      {
        RuleCodes.paymentOrInfoRequest: 15,
        RuleCodes.urgency: 10,
        RuleCodes.threat: 10,
        RuleCodes.insecureLink: 10,
      },
    );
    expect(result.linkHosts, ['obs.inonu.edu.tr']);
  });

  test('buildAppealParams', () {
    final record = _record(demoAppeal);
    final params = buildAppealParams(
      record,
      '  Bu mesaj gerçekten okulumdan geldi.  ',
    );
    final draft = buildReportDraft(record).params;

    expect(params['p_reason'], 'Bu mesaj gerçekten okulumdan geldi.');
    expect(params['p_masked_text'], draft['p_masked_text']);
    expect(params['p_skeleton'], draft['p_skeleton']);
    expect(params['p_fingerprint_hash'], draft['p_fingerprint_hash']);
    expect(params['p_risk_score'], 45);
    expect(params.keys, [
      'p_masked_text',
      'p_skeleton',
      'p_fingerprint_hash',
      'p_risk_score',
      'p_reason',
    ]);
  });

  test('canAppeal', () {
    final at = DateTime(2026, 12, 20);
    expect(canAppeal(_record(demoAppeal)), isTrue);
    expect(canAppeal(_record(detectionTestSet[23].message)), isFalse);
    expect(canAppeal(_record(demoAppeal).withReportedAt(at)), isFalse);
    expect(canAppeal(_record(demoAppeal).withAppealedAt(at)), isFalse);
  });

  test('itiraz edilmiş mesaj ihbar edilemez', () {
    final record = _record(demoAppeal);
    expect(canReport(record), isTrue);
    expect(canReport(record.withAppealedAt(DateTime(2026, 12, 20))), isFalse);
  });
}
