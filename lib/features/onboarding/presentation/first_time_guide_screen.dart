import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:paydial/app/theme/app_theme.dart';
import 'package:paydial/core/localization/app_localizations.dart';
import 'package:paydial/core/providers/guide_provider.dart';
import 'package:paydial/features/onboarding/presentation/widgets/guide_slide_previews.dart';

/// Skippable quick-start guide shown once right after initial cycle setup,
/// and replayable anytime from Settings (`isReplay: true`).
class FirstTimeGuideScreen extends ConsumerStatefulWidget {
  final bool isReplay;

  const FirstTimeGuideScreen({super.key, this.isReplay = false});

  @override
  ConsumerState<FirstTimeGuideScreen> createState() =>
      _FirstTimeGuideScreenState();
}

class _FirstTimeGuideScreenState extends ConsumerState<FirstTimeGuideScreen> {
  late final PageController _pageController;
  int _currentPage = 0;
  bool _isFinishing = false;

  static const int _pageCount = 4;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _goToPage(int index) async {
    if (index == _currentPage) return;
    HapticFeedback.selectionClick();
    if (context.reduceMotion) {
      _pageController.jumpToPage(index);
    } else {
      await _pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Future<void> _handleSkip() async {
    if (_isFinishing) return;
    HapticFeedback.lightImpact();
    if (widget.isReplay) {
      Navigator.of(context).pop();
      return;
    }
    setState(() => _isFinishing = true);
    await ref.read(onboardingGuideProvider.notifier).skip();
  }

  Future<void> _handleComplete() async {
    if (_isFinishing) return;
    HapticFeedback.mediumImpact();
    if (widget.isReplay) {
      Navigator.of(context).pop();
      return;
    }
    setState(() => _isFinishing = true);
    await ref.read(onboardingGuideProvider.notifier).complete();
  }

  Future<void> _handleResetTips() async {
    HapticFeedback.lightImpact();
    await ref.read(dismissedGuideTipsProvider.notifier).resetAll();
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text(context.l10n.guideResetTipsNotice),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isLastPage = _currentPage == _pageCount - 1;
    final slides = <_GuideSlideData>[
      _GuideSlideData(
        preview: const GuideCyclePreview(),
        accentColor: context.primaryColor,
        accentTint: context.primaryLightColor,
        title: l10n.guideSlide1Title,
        body: l10n.guideSlide1Body,
        points: [
          (Icons.insights_outlined, l10n.guideSlide1Point1),
          (Icons.calendar_month_outlined, l10n.guideSlide1Point2),
        ],
      ),
      _GuideSlideData(
        preview: const GuideLoggingPreview(),
        accentColor: context.incomeColor,
        accentTint: context.incomeLightColor,
        title: l10n.guideSlide2Title,
        body: l10n.guideSlide2Body,
        points: [
          (Icons.calculate_outlined, l10n.guideSlide2Point1),
          (Icons.undo_rounded, l10n.guideSlide2Point2),
        ],
      ),
      _GuideSlideData(
        preview: const GuideManagePreview(),
        accentColor: context.savingsColor,
        accentTint: context.savingsLightColor,
        title: l10n.guideSlide3Title,
        body: l10n.guideSlide3Body,
        points: [
          (Icons.savings_outlined, l10n.guideSlide3Point1),
          (Icons.swap_horiz_rounded, l10n.guideSlide3Point2),
        ],
      ),
      _GuideSlideData(
        preview: const GuideInsightsPreview(),
        accentColor: context.primaryColor,
        accentTint: context.primaryLightColor,
        title: l10n.guideSlide4Title,
        body: l10n.guideSlide4Body,
        points: [
          (Icons.auto_graph_rounded, l10n.guideSlide4Point1),
          (Icons.lock_outline_rounded, l10n.guideSlide4Point2),
        ],
      ),
    ];

    return Scaffold(
      backgroundColor: context.backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Top bar: step indicator pill + always-available Skip / Close button
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 12, 4),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: context.surfaceColor,
                      borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                      border: Border.all(color: context.borderColor),
                    ),
                    child: Text(
                      l10n.guideStepCounter(_currentPage + 1, _pageCount),
                      key: const ValueKey('guide_step_counter'),
                      style: context.captionStyle(
                        fontWeight: FontWeight.w600,
                        color: context.textSecondary,
                      ),
                    ),
                  ),
                  const Spacer(),
                  ConstrainedBox(
                    constraints: const BoxConstraints(
                      minWidth: 48,
                      minHeight: 48,
                    ),
                    child: TextButton(
                      key: const ValueKey('guide_skip_btn'),
                      onPressed: _isFinishing ? null : _handleSkip,
                      child: Text(
                        widget.isReplay ? l10n.close : l10n.guideSkip,
                        style: context.bodyStyle(
                          fontWeight: FontWeight.w600,
                          color: context.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Swipeable slides
            Expanded(
              child: PageView.builder(
                key: const ValueKey('guide_page_view'),
                controller: _pageController,
                itemCount: slides.length,
                onPageChanged: (index) {
                  setState(() => _currentPage = index);
                },
                itemBuilder: (context, index) => _GuideSlideView(
                  data: slides[index],
                ),
              ),
            ),

            // Bottom tappable progress dots + optional replay tips reset + nav buttons
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(24, 4, 24, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_pageCount, (index) {
                      final active = index == _currentPage;
                      return Tooltip(
                        message: l10n.guideDotTooltip(index + 1),
                        child: InkWell(
                          key: ValueKey('guide_dot_$index'),
                          borderRadius: BorderRadius.circular(
                            AppTheme.radiusPill,
                          ),
                          onTap: _isFinishing ? null : () => _goToPage(index),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 10,
                            ),
                            child: AnimatedContainer(
                              duration: context.motionDuration(
                                const Duration(milliseconds: 220),
                              ),
                              curve: Curves.easeOutCubic,
                              width: active ? 24 : 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: active
                                    ? context.primaryColor
                                    : context.borderColor,
                                borderRadius: BorderRadius.circular(
                                  AppTheme.radiusPill,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                  if (widget.isReplay) ...[
                    const SizedBox(height: 2),
                    TextButton.icon(
                      key: const ValueKey('guide_reset_tips_btn'),
                      onPressed: _handleResetTips,
                      icon: const Icon(Icons.refresh_rounded, size: 16),
                      label: Text(l10n.guideResetTips),
                      style: TextButton.styleFrom(
                        foregroundColor: context.textSecondary,
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      if (_currentPage > 0) ...[
                        Expanded(
                          child: OutlinedButton(
                            key: const ValueKey('guide_back_btn'),
                            onPressed: _isFinishing
                                ? null
                                : () => _goToPage(_currentPage - 1),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 52),
                            ),
                            child: Text(l10n.guideBack),
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],
                      Expanded(
                        flex: 2,
                        child: ElevatedButton(
                          key: ValueKey(
                            isLastPage ? 'guide_done_btn' : 'guide_next_btn',
                          ),
                          onPressed: _isFinishing
                              ? null
                              : () {
                                  if (isLastPage) {
                                    _handleComplete();
                                  } else {
                                    _goToPage(_currentPage + 1);
                                  }
                                },
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(0, 52),
                          ),
                          child: Text(
                            isLastPage
                                ? (widget.isReplay
                                      ? l10n.guideDone
                                      : l10n.guideGetStarted)
                                : l10n.guideNext,
                          ),
                        ),
                      ),
                    ],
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

class _GuideSlideData {
  final Widget preview;
  final Color accentColor;
  final Color accentTint;
  final String title;
  final String body;
  final List<(IconData, String)> points;

  const _GuideSlideData({
    required this.preview,
    required this.accentColor,
    required this.accentTint,
    required this.title,
    required this.body,
    required this.points,
  });
}

class _GuideSlideView extends StatelessWidget {
  final _GuideSlideData data;

  const _GuideSlideView({required this.data});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            data.preview,
            const SizedBox(height: 24),
            Text(
              data.title,
              textAlign: TextAlign.center,
              style: (context.textTheme.headlineSmall ?? const TextStyle())
                  .copyWith(
                    fontWeight: FontWeight.w700,
                    color: context.textPrimary,
                  ),
            ),
            const SizedBox(height: 10),
            Text(
              data.body,
              textAlign: TextAlign.center,
              style: context.bodyStyle(
                fontSize: 15,
                color: context.textSecondary,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: context.surfaceColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: context.borderColor),
                boxShadow: context.cardShadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < data.points.length; i++) ...[
                    if (i > 0)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Divider(height: 1, color: context.dividerColor),
                      ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: data.accentTint,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            data.points[i].$1,
                            size: 18,
                            color: data.accentColor,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              data.points[i].$2,
                              style: context.bodyStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: context.textPrimary,
                                height: 1.35,
                              ),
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
      ),
    );
  }
}
