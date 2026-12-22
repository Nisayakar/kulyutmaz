import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/constants/app_strings.dart';
import '../core/errors/app_exception.dart';
import '../core/utils/rpc_error_mapper.dart';
import '../models/campaign_detail.dart';
import '../models/domain_suggestion.dart';
import '../models/queue_campaign.dart';
import '../models/staff_appeal.dart';

// Seçimlerde kişi kimliği içeren kolonlar (reporter_id, user_id, analyst_id)
// bulunmaz: analist ihbar edenin veya itiraz edenin kimliğini görmez.
const _queueSelect =
    'id, status, primary_domain, unique_reporter_count, avg_risk_score, '
    'last_seen_at, brand:brands(name), reports(masked_text, created_at)';

const _detailSelect =
    'id, status, verified_by, primary_domain, unique_reporter_count, '
    'report_count, avg_risk_score, first_seen_at, last_seen_at, '
    'brand:brands(name), category:categories(name), '
    'reports(masked_text, risk_score, risk_level, created_at, '
    'report_rule_hits(points, rule:detection_rules(name))), '
    'analyst_reviews(decision, note, created_at)';

const _appealSelect =
    'id, created_at, masked_text, risk_score, reason, status, '
    'resolution_note, campaign:campaigns(id, status, primary_domain, '
    'brand:brands(name))';

class AnalystRepository {
  const AnalystRepository(this._client);

  final SupabaseClient _client;

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } catch (error) {
      throw mapRpcError(error);
    }
  }

  String _userId() {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) throw const AppException(AppStrings.notAllowed);
    return userId;
  }

  Future<int> countPendingCampaigns() => _guard(
    () => _client
        .from('campaigns')
        .count(CountOption.exact)
        .eq('status', 'pending'),
  );

  Future<int> countOpenAppeals() => _guard(
    () => _client.from('appeals').count(CountOption.exact).eq('status', 'open'),
  );

  Future<List<QueueCampaign>> fetchQueue() => _guard(() async {
    final rows = await _client
        .from('campaigns')
        .select(_queueSelect)
        .eq('status', 'pending')
        .order('unique_reporter_count', ascending: false)
        .order('last_seen_at', ascending: false)
        .order('created_at', referencedTable: 'reports', ascending: false)
        .limit(1, referencedTable: 'reports')
        .limit(50);
    return [for (final row in rows) QueueCampaign.fromJson(row)];
  });

  Future<CampaignDetail?> fetchCampaign(String id) => _guard(() async {
    final row = await _client
        .from('campaigns')
        .select(_detailSelect)
        .eq('id', id)
        .order('created_at', referencedTable: 'reports', ascending: false)
        .limit(5, referencedTable: 'reports')
        .order(
          'created_at',
          referencedTable: 'analyst_reviews',
          ascending: false,
        )
        .maybeSingle();
    return row == null ? null : CampaignDetail.fromJson(row);
  });

  /// Kararı kaydeder; kampanyanın durumu değiştiyse `true` döner.
  Future<bool> reviewCampaign(String id, String decision, String? note) =>
      _guard(() async {
        final json = await _client.rpc<Map<String, dynamic>>(
          'review_campaign',
          params: {'p_campaign_id': id, 'p_decision': decision, 'p_note': note},
        );
        return json['changed'] as bool;
      });

  Future<List<StaffAppeal>> fetchOpenAppeals() => _guard(() async {
    final rows = await _client
        .from('appeals')
        .select(_appealSelect)
        .eq('status', 'open')
        .order('created_at', ascending: true)
        .limit(50);
    return [for (final row in rows) StaffAppeal.fromJson(row)];
  });

  Future<StaffAppeal?> fetchAppeal(String id) => _guard(() async {
    final row = await _client
        .from('appeals')
        .select(_appealSelect)
        .eq('id', id)
        .maybeSingle();
    return row == null ? null : StaffAppeal.fromJson(row);
  });

  /// İtirazı sonuçlandırır; alan adı önerisi kaydedildiyse `true` döner.
  Future<bool> resolveAppeal(
    String id, {
    required bool accept,
    String? note,
    String? suggestDomain,
  }) => _guard(() async {
    final json = await _client.rpc<Map<String, dynamic>>(
      'resolve_appeal',
      params: {
        'p_appeal_id': id,
        'p_accept': accept,
        'p_note': note,
        'p_suggest_domain': suggestDomain,
      },
    );
    return json['suggestion_id'] != null;
  });

  Future<List<DomainSuggestion>> fetchMySuggestions() => _guard(() async {
    final rows = await _client
        .from('trusted_domain_suggestions')
        .select(
          'id, domain, status, created_at, reviewed_at, brand:brands(name)',
        )
        .eq('suggested_by', _userId())
        .order('created_at', ascending: false)
        .limit(100);
    return [for (final row in rows) DomainSuggestion.fromJson(row)];
  });
}
