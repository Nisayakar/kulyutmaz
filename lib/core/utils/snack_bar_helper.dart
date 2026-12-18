import 'package:flutter/material.dart';

/// Messenger await öncesinde alınır; böylece ekran kapansa bile mesaj gösterilir.
void showAppSnackBar(ScaffoldMessengerState messenger, String message) {
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
