import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:paydial/app/theme/app_theme.dart';
import 'package:paydial/core/providers/language_provider.dart';

class LanguageSelectionScreen extends ConsumerStatefulWidget {
  const LanguageSelectionScreen({super.key});

  @override
  ConsumerState<LanguageSelectionScreen> createState() =>
      _LanguageSelectionScreenState();
}

class _LanguageSelectionScreenState
    extends ConsumerState<LanguageSelectionScreen> {
  String? _selectedLanguageCode;
  bool _isSaving = false;

  Future<void> _handleConfirm() async {
    final code = _selectedLanguageCode;
    if (code == null || _isSaving) return;

    setState(() => _isSaving = true);
    HapticFeedback.mediumImpact();

    try {
      await ref.read(appLanguageProvider.notifier).setLanguage(code);
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _selectedLanguageCode == 'ar'
                  ? 'فشل حفظ اللغة: $e'
                  : 'Error saving language: $e',
            ),
            backgroundColor: context.overspentColor,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSelected = _selectedLanguageCode != null;

    return Scaffold(
      backgroundColor: context.backgroundColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 2-step onboarding progress indicator (Step 1 of 2)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 32,
                      height: 4,
                      decoration: BoxDecoration(
                        color: context.primaryColor,
                        borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      width: 32,
                      height: 4,
                      decoration: BoxDecoration(
                        color: context.borderColor,
                        borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                // App Emblem with quiet editorial halo
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: context.surfaceColor,
                      border: Border.all(color: context.borderColor),
                      boxShadow: context.cardShadow,
                    ),
                    child: Image.asset(
                      'assets/images/logo_emblem.png',
                      width: 72,
                      height: 72,
                    ),
                  ),
                ),
                const SizedBox(height: 22),

                // Bilingual header: each script rendered in its own typeface
                Text(
                  'Welcome to Paydial',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.4,
                    color: context.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'مرحباً بك في باي دايل',
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                  style: TextStyle(
                    fontFamily: AppTheme.arabicFontFamily,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: context.primaryColor,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Choose your language to get started',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 14,
                    color: context.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'اختر لغتك المفضلة للبدء',
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                  style: TextStyle(
                    fontFamily: AppTheme.arabicFontFamily,
                    fontSize: 14,
                    color: context.textSecondary,
                  ),
                ),
                const SizedBox(height: 32),

                // English Option Card
                _buildLanguageOptionCard(
                  languageCode: 'en',
                  title: 'English',
                  subtitle: 'Left-to-right · Outfit',
                  badge: 'EN',
                ),
                const SizedBox(height: 12),

                // Arabic Option Card
                _buildLanguageOptionCard(
                  languageCode: 'ar',
                  title: 'عربي',
                  subtitle: 'من اليمين إلى اليسار',
                  badge: 'ع',
                ),
                const SizedBox(height: 32),

                // Confirm & Continue Button
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: context.primaryColor,
                    foregroundColor: context.onPrimaryColor,
                    disabledBackgroundColor:
                        context.primaryColor.withValues(alpha: 0.25),
                    disabledForegroundColor:
                        context.onPrimaryColor.withValues(alpha: 0.7),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                    ),
                    elevation: 0,
                  ),
                  onPressed: isSelected && !_isSaving ? _handleConfirm : null,
                  child: _isSaving
                      ? SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              context.onPrimaryColor,
                            ),
                          ),
                        )
                      : Text(
                          _selectedLanguageCode == 'ar'
                              ? 'تأكيد ومتابعة'
                              : 'Confirm & Continue',
                          style: TextStyle(
                            fontFamily: _selectedLanguageCode == 'ar'
                                ? AppTheme.arabicFontFamily
                                : AppTheme.fontFamily,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
                const SizedBox(height: 14),

                Text(
                  _selectedLanguageCode == 'ar'
                      ? 'يمكنك تغيير اللغة لاحقاً في أي وقت من شاشة الإعدادات.'
                      : 'You can change the language anytime later from Settings.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: _selectedLanguageCode == 'ar'
                        ? AppTheme.arabicFontFamily
                        : AppTheme.fontFamily,
                    fontSize: 12,
                    color: context.textTertiary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageOptionCard({
    required String languageCode,
    required String title,
    required String subtitle,
    required String badge,
  }) {
    final isChosen = _selectedLanguageCode == languageCode;
    final isArabicOption = languageCode == 'ar';
    final font = isArabicOption
        ? AppTheme.arabicFontFamily
        : AppTheme.fontFamily;

    return AnimatedContainer(
      duration: context.motionDuration(const Duration(milliseconds: 200)),
      decoration: BoxDecoration(
        color: isChosen ? context.primaryLightColor : context.surfaceColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(
          color: isChosen ? context.primaryColor : context.borderColor,
          width: isChosen ? 1.8 : 1,
        ),
        boxShadow: isChosen ? null : context.cardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            setState(() => _selectedLanguageCode = languageCode);
          },
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              children: [
                // Badge avatar
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: isChosen
                        ? context.primaryColor
                        : context.surfaceVariantColor,
                    borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    badge,
                    style: TextStyle(
                      fontFamily: font,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: isChosen
                          ? context.onPrimaryColor
                          : context.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 14),

                // Title + subtle script caption
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontFamily: font,
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: context.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontFamily: font,
                          fontSize: 12,
                          color: context.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),

                // Radio check indicator
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isChosen
                          ? context.primaryColor
                          : context.inputBorderColor,
                      width: 1.8,
                    ),
                    color: isChosen ? context.primaryColor : Colors.transparent,
                  ),
                  child: isChosen
                      ? Icon(
                          Icons.check,
                          size: 14,
                          color: context.onPrimaryColor,
                        )
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
