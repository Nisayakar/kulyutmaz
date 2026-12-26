import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../widgets/home_nav_tile.dart';

class AdminNavCard extends StatelessWidget {
  const AdminNavCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.path,
    required this.onReturn,
    this.iconBackground,
    this.iconForeground,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final String path;

  /// Açılan ekrandan dönülünce çalışır.
  final VoidCallback onReturn;

  final Color? iconBackground;
  final Color? iconForeground;

  @override
  Widget build(BuildContext context) {
    return HomeNavTile(
      icon: icon,
      title: title,
      subtitle: subtitle,
      iconBackground: iconBackground,
      iconForeground: iconForeground,
      onTap: () async {
        await context.push(path);
        if (context.mounted) onReturn();
      },
    );
  }
}
