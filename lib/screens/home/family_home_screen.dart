import 'package:flutter/material.dart';

import '../../core/constants/app_strings.dart';
import '../../widgets/home_nav_tile.dart';
import '../../widgets/role_home_scaffold.dart';
import '../detection/how_it_works_home_tile.dart';
import '../family/family_alerts_home_card.dart';
import '../family/family_links_card.dart';
import '../feed/feed_home_card.dart';
import '../game/game_home_card.dart';
import '../kul/kul_buddy.dart';

class FamilyHomeScreen extends StatelessWidget {
  const FamilyHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Yakınlar çoğunlukla yaşça büyüktür; yazılar en az %15 büyük çizilir.
    return MediaQuery.withClampedTextScaling(
      minScaleFactor: 1.15,
      child: const RoleHomeScaffold(
        title: AppStrings.familyHomeTitle,
        hero: FamilyAlertsHomeCard(),
        overlay: KulBuddy(basePath: '/family'),
        showHowItWorks: false,
        children: [
          HomeNavGrid(
            tiles: [
              FeedHomeCard(basePath: '/family'),
              FamilyLinksCard(),
              HowItWorksHomeTile(),
            ],
          ),
          GameHomeCard(basePath: '/family'),
        ],
      ),
    );
  }
}
