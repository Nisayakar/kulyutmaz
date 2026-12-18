import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/models/app_role.dart';

void main() {
  test('fromCode dört kodu doğru role çevirir', () {
    expect(AppRole.fromCode('admin'), AppRole.admin);
    expect(AppRole.fromCode('analyst'), AppRole.analyst);
    expect(AppRole.fromCode('user'), AppRole.user);
    expect(AppRole.fromCode('family_viewer'), AppRole.familyViewer);
  });

  test('bilinmeyen kod ve null için null döner', () {
    expect(AppRole.fromCode('superuser'), isNull);
    expect(AppRole.fromCode(null), isNull);
  });

  test('homePath değerleri doğrudur', () {
    expect(AppRole.admin.homePath, '/admin');
    expect(AppRole.analyst.homePath, '/analyst');
    expect(AppRole.user.homePath, '/home');
    expect(AppRole.familyViewer.homePath, '/family');
  });

  test('label değerleri Türkçedir', () {
    expect(AppRole.admin.label, 'Admin');
    expect(AppRole.analyst.label, 'Analist');
    expect(AppRole.user.label, 'Kullanıcı');
    expect(AppRole.familyViewer.label, 'Aile Üyesi');
  });
}
