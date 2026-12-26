import 'package:flutter/material.dart';

abstract final class Motion {
  /// Testlerde sonsuz tekrar eden animasyonları kapatmak için.
  static bool debugDisableLoops = false;

  /// Tek seferlik animasyonlar (giriş, halka dolması) için.
  static bool enabled(BuildContext context) =>
      !MediaQuery.of(context).disableAnimations;

  /// Sürekli tekrar eden animasyonlar (Kül'ün süzülmesi, nabız) için.
  static bool loopsEnabled(BuildContext context) =>
      enabled(context) && !debugDisableLoops;
}
