import 'package:flutter/material.dart';
import 'package:paydial/core/date/budget_cycle.dart';
import 'package:paydial/features/accounts/presentation/accounts_screen.dart';
import 'package:paydial/features/bills/presentation/bills_screen.dart';
import 'package:paydial/features/budgets/presentation/cycle_summary_screen.dart';
import 'package:paydial/features/onboarding/presentation/first_time_guide_screen.dart';
import 'package:paydial/features/presets/presentation/presets_management_screen.dart';
import 'package:paydial/features/savings/presentation/goals_screen.dart';
import 'package:paydial/features/settings/presentation/settings_screen.dart';

/// Centralized named route registry for Paydial's secondary screens.
///
/// Works seamlessly with [MaterialApp.onGenerateRoute] and keeps the global
/// lock overlay (`MaterialApp.builder`) covering every pushed route.
abstract final class AppRoutes {
  static const String settings = '/settings';
  static const String accounts = '/accounts';
  static const String presets = '/presets';
  static const String bills = '/bills';
  static const String goals = '/goals';
  static const String cycleSummary = '/cycle-summary';
  static const String guide = '/guide';

  static Route<dynamic>? onGenerateRoute(RouteSettings routeSettings) {
    switch (routeSettings.name) {
      case settings:
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (_) => const SettingsScreen(),
        );
      case accounts:
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (_) => const AccountsScreen(),
        );
      case presets:
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (_) => const PresetsManagementScreen(),
        );
      case bills:
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (_) => const BillsScreen(),
        );
      case goals:
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (_) => const GoalsScreen(),
        );
      case guide:
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (_) => const FirstTimeGuideScreen(isReplay: true),
        );
      case cycleSummary:
        final cycle = routeSettings.arguments;
        if (cycle is BudgetCycle) {
          return MaterialPageRoute<void>(
            settings: routeSettings,
            builder: (_) => CycleSummaryScreen(cycle: cycle),
          );
        }
        return null;
      default:
        return null;
    }
  }
}
