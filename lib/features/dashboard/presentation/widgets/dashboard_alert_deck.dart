import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:paydial/app/theme/app_theme.dart';

/// Consolidates multiple active dashboard alert cards (Overspent, Due Bills,
/// Cycle Closeout, Near Limit) into a single vertical slot so the home feed
/// never turns into a tall stack of banners.
///
/// - 0 alerts: renders nothing.
/// - 1 alert: renders the card directly with zero extra chrome.
/// - 2+ alerts: renders the highest-priority alert with a compact pager bar
///   (dot indicators, `1 / N` counter, prev/next buttons, and horizontal swipe)
///   that auto-sizes to each alert's natural height.
class DashboardAlertDeck extends StatefulWidget {
  final List<Widget> alerts;

  const DashboardAlertDeck({super.key, required this.alerts});

  @override
  State<DashboardAlertDeck> createState() => _DashboardAlertDeckState();
}

class _DashboardAlertDeckState extends State<DashboardAlertDeck> {
  int _index = 0;

  void _step(int delta) {
    final count = widget.alerts.length;
    if (count < 2) return;
    HapticFeedback.selectionClick();
    setState(() {
      _index = (_index + delta) % count;
      if (_index < 0) _index += count;
    });
  }

  @override
  Widget build(BuildContext context) {
    final count = widget.alerts.length;
    if (count == 0) return const SizedBox.shrink();
    if (count == 1) return widget.alerts.first;

    final safeIndex = _index.clamp(0, count - 1);
    final isRtl = context.isRtl;

    return Column(
      key: const ValueKey('dashboard_alert_deck'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 6, left: 2, right: 2),
          child: Row(
            children: [
              // Compact dot indicator bar
              Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(count, (i) {
                  final active = i == safeIndex;
                  return AnimatedContainer(
                    duration: context.motionDuration(
                      const Duration(milliseconds: 180),
                    ),
                    margin: const EdgeInsetsDirectional.only(end: 5),
                    width: active ? 16 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: active
                          ? context.primaryColor
                          : context.inputBorderColor,
                      borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                    ),
                  );
                }),
              ),
              const SizedBox(width: 4),
              Text(
                '${safeIndex + 1} / $count',
                style: (context.textTheme.labelSmall ?? const TextStyle())
                    .copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: context.textSecondary,
                    ),
              ),
              const Spacer(),
              _DeckStepButton(
                key: const ValueKey('alert_deck_prev'),
                icon: isRtl
                    ? Icons.chevron_right_rounded
                    : Icons.chevron_left_rounded,
                onTap: () => _step(-1),
              ),
              const SizedBox(width: 4),
              _DeckStepButton(
                key: const ValueKey('alert_deck_next'),
                icon: isRtl
                    ? Icons.chevron_left_rounded
                    : Icons.chevron_right_rounded,
                onTap: () => _step(1),
              ),
            ],
          ),
        ),
        GestureDetector(
          onHorizontalDragEnd: (details) {
            final velocity = details.primaryVelocity ?? 0;
            if (velocity.abs() < 120) return;
            final forward = isRtl ? velocity > 0 : velocity < 0;
            _step(forward ? 1 : -1);
          },
          child: AnimatedSize(
            duration: context.motionDuration(
              const Duration(milliseconds: 200),
            ),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: AnimatedSwitcher(
              duration: context.motionDuration(
                const Duration(milliseconds: 180),
              ),
              child: KeyedSubtree(
                key: ValueKey('alert_slot_$safeIndex'),
                child: widget.alerts[safeIndex],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _DeckStepButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _DeckStepButton({
    super.key,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.surfaceColor,
      shape: CircleBorder(
        side: BorderSide(color: context.borderColor),
      ),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 26,
          height: 26,
          child: Icon(icon, size: 16, color: context.textSecondary),
        ),
      ),
    );
  }
}
