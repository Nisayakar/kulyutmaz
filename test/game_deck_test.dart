import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/models/brand.dart';
import 'package:kulyutmaz/models/game_deck.dart';
import 'package:kulyutmaz/models/rule_set.dart';

import 'helpers/test_game_deck.dart';
import 'helpers/test_rule_set.dart';

void main() {
  test('kural setinden gerçek adresler ve marka adları çıkarılır', () {
    final ruleSet = buildTestRuleSet();
    final deck = buildTestGameDeck();

    expect(deck.realDomains, hasLength(ruleSet.domains.length));
    expect(deck.brandOfReal['ptt.gov.tr'], 'PTT');
    expect(deck.isPlayable, isTrue);
  });

  test('sette olmayan markanın adresi gerçek adres sayılmaz', () {
    final full = buildTestRuleSet();
    final deck = GameDeck.from(
      RuleSet(
        version: full.version,
        rules: full.rules,
        brands: <Brand>[
          for (final brand in full.brands)
            if (brand.name != 'PTT') brand,
        ],
        domains: full.domains,
        fetchedAt: full.fetchedAt,
      ),
      buildTestFakes(),
    );

    expect(deck.realDomains, isNot(contains('ptt.gov.tr')));
    expect(deck.brandOfReal, isNot(contains('ptt.gov.tr')));
  });

  test('3 adresten azıyla oynanamaz', () {
    final full = buildTestGameDeck();
    final fewFakes = GameDeck(
      realDomains: full.realDomains,
      brandOfReal: full.brandOfReal,
      fakes: full.fakes.take(2).toList(),
    );
    final fewReals = GameDeck(
      realDomains: full.realDomains.take(2).toList(),
      brandOfReal: full.brandOfReal,
      fakes: full.fakes,
    );

    expect(fewFakes.isPlayable, isFalse);
    expect(fewReals.isPlayable, isFalse);
  });
}
