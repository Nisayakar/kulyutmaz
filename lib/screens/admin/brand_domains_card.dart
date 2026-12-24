import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_strings.dart';
import '../../core/theme/risk_colors.dart';
import '../../core/utils/validators.dart';
import '../../models/admin_brand.dart';
import '../../models/risk_level.dart';
import '../../providers/admin_provider.dart';
import 'admin_confirm_dialog.dart';
import 'admin_write.dart';

/// Bir markanın resmi alan adlarını listeler, ekler ve siler.
class BrandDomainsCard extends ConsumerStatefulWidget {
  const BrandDomainsCard({super.key, required this.brand});

  final AdminBrand brand;

  @override
  ConsumerState<BrandDomainsCard> createState() => _BrandDomainsCardState();
}

class _BrandDomainsCardState extends ConsumerState<BrandDomainsCard> {
  final _controller = TextEditingController();
  String? _inputError;
  bool _saving = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<bool> _write(
    Future<Object?> Function() action,
    String successMessage,
  ) async {
    setState(() => _saving = true);
    final ok = await runAdminWrite(
      context,
      action: action,
      successMessage: successMessage,
    );
    if (mounted) setState(() => _saving = false);
    return ok;
  }

  Future<void> _add() async {
    if (_saving) return;
    final domain = _controller.text.trim().toLowerCase();
    final error = Validators.domain(domain);
    setState(() => _inputError = error);
    if (error != null) return;

    final repository = ref.read(adminRepositoryProvider);
    final ok = await _write(
      () => repository.addBrandDomain(widget.brand.id, domain),
      AppStrings.adminDomainAdded,
    );
    if (ok && mounted) _controller.clear();
  }

  Future<void> _delete(AdminBrandDomain domain) async {
    final confirmed = await showAdminConfirmDialog(
      context,
      title: AppStrings.adminDeleteDomainTitle,
      message: AppStrings.adminDeleteDomainMessage(domain.domain),
      confirmLabel: AppStrings.adminDelete,
    );
    if (!confirmed || !mounted) return;
    final repository = ref.read(adminRepositoryProvider);
    await _write(
      () => repository.deleteBrandDomain(domain.id),
      AppStrings.adminDomainDeleted,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          for (final domain in widget.brand.domains)
            ListTile(
              leading: Icon(
                Icons.verified_outlined,
                color: riskLevelColor(context, RiskLevel.low),
              ),
              title: Text(domain.domain),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: AppStrings.adminDelete,
                onPressed: _saving ? null : () => _delete(domain),
              ),
            ),
          if (widget.brand.domains.isEmpty)
            const ListTile(title: Text(AppStrings.adminNoOfficialDomain)),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    keyboardType: TextInputType.url,
                    autocorrect: false,
                    onSubmitted: (_) => _add(),
                    decoration: InputDecoration(
                      labelText: AppStrings.adminAddDomainLabel,
                      hintText: AppStrings.adminAddDomainHint,
                      errorText: _inputError,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton.tonal(
                  onPressed: _saving ? null : _add,
                  child: const Text(AppStrings.adminAdd),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
