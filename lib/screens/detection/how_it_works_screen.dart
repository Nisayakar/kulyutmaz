import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_strings.dart';
import '../../core/theme/risk_colors.dart';
import '../../core/utils/points_formatter.dart';
import '../../core/utils/error_message.dart';
import '../../models/detection_rule.dart';
import '../../models/risk_level.dart';
import '../../models/rule_set.dart';
import '../../providers/rule_set_provider.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/empty_view.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/risk_level_chip.dart';

class HowItWorksScreen extends ConsumerWidget {
  const HowItWorksScreen({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    try {
      final _ = await ref.refresh(ruleSetProvider.future);
    } catch (_) {
      // Hata, provider durumu üzerinden ErrorView ile gösterilir.
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ruleSet = ref.watch(ruleSetProvider);

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.howItWorksTitle)),
      body: SafeArea(
        child: ruleSet.when(
          // Aşağı çekerken içerik kalır; "Tekrar dene"de yükleniyor görünür.
          skipLoadingOnRefresh: !ruleSet.hasError,
          loading: () => const LoadingView(),
          error: (error, _) => ErrorView(
            message: errorMessage(error),
            onRetry: () => ref.invalidate(ruleSetProvider),
          ),
          data: (data) => _content(context, ref, data),
        ),
      ),
    );
  }

  Widget _content(BuildContext context, WidgetRef ref, RuleSet ruleSet) {
    final rules = [
      for (final rule in ruleSet.rules)
        if (rule.isActive) rule,
    ];
    rules.sort((a, b) {
      final byWeight = b.weight.compareTo(a.weight);
      return byWeight != 0 ? byWeight : a.id.compareTo(b.id);
    });
    if (rules.isEmpty) {
      return const EmptyView(
        message: AppStrings.noActiveRules,
        icon: Icons.rule,
      );
    }

    final textTheme = Theme.of(context).textTheme;

    return RefreshIndicator(
      onRefresh: () => _refresh(ref),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const AppLogo(size: 40),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          AppStrings.howItWorksIntroTitle,
                          style: textTheme.titleMedium,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    AppStrings.howItWorksIntroBody,
                    style: textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(AppStrings.riskLevelsTitle, style: textTheme.titleMedium),
          const SizedBox(height: 8),
          _riskRow(context, RiskLevel.low, AppStrings.riskRangeLow),
          const SizedBox(height: 8),
          _riskRow(context, RiskLevel.medium, AppStrings.riskRangeMedium),
          const SizedBox(height: 8),
          _riskRow(context, RiskLevel.high, AppStrings.riskRangeHigh),
          const SizedBox(height: 24),
          Text(AppStrings.rulesTitle, style: textTheme.titleMedium),
          const SizedBox(height: 8),
          for (final rule in rules) _ruleCard(context, rule),
          const SizedBox(height: 16),
          Text(
            '${AppStrings.ruleSetVersion}: ${ruleSet.version}',
            style: textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _riskRow(BuildContext context, RiskLevel level, String range) {
    return Row(
      children: [
        RiskLevelChip(level: level),
        const SizedBox(width: 12),
        Expanded(
          child: Text(range, style: Theme.of(context).textTheme.bodyMedium),
        ),
      ],
    );
  }

  Widget _ruleCard(BuildContext context, DetectionRule rule) {
    final isNegative = rule.weight < 0;
    return Card(
      child: ListTile(
        title: Text(rule.name),
        subtitle: Text(rule.description),
        trailing: Text(
          formatPoints(rule.weight),
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: riskLevelColor(
              context,
              isNegative ? RiskLevel.low : RiskLevel.high,
            ),
          ),
        ),
      ),
    );
  }
}
