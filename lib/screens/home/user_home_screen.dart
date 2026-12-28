import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_strings.dart';
import '../../models/analysis_source.dart';
import '../../providers/analysis_provider.dart';
import '../../widgets/home_nav_tile.dart';
import '../../widgets/role_home_scaffold.dart';
import '../../widgets/sms_protection_card.dart';
import '../../widgets/user_bottom_nav.dart';
import '../analysis/analysis_actions.dart';
import '../analysis/recent_analyses_section.dart';
import '../detection/how_it_works_home_tile.dart';
import '../family/family_home_card.dart';
import '../feed/feed_home_card.dart';
import '../game/game_home_card.dart';
import '../kul/kul_buddy.dart';
import '../report/my_reports_home_tile.dart';

class UserHomeScreen extends ConsumerStatefulWidget {
  const UserHomeScreen({super.key});

  @override
  ConsumerState<UserHomeScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends ConsumerState<UserHomeScreen> {
  final _subscriptions = <ProviderSubscription<String?>>[];

  @override
  void initState() {
    super.initState();
    // `ref.listen`, ekranın üstünde başka ekran varken duraklatılır; paylaşım
    // ve bildirim dokunuşu o sırada da karşılanmalıdır.
    final container = ProviderScope.containerOf(context, listen: false);
    for (final provider in [
      pendingSharedTextProvider,
      pendingResultIdProvider,
    ]) {
      _subscriptions.add(
        container.listen(provider, (_, value) {
          if (value != null) scheduleMicrotask(_handlePending);
        }),
      );
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _handlePending());
  }

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      subscription.close();
    }
    super.dispose();
  }

  Future<void> _handlePending() async {
    if (!mounted) return;
    final text = ref.read(pendingSharedTextProvider.notifier).take();
    if (text != null) {
      await runAnalysisAndOpenResult(
        context,
        ref,
        text: text,
        source: AnalysisSource.share,
      );
    }
    if (!mounted) return;
    final id = ref.read(pendingResultIdProvider.notifier).take();
    if (id != null) unawaited(context.push('/home/result/$id'));
  }

  @override
  Widget build(BuildContext context) {
    return RoleHomeScaffold(
      title: AppStrings.appName,
      hero: const SmsProtectionCard(),
      bottomNavigationBar: const UserBottomNav(current: UserTab.home),
      overlay: const KulBuddy(basePath: '/home'),
      showHowItWorks: false,
      children: const [
        RecentAnalysesSection(),
        HomeNavGrid(
          tiles: [
            MyReportsHomeTile(),
            FeedHomeCard(basePath: '/home'),
            FamilyHomeCard(),
            HowItWorksHomeTile(),
          ],
        ),
        GameHomeCard(basePath: '/home'),
      ],
    );
  }
}
