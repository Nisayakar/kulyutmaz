import '../models/analysis_record.dart';
import '../models/feed_filter.dart';
import 'report_draft.dart';

const int feedPageSize = 20;

Map<String, dynamic> buildFeedParams(
  FeedFilter filter, {
  required int offset,
  int limit = feedPageSize,
}) => {
  'p_query': filter.query,
  'p_category_id': filter.categoryId,
  'p_days': filter.days,
  'p_sort': filter.sort.code,
  'p_limit': limit,
  'p_offset': offset,
};

/// İhbar ve itirazla aynı parmak izi; eşleşme ihbar edilen kampanyalarla
/// birebir aynıdır.
String recordFingerprint(AnalysisRecord record) =>
    buildReportDraft(record).params['p_fingerprint_hash'] as String;
