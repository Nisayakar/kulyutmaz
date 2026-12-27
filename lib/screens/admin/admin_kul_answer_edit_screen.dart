import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_strings.dart';
import '../../core/utils/validators.dart';
import '../../models/app_role.dart';
import '../../models/kul_answer.dart';
import '../../models/kul_answer_input.dart';
import '../../providers/kul_provider.dart';
import '../../services/admin_input.dart';
import '../../services/kul_actions.dart';
import '../../services/kul_format.dart';
import '../../services/kul_matcher.dart';
import '../../widgets/empty_view.dart';
import '../../widgets/kul_bubble.dart';
import '../../widgets/kul_mascot.dart';
import '../../widgets/loading_button.dart';
import '../../widgets/section_title.dart';
import 'admin_async_view.dart';
import 'admin_confirm_dialog.dart';
import 'admin_write.dart';
import 'list_item_editor.dart';

const _roleOptions = [
  (AppRole.user, AppStrings.kulRoleUser),
  (AppRole.familyViewer, AppStrings.kulRoleFamilyMember),
];

class AdminKulAnswerEditScreen extends ConsumerStatefulWidget {
  const AdminKulAnswerEditScreen({super.key, required this.id});

  /// `new` veya cevabın `id` değeri.
  final String id;

  @override
  ConsumerState<AdminKulAnswerEditScreen> createState() =>
      _AdminKulAnswerEditScreenState();
}

class _AdminKulAnswerEditScreenState
    extends ConsumerState<AdminKulAnswerEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _answerController = TextEditingController();
  final _sortOrderController = TextEditingController(text: '100');
  KulCategory _category = KulCategory.uygulama;
  KulMood _mood = KulMood.calm;
  KulAction? _action;
  Set<AppRole> _roles = {AppRole.user, AppRole.familyViewer};
  List<String> _examples = [];
  List<String> _keywords = [];
  bool _isActive = true;
  bool _filled = false;
  bool _saving = false;
  String? _exampleError;
  String? _roleError;

  bool get _isNew => widget.id == 'new';

  @override
  void dispose() {
    _titleController.dispose();
    _answerController.dispose();
    _sortOrderController.dispose();
    super.dispose();
  }

  /// Yalnızca ilk veride doldurur; yenilemeler yazılanları silmez.
  void _fill(KulAnswer answer) {
    if (_filled) return;
    _filled = true;
    _titleController.text = answer.title;
    _answerController.text = answer.answer;
    _sortOrderController.text = '${answer.sortOrder}';
    _category = answer.category;
    _mood = answer.mood;
    _action = answer.action;
    _roles = answer.roles.toSet();
    _examples = answer.examples;
    _keywords = answer.keywords;
    _isActive = answer.isActive;
  }

  Future<void> _save(int? id) async {
    final isValid = _formKey.currentState!.validate();
    setState(() {
      _exampleError = _examples.isEmpty ? AppStrings.kulExampleRequired : null;
      _roleError = _roles.isEmpty ? AppStrings.kulRoleRequired : null;
    });
    if (!isValid || _examples.isEmpty || _roles.isEmpty) return;

    final repository = ref.read(kulAnswerRepositoryProvider);
    final input = KulAnswerInput(
      title: _titleController.text,
      category: _category,
      mood: _mood,
      action: _action,
      roles: [
        for (final (role, _) in _roleOptions)
          if (_roles.contains(role)) role,
      ],
      sortOrder: int.parse(_sortOrderController.text.trim()),
      examples: _examples,
      keywords: _keywords,
      answer: _answerController.text,
      isActive: _isActive,
    );

    setState(() => _saving = true);
    await _write(
      () => repository.save(input, id: id),
      AppStrings.kulAdminSaved,
    );
  }

  Future<void> _delete(KulAnswer answer) async {
    final repository = ref.read(kulAnswerRepositoryProvider);
    final confirmed = await showAdminConfirmDialog(
      context,
      title: AppStrings.kulAdminDeleteTitle,
      message: AppStrings.kulAdminDeleteMessage(answer.title),
      confirmLabel: AppStrings.adminDelete,
    );
    if (!confirmed || !mounted) return;
    setState(() => _saving = true);
    await _write(
      () => repository.delete(answer.id),
      AppStrings.kulAdminDeleted,
    );
  }

  /// Başarılıysa listeyi yeniletip ekranı kapatır.
  Future<void> _write(
    Future<void> Function() action,
    String successMessage,
  ) async {
    final container = ProviderScope.containerOf(context, listen: false);
    final ok = await runAdminWrite(
      context,
      action: () async {
        await action();
        return null;
      },
      successMessage: successMessage,
    );
    if (ok) container.invalidate(adminKulAnswersProvider);
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok && (ModalRoute.of(context)?.isCurrent ?? false)) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final answerId = int.tryParse(widget.id);
    const notFound = EmptyView(message: AppStrings.kulAdminNotFound);
    final loaded = _isNew || answerId == null
        ? null
        : ref.watch(adminKulAnswerProvider(answerId)).value;

    final Widget body;
    if (_isNew) {
      body = _form(null);
    } else if (answerId == null) {
      body = notFound;
    } else {
      body = AdminAsyncView<KulAnswer?>(
        provider: adminKulAnswerProvider(answerId),
        builder: (answer, _) {
          if (answer == null) return notFound;
          _fill(answer);
          return _form(answer.id);
        },
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isNew ? AppStrings.kulAdminNew : AppStrings.kulAdminEditTitle,
        ),
        actions: [
          if (loaded != null)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: AppStrings.adminDelete,
              onPressed: _saving ? null : () => _delete(loaded),
            ),
        ],
      ),
      body: SafeArea(child: body),
    );
  }

  Widget _form(int? id) {
    // Tüm alanlar ağaçta kalmalı: tembel listede ekran dışındaki alanlar
    // doğrulanmaz.
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            TextFormField(
              controller: _titleController,
              maxLength: 60,
              validator: Validators.kulTitle,
              decoration: const InputDecoration(
                labelText: AppStrings.kulTitleLabel,
                helperText: AppStrings.kulTitleHelper,
              ),
            ),
            DropdownButtonFormField<KulCategory>(
              initialValue: _category,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: AppStrings.kulCategoryFieldLabel,
              ),
              items: [
                for (final category in KulCategory.values)
                  DropdownMenuItem(
                    value: category,
                    child: Text(kulCategoryLabel(category)),
                  ),
              ],
              onChanged: (value) => _category = value ?? _category,
            ),
            const SectionTitle(AppStrings.kulExamplesSection, topSpace: 0),
            ListItemEditor(
              items: _examples,
              kind: ListItemKind.phrase,
              maxItems: 20,
              errorText: _exampleError,
              onChanged: (next) => setState(() {
                _examples = next;
                _exampleError = null;
              }),
            ),
            const SectionTitle(AppStrings.kulKeywordsSection, topSpace: 0),
            ListItemEditor(
              items: _keywords,
              kind: ListItemKind.keyword,
              maxItems: 20,
              onChanged: (next) => setState(() => _keywords = next),
            ),
            TextFormField(
              controller: _answerController,
              minLines: 4,
              maxLines: 8,
              maxLength: 600,
              validator: Validators.kulAnswer,
              decoration: const InputDecoration(
                labelText: AppStrings.kulAnswerLabel,
                helperText: AppStrings.kulAnswerHelper,
                helperMaxLines: 2,
              ),
            ),
            ..._moodPicker(),
            DropdownButtonFormField<KulAction?>(
              initialValue: _action,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: AppStrings.kulActionFieldLabel,
              ),
              items: [
                const DropdownMenuItem(child: Text(AppStrings.kulNoAction)),
                for (final action in KulAction.values)
                  DropdownMenuItem(
                    value: action,
                    child: Text(kulActionLabel(action)),
                  ),
              ],
              onChanged: (value) => _action = value,
            ),
            ..._rolePicker(),
            TextFormField(
              controller: _sortOrderController,
              keyboardType: TextInputType.number,
              validator: Validators.kulSortOrder,
              decoration: const InputDecoration(
                labelText: AppStrings.kulSortOrderLabel,
                helperText: AppStrings.kulSortOrderHelper,
                helperMaxLines: 2,
              ),
            ),
            SwitchListTile(
              title: const Text(AppStrings.adminEnabledLabel),
              value: _isActive,
              onChanged: _saving
                  ? null
                  : (value) => setState(() => _isActive = value),
            ),
            const SizedBox(height: 8),
            LoadingButton(
              label: AppStrings.adminSave,
              isLoading: _saving,
              onPressed: () => _save(id),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _moodPicker() => [
    const SectionTitle(AppStrings.kulMoodSection, topSpace: 0),
    Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final mood in KulMood.values)
          ChoiceChip(
            avatar: KulMascot(mood: mood, size: 24, showHalo: false),
            showCheckmark: false,
            label: Text(kulMoodLabel(mood)),
            selected: _mood == mood,
            onSelected: (_) => setState(() => _mood = mood),
          ),
      ],
    ),
    ValueListenableBuilder<TextEditingValue>(
      valueListenable: _answerController,
      builder: (context, value, _) => KulBubble(
        mood: _mood,
        mascotSize: 56,
        text: value.text.trim().isEmpty
            ? '…'
            : kulFillTemplate(
                value.text.trim(),
                firstName: AppStrings.kulPreviewName,
                now: DateTime.now(),
              ),
      ),
    ),
  ];

  List<Widget> _rolePicker() {
    final error = _roleError;

    return [
      const SectionTitle(AppStrings.kulRolesSection, topSpace: 0),
      Wrap(
        spacing: 8,
        children: [
          for (final (role, label) in _roleOptions)
            FilterChip(
              label: Text(label),
              selected: _roles.contains(role),
              onSelected: (selected) => setState(() {
                _roles = selected
                    ? {..._roles, role}
                    : _roles.difference({role});
                _roleError = null;
              }),
            ),
        ],
      ),
      if (error != null)
        Text(
          error,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.error,
          ),
        ),
    ];
  }
}
