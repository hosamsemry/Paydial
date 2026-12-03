import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:money_tracker/app/theme/app_theme.dart';
import 'package:money_tracker/core/localization/app_localizations.dart';

/// User-friendly error state with an optional retry action.
///
/// Replaces raw exception text (`Error: $err`) with a calm, localized message
/// and a clear recovery path.
class AppErrorState extends StatelessWidget {
  final String? message;
  final VoidCallback? onRetry;
  final bool _inline;

  const AppErrorState({
    super.key,
    this.message,
    this.onRetry,
  }) : _inline = false;

  /// Compact horizontal layout for embedded sections inside cards or sheets.
  const AppErrorState.inline({
    super.key,
    this.message,
    this.onRetry,
  }) : _inline = true;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = message ?? l10n.somethingWentWrong;

    if (_inline) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 18,
              color: context.overspentColor,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 13,
                  color: context.textSecondary,
                ),
              ),
            ),
            if (onRetry != null)
              TextButton(
                onPressed: () {
                  HapticFeedback.selectionClick();
                  onRetry!();
                },
                child: Text(l10n.retry),
              ),
          ],
        ),
      );
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 36,
              color: context.overspentColor,
            ),
            const SizedBox(height: 12),
            Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: context.textSecondary,
              ),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: () {
                  HapticFeedback.selectionClick();
                  onRetry!();
                },
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: Text(l10n.retry),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
