import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:paydial/app/theme/app_theme.dart';
import 'package:paydial/core/date/budget_cycle.dart';
import 'package:paydial/core/date/budget_cycle_calculator.dart';
import 'package:paydial/core/localization/app_localizations.dart';
import 'package:paydial/core/money/money.dart';
import 'package:paydial/core/providers/daily_spending_provider.dart';
import 'package:paydial/features/budgets/domain/cycle_summary.dart';

class BalanceHeroCard extends StatelessWidget {
  final BudgetCycle cycle;
  final CycleSummary summary;
  final DailySpendingSummary daily;
  final bool isAmountsHidden;
  final VoidCallback? onToggleAmountsVisibility;
  final bool isHistoricalCycle;

  static const String _maskedHero = '••••••';
  static const String _maskedCompact = '••••';

  const BalanceHeroCard({
    super.key,
    required this.cycle,
    required this.summary,
    required this.daily,
    this.isAmountsHidden = false,
    this.onToggleAmountsVisibility,
    this.isHistoricalCycle = false,
  });

  Widget _buildPrivacyText(
    String text, {
    required String keySuffix,
    required TextStyle style,
    TextOverflow? overflow,
  }) {
    return Builder(
      builder: (context) => AnimatedSwitcher(
        duration: context.motionDuration(const Duration(milliseconds: 180)),
        switchInCurve: Curves.easeOut,
        switchOutCurve: Curves.easeIn,
        layoutBuilder: (currentChild, previousChildren) {
          return Stack(
            alignment: AlignmentDirectional.centerStart,
            children: [
              ...previousChildren,
              ?currentChild,
            ],
          );
        },
        child: Text(
          text,
          key: ValueKey('${keySuffix}_$isAmountsHidden'),
          style: style,
          overflow: overflow,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isNetPositive = summary.netRemainingTotal.inMinorUnits >= 0;

    // Light: airy soft pine-mist editorial hero card with deep pine-ink contrast.
    // Dark: deep pine-obsidian hero card with warm ivory ink and luminous mint accent.
    final isDark = context.isDark;
    final heroBg = context.heroSurfaceColor;
    final heroBorder = context.heroBorderColor;
    final accent = context.heroAccentColor;
    final textPrimary = context.heroTextPrimary;
    final textSecondary = context.heroTextSecondary;
    final textMuted = isDark
        ? context.heroTextSecondary.withValues(alpha: 0.85)
        : context.heroTextSecondary;
    final overspentOnHero =
        isDark ? const Color(0xFFFF9E94) : context.overspentColor;
    final overspentPillBg =
        isDark ? const Color(0x33FF8A80) : context.overspentLightColor;
    final warningOnHero =
        isDark ? const Color(0xFFFFD089) : context.warningColor;
    final dividerColor = heroBorder.withValues(alpha: isDark ? 0.75 : 0.9);
    final progressTrackColor = context.heroTrackColor;
    final dockSurface = isDark
        ? Colors.black.withValues(alpha: 0.22)
        : const Color(0xFFE6F0EC);

    final heroGradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: isDark
          ? [const Color(0xFF15342E), heroBg]
          : [heroBg, const Color(0xFFFFFFFF)],
    );

    // Cycle days calculations
    final totalCycleDays = math.max(
      1,
      BudgetCycleCalculator.calendarDaysBetween(cycle.startDate, cycle.endDate) + 1,
    );
    final daysRemaining = isHistoricalCycle
        ? 0
        : (daily.daysRemainingInCycle ??
                BudgetCycleCalculator.calendarDaysBetween(DateTime.now(), cycle.endDate) + 1)
            .clamp(0, totalCycleDays);
    final daysElapsed =
        isHistoricalCycle ? totalCycleDays : (totalCycleDays - daysRemaining).clamp(0, totalCycleDays);
    final cycleTimeProgress = (daysElapsed / totalCycleDays).clamp(0.0, 1.0);
    final avgDailySpent = Money.fromMinorUnits(
      (summary.totalSpent.inMinorUnits / totalCycleDays).round(),
    );

    final showStatusPill =
        isHistoricalCycle || daily.dailyPace != null || !isNetPositive;

    return Container(
      decoration: BoxDecoration(
        color: heroBg,
        gradient: heroGradient,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(color: heroBorder),
        boxShadow: isDark
            ? null
            : const [
                BoxShadow(
                  color: Color(0x120E4D42),
                  blurRadius: 18,
                  offset: Offset(0, 6),
                ),
              ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Unobstructed "REMAINING BUDGET" header + dedicated right-aligned privacy button
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(
                    context.overlineText(context.l10n.remainingBudget),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.overlineStyle(
                      color: textSecondary,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                if (onToggleAmountsVisibility != null)
                  Material(
                    color: progressTrackColor,
                    shape: CircleBorder(
                      side: BorderSide(
                        color: heroBorder.withValues(alpha: 0.9),
                      ),
                    ),
                    child: InkWell(
                      key: const ValueKey('hero_privacy_toggle_btn'),
                      customBorder: const CircleBorder(),
                      onTap: () {
                        HapticFeedback.selectionClick();
                        onToggleAmountsVisibility!();
                      },
                      child: SizedBox(
                        width: 32,
                        height: 32,
                        child: Icon(
                          isAmountsHidden
                              ? Icons.visibility_off_rounded
                              : Icons.visibility_outlined,
                          size: 16,
                          color: isAmountsHidden ? accent : textSecondary,
                        ),
                      ),
                    ),
                  )
                else
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: progressTrackColor,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: heroBorder.withValues(alpha: 0.9),
                      ),
                    ),
                    child: Icon(
                      isAmountsHidden
                          ? Icons.visibility_off_rounded
                          : Icons.visibility_outlined,
                      size: 16,
                      color: isAmountsHidden ? accent : textSecondary,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),

            // Center Row: Hero Balance + Subtitle + Pace Pill on Left, Paydial Ring on Right
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: _buildPrivacyText(
                          isAmountsHidden
                              ? _maskedHero
                              : summary.netRemainingTotal.toFormattedString(
                                  showSign: true,
                                ),
                          keySuffix: 'remaining',
                          style: context.amountStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.w700,
                            letterSpacing: isAmountsHidden ? 2.0 : -0.8,
                            color:
                                isNetPositive ? textPrimary : overspentOnHero,
                          ),
                        ),
                      ),
                      const SizedBox(height: 3),
                      _buildPrivacyText(
                        context.l10n.ofTotal(
                          isAmountsHidden
                              ? _maskedCompact
                              : summary.totalBudgeted.toFormattedString(),
                        ),
                        keySuffix: 'of_total',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: textSecondary,
                        ),
                      ),
                      if (showStatusPill) ...[
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: !isNetPositive
                                ? overspentPillBg
                                : progressTrackColor,
                            borderRadius: BorderRadius.circular(
                              AppTheme.radiusPill,
                            ),
                            border: Border.all(
                              color: !isNetPositive
                                  ? overspentOnHero.withValues(alpha: 0.35)
                                  : heroBorder.withValues(alpha: 0.8),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: !isNetPositive
                                      ? overspentOnHero
                                      : (!isHistoricalCycle &&
                                              daily.isOverDailyPace)
                                          ? warningOnHero
                                          : accent,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  !isNetPositive
                                      ? context.l10n.overBudget
                                      : isHistoricalCycle
                                          ? context.l10n.cycleCompleted
                                          : daily.isOverDailyPace
                                              ? context.l10n.overDailyPaceBadge(
                                                  isAmountsHidden
                                                      ? _maskedCompact
                                                      : daily
                                                          .overDailyPaceAmount
                                                          .toFormattedString(
                                                            decimalDigits: daily
                                                                        .overDailyPaceAmount
                                                                        .inMajorUnits >=
                                                                    100
                                                                ? 0
                                                                : 2,
                                                          ),
                                                )
                                              : context.l10n.safeDailyPaceBadge(
                                                  isAmountsHidden
                                                      ? _maskedCompact
                                                      : daily.dailyPace!
                                                          .toFormattedString(
                                                            decimalDigits: daily
                                                                        .dailyPace!
                                                                        .inMajorUnits >=
                                                                    100
                                                                ? 0
                                                                : 2,
                                                          ),
                                                ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: context.tracking(-0.1),
                                    color: !isNetPositive
                                        ? overspentOnHero
                                        : textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                _PaceRingGauge(
                  cycleProgress: cycleTimeProgress,
                  daysRemaining: daysRemaining,
                  progressColor: isNetPositive ? accent : overspentOnHero,
                  trackColor: progressTrackColor,
                  textColor: isNetPositive ? accent : overspentOnHero,
                  subtextColor: textSecondary,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Recessed Bottom Metrics Dock (Today's Spending & Cycle Spent)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: dockSurface,
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                border: Border.all(
                  color: heroBorder.withValues(alpha: 0.65),
                ),
              ),
              child: Row(
                children: [
                  // Metric 1: Today's Spent (or Avg / Day for historical cycles)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isHistoricalCycle
                              ? context.l10n.avgDailySpend
                              : context.l10n.todaysSpending,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: textSecondary,
                          ),
                        ),
                        const SizedBox(height: 3),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: _buildPrivacyText(
                            isAmountsHidden
                                ? _maskedCompact
                                : (isHistoricalCycle
                                    ? avgDailySpent.toFormattedString()
                                    : daily.totalSpentToday
                                        .toFormattedString()),
                            keySuffix: 'today_spent',
                            style: context.amountStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: (!isHistoricalCycle &&
                                      daily.isOverDailyPace)
                                  ? warningOnHero
                                  : textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          isHistoricalCycle
                              ? context.l10n.cycleDaysCount(totalCycleDays)
                              : daily.isOverDailyPace
                                  ? context.l10n.overDailyPace
                                  : (daily.dailyPace != null &&
                                          daily.dailyPace!.inMinorUnits > 0
                                      ? context.l10n.safeLeft(
                                          isAmountsHidden
                                              ? _maskedCompact
                                              : daily.remainingToday
                                                  .toFormattedString(),
                                        )
                                      : (daily.transactionCountToday == 0
                                          ? context.l10n.expensesCount(0)
                                          : context.l10n.expensesCount(
                                              daily.transactionCountToday,
                                            ))),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color:
                                (!isHistoricalCycle && daily.isOverDailyPace)
                                    ? warningOnHero
                                    : textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Vertical Hairline Separator
                  Container(
                    width: 1,
                    height: 38,
                    margin: const EdgeInsets.symmetric(horizontal: 14),
                    color: dividerColor,
                  ),

                  // Metric 2: Cycle Spent
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.l10n.cycleSpent,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: textSecondary,
                          ),
                        ),
                        const SizedBox(height: 3),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: _buildPrivacyText(
                            isAmountsHidden
                                ? _maskedCompact
                                : summary.totalSpent.toFormattedString(),
                            keySuffix: 'cycle_spent',
                            style: context.amountStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          summary.totalBudgeted.inMinorUnits > 0
                              ? context.l10n.percentOfBudget(
                                  ((summary.totalSpent.inMinorUnits /
                                              summary.totalBudgeted
                                                  .inMinorUnits) *
                                          100)
                                      .toStringAsFixed(0),
                                )
                              : context.l10n.noBudgetSetShort,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PaceRingGauge extends StatelessWidget {
  final double cycleProgress;
  final int daysRemaining;
  final Color progressColor;
  final Color trackColor;
  final Color textColor;
  final Color subtextColor;

  const _PaceRingGauge({
    required this.cycleProgress,
    required this.daysRemaining,
    required this.progressColor,
    required this.trackColor,
    required this.textColor,
    required this.subtextColor,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 76,
      height: 76,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size(76, 76),
            painter: _RingGaugePainter(
              progress: cycleProgress,
              progressColor: progressColor,
              trackColor: trackColor,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$daysRemaining',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  height: 1.0,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 1),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  context.l10n.daysLeftLabel(daysRemaining),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: subtextColor,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RingGaugePainter extends CustomPainter {
  final double progress;
  final Color progressColor;
  final Color trackColor;

  _RingGaugePainter({
    required this.progress,
    required this.progressColor,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 5.5;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    // Dial track
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    canvas.drawCircle(center, radius, trackPaint);

    // Subtle 12-o'clock cycle-start notch echoing the Paydial brand mark
    final notchPaint = Paint()
      ..color = progressColor.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(center.dx, center.dy - radius + strokeWidth * 0.55),
      Offset(center.dx, center.dy - radius + strokeWidth * 0.55 + 4),
      notchPaint,
    );

    // Progress arc
    final progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final sweepAngle = 2 * math.pi * progress;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(_RingGaugePainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.progressColor != progressColor ||
        oldDelegate.trackColor != trackColor;
  }
}
