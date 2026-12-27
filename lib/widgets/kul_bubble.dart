import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import 'kul_mascot.dart';

/// Kül'ün konuşma balonu.
class KulBubble extends StatelessWidget {
  const KulBubble({
    super.key,
    required this.text,
    required this.mood,
    this.mascotSize = 96,
    this.showMascot = true,
  });

  final String text;
  final KulMood mood;
  final double mascotSize;

  /// `false` ise Kül yerine aynı genişlikte boşluk bırakılır.
  final bool showMascot;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (showMascot)
          KulMascot(mood: mood, size: mascotSize, showHalo: false)
        else
          SizedBox(width: mascotSize),
        const SizedBox(width: 10),
        Flexible(
          child: Padding(
            padding: EdgeInsets.only(bottom: mascotSize * 0.2),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: kulBubbleDecoration(theme, tailLeft: true),
              child: Text(
                text,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Kül'ün balonunun görünümü; sivri köşe Kül'ün olduğu alt köşededir.
BoxDecoration kulBubbleDecoration(ThemeData theme, {required bool tailLeft}) {
  const round = Radius.circular(18);
  const tail = Radius.circular(4);
  return BoxDecoration(
    color: theme.cardTheme.color,
    borderRadius: BorderRadius.only(
      topLeft: round,
      topRight: round,
      bottomRight: tailLeft ? round : tail,
      bottomLeft: tailLeft ? tail : round,
    ),
    boxShadow: theme.brightness == Brightness.light
        ? const [
            BoxShadow(
              color: AppColors.cardShadow,
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ]
        : null,
  );
}
