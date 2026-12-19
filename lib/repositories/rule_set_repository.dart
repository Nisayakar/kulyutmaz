import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/utils/database_error_mapper.dart';
import '../models/brand.dart';
import '../models/brand_domain.dart';
import '../models/detection_rule.dart';
import '../models/rule_set.dart';

class RuleSetRepository {
  const RuleSetRepository(this._client);

  final SupabaseClient _client;

  Future<int> fetchLatestVersion() async {
    try {
      final row = await _client
          .from('rule_set_versions')
          .select('version')
          .order('version', ascending: false)
          .limit(1)
          .maybeSingle();
      return row == null ? 0 : row['version'] as int;
    } catch (error) {
      throw mapDatabaseError(error);
    }
  }

  Future<RuleSet> fetchRuleSet() async {
    try {
      final version = await fetchLatestVersion();
      final rules = await _client
          .from('detection_rules')
          .select('id, code, name, description, weight, parameters, is_active')
          .eq('is_active', true)
          .order('id', ascending: true);
      final brands = await _client
          .from('brands')
          .select('id, name, category_id, keywords, is_active')
          .eq('is_active', true)
          .order('id', ascending: true);
      final domains = await _client
          .from('brand_domains')
          .select('brand_id, domain')
          .order('id', ascending: true);
      return RuleSet(
        version: version,
        rules: rules.map(DetectionRule.fromJson).toList(),
        brands: brands.map(Brand.fromJson).toList(),
        domains: domains.map(BrandDomain.fromJson).toList(),
        fetchedAt: DateTime.now(),
      );
    } catch (error) {
      throw mapDatabaseError(error);
    }
  }
}
