import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_strings.dart';
import '../../core/utils/error_message.dart';
import '../../models/admin_brand.dart';
import '../../models/admin_suggestion.dart';
import '../../providers/admin_provider.dart';

/// Onayda seçilen markanın `id` değeriyle kapanır.
class ApproveSuggestionDialog extends ConsumerStatefulWidget {
  const ApproveSuggestionDialog({super.key, required this.suggestion});

  final AdminSuggestion suggestion;

  @override
  ConsumerState<ApproveSuggestionDialog> createState() =>
      _ApproveSuggestionDialogState();
}

class _ApproveSuggestionDialogState
    extends ConsumerState<ApproveSuggestionDialog> {
  late int? _brandId = widget.suggestion.brandId;

  @override
  Widget build(BuildContext context) {
    final brands = ref.watch(adminBrandsProvider);
    final activeBrands = [
      for (final brand in brands.value ?? const <AdminBrand>[])
        if (brand.isActive) brand,
    ];
    // Önerideki marka kapalıysa listede yoktur ve seçili gelmez.
    final selectedId = activeBrands.any((brand) => brand.id == _brandId)
        ? _brandId
        : null;

    return AlertDialog(
      title: const Text(AppStrings.adminApproveTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppStrings.adminApproveMessage(widget.suggestion.domain)),
            const SizedBox(height: 16),
            brands.when(
              loading: () => const LinearProgressIndicator(),
              error: (error, _) => Text(
                errorMessage(error),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              data: (_) => DropdownButtonFormField<int>(
                initialValue: selectedId,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: AppStrings.brandLabel,
                ),
                items: [
                  for (final brand in activeBrands)
                    DropdownMenuItem<int>(
                      value: brand.id,
                      child: Text(brand.name, overflow: TextOverflow.ellipsis),
                    ),
                ],
                onChanged: (value) => setState(() => _brandId = value),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              AppStrings.adminApproveHint,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(AppStrings.cancel),
        ),
        FilledButton(
          onPressed: selectedId == null
              ? null
              : () => Navigator.of(context).pop(selectedId),
          child: const Text(AppStrings.adminApprove),
        ),
      ],
    );
  }
}
