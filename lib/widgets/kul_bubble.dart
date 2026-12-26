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
  });

  final String text;
  final KulMood mood;
  final double mascotSize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        KulMascot(mood: mood, size: mascotSize, showHalo: false),
        const SizedBox(width: 10),
        Flexible(
          child: Padding(
            padding: EdgeInsets.only(bottom: mascotSize * 0.2),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: theme.cardTheme.color,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(18),
                  topRight: Radius.circular(18),
                  bottomRight: Radius.circular(18),
                  bottomLeft: Radius.circular(4),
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
              ),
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
