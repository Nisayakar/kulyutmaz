import '../core/constants/app_strings.dart';
import '../models/app_role.dart';
import '../models/kul_answer.dart';

/// Eylemin bu roldeki yolu; yoksa null.
String? kulActionPath(KulAction action, AppRole role) => switch (role) {
  AppRole.user => switch (action) {
    KulAction.analyze => '/home/analyze',
    KulAction.history => '/home/history',
    KulAction.reports => '/home/reports',
    KulAction.feed => '/home/feed',
    KulAction.family => '/home/family',
    KulAction.joinFamily => '/home/join-family',
    KulAction.familyAlerts => null,
    KulAction.settings => '/home/settings',
    KulAction.profile => '/home/profile',
    KulAction.howItWorks => '/how-it-works',
  },
  AppRole.familyViewer => switch (action) {
    KulAction.analyze ||
    KulAction.history ||
    KulAction.reports ||
    KulAction.family => null,
    KulAction.feed => '/family/feed',
    KulAction.joinFamily => '/family/join',
    KulAction.familyAlerts => '/family/alerts',
    KulAction.settings => '/family/settings',
    KulAction.profile => '/family/profile',
    KulAction.howItWorks => '/how-it-works',
  },
  AppRole.admin || AppRole.analyst => null,
};

String kulActionLabel(KulAction action) => switch (action) {
  KulAction.analyze => AppStrings.kulActionAnalyze,
  KulAction.history => AppStrings.kulActionHistory,
  KulAction.reports => AppStrings.kulActionReports,
  KulAction.feed => AppStrings.kulActionFeed,
  KulAction.family => AppStrings.kulActionFamily,
  KulAction.joinFamily => AppStrings.kulActionJoinFamily,
  KulAction.familyAlerts => AppStrings.kulActionFamilyAlerts,
  KulAction.settings => AppStrings.kulActionSettings,
  KulAction.profile => AppStrings.kulActionProfile,
  KulAction.howItWorks => AppStrings.kulActionHowItWorks,
};
