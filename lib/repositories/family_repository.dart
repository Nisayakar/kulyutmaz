import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/constants/app_strings.dart';
import '../core/errors/app_exception.dart';
import '../core/utils/rpc_error_mapper.dart';
import '../models/family_invite.dart';
import '../models/family_person.dart';
import '../models/join_family_result.dart';
import '../models/received_family_alert.dart';
import '../models/send_alert_result.dart';
import '../models/sent_family_alert.dart';

const _listParams = {'p_limit': 50, 'p_offset': 0};

class FamilyRepository {
  const FamilyRepository(this._client);

  final SupabaseClient _client;

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } catch (error) {
      throw mapRpcError(error);
    }
  }

  /// Satır dönmediyse kayıt yoktur veya yazma yetkisi yoktur.
  void _requireRows(List<Map<String, dynamic>> rows) {
    if (rows.isEmpty) throw const AppException(AppStrings.notFound);
  }

  Future<List<FamilyPerson>> listMyFamily() => _guard(() async {
    final rows = await _client.rpc<List<dynamic>>('list_my_family');
    return [
      for (final row in rows)
        FamilyPerson.fromJson(row as Map<String, dynamic>),
    ];
  });

  Future<List<FamilyInvite>> fetchInvites() => _guard(() async {
    final rows = await _client
        .from('family_invites')
        .select('id, code, expires_at, created_at')
        .isFilter('used_by', null)
        .order('created_at', ascending: false);
    return [for (final row in rows) FamilyInvite.fromJson(row)];
  });

  Future<List<SentFamilyAlert>> fetchSentAlerts() => _guard(() async {
    final rows = await _client.rpc<List<dynamic>>(
      'list_sent_family_alerts',
      params: _listParams,
    );
    return [
      for (final row in rows)
        SentFamilyAlert.fromJson(row as Map<String, dynamic>),
    ];
  });

  Future<List<ReceivedFamilyAlert>> fetchReceivedAlerts() => _guard(() async {
    final rows = await _client.rpc<List<dynamic>>(
      'list_received_family_alerts',
      params: _listParams,
    );
    return [
      for (final row in rows)
        ReceivedFamilyAlert.fromJson(row as Map<String, dynamic>),
    ];
  });

  Future<int> countUnreadAlerts() => _guard(() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return 0;
    return _client
        .from('family_alerts')
        .count(CountOption.exact)
        .eq('recipient_id', userId)
        .eq('is_read', false);
  });

  Future<FamilyInvite> createInvite() => _guard(() async {
    final json = await _client.rpc<Map<String, dynamic>>(
      'create_family_invite',
    );
    return FamilyInvite.fromJson(json);
  });

  Future<void> deleteInvite(String id) => _guard(() async {
    _requireRows(
      await _client.from('family_invites').delete().eq('id', id).select('id'),
    );
  });

  Future<JoinFamilyResult> acceptInvite(String code) => _guard(() async {
    final json = await _client.rpc<Map<String, dynamic>>(
      'accept_family_invite',
      params: {'p_code': code},
    );
    return JoinFamilyResult.fromJson(json);
  });

  Future<void> removeMember(String linkId) => _guard(() async {
    _requireRows(
      await _client.from('family_links').delete().eq('id', linkId).select('id'),
    );
  });

  Future<SendAlertResult> sendAlert({
    required String campaignId,
    required List<String> recipientIds,
    String? note,
  }) => _guard(() async {
    final json = await _client.rpc<Map<String, dynamic>>(
      'send_family_alert',
      params: {
        'p_campaign_id': campaignId,
        'p_recipient_ids': recipientIds,
        'p_note': note,
      },
    );
    return SendAlertResult.fromJson(json);
  });

  Future<void> markAlertRead(String alertId) => _guard(
    () => _client.rpc<dynamic>(
      'mark_family_alert_read',
      params: {'p_alert_id': alertId},
    ),
  );
}
