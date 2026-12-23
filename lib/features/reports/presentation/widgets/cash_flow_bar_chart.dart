import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:paydial/app/theme/app_theme.dart';
import 'package:paydial/core/localization/app_localizations.dart';
import 'package:paydial/core/money/money.dart';
import 'package:paydial/features/budgets/domain/cycle_summary.dart';

enum _CashFlowChartMode { bars, trend }

class CashFlowBarChart extends StatefulWidget {
  final List<CycleSummary> cycleSummaries;
  final String? selectedCycleId;
  final bool isAmountsHidden;

  const CashFlowBarChart({
    super.key,
    required this.cycleSummaries,
    this.selectedCycleId,
    this.isAmountsHidden = false,
  });

  @override
  State<CashFlowBarChart> createState() => _CashFlowBarChartState();
}

class _CashFlowBarChartState extends State<CashFlowBarChart>
    with SingleTickerProviderStateMixin {
  int? _selectedCycleIndex;
  _CashFlowChartMode _chartMode = _CashFlowChartMode.bars;

  late final AnimationController _revealController;
  late final Animation<double> _revealAnimation;
  bool _hasStartedReveal = false;

  int? _indexForCycleId(String? cycleId, List<CycleSummary> rawSummaries) {
    if (cycleId == null || rawSummaries.isEmpty) return null;
    final chronological = rawSummaries.reversed.toList();
    final idx = chronological.indexWhere((s) => s.cycle.id == cycleId);
    return idx >= 0 ? idx : null;
  }

  @override
  void initState() {
    super.initState();
    _selectedCycleIndex = _indexForCycleId(
      widget.selectedCycleId,
      widget.cycleSummaries,
    );
    _revealController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
    _revealAnimation = CurvedAnimation(
      parent: _revealController,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_hasStartedReveal) {
      _hasStartedReveal = true;
      if (context.reduceMotion) {
        _revealController.value = 1.0;
      } else {
        _revealController.forward();
      }
    }
  }

  @override
  void didUpdateWidget(covariant CashFlowBarChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedCycleId != oldWidget.selectedCycleId ||
        (oldWidget.cycleSummaries.isEmpty &&
            widget.cycleSummaries.isNotEmpty)) {
      _selectedCycleIndex = _indexForCycleId(
        widget.selectedCycleId,
        widget.cycleSummaries,
      );
    } else if (_selectedCycleIndex != null &&
        _selectedCycleIndex! >= widget.cycleSummaries.length) {
      _selectedCycleIndex = _indexForCycleId(
        widget.selectedCycleId,
        widget.cycleSummaries,
      );
    }
  }

  @override
  void dispose() {
    _revealController.dispose();
    super.dispose();
  }

  void _selectCycle(int index) {
    if (_selectedCycleIndex == index) return;
    HapticFeedback.selectionClick();
    setState(() => _selectedCycleIndex = index);
  }

  void _setChartMode(_CashFlowChartMode mode) {
    if (_chartMode == mode) return;
    HapticFeedback.selectionClick();
    setState(() => _chartMode = mode);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final incomeColor = context.incomeColor;
    // Spending is neutral terracotta; red is reserved for going over budget.
    final expenseColor = context.expenseColor;
    final textSecondary = context.textSecondary;

    if (widget.cycleSummaries.isEmpty) {
      return Container(
        decoration: context.editorialCardDecoration(radius: AppTheme.radiusLg),
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Text(
            context.l10n.noDataAvailable,
            style: context.bodyStyle(color: textSecondary),
          ),
        ),
      );
    }

    // Chronological order (oldest to newest for the chart)
    final summaries = widget.cycleSummaries.reversed.toList();
    final activeIndex =
        (_selectedCycleIndex != null && _selectedCycleIndex! < summaries.length)
        ? _selectedCycleIndex!
        : summaries.length - 1;
    final selected = summaries[activeIndex];

    final netMinor =
        selected.totalIncome.inMinorUnits - selected.totalSpent.inMinorUnits;
    final isPositive = netMinor >= 0;
    final savingsPct = selected.totalIncome.inMinorUnits > 0
        ? ((netMinor / selected.totalIncome.inMinorUnits) * 100).clamp(
            -999.0,
            100.0,
          )
        : 0.0;
    final netColor = netMinor == 0
        ? context.textPrimary
        : (isPositive ? incomeColor : expenseColor);
    final currencySymbol = context.l10n.currencySymbol;
    final hidden = widget.isAmountsHidden;
    final netText = hidden
        ? '••••'
        : Money.fromMinorUnits(
            netMinor,
          ).toFormattedString(showSign: true, currencySymbol: currencySymbol);
    final incomeText = hidden
        ? '••••'
        : selected.totalIncome.toFormattedString(
            currencySymbol: currencySymbol,
          );
    final expenseText = hidden
        ? '••••'
        : selected.totalSpent.toFormattedString(currencySymbol: currencySymbol);

    return Container(
      decoration: context.editorialCardDecoration(radius: AppTheme.radiusLg),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Cycle Date Range + Savings Rate Pill
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(
                      Icons.calendar_today_rounded,
                      size: 13,
                      color: context.textTertiary,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        selected.cycle.formattedRange,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.captionStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              _SavingsRatePill(
                label: context.l10n.savingsPercent(
                  savingsPct.toStringAsFixed(1),
                  isPositive,
                ),
                isPositive: isPositive,
              ),
            ],
          ),

          const SizedBox(height: 14),

          // 2. Hero Net Cash Flow (dedicated stage, generous breathing room)
          Text(
            context.l10n.netCashFlow,
            style: context.captionStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          AnimatedSwitcher(
            duration: context.motionDuration(const Duration(milliseconds: 180)),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            layoutBuilder: (currentChild, previousChildren) => Stack(
              alignment: AlignmentDirectional.centerStart,
              children: [
                ...previousChildren,
                ?currentChild,
              ],
            ),
            child: FittedBox(
              key: ValueKey('net_${selected.cycle.id}_$netMinor'),
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                netText,
                maxLines: 1,
                style: context.amountStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: netColor,
                  letterSpacing: hidden ? 2.0 : -0.4,
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // 3. Income & Expenses Recessed Metric Tiles (clean 12px separation)
          Row(
            children: [
              Expanded(
                child: _FlowStatTile(
                  label: context.l10n.incomeLabel,
                  amount: incomeText,
                  accentColor: incomeColor,
                  badgeBackground: context.incomeLightColor,
                  icon: Icons.south_west_rounded,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _FlowStatTile(
                  label: context.l10n.expensesLabel,
                  amount: expenseText,
                  accentColor: expenseColor,
                  badgeBackground: context.expenseLightColor,
                  icon: Icons.north_east_rounded,
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),
          Divider(height: 1, color: context.dividerColor),
          const SizedBox(height: 14),

          // 4. Chart Toolbar: Legend + Mode Switcher (Bars / Net Trend)
          Row(
            children: [
              Expanded(
                child: _chartMode == _CashFlowChartMode.bars
                    ? Wrap(
                        spacing: 14,
                        runSpacing: 6,
                        children: [
                          _LegendDot(
                            color: incomeColor,
                            label: context.l10n.incomeLabel,
                          ),
                          _LegendDot(
                            color: expenseColor,
                            label: context.l10n.expensesLabel,
                          ),
                        ],
                      )
                    : _LegendDot(
                        color: netColor,
                        label: context.l10n.netCashFlow,
                      ),
              ),
              const SizedBox(width: 8),
              _ChartModeToggle(
                mode: _chartMode,
                isDark: isDark,
                onChanged: _setChartMode,
              ),
            ],
          ),

          const SizedBox(height: 16),

          // 5. Animated Interactive Chart Area
          AnimatedBuilder(
            animation: _revealAnimation,
            builder: (context, _) {
              final progress = _revealAnimation.value;
              return AnimatedSwitcher(
                duration: context.motionDuration(
                  const Duration(milliseconds: 220),
                ),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                child: _chartMode == _CashFlowChartMode.bars
                    ? _GroupedCashFlowBars(
                        key: const ValueKey('cash_flow_bars_view'),
                        summaries: summaries,
                        selectedIndex: activeIndex,
                        revealProgress: progress,
                        onSelect: _selectCycle,
                      )
                    : _NetCashFlowTrendArea(
                        key: const ValueKey('cash_flow_trend_view'),
                        summaries: summaries,
                        selectedIndex: activeIndex,
                        revealProgress: progress,
                        onSelect: _selectCycle,
                      ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SavingsRatePill extends StatelessWidget {
  final String label;
  final bool isPositive;

  const _SavingsRatePill({required this.label, required this.isPositive});

  @override
  Widget build(BuildContext context) {
    final fg = isPositive ? context.incomeColor : context.expenseColor;
    final bg = isPositive
        ? context.incomeLightColor
        : context.expenseLightColor;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppTheme.radiusPill),
        border: Border.all(color: fg.withValues(alpha: 0.18)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isPositive
                ? Icons.trending_up_rounded
                : Icons.trending_down_rounded,
            size: 13,
            color: fg,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: context.captionStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

class _FlowStatTile extends StatelessWidget {
  final String label;
  final String amount;
  final Color accentColor;
  final Color badgeBackground;
  final IconData icon;

  const _FlowStatTile({
    required this.label,
    required this.amount,
    required this.accentColor,
    required this.badgeBackground,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: isDark
            ? context.backgroundColor
            : context.backgroundColor.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(
          color: context.borderColor.withValues(alpha: isDark ? 0.85 : 0.75),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: badgeBackground,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 12, color: accentColor),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.captionStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: context.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              amount,
              maxLines: 1,
              style: context.amountStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: accentColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: context.captionStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: context.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _ChartModeToggle extends StatelessWidget {
  final _CashFlowChartMode mode;
  final bool isDark;
  final ValueChanged<_CashFlowChartMode> onChanged;

  const _ChartModeToggle({
    required this.mode,
    required this.isDark,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: context.backgroundColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
        border: Border.all(color: context.borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildSegment(
            context,
            target: _CashFlowChartMode.bars,
            icon: Icons.bar_chart_rounded,
            semanticLabel:
                '${context.l10n.incomeLabel} / ${context.l10n.expensesLabel}',
          ),
          const SizedBox(width: 2),
          _buildSegment(
            context,
            target: _CashFlowChartMode.trend,
            icon: Icons.show_chart_rounded,
            semanticLabel: context.l10n.netCashFlow,
          ),
        ],
      ),
    );
  }

  Widget _buildSegment(
    BuildContext context, {
    required _CashFlowChartMode target,
    required IconData icon,
    required String semanticLabel,
  }) {
    final isActive = mode == target;
    return Semantics(
      button: true,
      selected: isActive,
      label: semanticLabel,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTheme.radiusXs + 1),
        onTap: () => onChanged(target),
        child: AnimatedContainer(
          duration: context.motionDuration(const Duration(milliseconds: 180)),
          curve: Curves.easeOutCubic,
          width: 32,
          height: 26,
          decoration: BoxDecoration(
            color: isActive ? context.surfaceColor : Colors.transparent,
            borderRadius: BorderRadius.circular(AppTheme.radiusXs + 1),
            border: isActive
                ? Border.all(
                    color: context.borderColor.withValues(
                      alpha: isDark ? 0.9 : 0.8,
                    ),
                  )
                : null,
          ),
          child: Icon(
            icon,
            size: 16,
            color: isActive ? context.primaryColor : context.textTertiary,
          ),
        ),
      ),
    );
  }
}

/// Sculpted grouped bar chart with nice Y-axis scale, dashed horizontal gridlines,
/// focus dimming on unselected cycles, and smooth vertical reveal.
class _GroupedCashFlowBars extends StatelessWidget {
  static const double _plotHeight = 152;
  static const double _xAxisHeight = 32;
  static const double _yAxisWidth = 40;

  final List<CycleSummary> summaries;
  final int selectedIndex;
  final double revealProgress;
  final ValueChanged<int> onSelect;

  const _GroupedCashFlowBars({
    super.key,
    required this.summaries,
    required this.selectedIndex,
    required this.revealProgress,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final incomeColor = context.incomeColor;
    final expenseColor = context.expenseColor;

    double maxMajor = 0;
    for (final s in summaries) {
      maxMajor = math.max(maxMajor, s.totalIncome.inMajorUnits);
      maxMajor = math.max(maxMajor, s.totalSpent.inMajorUnits);
    }
    final axisMax = _niceAxisCeiling(maxMajor);
    final ticks = <double>[axisMax, axisMax / 2, 0];

    final barWidth = summaries.length <= 4 ? 15.0 : 12.0;

    return SizedBox(
      height: _plotHeight + _xAxisHeight,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Y-axis tick labels
          Padding(
            padding: const EdgeInsets.only(bottom: _xAxisHeight),
            child: SizedBox(
              width: _yAxisWidth,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: ticks
                    .map(
                      (v) => Text(
                        _formatCompactAxisValue(v),
                        maxLines: 1,
                        style: context.amountStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w500,
                          color: context.textTertiary,
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          ),
          const SizedBox(width: 10),
          // Plot area + X-axis labels
          Expanded(
            child: Stack(
              children: [
                // Horizontal dashed gridlines & solid baseline
                Positioned(
                  left: 0,
                  right: 0,
                  top: 6,
                  height: _plotHeight - 6,
                  child: CustomPaint(
                    painter: _HorizontalGridPainter(
                      gridColor: context.borderColor.withValues(
                        alpha: isDark ? 0.55 : 0.8,
                      ),
                      baselineColor: context.borderColor,
                      zeroFraction: 1.0,
                      lineFractions: const [0.0, 0.5, 1.0],
                    ),
                  ),
                ),

                // Interactive bar columns
                Row(
                  mainAxisAlignment: summaries.length <= 2
                      ? MainAxisAlignment.spaceEvenly
                      : MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: List.generate(summaries.length, (index) {
                    final s = summaries[index];
                    final isSelected = index == selectedIndex;
                    final label = DateFormat('MMM').format(s.cycle.startDate);

                    const availableBarHeight = _plotHeight - 10;
                    final rawIncomeRatio = axisMax > 0
                        ? (s.totalIncome.inMajorUnits / axisMax).clamp(0.0, 1.0)
                        : 0.0;
                    final rawExpenseRatio = axisMax > 0
                        ? (s.totalSpent.inMajorUnits / axisMax).clamp(0.0, 1.0)
                        : 0.0;

                    final incomeHeight = s.totalIncome.inMinorUnits == 0
                        ? 3.0
                        : math.max(
                            4.0,
                            rawIncomeRatio *
                                availableBarHeight *
                                revealProgress,
                          );
                    final expenseHeight = s.totalSpent.inMinorUnits == 0
                        ? 3.0
                        : math.max(
                            4.0,
                            rawExpenseRatio *
                                availableBarHeight *
                                revealProgress,
                          );

                    final child = Semantics(
                      button: true,
                      selected: isSelected,
                      label:
                          '$label: ${context.l10n.incomeLabel} ${s.totalIncome.toFormattedString()}, ${context.l10n.expensesLabel} ${s.totalSpent.toFormattedString()}',
                      child: InkWell(
                        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                        onTap: () => onSelect(index),
                        child: Column(
                          children: [
                            Expanded(
                              child: AnimatedContainer(
                                duration: context.motionDuration(
                                  const Duration(milliseconds: 220),
                                ),
                                curve: Curves.easeOutCubic,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(
                                    AppTheme.radiusSm,
                                  ),
                                  color: isSelected
                                      ? context.primaryColor.withValues(
                                          alpha: isDark ? 0.13 : 0.065,
                                        )
                                      : Colors.transparent,
                                ),
                                alignment: Alignment.bottomCenter,
                                child: AnimatedOpacity(
                                  duration: context.motionDuration(
                                    const Duration(milliseconds: 200),
                                  ),
                                  opacity: isSelected ? 1.0 : 0.44,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      _SculptedBar(
                                        width: barWidth,
                                        height: incomeHeight,
                                        color: incomeColor,
                                        isZero: s.totalIncome.inMinorUnits == 0,
                                        isDark: isDark,
                                      ),
                                      const SizedBox(width: 4),
                                      _SculptedBar(
                                        width: barWidth,
                                        height: expenseHeight,
                                        color: expenseColor,
                                        isZero: s.totalSpent.inMinorUnits == 0,
                                        isDark: isDark,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(
                              height: _xAxisHeight,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const SizedBox(height: 4),
                                  Text(
                                    label,
                                    maxLines: 1,
                                    style: context.captionStyle(
                                      fontSize: 11,
                                      fontWeight: isSelected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: isSelected
                                          ? context.textPrimary
                                          : context.textTertiary,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  AnimatedContainer(
                                    duration: context.motionDuration(
                                      const Duration(milliseconds: 200),
                                    ),
                                    width: isSelected ? 12 : 0,
                                    height: 3,
                                    decoration: BoxDecoration(
                                      color: context.primaryColor,
                                      borderRadius: BorderRadius.circular(
                                        AppTheme.radiusPill,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );

                    return summaries.length <= 2
                        ? ConstrainedBox(
                            constraints: const BoxConstraints(minWidth: 68),
                            child: child,
                          )
                        : Expanded(child: child);
                  }),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SculptedBar extends StatelessWidget {
  final double width;
  final double height;
  final Color color;
  final bool isZero;
  final bool isDark;

  const _SculptedBar({
    required this.width,
    required this.height,
    required this.color,
    required this.isZero,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(5)),
        color: isZero ? color.withValues(alpha: 0.24) : null,
        gradient: isZero
            ? null
            : LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  color,
                  color.withValues(alpha: isDark ? 0.68 : 0.78),
                ],
              ),
      ),
    );
  }
}

/// Smooth monotone cubic area chart showing Net Cash Flow (surplus / deficit)
/// across cycles with tap & horizontal drag selection.
class _NetCashFlowTrendArea extends StatelessWidget {
  static const double _plotHeight = 152;
  static const double _xAxisHeight = 32;
  static const double _yAxisWidth = 40;

  final List<CycleSummary> summaries;
  final int selectedIndex;
  final double revealProgress;
  final ValueChanged<int> onSelect;

  const _NetCashFlowTrendArea({
    super.key,
    required this.summaries,
    required this.selectedIndex,
    required this.revealProgress,
    required this.onSelect,
  });

  void _handlePointer(
    double localDx,
    double totalWidth, {
    required bool isRtl,
  }) {
    if (summaries.isEmpty || totalWidth <= 0) return;
    if (summaries.length == 1) {
      onSelect(0);
      return;
    }
    final normalized = (localDx / totalWidth).clamp(0.0, 1.0);
    final effective = isRtl ? 1.0 - normalized : normalized;
    final idx = (effective * summaries.length)
        .floor()
        .clamp(0, summaries.length - 1);
    onSelect(idx);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final netValues = summaries
        .map((s) => s.totalIncome.inMajorUnits - s.totalSpent.inMajorUnits)
        .toList();

    final maxPos = netValues.fold<double>(0.0, (m, v) => math.max(m, v));
    final maxNeg = netValues.fold<double>(0.0, (m, v) => math.max(m, -v));

    late final double axisMax;
    late final double axisMin;
    late final List<double> ticks;
    if (maxPos > 0 && maxNeg > 0) {
      final bound = _niceAxisCeiling(math.max(maxPos, maxNeg));
      axisMax = bound;
      axisMin = -bound;
      ticks = [bound, 0, -bound];
    } else if (maxNeg > 0) {
      final bound = _niceAxisCeiling(maxNeg);
      axisMax = 0;
      axisMin = -bound;
      ticks = [0, -bound / 2, -bound];
    } else {
      final bound = _niceAxisCeiling(maxPos);
      axisMax = bound;
      axisMin = 0;
      ticks = [bound, bound / 2, 0];
    }

    final span = axisMax - axisMin;
    final zeroFraction = span > 0 ? (axisMax / span).clamp(0.0, 1.0) : 1.0;

    return SizedBox(
      height: _plotHeight + _xAxisHeight,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: _xAxisHeight),
            child: SizedBox(
              width: _yAxisWidth,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: ticks
                    .map(
                      (v) => Text(
                        _formatCompactAxisValue(v),
                        maxLines: 1,
                        style: context.amountStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w500,
                          color: context.textTertiary,
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              children: [
                SizedBox(
                  height: _plotHeight,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTapDown: (details) => _handlePointer(
                          details.localPosition.dx,
                          constraints.maxWidth,
                          isRtl: isRtl,
                        ),
                        onHorizontalDragUpdate: (details) => _handlePointer(
                          details.localPosition.dx,
                          constraints.maxWidth,
                          isRtl: isRtl,
                        ),
                        child: CustomPaint(
                          size: Size(constraints.maxWidth, _plotHeight),
                          painter: _NetTrendChartPainter(
                            values: netValues,
                            axisMin: axisMin,
                            axisMax: axisMax,
                            zeroFraction: zeroFraction,
                            selectedIndex: selectedIndex,
                            revealProgress: revealProgress,
                            isRtl: isRtl,
                            incomeColor: context.incomeColor,
                            expenseColor: context.expenseColor,
                            surfaceColor: context.surfaceColor,
                            gridColor: context.borderColor.withValues(
                              alpha: isDark ? 0.55 : 0.8,
                            ),
                            baselineColor: context.borderColor,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                SizedBox(
                  height: _xAxisHeight,
                  child: Row(
                    children: List.generate(summaries.length, (index) {
                      final isSelected = index == selectedIndex;
                      final label = DateFormat(
                        'MMM',
                      ).format(summaries[index].cycle.startDate);
                      return Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => onSelect(index),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const SizedBox(height: 4),
                              Text(
                                label,
                                maxLines: 1,
                                style: context.captionStyle(
                                  fontSize: 11,
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: isSelected
                                      ? context.textPrimary
                                      : context.textTertiary,
                                ),
                              ),
                              const SizedBox(height: 3),
                              AnimatedContainer(
                                duration: context.motionDuration(
                                  const Duration(milliseconds: 200),
                                ),
                                width: isSelected ? 12 : 0,
                                height: 3,
                                decoration: BoxDecoration(
                                  color: context.primaryColor,
                                  borderRadius: BorderRadius.circular(
                                    AppTheme.radiusPill,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HorizontalGridPainter extends CustomPainter {
  final Color gridColor;
  final Color baselineColor;
  final double zeroFraction;
  final List<double> lineFractions;

  _HorizontalGridPainter({
    required this.gridColor,
    required this.baselineColor,
    required this.zeroFraction,
    required this.lineFractions,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final dashedPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    final baselinePaint = Paint()
      ..color = baselineColor
      ..strokeWidth = 1.2;

    for (final fraction in lineFractions) {
      final y = size.height * fraction;
      final isBaseline = (fraction - zeroFraction).abs() < 0.001;
      if (isBaseline) {
        canvas.drawLine(Offset(0, y), Offset(size.width, y), baselinePaint);
      } else {
        _drawDashedHorizontalLine(canvas, y, size.width, dashedPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _HorizontalGridPainter oldDelegate) =>
      oldDelegate.gridColor != gridColor ||
      oldDelegate.baselineColor != baselineColor ||
      oldDelegate.zeroFraction != zeroFraction;
}

class _NetTrendChartPainter extends CustomPainter {
  final List<double> values;
  final double axisMin;
  final double axisMax;
  final double zeroFraction;
  final int selectedIndex;
  final double revealProgress;
  final bool isRtl;
  final Color incomeColor;
  final Color expenseColor;
  final Color surfaceColor;
  final Color gridColor;
  final Color baselineColor;

  _NetTrendChartPainter({
    required this.values,
    required this.axisMin,
    required this.axisMax,
    required this.zeroFraction,
    required this.selectedIndex,
    required this.revealProgress,
    required this.isRtl,
    required this.incomeColor,
    required this.expenseColor,
    required this.surfaceColor,
    required this.gridColor,
    required this.baselineColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;

    const topPad = 10.0;
    const bottomPad = 6.0;
    final chartHeight = math.max(1.0, size.height - topPad - bottomPad);
    final span = math.max(0.0001, axisMax - axisMin);
    final zeroY = topPad + chartHeight * zeroFraction;

    // 1. Horizontal gridlines & zero baseline
    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    final basePaint = Paint()
      ..color = baselineColor
      ..strokeWidth = 1.2;

    for (final fraction in const [0.0, 0.5, 1.0]) {
      final y = topPad + chartHeight * fraction;
      if ((fraction - zeroFraction).abs() < 0.01) {
        canvas.drawLine(Offset(0, y), Offset(size.width, y), basePaint);
      } else {
        _drawDashedHorizontalLine(canvas, y, size.width, gridPaint);
      }
    }

    // 2. Compute screen coordinates for each cycle centered in its column
    final slotWidth = size.width / values.length;
    final points = <Offset>[];
    for (var i = 0; i < values.length; i++) {
      final visualIndex = isRtl ? (values.length - 1 - i) : i;
      final x = slotWidth * (visualIndex + 0.5);
      final targetY = topPad + ((axisMax - values[i]) / span) * chartHeight;
      final animatedY = zeroY + (targetY - zeroY) * revealProgress;
      points.add(Offset(x, animatedY));
    }

    // 3. Vertical dashed guide line for the selected cycle
    final safeSelected = selectedIndex.clamp(0, points.length - 1);
    final selectedPt = points[safeSelected];
    final selectedColor = values[safeSelected] >= 0
        ? incomeColor
        : expenseColor;
    final guidePaint = Paint()
      ..color = selectedColor.withValues(alpha: 0.35)
      ..strokeWidth = 1.2;
    _drawDashedVerticalLine(
      canvas,
      selectedPt.dx,
      topPad,
      size.height - bottomPad,
      guidePaint,
    );

    // 4. Smooth curve + soft gradient fills clipped cleanly above & below zero
    if (points.length >= 2) {
      final linePath = _buildMonotonePath(points);
      final fillPath = Path.from(linePath)
        ..lineTo(points.last.dx, zeroY)
        ..lineTo(points.first.dx, zeroY)
        ..close();

      // Positive region fill (above zeroY)
      if (zeroY > topPad) {
        canvas.save();
        canvas.clipRect(Rect.fromLTRB(0, 0, size.width, zeroY));
        final posPaint = Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              incomeColor.withValues(alpha: 0.24),
              incomeColor.withValues(alpha: 0.02),
            ],
          ).createShader(Rect.fromLTRB(0, topPad, size.width, zeroY));
        canvas.drawPath(fillPath, posPaint);

        final posLinePaint = Paint()
          ..color = incomeColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;
        canvas.drawPath(linePath, posLinePaint);
        canvas.restore();
      }

      // Negative region fill (below zeroY)
      if (zeroY < size.height - bottomPad) {
        canvas.save();
        canvas.clipRect(Rect.fromLTRB(0, zeroY, size.width, size.height));
        final negPaint = Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              expenseColor.withValues(alpha: 0.02),
              expenseColor.withValues(alpha: 0.24),
            ],
          ).createShader(
            Rect.fromLTRB(0, zeroY, size.width, size.height - bottomPad),
          );
        canvas.drawPath(fillPath, negPaint);

        final negLinePaint = Paint()
          ..color = expenseColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;
        canvas.drawPath(linePath, negLinePaint);
        canvas.restore();
      }
    }

    // 5. Data point dots & selected halo
    for (var i = 0; i < points.length; i++) {
      final pt = points[i];
      final color = values[i] >= 0 ? incomeColor : expenseColor;
      final isSelected = i == safeSelected;

      if (isSelected) {
        canvas.drawCircle(
          pt,
          11,
          Paint()..color = color.withValues(alpha: 0.16),
        );
        canvas.drawCircle(pt, 6, Paint()..color = surfaceColor);
        canvas.drawCircle(
          pt,
          4.5,
          Paint()..color = color,
        );
      } else {
        canvas.drawCircle(pt, 4, Paint()..color = surfaceColor);
        canvas.drawCircle(
          pt,
          3,
          Paint()..color = color.withValues(alpha: 0.72),
        );
      }
    }
  }

  Path _buildMonotonePath(List<Offset> pts) {
    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    if (pts.length == 2) {
      path.lineTo(pts[1].dx, pts[1].dy);
      return path;
    }

    for (var i = 0; i < pts.length - 1; i++) {
      final p0 = i == 0 ? pts[i] : pts[i - 1];
      final p1 = pts[i];
      final p2 = pts[i + 1];
      final p3 = i + 2 < pts.length ? pts[i + 2] : pts[i + 1];

      final cp1x = p1.dx + (p2.dx - p0.dx) / 6;
      final cp1y = p1.dy + (p2.dy - p0.dy) / 6;
      final cp2x = p2.dx - (p3.dx - p1.dx) / 6;
      final cp2y = p2.dy - (p3.dy - p1.dy) / 6;

      // Clamp control-point Y between segment endpoints to prevent overshoot
      final minY = math.min(p1.dy, p2.dy);
      final maxY = math.max(p1.dy, p2.dy);

      path.cubicTo(
        cp1x,
        cp1y.clamp(minY, maxY),
        cp2x,
        cp2y.clamp(minY, maxY),
        p2.dx,
        p2.dy,
      );
    }
    return path;
  }

  @override
  bool shouldRepaint(covariant _NetTrendChartPainter oldDelegate) =>
      oldDelegate.selectedIndex != selectedIndex ||
      oldDelegate.revealProgress != revealProgress ||
      oldDelegate.isRtl != isRtl ||
      oldDelegate.axisMin != axisMin ||
      oldDelegate.axisMax != axisMax ||
      oldDelegate.values != values ||
      oldDelegate.incomeColor != incomeColor ||
      oldDelegate.expenseColor != expenseColor ||
      oldDelegate.surfaceColor != surfaceColor;
}

void _drawDashedHorizontalLine(
  Canvas canvas,
  double y,
  double width,
  Paint paint,
) {
  const dashWidth = 4.0;
  const dashGap = 4.0;
  double x = 0;
  while (x < width) {
    final endX = math.min(x + dashWidth, width);
    canvas.drawLine(Offset(x, y), Offset(endX, y), paint);
    x += dashWidth + dashGap;
  }
}

void _drawDashedVerticalLine(
  Canvas canvas,
  double x,
  double startY,
  double endY,
  Paint paint,
) {
  const dashHeight = 4.0;
  const dashGap = 3.5;
  double y = startY;
  while (y < endY) {
    final nextY = math.min(y + dashHeight, endY);
    canvas.drawLine(Offset(x, y), Offset(x, nextY), paint);
    y += dashHeight + dashGap;
  }
}

/// Computes a tidy, human-friendly upper axis limit for [maxValue].
double _niceAxisCeiling(double maxValue) {
  if (maxValue <= 0) return 1000.0;
  final exponent = (math.log(maxValue) / math.ln10).floor();
  final magnitude = math.pow(10, exponent).toDouble();
  final fraction = maxValue / magnitude;

  double niceFraction;
  if (fraction <= 1.0) {
    niceFraction = 1.0;
  } else if (fraction <= 1.2) {
    niceFraction = 1.2;
  } else if (fraction <= 1.5) {
    niceFraction = 1.5;
  } else if (fraction <= 2.0) {
    niceFraction = 2.0;
  } else if (fraction <= 2.5) {
    niceFraction = 2.5;
  } else if (fraction <= 3.0) {
    niceFraction = 3.0;
  } else if (fraction <= 4.0) {
    niceFraction = 4.0;
  } else if (fraction <= 5.0) {
    niceFraction = 5.0;
  } else if (fraction <= 6.0) {
    niceFraction = 6.0;
  } else if (fraction <= 8.0) {
    niceFraction = 8.0;
  } else {
    niceFraction = 10.0;
  }
  return niceFraction * magnitude;
}

/// Compact axis formatting: `0`, `500`, `1.5K`, `10K`, `1.2M`, `-5K`.
String _formatCompactAxisValue(double value) {
  if (value.abs() < 0.001) return '0';
  final sign = value < 0 ? '-' : '';
  final abs = value.abs();

  String trim(double v) {
    final rounded = (v * 10).round() / 10;
    if (rounded == rounded.roundToDouble()) {
      return rounded.round().toString();
    }
    return rounded.toStringAsFixed(1);
  }

  if (abs >= 1000000) {
    return '$sign${trim(abs / 1000000)}M';
  }
  if (abs >= 1000) {
    return '$sign${trim(abs / 1000)}K';
  }
  return '$sign${abs.round()}';
}
