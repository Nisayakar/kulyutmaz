import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/core/constants/app_strings.dart';
import 'package:kulyutmaz/models/appeal_status.dart';
import 'package:kulyutmaz/models/campaign_detail.dart';
import 'package:kulyutmaz/models/campaign_status.dart';
import 'package:kulyutmaz/models/domain_suggestion.dart';
import 'package:kulyutmaz/models/my_appeal.dart';
import 'package:kulyutmaz/models/queue_campaign.dart';
import 'package:kulyutmaz/models/risk_level.dart';
import 'package:kulyutmaz/models/staff_appeal.dart';
import 'package:kulyutmaz/models/suggestion_status.dart';
import 'package:kulyutmaz/screens/report/report_messages.dart';

import 'fixtures/demo_messages.dart';

Map<String, dynamic> _queueRow({
  Object avg = 82.5,
  List<dynamic>? reports,
  Map<String, dynamic>? brand,
}) => {
  'id': 'c1',
  'status': 'pending',
  'primary_domain': 'ptt-kargo-takip.xyz',
  'unique_reporter_count': 2,
  'avg_risk_score': avg,
  'last_seen_at': '2026-12-20T10:30:00+00:00',
  'brand': brand,
  'reports': reports ?? [],
};

Map<String, dynamic> _appealRow({
  Map<String, dynamic>? campaign,
  String? text,
}) => {
  'id': 'a1',
  'created_at': '2026-12-20T10:30:00+00:00',
  'masked_text': text ?? demoAppeal,
  'risk_score': 45,
  'reason': 'Okulumdan geldi',
  'status': 'open',
  'resolution_note': null,
  'campaign': campaign,
};

void main() {
  test('AppealStatus.fromCode', () {
    for (final status in AppealStatus.values) {
      expect(AppealStatus.fromCode(status.code), status);
    }
    expect(AppealStatus.fromCode('x'), AppealStatus.open);
    expect(AppealStatus.fromCode(null), AppealStatus.open);
    expect(AppealStatus.accepted.label, 'Kabul edildi');
  });

  test('SuggestionStatus.fromCode', () {
    for (final status in SuggestionStatus.values) {
      expect(SuggestionStatus.fromCode(status.code), status);
    }
    expect(SuggestionStatus.fromCode('x'), SuggestionStatus.pending);
    expect(SuggestionStatus.fromCode(null), SuggestionStatus.pending);
  });

  test('MyAppeal.fromJson', () {
    final appeal = MyAppeal.fromJson({
      'id': 'a1',
      'created_at': '2026-12-20T10:30:00+00:00',
      'masked_text': 'metin',
      'risk_score': 45,
      'reason': 'neden',
      'status': 'accepted',
      'resolution_note': 'Not',
      'resolved_at': '2026-12-21T09:00:00+00:00',
    });
    expect(appeal.riskLevel, RiskLevel.medium);
    expect(appeal.status, AppealStatus.accepted);
    expect(appeal.resolutionNote, 'Not');
    expect(appeal.resolvedAt, DateTime.utc(2026, 12, 21, 9));

    final open = MyAppeal.fromJson({
      'id': 'a2',
      'created_at': '2026-12-20T10:30:00+00:00',
      'masked_text': 'metin',
      'risk_score': 80,
      'reason': 'neden',
      'status': 'open',
      'resolution_note': null,
      'resolved_at': null,
    });
    expect(open.riskLevel, RiskLevel.high);
    expect(open.resolutionNote, isNull);
    expect(open.resolvedAt, isNull);
  });

  test('QueueCampaign.fromJson', () {
    final campaign = QueueCampaign.fromJson(
      _queueRow(
        reports: [
          {'masked_text': 'en son', 'created_at': '2026-12-20T10:30:00+00:00'},
        ],
        brand: {'name': 'PTT'},
      ),
    );
    expect(campaign.avgRiskScore, 82.5);
    expect(campaign.sampleText, 'en son');
    expect(campaign.brandName, 'PTT');
    expect(campaign.status, CampaignStatus.pending);

    // numeric kolon metin olarak gelebilir; ihbar ve marka yoksa alanlar null.
    final bare = QueueCampaign.fromJson(_queueRow(avg: '82.50'));
    expect(bare.avgRiskScore, 82.5);
    expect(bare.sampleText, isNull);
    expect(bare.brandName, isNull);
  });

  test('CampaignDetail.fromJson', () {
    final detail = CampaignDetail.fromJson({
      ..._queueRow(avg: '75.00', brand: {'name': 'PTT'}),
      'verified_by': 'analyst',
      'report_count': 3,
      'first_seen_at': '2026-12-19T10:30:00+00:00',
      'category': {'name': 'Kargo'},
      'reports': [
        {
          'masked_text': 'metin',
          'risk_score': 90,
          'risk_level': 'high',
          'created_at': '2026-12-20T10:30:00+00:00',
          'report_rule_hits': [
            {
              'points': 10,
              'rule': {'name': 'Aciliyet'},
            },
            {
              'points': 40,
              'rule': {'name': 'Taklit alan adı'},
            },
          ],
        },
      ],
      'analyst_reviews': [
        {
          'decision': 'scam',
          'note': null,
          'created_at': '2026-12-20T11:00:00+00:00',
        },
      ],
    });
    expect(detail.avgRiskScore, 75);
    expect(detail.categoryName, 'Kargo');
    expect(detail.reportCount, 3);
    expect(detail.verifiedBy, 'analyst');
    expect(detail.reports.single.riskLevel, RiskLevel.high);
    expect(
      [for (final rule in detail.reports.single.rules) rule.name],
      ['Taklit alan adı', 'Aciliyet'],
    );
    expect(detail.reviews.single.decision, 'scam');
    expect(detail.reviews.single.note, isNull);
  });

  test('StaffAppeal.fromJson', () {
    final linked = StaffAppeal.fromJson(
      _appealRow(
        campaign: {
          'id': 'c1',
          'status': 'verified',
          'primary_domain': 'ornek.com',
          'brand': {'name': 'PTT'},
        },
      ),
    );
    expect(linked.campaignId, 'c1');
    expect(linked.campaignStatus, CampaignStatus.verified);
    expect(linked.campaignBrandName, 'PTT');
    expect(linked.riskLevel, RiskLevel.medium);

    final unlinked = StaffAppeal.fromJson(_appealRow());
    expect(unlinked.campaignId, isNull);
    expect(unlinked.campaignStatus, isNull);
    expect(unlinked.campaignDomain, isNull);
  });

  test('StaffAppeal.suggestedDomain', () {
    final withCampaign = StaffAppeal.fromJson(
      _appealRow(
        campaign: {
          'id': 'c1',
          'status': 'pending',
          'primary_domain': 'ornek.com',
          'brand': null,
        },
      ),
    );
    expect(withCampaign.suggestedDomain, 'ornek.com');
    expect(
      StaffAppeal.fromJson(_appealRow()).suggestedDomain,
      'obs.inonu.edu.tr',
    );
    expect(
      StaffAppeal.fromJson(_appealRow(text: 'Linksiz mesaj')).suggestedDomain,
      isNull,
    );
  });

  test('DomainSuggestion.fromJson', () {
    final suggestion = DomainSuggestion.fromJson({
      'id': 's1',
      'domain': 'obs.inonu.edu.tr',
      'status': 'approved',
      'created_at': '2026-12-20T10:30:00+00:00',
      'reviewed_at': '2026-12-21T10:30:00+00:00',
      'brand': {'name': 'PTT'},
    });
    expect(suggestion.status, SuggestionStatus.approved);
    expect(suggestion.brandName, 'PTT');
    expect(suggestion.reviewedAt, isNotNull);

    final pending = DomainSuggestion.fromJson({
      'id': 's2',
      'domain': 'ornek.com',
      'status': 'pending',
      'created_at': '2026-12-20T10:30:00+00:00',
      'reviewed_at': null,
      'brand': null,
    });
    expect(pending.brandName, isNull);
    expect(pending.reviewedAt, isNull);
  });

  test('appealStatusExplanation', () {
    expect(
      appealStatusExplanation(AppealStatus.open),
      AppStrings.appealOpenExplanation,
    );
    expect(
      appealStatusExplanation(AppealStatus.accepted),
      'İtirazın kabul edildi: mesaj güvenli bulundu.',
    );
    expect(
      appealStatusExplanation(AppealStatus.rejected),
      'İtirazın reddedildi: mesaj dolandırıcılık işaretleri taşıyor. Linke tıklama ve bilgi verme.',
    );
  });
}
