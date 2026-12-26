import 'package:flutter/material.dart';

/// Aşağı çekilerek yenilenen, kartlar arasında boşluk bırakan liste.
class AdminRefreshList extends StatelessWidget {
  const AdminRefreshList({
    super.key,
    required this.onRefresh,
    required this.children,
    this.bottomSpace = 0,
    this.padding = const EdgeInsets.all(16),
    this.spacing = 8,
  });

  final Future<void> Function() onRefresh;
  final List<Widget> children;

  /// Yüzen düğmenin kartları kapatmaması için liste sonundaki boşluk.
  final double bottomSpace;

  final EdgeInsets padding;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: padding + EdgeInsets.only(bottom: bottomSpace),
        itemCount: children.length,
        separatorBuilder: (_, _) => SizedBox(height: spacing),
        itemBuilder: (context, index) => children[index],
      ),
    );
  }
}
