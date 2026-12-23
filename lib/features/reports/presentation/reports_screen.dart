import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:paydial/app/theme/app_theme.dart';
import 'package:paydial/app/widgets/app_error_state.dart';
import 'package:paydial/app/widgets/app_skeleton.dart';
import 'package:paydial/app/widgets/cycle_selector_bar.dart';
import 'package:paydial/core/date/budget_cycle.dart';
import 'package:paydial/core/localization/app_localizations.dart';
import 'package:paydial/core/providers/currency_provider.dart';
import 'package:paydial/core/providers/cycle_providers.dart';
import 'package:paydial/core/providers/guide_provider.dart';
import 'package:paydial/features/budgets/domain/cycle_summary.dart';
import 'package:paydial/features/onboarding/presentation/widgets/contextual_tip_card.dart';
import 'package:paydial/features/reports/presentation/widgets/report_budget_vs_actual_section.dart';
import 'package:paydial/features/reports/presentation/widgets/report_cash_flow_trend_section.dart';
import 'package:paydial/features/reports/presentation/widgets/report_cycle_over_cycle_section.dart';
import 'package:paydial/features/reports/presentation/widgets/report_spending_by_category_section.dart';
import 'package:paydial/features/reports/presentation/widgets/smart_nudges_card.dart';

class ReportsScreen extends ConsumerStatefulWidget {
  final bool showAppBar;
  const ReportsScreen({super.key, this.showAppBar = true});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  // 0 = All Sections (Fluid Page), 1 = Cash Flow, 2 = Categories, 3 = MoM Comparison, 4 = Budget vs Actual
  int _selectedFilterIndex = 0;
  String? _selectedDonutCategoryId;

  @override
  Widget build(BuildContext context) {
    ref.watch(primaryCurrencyProvider);
    final currentCycleAsync = ref.watch(currentCycleProvider);
    final selectedCycle = ref.watch(selectedCycleProvider);
    final allCyclesAsync = ref.watch(allCyclesProvider);

    final activeCycle = selectedCycle ?? currentCycleAsync.value;

    final content = Column(
      children: [
        allCyclesAsync.when(
          skipLoadingOnReload: true,
          loading: () => const SizedBox.shrink(),
          error: (e, s) => const SizedBox.shrink(),
          data: (cycles) {
            if (cycles.isEmpty) return const SizedBox.shrink();
            final current =
                (activeCycle != null &&
                    cycles.any((c) => c.id == activeCycle.id))
                ? activeCycle
                : cycles.first;

            return CycleSelectorBar(
              cycles: cycles,
              selectedCycle: current,
              currentCycleId: currentCycleAsync.asData?.value.id,
              onCycleSelected: (c) {
                setState(() => _selectedDonutCategoryId = null);
                ref.read(selectedCycleProvider.notifier).select(c);
              },
            );
          },
        ),
        Container(
          width: double.infinity,
          color: context.backgroundColor,
          padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterChip(
                  0,
                  context.l10n.allSections,
                  Icons.dashboard_outlined,
                ),
                const SizedBox(width: 8),
                _buildFilterChip(
                  1,
                  context.l10n.cashFlowTrendSection,
                  Icons.show_chart,
                ),
                const SizedBox(width: 8),
                _buildFilterChip(
                  2,
                  context.l10n.categoryDistributionSection,
                  Icons.pie_chart_outline,
                ),
                const SizedBox(width: 8),
                _buildFilterChip(
                  3,
                  context.l10n.cycleOverCycleSection,
                  Icons.compare_arrows_rounded,
                ),
                const SizedBox(width: 8),
                _buildFilterChip(
                  4,
                  context.l10n.budgetVsActualSection,
                  Icons.bar_chart_outlined,
                ),
              ],
            ),
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: activeCycle == null
              ? const AppSkeletonList(itemCount: 4, itemHeight: 110)
              : Consumer(
                  builder: (context, ref, _) {
                    final summaryAsync = ref.watch(
                      cycleSummaryProvider(activeCycle),
                    );

                    return summaryAsync.when(
                      skipLoadingOnReload: true,
                      loading: () =>
                          const AppSkeletonList(itemCount: 4, itemHeight: 110),
                      error: (err, stack) => AppErrorState(
                        onRetry: () => ref
                            .read(refreshTriggerProvider.notifier)
                            .trigger(),
                      ),
                      data: (summary) {
                        return allCyclesAsync.when(
                          skipLoadingOnReload: true,
                          loading: () => const AppSkeletonList(
                            itemCount: 4,
                            itemHeight: 110,
                          ),
                          error: (e, _) => AppErrorState(
                            onRetry: () => ref
                                .read(refreshTriggerProvider.notifier)
                                .trigger(),
                          ),
                          data: (cycles) => _buildFluidInsightsPage(
                            activeCycle: activeCycle,
                            summary: summary,
                            cycles: cycles,
                          ),
                        );
                      },
                    );
                  },
                ),
        ),
      ],
    );

    if (!widget.showAppBar) {
      return content;
    }

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.navInsights)),
      body: content,
    );
  }

  Widget _buildFilterChip(int index, String label, IconData icon) {
    final isSelected = _selectedFilterIndex == index;
    return FilterChip(
      selected: isSelected,
      showCheckmark: false,
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      avatar: Icon(
        icon,
        size: 15,
        color: isSelected ? context.primaryColor : context.textSecondary,
      ),
      label: Text(label),
      labelStyle: (context.textTheme.labelMedium ?? const TextStyle()).copyWith(
        fontSize: 12,
        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
        color: isSelected ? context.primaryColor : context.textPrimary,
      ),
      backgroundColor: context.surfaceColor,
      selectedColor: context.primaryLightColor,
      side: BorderSide(
        color: isSelected ? context.primaryColor : context.borderColor,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusPill),
      ),
      onSelected: (_) {
        setState(() => _selectedFilterIndex = index);
      },
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 19, color: context.primaryColor),
          const SizedBox(width: 8),
          Text(
            title,
            style: (context.textTheme.titleMedium ?? const TextStyle())
                .copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }

  Widget _buildFluidInsightsPage({
    required BudgetCycle activeCycle,
    required CycleSummary summary,
    required List<BudgetCycle> cycles,
  }) {
    final showAll = _selectedFilterIndex == 0;

    return ListView(
      padding: EdgeInsets.fromLTRB(
        16,
        12,
        16,
        24 + MediaQuery.of(context).padding.bottom,
      ),
      children: [
        ContextualTipCard(
          tipId: GuideTipId.insights,
          icon: Icons.insights_outlined,
          title: context.l10n.guideTipInsightsTitle,
          body: context.l10n.guideTipInsightsBody,
        ),
        if (showAll) const SmartNudgesCard(maxVisible: 3),
        if (showAll || _selectedFilterIndex == 1) ...[
          _buildSectionHeader(
            context.l10n.cashFlowTrendSection,
            Icons.show_chart,
          ),
          ReportCashFlowTrendSection(
            cycles: cycles,
            activeCycle: activeCycle,
          ),
          const SizedBox(height: 16),
        ],
        if (showAll || _selectedFilterIndex == 2) ...[
          _buildSectionHeader(
            context.l10n.categoryDistributionSection,
            Icons.pie_chart_outline_rounded,
          ),
          ReportSpendingByCategorySection(
            activeCycle: activeCycle,
            summary: summary,
            selectedCategoryId: _selectedDonutCategoryId,
            onCategorySelected: (categoryId) {
              setState(() => _selectedDonutCategoryId = categoryId);
            },
          ),
          const SizedBox(height: 16),
        ],
        if (showAll || _selectedFilterIndex == 3) ...[
          _buildSectionHeader(
            context.l10n.cycleOverCycleSection,
            Icons.compare_arrows_rounded,
          ),
          ReportCycleOverCycleSection(
            activeCycle: activeCycle,
            currentSummary: summary,
          ),
          const SizedBox(height: 16),
        ],
        if (showAll || _selectedFilterIndex == 4) ...[
          _buildSectionHeader(
            context.l10n.budgetVsActualSection,
            Icons.bar_chart_rounded,
          ),
          ReportBudgetVsActualSection(summary: summary),
        ],
      ],
    );
  }
}
