import 'package:another_telephony/telephony.dart';

import 'risk_notification_service.dart';
import 'sms_processor.dart';

class SmsMonitorService {
  SmsMonitorService(this._notifications);

  final RiskNotificationService _notifications;
  bool _started = false;

  void start({required void Function() onProcessed}) {
    if (_started) return;
    _started = true;
    Telephony.instance.listenIncomingSms(
      onNewMessage: (message) async {
        final record = await buildSmsProcessor(
          _notifications,
        ).process(message.body);
        if (record != null) onProcessed();
      },
      onBackgroundMessage: onBackgroundSms,
      listenInBackground: true,
    );
  }
}
