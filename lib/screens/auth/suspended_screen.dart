import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/risk_colors.dart';
import '../../core/utils/error_message.dart';
import '../../core/utils/snack_bar_helper.dart';
import '../../models/risk_level.dart';
import '../../providers/auth_provider.dart';

class SuspendedScreen extends ConsumerWidget {
  const SuspendedScreen({super.key});

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await ref.read(authControllerProvider.notifier).signOut();
    if (!ok) {
      showAppSnackBar(
        messenger,
        errorMessage(ref.read(authControllerProvider).error),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.block,
                  size: 72,
                  color: riskLevelColor(context, RiskLevel.high),
                ),
                const SizedBox(height: 16),
                Text(
                  'Hesabın askıya alındı',
                  style: theme.textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Daha fazla bilgi için uygulama yöneticisiyle iletişime geç.',
                  style: theme.textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () => _signOut(context, ref),
                  child: const Text('Çıkış yap'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
