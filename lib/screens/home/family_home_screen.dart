import 'package:flutter/material.dart';

import '../../core/constants/app_strings.dart';
import '../../widgets/role_home_scaffold.dart';
import '../family/family_alerts_home_card.dart';
import '../family/family_links_card.dart';
import '../feed/feed_home_card.dart';

class FamilyHomeScreen extends StatelessWidget {
  const FamilyHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const RoleHomeScaffold(
      title: AppStrings.familyHomeTitle,
      children: [
        FamilyAlertsHomeCard(),
        FeedHomeCard(basePath: '/family'),
        FamilyLinksCard(),
      ],
    );
  }
}
