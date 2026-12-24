import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/models/admin_brand.dart';
import 'package:kulyutmaz/models/admin_category.dart';
import 'package:kulyutmaz/models/admin_inputs.dart';
import 'package:kulyutmaz/models/admin_rule.dart';
import 'package:kulyutmaz/models/admin_suggestion.dart';
import 'package:kulyutmaz/models/admin_user.dart';
import 'package:kulyutmaz/models/admin_user_detail.dart';
import 'package:kulyutmaz/models/app_role.dart';
import 'package:kulyutmaz/models/audit_entry.dart';
import 'package:kulyutmaz/models/suggestion_status.dart';

const _createdAt = '2026-12-20T10:00:00+00:00';

Map<String, dynamic> _user({String role = 'analyst', String? city}) => {
  'id': 'u1',
  'full_name': 'Ayşe Işık',
  'email': 'ayse@ornek.com',
  'city_name': city,
  'role_code': role,
  'is_active': false,
  'created_at': _createdAt,
};

void main() {
  test('AdminUser.fromJson', () {
    final user = AdminUser.fromJson(_user(city: 'Malatya'));
    expect(user.id, 'u1');
    expect(user.fullName, 'Ayşe Işık');
    expect(user.email, 'ayse@ornek.com');
    expect(user.cityName, 'Malatya');
    expect(user.role, AppRole.analyst);
    expect(user.isActive, isFalse);
    expect(user.createdAt, DateTime.parse(_createdAt));
    expect(AdminUser.fromJson(_user()).cityName, isNull);
    expect(AdminUser.fromJson(_user(role: 'x')).role, isNull);
  });

  test('AdminUserDetail.fromJson', () {
    final detail = AdminUserDetail.fromJson({
      ..._user(),
      'assigned_at': _createdAt,
      'assigned_by_name': null,
      'report_count': 3,
      'appeal_count': 1,
    });
    expect(detail.reportCount, 3);
    expect(detail.appealCount, 1);
    expect(detail.assignedByName, isNull);
    expect(detail.assignedAt, DateTime.parse(_createdAt));
  });

  test('AdminSuggestion.fromJson', () {
    final json = {
      'id': 's1',
      'domain': 'obs.inonu.edu.tr',
      'brand_id': 3,
      'brand': {'name': 'İnönü Üniversitesi'},
      'suggester': {'full_name': 'Analist'},
      'status': 'approved',
      'created_at': _createdAt,
      'reviewed_at': _createdAt,
    };
    final filled = AdminSuggestion.fromJson(json);
    expect(filled.brandName, 'İnönü Üniversitesi');
    expect(filled.suggestedByName, 'Analist');
    expect(filled.status, SuggestionStatus.approved);
    expect(filled.reviewedAt, DateTime.parse(_createdAt));

    final empty = AdminSuggestion.fromJson({
      ...json,
      'brand_id': null,
      'brand': null,
      'suggester': null,
      'reviewed_at': null,
    });
    expect(empty.brandId, isNull);
    expect(empty.brandName, isNull);
    expect(empty.suggestedByName, isNull);
    expect(empty.reviewedAt, isNull);
  });

  test('AdminBrand.fromJson', () {
    final brand = AdminBrand.fromJson({
      'id': 1,
      'name': 'PTT',
      'category_id': 2,
      'category': null,
      'keywords': null,
      'is_active': true,
      'brand_domains': [
        {'id': 2, 'domain': 'z.com'},
        {'id': 1, 'domain': 'a.com'},
      ],
    });
    expect(brand.categoryName, isNull);
    expect(brand.keywords, isEmpty);
    expect([for (final d in brand.domains) d.domain], ['a.com', 'z.com']);
  });

  test('AdminRule.fromJson', () {
    final rule = AdminRule.fromJson({
      'id': 1,
      'code': 'official_domain',
      'name': 'Resmi alan adı',
      'description': 'Açıklama metni',
      'weight': -30,
      'is_active': true,
      'parameters': {
        'keywords': ['a'],
      },
      'updated_at': _createdAt,
    });
    expect(rule.weight, -30);
    expect(rule.parameters['keywords'], ['a']);
  });

  test('AdminCategory.fromJson', () {
    final category = AdminCategory.fromJson({
      'id': 1,
      'name': 'Kargo',
      'description': null,
      'is_active': true,
    });
    expect(category.description, isNull);
  });

  test('AuditEntry.fromJson', () {
    final entry = AuditEntry.fromJson({
      'id': 5,
      'actor': null,
      'action': 'update',
      'target_table': 'brands',
      'target_id': '1',
      'created_at': _createdAt,
    });
    expect(entry.actorName, isNull);
    expect(entry.details, isEmpty);
  });

  test('girdi sınıflarının toJson sonucu', () {
    expect(
      const BrandInput(
        name: ' PTT ',
        categoryId: 1,
        keywords: ['ptt'],
        isActive: true,
      ).toJson(),
      {
        'name': 'PTT',
        'category_id': 1,
        'keywords': ['ptt'],
        'is_active': true,
      },
    );
    expect(
      const RuleInput(
        name: ' Kural ',
        description: ' Açıklama metni ',
        weight: 10,
        isActive: false,
        parameters: {'x': 1},
      ).toJson(),
      {
        'name': 'Kural',
        'description': 'Açıklama metni',
        'weight': 10,
        'is_active': false,
        'parameters': {'x': 1},
      },
    );
    expect(
      const CategoryInput(
        name: ' Kargo ',
        description: '   ',
        isActive: true,
      ).toJson(),
      {'name': 'Kargo', 'description': null, 'is_active': true},
    );
  });
}
