import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_strings.dart';
import '../../core/theme/risk_colors.dart';
import '../../models/risk_level.dart';
import '../../providers/family_provider.dart';
import '../../services/family_format.dart';
import '../../widgets/hero_card.dart';
import '../../widgets/kul_mascot.dart';
import '../../widgets/pulse_dot.dart';

/// Aile üyesinin karşılama kartı: okunmamış uyarı varsa alarm görünümündedir.
class FamilyAlertsHomeCard extends ConsumerWidget {
  const FamilyAlertsHomeCard({super.key});

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    await context.push('/family/alerts');
    if (context.mounted) ref.invalidate(unreadFamilyAlertCountProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread = ref.watch(unreadFamilyAlertCountProvider);
    final count = unread.hasError ? null : unread.value;

    return count != null && count > 0
        ? _alarmCard(context, ref, count)
        : _calmCard(context, ref);
  }

  Widget _alarmCard(BuildContext context, WidgetRef ref, int count) {
    final theme = Theme.of(context);
    final color = riskLevelColor(context, RiskLevel.high);
    final radius = BorderRadius.circular(30);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.18),
            blurRadius: 30,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Material(
        color: theme.cardTheme.color,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: color, width: 3),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: () => _open(context, ref),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    PulseDot(color: color, size: 12),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        AppStrings.familyAlertsCardTitle,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: color,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const KulMascot(
                      mood: KulMood.alarm,
                      size: 84,
                      showHalo: false,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        familyAlertsSubtitle(count),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: theme.colorScheme.onSurface,
                    foregroundColor: theme.colorScheme.surface,
                    minimumSize: const Size(64, 60),
                    textStyle: const TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  onPressed: () => _open(context, ref),
                  child: const Text(AppStrings.familyAlertsOpen),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _calmCard(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;

    return Stack(
      children: [
        HeroCard(
          // Uzun kelimeler büyük yazıda ortadan bölünmesin.
          trailingSpace: 104,
          trailing: const KulMascot(
            mood: KulMood.happy,
            size: 120,
            showHalo: false,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.familyAlertsCardTitle,
                style: textTheme.titleLarge?.copyWith(color: Colors.white),
              ),
              const SizedBox(height: 8),
              const Text(
                AppStrings.familyAlertsCalm,
                style: TextStyle(fontSize: 16),
              ),
            ],
          ),
        ),
        // Dokunma dalgası kartın zemininin üstünde görünsün.
        Positioned.fill(
          child: Material(
            type: MaterialType.transparency,
            child: Semantics(
              button: true,
              child: InkWell(
                borderRadius: BorderRadius.circular(28),
                onTap: () => _open(context, ref),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
