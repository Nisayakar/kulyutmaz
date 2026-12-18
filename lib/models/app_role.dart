enum AppRole {
  admin('admin', 'Admin', '/admin'),
  analyst('analyst', 'Analist', '/analyst'),
  user('user', 'Kullanıcı', '/home'),
  familyViewer('family_viewer', 'Aile Üyesi', '/family');

  const AppRole(this.code, this.label, this.homePath);

  final String code;
  final String label;
  final String homePath;

  static AppRole? fromCode(String? code) {
    for (final role in AppRole.values) {
      if (role.code == code) return role;
    }
    return null;
  }
}
