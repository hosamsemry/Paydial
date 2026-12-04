import 'package:flutter/material.dart';
import 'package:paydial/core/date/budget_cycle_calculator.dart';
import 'package:paydial/core/localization/generated/app_localizations.dart';
import 'package:paydial/core/money/money.dart';

export 'package:paydial/core/localization/generated/app_localizations.dart';

/// Domain-specific and currency-aware localization helpers built on top of the
/// ARB-generated [AppLocalizations].
extension AppLocalizationsX on AppLocalizations {
  bool get isArabic => localeName.startsWith('ar');

  String get currencySymbol => Money.currentCurrency.symbol(isArabic: isArabic);

  String get categoryName => categoryNameLabel;

  String get amountLabelWithCurrency => currencySymbol.isEmpty
      ? amountLabel
      : (isArabic ? 'المبلغ ($currencySymbol)' : 'Amount ($currencySymbol)');

  String get amountExceedsLimit => currencySymbol.isEmpty
      ? (isArabic
            ? 'لا يمكن أن يتجاوز المبلغ 999,999,999'
            : 'Amount cannot exceed 999,999,999')
      : (isArabic
            ? 'لا يمكن أن يتجاوز المبلغ 999,999,999 $currencySymbol'
            : 'Amount cannot exceed 999,999,999 $currencySymbol');

  String get budgetAmountForCycle => currencySymbol.isEmpty
      ? (isArabic ? 'مبلغ الميزانية لهذا الشهر' : 'Budget Amount for this Cycle')
      : (isArabic
            ? 'مبلغ الميزانية لهذا الشهر ($currencySymbol)'
            : 'Budget Amount for this Cycle ($currencySymbol)');

  String get defaultAllocationLabel => currencySymbol.isEmpty
      ? (isArabic ? 'الميزانية الافتراضية' : 'Default Allocation')
      : (isArabic
            ? 'الميزانية الافتراضية ($currencySymbol)'
            : 'Default Allocation ($currencySymbol)');

  String get expectedIncomeLabel => currencySymbol.isEmpty
      ? (isArabic ? 'الدخل المتوقع / الافتراضي' : 'Expected / Default Income')
      : (isArabic
            ? 'الدخل المتوقع / الافتراضي ($currencySymbol)'
            : 'Expected / Default Income ($currencySymbol)');

  String get zeroDiffNotice => currencySymbol.isEmpty
      ? (isArabic ? 'لا يوجد فرق في المصروفات (0.00)' : '0.00 difference')
      : (isArabic
            ? 'لا يوجد فرق في المصروفات (0.00 $currencySymbol)'
            : '0.00 $currencySymbol difference');

  String savingsMovementLabel(String kind, bool isIn) {
    switch (kind) {
      case 'opening':
        return isArabic ? 'الرصيد الافتتاحي' : 'Opening balance';
      case 'sweep':
        return isArabic ? 'فائض الشهر' : 'Cycle surplus';
      case 'deposit':
        return isArabic ? 'إضافة' : 'Added';
      case 'withdraw':
        return isArabic ? 'سحب' : 'Taken out';
      default:
        return isIn
            ? (isArabic ? 'نقل إليه' : 'Moved in')
            : (isArabic ? 'نقل منه' : 'Moved out');
    }
  }

  String reminderOption(int? daysBefore) {
    if (daysBefore == null) return isArabic ? 'بدون تذكير' : 'No reminder';
    if (daysBefore == 0) {
      return isArabic ? 'في يوم الاستحقاق' : 'On the due date';
    }
    if (daysBefore == 1) return isArabic ? 'قبلها بيوم' : '1 day before';
    if (daysBefore == 7) return isArabic ? 'قبلها بأسبوع' : '1 week before';
    return isArabic ? 'قبلها بـ $daysBefore أيام' : '$daysBefore days before';
  }

  String billDueLabel(int days) {
    if (days < 0) {
      final n = -days;
      if (isArabic) return n == 1 ? 'متأخرة يوماً واحداً' : 'متأخرة $n أيام';
      return n == 1 ? 'Overdue by 1 day' : 'Overdue by $n days';
    }
    if (days == 0) return isArabic ? 'مستحقة اليوم' : 'Due today';
    if (days == 1) return isArabic ? 'مستحقة غداً' : 'Due tomorrow';
    return isArabic ? 'مستحقة خلال $days أيام' : 'Due in $days days';
  }

  String billReminderBody(
    String amount,
    int days, {
    bool isIncome = false,
    bool isVariable = false,
  }) {
    final shown = isVariable ? approxAmount(amount) : amount;
    final when = switch (days) {
      0 => isArabic ? 'اليوم' : 'today',
      1 => isArabic ? 'غداً' : 'tomorrow',
      _ => isArabic ? 'خلال $days أيام' : 'in $days days',
    };
    if (isIncome) {
      return isArabic ? 'متوقع $when: $shown' : '$shown expected $when';
    }
    return isArabic ? 'مستحق $when: $shown' : '$shown due $when';
  }

  String spendingPaceComparison(String pct, bool isSlower) => isArabic
      ? (isSlower
            ? 'معدل مصروفاتك أبطأ بنسبة $pct مقارنة بنفس اليوم من الشهر السابق ↘'
            : 'معدل مصروفاتك أسرع بنسبة $pct مقارنة بنفس اليوم من الشهر السابق ↗')
      : (isSlower
            ? 'Spending $pct slower than the previous cycle at this day ↘'
            : 'Spending $pct faster than the previous cycle at this day ↗');

  String backupAgeLabel(DateTime? last, DateTime now) {
    if (last == null) {
      return isArabic ? 'لم يتم النسخ الاحتياطي بعد' : 'Never backed up';
    }
    final days = BudgetCycleCalculator.calendarDaysBetween(last, now);
    if (days <= 0) return isArabic ? 'تم النسخ اليوم' : 'Backed up today';
    if (days == 1) return isArabic ? 'تم النسخ أمس' : 'Backed up yesterday';
    if (!isArabic) return 'Backed up $days days ago';
    if (days == 2) return 'آخر نسخة منذ يومين';
    if (days <= 10) return 'آخر نسخة منذ $days أيام';
    return 'آخر نسخة منذ $days يومًا';
  }

  /// Shown in the restore dialog; [undoable] when a safety copy will be kept.
  String restoreWarning({required bool undoable}) => isArabic
      ? (undoable
            ? '⚠️ تحذير: الاستعادة ستستبدل جميع البيانات المالية الحالية على هذا الجهاز بمحتويات هذه النسخة. تُحفظ بياناتك الحالية كنسخة أمان، فيمكنك التراجع من هذه الصفحة.'
            : '⚠️ تحذير: الاستعادة ستستبدل جميع البيانات المالية الحالية على هذا الجهاز بمحتويات هذه النسخة. لا يمكن التراجع عن هذا الإجراء.')
      : (undoable
            ? '⚠️ Warning: Restoring will overwrite all current financial data on this device with the contents of this backup. Your current data is kept as a safety copy, so you can undo this from this page.'
            : '⚠️ Warning: Restoring will overwrite all current financial data on this device with the contents of this backup. This cannot be undone.');

  String lockoutNotice(int seconds) {
    final wait = seconds < 60
        ? (isArabic ? '$secondsث' : '${seconds}s')
        : '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
    return isArabic
        ? 'محاولات خاطئة كثيرة. حاول ثانية بعد $wait'
        : 'Too many failed attempts. Try again in $wait';
  }

  String localizedCategoryName(String? name) {
    if (name == null || name.isEmpty) return '';
    final trimmed = name.trim();
    if (isArabic) {
      switch (trimmed) {
        case 'Food':
          return 'طعام';
        case 'Food & Groceries':
          return 'طعام وبقالة';
        case 'Transportation':
          return 'مواصلات';
        case 'Social Life':
          return 'حياة اجتماعية';
        case 'Social & Dining':
          return 'حياة اجتماعية ومطاعم';
        case 'Gym & Fitness':
          return 'رياضة ولياقة';
        case 'AI Subscription':
          return 'اشتراكات ذكاء اصطناعي';
        case 'Savings':
          return 'مدخرات';
        case 'Investments':
          return 'استثمارات';
        case 'Salary':
          return 'راتب';
        default:
          return name;
      }
    } else {
      switch (trimmed) {
        case 'طعام':
          return 'Food';
        case 'طعام وبقالة':
          return 'Food & Groceries';
        case 'مواصلات':
          return 'Transportation';
        case 'حياة اجتماعية':
          return 'Social Life';
        case 'حياة اجتماعية ومطاعم':
          return 'Social & Dining';
        case 'رياضة ولياقة':
          return 'Gym & Fitness';
        case 'اشتراكات ذكاء اصطناعي':
          return 'AI Subscription';
        case 'مدخرات':
          return 'Savings';
        case 'استثمارات':
          return 'Investments';
        case 'راتب':
          return 'Salary';
        default:
          return name;
      }
    }
  }

  String varianceVsLastCycle(String diff, bool increase) => isArabic
      ? (increase ? '+$diff مقارنة بالشهر السابق' : '-$diff مقارنة بالشهر السابق')
      : (increase ? '+$diff vs last cycle' : '-$diff vs last cycle');

  String savingsPercent(String pct, bool isPositive) => isArabic
      ? '$pct% مدخرات'
      : '${isPositive ? "+" : ""}$pct% savings';

  String cycleEndDayBadge(int day) => isArabic
      ? (day == 1
            ? 'النهاية: آخر الشهر'
            : 'النهاية: اليوم السابق للشهر القادم')
      : (day == 1 ? 'Ends: End of month' : 'Ends: Day before next cycle');
}

extension LocalizationContext on BuildContext {
  AppLocalizations get l10n =>
      AppLocalizations.of(this) ?? lookupAppLocalizations(const Locale('en'));
}
