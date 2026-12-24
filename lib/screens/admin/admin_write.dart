import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/error_message.dart';
import '../../core/utils/snack_bar_helper.dart';
import '../../providers/admin_provider.dart';

/// Yazmayı çalıştırır, admin verilerini yeniletir ve sonucu bildirir.
/// Başarılıysa `true` döner.
Future<bool> runAdminWrite(
  BuildContext context, {
  required Future<Object?> Function() action,
  required String successMessage,
}) async {
  // Ekran işlem sırasında kapanabilir; ikisi de await öncesinde alınır.
  final messenger = ScaffoldMessenger.of(context);
  final container = ProviderScope.containerOf(context, listen: false);
  try {
    await action();
    invalidateAdminData(container);
    showAppSnackBar(messenger, successMessage);
    return true;
  } catch (error) {
    showAppSnackBar(messenger, errorMessage(error));
    return false;
  }
}
