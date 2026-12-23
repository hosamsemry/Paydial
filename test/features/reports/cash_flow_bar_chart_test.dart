import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paydial/app/theme/app_theme.dart';
import 'package:paydial/core/date/budget_cycle.dart';
import 'package:paydial/core/localization/app_localizations.dart';
import 'package:paydial/core/money/money.dart';
import 'package:paydial/features/budgets/domain/cycle_summary.dart';
import 'package:paydial/features/reports/presentation/widgets/cash_flow_bar_chart.dart';

CycleSummary _makeSummary({
  required String id,
  required DateTime start,
  required DateTime end,
  required int incomeMajor,
  required int spentMajor,
}) {
  final income = Money.fromMinorUnits(incomeMajor * 100);
  final spent = Money.fromMinorUnits(spentMajor * 100);
  return CycleSummary(
    cycle: BudgetCycle(id: id, startDate: start, endDate: end),
    totalIncome: income,
    totalBudgeted: spent,
    totalSpent: spent,
    positiveUnusedTotal: const Money.zero(),
    netRemainingTotal: income - spent,
    overspentCategoriesCount: 0,
    categoryBudgets: const [],
  );
}

Widget _wrapChart(
  List<CycleSummary> summaries, {
  Locale locale = const Locale('en'),
  ThemeMode themeMode = ThemeMode.light,
  double width = 360,
}) {
  return MaterialApp(
    locale: locale,
    theme: AppTheme.lightFor(isArabic: locale.languageCode == 'ar'),
    darkTheme: AppTheme.darkFor(isArabic: locale.languageCode == 'ar'),
    themeMode: themeMode,
    supportedLocales: const [Locale('en'), Locale('ar')],
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: Scaffold(
      body: Center(
        child: SizedBox(
          width: width,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: CashFlowBarChart(cycleSummaries: summaries),
          ),
        ),
      ),
    ),
  );
}

void main() {
  // Ordered newest-first (matches ReportCashFlowTrendSection input)
  final sampleSummaries = [
    _makeSummary(
      id: 'dec',
      start: DateTime(2026, 12, 1),
      end: DateTime(2026, 12, 31),
      incomeMajor: 25000,
      spentMajor: 18500,
    ),
    _makeSummary(
      id: 'nov',
      start: DateTime(2026, 11, 1),
      end: DateTime(2026, 11, 30),
      incomeMajor: 15000,
      spentMajor: 19200, // negative net cash flow
    ),
    _makeSummary(
      id: 'oct',
      start: DateTime(2026, 10, 1),
      end: DateTime(2026, 10, 31),
      incomeMajor: 22000,
      spentMajor: 12000,
    ),
  ];

  testWidgets('renders empty state cleanly', (tester) async {
    await tester.pumpWidget(_wrapChart(const []));
    await tester.pumpAndSettle();

    expect(find.text('No budget cycle data available.'), findsOneWidget);
  });

  testWidgets(
    'displays spacious hero net, separated income/expense tiles, and selects cycles on tap',
    (tester) async {
      await tester.pumpWidget(_wrapChart(sampleSummaries, width: 320));
      await tester.pumpAndSettle();

      // Newest cycle (Dec) is selected by default
      expect(find.text('+6,500.00 EGP'), findsOneWidget);
      expect(find.text('25,000.00 EGP'), findsOneWidget);
      expect(find.text('18,500.00 EGP'), findsOneWidget);
      expect(find.text('Dec'), findsOneWidget);
      expect(find.text('Nov'), findsOneWidget);
      expect(find.text('Oct'), findsOneWidget);

      // Tap Nov (negative net cash flow cycle)
      await tester.tap(find.text('Nov'));
      await tester.pumpAndSettle();

      expect(find.text('-4,200.00 EGP'), findsOneWidget);
      expect(find.text('15,000.00 EGP'), findsOneWidget);
      expect(find.text('19,200.00 EGP'), findsOneWidget);
    },
  );

  testWidgets('toggles smoothly between Bars and Net Trend area chart', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrapChart(sampleSummaries, themeMode: ThemeMode.dark),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('cash_flow_bars_view')), findsOneWidget);

    // Switch to Net Trend mode
    await tester.tap(find.byIcon(Icons.show_chart_rounded));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('cash_flow_trend_view')), findsOneWidget);

    // Selecting Oct in trend mode updates the header
    await tester.tap(find.text('Oct'));
    await tester.pumpAndSettle();
    expect(find.text('+10,000.00 EGP'), findsOneWidget);
  });

  testWidgets('renders large numbers and RTL Arabic without overflow', (
    tester,
  ) async {
    final largeSummaries = [
      _makeSummary(
        id: 'big',
        start: DateTime(2026, 12, 1),
        end: DateTime(2026, 12, 31),
        incomeMajor: 1250000,
        spentMajor: 875400,
      ),
    ];

    await tester.pumpWidget(
      _wrapChart(largeSummaries, locale: const Locale('ar'), width: 320),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('syncs highlighted cycle with selectedCycleId prop', (
    tester,
  ) async {
    Widget buildWithSelected(String? cycleId) => MaterialApp(
      locale: const Locale('en'),
      theme: AppTheme.lightTheme,
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: CashFlowBarChart(
            cycleSummaries: sampleSummaries,
            selectedCycleId: cycleId,
          ),
        ),
      ),
    );

    await tester.pumpWidget(buildWithSelected('nov'));
    await tester.pumpAndSettle();
    expect(find.text('-4,200.00 EGP'), findsOneWidget);

    await tester.pumpWidget(buildWithSelected('oct'));
    await tester.pumpAndSettle();
    expect(find.text('+10,000.00 EGP'), findsOneWidget);
  });
}
