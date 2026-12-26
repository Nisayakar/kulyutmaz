import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_strings.dart';
import '../../core/errors/app_exception.dart';
import '../../core/utils/error_message.dart';
import '../../core/utils/snack_bar_helper.dart';
import '../../core/utils/validators.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/decor_circle.dart';
import '../../widgets/email_field.dart';
import '../../widgets/kul_mascot.dart';
import '../../widgets/loading_button.dart';
import '../../widgets/password_field.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final messenger = ScaffoldMessenger.of(context);
    final controller = ref.read(authControllerProvider.notifier);
    final email = _emailController.text.trim();
    final ok = await controller.signIn(
      email: email,
      password: _passwordController.text,
    );
    if (ok) return;
    final error = ref.read(authControllerProvider).error;
    if (error is! EmailNotConfirmedException) {
      showAppSnackBar(messenger, errorMessage(error));
      return;
    }
    // Yeni kod gönderilemese de kullanıcı doğrulama ekranına geçer.
    await controller.resendSignupCode(email);
    showAppSnackBar(
      messenger,
      'E-posta adresin henüz doğrulanmadı. Yeni bir kod gönderdik.',
    );
    if (!mounted) return;
    context.go(
      Uri(path: '/verify-email', queryParameters: {'email': email}).toString(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(authControllerProvider).isLoading;

    final theme = Theme.of(context);

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            top: -230,
            left: -100,
            right: -100,
            child: Center(
              child: DecorCircle(
                size: 420,
                color: theme.colorScheme.primaryContainer,
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Center(
                      child: KulMascot(
                        mood: KulMood.calm,
                        size: 140,
                        showHalo: false,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      AppStrings.loginWelcome,
                      style: theme.textTheme.headlineMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      AppStrings.loginWelcomeBody,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 28),
                    EmailField(controller: _emailController),
                    const SizedBox(height: 16),
                    PasswordField(
                      controller: _passwordController,
                      label: 'Şifre',
                      validator: Validators.loginPassword,
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => context.go('/forgot-password'),
                        child: const Text('Şifremi unuttum'),
                      ),
                    ),
                    const SizedBox(height: 16),
                    LoadingButton(
                      label: 'Giriş yap',
                      isLoading: isLoading,
                      onPressed: _submit,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        const Text('Hesabın yok mu?'),
                        TextButton(
                          onPressed: () => context.go('/register'),
                          child: const Text('Kayıt ol'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
