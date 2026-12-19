import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/error_message.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/app_brand_header.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';

class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roleState = ref.watch(roleStateProvider);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const AppBrandHeader(logoSize: 120),
                const SizedBox(height: 32),
                if (roleState.hasError)
                  ErrorView(
                    message: errorMessage(roleState.error),
                    onRetry: () => ref.invalidate(roleStateProvider),
                  )
                else
                  const LoadingView(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
