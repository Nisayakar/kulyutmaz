import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_strings.dart';
import '../../core/utils/error_message.dart';
import '../../core/utils/snack_bar_helper.dart';
import '../../core/utils/validators.dart';
import '../../providers/profile_provider.dart';
import '../../widgets/kul_bubble.dart';
import '../../widgets/kul_mascot.dart';
import '../../widgets/loading_button.dart';
import '../../widgets/password_field.dart';

class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key, required this.basePath});

  final String basePath;

  @override
  ConsumerState<ChangePasswordScreen> createState() =>
      _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    try {
      await ref
          .read(profileRepositoryProvider)
          .changePassword(
            currentPassword: _currentController.text,
            newPassword: _newController.text,
          );
      showAppSnackBar(messenger, AppStrings.passwordChanged);
      if (mounted) context.pop();
    } catch (error) {
      showAppSnackBar(messenger, errorMessage(error));
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.changePasswordTitle)),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const KulBubble(
                  mood: KulMood.calm,
                  mascotSize: 72,
                  text: AppStrings.changePasswordIntro,
                ),
                const SizedBox(height: 16),
                PasswordField(
                  controller: _currentController,
                  label: AppStrings.currentPasswordLabel,
                  validator: Validators.loginPassword,
                ),
                const SizedBox(height: 12),
                PasswordField(
                  controller: _newController,
                  label: AppStrings.newPasswordLabel,
                  validator: Validators.password,
                ),
                const SizedBox(height: 12),
                PasswordField(
                  controller: _confirmController,
                  label: AppStrings.newPasswordConfirmLabel,
                  validator: (value) =>
                      Validators.passwordConfirm(value, _newController.text),
                ),
                const SizedBox(height: 24),
                LoadingButton(
                  label: AppStrings.changePasswordButton,
                  isLoading: _saving,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
