import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/constants/app_strings.dart';
import '../core/errors/app_exception.dart';
import '../core/utils/database_error_mapper.dart';
import '../models/my_report.dart';
import '../models/report_outcome.dart';

AppException mapReportError(Object error) {
  if (error is PostgrestException) {
    switch (error.message) {
      case 'already_reported':
        return const AlreadyReportedException(AppStrings.alreadyReported);
      case 'rate_limited':
        return const AppException(AppStrings.reportRateLimited);
      case 'not_allowed':
        return const AppException(AppStrings.notAllowed);
    }
  }
  return mapDatabaseError(error);
}

class ReportRepository {
  const ReportRepository(this._client);

  final SupabaseClient _client;

  Future<ReportOutcome> submit(Map<String, dynamic> params) async {
    try {
      final json = await _client.rpc<Map<String, dynamic>>(
        'submit_report',
        params: params,
      );
      return ReportOutcome.fromJson(json);
    } catch (error) {
      throw mapReportError(error);
    }
  }

  Future<List<MyReport>> fetchMyReports() async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) throw const AppException(AppStrings.notAllowed);
      final rows = await _client
          .from('reports')
          .select(
            'id, created_at, masked_text, risk_score, risk_level, '
            'campaign:campaigns(status, verified_by, unique_reporter_count), '
            'report_rule_hits(points, rule:detection_rules(name))',
          )
          .eq('reporter_id', userId)
          .order('created_at', ascending: false)
          .limit(100);
      return [for (final row in rows) MyReport.fromJson(row)];
    } catch (error) {
      throw mapReportError(error);
    }
  }
}
