import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/core/constants/app_strings.dart';
import 'package:kulyutmaz/models/campaign_status.dart';
import 'package:kulyutmaz/models/my_report.dart';
import 'package:kulyutmaz/models/report_outcome.dart';
import 'package:kulyutmaz/models/risk_level.dart';
import 'package:kulyutmaz/screens/report/report_messages.dart';

Map<String, dynamic> _row({
  Map<String, dynamic>? campaign,
  String riskLevel = 'high',
}) => {
  'id': 'r1',
  'created_at': '2026-12-20T10:30:00+00:00',
  'masked_text': 'Sayın [İSİM]',
  'risk_score': 90,
  'risk_level': riskLevel,
  'campaign': campaign,
  'report_rule_hits': [
    {
      'points': 10,
      'rule': {'name': 'Aciliyet'},
    },
    {
      'points': 40,
      'rule': {'name': 'Taklit alan adı'},
    },
    {'points': -20, 'rule': null},
  ],
};

ReportOutcome _outcome(String status, {bool newlyVerified = false}) =>
    ReportOutcome.fromJson({
      'report_id': 'r1',
      'campaign_id': 'c1',
      'status': status,
      'unique_reporter_count': 3,
      'newly_verified': newlyVerified,
    });

void main() {
  test('CampaignStatus.fromCode', () {
    for (final status in CampaignStatus.values) {
      expect(CampaignStatus.fromCode(status.code), status);
    }
    expect(CampaignStatus.fromCode('x'), CampaignStatus.pending);
    expect(CampaignStatus.fromCode(null), CampaignStatus.pending);
  });

  test('ReportOutcome.fromJson', () {
    final outcome = _outcome('verified', newlyVerified: true);
    expect(outcome.reportId, 'r1');
    expect(outcome.campaignId, 'c1');
    expect(outcome.status, CampaignStatus.verified);
    expect(outcome.uniqueReporterCount, 3);
    expect(outcome.newlyVerified, isTrue);
  });

  test('MyReport.fromJson tam satır', () {
    final report = MyReport.fromJson(
      _row(
        campaign: {
          'status': 'verified',
          'verified_by': 'community',
          'unique_reporter_count': 3,
        },
      ),
    );
    expect(report.id, 'r1');
    expect(report.createdAt, DateTime.utc(2026, 12, 20, 10, 30));
    expect(report.maskedText, 'Sayın [İSİM]');
    expect(report.riskScore, 90);
    expect(report.riskLevel, RiskLevel.high);
    expect(report.status, CampaignStatus.verified);
    expect(report.verifiedBy, 'community');
    expect(report.uniqueReporterCount, 3);
    expect(
      [for (final rule in report.rules) (rule.name, rule.points)],
      [('Taklit alan adı', 40), ('Aciliyet', 10), ('', -20)],
    );
  });

  test('MyReport.fromJson kampanyasız ve bilinmeyen seviye', () {
    final report = MyReport.fromJson(_row(riskLevel: 'x'));
    expect(report.status, CampaignStatus.pending);
    expect(report.verifiedBy, isNull);
    expect(report.uniqueReporterCount, 1);
    expect(report.riskLevel, RiskLevel.high);
  });

  test('reportOutcomeMessage', () {
    expect(
      reportOutcomeMessage(_outcome('verified', newlyVerified: true)),
      AppStrings.reportSentNewlyVerified,
    );
    expect(
      reportOutcomeMessage(_outcome('verified')),
      AppStrings.reportSentVerified,
    );
    expect(reportOutcomeMessage(_outcome('safe')), AppStrings.reportSentSafe);
    expect(
      reportOutcomeMessage(_outcome('pending')),
      AppStrings.reportSentPending,
    );
  });

  test('campaignStatusExplanation', () {
    expect(
      campaignStatusExplanation(CampaignStatus.pending, null),
      AppStrings.campaignPendingExplanation,
    );
    expect(
      campaignStatusExplanation(CampaignStatus.verified, 'analyst'),
      AppStrings.campaignAnalystVerifiedExplanation,
    );
    expect(
      campaignStatusExplanation(CampaignStatus.verified, 'community'),
      AppStrings.campaignCommunityVerifiedExplanation,
    );
    expect(
      campaignStatusExplanation(CampaignStatus.safe, 'analyst'),
      AppStrings.campaignSafeExplanation,
    );
  });
}
