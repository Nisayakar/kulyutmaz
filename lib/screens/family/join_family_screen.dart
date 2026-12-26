import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_strings.dart';
import '../../core/utils/error_message.dart';
import '../../core/utils/snack_bar_helper.dart';
import '../../core/utils/validators.dart';
import '../../providers/family_provider.dart';
import '../../services/family_format.dart';
import '../../widgets/kul_bubble.dart';
import '../../widgets/kul_mascot.dart';
import '../../widgets/loading_button.dart';
import '../admin/admin_confirm_dialog.dart';

class JoinFamilyScreen extends ConsumerStatefulWidget {
  const JoinFamilyScreen({super.key, required this.basePath});

  /// `/home` veya `/family`.
  final String basePath;

  @override
  ConsumerState<JoinFamilyScreen> createState() => _JoinFamilyScreenState();
}

class _JoinFamilyScreenState extends ConsumerState<JoinFamilyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  bool _busy = false;

  bool get _isUser => widget.basePath == '/home';

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    final code = extractInviteCode(_codeController.text);
    if (_isUser) {
      final confirmed = await showAdminConfirmDialog(
        context,
        title: AppStrings.familyJoinConfirmTitle,
        message: AppStrings.familyJoinConfirmMessage,
        confirmLabel: AppStrings.familyJoinConfirm,
      );
      if (!confirmed || !mounted) return;
    }
    final messenger = ScaffoldMessenger.of(context);
    final container = ProviderScope.containerOf(context, listen: false);
    setState(() => _busy = true);
    try {
      final result = await joinFamily(container, code);
      showAppSnackBar(
        messenger,
        AppStrings.familyJoined(
          result.ownerName ?? AppStrings.familyDefaultOwner,
        ),
      );
      // Rol değiştiyse ekranı yönlendirici kapatır.
      if (result.roleChanged) return;
      // İstek sürerken geri dönüldüyse alttaki ekran kapatılmaz.
      if (mounted && (ModalRoute.of(context)?.isCurrent ?? false)) {
        context.pop();
      }
    } catch (error) {
      showAppSnackBar(messenger, errorMessage(error));
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.familyJoinTitle)),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                KulBubble(
                  mood: KulMood.calm,
                  mascotSize: 88,
                  text: _isUser
                      ? AppStrings.familyJoinUserIntro
                      : AppStrings.familyJoinViewerIntro,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _codeController,
                  textCapitalization: TextCapitalization.characters,
                  autocorrect: false,
                  enableSuggestions: false,
                  maxLines: 1,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 4,
                  ),
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _submit(),
                  validator: (value) =>
                      Validators.inviteCode(extractInviteCode(value ?? '')),
                  decoration: const InputDecoration(
                    labelText: AppStrings.familyCodeLabel,
                    hintText: AppStrings.familyCodeHint,
                  ),
                ),
                const SizedBox(height: 24),
                LoadingButton(
                  label: AppStrings.familyJoinButton,
                  isLoading: _busy,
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
