import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:paydial/core/date/budget_cycle.dart';
import 'package:paydial/core/localization/app_localizations.dart';
import 'package:paydial/core/providers/cycle_providers.dart';
import 'package:paydial/features/budgets/domain/cycle_summary.dart';
import 'package:paydial/features/reports/presentation/widgets/cash_flow_bar_chart.dart';

class ReportCashFlowTrendSection extends ConsumerWidget {
  final List<BudgetCycle> cycles;

  const ReportCashFlowTrendSection({super.key, required this.cycles});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (cycles.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Center(child: Text(context.l10n.noCyclesRecordedYet)),
        ),
      );
    }

    final recentCycles = cycles.take(6).toList();
    final summaries = <CycleSummary>[];
    var isLoading = false;

    for (final cycle in recentCycles) {
      final asyncSummary = ref.watch(cycleSummaryProvider(cycle));
      if (asyncSummary.isLoading) {
        isLoading = true;
      } else if (asyncSummary.hasValue && asyncSummary.value != null) {
        summaries.add(asyncSummary.value!);
      }
    }

    if (isLoading && summaries.length < recentCycles.length) {
      return const Center(child: CircularProgressIndicator());
    }

    return CashFlowBarChart(cycleSummaries: summaries);
  }
}
