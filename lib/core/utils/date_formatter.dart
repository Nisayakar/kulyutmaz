import 'package:intl/intl.dart';

import '../constants/app_strings.dart';

String formatDateTime(DateTime value) {
  return DateFormat('d MMMM y HH:mm', 'tr_TR').format(value.toLocal());
}

const _dayNames = [
  'Pazartesi',
  'Salı',
  'Çarşamba',
  'Perşembe',
  'Cuma',
  'Cumartesi',
  'Pazar',
];

const _monthNames = [
  'Ocak',
  'Şubat',
  'Mart',
  'Nisan',
  'Mayıs',
  'Haziran',
  'Temmuz',
  'Ağustos',
  'Eylül',
  'Ekim',
  'Kasım',
  'Aralık',
];

/// Ana sayfa başlığındaki "Cumartesi, 26 Aralık" biçimi.
String formatHomeDate(DateTime date) =>
    '${_dayNames[date.weekday - 1]}, ${date.day} ${_monthNames[date.month - 1]}';

/// Bildirimlerin gün bazındaki grup başlığı.
String notificationGroupLabel(DateTime createdAt, DateTime now) {
  // Yaz saati geçişi gün sayısını bozmasın diye günler UTC olarak çıkarılır.
  DateTime day(DateTime value) {
    final local = value.toLocal();
    return DateTime.utc(local.year, local.month, local.day);
  }

  final age = day(now).difference(day(createdAt)).inDays;
  if (age <= 0) return AppStrings.notificationsToday;
  if (age == 1) return AppStrings.notificationsYesterday;
  if (age < 7) return AppStrings.notificationsThisWeek;
  return AppStrings.notificationsOlder;
}
