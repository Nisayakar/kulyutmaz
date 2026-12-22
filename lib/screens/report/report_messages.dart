import '../../core/constants/app_strings.dart';
import '../../models/appeal_status.dart';
import '../../models/campaign_status.dart';
import '../../models/report_outcome.dart';

String reportOutcomeMessage(ReportOutcome outcome) {
  if (outcome.newlyVerified) return AppStrings.reportSentNewlyVerified;
  return switch (outcome.status) {
    CampaignStatus.verified => AppStrings.reportSentVerified,
    CampaignStatus.safe => AppStrings.reportSentSafe,
    CampaignStatus.pending => AppStrings.reportSentPending,
  };
}

String campaignStatusExplanation(CampaignStatus status, String? verifiedBy) =>
    switch (status) {
      CampaignStatus.pending => AppStrings.campaignPendingExplanation,
      CampaignStatus.verified =>
        verifiedBy == 'analyst'
            ? AppStrings.campaignAnalystVerifiedExplanation
            : AppStrings.campaignCommunityVerifiedExplanation,
      CampaignStatus.safe => AppStrings.campaignSafeExplanation,
    };

String appealStatusExplanation(AppealStatus status) => switch (status) {
  AppealStatus.open => AppStrings.appealOpenExplanation,
  AppealStatus.accepted => AppStrings.appealAcceptedExplanation,
  AppealStatus.rejected => AppStrings.appealRejectedExplanation,
};
