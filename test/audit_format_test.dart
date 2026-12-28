import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/models/audit_entry.dart';
import 'package:kulyutmaz/services/audit_format.dart';

AuditEntry _entry(String action, Map<String, dynamic> details) => AuditEntry(
  id: 1,
  actorName: null,
  action: action,
  targetTable: 'brands',
  targetId: '1',
  details: details,
  createdAt: DateTime(2026, 12, 20),
);

List<(String, String?, String?)> _changes(AuditEntry entry) => [
  for (final c in auditChanges(entry)) (c.field, c.oldValue, c.newValue),
];

void main() {
  test('etiketler', () {
    expect(auditTableLabel('brand_domains'), 'Resmi alan adları');
    expect(auditTableLabel('x'), 'x');
    expect(auditActionLabel('insert'), 'eklendi');
    expect(auditActionLabel('update'), 'güncellendi');
    expect(auditActionLabel('delete'), 'silindi');
    expect(auditActionLabel('x'), 'x');
    expect(auditFieldLabel('weight'), 'Puan');
    expect(auditFieldLabel('x'), 'x');
  });

  test('formatAuditValue', () {
    expect(formatAuditValue('a', null), '–');
    expect(formatAuditValue('a', true), 'Evet');
    expect(formatAuditValue('a', false), 'Hayır');
    expect(formatAuditValue('a', ['x', 'y']), 'x, y');
    expect(formatAuditValue('a', {'k': 1}), '{"k":1}');
    expect(
      formatAuditValue('role_id', 2, roleNames: {2: 'Analist'}),
      'Analist',
    );
    expect(formatAuditValue('role_id', 9), '9');
  });

  test('güncellemede yalnızca değişen ve görünür alanlar', () {
    final entry = _entry('update', {
      'old': {
        'name': 'PTT',
        'keywords': ['ptt'],
        'updated_at': 'a',
        'assigned_by': null,
      },
      'new': {
        'name': 'PTT',
        'keywords': ['ptt', 'posta'],
        'updated_at': 'b',
        'assigned_by': 'u1',
      },
    });
    expect(_changes(entry), [('Anahtar kelimeler', 'ptt', 'ptt, posta')]);
  });

  test('eklemede yeni değerler, null alanlar yok', () {
    final entry = _entry('insert', {
      'old': null,
      'new': {'id': 1, 'name': 'PTT', 'description': null},
    });
    expect(_changes(entry), [('Ad', null, 'PTT')]);
  });

  test('silmede eski değerler', () {
    final entry = _entry('delete', {
      'old': {'id': 1, 'domain': 'ptt.gov.tr'},
      'new': null,
    });
    expect(_changes(entry), [('Alan adı', 'ptt.gov.tr', null)]);
  });

  test('details boşsa liste boş', () {
    expect(auditChanges(_entry('update', {})), isEmpty);
  });

  test('oyun adresi tablosu ve alanları Türkçe etiketlenir', () {
    const table = 'game_fake_domains';
    expect(auditTableLabel(table), 'Oyun adresi');
    expect(auditFieldLabel('domain', table: table), 'Adres');
    expect(auditFieldLabel('trick', table: table), 'Hileli kısım');
    expect(auditFieldLabel('reason', table: table), 'Açıklama');
    expect(auditFieldLabel('brand_id', table: table), 'Marka');
    expect(auditFieldLabel('is_active', table: table), 'Etkin');
    expect(auditFieldLabel('domain', table: 'brand_domains'), 'Alan adı');
  });

  test('marka ve kategori adla, bulunamazsa sayıyla gösterilir', () {
    expect(formatAuditValue('brand_id', 2, brandNames: {2: 'PTT'}), 'PTT');
    expect(formatAuditValue('brand_id', 9, brandNames: {2: 'PTT'}), '9');
    expect(
      formatAuditValue('category_id', 1, categoryNames: {1: 'Kargo'}),
      'Kargo',
    );
    expect(formatAuditValue('category_id', 3), '3');
  });
}
