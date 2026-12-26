import 'package:flutter/material.dart';

import '../core/utils/name_utils.dart';

/// Kişinin baş harflerini gösteren yuvarlak.
class InitialsAvatar extends StatelessWidget {
  const InitialsAvatar({
    super.key,
    required this.name,
    this.size = 44,
    this.fontSize = 14,
    this.background,
    this.foreground,
  });

  final String name;
  final double size;
  final double fontSize;

  /// Verilmezse `primaryContainer`.
  final Color? background;

  /// Verilmezse `onPrimaryContainer`.
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    // Ad yanında yazdığı için harfler ayrıca okunmaz.
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: background ?? colorScheme.primaryContainer,
          shape: BoxShape.circle,
        ),
        child: Text(
          initialsOf(name),
          textScaler: TextScaler.noScaling,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w800,
            color: foreground ?? colorScheme.onPrimaryContainer,
          ),
        ),
      ),
    );
  }
}
