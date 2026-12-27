import 'package:permission_handler/permission_handler.dart';

class PermissionService {
  Future<PermissionStatus> requestSms() => Permission.sms.request();

  Future<bool> requestNotification() async =>
      (await Permission.notification.request()).isGranted;

  Future<PermissionStatus> requestMicrophone() =>
      Permission.microphone.request();

  Future<bool> isSmsGranted() => Permission.sms.isGranted;

  Future<bool> isNotificationGranted() => Permission.notification.isGranted;

  Future<bool> isBatteryOptimizationIgnored() =>
      Permission.ignoreBatteryOptimizations.isGranted;

  Future<bool> requestIgnoreBatteryOptimization() async =>
      (await Permission.ignoreBatteryOptimizations.request()).isGranted;

  Future<void> openSettings() async {
    await openAppSettings();
  }
}
