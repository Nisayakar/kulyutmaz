import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

/// `ink`, tehlike anlatan kartlardaki koyu tondur.
enum HeroTone { brand, ink }

class HeroCard extends StatelessWidget {
  const HeroCard({
    super.key,
    required this.child,
    this.trailing,
    this.footer,
    this.tone = HeroTone.brand,
    this.trailingSpace = 140,
  });

  final Widget child;

  /// Sağ alt köşeye yerleştirilen süs öğesi (ör. maskot).
  final Widget? trailing;

  /// Maskotun altında kartın tüm genişliğini kullanan satır.
  final Widget? footer;

  final HeroTone tone;

  /// Süs öğesi varken içeriğin sağında boş bırakılan genişlik.
  final double trailingSpace;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final trailing = this.trailing;
    final footer = this.footer;
    final body = Stack(
      clipBehavior: Clip.none,
      fit: StackFit.passthrough,
      children: [
        ConstrainedBox(
          // Kısa içerikte maskotun başı kesilmesin.
          constraints: BoxConstraints(minHeight: trailing == null ? 0 : 128),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              20,
              trailing == null ? 20 : trailingSpace,
              footer == null ? 20 : 0,
            ),
            child: child,
          ),
        ),
        if (trailing != null) Positioned(right: 4, bottom: -6, child: trailing),
      ],
    );

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: switch (tone) {
          _ when isDark => AppColors.heroDark,
          HeroTone.brand => theme.colorScheme.primary,
          HeroTone.ink => AppColors.lightText,
        },
        borderRadius: BorderRadius.circular(28),
        border: isDark ? Border.all(color: AppColors.heroDarkBorder) : null,
      ),
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          Positioned(
            top: -40,
            right: -40,
            child: Container(
              width: 190,
              height: 190,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.12),
              ),
            ),
          ),
          DefaultTextStyle.merge(
            style: const TextStyle(color: Colors.white),
            child: IconTheme.merge(
              data: const IconThemeData(color: Colors.white),
              child: footer == null
                  ? body
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        body,
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                          child: footer,
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
