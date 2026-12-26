import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

/// Kart renginde 48×48 yuvarlak ikon düğmesi.
class RoundIconButton extends StatelessWidget {
  const RoundIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.badge,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  /// Sağ üst köşede gösterilir.
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final badge = this.badge;
    final button = Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        shape: BoxShape.circle,
        boxShadow: theme.brightness == Brightness.light
            ? const [
                BoxShadow(
                  color: AppColors.cardShadow,
                  blurRadius: 10,
                  offset: Offset(0, 3),
                ),
              ]
            : null,
      ),
      child: IconButton(
        icon: Icon(icon, size: 22, color: theme.colorScheme.onSurface),
        tooltip: tooltip,
        onPressed: onPressed,
      ),
    );
    if (badge == null) return button;

    return Stack(
      children: [
        button,
        Positioned(top: 4, right: 4, child: IgnorePointer(child: badge)),
      ],
    );
  }
}
