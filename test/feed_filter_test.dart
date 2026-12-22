import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/models/analysis_record.dart';
import 'package:kulyutmaz/models/analysis_source.dart';
import 'package:kulyutmaz/models/feed_filter.dart';
import 'package:kulyutmaz/models/feed_sort.dart';
import 'package:kulyutmaz/services/detection_engine.dart';
import 'package:kulyutmaz/services/feed_params.dart';
import 'package:kulyutmaz/services/report_draft.dart';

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
  group('normalizeQuery', () {
    test('kısa metin null', () {
      expect(FeedFilter.normalizeQuery(''), isNull);
      expect(FeedFilter.normalizeQuery(' a '), isNull);
    });

    test('sadeleştirme', () {
      expect(FeedFilter.normalizeQuery('  HGS '), 'hgs');
      expect(FeedFilter.normalizeQuery('İş Bankası'), 'is bankasi');
      expect(FeedFilter.normalizeQuery('Ceza  ve   Borç'), 'ceza ve borc');
    });

    test('100 karakterde kesilir', () {
      expect(FeedFilter.normalizeQuery('a' * 150), 'a' * 100);
    });
  });

  group('FeedFilter', () {
    test('isFiltered', () {
      expect(FeedFilter.initial.isFiltered, isFalse);
      expect(FeedFilter.initial.withSort(FeedSort.popular).isFiltered, isFalse);
      expect(FeedFilter.initial.withQuery('hgs').isFiltered, isTrue);
      expect(FeedFilter.initial.withCategory(1).isFiltered, isTrue);
      expect(FeedFilter.initial.withDays(7).isFiltered, isTrue);
    });

    test('null ile alan temizlenir', () {
      final filter = FeedFilter.initial.withCategory(1).withDays(30);
      expect(filter.withCategory(null).categoryId, isNull);
      expect(filter.withCategory(null).days, 30);
      expect(filter.withDays(null).days, isNull);
      expect(filter.withDays(null).categoryId, 1);
    });

    test('eşitlik', () {
      final a = FeedFilter.initial.withQuery('hgs').withCategory(2);
      final b = FeedFilter.initial.withCategory(2).withQuery('HGS');
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a == a.withSort(FeedSort.popular), isFalse);
      expect(FeedFilter.initial.withQuery('a'), FeedFilter.initial);
    });
  });

  group('buildFeedParams', () {
    test('başlangıç filtresi', () {
      expect(buildFeedParams(FeedFilter.initial, offset: 0), {
        'p_query': null,
        'p_category_id': null,
        'p_days': null,
        'p_sort': 'recent',
        'p_limit': 20,
        'p_offset': 0,
      });
    });

    test('dolu filtre', () {
      final filter = FeedFilter.initial
          .withQuery('hgs')
          .withCategory(1)
          .withDays(30)
          .withSort(FeedSort.popular);
      expect(buildFeedParams(filter, offset: 40), {
        'p_query': 'hgs',
        'p_category_id': 1,
        'p_days': 30,
        'p_sort': 'popular',
        'p_limit': 20,
        'p_offset': 40,
      });
    });
  });

  group('recordFingerprint', () {
    test('1. mesaj', () {
      expect(
        recordFingerprint(_record(detectionTestSet[0].message)),
        '80a8cf7926105306191b72b3983bc809b76ff5476d519af7894f6ce7ffed863f',
      );
    });

    test('4. mesaj buildReportDraft ile aynı', () {
      final record = _record(detectionTestSet[3].message);
      expect(
        recordFingerprint(record),
        buildReportDraft(record).params['p_fingerprint_hash'],
      );
    });
  });
}
