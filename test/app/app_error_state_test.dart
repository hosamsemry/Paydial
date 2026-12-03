import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_tracker/app/theme/app_theme.dart';
import 'package:money_tracker/app/widgets/app_error_state.dart';
import 'package:money_tracker/core/localization/app_localizations.dart';

const _delegates = [
  AppLocalizations.delegate,
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
];

const _locales = [Locale('en'), Locale('ar')];

void main() {
  group('AppErrorState', () {
    testWidgets('renders friendly message and invokes onRetry (full & inline)', (
      tester,
    ) async {
      for (final inline in [false, true]) {
        var retried = false;
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            localizationsDelegates: _delegates,
            supportedLocales: _locales,
            locale: const Locale('en'),
            home: Scaffold(
              body: inline
                  ? AppErrorState.inline(onRetry: () => retried = true)
                  : AppErrorState(onRetry: () => retried = true),
            ),
          ),
        );

        expect(find.text("Couldn't load data. Please try again."), findsOneWidget);
        expect(find.text('Retry'), findsOneWidget);

        await tester.tap(find.text('Retry'));
        await tester.pump();
        expect(retried, isTrue);
      }
    });

    testWidgets('renders Arabic localized copy in RTL', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          localizationsDelegates: _delegates,
          supportedLocales: _locales,
          locale: const Locale('ar'),
          home: Scaffold(
            body: AppErrorState(onRetry: () {}),
          ),
        ),
      );

      expect(find.text('تعذر تحميل البيانات. حاول مرة أخرى.'), findsOneWidget);
      expect(find.text('إعادة المحاولة'), findsOneWidget);
    });
  });
}
