import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../core/constants/app_strings.dart';
import '../core/theme/app_colors.dart';
import '../models/analysis_record.dart';
import '../models/app_notification.dart';
import 'sms_processor.dart';

class RiskNotificationService implements RiskAlertSink {
  final _plugin = FlutterLocalNotificationsPlugin();

  Future<void> initialize({void Function(String resultId)? onTap}) async {
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@drawable/ic_notification'),
      ),
      onDidReceiveNotificationResponse: (response) {
        final payload = response.payload;
        if (payload != null && payload.isNotEmpty) onTap?.call(payload);
      },
    );
  }

  /// Uygulama bir bildirime dokunularak açıldıysa o analizin kimliği.
  Future<String?> launchResultId() async {
    final details = await _plugin.getNotificationAppLaunchDetails();
    if (details == null || !details.didNotificationLaunchApp) return null;
    return details.notificationResponse?.payload;
  }

  /// Bildirim kilit ekranında görünebildiği için mesaj metnini içermez.
  @override
  Future<void> showRiskAlert(AnalysisRecord record) => _plugin.show(
    id: record.id.hashCode & 0x7fffffff,
    title: '${record.result.level.label} · ${record.result.score}/100',
    body: AppStrings.riskAlertBody,
    notificationDetails: const NotificationDetails(
      android: AndroidNotificationDetails(
        'risk_alerts',
        AppStrings.riskChannelName,
        channelDescription: AppStrings.riskChannelDescription,
        importance: Importance.high,
        priority: Priority.high,
        color: AppColors.brandOrange,
      ),
    ),
    payload: record.id,
  );

  /// Yük taşımaz; dokunmak yalnızca uygulamayı açar.
  Future<void> showAccountNotification(AppNotification notification) =>
      _plugin.show(
        id: notification.id.hashCode & 0x7fffffff,
        title: notification.title,
        body: notification.body,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            'account_updates',
            AppStrings.accountChannelName,
            channelDescription: AppStrings.accountChannelDescription,
            importance: Importance.high,
            priority: Priority.high,
            color: AppColors.brandOrange,
            styleInformation: BigTextStyleInformation(notification.body),
          ),
        ),
      );
}
