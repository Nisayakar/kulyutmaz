import 'package:flutter/material.dart';

import '../../widgets/role_home_scaffold.dart';
import '../feed/feed_home_card.dart';

class FamilyHomeScreen extends StatelessWidget {
  const FamilyHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const RoleHomeScaffold(
      title: 'Aile Ekranı',
      children: [FeedHomeCard(basePath: '/family')],
    );
  }
}
