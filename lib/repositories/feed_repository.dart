import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/utils/rpc_error_mapper.dart';
import '../models/feed_campaign.dart';
import '../models/feed_campaign_detail.dart';
import '../models/feed_category.dart';
import '../models/feed_filter.dart';
import '../models/verified_match.dart';
import '../services/feed_params.dart';

// Sorgularda kişi alanı, skeleton ve fingerprint_hash seçilmez.
class FeedRepository {
  const FeedRepository(this._client);

  final SupabaseClient _client;

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } catch (error) {
      throw mapRpcError(error);
    }
  }

  Future<List<FeedCampaign>> listVerified(
    FeedFilter filter, {
    required int offset,
  }) => _guard(() async {
    final rows = await _client.rpc<List<dynamic>>(
      'list_verified_campaigns',
      params: buildFeedParams(filter, offset: offset),
    );
    return [
      for (final row in rows)
        FeedCampaign.fromJson(row as Map<String, dynamic>),
    ];
  });

  Future<FeedCampaignDetail?> fetchDetail(String id) => _guard(() async {
    final json = await _client.rpc<Map<String, dynamic>?>(
      'get_verified_campaign',
      params: {'p_campaign_id': id},
    );
    return json == null ? null : FeedCampaignDetail.fromJson(json);
  });

  Future<List<FeedCategory>> fetchCategories() => _guard(() async {
    final rows = await _client
        .from('categories')
        .select('id, name')
        .eq('is_active', true)
        .order('name');
    return [for (final row in rows) FeedCategory.fromJson(row)];
  });

  Future<int> countRecentVerified() => _guard(
    () => _client
        .from('campaigns')
        .count(CountOption.exact)
        .eq('status', 'verified')
        .gte(
          'verified_at',
          DateTime.now()
              .toUtc()
              .subtract(const Duration(days: 7))
              .toIso8601String(),
        ),
  );

  Future<VerifiedMatch?> findVerifiedMatch(String fingerprintHash) =>
      _guard(() async {
        final row = await _client
            .from('campaigns')
            .select('id, verified_by, unique_reporter_count')
            .eq('fingerprint_hash', fingerprintHash)
            .eq('status', 'verified')
            .maybeSingle();
        return row == null ? null : VerifiedMatch.fromJson(row);
      });
}
