import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:paydial/app/theme/app_theme.dart';
import 'package:paydial/app/widgets/app_error_state.dart';
import 'package:paydial/core/localization/app_localizations.dart';
import 'package:paydial/core/providers/cycle_providers.dart';
import 'package:paydial/features/categories/domain/category.dart';

class IncomeSourcesList extends ConsumerWidget {
  final VoidCallback onAddCategory;
  final ValueChanged<Category> onEditIncomeCategory;

  const IncomeSourcesList({
    super.key,
    required this.onAddCategory,
    required this.onEditIncomeCategory,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final incomeCategoriesAsync = ref.watch(incomeCategoriesProvider);

    return incomeCategoriesAsync.when(
      skipLoadingOnReload: true,
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, s) => AppErrorState(
        onRetry: () => ref.read(refreshTriggerProvider.notifier).trigger(),
      ),
      data: (incomeCategories) {
        if (incomeCategories.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.account_balance_wallet_outlined,
                    size: 48,
                    color: context.textSecondary,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    context.l10n.incomeSources,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: context.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.add_rounded),
                    label: Text(context.l10n.addIncomeCategory),
                    onPressed: onAddCategory,
                  ),
                ],
              ),
            ),
          );
        }

        return ListView.builder(
          key: const PageStorageKey('income_sources_list'),
          padding: EdgeInsets.fromLTRB(
            16,
            6,
            16,
            24 + MediaQuery.of(context).padding.bottom,
          ),
          itemCount: incomeCategories.length + 1,
          itemBuilder: (context, index) {
            if (index == incomeCategories.length) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.add_rounded),
                  label: Text(context.l10n.addIncomeCategory),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: onAddCategory,
                ),
              );
            }

            final cat = incomeCategories[index];

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => onEditIncomeCategory(cat),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: context.incomeColor.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.arrow_downward_rounded,
                          color: context.incomeColor,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.l10n.localizedCategoryName(cat.name),
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: context.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              context.l10n.expectedIncomeText(
                                cat.defaultBudget.toFormattedString(
                                  includeCurrency: false,
                                ),
                              ),
                              style: TextStyle(
                                fontSize: 12,
                                color: context.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit_outlined, size: 20),
                        tooltip: context.l10n.edit,
                        visualDensity: VisualDensity.compact,
                        onPressed: () => onEditIncomeCategory(cat),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
