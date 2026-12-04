import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:paydial/app/theme/app_theme.dart';
import 'package:paydial/core/localization/app_localizations.dart';
import 'package:paydial/core/providers/currency_provider.dart';
import 'package:paydial/core/providers/privacy_provider.dart';
import 'package:paydial/core/providers/savings_providers.dart';
import 'goals_screen.dart';

class SavingsVaultCard extends ConsumerWidget {
  final bool compact;

  const SavingsVaultCard({super.key, this.compact = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(primaryCurrencyProvider);
    final isAmountsHidden = ref.watch(dashboardAmountsHiddenProvider);
    final vaultAsync = ref.watch(savingsVaultProvider);
    final topGoal = ref.watch(savingsOverviewProvider).value?.activeGoals.firstOrNull;

    return vaultAsync.when(
      skipLoadingOnReload: true,
      loading: () => const SizedBox.shrink(),
      error: (e, s) => const SizedBox.shrink(),
      data: (vault) {
        final balance = vault.balance;
        final subtitleText = topGoal != null
            ? context.l10n.vaultCardGoalLine(
                topGoal.goal.goal.name,
                (topGoal.goal.fraction * 100).floor(),
              )
            : vault.lastSweepAmount != null
            ? context.l10n.vaultLastSweptLabel(
                isAmountsHidden
                    ? '••••'
                    : vault.lastSweepAmount!.toFormattedString(
                        currencySymbol: context.l10n.currencySymbol,
                      ),
              )
            : context.l10n.vaultCardSubtitleEmpty;

        final amountWidget = AnimatedSwitcher(
          duration: context.motionDuration(const Duration(milliseconds: 180)),
          child: Text(
            isAmountsHidden
                ? '••••••'
                : balance.toFormattedString(
                    currencySymbol: context.l10n.currencySymbol,
                  ),
            key: ValueKey('vault_balance_$isAmountsHidden'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.amountStyle(
              fontSize: compact ? 17 : 18,
              fontWeight: FontWeight.w700,
              letterSpacing: isAmountsHidden ? 1.8 : 0,
              color: context.textPrimary,
            ),
          ),
        );

        return Card(
          child: InkWell(
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            onTap: () {
              HapticFeedback.lightImpact();
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const GoalsScreen()),
              );
            },
            child: Padding(
              padding: EdgeInsets.all(compact ? 14 : 16),
              child: compact
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: context.savingsLightColor,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.savings_rounded,
                                color: context.savingsColor,
                                size: 20,
                              ),
                            ),
                            Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 13,
                              color: context.textSecondary.withValues(
                                alpha: 0.65,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.overlineText(
                                context.l10n.lifetimeSavingsVault,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.overlineStyle(
                                color: context.savingsColor,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 3),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: AlignmentDirectional.centerStart,
                              child: amountWidget,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              subtitleText,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                color: context.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    )
                  : Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: context.savingsLightColor,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.savings_rounded,
                            color: context.savingsColor,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                context.overlineText(
                                  context.l10n.lifetimeSavingsVault,
                                ),
                                style: context.overlineStyle(
                                  color: context.savingsColor,
                                  letterSpacing: 0.6,
                                ),
                              ),
                              const SizedBox(height: 2),
                              amountWidget,
                              const SizedBox(height: 1),
                              Text(
                                subtitleText,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: context.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 14,
                          color: context.textSecondary.withValues(alpha: 0.6),
                        ),
                      ],
                    ),
            ),
          ),
        );
      },
    );
  }
}
