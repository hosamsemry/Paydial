import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:paydial/app/theme/app_theme.dart';
import 'package:paydial/core/localization/app_localizations.dart';

/// Calm, high-contrast reminder at the top of Settings when the user has never
/// backed up (or not recently): the app is offline-only, so losing the phone
/// means losing the data.
class BackupNudgeCard extends StatelessWidget {
  final String ageLabel;
  final VoidCallback onBackUp;

  const BackupNudgeCard({
    super.key,
    required this.ageLabel,
    required this.onBackUp,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final warning = context.warningColor;
    final tintAlpha = context.isDark ? 0.08 : 0.06;
    final borderAlpha = context.isDark ? 0.36 : 0.26;
    final badgeBgAlpha = context.isDark ? 0.18 : 0.13;

    return Container(
      key: const ValueKey('backup_nudge_card'),
      decoration: BoxDecoration(
        color: Color.alphaBlend(
          warning.withValues(alpha: tintAlpha),
          context.surfaceColor,
        ),
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: warning.withValues(alpha: borderAlpha)),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          onTap: () {
            HapticFeedback.selectionClick();
            onBackUp();
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: warning.withValues(alpha: badgeBgAlpha),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.shield_outlined,
                        color: warning,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.backupNudgeTitle,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: context.textPrimary,
                            ),
                          ),
                          if (ageLabel.isNotEmpty) ...[
                            const SizedBox(height: 3),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: warning,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    ageLabel,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: warning,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.backupNudgeBody,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: context.textSecondary,
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    key: const ValueKey('backup_nudge_action'),
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      onBackUp();
                    },
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.save_alt_rounded, size: 18),
                    label: Text(l10n.backupNudgeAction),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
