import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:paydial/app/theme/app_theme.dart';
import 'package:paydial/core/localization/app_localizations.dart';
import 'package:paydial/core/money/money.dart';
import 'package:paydial/core/providers/account_providers.dart';
import 'package:paydial/core/providers/currency_provider.dart';
import 'package:paydial/core/providers/privacy_provider.dart';
import 'package:paydial/features/accounts/presentation/accounts_screen.dart';

class AccountsSummaryCard extends ConsumerWidget {
  final bool compact;

  const AccountsSummaryCard({super.key, this.compact = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(primaryCurrencyProvider);
    final l10n = context.l10n;
    final isAmountsHidden = ref.watch(dashboardAmountsHiddenProvider);
    final accountsAsync = ref.watch(accountsWithBalancesProvider);

    return accountsAsync.when(
      skipLoadingOnReload: true,
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
      data: (accounts) {
        final totalsByCurrency = <String, int>{};
        for (final item in accounts) {
          totalsByCurrency[item.account.currencyCode] =
              (totalsByCurrency[item.account.currencyCode] ?? 0) +
              item.currentBalance.inMinorUnits;
        }

        final primaryText = accounts.isEmpty
            ? l10n.addAccount
            : isAmountsHidden
            ? '••••••'
            : totalsByCurrency.entries
                  .map((e) {
                    final sym = AppCurrency.fromCode(
                      e.key,
                    ).symbol(isArabic: l10n.isArabic);
                    return Money.fromMinorUnits(e.value).toFormattedString(
                      currencySymbol: sym,
                      includeCurrency: sym.isNotEmpty,
                    );
                  })
                  .join(' · ');

        final subtitleText = accounts.isEmpty
            ? l10n.noAccountsDesc
            : accounts.map((a) => a.account.name).take(3).join(' · ');

        final primaryWidget = AnimatedSwitcher(
          duration: context.motionDuration(const Duration(milliseconds: 180)),
          child: Text(
            primaryText,
            key: ValueKey('accounts_balance_$isAmountsHidden'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.amountStyle(
              fontSize: accounts.isEmpty ? 15 : (compact ? 17 : 18),
              fontWeight: FontWeight.w700,
              letterSpacing: accounts.isNotEmpty && isAmountsHidden ? 1.8 : 0,
              color: context.textPrimary,
            ),
          ),
        );

        return Card(
          key: const ValueKey('dashboard_accounts_card'),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            onTap: () {
              HapticFeedback.lightImpact();
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const AccountsScreen()),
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
                                color: context.primaryLightColor,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.account_balance_wallet_outlined,
                                color: context.primaryColor,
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
                              context.overlineText(l10n.accountsTitle),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.overlineStyle(
                                color: context.primaryColor,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 3),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: AlignmentDirectional.centerStart,
                              child: primaryWidget,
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
                            color: context.primaryLightColor,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.account_balance_wallet_outlined,
                            color: context.primaryColor,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                context.overlineText(l10n.accountsTitle),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.overlineStyle(
                                  color: context.primaryColor,
                                  letterSpacing: 0.6,
                                ),
                              ),
                              const SizedBox(height: 2),
                              primaryWidget,
                              const SizedBox(height: 1),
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
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 16,
                          color: context.textSecondary,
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
