import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_strings.dart';
import '../../models/app_role.dart';
import '../../models/kul_answer.dart';
import '../../models/risk_level.dart';
import '../../providers/kul_provider.dart';
import '../../services/kul_format.dart';
import '../../services/kul_matcher.dart';
import '../../widgets/empty_view.dart';
import '../../widgets/kul_mascot.dart';
import '../../widgets/section_title.dart';
import '../../widgets/status_chip.dart';
import 'admin_async_view.dart';
import 'admin_refresh_list.dart';

const _categoryOrder = [
  KulCategory.dolandiricilik,
  KulCategory.uygulama,
  KulCategory.sohbet,
];

class AdminKulAnswersScreen extends ConsumerStatefulWidget {
  const AdminKulAnswersScreen({super.key});

  @override
  ConsumerState<AdminKulAnswersScreen> createState() =>
      _AdminKulAnswersScreenState();
}

class _AdminKulAnswersScreenState extends ConsumerState<AdminKulAnswersScreen> {
  final _questionController = TextEditingController();
  KulMatchResult? _result;

  @override
  void dispose() {
    _questionController.dispose();
    super.dispose();
  }

  Future<void> _open(String id) async {
    await context.push('/admin/kul/$id');
    if (!mounted) return;
    setState(() => _result = null);
    ref.invalidate(adminKulAnswersProvider);
  }

  /// Rol filtresi olmadan, etkin cevaplarda dener.
  void _try(List<KulAnswer> answers) {
    final question = _questionController.text.trim();
    if (question.isEmpty) return;
    setState(
      () => _result = ref.read(kulMatcherProvider).match(question, [
        for (final answer in answers)
          if (answer.isActive) answer,
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.kulAdminTitle)),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text(AppStrings.kulAdminNew),
        onPressed: () => _open('new'),
      ),
      body: SafeArea(
        child: AdminAsyncView<List<KulAnswer>>(
          provider: adminKulAnswersProvider,
          builder: (answers, onRefresh) => answers.isEmpty
              ? const EmptyView(message: AppStrings.kulAdminEmpty)
              : AdminRefreshList(
                  onRefresh: onRefresh,
                  padding: const EdgeInsets.all(20),
                  spacing: 12,
                  bottomSpace: 80,
                  children: [
                    _tryCard(answers),
                    for (final category in _categoryOrder)
                      ..._group(category, answers),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _tryCard(List<KulAnswer> answers) {
    final result = _result;
    final best = result?.best;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SectionTitle(AppStrings.kulAdminTryTitle, topSpace: 0),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _questionController,
                    maxLength: 200,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => _try(answers),
                    decoration: const InputDecoration(
                      hintText: AppStrings.kulAdminTryHint,
                      counterText: '',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _questionController,
                  builder: (context, value, _) => FilledButton(
                    onPressed: value.text.trim().isEmpty
                        ? null
                        : () => _try(answers),
                    child: const Text(AppStrings.kulAdminTryButton),
                  ),
                ),
              ],
            ),
            if (result != null)
              InkWell(
                onTap: best == null ? null : () => _open('${best.answer.id}'),
                child: Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    kulTryResultText(result),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  List<Widget> _group(KulCategory category, List<KulAnswer> answers) {
    final items = [
      for (final answer in answers)
        if (answer.category == category) answer,
    ];
    if (items.isEmpty) return const [];

    return [
      SectionTitle(
        '${kulCategoryLabel(category)} · ${items.length}',
        topSpace: 8,
      ),
      Card(
        child: Column(
          children: [
            for (final (index, answer) in items.indexed) ...[
              if (index > 0) const Divider(height: 1),
              _row(answer),
            ],
          ],
        ),
      ),
    ];
  }

  Widget _row(KulAnswer answer) {
    final roles = [
      for (final role in answer.roles)
        role == AppRole.familyViewer
            ? AppStrings.kulRoleFamily
            : AppStrings.kulRoleUser,
    ].join(', ');
    final summary = AppStrings.kulAdminRowSummary(
      answer.examples.length,
      answer.sortOrder,
    );

    return ListTile(
      leading: KulMascot(mood: answer.mood, size: 36, showHalo: false),
      title: Text(answer.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text('$summary · $roles'),
      trailing: answer.isActive
          ? const Icon(Icons.chevron_right)
          : const StatusChip(
              label: AppStrings.kulAdminInactive,
              tone: RiskLevel.medium,
            ),
      onTap: () => _open('${answer.id}'),
    );
  }
}
