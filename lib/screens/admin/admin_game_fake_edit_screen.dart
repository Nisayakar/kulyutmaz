import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_strings.dart';
import '../../core/theme/game_colors.dart';
import '../../core/utils/validators.dart';
import '../../models/game_fake_domain.dart';
import '../../models/game_fake_domain_input.dart';
import '../../providers/admin_provider.dart';
import '../../providers/game_provider.dart';
import '../../providers/rule_set_provider.dart';
import '../../widgets/empty_view.dart';
import '../../widgets/loading_button.dart';
import '../../widgets/section_title.dart';
import '../game/game_domain_chip.dart';
import 'admin_async_view.dart';
import 'admin_confirm_dialog.dart';
import 'admin_write.dart';

class AdminGameFakeEditScreen extends ConsumerStatefulWidget {
  const AdminGameFakeEditScreen({super.key, required this.id});

  /// `new` veya adresin `id` değeri.
  final String id;

  @override
  ConsumerState<AdminGameFakeEditScreen> createState() =>
      _AdminGameFakeEditScreenState();
}

class _AdminGameFakeEditScreenState
    extends ConsumerState<AdminGameFakeEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _domainController = TextEditingController();
  final _trickController = TextEditingController();
  final _reasonController = TextEditingController();
  int? _brandId;
  bool _isActive = true;
  bool _filled = false;
  bool _saving = false;

  bool get _isNew => widget.id == 'new';

  @override
  void dispose() {
    _domainController.dispose();
    _trickController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  /// Yalnızca ilk veride doldurur; yenilemeler yazılanları silmez.
  void _fill(GameFakeDomain fake) {
    if (_filled) return;
    _filled = true;
    _domainController.text = fake.domain;
    _trickController.text = fake.trick;
    _reasonController.text = fake.reason;
    _brandId = fake.brandId;
    _isActive = fake.isActive;
  }

  Set<String> get _officialDomains => {
    for (final domain in ref.read(ruleSetProvider).value?.domains ?? const [])
      domain.domain,
  };

  Future<void> _save(int? id) async {
    if (!_formKey.currentState!.validate()) return;
    final repository = ref.read(gameRepositoryProvider);
    final input = GameFakeDomainInput(
      domain: _domainController.text,
      trick: _trickController.text,
      reason: _reasonController.text,
      brandId: _brandId,
      isActive: _isActive,
    );

    setState(() => _saving = true);
    await _write(
      () => repository.saveFake(input, id: id),
      AppStrings.gameAdminSaved,
    );
  }

  Future<void> _delete(GameFakeDomain fake) async {
    final repository = ref.read(gameRepositoryProvider);
    final confirmed = await showAdminConfirmDialog(
      context,
      title: AppStrings.gameAdminDeleteTitle,
      message: AppStrings.gameAdminDeleteMessage(fake.domain),
      confirmLabel: AppStrings.adminDelete,
    );
    if (!confirmed || !mounted) return;
    setState(() => _saving = true);
    await _write(
      () => repository.deleteFake(fake.id),
      AppStrings.gameAdminDeleted,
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
    if (ok) container.invalidate(adminGameFakesProvider);
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok && (ModalRoute.of(context)?.isCurrent ?? false)) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    // Resmi adresler ve markalar form kullanılmadan önce yüklenir.
    ref.watch(ruleSetProvider);
    final fakeId = int.tryParse(widget.id);
    const notFound = EmptyView(message: AppStrings.gameAdminNotFound);
    final loaded = _isNew || fakeId == null
        ? null
        : ref.watch(adminGameFakeProvider(fakeId)).value;

    final Widget body;
    if (_isNew) {
      body = _form(null);
    } else if (fakeId == null) {
      body = notFound;
    } else {
      body = AdminAsyncView<GameFakeDomain?>(
        provider: adminGameFakeProvider(fakeId),
        builder: (fake, _) {
          if (fake == null) return notFound;
          _fill(fake);
          return _form(fake.id);
        },
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isNew ? AppStrings.gameAdminAddTitle : AppStrings.gameAdminEditTitle,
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
              controller: _domainController,
              keyboardType: TextInputType.url,
              autocorrect: false,
              enableSuggestions: false,
              validator: (value) => Validators.gameDomain(
                value,
                officialDomains: _officialDomains,
              ),
              decoration: const InputDecoration(
                labelText: AppStrings.gameDomainLabel,
                errorMaxLines: 2,
              ),
            ),
            TextFormField(
              controller: _trickController,
              autocorrect: false,
              enableSuggestions: false,
              validator: (value) =>
                  Validators.gameTrick(value, _domainController.text),
              decoration: const InputDecoration(
                labelText: AppStrings.gameTrickLabel,
                helperText: AppStrings.gameTrickHelper,
                helperMaxLines: 2,
              ),
            ),
            TextFormField(
              controller: _reasonController,
              minLines: 2,
              maxLines: 4,
              maxLength: 160,
              validator: Validators.gameReason,
              decoration: const InputDecoration(
                labelText: AppStrings.gameReasonLabel,
                helperText: AppStrings.gameReasonHelper,
                helperMaxLines: 2,
              ),
            ),
            _brandField(),
            const SectionTitle(AppStrings.gamePreviewTitle, topSpace: 0),
            _preview(),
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

  Widget _brandField() {
    final brands = ref.watch(adminBrandsProvider).value ?? const [];
    // Marka listesi gelmeden seçili değer gösterilemez.
    final isKnown = brands.any((brand) => brand.id == _brandId);

    return DropdownButtonFormField<int?>(
      key: ValueKey(brands.length),
      initialValue: isKnown ? _brandId : null,
      isExpanded: true,
      decoration: const InputDecoration(labelText: AppStrings.gameBrandLabel),
      items: [
        const DropdownMenuItem(child: Text(AppStrings.gameNoBrandOption)),
        for (final brand in brands)
          DropdownMenuItem(value: brand.id, child: Text(brand.name)),
      ],
      onChanged: (value) => _brandId = value,
    );
  }

  /// Büyüteç açıkmış gibi, yazılanlarla anlık güncellenir.
  Widget _preview() => Container(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 22),
    decoration: BoxDecoration(
      color: GameColors.sky,
      borderRadius: BorderRadius.circular(16),
    ),
    child: ListenableBuilder(
      listenable: Listenable.merge([_domainController, _trickController]),
      builder: (context, _) {
        final domain = Validators.normalizeGameDomain(_domainController.text);
        final trick = _trickController.text.trim();
        return Center(
          child: GameDomainChip(
            domain: domain.isEmpty ? '…' : domain,
            trick: trick.isEmpty ? null : trick,
          ),
        );
      },
    ),
  );
}
