import 'package:flutter/material.dart';

/// Paydial "Quiet Editorial Pine" theme.
///
/// Warm stone surfaces, crisp editorial ink, and a canonical Deep Pine brand
/// accent reserved for key actions and hero moments. Every semantic colour has
/// a distinct job: pine emerald = income, muted terracotta = expense, brick
/// crimson = overspent, amber ochre = warning, steel blue = savings.
///
/// Light and dark share one builder ([AppTheme._build]) so the two modes can
/// never drift apart and AnimatedTheme can always interpolate between them.
class AppColors {
  // Brand Accent: Canonical Deep Pine (9.7:1 on white, matches brand mark)
  static const Color primary = Color(0xFF0E4D42);
  static const Color primaryLight = Color(0xFFE4EFEA); // Selected / tinted surfaces
  static const Color primaryContainer = Color(0xFFCDE2DA);

  // Hero card surface: airy soft pine-mist gradient with deep pine-ink contrast
  static const Color heroSurface = Color(0xFFEDF5F2);
  static const Color heroBorder = Color(0xFFC4DDD5);
  static const Color heroTextPrimary = Color(0xFF102420);
  static const Color heroTextSecondary = Color(0xFF3E5D55);
  static const Color heroAccent = Color(0xFF0E4D42);
  static const Color heroTrack = Color(0xFFD6E7E1);

  // Savings & vault: editorial steel blue
  static const Color savings = Color(0xFF2B5B84);
  static const Color savingsLight = Color(0xFFE6EEF5);

  // Financial states
  static const Color income = Color(0xFF0E6B58);
  static const Color incomeLight = Color(0xFFE3F1EC);

  // Distinct warm terracotta-sienna for outflows (calmer than overspent red,
  // clearly separate from muted secondary typography).
  static const Color expense = Color(0xFF8A4B38);
  static const Color expenseLight = Color(0xFFF6ECE8);

  static const Color overspent = Color(0xFFBF3A2C);
  static const Color overspentLight = Color(0xFFFBECE9);

  static const Color warning = Color(0xFF9E5700);
  static const Color warningLight = Color(0xFFFBF1E1);

  // Warm stone surfaces
  static const Color background = Color(0xFFF5F4F0);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color dialogSurface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFECEAE3);
  static const Color inputFill = Color(0xFFF1EFE9);

  // Typography
  static const Color textPrimary = Color(0xFF141618); // ~15.8:1 on inputFill
  static const Color textSecondary = Color(0xFF52575C); // ~6.4:1 on inputFill
  static const Color textTertiary = Color(0xFF6A6F75); // ~5.1:1 on white

  static const Color border = Color(0xFFE5E2D9);
  static const Color inputBorder = Color(0xFFD3CFC4);
  static const Color divider = Color(0xFFECE9E1);
}

class AppColorsDark {
  // Accent: luminous sage-pine (~8.5:1 on dialogSurface, AAA)
  static const Color primary = Color(0xFF62D4BA);
  static const Color primaryLight = Color(0xFF17362F);
  static const Color primaryContainer = Color(0xFF1F473E);

  // Hero card surface: deep pine-obsidian distinct from neutral cards
  static const Color heroSurface = Color(0xFF112B26);
  static const Color heroBorder = Color(0xFF1F4A41);
  static const Color heroTextPrimary = Color(0xFFF4F6F5);
  static const Color heroTextSecondary = Color(0xFFA6C4BC);
  static const Color heroAccent = Color(0xFF62D4BA);
  static const Color heroTrack = Color(0xFF1D423B);

  // Savings & vault: steel blue
  static const Color savings = Color(0xFF8BB8E2);
  static const Color savingsLight = Color(0xFF1D2F44);

  // Financial states
  static const Color income = Color(0xFF62D4BA);
  static const Color incomeLight = Color(0xFF17362F);

  static const Color expense = Color(0xFFDDA089);
  static const Color expenseLight = Color(0xFF352520);

  static const Color overspent = Color(0xFFF07A6E);
  static const Color overspentLight = Color(0xFF42201C);

  static const Color warning = Color(0xFFF0B157);
  static const Color warningLight = Color(0xFF3E2F18);

  // Obsidian-ink dark surfaces (crisp, calm, neutral)
  static const Color background = Color(0xFF111315);
  static const Color surface = Color(0xFF191C1F);
  static const Color dialogSurface = Color(0xFF212529);
  static const Color surfaceVariant = Color(0xFF282D32);
  static const Color inputFill = Color(0xFF14171A); // recessed well (~18:1 white)

  // Typography
  static const Color textPrimary = Color(0xFFF0F2F4);
  static const Color textSecondary = Color(0xFFB0B6BC); // ~8.8:1 on inputFill
  static const Color textTertiary = Color(0xFF8E959D); // ~5.9:1 on inputFill

  static const Color border = Color(0xFF2B3036);
  static const Color inputBorder = Color(0xFF3D434B);
  static const Color divider = Color(0xFF24292E);
}

/// One mode's colours, so both themes come out of the same builder.
class _Palette {
  final Brightness brightness;
  final Color primary;
  final Color onPrimary;
  final Color primaryLight;
  final Color primaryContainer;
  final Color background;
  final Color surface;
  final Color dialogSurface;
  final Color surfaceVariant;
  final Color inputFill;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color border;
  final Color inputBorder;
  final Color divider;
  final Color error;
  final Color snackBackground;
  final Color snackText;
  final Color snackAction;

  const _Palette({
    required this.brightness,
    required this.primary,
    required this.onPrimary,
    required this.primaryLight,
    required this.primaryContainer,
    required this.background,
    required this.surface,
    required this.dialogSurface,
    required this.surfaceVariant,
    required this.inputFill,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.border,
    required this.inputBorder,
    required this.divider,
    required this.error,
    required this.snackBackground,
    required this.snackText,
    required this.snackAction,
  });
}

const _light = _Palette(
  brightness: Brightness.light,
  primary: AppColors.primary,
  onPrimary: Colors.white,
  primaryLight: AppColors.primaryLight,
  primaryContainer: AppColors.primaryContainer,
  background: AppColors.background,
  surface: AppColors.surface,
  dialogSurface: AppColors.dialogSurface,
  surfaceVariant: AppColors.surfaceVariant,
  inputFill: AppColors.inputFill,
  textPrimary: AppColors.textPrimary,
  textSecondary: AppColors.textSecondary,
  textTertiary: AppColors.textTertiary,
  border: AppColors.border,
  inputBorder: AppColors.inputBorder,
  divider: AppColors.divider,
  error: AppColors.overspent,
  snackBackground: AppColors.textPrimary,
  snackText: Colors.white,
  snackAction: AppColorsDark.primary,
);

const _dark = _Palette(
  brightness: Brightness.dark,
  primary: AppColorsDark.primary,
  onPrimary: Color(0xFF06201B),
  primaryLight: AppColorsDark.primaryLight,
  primaryContainer: AppColorsDark.primaryContainer,
  background: AppColorsDark.background,
  surface: AppColorsDark.surface,
  dialogSurface: AppColorsDark.dialogSurface,
  surfaceVariant: AppColorsDark.surfaceVariant,
  inputFill: AppColorsDark.inputFill,
  textPrimary: AppColorsDark.textPrimary,
  textSecondary: AppColorsDark.textSecondary,
  textTertiary: AppColorsDark.textTertiary,
  border: AppColorsDark.border,
  inputBorder: AppColorsDark.inputBorder,
  divider: AppColorsDark.divider,
  error: AppColorsDark.overspent,
  snackBackground: Color(0xFFF0F2F4),
  snackText: Color(0xFF141618),
  snackAction: AppColors.primary,
);

class AppTheme {
  static const String fontFamily = 'Outfit';
  static const String arabicFontFamily = 'IBMPlexSansArabic';

  /// Locked corner radius scale across the app.
  static const double radiusXs = 6;
  static const double radiusSm = 10;
  static const double radiusMd = 14;
  static const double radiusLg = 20;
  static const double radiusPill = 999;

  /// Legacy aliases matching the locked scale.
  static const double radiusSmall = radiusSm;
  static const double radius = radiusMd;
  static const double radiusLarge = radiusLg;

  static ThemeData get lightTheme => lightFor();
  static ThemeData get darkTheme => darkFor();

  static ThemeData lightFor({bool isArabic = false}) =>
      _build(_light, isArabic: isArabic);
  static ThemeData darkFor({bool isArabic = false}) =>
      _build(_dark, isArabic: isArabic);

  static ThemeData _build(_Palette p, {required bool isArabic}) {
    final isDark = p.brightness == Brightness.dark;
    final activeFont = isArabic ? arabicFontFamily : fontFamily;
    final fallbackFonts =
        isArabic ? const [fontFamily] : const [arabicFontFamily];

    TextStyle t(double size, FontWeight weight, Color color,
            {double? spacing, double? height}) =>
        TextStyle(
          fontFamily: activeFont,
          fontFamilyFallback: fallbackFonts,
          fontSize: size,
          fontWeight: weight,
          color: color,
          // Arabic cursive ligatures break with positive tracking and cramp
          // with negative tracking; keep tracking neutral in Arabic mode.
          letterSpacing: isArabic ? 0.0 : spacing,
          height: height,
          fontFeatures: const [FontFeature.tabularFigures()],
        );

    OutlineInputBorder inputBorder(Color color, double width) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: BorderSide(color: color, width: width),
        );

    final roundedShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: p.brightness,
      fontFamily: activeFont,
      fontFamilyFallback: fallbackFonts,
      scaffoldBackgroundColor: p.background,
      canvasColor: p.background,
      splashFactory: InkSparkle.splashFactory,
      colorScheme: ColorScheme.fromSeed(
        brightness: p.brightness,
        seedColor: p.primary,
        primary: p.primary,
        onPrimary: p.onPrimary,
        primaryContainer: p.primaryContainer,
        onPrimaryContainer: p.textPrimary,
        secondary: p.primary,
        onSecondary: p.onPrimary,
        secondaryContainer: p.primaryLight,
        onSecondaryContainer: p.textPrimary,
        tertiary: isDark ? AppColorsDark.savings : AppColors.savings,
        error: p.error,
        surface: p.surface,
        onSurface: p.textPrimary,
        onSurfaceVariant: p.textSecondary,
        surfaceTint: Colors.transparent,
        surfaceContainerLowest: isDark ? p.background : p.surface,
        surfaceContainerLow: isDark ? p.surface : p.background,
        surfaceContainer: p.surface,
        surfaceContainerHigh: p.surfaceVariant,
        surfaceContainerHighest: p.surfaceVariant,
        outline: p.inputBorder,
        outlineVariant: p.border,
        inverseSurface: p.snackBackground,
        onInverseSurface: p.snackText,
        inversePrimary: p.snackAction,
        shadow: Colors.black,
        scrim: Colors.black,
      ),
      textTheme: TextTheme(
        displaySmall: t(34, FontWeight.w700, p.textPrimary, spacing: -0.8),
        headlineLarge: t(30, FontWeight.w700, p.textPrimary, spacing: -0.6),
        headlineMedium: t(26, FontWeight.w700, p.textPrimary, spacing: -0.5),
        headlineSmall: t(22, FontWeight.w700, p.textPrimary, spacing: -0.3),
        titleLarge: t(20, FontWeight.w700, p.textPrimary, spacing: -0.2),
        titleMedium: t(16, FontWeight.w600, p.textPrimary),
        titleSmall: t(14, FontWeight.w600, p.textPrimary),
        bodyLarge: t(16, FontWeight.w400, p.textPrimary, height: 1.4),
        bodyMedium: t(14, FontWeight.w400, p.textPrimary, height: 1.4),
        bodySmall: t(12, FontWeight.w400, p.textSecondary, height: 1.35),
        labelLarge: t(14, FontWeight.w600, p.textPrimary),
        labelMedium: t(12, FontWeight.w500, p.textSecondary),
        labelSmall: t(12, FontWeight.w500, p.textSecondary, spacing: 0.2),
      ),
      iconTheme: IconThemeData(color: p.textSecondary, size: 22),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: p.primary,
        selectionColor: p.primary.withValues(alpha: isDark ? 0.3 : 0.2),
        selectionHandleColor: p.primary,
      ),
      listTileTheme: ListTileThemeData(
        textColor: p.textPrimary,
        iconColor: p.textSecondary,
        shape: roundedShape,
        titleTextStyle: t(15, FontWeight.w600, p.textPrimary),
        subtitleTextStyle: t(13, FontWeight.w400, p.textSecondary),
      ),
      dividerTheme: DividerThemeData(color: p.divider, thickness: 1, space: 1),
      appBarTheme: AppBarTheme(
        backgroundColor: p.background,
        foregroundColor: p.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: t(20, FontWeight.w700, p.textPrimary, spacing: -0.3),
        iconTheme: IconThemeData(color: p.textPrimary),
        actionsIconTheme: IconThemeData(color: p.textPrimary),
      ),
      cardTheme: CardThemeData(
        color: p.surface,
        surfaceTintColor: Colors.transparent,
        elevation: isDark ? 0 : 1,
        shadowColor: Colors.black.withValues(alpha: isDark ? 0.0 : 0.06),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          side: BorderSide(color: p.border, width: 1),
        ),
        margin: EdgeInsets.zero,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: p.primary,
          foregroundColor: p.onPrimary,
          elevation: 0,
          minimumSize: const Size(64, 50),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: roundedShape,
          textStyle: t(15, FontWeight.w600, p.onPrimary),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: p.primary,
          foregroundColor: p.onPrimary,
          minimumSize: const Size(64, 50),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: roundedShape,
          textStyle: t(15, FontWeight.w600, p.onPrimary),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: p.textPrimary,
          side: BorderSide(color: p.inputBorder),
          minimumSize: const Size(64, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: roundedShape,
          textStyle: t(15, FontWeight.w600, p.textPrimary),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        // No textStyle override: the default (textTheme.labelLarge) already
        // matches, and both themes leave it unset so they interpolate.
        style: TextButton.styleFrom(
          foregroundColor: p.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusSm),
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: p.textPrimary),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.inputFill,
        border: inputBorder(p.inputBorder, 1),
        enabledBorder: inputBorder(p.inputBorder, 1),
        disabledBorder: inputBorder(p.border, 1),
        focusedBorder: inputBorder(p.primary, 1.6),
        errorBorder: inputBorder(p.error, 1.4),
        focusedErrorBorder: inputBorder(p.error, 1.8),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        labelStyle: t(15, FontWeight.w500, p.textSecondary),
        floatingLabelStyle: t(14, FontWeight.w600, p.primary),
        hintStyle: t(15, FontWeight.w400, p.textTertiary),
        helperStyle: t(12, FontWeight.w400, p.textSecondary),
        errorStyle: t(12, FontWeight.w500, p.error),
        prefixStyle: t(16, FontWeight.w600, p.textPrimary),
        suffixStyle: t(15, FontWeight.w600, p.textSecondary),
        prefixIconColor: p.textSecondary,
        suffixIconColor: p.textSecondary,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.dialogSurface,
        surfaceTintColor: Colors.transparent,
        elevation: isDark ? 8 : 3,
        shadowColor: Colors.black.withValues(alpha: isDark ? 0.6 : 0.10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusLg),
          side: BorderSide(color: p.border, width: 1),
        ),
        titleTextStyle: t(19, FontWeight.w700, p.textPrimary, spacing: -0.2),
        contentTextStyle: t(14, FontWeight.w400, p.textPrimary, height: 1.45),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.dialogSurface,
        modalBackgroundColor: p.dialogSurface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: false,
        dragHandleColor: p.inputBorder,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(radiusLg)),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: p.dialogSurface,
        surfaceTintColor: Colors.transparent,
        elevation: isDark ? 6 : 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          side: BorderSide(color: p.border),
        ),
        textStyle: t(14, FontWeight.w500, p.textPrimary),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: p.surface,
        indicatorColor: p.primaryLight,
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return t(
            12,
            selected ? FontWeight.w700 : FontWeight.w500,
            selected ? p.primary : p.textSecondary,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          return IconThemeData(
            color: states.contains(WidgetState.selected)
                ? p.primary
                : p.textSecondary,
            size: 24,
          );
        }),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: p.primary,
        foregroundColor: p.onPrimary,
        elevation: isDark ? 2 : 2,
        highlightElevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusMd),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: p.surface,
        selectedColor: p.primaryLight,
        secondarySelectedColor: p.primaryLight,
        checkmarkColor: p.primary,
        labelStyle: t(12, FontWeight.w500, p.textPrimary),
        secondaryLabelStyle: t(12, FontWeight.w600, p.primary),
        side: BorderSide(color: p.border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusSm),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: p.primaryLight,
          selectedForegroundColor: p.primary,
          backgroundColor: p.surface,
          foregroundColor: p.textSecondary,
          textStyle: t(13, FontWeight.w600, p.textPrimary),
          side: BorderSide(color: p.border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusSm),
          ),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return p.onPrimary;
          return p.textTertiary;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return p.primary;
          return p.surfaceVariant;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return Colors.transparent;
          return p.inputBorder;
        }),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return p.primary;
          return Colors.transparent;
        }),
        checkColor: WidgetStatePropertyAll(p.onPrimary),
        side: BorderSide(color: p.inputBorder, width: 1.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusXs),
        ),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return p.primary;
          return p.textTertiary;
        }),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: p.primary,
        linearTrackColor: p.surfaceVariant,
        circularTrackColor: p.surfaceVariant,
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: p.primary,
        inactiveTrackColor: p.surfaceVariant,
        thumbColor: p.primary,
        overlayColor: p.primary.withValues(alpha: 0.12),
      ),
      tabBarTheme: TabBarThemeData(
        indicatorColor: p.primary,
        labelColor: p.primary,
        unselectedLabelColor: p.textSecondary,
        indicatorSize: TabBarIndicatorSize.tab,
        labelStyle: t(13, FontWeight.w700, p.primary),
        unselectedLabelStyle: t(13, FontWeight.w500, p.textSecondary),
        dividerColor: p.border,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: p.snackBackground,
          borderRadius: BorderRadius.circular(radiusXs),
        ),
        textStyle: t(12, FontWeight.w500, p.snackText),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: p.snackBackground,
        contentTextStyle: t(14, FontWeight.w500, p.snackText),
        actionTextColor: p.snackAction,
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusMd),
        ),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: p.dialogSurface,
        surfaceTintColor: Colors.transparent,
        headerBackgroundColor: p.dialogSurface,
        headerForegroundColor: p.textPrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusLg),
        ),
      ),
      timePickerTheme: TimePickerThemeData(
        backgroundColor: p.dialogSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusLg),
        ),
      ),
    );
  }

  /// Category colours for charts: distinct editorial hues at even lightness.
  static const List<Color> chartPaletteLight = [
    Color(0xFF0E4D42), // deep pine
    Color(0xFF2B5B84), // steel blue
    Color(0xFFBA732A), // ochre
    Color(0xFF9E4A39), // terracotta
    Color(0xFF5A7938), // olive
    Color(0xFF3987A1), // lagoon
    Color(0xFF84673A), // walnut
    Color(0xFF646E78), // slate
  ];

  static const List<Color> chartPaletteDark = [
    Color(0xFF62D4BA), // sage pine
    Color(0xFF8BB8E2), // steel blue
    Color(0xFFE8A867), // ochre
    Color(0xFFDDA089), // terracotta
    Color(0xFFA9C77A), // olive
    Color(0xFF7CCBE3), // lagoon
    Color(0xFFD4B483), // walnut
    Color(0xFFAAB3BC), // slate
  ];
}

extension ThemeContextExt on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  bool get isRtl => Directionality.of(this) == TextDirection.rtl;
  TextTheme get textTheme => Theme.of(this).textTheme;

  /// Returns [value] in LTR, or `0` in RTL so Arabic ligatures stay connected.
  double tracking(double value) => isRtl ? 0.0 : value;

  /// Uppercases overline labels in LTR and leaves RTL text untouched.
  String overlineText(String text) => isRtl ? text : text.toUpperCase();

  /// Editorial overline / section-label text style with RTL-safe tracking.
  TextStyle overlineStyle({
    Color? color,
    FontWeight fontWeight = FontWeight.w700,
    double fontSize = 12,
    double letterSpacing = 0.7,
  }) =>
      (textTheme.labelSmall ?? const TextStyle()).copyWith(
        fontSize: fontSize,
        fontWeight: fontWeight,
        letterSpacing: tracking(letterSpacing),
        color: color ?? textSecondary,
      );

  /// Whether the platform requests reduced motion (Android "Remove animations").
  bool get reduceMotion => MediaQuery.disableAnimationsOf(this);

  /// Returns [Duration.zero] when reduced motion is enabled.
  Duration motionDuration(Duration normal) =>
      reduceMotion ? Duration.zero : normal;

  Color get textPrimary =>
      isDark ? AppColorsDark.textPrimary : AppColors.textPrimary;
  Color get textSecondary =>
      isDark ? AppColorsDark.textSecondary : AppColors.textSecondary;
  Color get textTertiary =>
      isDark ? AppColorsDark.textTertiary : AppColors.textTertiary;

  Color get surfaceColor => isDark ? AppColorsDark.surface : AppColors.surface;
  Color get dialogSurfaceColor =>
      isDark ? AppColorsDark.dialogSurface : AppColors.dialogSurface;
  Color get surfaceVariantColor =>
      isDark ? AppColorsDark.surfaceVariant : AppColors.surfaceVariant;
  Color get backgroundColor =>
      isDark ? AppColorsDark.background : AppColors.background;
  Color get borderColor => isDark ? AppColorsDark.border : AppColors.border;
  Color get inputBorderColor =>
      isDark ? AppColorsDark.inputBorder : AppColors.inputBorder;
  Color get dividerColor => isDark ? AppColorsDark.divider : AppColors.divider;

  Color get primaryColor => isDark ? AppColorsDark.primary : AppColors.primary;

  /// Text/icon color on a [primaryColor] background.
  Color get onPrimaryColor =>
      isDark ? const Color(0xFF06201B) : Colors.white;
  Color get primaryLightColor =>
      isDark ? AppColorsDark.primaryLight : AppColors.primaryLight;

  /// Interactive / highlight accent (same as [primaryColor]).
  Color get accentColor => primaryColor;

  /// Hero card surface & ink tokens (deep editorial pine in both modes).
  Color get heroSurfaceColor =>
      isDark ? AppColorsDark.heroSurface : AppColors.heroSurface;
  Color get heroBorderColor =>
      isDark ? AppColorsDark.heroBorder : AppColors.heroBorder;
  Color get heroTextPrimary =>
      isDark ? AppColorsDark.heroTextPrimary : AppColors.heroTextPrimary;
  Color get heroTextSecondary =>
      isDark ? AppColorsDark.heroTextSecondary : AppColors.heroTextSecondary;
  Color get heroAccentColor =>
      isDark ? AppColorsDark.heroAccent : AppColors.heroAccent;
  Color get heroTrackColor =>
      isDark ? AppColorsDark.heroTrack : AppColors.heroTrack;

  /// Subtle warm editorial lift for surface cards in light mode.
  List<BoxShadow> get cardShadow => isDark
      ? const []
      : const [
          BoxShadow(
            color: Color(0x0A141618),
            blurRadius: 12,
            offset: Offset(0, 3),
          ),
        ];

  /// Standard editorial card decoration using the locked radius & border scale.
  BoxDecoration editorialCardDecoration({
    Color? color,
    Color? borderColor,
    double radius = AppTheme.radiusMd,
    bool elevated = true,
  }) =>
      BoxDecoration(
        color: color ?? surfaceColor,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor ?? this.borderColor),
        boxShadow: elevated ? cardShadow : null,
      );

  /// Semantic typography helpers backed by [textTheme] so locale fonts,
  /// tabular figures, and accessibility scaling always cascade cleanly.
  TextStyle titleStyle({
    Color? color,
    FontWeight? fontWeight,
    double? fontSize,
    double? height,
  }) =>
      (textTheme.titleMedium ?? const TextStyle()).copyWith(
        color: color ?? textPrimary,
        fontWeight: fontWeight,
        fontSize: fontSize,
        height: height,
      );

  TextStyle bodyStyle({
    Color? color,
    FontWeight? fontWeight,
    double? fontSize,
    double? height,
    TextDecoration? decoration,
  }) =>
      (textTheme.bodyMedium ?? const TextStyle()).copyWith(
        color: color ?? textPrimary,
        fontWeight: fontWeight,
        fontSize: fontSize,
        height: height,
        decoration: decoration,
      );

  TextStyle captionStyle({
    Color? color,
    FontWeight? fontWeight,
    double? fontSize,
    double? height,
    TextDecoration? decoration,
  }) =>
      (textTheme.bodySmall ?? const TextStyle()).copyWith(
        color: color ?? textSecondary,
        fontWeight: fontWeight,
        fontSize: fontSize,
        height: height,
        decoration: decoration,
      );

  /// Tabular-figures numeric style backed by the active locale typography.
  TextStyle amountStyle({
    double fontSize = 15,
    FontWeight fontWeight = FontWeight.w700,
    Color? color,
    double? letterSpacing,
  }) =>
      (textTheme.titleMedium ?? const TextStyle()).copyWith(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color ?? textPrimary,
        letterSpacing: letterSpacing == null ? null : tracking(letterSpacing),
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  /// Savings & vault accent.
  Color get savingsColor => isDark ? AppColorsDark.savings : AppColors.savings;
  /// Text/icon color on a [savingsColor] background.
  Color get onSavingsColor =>
      isDark ? const Color(0xFF0C1A27) : Colors.white;
  Color get savingsLightColor =>
      isDark ? AppColorsDark.savingsLight : AppColors.savingsLight;

  Color get incomeColor => isDark ? AppColorsDark.income : AppColors.income;
  Color get incomeLightColor =>
      isDark ? AppColorsDark.incomeLight : AppColors.incomeLight;

  Color get expenseColor => isDark ? AppColorsDark.expense : AppColors.expense;
  Color get expenseLightColor =>
      isDark ? AppColorsDark.expenseLight : AppColors.expenseLight;

  Color get overspentColor =>
      isDark ? AppColorsDark.overspent : AppColors.overspent;
  Color get overspentLightColor =>
      isDark ? AppColorsDark.overspentLight : AppColors.overspentLight;

  /// Text/icon color on an [overspentColor] background (delete swipes,
  /// destructive buttons).
  Color get onOverspentColor =>
      isDark ? const Color(0xFF2A0E0B) : Colors.white;

  Color get warningColor => isDark ? AppColorsDark.warning : AppColors.warning;
  Color get warningLightColor =>
      isDark ? AppColorsDark.warningLight : AppColors.warningLight;

  /// Category chart colours for the current mode.
  List<Color> get chartPalette =>
      isDark ? AppTheme.chartPaletteDark : AppTheme.chartPaletteLight;
}
