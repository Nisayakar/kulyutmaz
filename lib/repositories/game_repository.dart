import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/constants/app_strings.dart';
import '../core/errors/app_exception.dart';
import '../core/utils/database_error_mapper.dart';
import '../models/game_fake_domain.dart';
import '../models/game_fake_domain_input.dart';

const _table = 'game_fake_domains';
const _select = 'id, domain, trick, reason, brand_id, is_active';

/// PostgreSQL `unique` kısıtı ihlali.
const _uniqueViolation = '23505';

class GameRepository {
  const GameRepository(this._client);

  final SupabaseClient _client;

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on PostgrestException catch (error) {
      if (error.code == _uniqueViolation) {
        throw const AppException(AppStrings.gameDomainExists);
      }
      throw mapDatabaseError(error);
    } catch (error) {
      throw mapDatabaseError(error);
    }
  }

  /// Satır dönmediyse kayıt yoktur veya yazma yetkisi yoktur.
  void _requireRows(List<Map<String, dynamic>> rows) {
    if (rows.isEmpty) throw const AppException(AppStrings.notFound);
  }

  Future<List<GameFakeDomain>> fetchActiveFakes() => _guard(() async {
    final rows = await _client
        .from(_table)
        .select(_select)
        .eq('is_active', true)
        .order('id', ascending: true);
    return rows.map(GameFakeDomain.fromJson).toList();
  });

  Future<List<GameFakeDomain>> fetchAllFakes() => _guard(() async {
    final rows = await _client
        .from(_table)
        .select(_select)
        .order('domain', ascending: true);
    return rows.map(GameFakeDomain.fromJson).toList();
  });

  Future<GameFakeDomain?> fetchFake(int id) => _guard(() async {
    final row = await _client
        .from(_table)
        .select(_select)
        .eq('id', id)
        .maybeSingle();
    return row == null ? null : GameFakeDomain.fromJson(row);
  });

  Future<void> saveFake(GameFakeDomainInput input, {int? id}) =>
      _guard(() async {
        if (id == null) {
          await _client.from(_table).insert(input.toJson());
          return;
        }
        _requireRows(
          await _client
              .from(_table)
              .update(input.toJson())
              .eq('id', id)
              .select('id'),
        );
      });

  Future<void> deleteFake(int id) => _guard(() async {
    _requireRows(await _client.from(_table).delete().eq('id', id).select('id'));
  });
}
