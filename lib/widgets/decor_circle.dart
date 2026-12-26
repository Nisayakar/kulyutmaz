import 'package:flutter/material.dart';

/// Giriş öncesi ekranların arka plan süsü.
class DecorCircle extends StatelessWidget {
  const DecorCircle({super.key, required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ExcludeSemantics(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        ),
      ),
    );
  }
}
