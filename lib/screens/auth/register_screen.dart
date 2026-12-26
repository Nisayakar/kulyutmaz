import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_strings.dart';
import '../../core/utils/error_message.dart';
import '../../core/utils/snack_bar_helper.dart';
import '../../core/utils/validators.dart';
import '../../models/city.dart';
import '../../providers/auth_provider.dart';
import '../../providers/city_provider.dart';
import '../../widgets/email_field.dart';
import '../../widgets/kul_mascot.dart';
import '../../widgets/loading_button.dart';
import '../../widgets/password_field.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  int? _cityId;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final cityId = _cityId;
    if (cityId == null) return;
    final messenger = ScaffoldMessenger.of(context);
    final email = _emailController.text.trim();
    final outcome = await ref
        .read(authControllerProvider.notifier)
        .signUp(
          fullName: _nameController.text,
          email: email,
          password: _passwordController.text,
          cityId: cityId,
        );
    switch (outcome) {
      case SignUpOutcome.needsVerification:
        showAppSnackBar(
          messenger,
          'Doğrulama kodu e-posta adresine gönderildi.',
        );
        if (!mounted) return;
        context.go(
          Uri(
            path: '/verify-email',
            queryParameters: {'email': email},
          ).toString(),
        );
      case SignUpOutcome.signedIn:
        showAppSnackBar(messenger, 'Hesabın oluşturuldu. Hoş geldin!');
      case null:
        showAppSnackBar(
          messenger,
          errorMessage(ref.read(authControllerProvider).error),
        );
    }
  }

  Widget _cityField(AsyncValue<List<City>> cities) {
    return cities.when(
      skipLoadingOnRefresh: false,
      loading: () => const LinearProgressIndicator(),
      error: (error, _) => Row(
        children: [
          Expanded(child: Text(errorMessage(error))),
          TextButton(
            onPressed: () => ref.invalidate(citiesProvider),
            child: const Text(AppStrings.retry),
          ),
        ],
      ),
      data: (list) => DropdownButtonFormField<int>(
        initialValue: _cityId,
        isExpanded: true,
        hint: const Text('Şehrini seç'),
        decoration: const InputDecoration(
          labelText: 'Şehir',
          prefixIcon: Icon(Icons.location_city_outlined),
        ),
        items: [
          for (final city in list)
            DropdownMenuItem<int>(
              value: city.id,
              child: Text(city.name, overflow: TextOverflow.ellipsis),
            ),
        ],
        onChanged: (value) => setState(() => _cityId = value),
        validator: Validators.requiredSelection,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(authControllerProvider).isLoading;
    final cities = ref.watch(citiesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kayıt ol'),
        leading: BackButton(onPressed: () => context.go('/login')),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Center(
                  child: KulMascot(
                    mood: KulMood.happy,
                    size: 104,
                    showHalo: false,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  AppStrings.registerWelcome,
                  style: Theme.of(context).textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  AppStrings.registerWelcomeBody,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Ad soyad',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  validator: Validators.fullName,
                ),
                const SizedBox(height: 16),
                EmailField(controller: _emailController),
                const SizedBox(height: 16),
                _cityField(cities),
                const SizedBox(height: 16),
                PasswordField(
                  controller: _passwordController,
                  label: 'Şifre',
                  helperText: 'En az 8 karakter, en az bir harf ve bir rakam',
                  validator: Validators.password,
                ),
                const SizedBox(height: 16),
                PasswordField(
                  controller: _confirmController,
                  label: 'Şifre tekrar',
                  validator: (value) => Validators.passwordConfirm(
                    value,
                    _passwordController.text,
                  ),
                ),
                const SizedBox(height: 24),
                LoadingButton(
                  label: 'Kayıt ol',
                  isLoading: isLoading,
                  onPressed: _submit,
                ),
                const SizedBox(height: 16),
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const Text('Zaten hesabın var mı?'),
                    TextButton(
                      onPressed: () => context.go('/login'),
                      child: const Text('Giriş yap'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
