import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paydial/app/theme/app_theme.dart';

void main() {
  // AnimatedTheme interpolates light <-> dark; a component text style that is
  // partial (inherit: true) in one theme but missing in the other cannot be
  // interpolated and throws in debug builds.
  test('button text styles can interpolate between light and dark', () {
    final l = AppTheme.lightTheme, d = AppTheme.darkTheme;
    for (final (name, a, b) in [
      ('text', l.textButtonTheme.style, d.textButtonTheme.style),
      ('elevated', l.elevatedButtonTheme.style, d.elevatedButtonTheme.style),
      ('outlined', l.outlinedButtonTheme.style, d.outlinedButtonTheme.style),
      ('segmented', l.segmentedButtonTheme.style, d.segmentedButtonTheme.style),
    ]) {
      final sa = a?.textStyle?.resolve({}), sb = b?.textStyle?.resolve({});
      expect(sa == null, sb == null, reason: '$name textStyle defined in only one theme');
      if (sa != null) expect(TextStyle.lerp(sa, sb, 0.5), isNotNull, reason: name);
    }
  });

  test('Arabic theme uses IBM Plex Sans Arabic and neutralizes letterSpacing', () {
    final l = AppTheme.lightFor(isArabic: true);
    final d = AppTheme.darkFor(isArabic: true);
    expect(l.textTheme.bodyMedium?.fontFamily, AppTheme.arabicFontFamily);
    expect(d.textTheme.bodyMedium?.fontFamily, AppTheme.arabicFontFamily);
    expect(l.textTheme.bodyMedium?.fontFamilyFallback, [AppTheme.fontFamily]);
    expect(l.textTheme.labelSmall?.letterSpacing, 0.0);
    expect(l.textTheme.displaySmall?.letterSpacing, 0.0);
    expect(
      TextStyle.lerp(l.textTheme.titleLarge, d.textTheme.titleLarge, 0.5),
      isNotNull,
    );
  });

  testWidgets('overline helpers neutralize tracking and uppercase in RTL', (
    tester,
  ) async {
    late double ltrTrack;
    late double rtlTrack;
    late String ltrText;
    late String rtlText;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightFor(),
        home: Column(
          children: [
            Directionality(
              textDirection: TextDirection.ltr,
              child: Builder(
                builder: (context) {
                  ltrTrack = context.tracking(0.8);
                  ltrText = context.overlineText('Budget');
                  return const SizedBox();
                },
              ),
            ),
            Directionality(
              textDirection: TextDirection.rtl,
              child: Builder(
                builder: (context) {
                  rtlTrack = context.tracking(0.8);
                  rtlText = context.overlineText('الميزانية');
                  return const SizedBox();
                },
              ),
            ),
          ],
        ),
      ),
    );

    expect(ltrTrack, 0.8);
    expect(rtlTrack, 0.0);
    expect(ltrText, 'BUDGET');
    expect(rtlText, 'الميزانية');
  });
}
