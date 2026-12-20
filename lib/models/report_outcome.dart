import 'campaign_status.dart';

class ReportOutcome {
  const ReportOutcome({
    required this.reportId,
    required this.campaignId,
    required this.status,
    required this.uniqueReporterCount,
    required this.newlyVerified,
  });

  factory ReportOutcome.fromJson(Map<String, dynamic> json) => ReportOutcome(
    reportId: json['report_id'] as String,
    campaignId: json['campaign_id'] as String,
    status: CampaignStatus.fromCode(json['status'] as String?),
    uniqueReporterCount: json['unique_reporter_count'] as int,
    newlyVerified: json['newly_verified'] as bool,
  );

  final String reportId;
  final String campaignId;
  final CampaignStatus status;
  final int uniqueReporterCount;
  final bool newlyVerified;
}
