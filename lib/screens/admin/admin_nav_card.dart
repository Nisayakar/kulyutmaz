import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../widgets/icon_badge.dart';

class AdminNavCard extends StatelessWidget {
  const AdminNavCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.path,
    required this.onReturn,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final String path;

  /// Açılan ekrandan dönülünce çalışır.
  final VoidCallback onReturn;

  @override
  Widget build(BuildContext context) {
    final detail = subtitle;

    return Card(
      child: ListTile(
        leading: IconBadge(icon: icon),
        title: Text(title),
        subtitle: detail == null ? null : Text(detail),
        trailing: const Icon(Icons.chevron_right),
        onTap: () async {
          await context.push(path);
          if (context.mounted) onReturn();
        },
      ),
    );
  }
}
