import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/models/family_invite.dart';
import 'package:kulyutmaz/models/family_person.dart';
import 'package:kulyutmaz/models/join_family_result.dart';
import 'package:kulyutmaz/models/received_family_alert.dart';
import 'package:kulyutmaz/models/send_alert_result.dart';
import 'package:kulyutmaz/models/sent_family_alert.dart';

const _time = '2026-12-25T10:00:00+00:00';
final _local = DateTime.parse(_time).toLocal();

void main() {
  test('FamilyPerson.fromJson', () {
    final person = FamilyPerson.fromJson({
      'link_id': 'l1',
      'person_id': 'p1',
      'full_name': 'Elif Kavurga',
      'linked_at': _time,
    });
    expect(person.linkId, 'l1');
    expect(person.personId, 'p1');
    expect(person.fullName, 'Elif Kavurga');
    expect(person.linkedAt, _local);
  });

  test('FamilyInvite.fromJson ve isExpiredAt', () {
    final invite = FamilyInvite.fromJson({
      'id': 'i1',
      'code': 'ABCD2345',
      'expires_at': _time,
      'created_at': _time,
    });
    expect(invite.id, 'i1');
    expect(invite.code, 'ABCD2345');
    expect(invite.expiresAt, _local);
    expect(invite.createdAt, _local);
    const second = Duration(seconds: 1);
    expect(invite.isExpiredAt(_local.subtract(second)), isFalse);
    expect(invite.isExpiredAt(_local), isTrue);
    expect(invite.isExpiredAt(_local.add(second)), isTrue);
  });

  test('ReceivedFamilyAlert.fromJson tüm alanlar', () {
    final alert = ReceivedFamilyAlert.fromJson({
      'id': 'a1',
      'sender_name': 'Ali',
      'campaign_id': 'c1',
      'brand_name': 'PTT',
      'category_name': 'Kargo',
      'note': 'Dikkat',
      'is_read': true,
      'campaign_verified': true,
      'created_at': _time,
    });
    expect(alert.id, 'a1');
    expect(alert.senderName, 'Ali');
    expect(alert.campaignId, 'c1');
    expect(alert.brandName, 'PTT');
    expect(alert.categoryName, 'Kargo');
    expect(alert.note, 'Dikkat');
    expect(alert.isRead, isTrue);
    expect(alert.campaignVerified, isTrue);
    expect(alert.createdAt, _local);
  });

  test('ReceivedFamilyAlert.fromJson boş alanlar', () {
    final alert = ReceivedFamilyAlert.fromJson({
      'id': 'a1',
      'sender_name': null,
      'campaign_id': 'c1',
      'brand_name': null,
      'category_name': null,
      'note': null,
      'campaign_verified': false,
      'created_at': _time,
    });
    expect(alert.senderName, isNull);
    expect(alert.brandName, isNull);
    expect(alert.categoryName, isNull);
    expect(alert.note, isNull);
    expect(alert.isRead, isFalse);
    expect(alert.campaignVerified, isFalse);
  });

  test('SentFamilyAlert.fromJson', () {
    final alert = SentFamilyAlert.fromJson({
      'id': 's1',
      'recipient_name': null,
      'campaign_id': 'c1',
      'brand_name': 'PTT',
      'note': null,
      'is_read': false,
      'created_at': _time,
    });
    expect(alert.recipientName, isNull);
    expect(alert.note, isNull);
    expect(alert.brandName, 'PTT');
    expect(alert.isRead, isFalse);
    expect(alert.createdAt, _local);
  });

  test('JoinFamilyResult.fromJson', () {
    final changed = JoinFamilyResult.fromJson({
      'owner_name': 'Ali',
      'role_changed': true,
    });
    expect(changed.ownerName, 'Ali');
    expect(changed.roleChanged, isTrue);
    final same = JoinFamilyResult.fromJson({
      'owner_name': null,
      'role_changed': false,
    });
    expect(same.ownerName, isNull);
    expect(same.roleChanged, isFalse);
  });

  test('SendAlertResult.fromJson', () {
    final result = SendAlertResult.fromJson({'sent': 2, 'skipped': 1});
    expect(result.sent, 2);
    expect(result.skipped, 1);
  });
}
