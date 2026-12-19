import 'package:permission_handler/permission_handler.dart';

class PermissionService {
  Future<PermissionStatus> requestSms() => Permission.sms.request();

  Future<bool> requestNotification() async =>
      (await Permission.notification.request()).isGranted;

  Future<bool> isSmsGranted() => Permission.sms.isGranted;

  Future<void> openSettings() async {
    await openAppSettings();
  }
}
