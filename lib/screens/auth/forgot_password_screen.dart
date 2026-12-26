import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/utils/error_message.dart';
import '../../core/utils/snack_bar_helper.dart';
import '../../core/utils/validators.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/email_field.dart';
import '../../widgets/kul_bubble.dart';
import '../../widgets/kul_mascot.dart';
import '../../widgets/loading_button.dart';
import '../../widgets/password_field.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _emailFormKey = GlobalKey<FormState>();
  final _resetFormKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _codeController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  String? _sentToEmail;

  @override
  void dispose() {
    _emailController.dispose();
    _codeController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<bool> _sendCode(String email) async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await ref
        .read(authControllerProvider.notifier)
        .sendPasswordResetCode(email);
    showAppSnackBar(
      messenger,
      ok
          ? 'Kod e-posta adresine gönderildi.'
          : errorMessage(ref.read(authControllerProvider).error),
    );
    return ok;
  }

  Future<void> _submitEmail() async {
    if (!_emailFormKey.currentState!.validate()) return;
    final email = _emailController.text.trim();
    final ok = await _sendCode(email);
    if (ok && mounted) setState(() => _sentToEmail = email);
  }

  Future<void> _submitReset(String email) async {
    if (!_resetFormKey.currentState!.validate()) return;
    final messenger = ScaffoldMessenger.of(context);
    final ok = await ref
        .read(authControllerProvider.notifier)
        .resetPassword(
          email: email,
          code: _codeController.text,
          newPassword: _passwordController.text,
        );
    showAppSnackBar(
      messenger,
      ok
          ? 'Şifren güncellendi.'
          : errorMessage(ref.read(authControllerProvider).error),
    );
  }

  Widget _emailStage(bool isLoading) {
    return Form(
      key: _emailFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const KulBubble(
            mood: KulMood.calm,
            mascotSize: 80,
            text:
                'Hesabına kayıtlı e-posta adresini gir. '
                'Sana 6 haneli bir kod göndereceğiz.',
          ),
          const SizedBox(height: 16),
          EmailField(controller: _emailController),
          const SizedBox(height: 24),
          LoadingButton(
            label: 'Kod gönder',
            isLoading: isLoading,
            onPressed: _submitEmail,
          ),
        ],
      ),
    );
  }

  Widget _resetStage(String email, bool isLoading) {
    return Form(
      key: _resetFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          KulBubble(
            mood: KulMood.calm,
            mascotSize: 80,
            text:
                '$email adresine gönderilen 6 haneli kodu ve yeni şifreni gir.',
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _codeController,
            keyboardType: TextInputType.number,
            maxLength: 6,
            decoration: const InputDecoration(
              labelText: 'Kod',
              prefixIcon: Icon(Icons.pin_outlined),
            ),
            validator: Validators.resetCode,
          ),
          const SizedBox(height: 8),
          PasswordField(
            controller: _passwordController,
            label: 'Yeni şifre',
            helperText: 'En az 8 karakter, en az bir harf ve bir rakam',
            validator: Validators.password,
          ),
          const SizedBox(height: 16),
          PasswordField(
            controller: _confirmController,
            label: 'Yeni şifre tekrar',
            validator: (value) =>
                Validators.passwordConfirm(value, _passwordController.text),
          ),
          const SizedBox(height: 24),
          LoadingButton(
            label: 'Şifreyi güncelle',
            isLoading: isLoading,
            onPressed: () => _submitReset(email),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: isLoading ? null : () => _sendCode(email),
            child: const Text('Kodu tekrar gönder'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(authControllerProvider).isLoading;
    final email = _sentToEmail;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Şifremi unuttum'),
        leading: BackButton(onPressed: () => context.go('/login')),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: email == null
              ? _emailStage(isLoading)
              : _resetStage(email, isLoading),
        ),
      ),
    );
  }
}
