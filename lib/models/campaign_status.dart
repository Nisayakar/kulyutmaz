import '../core/constants/app_strings.dart';

enum CampaignStatus {
  pending('pending', AppStrings.campaignPending),
  verified('verified', AppStrings.campaignVerified),
  safe('safe', AppStrings.campaignSafe);

  const CampaignStatus(this.code, this.label);

  final String code;
  final String label;

  static CampaignStatus fromCode(String? code) =>
      values.where((status) => status.code == code).firstOrNull ?? pending;
}
