import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/connection_provider.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';

class StartupScreen extends ConsumerWidget {
  const StartupScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final connection = ref.watch(connectionCheckProvider);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.shield_outlined,
                  size: 72,
                  color: AppColors.primary,
                ),
                const SizedBox(height: 16),
                Text(
                  AppStrings.appName,
                  style: textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  AppStrings.appSubtitle,
                  style: textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                connection.when(
                  skipLoadingOnRefresh: false,
                  loading: () =>
                      const LoadingView(message: AppStrings.checkingConnection),
                  data: (_) => const Column(
                    children: [
                      Icon(Icons.check_circle, color: AppColors.riskLow),
                      SizedBox(height: 8),
                      Text(
                        AppStrings.connectionOk,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                  error: (error, _) => ErrorView(
                    message: error.toString(),
                    onRetry: () => ref.invalidate(connectionCheckProvider),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
