enum AppNotificationType {
  reportResult('report_result'),
  appealResult('appeal_result'),
  familyAlert('family_alert'),
  roleChanged('role_changed'),
  suggestionResult('suggestion_result');

  const AppNotificationType(this.code);

  final String code;

  static AppNotificationType? fromCode(String? code) {
    for (final type in AppNotificationType.values) {
      if (type.code == code) return type;
    }
    return null;
  }
}
