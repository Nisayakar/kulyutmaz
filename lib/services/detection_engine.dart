import '../core/constants/risk_constants.dart';
import '../core/constants/rule_codes.dart';
import '../core/utils/link_extractor.dart';
import '../core/utils/text_normalizer.dart';
import '../models/analysis_result.dart';
import '../models/brand.dart';
import '../models/brand_domain.dart';
import '../models/detection_rule.dart';
import '../models/risk_level.dart';
import '../models/rule_hit.dart';
import '../models/rule_set.dart';

/// Kural tabanlı, deterministik tespit motoru. Mesajı hiçbir yere yazmaz.
class DetectionEngine {
  const DetectionEngine();

  static final _hostSeparators = RegExp(r'[.-]');
  static final _keywordSeparators = RegExp(r'[ .-]');

  AnalysisResult analyze(String text, RuleSet ruleSet) {
    final folded = foldText(text);

    final rules = <String, DetectionRule>{};
    for (final rule in ruleSet.rules) {
      if (rule.isActive) rules.putIfAbsent(rule.code, () => rule);
    }
    final brands = [
      for (final brand in ruleSet.brands)
        if (brand.isActive) brand,
    ];
    final links = extractLinks(
      text,
      extraTlds: _parameterList(rules[RuleCodes.suspiciousTld], 'tlds').toSet(),
    );

    final hits = <RuleHit>[];
    void addHit(String code, String? evidence) {
      final rule = rules[code];
      if (rule == null || evidence == null) return;
      hits.add(
        RuleHit(
          ruleId: rule.id,
          code: rule.code,
          name: rule.name,
          description: rule.description,
          points: rule.weight,
          evidence: evidence,
        ),
      );
    }

    final unofficialLinks = [
      for (final link in links)
        if (_officialDomain(link, ruleSet.domains) == null) link,
    ];

    // Marka tespiti kuralların etkin olup olmamasından bağımsızdır.
    final lookalike = _findLookalike(unofficialLinks, brands);
    final textBrand = _findTextBrand(folded, brands);

    addHit(RuleCodes.lookalikeDomain, lookalike?.host);

    final lookalikeHit = hits.isNotEmpty;
    if (!lookalikeHit && unofficialLinks.isNotEmpty) {
      addHit(RuleCodes.brandLinkMismatch, textBrand?.name);
    }

    addHit(
      RuleCodes.paymentOrInfoRequest,
      _firstKeyword(folded, rules[RuleCodes.paymentOrInfoRequest]),
    );
    addHit(
      RuleCodes.urlShortener,
      _findShortener(links, rules[RuleCodes.urlShortener]),
    );
    addHit(
      RuleCodes.suspiciousTld,
      _findSuspiciousTld(links, rules[RuleCodes.suspiciousTld]),
    );
    for (final code in [
      RuleCodes.prizeBait,
      RuleCodes.urgency,
      RuleCodes.threat,
    ]) {
      addHit(code, _firstKeyword(folded, rules[code]));
    }
    addHit(
      RuleCodes.insecureLink,
      links.where((link) => link.isHttp || link.isIp).firstOrNull?.host,
    );
    if (links.isNotEmpty && unofficialLinks.isEmpty) {
      addHit(RuleCodes.officialDomain, links.first.host);
    }

    hits.sort((a, b) {
      final byPoints = b.points.compareTo(a.points);
      return byPoints != 0 ? byPoints : a.ruleId.compareTo(b.ruleId);
    });
    final score = hits
        .fold(0, (total, hit) => total + hit.points)
        .clamp(minRiskScore, maxRiskScore);
    final brand =
        lookalike?.brand ??
        textBrand ??
        _findOfficialBrand(links, ruleSet.domains, brands);

    return AnalysisResult(
      score: score,
      level: RiskLevel.fromScore(score),
      hits: hits,
      linkHosts: {for (final link in links) link.host}.toList(),
      brandId: brand?.id,
      categoryId: brand?.categoryId,
      ruleSetVersion: ruleSet.version,
    );
  }

  List<String> _parameterList(DetectionRule? rule, String key) {
    final value = rule?.parameters[key];
    return value is List ? value.whereType<String>().toList() : const [];
  }

  String? _firstKeyword(String folded, DetectionRule? rule) => _parameterList(
    rule,
    'keywords',
  ).where((keyword) => containsKeyword(folded, keyword)).firstOrNull;

  bool _isSameOrSubdomain(String host, String domain) =>
      host == domain || host.endsWith('.$domain');

  /// Link resmi bir alan adına aitse o kaydı, değilse `null` döndürür.
  BrandDomain? _officialDomain(ExtractedLink link, List<BrandDomain> domains) {
    if (link.isIp) return null;
    return domains
        .where((entry) => _isSameOrSubdomain(link.host, entry.domain))
        .firstOrNull;
  }

  ({String host, Brand brand})? _findLookalike(
    List<ExtractedLink> unofficialLinks,
    List<Brand> brands,
  ) {
    for (final link in unofficialLinks) {
      if (link.isIp) continue;
      for (final brand in brands) {
        if (_hostCarriesBrand(link.host, brand)) {
          return (host: link.host, brand: brand);
        }
      }
    }
    return null;
  }

  /// Anahtar kelime, alan adının bir parçasının başından başlamalıdır.
  bool _hostCarriesBrand(String host, Brand brand) {
    final parts = host.split(_hostSeparators);
    final joined = parts.join();
    return brand.keywords.any((keyword) {
      final needle = foldText(keyword).replaceAll(_keywordSeparators, '');
      if (needle.length < 3) return false;
      var start = 0;
      for (final part in parts) {
        if (joined.startsWith(needle, start)) return true;
        start += part.length;
      }
      return false;
    });
  }

  Brand? _findTextBrand(String folded, List<Brand> brands) => brands
      .where(
        (brand) =>
            brand.keywords.any((keyword) => containsKeyword(folded, keyword)),
      )
      .firstOrNull;

  Brand? _findOfficialBrand(
    List<ExtractedLink> links,
    List<BrandDomain> domains,
    List<Brand> brands,
  ) {
    for (final link in links) {
      final domain = _officialDomain(link, domains);
      if (domain != null) {
        return brands.where((brand) => brand.id == domain.brandId).firstOrNull;
      }
    }
    return null;
  }

  String? _findShortener(List<ExtractedLink> links, DetectionRule? rule) {
    final domains = _parameterList(rule, 'domains');
    return links
        .where(
          (link) =>
              domains.any((domain) => _isSameOrSubdomain(link.host, domain)),
        )
        .firstOrNull
        ?.host;
  }

  String? _findSuspiciousTld(List<ExtractedLink> links, DetectionRule? rule) {
    final tlds = _parameterList(rule, 'tlds');
    for (final link in links) {
      if (link.isIp) continue;
      final tld = link.host.split('.').last;
      if (tlds.contains(tld)) return '.$tld';
    }
    return null;
  }
}
