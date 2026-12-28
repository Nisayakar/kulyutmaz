import '../core/constants/game_constants.dart';
import 'game_fake_domain.dart';
import 'rule_set.dart';

/// Oyunda düşebilecek adresler.
class GameDeck {
  const GameDeck({
    required this.realDomains,
    required this.brandOfReal,
    required this.fakes,
  });

  /// Kural seti pasif markaları içermez ama alan adlarının tümünü tutar;
  /// yalnızca setteki markaların adresleri gerçek adres olarak alınır.
  factory GameDeck.from(RuleSet ruleSet, List<GameFakeDomain> fakes) {
    final brandNames = {
      for (final brand in ruleSet.brands)
        if (brand.isActive) brand.id: brand.name,
    };
    final brandOfReal = {
      for (final domain in ruleSet.domains)
        if (brandNames.containsKey(domain.brandId))
          domain.domain: brandNames[domain.brandId]!,
    };
    return GameDeck(
      realDomains: brandOfReal.keys.toList(),
      brandOfReal: brandOfReal,
      fakes: fakes,
    );
  }

  final List<String> realDomains;

  /// Alan adı → marka adı.
  final Map<String, String> brandOfReal;
  final List<GameFakeDomain> fakes;

  bool get isPlayable =>
      realDomains.length >= GameConstants.minRealDomains &&
      fakes.length >= GameConstants.minFakeDomains;
}
