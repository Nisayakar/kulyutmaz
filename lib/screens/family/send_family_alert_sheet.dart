import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_strings.dart';
import '../../core/utils/error_message.dart';
import '../../core/utils/snack_bar_helper.dart';
import '../../core/utils/validators.dart';
import '../../models/family_person.dart';
import '../../providers/family_provider.dart';
import '../../services/family_format.dart';
import '../../widgets/kul_mascot.dart';
import '../../widgets/loading_button.dart';

Future<void> showSendFamilyAlertSheet(
  BuildContext context, {
  required String campaignId,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => SendFamilyAlertSheet(campaignId: campaignId),
);

class SendFamilyAlertSheet extends ConsumerStatefulWidget {
  const SendFamilyAlertSheet({super.key, required this.campaignId});

  final String campaignId;

  @override
  ConsumerState<SendFamilyAlertSheet> createState() =>
      _SendFamilyAlertSheetState();
}

class _SendFamilyAlertSheetState extends ConsumerState<SendFamilyAlertSheet> {
  final _noteController = TextEditingController();

  /// İlk veri gelene kadar `null`; geldiğinde bir kez tüm üyeler seçilir.
  Set<String>? _selected;
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _send(List<String> recipientIds) async {
    final noteError = Validators.familyNote(_noteController.text);
    if (noteError != null) {
      setState(() => _error = noteError);
      return;
    }
    // Alt sayfa gönderim sırasında kapatılabilir; ikisi de önceden alınır.
    final messenger = ScaffoldMessenger.of(context);
    final container = ProviderScope.containerOf(context, listen: false);
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      final result = await ref
          .read(familyRepositoryProvider)
          .sendAlert(
            campaignId: widget.campaignId,
            recipientIds: recipientIds,
            note: normalizeFamilyNote(_noteController.text),
          );
      invalidateFamilyData(container);
      showAppSnackBar(messenger, sendAlertResultMessage(result));
      if (mounted && (ModalRoute.of(context)?.isCurrent ?? false)) {
        Navigator.of(context).pop();
      }
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _error = errorMessage(error);
      });
    }
  }

  void _openFamily() {
    final router = GoRouter.of(context);
    Navigator.of(context).pop();
    router.push('/home/family');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final members = ref.watch(familyMembersProvider);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const KulMascot(
                    mood: KulMood.alert,
                    size: 48,
                    showHalo: false,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      AppStrings.familyAlertButton,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                AppStrings.familyAlertSheetIntro,
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              ...members.when(
                // "Tekrar dene" sonrası yükleniyor göstergesi görünür.
                skipLoadingOnRefresh: !members.hasError,
                loading: () => const [LinearProgressIndicator()],
                error: (error, _) => [
                  Text(
                    errorMessage(error),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                  TextButton(
                    onPressed: () => ref.invalidate(familyMembersProvider),
                    child: const Text(AppStrings.retry),
                  ),
                ],
                data: _form,
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _form(List<FamilyPerson> members) {
    final theme = Theme.of(context);
    final error = _error;

    if (members.isEmpty) {
      return [
        Text(AppStrings.familySheetNoMember, style: theme.textTheme.bodyMedium),
        const SizedBox(height: 12),
        FilledButton.tonal(
          onPressed: _openFamily,
          child: const Text(AppStrings.familyOpenFamily),
        ),
      ];
    }

    final selected = _selected ??= {
      for (final person in members) person.personId,
    };
    final recipientIds = [
      for (final person in members)
        if (selected.contains(person.personId)) person.personId,
    ];

    return [
      for (final person in members)
        CheckboxListTile(
          title: Text(person.fullName),
          contentPadding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          value: selected.contains(person.personId),
          onChanged: _sending
              ? null
              : (checked) => setState(
                  () => checked == true
                      ? selected.add(person.personId)
                      : selected.remove(person.personId),
                ),
        ),
      const SizedBox(height: 8),
      TextField(
        controller: _noteController,
        enabled: !_sending,
        minLines: 2,
        maxLines: 4,
        maxLength: 300,
        decoration: const InputDecoration(
          labelText: AppStrings.familyNoteLabel,
          hintText: AppStrings.familyNoteHint,
        ),
      ),
      const SizedBox(height: 8),
      if (error != null)
        Text(
          error,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.error,
          ),
        ),
      const SizedBox(height: 8),
      if (recipientIds.isEmpty)
        const FilledButton(
          onPressed: null,
          child: Text(AppStrings.familySendButton),
        )
      else
        LoadingButton(
          label: AppStrings.familySendButton,
          isLoading: _sending,
          onPressed: () => _send(recipientIds),
        ),
    ];
  }
}
