import '../../core/constants/app_strings.dart';
import '../../models/verified_match.dart';

String feedVerifiedByLabel(String? verifiedBy) => verifiedBy == 'analyst'
    ? AppStrings.feedByAnalyst
    : AppStrings.feedByCommunity;

String feedVerificationText(String? verifiedBy, int uniqueReporterCount) =>
    verifiedBy == 'analyst'
    ? AppStrings.feedVerifiedByAnalystText
    : '$uniqueReporterCount ${AppStrings.feedVerifiedByCommunitySuffix}';

String verifiedMatchSubtitle(VerifiedMatch match) =>
    match.verifiedBy == 'analyst'
    ? AppStrings.feedMatchAnalystSubtitle
    : '${match.uniqueReporterCount} ${AppStrings.feedMatchCommunitySuffix}';

String recentVerifiedSubtitle(int count) => count > 0
    ? '${AppStrings.feedRecentSubtitlePrefix} $count '
          '${AppStrings.feedRecentSubtitleSuffix}'
    : AppStrings.feedHomeSubtitleDefault;
