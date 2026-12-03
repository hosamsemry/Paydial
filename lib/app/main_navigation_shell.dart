import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:money_tracker/app/theme/app_theme.dart';
import 'package:money_tracker/app/widgets/floating_dock_nav_bar.dart';
import 'package:money_tracker/core/localization/app_localizations.dart';
import 'package:money_tracker/core/providers/cycle_providers.dart';
import 'package:money_tracker/features/budgets/presentation/budgets_screen.dart';
import 'package:money_tracker/features/dashboard/presentation/dashboard_screen.dart';
import 'package:money_tracker/features/reports/presentation/reports_screen.dart';
import 'package:money_tracker/features/transactions/presentation/transactions_screen.dart';

class MainNavigationShell extends ConsumerStatefulWidget {
  const MainNavigationShell({super.key});

  @override
  ConsumerState<MainNavigationShell> createState() =>
      _MainNavigationShellState();
}

class _MainNavigationShellState extends ConsumerState<MainNavigationShell> {
  final List<ScrollController> _tabScrollControllers = List.generate(
    4,
    (_) => ScrollController(),
  );

  @override
  void dispose() {
    for (final c in _tabScrollControllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _navigateToIndex(int index, int currentClampedIndex) {
    HapticFeedback.selectionClick();
    if (index == currentClampedIndex) {
      final controller = _tabScrollControllers[index];
      if (controller.positions.length == 1 && controller.offset > 0) {
        if (context.reduceMotion) {
          controller.jumpTo(0);
        } else {
          controller.animateTo(
            0,
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
          );
        }
      }
      return;
    }
    ref.read(currentNavigationIndexProvider.notifier).setIndex(index);
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = ref.watch(currentNavigationIndexProvider);
    final clampedIndex = currentIndex.clamp(0, _tabScrollControllers.length - 1);

    final screens = [
      PrimaryScrollController(
        controller: _tabScrollControllers[0],
        child: DashboardScreen(
          onNavigateToTransactions: () => _navigateToIndex(1, clampedIndex),
          onNavigateToBudgets: () => _navigateToIndex(2, clampedIndex),
        ),
      ),
      PrimaryScrollController(
        controller: _tabScrollControllers[1],
        child: const TransactionsScreen(),
      ),
      PrimaryScrollController(
        controller: _tabScrollControllers[2],
        child: const BudgetsScreen(),
      ),
      PrimaryScrollController(
        controller: _tabScrollControllers[3],
        child: const ReportsScreen(),
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: clampedIndex,
        children: screens,
      ),
      bottomNavigationBar: FloatingDockNavBar(
        selectedIndex: clampedIndex,
        onDestinationSelected: (i) => _navigateToIndex(i, clampedIndex),
        items: [
          FloatingDockItem(
            icon: Icons.grid_view_outlined,
            selectedIcon: Icons.grid_view_rounded,
            label: context.l10n.navDashboard,
          ),
          FloatingDockItem(
            icon: Icons.receipt_long_outlined,
            selectedIcon: Icons.receipt_long_rounded,
            label: context.l10n.navTransactions,
          ),
          FloatingDockItem(
            icon: Icons.pie_chart_outline_rounded,
            selectedIcon: Icons.pie_chart_rounded,
            label: context.l10n.navBudgets,
          ),
          FloatingDockItem(
            icon: Icons.insights_outlined,
            selectedIcon: Icons.insights_rounded,
            label: context.l10n.navInsights,
          ),
        ],
      ),
    );
  }
}
