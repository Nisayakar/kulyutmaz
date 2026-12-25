import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:kulyutmaz/core/utils/date_formatter.dart';
import 'package:kulyutmaz/models/family_invite.dart';
import 'package:kulyutmaz/models/family_person.dart';
import 'package:kulyutmaz/models/send_alert_result.dart';
import 'package:kulyutmaz/services/family_format.dart';

FamilyPerson _person(String name) => FamilyPerson(
  linkId: 'l',
  personId: 'p',
  fullName: name,
  linkedAt: DateTime(2026, 12, 25),
);

void main() {
  setUpAll(() => initializeDateFormatting('tr_TR'));

  final invite = FamilyInvite(
    id: 'i1',
    code: 'ABCD2345',
    expiresAt: DateTime(2027, 1, 1, 12),
    createdAt: DateTime(2026, 12, 25, 12),
  );

  test('normalizeInviteCode', () {
    expect(normalizeInviteCode(' abcd-2345 '), 'ABCD2345');
    expect(normalizeInviteCode('AB CD 23 45'), 'ABCD2345');
    expect(normalizeInviteCode('xyzw9876'), 'XYZW9876');
    expect(normalizeInviteCode(''), '');
  });

  test('extractInviteCode', () {
    final shared = inviteShareText(invite);
    expect(extractInviteCode(shared), invite.code);
    // Tek satırlık alan, yapıştırılan metindeki satır sonlarını siler.
    expect(extractInviteCode(shared.replaceAll('\n', '')), invite.code);
    expect(extractInviteCode('*KZLGFU4F*'), 'KZLGFU4F');
    expect(extractInviteCode('abcd-2345'), 'ABCD2345');
    expect(extractInviteCode('Kod: WEF47XY9.'), 'WEF47XY9');
    expect(extractInviteCode('WEF47XY9X'), 'WEF47XY9X');
  });

  test('normalizeFamilyNote', () {
    expect(normalizeFamilyNote('  Dikkat et  '), 'Dikkat et');
    expect(normalizeFamilyNote('   '), isNull);
  });

  test('inviteShareText kodu ayrı satırda, tarihle birlikte verir', () {
    final text = inviteShareText(invite);
    expect(text.split('\n')[1], '*ABCD2345*');
    expect(text, contains('ABCD2345'));
    expect(text, contains(formatDateTime(invite.expiresAt)));
  });

  test('inviteExpiryText', () {
    expect(
      inviteExpiryText(invite, DateTime(2026, 12, 26)),
      'Son geçerlilik: ${formatDateTime(invite.expiresAt)}',
    );
    expect(inviteExpiryText(invite, DateTime(2027, 1, 2)), 'Süresi doldu');
  });

  test('sendAlertResultMessage', () {
    String message(int sent, int skipped) =>
        sendAlertResultMessage(SendAlertResult(sent: sent, skipped: skipped));
    expect(message(1, 0), 'Uyarı 1 kişiye gönderildi.');
    expect(
      message(2, 1),
      'Uyarı 2 kişiye gönderildi. 1 kişi bu kampanya için zaten uyarılmıştı.',
    );
    expect(
      message(0, 2),
      'Seçtiğin yakınların bu kampanya için zaten uyarılmış.',
    );
  });

  test('ana sayfa alt yazıları', () {
    expect(
      familyHomeSubtitle(0),
      'Yakınlarını ekle ya da sana gelen davet kodunu gir',
    );
    expect(familyHomeSubtitle(2), '2 aile üyesi');
    expect(familyAlertsSubtitle(0), 'Yeni uyarı yok');
    expect(familyAlertsSubtitle(3), '3 okunmamış uyarı');
    expect(
      familyLinksSubtitle([]),
      'Henüz kimseye bağlı değilsin. Davet kodu gir.',
    );
    expect(
      familyLinksSubtitle([_person('Elif Kavurga'), _person('Ali Kavurga')]),
      'Elif Kavurga, Ali Kavurga',
    );
  });
}
