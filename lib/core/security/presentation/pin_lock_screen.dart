import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:paydial/app/theme/app_theme.dart';
import 'package:paydial/core/localization/app_localizations.dart';
import 'package:paydial/core/security/biometric_service.dart';
import 'package:paydial/core/security/security_service.dart';

enum PinMode { unlock, create, confirm }

class PinLockScreen extends ConsumerStatefulWidget {
  final PinMode mode;
  final String? pinToConfirm;
  final VoidCallback? onUnlocked;
  final ValueChanged<String>? onPinCreated;
  final VoidCallback? onCancel;

  const PinLockScreen({
    super.key,
    this.mode = PinMode.unlock,
    this.pinToConfirm,
    this.onUnlocked,
    this.onPinCreated,
    this.onCancel,
  });

  @override
  ConsumerState<PinLockScreen> createState() => _PinLockScreenState();
}

class _PinLockScreenState extends ConsumerState<PinLockScreen>
    with SingleTickerProviderStateMixin {
  String _enteredPin = '';
  String? _errorMessage;
  late AnimationController _shakeController;

  int _lockoutSeconds = 0;
  Timer? _lockoutTimer;
  bool _canUseBiometrics = false;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _restoreLockout();
    _checkBiometrics();
  }

  /// Resumes a lockout that is still running (e.g. after the app restarted).
  Future<void> _restoreLockout() async {
    if (widget.mode != PinMode.unlock) return;
    final remaining = await ref
        .read(securityServiceProvider)
        .remainingLockout();
    if (mounted && remaining > Duration.zero) _startLockout(remaining);
  }

  Future<void> _checkBiometrics() async {
    if (widget.mode == PinMode.unlock) {
      final bioService = ref.read(biometricServiceProvider);
      final isEnabled = await bioService.isBiometricsEnabled();
      if (isEnabled) {
        final isSupported = await bioService.isDeviceSupported();
        if (mounted && isSupported) {
          setState(() => _canUseBiometrics = true);
          // Auto-prompt once on display
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _authenticateWithBiometrics();
          });
        }
      }
    }
  }

  Future<void> _authenticateWithBiometrics() async {
    if (!_canUseBiometrics || _lockoutSeconds > 0) return;
    final bioService = ref.read(biometricServiceProvider);
    final reason = context.l10n.biometricUnlockReason;
    final authenticated = await bioService.authenticate(reason: reason);
    if (authenticated && mounted) {
      await ref.read(securityServiceProvider).clearFailedAttempts();
      if (!mounted) return;
      ref.read(isAppLockedProvider.notifier).state = false;
      widget.onUnlocked?.call();
    }
  }

  @override
  void dispose() {
    _lockoutTimer?.cancel();
    _shakeController.dispose();
    super.dispose();
  }

  void _onDigitPressed(String digit) {
    if (_lockoutSeconds > 0) return;
    if (_enteredPin.length >= 4) return;

    HapticFeedback.selectionClick();
    setState(() {
      _errorMessage = null;
      _enteredPin += digit;
    });

    if (_enteredPin.length == 4) {
      _handleCompletedPin(_enteredPin);
    }
  }

  void _onBackspacePressed() {
    if (_lockoutSeconds > 0) return;
    if (_enteredPin.isNotEmpty) {
      HapticFeedback.selectionClick();
      setState(() {
        _errorMessage = null;
        _enteredPin = _enteredPin.substring(0, _enteredPin.length - 1);
      });
    }
  }

  Future<void> _handleCompletedPin(String pin) async {
    if (widget.mode == PinMode.unlock) {
      final security = ref.read(securityServiceProvider);
      final result = await security.attemptPin(pin);
      if (!mounted) return;
      if (result.success) {
        HapticFeedback.lightImpact();
        _lockoutTimer?.cancel();
        ref.read(isAppLockedProvider.notifier).state = false;
        widget.onUnlocked?.call();
      } else if (result.isLockedOut) {
        _startLockout(result.lockout);
      } else {
        _triggerError(
          context.l10n.incorrectPinNotice(result.attemptsBeforeLockout),
        );
      }
    } else if (widget.mode == PinMode.create) {
      HapticFeedback.lightImpact();
      widget.onPinCreated?.call(pin);
    } else if (widget.mode == PinMode.confirm) {
      if (pin == widget.pinToConfirm) {
        HapticFeedback.lightImpact();
        widget.onPinCreated?.call(pin);
      } else {
        if (mounted) _triggerError(context.l10n.pinsDoNotMatch);
      }
    }
  }

  void _startLockout(Duration duration) {
    HapticFeedback.heavyImpact();
    _lockoutTimer?.cancel();
    final seconds = (duration.inMilliseconds / 1000).ceil().clamp(1, 1 << 30);
    setState(() {
      _lockoutSeconds = seconds;
      _errorMessage = context.l10n.lockoutNotice(seconds);
      _enteredPin = '';
    });
    _shakeController.forward(from: 0.0);

    _lockoutTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_lockoutSeconds <= 1) {
        timer.cancel();
        if (mounted) {
          setState(() {
            _lockoutSeconds = 0;
            _errorMessage = null;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _lockoutSeconds--;
            _errorMessage = context.l10n.lockoutNotice(_lockoutSeconds);
          });
        }
      }
    });
  }

  void _triggerError(String message) {
    HapticFeedback.heavyImpact();
    setState(() {
      _errorMessage = message;
      _enteredPin = '';
    });
    _shakeController.forward(from: 0.0);
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = context.primaryColor;
    final textColor = context.textPrimary;
    final dotEmptyColor = context.inputBorderColor;

    final title = widget.mode == PinMode.unlock
        ? context.l10n.enterAppPin
        : widget.mode == PinMode.create
        ? context.l10n.setAppPin
        : context.l10n.confirmAppPin;

    final subtitle = widget.mode == PinMode.unlock
        ? context.l10n.unlockFinancesSubtitle
        : widget.mode == PinMode.create
        ? context.l10n.choosePinSubtitle
        : context.l10n.reenterPinSubtitle;

    return PopScope(
      canPop: widget.mode != PinMode.unlock,
      child: Scaffold(
        body: SafeArea(
          // Scrolls only when the screen is too short (small phones, landscape,
          // long lockout messages); otherwise the Spacers distribute the space.
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                      if (widget.onCancel != null)
                        Align(
                          alignment: AlignmentDirectional.topStart,
                          child: Padding(
                            padding: const EdgeInsetsDirectional.only(
                              start: 12,
                              top: 8,
                            ),
                            child: IconButton(
                              icon: const Icon(Icons.close),
                              tooltip: context.l10n.cancel,
                              onPressed: widget.onCancel,
                            ),
                          ),
                        )
                      else
                        const SizedBox(height: 48),

                      const Spacer(flex: 1),

                      // Brand Emblem (unlock) or Security Badge (create/confirm)
                      if (widget.mode == PinMode.unlock)
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: context.surfaceColor,
                            border: Border.all(color: context.borderColor),
                            boxShadow: context.cardShadow,
                          ),
                          child: Image.asset(
                            'assets/images/logo_emblem.png',
                            width: 60,
                            height: 60,
                          ),
                        )
                      else
                        Container(
                          width: 68,
                          height: 68,
                          decoration: BoxDecoration(
                            color: context.primaryLightColor,
                            shape: BoxShape.circle,
                            border: Border.all(color: context.borderColor),
                          ),
                          child: Icon(
                            Icons.shield_outlined,
                            size: 32,
                            color: primaryColor,
                          ),
                        ),
                      const SizedBox(height: 22),
                      Text(
                        title,
                        style: (context.textTheme.headlineSmall ??
                                const TextStyle())
                            .copyWith(color: textColor),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 14,
                          color: context.textSecondary,
                        ),
                        textAlign: TextAlign.center,
                      ),

                      const SizedBox(height: 32),

                      // PIN Indicator Dots with Shake Animation
                      AnimatedBuilder(
                        animation: _shakeController,
                        builder: (context, child) {
                          final offset = (_shakeController.value * 6 * 3.14159);
                          final dx =
                              (_shakeController.isAnimating &&
                                  !context.reduceMotion)
                              ? (8 *
                                    (1 - _shakeController.value) *
                                    math.sin(offset))
                              : 0.0;
                          return Transform.translate(
                            offset: Offset(dx, 0),
                            child: child,
                          );
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(4, (index) {
                            final isFilled = index < _enteredPin.length;
                            final size = isFilled ? 18.0 : 14.0;
                            return SizedBox(
                              width: 38,
                              height: 22,
                              child: Center(
                                child: AnimatedContainer(
                                  duration: context.motionDuration(
                                    const Duration(milliseconds: 140),
                                  ),
                                  curve: Curves.easeOutCubic,
                                  width: size,
                                  height: size,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: _errorMessage != null
                                        ? context.overspentColor
                                        : isFilled
                                        ? primaryColor
                                        : dotEmptyColor,
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      ),

                      const SizedBox(height: 12),
                      SizedBox(
                        height: 40,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: Center(
                            child: _errorMessage == null
                                ? const SizedBox.shrink()
                                : Text(
                                    _errorMessage!,
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: context.overspentColor,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  ),
                          ),
                        ),
                      ),

                      const Spacer(flex: 2),

                      // Keypad (3x4 Grid)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 40),
                        child: Column(
                          children: [
                            _buildKeypadRow(['1', '2', '3']),
                            const SizedBox(height: 16),
                            _buildKeypadRow(['4', '5', '6']),
                            const SizedBox(height: 16),
                            _buildKeypadRow(['7', '8', '9']),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                if (_canUseBiometrics &&
                                    widget.mode == PinMode.unlock)
                                  Tooltip(
                                    message: context.l10n.pinBiometricTooltip,
                                    child: Semantics(
                                      button: true,
                                      label: context.l10n.pinBiometricTooltip,
                                      child: SizedBox(
                                        width: 72,
                                        height: 72,
                                        child: Material(
                                          color: Colors.transparent,
                                          shape: const CircleBorder(),
                                          clipBehavior: Clip.antiAlias,
                                          child: InkWell(
                                            onTap: _lockoutSeconds > 0
                                                ? null
                                                : _authenticateWithBiometrics,
                                            child: Center(
                                              child: Icon(
                                                Icons.fingerprint,
                                                size: 32,
                                                color: _lockoutSeconds > 0
                                                    ? textColor.withValues(
                                                        alpha: 0.3,
                                                      )
                                                    : primaryColor,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  )
                                else
                                  const SizedBox(width: 72, height: 72),
                                _buildKeypadButton('0'),
                                Tooltip(
                                  message: context.l10n.pinBackspaceTooltip,
                                  child: Semantics(
                                    button: true,
                                    label: context.l10n.pinBackspaceTooltip,
                                    child: SizedBox(
                                      width: 72,
                                      height: 72,
                                      child: Material(
                                        color: Colors.transparent,
                                        shape: const CircleBorder(),
                                        clipBehavior: Clip.antiAlias,
                                        child: InkWell(
                                          onTap: _onBackspacePressed,
                                          child: Center(
                                            child: Icon(
                                              Icons.backspace_outlined,
                                              size: 26,
                                              color: textColor,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const Spacer(flex: 1),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildKeypadRow(List<String> digits) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: digits.map(_buildKeypadButton).toList(),
    );
  }

  Widget _buildKeypadButton(String digit) {
    final textColor = context.textPrimary;

    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        color: context.surfaceColor,
        shape: BoxShape.circle,
        border: Border.all(color: context.borderColor),
        boxShadow: context.cardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _onDigitPressed(digit),
          child: Center(
            child: Text(
              digit,
              style: context.amountStyle(
                fontSize: 26,
                fontWeight: FontWeight.w500,
                color: textColor,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
