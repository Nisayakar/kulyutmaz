import 'package:intl/intl.dart';

String formatDateTime(DateTime value) {
  return DateFormat('d MMMM y HH:mm', 'tr_TR').format(value.toLocal());
}
