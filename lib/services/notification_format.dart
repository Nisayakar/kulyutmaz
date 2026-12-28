import '../core/constants/app_strings.dart';
import '../models/app_notification_type.dart';
import '../models/app_role.dart';

/// Bildirime dokununca açılacak yol; tür rolle eşleşmiyorsa null.
String? notificationTarget(AppNotificationType? type, AppRole role) => switch ((
  type,
  role,
)) {
  (AppNotificationType.reportResult, AppRole.user) => '/home/reports',
  (AppNotificationType.appealResult, AppRole.user) =>
    '/home/reports?tab=appeals',
  (AppNotificationType.familyAlert, AppRole.familyViewer) => '/family/alerts',
  (AppNotificationType.suggestionResult, AppRole.analyst) =>
    '/analyst/suggestions',
  _ => null,
};

/// Telefon bildiriminin numarası. Arka plan işlemi de aynı sayıyı bulmalıdır,
/// bu yüzden `String.hashCode` yerine UUID metninden hesaplanır.
int notificationDisplayId(String uuid) {
  final hex = uuid.replaceAll('-', '');
  final value = hex.length < 8
      ? null
      : int.tryParse(hex.substring(0, 8), radix: 16);
  return (value ?? uuid.hashCode) & 0x7fffffff;
}

/// Zil rozetinin metni.
String unreadBadgeLabel(int count) => count > 99 ? '99+' : '$count';

/// SMS uyarı eşiği seçeneğinin metni.
String thresholdLabel(int threshold) => switch (threshold) {
  40 => AppStrings.thresholdMediumAndHigh,
  70 => AppStrings.thresholdHighOnly,
  _ => AppStrings.thresholdRecommended,
};
