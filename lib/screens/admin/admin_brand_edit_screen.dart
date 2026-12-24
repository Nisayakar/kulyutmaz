import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_strings.dart';
import '../../core/utils/error_message.dart';
import '../../core/utils/validators.dart';
import '../../models/admin_brand.dart';
import '../../models/admin_category.dart';
import '../../models/admin_inputs.dart';
import '../../providers/admin_provider.dart';
import '../../services/admin_input.dart';
import '../../widgets/empty_view.dart';
import '../../widgets/loading_button.dart';
import '../../widgets/section_title.dart';
import 'admin_async_view.dart';
import 'admin_write.dart';
import 'brand_domains_card.dart';
import 'list_item_editor.dart';

class AdminBrandEditScreen extends ConsumerStatefulWidget {
  const AdminBrandEditScreen({super.key, required this.id});

  /// `new` veya markanın `id` değeri.
  final String id;

  @override
  ConsumerState<AdminBrandEditScreen> createState() =>
      _AdminBrandEditScreenState();
}

class _AdminBrandEditScreenState extends ConsumerState<AdminBrandEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  List<String> _keywords = [];
  int? _categoryId;
  bool _isActive = true;
  bool _filled = false;
  bool _saving = false;
  String? _keywordError;

  bool get _isNew => widget.id == 'new';

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  /// Yalnızca ilk veride doldurur; yenilemeler yazılanları silmez.
  void _fill(AdminBrand brand) {
    if (_filled) return;
    _filled = true;
    _nameController.text = brand.name;
    _categoryId = brand.categoryId;
    _keywords = brand.keywords;
    _isActive = brand.isActive;
  }

  Future<void> _save(AdminBrand? brand) async {
    final isValid = _formKey.currentState!.validate();
    setState(
      () => _keywordError = _keywords.isEmpty
          ? AppStrings.adminKeywordRequired
          : null,
    );
    // Kategoriler yüklenemediyse seçim alanı yoktur.
    final categoryId = _categoryId;
    if (!isValid || _keywords.isEmpty || categoryId == null) return;

    final repository = ref.read(adminRepositoryProvider);
    final input = BrandInput(
      name: _nameController.text,
      categoryId: categoryId,
      keywords: _keywords,
      isActive: _isActive,
    );

    setState(() => _saving = true);
    int? newId;
    await runAdminWrite(
      context,
      action: () async {
        if (brand == null) {
          newId = await repository.createBrand(input);
        } else {
          await repository.updateBrand(brand.id, input);
        }
        return null;
      },
      successMessage: brand == null
          ? AppStrings.adminBrandAdded
          : AppStrings.adminSaved,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    // Resmi alan adları eklenebilsin diye düzenleme kipine geçilir.
    if (newId != null && (ModalRoute.of(context)?.isCurrent ?? false)) {
      context.replace('/admin/brand/$newId');
    }
  }

  @override
  Widget build(BuildContext context) {
    final brandId = int.tryParse(widget.id);
    const notFound = EmptyView(
      message: AppStrings.adminBrandNotFound,
      icon: Icons.search_off,
    );
    final Widget body;
    if (_isNew) {
      body = _form(null);
    } else if (brandId == null) {
      body = notFound;
    } else {
      body = AdminAsyncView<AdminBrand?>(
        provider: adminBrandProvider(brandId),
        builder: (brand, _) => brand == null ? notFound : _form(brand),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isNew ? AppStrings.adminAddBrand : AppStrings.adminEditBrand,
        ),
      ),
      body: SafeArea(child: body),
    );
  }

  Widget _form(AdminBrand? brand) {
    if (brand != null) _fill(brand);
    final textTheme = Theme.of(context).textTheme;

    // Tüm alanlar ağaçta kalmalı: tembel listede ekran dışındaki alanlar
    // doğrulanmaz.
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _nameController,
              maxLength: 60,
              validator: Validators.brandName,
              decoration: const InputDecoration(
                labelText: AppStrings.adminBrandNameLabel,
              ),
            ),
            const SizedBox(height: 16),
            _categoryField(brand),
            const SectionTitle(AppStrings.adminKeywordsSection),
            Text(AppStrings.adminKeywordsHint, style: textTheme.bodySmall),
            const SizedBox(height: 8),
            ListItemEditor(
              items: _keywords,
              kind: ListItemKind.keyword,
              maxItems: 20,
              errorText: _keywordError,
              onChanged: (next) => setState(() {
                _keywords = next;
                _keywordError = null;
              }),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              title: const Text(AppStrings.adminEnabledLabel),
              subtitle: const Text(AppStrings.adminBrandEnabledHint),
              value: _isActive,
              onChanged: _saving
                  ? null
                  : (value) => setState(() => _isActive = value),
            ),
            const SizedBox(height: 24),
            LoadingButton(
              label: AppStrings.adminSave,
              isLoading: _saving,
              onPressed: () => _save(brand),
            ),
            if (brand != null) ...[
              const SectionTitle(AppStrings.adminOfficialDomainsSection),
              BrandDomainsCard(brand: brand),
            ],
          ],
        ),
      ),
    );
  }

  Widget _categoryField(AdminBrand? brand) {
    return ref
        .watch(adminCategoriesProvider)
        .when(
          loading: () => const LinearProgressIndicator(),
          error: (error, _) => Column(
            children: [
              Text(errorMessage(error)),
              TextButton(
                onPressed: () => ref.invalidate(adminCategoriesProvider),
                child: const Text(AppStrings.retry),
              ),
            ],
          ),
          data: (categories) => _categoryDropdown([
            for (final category in categories)
              if (category.isActive || category.id == brand?.categoryId)
                category,
          ]),
        );
  }

  Widget _categoryDropdown(List<AdminCategory> options) {
    final isAvailable = options.any((category) => category.id == _categoryId);

    return DropdownButtonFormField<int>(
      initialValue: isAvailable ? _categoryId : null,
      isExpanded: true,
      decoration: const InputDecoration(
        labelText: AppStrings.adminCategoryLabel,
      ),
      items: [
        for (final category in options)
          DropdownMenuItem<int>(
            value: category.id,
            child: Text(category.name, overflow: TextOverflow.ellipsis),
          ),
      ],
      validator: (value) =>
          value == null ? AppStrings.adminCategoryRequired : null,
      onChanged: (value) => _categoryId = value,
    );
  }
}
