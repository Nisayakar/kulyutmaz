import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/auth_provider.dart';
import '../../screens/account/change_password_screen.dart';
import '../../screens/account/notifications_screen.dart';
import '../../screens/account/profile_screen.dart';
import '../../screens/account/settings_screen.dart';
import '../../screens/admin/admin_audit_screen.dart';
import '../../screens/admin/admin_brand_edit_screen.dart';
import '../../screens/admin/admin_brands_screen.dart';
import '../../screens/admin/admin_categories_screen.dart';
import '../../screens/admin/admin_game_fake_edit_screen.dart';
import '../../screens/admin/admin_game_fakes_screen.dart';
import '../../screens/admin/admin_kul_answer_edit_screen.dart';
import '../../screens/admin/admin_kul_answers_screen.dart';
import '../../screens/admin/admin_rule_edit_screen.dart';
import '../../screens/admin/admin_rules_screen.dart';
import '../../screens/admin/admin_suggestions_screen.dart';
import '../../screens/admin/admin_user_detail_screen.dart';
import '../../screens/admin/admin_users_screen.dart';
import '../../screens/analysis/analysis_history_screen.dart';
import '../../screens/analysis/analysis_result_screen.dart';
import '../../screens/analysis/analyze_screen.dart';
import '../../screens/analyst/appeal_queue_screen.dart';
import '../../screens/analyst/appeal_review_screen.dart';
import '../../screens/analyst/campaign_queue_screen.dart';
import '../../screens/analyst/campaign_review_screen.dart';
import '../../screens/analyst/my_suggestions_screen.dart';
import '../../screens/appeal/appeal_screen.dart';
import '../../screens/auth/forgot_password_screen.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/auth/register_screen.dart';
import '../../screens/auth/splash_screen.dart';
import '../../screens/auth/suspended_screen.dart';
import '../../screens/auth/verify_email_screen.dart';
import '../../screens/detection/how_it_works_screen.dart';
import '../../screens/family/family_alerts_screen.dart';
import '../../screens/family/family_screen.dart';
import '../../screens/family/join_family_screen.dart';
import '../../screens/family/sent_family_alerts_screen.dart';
import '../../screens/feed/feed_detail_screen.dart';
import '../../screens/feed/feed_screen.dart';
import '../../screens/game/game_screen.dart';
import '../../screens/home/admin_home_screen.dart';
import '../../screens/home/analyst_home_screen.dart';
import '../../screens/home/family_home_screen.dart';
import '../../screens/home/user_home_screen.dart';
import '../../screens/kul/kul_sheet_page.dart';
import '../../screens/kul/kul_voice_mode_screen.dart';
import '../../screens/report/my_reports_screen.dart';
import '../../screens/report/report_preview_screen.dart';
import 'redirect_rules.dart';

class _RouterRefresh extends ChangeNotifier {
  void refresh() => notifyListeners();
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final refresh = _RouterRefresh();
  ref.listen(authStateProvider, (_, _) => refresh.refresh());
  ref.listen(roleStateProvider, (_, _) => refresh.refresh());
  ref.listen(passwordResetInProgressProvider, (_, _) => refresh.refresh());

  final router = GoRouter(
    initialLocation: '/',
    refreshListenable: refresh,
    redirect: (context, state) {
      final roleAsync = ref.read(roleStateProvider);
      final isLoggedIn = ref.read(authRepositoryProvider).currentUser != null;
      return resolveRedirect(
        location: state.uri.path,
        isLoggedIn: isLoggedIn,
        isRoleLoading:
            (roleAsync.isLoading && !roleAsync.hasValue) || roleAsync.hasError,
        roleState: roleAsync.value,
        isResettingPassword: ref.read(passwordResetInProgressProvider),
      );
    },
    routes: [
      GoRoute(path: '/', builder: (context, state) => const SplashScreen()),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/verify-email',
        redirect: (context, state) =>
            (state.uri.queryParameters['email'] ?? '').isEmpty
            ? '/login'
            : null,
        builder: (context, state) =>
            VerifyEmailScreen(email: state.uri.queryParameters['email']!),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const UserHomeScreen(),
      ),
      GoRoute(
        path: '/home/analyze',
        builder: (context, state) => const AnalyzeScreen(),
      ),
      GoRoute(
        path: '/home/result/:id',
        builder: (context, state) =>
            AnalysisResultScreen(id: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/home/history',
        builder: (context, state) => const AnalysisHistoryScreen(),
      ),
      GoRoute(
        path: '/home/report/:id',
        builder: (context, state) =>
            ReportPreviewScreen(id: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/home/appeal/:id',
        builder: (context, state) =>
            AppealScreen(id: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/home/reports',
        builder: (context, state) => MyReportsScreen(
          initialTab: state.uri.queryParameters['tab'] == 'appeals' ? 1 : 0,
        ),
      ),
      GoRoute(
        path: '/home/feed',
        builder: (context, state) => const FeedScreen(basePath: '/home'),
      ),
      GoRoute(
        path: '/home/feed/:id',
        builder: (context, state) =>
            FeedDetailScreen(id: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/home/family',
        builder: (context, state) => const FamilyScreen(),
      ),
      GoRoute(
        path: '/home/family/sent',
        builder: (context, state) => const SentFamilyAlertsScreen(),
      ),
      GoRoute(
        path: '/home/join-family',
        builder: (context, state) => const JoinFamilyScreen(basePath: '/home'),
      ),
      GoRoute(
        path: '/home/kul',
        pageBuilder: (context, state) =>
            KulSheetPage(key: state.pageKey, basePath: '/home'),
      ),
      GoRoute(
        path: '/home/kul/sesli',
        builder: (context, state) =>
            const KulVoiceModeScreen(basePath: '/home'),
      ),
      GoRoute(
        path: '/home/oyun',
        builder: (context, state) => const GameScreen(basePath: '/home'),
      ),
      GoRoute(
        path: '/analyst',
        builder: (context, state) => const AnalystHomeScreen(),
      ),
      GoRoute(
        path: '/analyst/queue',
        builder: (context, state) => const CampaignQueueScreen(),
      ),
      GoRoute(
        path: '/analyst/campaign/:id',
        builder: (context, state) =>
            CampaignReviewScreen(id: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/analyst/appeals',
        builder: (context, state) => const AppealQueueScreen(),
      ),
      GoRoute(
        path: '/analyst/appeal/:id',
        builder: (context, state) =>
            AppealReviewScreen(id: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/analyst/suggestions',
        builder: (context, state) => const MySuggestionsScreen(),
      ),
      GoRoute(
        path: '/admin',
        builder: (context, state) => const AdminHomeScreen(),
      ),
      GoRoute(
        path: '/admin/users',
        builder: (context, state) => const AdminUsersScreen(),
      ),
      GoRoute(
        path: '/admin/user/:id',
        builder: (context, state) =>
            AdminUserDetailScreen(id: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/admin/suggestions',
        builder: (context, state) => const AdminSuggestionsScreen(),
      ),
      GoRoute(
        path: '/admin/rules',
        builder: (context, state) => const AdminRulesScreen(),
      ),
      GoRoute(
        path: '/admin/rule/:id',
        builder: (context, state) =>
            AdminRuleEditScreen(id: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/admin/brands',
        builder: (context, state) => const AdminBrandsScreen(),
      ),
      GoRoute(
        path: '/admin/brand/:id',
        builder: (context, state) =>
            AdminBrandEditScreen(id: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/admin/categories',
        builder: (context, state) => const AdminCategoriesScreen(),
      ),
      GoRoute(
        path: '/admin/audit',
        builder: (context, state) => const AdminAuditScreen(),
      ),
      GoRoute(
        path: '/admin/kul',
        builder: (context, state) => const AdminKulAnswersScreen(),
      ),
      GoRoute(
        path: '/admin/kul/:id',
        builder: (context, state) =>
            AdminKulAnswerEditScreen(id: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/admin/oyun',
        builder: (context, state) => const AdminGameFakesScreen(),
      ),
      GoRoute(
        path: '/admin/oyun/:id',
        builder: (context, state) =>
            AdminGameFakeEditScreen(id: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/family',
        builder: (context, state) => const FamilyHomeScreen(),
      ),
      GoRoute(
        path: '/family/feed',
        builder: (context, state) => const FeedScreen(basePath: '/family'),
      ),
      GoRoute(
        path: '/family/feed/:id',
        builder: (context, state) =>
            FeedDetailScreen(id: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/family/alerts',
        builder: (context, state) => const FamilyAlertsScreen(),
      ),
      GoRoute(
        path: '/family/join',
        builder: (context, state) =>
            const JoinFamilyScreen(basePath: '/family'),
      ),
      GoRoute(
        path: '/family/kul',
        pageBuilder: (context, state) =>
            KulSheetPage(key: state.pageKey, basePath: '/family'),
      ),
      GoRoute(
        path: '/family/kul/sesli',
        builder: (context, state) =>
            const KulVoiceModeScreen(basePath: '/family'),
      ),
      GoRoute(
        path: '/family/oyun',
        builder: (context, state) => const GameScreen(basePath: '/family'),
      ),
      for (final base in ['/home', '/analyst', '/admin', '/family']) ...[
        GoRoute(
          path: '$base/notifications',
          builder: (context, state) => NotificationsScreen(basePath: base),
        ),
        GoRoute(
          path: '$base/profile',
          builder: (context, state) => ProfileScreen(basePath: base),
        ),
        GoRoute(
          path: '$base/profile/password',
          builder: (context, state) => ChangePasswordScreen(basePath: base),
        ),
        GoRoute(
          path: '$base/settings',
          builder: (context, state) => SettingsScreen(basePath: base),
        ),
      ],
      GoRoute(
        path: '/how-it-works',
        builder: (context, state) => const HowItWorksScreen(),
      ),
      GoRoute(
        path: '/suspended',
        builder: (context, state) => const SuspendedScreen(),
      ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});
