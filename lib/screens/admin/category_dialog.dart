import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_strings.dart';
import '../../core/utils/error_message.dart';
import '../../core/utils/validators.dart';
import '../../models/admin_category.dart';
import '../../models/admin_inputs.dart';
import '../../providers/admin_provider.dart';

/// Kategori ekler veya düzenler; kayıt başarılıysa `true` ile kapanır.
class CategoryDialog extends ConsumerStatefulWidget {
  const CategoryDialog({super.key, this.category});

  final AdminCategory? category;

  @override
  ConsumerState<CategoryDialog> createState() => _CategoryDialogState();
}

class _CategoryDialogState extends ConsumerState<CategoryDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _nameController = TextEditingController(
    text: widget.category?.name,
  );
  late final _descriptionController = TextEditingController(
    text: widget.category?.description,
  );
  late bool _isActive = widget.category?.isActive ?? true;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final repository = ref.read(adminRepositoryProvider);
    final container = ProviderScope.containerOf(context, listen: false);
    final category = widget.category;
    final input = CategoryInput(
      name: _nameController.text,
      description: _descriptionController.text,
      isActive: _isActive,
    );

    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      if (category == null) {
        await repository.createCategory(input);
      } else {
        await repository.updateCategory(category.id, input);
      }
      invalidateAdminData(container);
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = errorMessage(error);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final error = _error;

    // Kayıt sürerken pencere kapatılamaz.
    return PopScope(
      canPop: !_saving,
      child: AlertDialog(
        title: Text(
          widget.category == null
              ? AppStrings.adminAddCategory
              : AppStrings.adminEditCategory,
        ),
        content: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: _nameController,
                  validator: Validators.categoryName,
                  decoration: const InputDecoration(
                    labelText: AppStrings.adminCategoryNameLabel,
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 3,
                  maxLength: 200,
                  validator: Validators.categoryDescription,
                  decoration: const InputDecoration(
                    labelText: AppStrings.adminCategoryDescriptionLabel,
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(AppStrings.adminEnabledLabel),
                  value: _isActive,
                  onChanged: _saving
                      ? null
                      : (value) => setState(() => _isActive = value),
                ),
                if (error != null)
                  Text(
                    error,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: _saving ? null : () => Navigator.of(context).pop(),
            child: const Text(AppStrings.cancel),
          ),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text(AppStrings.adminSave),
          ),
        ],
      ),
    );
  }
}
