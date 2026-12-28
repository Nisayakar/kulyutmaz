import 'package:kulyutmaz/models/game_deck.dart';
import 'package:kulyutmaz/models/game_fake_domain.dart';

import 'test_rule_set.dart';

/// `013_game.sql`'deki ilk 6 sahte adres.
List<GameFakeDomain> buildTestFakes() {
  var id = 0;
  GameFakeDomain fake(
    String domain,
    String trick,
    String reason,
    int brandId,
  ) => GameFakeDomain(
    id: ++id,
    domain: domain,
    trick: trick,
    reason: reason,
    brandId: brandId,
    isActive: true,
  );

  return [
    fake(
      'turkiye-gov.tr',
      '-gov.tr',
      'Resmi adreste tire yok. Doğrusu turkiye.gov.tr.',
      1,
    ),
    fake(
      'edevlet-odeme.com',
      'edevlet-odeme.com',
      'Devlet kurumlarının adresleri her zaman .gov.tr ile biter.',
      1,
    ),
    fake(
      'turkiye.gov.tr.iade-al.com',
      '.iade-al.com',
      'Adresin asıl sahibi en sondaki kısımdır: iade-al.com.',
      1,
    ),
    fake(
      'ptt-kargo-takip.com',
      '-kargo-takip.com',
      "PTT'nin adresi ptt.gov.tr ile biter.",
      2,
    ),
    fake(
      'pttgov.tr',
      'pttgov',
      'Aradaki nokta kaldırılmış. Doğrusu ptt.gov.tr.',
      2,
    ),
    fake('yurticikarqo.com', 'q', '"g" harfinin yerine "q" yazılmış.', 3),
  ];
}

GameDeck buildTestGameDeck() =>
    GameDeck.from(buildTestRuleSet(), buildTestFakes());
