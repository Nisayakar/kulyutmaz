import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/models/verified_match.dart';
import 'package:kulyutmaz/screens/feed/feed_messages.dart';

VerifiedMatch _match(String? by, int count) =>
    VerifiedMatch(id: 'c', verifiedBy: by, uniqueReporterCount: count);

void main() {
  test('feedVerifiedByLabel', () {
    expect(feedVerifiedByLabel('analyst'), 'Analist');
    expect(feedVerifiedByLabel('community'), 'Topluluk');
    expect(feedVerifiedByLabel(null), 'Topluluk');
  });

  test('feedVerificationText', () {
    expect(
      feedVerificationText('analyst', 1),
      'Bir analist tarafından dolandırıcılık olarak doğrulandı.',
    );
    expect(
      feedVerificationText('community', 3),
      '3 farklı kullanıcının ihbarıyla doğrulandı.',
    );
    expect(
      feedVerificationText(null, 3),
      '3 farklı kullanıcının ihbarıyla doğrulandı.',
    );
  });

  test('verifiedMatchSubtitle', () {
    expect(
      verifiedMatchSubtitle(_match('analyst', 1)),
      'Bir analist doğruladı · Ayrıntıları gör',
    );
    expect(
      verifiedMatchSubtitle(_match('community', 3)),
      '3 kişi ihbar etti · Ayrıntıları gör',
    );
    expect(
      verifiedMatchSubtitle(_match(null, 3)),
      '3 kişi ihbar etti · Ayrıntıları gör',
    );
  });

  test('recentVerifiedSubtitle', () {
    expect(recentVerifiedSubtitle(2), 'Son 7 günde 2 yeni kampanya');
    expect(
      recentVerifiedSubtitle(0),
      'Topluluğun doğruladığı mesajları incele',
    );
  });
}
