import 'package:flutter/material.dart';

class IconBadge extends StatelessWidget {
  const IconBadge({
    super.key,
    required this.icon,
    this.background,
    this.foreground,
    this.size = 44,
  });

  final IconData icon;
  final double size;

  /// Verilmezse `primaryContainer`.
  final Color? background;

  /// Verilmezse `onPrimaryContainer`.
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background ?? colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(
        icon,
        size: 24,
        color: foreground ?? colorScheme.onPrimaryContainer,
      ),
    );
  }
}
