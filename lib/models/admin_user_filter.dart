/// Kullanıcı listesinin arama metni ve rol filtresi.
class AdminUserFilter {
  const AdminUserFilter({this.query, this.roleCode});

  final String? query;
  final String? roleCode;

  @override
  bool operator ==(Object other) =>
      other is AdminUserFilter &&
      other.query == query &&
      other.roleCode == roleCode;

  @override
  int get hashCode => Object.hash(query, roleCode);
}
