import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:paydial/app/theme/app_theme.dart';
import 'package:paydial/core/localization/app_localizations.dart';
import 'package:paydial/core/providers/guide_provider.dart';

/// Dismissible first-time contextual hint card for key screens.
///
/// Only renders for new users who have entered the app via first-time setup
/// (or users who restored tips from Settings), have not yet dismissed [tipId],
/// and when [autoHide] is false.
class ContextualTipCard extends ConsumerWidget {
  final GuideTipId tipId;
  final IconData icon;
  final String title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool autoHide;
  final EdgeInsetsGeometry margin;

  const ContextualTipCard({
    super.key,
    required this.tipId,
    required this.icon,
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
    this.autoHide = false,
    this.margin = const EdgeInsets.only(bottom: 12),
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final visible = !autoHide && ref.watch(shouldShowGuideTipProvider(tipId));

    return AnimatedSize(
      duration: context.motionDuration(const Duration(milliseconds: 240)),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: !visible
          ? const SizedBox.shrink()
          : Padding(
              padding: margin,
              child: Container(
                key: ValueKey('guide_tip_card_${tipId.name}'),
                decoration: BoxDecoration(
                  color: context.primaryLightColor,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: context.primaryColor.withValues(alpha: 0.22),
                  ),
                ),
                padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 2, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              color: context.surfaceColor,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              icon,
                              size: 16,
                              color: context.primaryColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 1),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  title,
                                  style: context.bodyStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: context.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  body,
                                  style: context.captionStyle(
                                    fontSize: 12,
                                    color: context.textSecondary,
                                    height: 1.3,
                                  ),
                                ),
                                if (actionLabel != null && onAction != null)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: TextButton.icon(
                                      key: ValueKey(
                                        'guide_tip_action_${tipId.name}',
                                      ),
                                      onPressed: () {
                                        HapticFeedback.selectionClick();
                                        onAction!();
                                      },
                                      style: TextButton.styleFrom(
                                        foregroundColor: context.primaryColor,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        minimumSize: const Size(0, 28),
                                        tapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                      ),
                                      icon: const Icon(
                                        Icons.arrow_forward_rounded,
                                        size: 14,
                                      ),
                                      label: Text(
                                        actionLabel!,
                                        style: context.captionStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: context.primaryColor,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        IconButton(
                          key: ValueKey('dismiss_tip_${tipId.name}'),
                          icon: Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: context.textSecondary,
                          ),
                          tooltip: context.l10n.guideTipDismissTooltip,
                          constraints: const BoxConstraints(
                            minWidth: 48,
                            minHeight: 48,
                          ),
                          onPressed: () {
                            HapticFeedback.selectionClick();
                            ref
                                .read(dismissedGuideTipsProvider.notifier)
                                .dismiss(tipId);
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
