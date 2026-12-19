import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/core/constants/rule_codes.dart';
import 'package:kulyutmaz/models/analysis_result.dart';
import 'package:kulyutmaz/models/detection_rule.dart';
import 'package:kulyutmaz/models/risk_level.dart';
import 'package:kulyutmaz/models/rule_set.dart';
import 'package:kulyutmaz/services/detection_engine.dart';

import 'fixtures/detection_test_set.dart';
import 'helpers/test_rule_set.dart';

const _engine = DetectionEngine();

AnalysisResult _analyze(String text, [RuleSet? ruleSet]) =>
    _engine.analyze(text, ruleSet ?? buildTestRuleSet());

List<String> _codes(AnalysisResult result) => [
  for (final hit in result.hits) hit.code,
];

String _evidence(AnalysisResult result, String code) =>
    result.hits.singleWhere((hit) => hit.code == code).evidence;

/// [code] kodlu kuralı değiştirilmiş bir kural seti döndürür.
RuleSet _withRule(
  String code, {
  int? weight,
  bool? isActive,
  Map<String, dynamic>? parameters,
}) {
  final base = buildTestRuleSet();
  return _copy(base, [
    for (final rule in base.rules)
      if (rule.code != code)
        rule
      else
        DetectionRule(
          id: rule.id,
          code: rule.code,
          name: rule.name,
          description: rule.description,
          weight: weight ?? rule.weight,
          parameters: parameters ?? rule.parameters,
          isActive: isActive ?? rule.isActive,
        ),
  ]);
}

RuleSet _copy(RuleSet base, List<DetectionRule> rules) => RuleSet(
  version: base.version,
  rules: rules,
  brands: base.brands,
  domains: base.domains,
  fetchedAt: base.fetchedAt,
);

void main() {
  final firstMessage = detectionTestSet[0].message;

  group('test seti', () {
    for (final (index, item) in detectionTestSet.indexed) {
      test('mesaj ${index + 1}', () {
        final result = _analyze(item.message);
        expect(_codes(result), item.codes);
        expect(result.score, item.score);
        expect(result.level, item.level);
      });
    }

    test('27 mesaj içerir', () {
      expect(detectionTestSet, hasLength(27));
    });
  });

  group('ek senaryolar', () {
    test('boş metin ve yalnızca boşluk', () {
      for (final text in ['', '   ']) {
        final result = _analyze(text);
        expect(result.score, 0);
        expect(result.level, RiskLevel.low);
        expect(result.hits, isEmpty);
        expect(result.linkHosts, isEmpty);
      }
    });

    test('puan 100 ile sınırlanır', () {
      final result = _analyze(
        'Garanti hesabınız askıya alındı, hemen kart bilgilerinizi girin ve '
        'hediyenizi alın: http://garanti-odul.xyz',
      );
      expect(result.hits.fold(0, (total, hit) => total + hit.points), 115);
      expect(result.score, 100);
      expect(result.level, RiskLevel.high);
    });

    test('etkin olmayan kural uygulanmaz', () {
      final result = _analyze(
        firstMessage,
        _withRule(RuleCodes.urgency, isActive: false),
      );
      expect(result.score, 80);
      expect(_codes(result), isNot(contains(RuleCodes.urgency)));
    });

    test('puan kural setinden okunur', () {
      final result = _analyze(
        firstMessage,
        _withRule(RuleCodes.lookalikeDomain, weight: 20),
      );
      expect(result.score, 70);
    });

    test('bilinmeyen kodlu kural sonucu değiştirmez', () {
      final base = buildTestRuleSet();
      final ruleSet = _copy(base, [
        ...base.rules,
        const DetectionRule(
          id: 99,
          code: 'unknown_rule',
          name: 'Bilinmeyen',
          description: 'Bilinmeyen',
          weight: 50,
          parameters: {},
          isActive: true,
        ),
      ]);
      final result = _analyze(firstMessage, ruleSet);
      expect(result.score, 90);
      expect(_codes(result), detectionTestSet[0].codes);
    });

    test('boş anahtar kelime listesinde kural tetiklenmez', () {
      final result = _analyze(
        detectionTestSet[8].message,
        _withRule(RuleCodes.threat, parameters: {'keywords': <String>[]}),
      );
      expect(result.score, 35);
      expect(_codes(result), isNot(contains(RuleCodes.threat)));
    });

    test('aynı mesaj aynı sonucu verir', () {
      final first = _analyze(firstMessage);
      final second = _analyze(firstMessage);
      expect(second.score, first.score);
      expect(second.level, first.level);
      expect(_codes(second), _codes(first));
      expect(
        [for (final hit in second.hits) hit.evidence],
        [for (final hit in first.hits) hit.evidence],
      );
    });

    test('1. mesajın marka, kategori, link ve kanıt bilgisi', () {
      final result = _analyze(firstMessage);
      expect(result.brandId, 2);
      expect(result.categoryId, 1);
      expect(result.linkHosts, ['ptt-kargo-takip.xyz']);
      expect(
        _evidence(result, RuleCodes.lookalikeDomain),
        'ptt-kargo-takip.xyz',
      );
    });

    test('5. mesajın markası ve kanıtı', () {
      final result = _analyze(detectionTestSet[4].message);
      expect(result.brandId, 13);
      expect(_evidence(result, RuleCodes.brandLinkMismatch), 'Trendyol');
    });

    test('markasız mesajda brandId ve categoryId null', () {
      final result = _analyze(detectionTestSet[23].message);
      expect(result.brandId, isNull);
      expect(result.categoryId, isNull);
    });

    test('ruleSetVersion kural setinin sürümüdür', () {
      expect(_analyze(firstMessage).ruleSetVersion, 2);
    });
  });
}
