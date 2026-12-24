import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_strings.dart';
import '../../core/utils/validators.dart';
import '../../models/admin_inputs.dart';
import '../../models/admin_rule.dart';
import '../../providers/admin_provider.dart';
import '../../services/admin_input.dart';
import '../../widgets/empty_view.dart';
import '../../widgets/loading_button.dart';
import '../../widgets/section_title.dart';
import 'admin_async_view.dart';
import 'admin_write.dart';
import 'list_item_editor.dart';

class AdminRuleEditScreen extends ConsumerStatefulWidget {
  const AdminRuleEditScreen({super.key, required this.id});

  final String id;

  @override
  ConsumerState<AdminRuleEditScreen> createState() =>
      _AdminRuleEditScreenState();
}

class _AdminRuleEditScreenState extends ConsumerState<AdminRuleEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _weightController = TextEditingController();
  final _lists = <String, List<String>>{};
  bool _isActive = true;
  bool _filled = false;
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  /// Yalnızca ilk veride doldurur; yenilemeler yazılanları silmez.
  void _fill(AdminRule rule) {
    if (_filled) return;
    _filled = true;
    _nameController.text = rule.name;
    _descriptionController.text = rule.description;
    _weightController.text = '${rule.weight}';
    _isActive = rule.isActive;
    for (final key in editableParameterKeys(rule.parameters)) {
      _lists[key] = List<String>.from(rule.parameters[key] as List);
    }
  }

  Future<void> _save(AdminRule rule) async {
    if (!_formKey.currentState!.validate()) return;
    final repository = ref.read(adminRepositoryProvider);
    final input = RuleInput(
      name: _nameController.text,
      description: _descriptionController.text,
      weight: int.parse(_weightController.text.trim()),
      isActive: _isActive,
      parameters: {...rule.parameters, ..._lists},
    );

    setState(() => _saving = true);
    await runAdminWrite(
      context,
      action: () => repository.updateRule(rule.id, input),
      successMessage: AppStrings.adminSaved,
    );
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final ruleId = int.tryParse(widget.id);
    const notFound = EmptyView(
      message: AppStrings.adminRuleNotFound,
      icon: Icons.search_off,
    );

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.adminRuleEditTitle)),
      body: SafeArea(
        child: ruleId == null
            ? notFound
            : AdminAsyncView<AdminRule?>(
                provider: adminRuleProvider(ruleId),
                builder: (rule, _) => rule == null ? notFound : _form(rule),
              ),
      ),
    );
  }

  Widget _form(AdminRule rule) {
    _fill(rule);
    final theme = Theme.of(context);

    // Tüm alanlar ağaçta kalmalı: tembel listede ekran dışındaki alanlar
    // doğrulanmaz.
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${AppStrings.adminRuleCodeLabel}: ${rule.code}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameController,
              maxLength: 60,
              validator: Validators.ruleName,
              decoration: const InputDecoration(
                labelText: AppStrings.adminRuleNameLabel,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              minLines: 2,
              maxLines: 4,
              maxLength: 300,
              validator: Validators.ruleDescription,
              decoration: const InputDecoration(
                labelText: AppStrings.adminDescriptionLabel,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _weightController,
              keyboardType: const TextInputType.numberWithOptions(signed: true),
              validator: Validators.ruleWeight,
              decoration: const InputDecoration(
                labelText: AppStrings.adminWeightLabel,
                helperText: AppStrings.adminWeightHelper,
              ),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              title: const Text(AppStrings.adminEnabledLabel),
              subtitle: const Text(AppStrings.adminRuleEnabledHint),
              value: _isActive,
              onChanged: _saving
                  ? null
                  : (value) => setState(() => _isActive = value),
            ),
            for (final MapEntry(:key, value: items) in _lists.entries) ...[
              SectionTitle(parameterLabel(key)),
              ListItemEditor(
                key: ValueKey(key),
                items: items,
                kind: listItemKindForKey(key),
                maxItems: 200,
                onChanged: (next) => setState(() => _lists[key] = next),
              ),
            ],
            const SizedBox(height: 24),
            LoadingButton(
              label: AppStrings.adminSave,
              isLoading: _saving,
              onPressed: () => _save(rule),
            ),
          ],
        ),
      ),
    );
  }
}
