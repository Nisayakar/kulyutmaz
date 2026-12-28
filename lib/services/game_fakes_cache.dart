import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/game_fake_domain.dart';

/// Son indirilen sahte adres listesini cihazda saklar.
class GameFakesCache {
  static const _key = 'game_fakes_cache';

  Future<List<GameFakeDomain>?> load() async {
    final preferences = await SharedPreferences.getInstance();
    try {
      final json = preferences.getString(_key);
      if (json == null) return null;
      return [
        for (final item in jsonDecode(json) as List<dynamic>)
          GameFakeDomain.fromJson(item as Map<String, dynamic>),
      ];
    } catch (_) {
      // Bozuk veya eski biçimdeki kayıt yok sayılır.
      await preferences.remove(_key);
      return null;
    }
  }

  Future<void> save(List<GameFakeDomain> fakes) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString(
        _key,
        jsonEncode([for (final fake in fakes) fake.toJson()]),
      );
    } catch (error) {
      // Saklanamazsa liste bir sonraki açılışta yeniden indirilir.
      debugPrint('Oyun adresleri saklanamadı: $error');
    }
  }

  Future<void> clear() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_key);
  }
}
