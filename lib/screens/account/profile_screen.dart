import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_strings.dart';
import '../../core/utils/error_message.dart';
import '../../core/utils/snack_bar_helper.dart';
import '../../core/utils/validators.dart';
import '../../models/city.dart';
import '../../models/user_profile.dart';
import '../../providers/auth_provider.dart';
import '../../providers/city_provider.dart';
import '../../providers/profile_provider.dart';
import '../../widgets/error_view.dart';
import '../../widgets/icon_badge.dart';
import '../../widgets/loading_button.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/section_title.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key, required this.basePath});

  final String basePath;

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  TextEditingController? _nameController;
  int? _cityId;
  bool _saving = false;

  @override
  void dispose() {
    _nameController?.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final messenger = ScaffoldMessenger.of(context);
    final container = ProviderScope.containerOf(context, listen: false);
    setState(() => _saving = true);
    try {
      await ref
          .read(profileRepositoryProvider)
          .updateProfile(fullName: _nameController!.text, cityId: _cityId!);
      container.invalidate(currentProfileProvider);
      showAppSnackBar(messenger, AppStrings.profileSaved);
    } catch (error) {
      showAppSnackBar(messenger, errorMessage(error));
    }
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(currentProfileProvider);
    final cities = ref.watch(citiesProvider);

    Widget errorView(Object error, StackTrace _) => ErrorView(
      message: errorMessage(error),
      onRetry: () => ref
        ..invalidate(currentProfileProvider)
        ..invalidate(citiesProvider),
    );

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.profileTitle)),
      body: SafeArea(
        child: profile.when(
          // Oturum yenilenince form ve yazılanlar korunur.
          skipLoadingOnReload: true,
          skipLoadingOnRefresh: !profile.hasError,
          loading: () => const LoadingView(),
          error: errorView,
          data: (data) => data == null
              ? const LoadingView()
              : cities.when(
                  skipLoadingOnRefresh: !cities.hasError,
                  loading: () => const LoadingView(),
                  error: errorView,
                  data: (list) => _content(data, list),
                ),
        ),
      ),
    );
  }

  Widget _content(UserProfile profile, List<City> cities) {
    final textTheme = Theme.of(context).textTheme;
    final email = ref.watch(authRepositoryProvider).currentUser?.email;
    final role = ref.watch(roleStateProvider).value?.role;
    final nameController = _nameController ??= TextEditingController(
      text: profile.fullName,
    );
    _cityId ??= profile.cityId;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(profile.fullName, style: textTheme.titleLarge),
                  if (email != null) Text(email, style: textTheme.bodyMedium),
                  if (role != null)
                    Text(role.label, style: textTheme.bodySmall),
                ],
              ),
            ),
          ),
          const SectionTitle(AppStrings.profileEditSection),
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: AppStrings.fullNameLabel,
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  validator: Validators.fullName,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  initialValue: _cityId,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: AppStrings.cityLabel,
                    prefixIcon: Icon(Icons.location_city_outlined),
                  ),
                  items: [
                    for (final city in cities)
                      DropdownMenuItem<int>(
                        value: city.id,
                        child: Text(city.name, overflow: TextOverflow.ellipsis),
                      ),
                  ],
                  onChanged: _saving
                      ? null
                      : (value) => setState(() => _cityId = value),
                  validator: Validators.requiredSelection,
                ),
                const SizedBox(height: 16),
                LoadingButton(
                  label: AppStrings.save,
                  isLoading: _saving,
                  onPressed: _save,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const IconBadge(icon: Icons.lock_outline),
                  title: const Text(AppStrings.changePasswordTitle),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () =>
                      context.push('${widget.basePath}/profile/password'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const IconBadge(icon: Icons.settings_outlined),
                  title: const Text(AppStrings.settingsTitle),
                  subtitle: const Text(AppStrings.settingsSubtitle),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('${widget.basePath}/settings'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
