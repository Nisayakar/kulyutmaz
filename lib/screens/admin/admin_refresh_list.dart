import 'package:flutter/material.dart';

/// Aşağı çekilerek yenilenen, kartlar arasında boşluk bırakan liste.
class AdminRefreshList extends StatelessWidget {
  const AdminRefreshList({
    super.key,
    required this.onRefresh,
    required this.children,
    this.bottomSpace = 0,
  });

  final Future<void> Function() onRefresh;
  final List<Widget> children;

  /// Yüzen düğmenin kartları kapatmaması için liste sonundaki boşluk.
  final double bottomSpace;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottomSpace),
        itemCount: children.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, index) => children[index],
      ),
    );
  }
}
