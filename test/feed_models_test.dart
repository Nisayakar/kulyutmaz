import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/models/feed_campaign.dart';
import 'package:kulyutmaz/models/feed_campaign_detail.dart';
import 'package:kulyutmaz/models/feed_category.dart';
import 'package:kulyutmaz/models/feed_sort.dart';
import 'package:kulyutmaz/models/risk_level.dart';
import 'package:kulyutmaz/models/verified_match.dart';

Map<String, dynamic> _campaign({Object? score = 90, bool nulls = false}) => {
  'id': 'c1',
  'primary_domain': nulls ? null : 'ptt-kargo-takip.xyz',
  'brand_name': nulls ? null : 'PTT',
  'category_id': nulls ? null : 1,
  'category_name': nulls ? null : 'Kargo',
  'verified_by': 'community',
  'unique_reporter_count': 3,
  'avg_risk_score': score,
  'last_seen_at': '2026-12-20T10:30:00+00:00',
  'verified_at': nulls ? null : '2026-12-20T11:00:00+00:00',
  'sample_text': nulls ? null : 'Sayın [İSİM]',
};

Map<String, dynamic> _detail({
  Object? rules = const [
    {'name': 'a', 'description': 'A', 'points': 10},
    {'name': 'b', 'description': 'B', 'points': 40},
    {'name': 'c', 'description': 'C', 'points': 15},
  ],
  Object? domains = const ['kgm.gov.tr'],
  String? sample = 'metin',
}) => {
  ..._campaign(),
  'report_count': 5,
  'first_seen_at': '2026-12-18T08:00:00+00:00',
  'sample_text': sample,
  'rules': rules,
  'official_domains': domains,
};

void main() {
  test('FeedSort', () {
    expect(FeedSort.recent.code, 'recent');
    expect(FeedSort.recent.label, 'En yeni');
    expect(FeedSort.popular.code, 'popular');
    expect(FeedSort.popular.label, 'En çok ihbar edilen');
  });

  group('FeedCampaign.fromJson', () {
    test('tüm alanlar dolu', () {
      final campaign = FeedCampaign.fromJson(_campaign());
      expect(campaign.id, 'c1');
      expect(campaign.primaryDomain, 'ptt-kargo-takip.xyz');
      expect(campaign.brandName, 'PTT');
      expect(campaign.categoryId, 1);
      expect(campaign.categoryName, 'Kargo');
      expect(campaign.verifiedBy, 'community');
      expect(campaign.uniqueReporterCount, 3);
      expect(campaign.verifiedAt, isNotNull);
      expect(campaign.sampleText, 'Sayın [İSİM]');
      expect(campaign.score, 90);
      expect(campaign.level, RiskLevel.high);
    });

    test('avg_risk_score metin gelirse', () {
      final campaign = FeedCampaign.fromJson(_campaign(score: '45.50'));
      expect(campaign.avgRiskScore, 45.5);
      expect(campaign.score, 46);
      expect(campaign.level, RiskLevel.medium);
    });

    test('boş alanlar', () {
      final campaign = FeedCampaign.fromJson(_campaign(nulls: true));
      expect(campaign.primaryDomain, isNull);
      expect(campaign.brandName, isNull);
      expect(campaign.categoryId, isNull);
      expect(campaign.categoryName, isNull);
      expect(campaign.verifiedAt, isNull);
      expect(campaign.sampleText, isNull);
    });
  });

  group('FeedCampaignDetail.fromJson', () {
    test('kurallar puana göre büyükten küçüğe, resmi alan adları', () {
      final detail = FeedCampaignDetail.fromJson(_detail());
      expect(detail.rules.map((r) => r.points), [40, 15, 10]);
      expect(detail.rules.first.name, 'b');
      expect(detail.rules.first.description, 'B');
      expect(detail.officialDomains, ['kgm.gov.tr']);
      expect(detail.reportCount, 5);
      expect(detail.firstSeenAt, isNotNull);
      expect(detail.score, 90);
      expect(detail.level, RiskLevel.high);
    });

    test('rules ve official_domains boş liste', () {
      final detail = FeedCampaignDetail.fromJson(
        _detail(rules: <Object>[], domains: <Object>[]),
      );
      expect(detail.rules, isEmpty);
      expect(detail.officialDomains, isEmpty);
    });

    test('rules ve official_domains null', () {
      final detail = FeedCampaignDetail.fromJson(
        _detail(rules: null, domains: null),
      );
      expect(detail.rules, isEmpty);
      expect(detail.officialDomains, isEmpty);
    });

    test('sample_text null', () {
      expect(
        FeedCampaignDetail.fromJson(_detail(sample: null)).sampleText,
        isNull,
      );
    });
  });

  test('FeedCategory.fromJson', () {
    final category = FeedCategory.fromJson({'id': 2, 'name': 'Banka'});
    expect(category.id, 2);
    expect(category.name, 'Banka');
  });

  test('VerifiedMatch.fromJson', () {
    final match = VerifiedMatch.fromJson({
      'id': 'c1',
      'verified_by': 'analyst',
      'unique_reporter_count': 1,
    });
    expect(match.id, 'c1');
    expect(match.verifiedBy, 'analyst');
    expect(match.uniqueReporterCount, 1);

    final unknown = VerifiedMatch.fromJson({
      'id': 'c2',
      'verified_by': null,
      'unique_reporter_count': 3,
    });
    expect(unknown.verifiedBy, isNull);
  });
}
