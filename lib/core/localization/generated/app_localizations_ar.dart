// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'باي دايل';

  @override
  String get cancel => 'إلغاء';

  @override
  String get close => 'إغلاق';

  @override
  String get clearSearch => 'مسح البحث';

  @override
  String get showPassword => 'إظهار كلمة المرور';

  @override
  String get hidePassword => 'إخفاء كلمة المرور';

  @override
  String get save => 'حفظ';

  @override
  String get delete => 'حذف';

  @override
  String get edit => 'تعديل';

  @override
  String get update => 'تحديث';

  @override
  String get create => 'إنشاء';

  @override
  String get confirm => 'تأكيد';

  @override
  String get confirmAndContinue => 'تأكيد ومتابعة';

  @override
  String get undo => 'تراجع';

  @override
  String get dismiss => 'تجاهل';

  @override
  String get manage => 'إدارة';

  @override
  String get summary => 'الملخص';

  @override
  String get viewAll => 'عرض الكل';

  @override
  String get newLabel => 'جديد';

  @override
  String get reset => 'إعادة ضبط';

  @override
  String get recorded => 'المسجل';

  @override
  String get error => 'خطأ';

  @override
  String get somethingWentWrong => 'تعذر تحميل البيانات. حاول مرة أخرى.';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get today => 'اليوم';

  @override
  String get yesterday => 'أمس';

  @override
  String get uncategorized => 'غير مصنف';

  @override
  String get all => 'الكل';

  @override
  String get expenses => 'المصروفات';

  @override
  String get income => 'الدخل';

  @override
  String get expense => 'مصروف';

  @override
  String get cycleLabel => 'الشهر:';

  @override
  String get allCategories => 'كل الفئات';

  @override
  String get noCategoriesYet => 'لم يتم إنشاء فئات بعد.';

  @override
  String get noTransactionsYet => 'لا توجد عمليات مسجلة حتى الآن.';

  @override
  String get filterOptions => 'خيارات التصفية';

  @override
  String get closeSearch => 'إغلاق البحث';

  @override
  String get searchNotes => 'بحث في الملاحظات';

  @override
  String get dateRange => 'نطاق التاريخ';

  @override
  String get filtersCleared => 'تم مسح الفلاتر';

  @override
  String spentPrefix(String amt) {
    return 'المصروف: $amt';
  }

  @override
  String incomePrefix(String amt) {
    return 'الدخل: $amt';
  }

  @override
  String get navDashboard => 'الرئيسية';

  @override
  String get navTransactions => 'العمليات';

  @override
  String get navBudgets => 'إدارة';

  @override
  String get navInsights => 'التحليلات';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get welcomeTitle => 'مرحباً بك في باي دايل';

  @override
  String get welcomeSubtitle => 'اختر لغتك المفضلة للمتابعة';

  @override
  String get languageSelectInstruction =>
      'يمكنك تغيير اللغة في أي وقت من الإعدادات';

  @override
  String get setupCycleTitle => 'تحديد شهر الميزانية';

  @override
  String get setupCycleDescription =>
      'حدد يوم بداية ونهاية شهر ميزانيتك لبدء متابعة مصروفاتك.';

  @override
  String get calendarMonth => 'شهر تقويمي';

  @override
  String get calendarMonthSubtitle =>
      'تبدأ الميزانية من يوم 1 إلى آخر يوم في الشهر';

  @override
  String get customPaydayCycle => 'حسب يوم الراتب';

  @override
  String get customPaydayCycleSubtitle =>
      'يبدأ في يوم استلام راتبك ويستمر حتى اليوم السابق للراتب القادم';

  @override
  String get cycleStartDayLabel => 'يوم بداية الشهر';

  @override
  String cycleSummaryPreview(int day, int endDay) {
    return 'الشهر: من يوم $day حتى يوم $endDay من الشهر القادم';
  }

  @override
  String get currentBudgetCycle => 'الشهر الحالي';

  @override
  String get pastBudgetCycle => 'شهر سابق';

  @override
  String get previousCycleTooltip => 'الشهر السابق';

  @override
  String get nextCycleTooltip => 'الشهر القادم';

  @override
  String get cycleCompleted => 'مكتمل';

  @override
  String get avgDailySpend => 'المتوسط اليومي';

  @override
  String cycleDaysCount(int days) {
    return '$days يوم';
  }

  @override
  String get totalBudget => 'إجمالي الميزانية';

  @override
  String get spent => 'المصروف';

  @override
  String get remaining => 'المتبقي';

  @override
  String get remainingBudget => 'الميزانية المتبقية';

  @override
  String ofTotal(String total) {
    return 'من $total';
  }

  @override
  String get safeDailySpend => 'المصروف اليومي الآمن';

  @override
  String get safeDailySpendSubtitle =>
      'المعدل اليومي المناسب للالتزام بالميزانية';

  @override
  String overDailyPaceBadge(String amt) {
    return '⚠️ أعلى من المعدل (+$amt)';
  }

  @override
  String safeDailyPaceBadge(String amt) {
    return 'آمن: ~$amt/يوم';
  }

  @override
  String get onTrack => 'على المسار الصحيح';

  @override
  String get pacingFast => 'معدل صرف سريع';

  @override
  String get overBudget => 'فوق الميزانية';

  @override
  String get todaysSpending => 'مصروفات اليوم';

  @override
  String get cycleSpent => 'مصروف الشهر';

  @override
  String get overDailyPace => 'أعلى من المعدل اليومي';

  @override
  String safeLeft(String amt) {
    return 'المتبقي الآمن $amt';
  }

  @override
  String get noSpendingToday => 'لا توجد مصروفات اليوم حتى الآن';

  @override
  String get categoryBudgets => 'ميزانيات الفئات';

  @override
  String get recentTransactions => 'أحدث العمليات';

  @override
  String get quickPresets => 'الاختصارات السريعة';

  @override
  String addedPresetNotice(String title, String amount) {
    return 'تم تسجيل \"$title\" ($amount)';
  }

  @override
  String percentOfBudget(String pct) {
    return '$pct% من الميزانية';
  }

  @override
  String get noBudgetSetShort => 'لا توجد ميزانية';

  @override
  String get lifetimeSavingsVault => 'صندوق المدخرات';

  @override
  String get vaultAccumulatedBalance => 'إجمالي المتبقي المحفوظ عبر الشهور';

  @override
  String lastSweptNotice(String amount, String date) {
    return 'تم حفظ +$amount في $date';
  }

  @override
  String get cycleCloseoutTitle => 'أنهيت الشهر السابق بنجاح!';

  @override
  String cycleCloseoutMessage(String range, String surplus) {
    return 'أنهيت شهر ($range) بفائض $surplus! اضغط لنقله إلى صندوق المدخرات.';
  }

  @override
  String get sweepToVault => 'نقل لصندوق المدخرات';

  @override
  String sweptSuccess(String amount) {
    return 'تم نقل $amount إلى صندوق المدخرات!';
  }

  @override
  String get deposit => 'إيداع';

  @override
  String get withdraw => 'سحب';

  @override
  String get manageSavingsVault => 'إدارة صندوق المدخرات';

  @override
  String get depositDescription => 'إضافة مدخرات أو أموال خارجية إلى الصندوق';

  @override
  String get withdrawDescription => 'سحب أموال للطوارئ أو لمصروفات مخطط لها';

  @override
  String get cannotWithdrawOverdraft =>
      'لا يمكنك سحب مبلغ أكبر من رصيد الصندوق الحالي';

  @override
  String get autoBalancedBadge => 'موازنة تلقائية';

  @override
  String get savingsCategoryName => 'مدخرات';

  @override
  String get searchNotesHint => 'بحث في الملاحظات...';

  @override
  String get noTransactionsFound => 'لا توجد عمليات مسجلة لهذا الشهر.';

  @override
  String get addTransaction => 'إضافة عملية';

  @override
  String get editTransaction => 'تعديل العملية';

  @override
  String get amountLabel => 'المبلغ';

  @override
  String get amountHint => '0.00 أو معادلة مثل 50+20*2';

  @override
  String get mathPreview => 'الناتج:';

  @override
  String get categoryLabelRequired => 'الفئة (مطلوبة)';

  @override
  String get categoryLabelOptional => 'الفئة (اختيارية)';

  @override
  String get transactionDate => 'تاريخ العملية';

  @override
  String get noteOptional => 'ملاحظة (اختيارية)';

  @override
  String get noteHint => 'مثال: مشتريات البقالة الأسبوعية';

  @override
  String get updateTransactionButton => 'تحديث العملية';

  @override
  String get saveTransactionButton => 'حفظ العملية';

  @override
  String get newExpenseCategory => 'فئة مصروفات جديدة';

  @override
  String get newIncomeCategory => 'فئة دخل جديدة';

  @override
  String get nameRequired => 'الاسم مطلوب';

  @override
  String get enterValidAmount => 'أدخل مبلغاً صالحاً';

  @override
  String get amountCannotBeNegative => 'لا يمكن أن يكون المبلغ سالباً';

  @override
  String get enterValidAmountOrExpr =>
      'أدخل مبلغاً أو معادلة صحيحة (مثال: 45 + 30)';

  @override
  String get selectCategoryForExpense => 'اختر فئة لهذا المصروف';

  @override
  String deletedTransactionNotice(String name, String amount) {
    return 'تم حذف $name ($amount)';
  }

  @override
  String get budgetsAndInsights => 'الميزانيات والتقارير';

  @override
  String get tabCycleBudgets => 'ميزانية الشهر';

  @override
  String get tabCategories => 'إدارة الفئات';

  @override
  String get tabInsights => 'التحليلات';

  @override
  String get expenseEnvelopes => 'بنود المصروفات';

  @override
  String get incomeSources => 'مصادر الدخل';

  @override
  String defaultAllocationText(String amt) {
    return 'الافتراضي: $amt';
  }

  @override
  String expectedIncomeText(String amt) {
    return 'الافتراضي: $amt';
  }

  @override
  String get editEnvelope => 'تعديل البند';

  @override
  String get allSections => 'الكل';

  @override
  String get cashFlowTrendSection => 'الدخل والمصروفات';

  @override
  String get categoryDistributionSection => 'توزيع المصروفات';

  @override
  String get cycleOverCycleSection => 'مقارنة الشهور';

  @override
  String get budgetVsActualSection => 'الميزانية مقابل المصروف';

  @override
  String get budgetCycleLabel => 'شهر الميزانية:';

  @override
  String get editBudget => 'تعديل الميزانية';

  @override
  String editBudgetForCategory(String name) {
    return 'تعديل الميزانية: $name';
  }

  @override
  String get budgetedAmount => 'المبلغ المخصص للميزانية';

  @override
  String get updateDefaultAllocationForFuture =>
      'تحديث الميزانية الافتراضية للشهور القادمة أيضاً';

  @override
  String get cycleAppliesUpcomingNote =>
      'هذا المبلغ الجديد سينطبق على هذا الشهر وجميع الشهور القادمة.';

  @override
  String cycleAppliesCurrentOnlyNote(String label) {
    return 'هذا التغيير يؤثر فقط على هذا الشهر ($label). الشهور القادمة ستستخدم الميزانية الافتراضية.';
  }

  @override
  String get noExpenseCategoriesFound => 'لا توجد فئات مصروفات';

  @override
  String get createCategoriesToTrackDesc =>
      'أنشئ فئات لتتبع مصروفاتك مقابل الميزانيات الشهرية.';

  @override
  String get addAnotherCategory => 'إضافة فئة أخرى';

  @override
  String percentUsed(String pct) {
    return 'تم صرف $pct%';
  }

  @override
  String get noBudgetSet => 'لم تحدد ميزانية (المصروفات فوق الميزانية)';

  @override
  String get overspent => 'فوق الميزانية';

  @override
  String get nearLimit => 'قريب من الحد';

  @override
  String get addCategory => 'إضافة فئة';

  @override
  String get addExpenseCategory => 'إضافة فئة مصروفات';

  @override
  String get addIncomeCategory => 'إضافة فئة دخل';

  @override
  String get categoryNameLabel => 'اسم الفئة';

  @override
  String get expenseCategoryNameLabel => 'اسم فئة المصروفات';

  @override
  String get incomeCategoryNameLabel => 'اسم فئة الدخل';

  @override
  String get defaultBudgetDesc => 'الميزانية الشهرية الافتراضية للشهور القادمة';

  @override
  String get defaultIncomeDesc =>
      'يُعبّأ تلقائياً عند تسجيل هذا الدخل ولا يُضاف إلى رصيدك.';

  @override
  String get editingDefaultBudgetNote =>
      'تعديل الميزانية الافتراضية ينطبق على الشهور القادمة. لتعديل ميزانية هذا الشهر، استخدم تبويب ميزانية الشهر.';

  @override
  String editCategoryName(String name) {
    return 'تعديل \"$name\"';
  }

  @override
  String deleteCategoryName(String name) {
    return 'حذف \"$name\"؟';
  }

  @override
  String get deleteCategoryConfirmTitle => 'حذف هذه الفئة؟';

  @override
  String get deleteCategoryConfirmBody =>
      'هل أنت متأكد من حذف هذه الفئة؟\n\nالعمليات السابقة ستبقى مسجلة في سجلك مع الاحتفاظ باسم الفئة.';

  @override
  String get tabExpenseCategories => 'فئات المصروفات';

  @override
  String get tabIncomeCategories => 'فئات الدخل';

  @override
  String get noExpenseCategories => 'لا توجد فئات مصروفات';

  @override
  String get noIncomeCategories => 'لا توجد فئات دخل';

  @override
  String get noExpenseCategoriesDesc =>
      'أضف فئات لتخصيص الميزانيات وتتبع مصروفاتك.';

  @override
  String get noIncomeCategoriesDesc =>
      'أضف فئات الدخل لتتبع راتبك أو مكافآتك أو عملك الحر.';

  @override
  String get addFirstExpenseCategory => 'إضافة أول فئة مصروفات';

  @override
  String get addFirstIncomeCategory => 'إضافة أول فئة دخل';

  @override
  String defaultBudgetPrefix(String amt) {
    return 'الميزانية الافتراضية: $amt';
  }

  @override
  String expectedIncomePrefix(String amt) {
    return 'المبلغ الافتراضي: $amt';
  }

  @override
  String autoFilledFromCategory(String category) {
    return 'تمت التعبئة تلقائياً من $category · اضغط للتعديل';
  }

  @override
  String get incomeCategorySubtitle => 'فئة دخل';

  @override
  String get cycleSummaryTitle => 'ملخص الشهر';

  @override
  String get budgetCyclePeriod => 'فترة الميزانية';

  @override
  String get totalIncomeLabel => 'إجمالي الدخل';

  @override
  String get totalExpensesLabel => 'إجمالي المصروفات';

  @override
  String get totalBudgetedLabel => 'إجمالي الميزانية';

  @override
  String get plannedSavingsLabel => 'المدخرات المخططة';

  @override
  String get overspentCategoriesLabel => 'فئات فوق الميزانية';

  @override
  String get overspentShortLabel => 'فوق الميزانية';

  @override
  String get budgetBalanceAnalysis => 'تحليل رصيد الميزانية';

  @override
  String get positiveUnusedTotal => 'المتبقي في الفئات';

  @override
  String get positiveUnusedDesc => 'مجموع المتبقي في الفئات ضمن الميزانية';

  @override
  String get netRemainingTotalLabel => 'صافي المتبقي';

  @override
  String get netRemainingDesc => 'بعد خصم الزيادة في الفئات فوق الميزانية';

  @override
  String get perCategoryBreakdown => 'تفصيل الفئات';

  @override
  String get colCategory => 'الفئة';

  @override
  String get colBudget => 'الميزانية';

  @override
  String get colSpent => 'المصروف';

  @override
  String get colRemaining => 'المتبقي';

  @override
  String get quickTransactionPresets => 'الاختصارات السريعة';

  @override
  String get noPresetsCreatedYet => 'لا توجد اختصارات سريعة بعد';

  @override
  String get presetsDescription =>
      'أنشئ اختصارات سريعة بضغطة واحدة للمصروفات المتكررة كالمواصلات والقهوة أو للدخل كالراتب.';

  @override
  String get createFirstPreset => 'إضافة أول اختصار سريع';

  @override
  String get addPresetTooltip => 'إضافة اختصار سريع';

  @override
  String get newQuickPreset => 'اختصار سريع جديد';

  @override
  String get editQuickPreset => 'تعديل الاختصار السريع';

  @override
  String get presetTitleLabel => 'اسم الاختصار';

  @override
  String get presetTitleHint => 'مثال: قهوة الصباح، تذكرة المترو';

  @override
  String get noCategory => 'بدون فئة';

  @override
  String get defaultNoteOptional => 'ملاحظة افتراضية (اختيارية)';

  @override
  String get titleRequired => 'العنوان مطلوب';

  @override
  String get enterAmountGreaterThanZero => 'أدخل مبلغاً صالحاً أكبر من صفر';

  @override
  String deletedPresetNotice(String title) {
    return 'تم حذف الاختصار \"$title\"';
  }

  @override
  String get savingsGoalsTitle => 'أهداف الادخار';

  @override
  String get newGoal => 'هدف جديد';

  @override
  String get editGoal => 'تعديل الهدف';

  @override
  String get vaultTotal => 'إجمالي الصندوق';

  @override
  String get unassignedSavings => 'غير مخصص';

  @override
  String get unassignedHint => 'مدخرات لم تُخصص لهدف بعد.';

  @override
  String get addMoney => 'إضافة';

  @override
  String get takeOutMoney => 'سحب';

  @override
  String get moveMoney => 'نقل';

  @override
  String get goalsSectionHint =>
      'اسحب لترتيب الأهداف: يُملأ الأول أولاً عند إقفال الشهر.';

  @override
  String get achievedGoals => 'أهداف تحققت';

  @override
  String get noGoalsYet => 'حدّد هدف لمدخراتك';

  @override
  String get noGoalsDescription =>
      'أنشئ أهدافاً مثل العيد أو سيارة أو صندوق طوارئ. عند إقفال كل شهر، يذهب المتبقي إلى خططها الشهرية أولاً.';

  @override
  String get createFirstGoal => 'أنشئ أول هدف';

  @override
  String goalProgress(String saved, String target) {
    return '$saved من $target';
  }

  @override
  String get goalOnTrack => 'على المسار';

  @override
  String get goalBehind => 'متأخر';

  @override
  String get goalAchieved => 'تحقق';

  @override
  String goalNeedsPerCycle(String amount, String date) {
    return 'يحتاج $amount كل شهر للوصول بحلول $date';
  }

  @override
  String goalProjection(String date) {
    return 'بهذا المعدل: $date';
  }

  @override
  String get goalNoPaceYet => 'لم يُدخر شيء مؤخراً';

  @override
  String goalPlanLine(String amount) {
    return 'الخطة: $amount كل شهر';
  }

  @override
  String get goalNameLabel => 'اسم الهدف';

  @override
  String get goalNameHint => 'مثل: العيد، سيارة، صندوق طوارئ';

  @override
  String get goalTargetLabel => 'المبلغ المستهدف';

  @override
  String get goalTargetDateLabel => 'التاريخ المستهدف (اختياري)';

  @override
  String get noTargetDate => 'بدون تاريخ';

  @override
  String get clearDate => 'إزالة التاريخ';

  @override
  String get goalMonthlyPlanLabel => 'الخطة الشهرية (اختياري)';

  @override
  String get goalMonthlyPlanHelper =>
      'المبلغ الذي يأخذه هذا الهدف من متبقي كل شهر.';

  @override
  String goalSuggestPlan(String amount) {
    return 'استخدم $amount';
  }

  @override
  String get goalStartingAmountLabel => 'ابدأ بمبلغ من غير المخصص';

  @override
  String availableAmount(String amount) {
    return 'المتاح: $amount';
  }

  @override
  String get goalIconLabel => 'الأيقونة';

  @override
  String get targetMustBePositive => 'أدخل مبلغاً مستهدفاً أكبر من صفر';

  @override
  String get amountExceedsAvailable => 'المبلغ أكبر من المتاح';

  @override
  String addMoneyTo(String name) {
    return 'إضافة إلى \"$name\"';
  }

  @override
  String takeOutFrom(String name) {
    return 'سحب من \"$name\"';
  }

  @override
  String moveFrom(String name) {
    return 'نقل من \"$name\"';
  }

  @override
  String get moveToLabel => 'إلى';

  @override
  String get takeOutHint => 'سحب المدخرات لا يُحتسب مصروفاً في ميزانية الشهر.';

  @override
  String savedToNotice(String amount, String name) {
    return 'تمت إضافة $amount إلى \"$name\"';
  }

  @override
  String tookOutNotice(String amount, String name) {
    return 'تم سحب $amount من \"$name\"';
  }

  @override
  String movedNotice(String amount, String name) {
    return 'تم نقل $amount إلى \"$name\"';
  }

  @override
  String get undoNotPossible => 'لا يمكن التراجع: تم نقل هذا المبلغ أو صرفه.';

  @override
  String deleteGoalTitle(String name) {
    return 'حذف \"$name\"؟';
  }

  @override
  String deleteGoalBody(String amount) {
    return 'سيعود $amount إلى غير المخصص. سيبقى السجل.';
  }

  @override
  String goalDeletedNotice(String name) {
    return 'تم حذف \"$name\"';
  }

  @override
  String goalReachedTitle(String name) {
    return 'وصلت إلى \"$name\"!';
  }

  @override
  String goalReachedBody(String amount) {
    return 'ادخرت $amount. أحسنت!';
  }

  @override
  String get great => 'رائع';

  @override
  String get savingsHistory => 'السجل';

  @override
  String get noSavingsHistory => 'لا توجد حركات بعد.';

  @override
  String get sweepSplitTitle => 'توزيع المتبقي';

  @override
  String get editSplit => 'تعديل التوزيع';

  @override
  String get applySplit => 'تطبيق';

  @override
  String splitExceedsSurplus(String amount) {
    return 'المجموع أكبر من المتبقي ($amount)';
  }

  @override
  String get vaultCardSubtitleEmpty => 'اضغط لإضافة أهداف ادخار';

  @override
  String vaultCardGoalLine(String name, int percent) {
    return '$name · $percent٪';
  }

  @override
  String get billsTitle => 'المجدولة';

  @override
  String get addBill => 'إضافة مجدولة';

  @override
  String get newBill => 'معاملة مجدولة جديدة';

  @override
  String get editBill => 'تعديل المجدولة';

  @override
  String get noBillsYet => 'لا توجد معاملات مجدولة بعد';

  @override
  String get billsEmptyDescription =>
      'أضف الإيجار والاشتراكات وفواتير الهاتف والإنترنت أو راتبك. سيذكّرك باي دايل قبل موعد كل منها ويحجز مبلغها من المصروف اليومي الآمن.';

  @override
  String get addFirstBill => 'أضف أول معاملة مجدولة';

  @override
  String get monthlyBills => 'الفواتير شهرياً';

  @override
  String get dueThisCycle => 'متبقٍ هذا الشهر';

  @override
  String billsSetAsideNote(String amount) {
    return 'المصروف اليومي الآمن يحجز بالفعل $amount للفواتير المستحقة قبل نهاية الشهر.';
  }

  @override
  String get needsAttention => 'تحتاج إلى إجراء';

  @override
  String get allBills => 'كل المجدولة';

  @override
  String get billPaused => 'متوقفة';

  @override
  String get pauseBill => 'إيقاف مؤقت';

  @override
  String get resumeBill => 'استئناف';

  @override
  String nextDueOn(String date) {
    return 'التالي: $date';
  }

  @override
  String approxAmount(String amount) {
    return 'حوالي $amount';
  }

  @override
  String get billsDueSoon => 'مستحق قريباً';

  @override
  String get seeAllBills => 'كل المجدولة';

  @override
  String get markBillPaid => 'تم الدفع';

  @override
  String get markBillReceived => 'تم الاستلام';

  @override
  String get skipBill => 'تخطي';

  @override
  String billPaidNotice(String title) {
    return 'تم تسجيل \"$title\"';
  }

  @override
  String billSkippedNotice(String title) {
    return 'تم تخطي \"$title\" هذه المرة';
  }

  @override
  String billDeletedNotice(String title) {
    return 'تم حذف \"$title\"';
  }

  @override
  String deleteBillTitle(String title) {
    return 'حذف \"$title\"؟';
  }

  @override
  String get deleteBillBody => 'ستبقى المدفوعات المسجلة بالفعل في عملياتك.';

  @override
  String get billCategoryMissing =>
      'تم حذف فئة هذه الفاتورة. اختر فئة جديدة لتتمكن من دفعها.';

  @override
  String payBillTitle(String title) {
    return 'دفع \"$title\"';
  }

  @override
  String receiveBillTitle(String title) {
    return 'استلام \"$title\"';
  }

  @override
  String get billDueDateLabel => 'تاريخ الاستحقاق';

  @override
  String get billPaidOnLabel => 'تاريخ الدفع';

  @override
  String get billTitleLabel => 'الاسم';

  @override
  String get billTitleHint => 'مثل: الإيجار، نتفليكس، الراتب';

  @override
  String get variableAmountLabel => 'المبلغ يتغير كل مرة';

  @override
  String get variableAmountHint =>
      'ستدخل المبلغ عند الدفع. يُستخدم هذا المبلغ كتقدير حتى ذلك الحين.';

  @override
  String get repeatsLabel => 'التكرار';

  @override
  String get frequencyWeekly => 'أسبوعياً';

  @override
  String get frequencyMonthly => 'شهرياً';

  @override
  String get frequencyYearly => 'سنوياً';

  @override
  String get frequencyEveryCycle => 'كل شهر (يوم الراتب)';

  @override
  String get nextDueDateLabel => 'تاريخ الاستحقاق القادم';

  @override
  String everyCycleHint(int day) {
    return 'في يوم بداية شهر ميزانيتك (اليوم $day من كل شهر)';
  }

  @override
  String get reminderLabel => 'التذكير';

  @override
  String get billHistory => 'السجل';

  @override
  String get billNoHistory => 'لم يتم دفع أو تخطي أي موعد بعد.';

  @override
  String get billSkipped => 'تم التخطي';

  @override
  String billReminderTitle(String title) {
    return 'قادم: $title';
  }

  @override
  String get reportsAndAnalysis => 'التقارير والتحليلات';

  @override
  String get reportCycleLabel => 'شهر التقرير:';

  @override
  String get tabCategoryReport => 'الفئات';

  @override
  String get tabBudgetVsActualReport => 'الميزانية والمصروف';

  @override
  String get tabCycleVsPrevReport => 'مقارنة بالشهر السابق';

  @override
  String get tabCashFlowTrend => 'الدخل والمصروفات';

  @override
  String get noExpensesRecordedInCycle => 'لا توجد مصروفات مسجلة في هذا الشهر.';

  @override
  String get totalCycleExpenses => 'إجمالي مصروفات الشهر';

  @override
  String get expenseBreakdown => 'تفصيل المصروفات';

  @override
  String get tapSliceToInspect => 'اضغط على قسم للتفاصيل';

  @override
  String get clearFilter => 'عرض الكل';

  @override
  String get allCycleExpensesTitle => 'مصروفات الشهر';

  @override
  String categoryTransactionsTitle(String categoryName) {
    return 'عمليات $categoryName';
  }

  @override
  String filteredByCategory(String categoryName) {
    return 'تصفية: $categoryName';
  }

  @override
  String pctOfTotalExpenses(String pct) {
    return '$pct% من إجمالي المصروفات';
  }

  @override
  String get totalActualSpent => 'إجمالي المصروف الفعلي';

  @override
  String overAmount(String amt) {
    return 'زيادة $amt';
  }

  @override
  String get limitReachedBadge => 'وصلت للحد 100%';

  @override
  String underAmount(String amt) {
    return '$amt متبقٍ';
  }

  @override
  String budgetPrefix(String amt) {
    return 'الميزانية: $amt';
  }

  @override
  String actualPrefix(String amt) {
    return 'المصروف: $amt';
  }

  @override
  String get totalSpendingVariance => 'الفرق في المصروفات';

  @override
  String get identical => 'متطابق';

  @override
  String get spendIncreased => 'زادت المصروفات';

  @override
  String get spendDecreased => 'قلّت المصروفات';

  @override
  String differenceVsLastCycle(String diff) {
    return '$diff مقارنة بالشهر السابق';
  }

  @override
  String comparingCyclesText(String c1, String c2) {
    return 'المقارنة: $c1 مقابل $c2';
  }

  @override
  String get spendingIncreasedDesc =>
      'صرفت أكثر هذا الشهر مقارنة بالشهر السابق.';

  @override
  String get spendingDecreasedDesc =>
      'ممتاز! قلّلت مصروفاتك ووفّرت أكثر هذا الشهر.';

  @override
  String get spendingMatchesDesc => 'المصروفات مطابقة تماماً للشهر السابق.';

  @override
  String get cycleComparisonTitle => 'مقارنة بالشهر السابق';

  @override
  String get freshInstallNotice =>
      'أكمل شهرك الحالي لتفعيل المقارنات الدقيقة وتحليلات الأداء المالي.';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get sectionLanguage => 'اللغة';

  @override
  String get currentLanguageLabel => 'لغة التطبيق';

  @override
  String get sectionAppearance => 'المظهر';

  @override
  String get themeModeLabel => 'المظهر';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get themeSystem => 'تلقائي';

  @override
  String get sectionCurrency => 'العملة';

  @override
  String get primaryCurrencyLabel => 'العملة الأساسية';

  @override
  String get primaryCurrencySubtitle =>
      'تظهر في بطاقات الملخص فقط لإبقاء القوائم نظيفة';

  @override
  String get sectionSecurity => 'الأمان';

  @override
  String get pinLock => 'قفل برمز PIN';

  @override
  String get pinLockSubtitle => 'حماية التطبيق عند المغادرة';

  @override
  String get biometricLock => 'بصمة الإصبع / الوجه';

  @override
  String get changePin => 'تغيير رمز PIN';

  @override
  String get disablePin => 'تعطيل رمز PIN';

  @override
  String get pinEnabledSuccess => 'تم تفعيل قفل PIN بنجاح!';

  @override
  String get pinDisabledSuccess => 'تم تعطيل قفل PIN.';

  @override
  String get settingsBudgetMoneyTitle => 'الشهر والعملة';

  @override
  String get settingsLanguageAppearanceTitle => 'اللغة والمظهر';

  @override
  String get settingsPrivacySecurityTitle => 'الخصوصية والأمان';

  @override
  String get settingsRemindersTitle => 'التذكيرات';

  @override
  String get aboutTitle => 'عن باي دايل';

  @override
  String versionLabel(String version) {
    return 'الإصدار $version';
  }

  @override
  String get aboutTagline => 'إدارة ميزانية خاصة دون إنترنت';

  @override
  String get aboutPrivacyTitle => 'خصوصيتك';

  @override
  String get aboutPrivacyOffline =>
      'تبقى جميع بياناتك على هذا الهاتف. لا يملك باي دايل صلاحية الاتصال بالإنترنت.';

  @override
  String get aboutPrivacyNoTracking =>
      'لا حسابات ولا إعلانات ولا تحليلات ولا تتبع.';

  @override
  String get aboutPrivacyBackups =>
      'لا تغادر بياناتك الهاتف إلا عندما تصدّر نسخة احتياطية أو ملفاً بنفسك.';

  @override
  String get aboutLicense => 'مرخّص بموجب رخصة أباتشي 2.0';

  @override
  String get settingsBackupExportTitle => 'النسخ الاحتياطي والتصدير';

  @override
  String get backupNudgeTitle => 'احتفظ بنسخة من بياناتك';

  @override
  String get backupNudgeBody =>
      'بياناتك محفوظة على هذا الهاتف فقط. احتفظ بنسخة احتياطية تحسباً لفقدانه أو إعادة ضبطه.';

  @override
  String get backupNudgeAction => 'نسخ احتياطي';

  @override
  String get statusOn => 'مفعّل';

  @override
  String get statusOff => 'متوقف';

  @override
  String settingsCycleSummary(int day) {
    return 'يبدأ الشهر يوم $day';
  }

  @override
  String get pinOnSummary => 'قفل PIN مفعّل';

  @override
  String get pinOffSummary => 'بدون قفل PIN';

  @override
  String get biometricOnSummary => 'البصمة / الوجه';

  @override
  String reminderSummary(String time) {
    return 'يومياً الساعة $time';
  }

  @override
  String get sectionBudgetCycle => 'شهر الميزانية';

  @override
  String get cycleStartDay => 'يوم بداية الشهر';

  @override
  String get sectionNotifications => 'الإشعارات والتذكيرات';

  @override
  String get dailyEveningReminder => 'التذكير المسائي اليومي';

  @override
  String scheduledForTime(String time) {
    return 'مجدول يومياً في $time';
  }

  @override
  String get remindMeToLogDaily => 'تذكيري بتسجيل المصروفات اليومية';

  @override
  String get reminderTime => 'وقت التذكير';

  @override
  String get notificationPermissionDenied => 'لم يتم منح إذن الإشعارات.';

  @override
  String get sectionDataManagement => 'إدارة البيانات';

  @override
  String get exportTransactionsCsv => 'تصدير كل العمليات (CSV)';

  @override
  String get exportCycleSummaryCsv => 'تصدير ملخص الشهر (CSV)';

  @override
  String get backupAndRestore => 'النسخ الاحتياطي والاستعادة';

  @override
  String get createBackup => 'إنشاء نسخة احتياطية';

  @override
  String get restoreBackup => 'استعادة من نسخة احتياطية';

  @override
  String get protectBackupTitle => 'حماية النسخة بكلمة مرور';

  @override
  String get protectBackupSubtitle =>
      'موصى به. بدون كلمة مرور يمكن لأي شخص يحصل على الملف قراءة بياناتك المالية.';

  @override
  String get backupPasswordLabel => 'كلمة المرور';

  @override
  String get backupPasswordConfirmLabel => 'تأكيد كلمة المرور';

  @override
  String backupPasswordTooShort(int min) {
    return 'استخدم $min أحرف على الأقل';
  }

  @override
  String get backupPasswordsDoNotMatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get backupPasswordForgetWarning =>
      'إذا نسيت كلمة المرور فلن يمكن استعادة هذه النسخة.';

  @override
  String get backupUnprotectedWarning =>
      'ستكون هذه النسخة مقروءة لأي شخص يحصل على الملف.';

  @override
  String get exportBackupAction => 'تصدير';

  @override
  String get encryptedBackupTitle => 'نسخة احتياطية محمية';

  @override
  String get encryptedBackupBody =>
      'أدخل كلمة المرور التي استخدمتها عند إنشاء هذه النسخة.';

  @override
  String get wrongBackupPassword => 'كلمة مرور خاطئة أو أن الملف تالف.';

  @override
  String get unlockBackupAction => 'فتح';

  @override
  String get restoreBackupDialogTitle => 'استعادة النسخة الاحتياطية؟';

  @override
  String get incomeUpper => 'الدخل';

  @override
  String get noTransactionsPreviousCycle =>
      'الشهر السابق ليس به عمليات مسجلة حتى الآن. ستظهر المقارنات مع استمرارك في التسجيل عبر الشهور.';

  @override
  String get expensesLabel => 'المصروفات';

  @override
  String get incomeLabel => 'الدخل';

  @override
  String get netSavingsLabel => 'صافي المدخرات';

  @override
  String prevPrefix(String val) {
    return 'السابق: $val';
  }

  @override
  String currentPrefix(String val) {
    return 'الحالي: $val';
  }

  @override
  String previousPrefix(String val) {
    return 'السابق: $val';
  }

  @override
  String get categoryVarianceTitle => 'الفروقات حسب الفئات';

  @override
  String get noCategorySpendingEither =>
      'لم يتم تسجيل أي مصروفات للفئات في أي من الشهرين.';

  @override
  String get noCyclesRecordedYet => 'لا توجد شهور ميزانية مسجلة حتى الآن.';

  @override
  String get newBadge => 'جديد';

  @override
  String get sameBadge => 'مطابق';

  @override
  String get noDataAvailable => 'لا توجد بيانات متاحة للشهور.';

  @override
  String get netCashFlow => 'صافي الشهر';

  @override
  String get cycleStartDayDialogTitle => 'يوم بداية الشهر';

  @override
  String get cycleStartDayDialogDesc =>
      'اختر اليوم من الشهر الذي ينزل فيه راتبك أو يبدأ فيه شهر ميزانيتك.';

  @override
  String get firstCalendarMonth => 'الأول (شهر تقويمي)';

  @override
  String get twentyFifthPayday => '25 (موعد الراتب الافتراضي)';

  @override
  String get customStartDayHeader => 'يوم بداية مخصص (1 - 31)';

  @override
  String get cyclePreviewHeader => 'معاينة الشهر:';

  @override
  String get dayOnePreviewDesc => 'يمتد من اليوم الأول حتى آخر يوم في كل شهر.';

  @override
  String dayLatePreviewDesc(int day) {
    return 'يمتد من يوم $day حتى اليوم السابق للشهر القادم. الشهور الأقصر تنتقل لآخر يوم تلقائياً.';
  }

  @override
  String dayNormalPreviewDesc(int day, int endDay) {
    return 'يمتد من يوم $day حتى يوم $endDay من الشهر القادم.';
  }

  @override
  String cycleStartDayUpdatedToast(int day) {
    return 'تم تحديث يوم بداية الشهر إلى يوم $day.';
  }

  @override
  String dayLabel(int day) {
    return 'يوم $day';
  }

  @override
  String get calendarMonthSubtitleSettings =>
      'يوم 1 • شهر تقويمي (من 1 إلى نهاية الشهر)';

  @override
  String get paydaySubtitleSettings => 'يوم 25 • حسب يوم الراتب (من 25 إلى 24)';

  @override
  String customDaySubtitleSettings(int day, int endDay) {
    return 'يوم $day (من $day إلى $endDay من الشهر القادم)';
  }

  @override
  String get groceriesGymHint => 'مثال: بقالة، نادي، قهوة';

  @override
  String get salaryFreelanceHint => 'مثال: راتب، عمل حر';

  @override
  String get tapToRecordInstantly => 'اضغط للتسجيل الفوري';

  @override
  String get groceriesHint => 'مثال: بقالة';

  @override
  String get dailyCommuteHint => 'مثال: المواصلات اليومية';

  @override
  String get healthPharmacyHint => 'مثال: صحة وصيدلية';

  @override
  String get freelanceDesignHint => 'مثال: تصميم حر';

  @override
  String failedToCreate(String e) {
    return 'فشل الإنشاء: $e';
  }

  @override
  String failedToSave(String e) {
    return 'فشل الحفظ: $e';
  }

  @override
  String failedToUpdate(String e) {
    return 'فشل التحديث: $e';
  }

  @override
  String failedToDelete(String e) {
    return 'فشل الحذف: $e';
  }

  @override
  String exportFailed(String e) {
    return 'فشل التصدير: $e';
  }

  @override
  String backupFailed(String e) {
    return 'فشلت النسخة الاحتياطية: $e';
  }

  @override
  String restoreFailed(String e) {
    return 'فشلت الاستعادة: $e';
  }

  @override
  String failedToAddPreset(String e) {
    return 'فشل تسجيل الاختصار السريع: $e';
  }

  @override
  String errorSavingTransaction(String e) {
    return 'فشل حفظ العملية: $e';
  }

  @override
  String get newBudgetCycleNotificationTitle => 'بدأ شهر ميزانية جديد';

  @override
  String get newBudgetCycleNotificationBody =>
      'بدأ شهر ميزانيتك الجديد اليوم! راجع ميزانية فئاتك.';

  @override
  String get eveningCheckinNotificationTitle =>
      'تسجيل مصاريف المساء مع باي دايل 🌙';

  @override
  String get eveningCheckinNotificationBody =>
      'هل صرفت أي شيء اليوم؟ اضغط لتسجيل مصروفاتك.';

  @override
  String get budgetExceededNotificationTitle => 'فوق الميزانية!';

  @override
  String budgetExceededNotificationBody(String cat, String amt) {
    return 'ميزانية $cat فوق الحد بمقدار $amt.';
  }

  @override
  String get budgetLimitReachedNotificationTitle => 'وصلت لحد الميزانية!';

  @override
  String budgetLimitReachedNotificationBody(String cat) {
    return 'وصلت لـ 100% من ميزانية $cat.';
  }

  @override
  String get budgetWarningNotificationTitle => 'تحذير الميزانية (80%)';

  @override
  String budgetWarningNotificationBody(String cat, String pct) {
    return 'وصلت فئة $cat إلى $pct% من ميزانيتها.';
  }

  @override
  String get setUpYourCategories => 'إعداد الفئات الخاصة بك';

  @override
  String get onboardingCategoryDescription =>
      'اختر فئات مصروفاتك ومبالغ ميزانياتها الافتراضية الثابتة.';

  @override
  String get addCustomCategory => 'إضافة فئة مخصصة';

  @override
  String get startBudgeting => 'ابدأ تتبع الميزانية';

  @override
  String get selectAtLeastOneCategory => 'اختر فئة واحدة على الأقل للمتابعة.';

  @override
  String defaultBudgetForCategory(String name) {
    return 'الميزانية الافتراضية لـ $name';
  }

  @override
  String get nameIsRequired => 'الاسم مطلوب';

  @override
  String get enterValidBudgetAmount => 'أدخل مبلغ ميزانية صالح';

  @override
  String get budgetCannotBeNegative => 'لا يمكن أن تكون الميزانية سالبة';

  @override
  String get failedToCompleteSetupMsg => 'فشل إكمال الإعداد';

  @override
  String get utilitiesHint => 'مثال: فواتير وخدمات';

  @override
  String get add => 'إضافة';

  @override
  String get budget => 'الميزانية';

  @override
  String get nearLimitSheetTitle => 'فئات قريبة من حد الميزانية (≥ 80%)';

  @override
  String get tapToViewDetails => 'اضغط للتفاصيل • اسحب للإخفاء';

  @override
  String get viewTransactions => 'عرض العمليات';

  @override
  String get dismissAlert => 'إخفاء التنبيه';

  @override
  String andMoreCount(int count) {
    return '+$count أخرى';
  }

  @override
  String get paydayForecastTitle => 'توقعات آخر الشهر';

  @override
  String forecastOnTrackHeadline(String amount) {
    return 'بالمعدل الحالي، سيتبقى معك $amount قبل نهاية الشهر.';
  }

  @override
  String forecastShortfallNoDaysHeadline(String amount) {
    return 'بالمعدل الحالي، ستكون فوق الميزانية بـ $amount مع نهاية الشهر.';
  }

  @override
  String forecastDailyCapTip(String amount) {
    return 'حاول الالتزام بـ $amount/يوم للبقاء ضمن الميزانية';
  }

  @override
  String forecastCurrentPaceLabel(String amount) {
    return 'معدلك اليومي: $amount/يوم';
  }

  @override
  String get forecastBurningFastHeader => 'فئات تُصرف بسرعة';

  @override
  String forecastCategoryCapSuggestion(String amount) {
    return 'الحد المقترح: $amount/يوم';
  }

  @override
  String get smartInsightsTitle => 'ملاحظات ذكية';

  @override
  String nudgeRecurringBillBody(
    String title,
    String amount,
    int dayOfMonth,
    int cycleCount,
  ) {
    return 'دفعت \"$title\" (~$amount) قرب يوم $dayOfMonth في $cycleCount شهور — هل تريد تحويلها لفاتورة متكررة؟';
  }

  @override
  String get nudgeAddAsBill => 'إضافة كفاتورة';

  @override
  String nudgePresetBody(String title, String amount, int occurrences) {
    return 'سجلت \"$title\" ($amount) $occurrences مرات مؤخراً — احفظها كاختصار بضغطة واحدة؟';
  }

  @override
  String get nudgeSavePreset => 'حفظ كاختصار';

  @override
  String nudgePresetSaved(String title) {
    return 'تم حفظ \"$title\" في الاختصارات السريعة';
  }

  @override
  String nudgePaceAnomalyBody(
    String category,
    int percentAbove,
    int elapsedDays,
  ) {
    return 'مصروفاتك في \"$category\" أعلى بـ $percentAbove% من معتادك بحلول اليوم $elapsedDays من الشهر.';
  }

  @override
  String nudgeWeekendHabitBody(String category, int weekendPercent) {
    return '$weekendPercent% من مصروفات \"$category\" تكون في عطلة نهاية الأسبوع (الخميس–السبت).';
  }

  @override
  String get nudgeInspect => 'عرض التفاصيل';

  @override
  String get autoTuneBudgetsTitle => 'ضبط الميزانية تلقائياً';

  @override
  String autoTuneSubtitle(int cycles) {
    return 'بناءً على مصروفاتك الفعلية في آخر $cycles شهور مكتملة';
  }

  @override
  String get autoTuneNotEnoughHistoryTitle => 'تحتاج شهور أكثر';

  @override
  String get autoTuneNotEnoughHistoryBody =>
      'أكمل شهرين ميزانية على الأقل ليتمكن باي دايل من تحليل عاداتك واقتراح تعديلات دقيقة للميزانية.';

  @override
  String get autoTuneAlreadyBalancedTitle => 'ميزانيتك متوازنة بالفعل!';

  @override
  String autoTuneAlreadyBalancedBody(int cycles) {
    return 'ميزانيتك الحالية متوافقة مع مصروفاتك المعتادة خلال آخر $cycles شهور.';
  }

  @override
  String get autoTuneSwapsHeader => 'تحويلات مقترحة بدون زيادة الإجمالي';

  @override
  String autoTuneSwapLine(String amount, String fromCat, String toCat) {
    return 'انقل $amount من \"$fromCat\" إلى \"$toCat\"';
  }

  @override
  String get autoTuneReviewHeader => 'مراجعة التعديلات';

  @override
  String autoTuneReasonOver(String median, int over, int total) {
    return 'المعتاد: $median · فوق الميزانية في $over من $total شهور';
  }

  @override
  String autoTuneReasonUnder(String median, int under, int total) {
    return 'المعتاد: $median · متبقي في $under من $total شهور';
  }

  @override
  String autoTuneReasonTypical(String median) {
    return 'المصروف المعتاد: $median';
  }

  @override
  String get autoTuneUpdateDefaults => 'تطبيق التعديل على الشهور القادمة أيضاً';

  @override
  String get autoTuneNetBalanced => 'صافي التغيير: ٠ (متوازن تماماً)';

  @override
  String autoTuneNetDelta(String signedAmount) {
    return 'صافي التغيير في الميزانيات: $signedAmount';
  }

  @override
  String get autoTuneReviewAction => 'مراجعة';

  @override
  String get filtersSheetTitle => 'تصفية العمليات';

  @override
  String get filterTypeSection => 'النوع';

  @override
  String get filterCategorySection => 'الفئة';

  @override
  String get filterDateSection => 'الفترة';

  @override
  String get filterSortSection => 'الترتيب';

  @override
  String get datePresetFullCycle => 'الشهر كامل';

  @override
  String get datePresetLast7Days => 'آخر ٧ أيام';

  @override
  String get datePresetCustom => 'تاريخ مخصص…';

  @override
  String get sortNewest => 'الأحدث';

  @override
  String get sortOldest => 'الأقدم';

  @override
  String get sortHighestAmount => 'الأعلى مبلغاً';

  @override
  String get sortLowestAmount => 'الأقل مبلغاً';

  @override
  String get clearAllFilters => 'مسح الكل';

  @override
  String get noMatchingTransactionsHint =>
      'جرّب تعديل البحث أو إزالة بعض الفلاتر';

  @override
  String get biometricUnlockReason => 'المصادقة لإلغاء قفل باي دايل';

  @override
  String get savingsAutoAbsorbHint =>
      'تستوعب المدخرات تلقائياً الدخل غير المخصص للشهر (إجمالي الدخل ناقص ميزانيات الفئات الأخرى).';

  @override
  String get pinProtectedSubtitle => 'التطبيق محمي برمز PIN مكون من 4 أرقام';

  @override
  String get biometricsUnsupportedNotice =>
      'المصادقة البيومترية غير مدعومة أو غير مفعلة على هذا الجهاز.';

  @override
  String get biometricEnableReason => 'تأكيد البصمة لتمكين الفتح السريع';

  @override
  String vaultLastSweptLabel(String formattedAmount) {
    return 'تم حفظ +$formattedAmount مؤخراً';
  }

  @override
  String get cycleClosedSurplusHeader => 'إقفال الشهر — المتبقي غير المصروف';

  @override
  String cycleClosedSurplusHeadline(String formattedAmount) {
    return 'وفّرت $formattedAmount من الشهر السابق!';
  }

  @override
  String get cycleClosedSurplusBody =>
      'انقل هذا المتبقي إلى صندوق المدخرات لحفظ تقدمك المالي.';

  @override
  String get calendarMonthStartBadge => 'البداية: 1';

  @override
  String get calendarMonthEndBadge => 'النهاية: آخر يوم';

  @override
  String get selectCycleStartDayHeader => 'حدد يوم بداية الشهر (1 - 31)';

  @override
  String cycleStartDayBadge(int day, String ordinal) {
    return 'البداية: يوم $day';
  }

  @override
  String get activeCycleRangeLabel => 'فترة الشهر الحالي:';

  @override
  String get selectCycleOptionHint =>
      'اختر أحد الخيارات أعلاه لتحديد شهر ميزانيتك.';

  @override
  String get cycleSetupSettingsNote =>
      'يمكنك دائماً تعديل يوم بداية ونهاية الشهر لاحقاً من الإعدادات.';

  @override
  String get preparingBackupNotice =>
      'جارٍ تجهيز النسخة الاحتياطية لباي دايل...';

  @override
  String backupReadyNotice(String fileName) {
    return 'النسخة الاحتياطية جاهزة: $fileName';
  }

  @override
  String get backupSnapshotCreatedOn => 'تاريخ إنشاء النسخة الاحتياطية:';

  @override
  String get restoreDataButton => 'استعادة البيانات';

  @override
  String get createBackupSubtitle =>
      'حفظ نسخة كاملة من بياناتك (.json) محلياً أو على السحابة';

  @override
  String get restoreBackupSubtitle =>
      'استعادة العمليات والميزانيات والفئات والاختصارات السريعة';

  @override
  String get exportTransactionsCsvSubtitle => 'تنزيل سجل كل العمليات بصيغة CSV';

  @override
  String get exportCycleSummaryCsvSubtitle =>
      'تفاصيل ميزانيات الفئات وصافي الرصيد للشهر الحالي';

  @override
  String get pickDateShort => 'تاريخ آخر';

  @override
  String envelopeRemainingShort(String amount) {
    return 'المتبقي $amount';
  }

  @override
  String envelopeOverByShort(String amount) {
    return 'زيادة $amount';
  }

  @override
  String get selectCycleTitle => 'اختر شهر الميزانية';

  @override
  String get currentCycleBadge => 'الحالي';

  @override
  String get pinBackspaceTooltip => 'مسح رقم';

  @override
  String get pinBiometricTooltip => 'الفتح بالبصمة';

  @override
  String onboardingStepLabel(int step, int total) {
    return 'الخطوة $step من $total';
  }

  @override
  String get englishLanguage => 'English';

  @override
  String get arabicLanguage => 'عربي';

  @override
  String expensesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مصروف',
      few: '$count مصروفات',
      two: 'مصروفان',
      one: 'مصروف واحد',
      zero: 'لا توجد مصروفات',
    );
    return '$_temp0';
  }

  @override
  String categoriesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فئة',
      few: '$count فئات',
      two: 'فئتان',
      one: 'فئة واحدة',
    );
    return '$_temp0';
  }

  @override
  String overspentAlert(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فئة وصلت أو عدّت الميزانية! راجع ميزانياتك.',
      few: '$count فئات وصلت أو عدّت الميزانية! راجع ميزانياتك.',
      two: 'فئتان وصلتا أو عدّتا الميزانية! راجع ميزانياتك.',
      one: 'فئة واحدة وصلت أو عدّت الميزانية! راجع ميزانياتك.',
    );
    return '$_temp0';
  }

  @override
  String nearLimitAlert(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فئة قريبة من حد الميزانية (≥ 80%).',
      few: '$count فئات قريبة من حد الميزانية (≥ 80%).',
      two: 'فئتان قريبتان من حد الميزانية (≥ 80%).',
      one: 'فئة واحدة قريبة من حد الميزانية (≥ 80%).',
    );
    return '$_temp0';
  }

  @override
  String daysRemaining(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days يومًا متبقيًا',
      few: '$days أيام متبقية',
      two: 'يومان متبقيان',
      one: 'يوم واحد متبقٍ',
    );
    return '$_temp0';
  }

  @override
  String daysLeftLabel(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'أيام متبقية',
      one: 'يوم متبقٍ',
    );
    return '$_temp0';
  }

  @override
  String forecastShortfallHeadline(String amount, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other:
          'بالمعدل الحالي، ستكون فوق الميزانية بـ $amount — وقد ينفد الرصيد قبل النهاية بـ $days يوماً.',
      few:
          'بالمعدل الحالي، ستكون فوق الميزانية بـ $amount — وقد ينفد الرصيد قبل النهاية بـ $days أيام.',
      two:
          'بالمعدل الحالي، ستكون فوق الميزانية بـ $amount — وقد ينفد الرصيد قبل النهاية بـ يومين.',
      one:
          'بالمعدل الحالي، ستكون فوق الميزانية بـ $amount — وقد ينفد الرصيد قبل النهاية بـ 1 يوم.',
    );
    return '$_temp0';
  }

  @override
  String forecastCategoryEarlyWarning(String category, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$category قد تنفد قبل النهاية بـ $days يوماً',
      few: '$category قد تنفد قبل النهاية بـ $days أيام',
      two: '$category قد تنفد قبل النهاية بـ يومين',
      one: '$category قد تنفد قبل النهاية بـ 1 يوم',
    );
    return '$_temp0';
  }

  @override
  String autoTuneApplyButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تطبيق $count تعديل',
      few: 'تطبيق $count تعديلات',
      two: 'تطبيق تعديلين',
      one: 'تطبيق تعديل واحد',
    );
    return '$_temp0';
  }

  @override
  String autoTuneAppliedSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم تحديث $count فئة في الميزانية',
      few: 'تم تحديث $count فئات في الميزانية',
      two: 'تم تحديث فئتين في الميزانية',
      one: 'تم تحديث فئة واحدة في الميزانية',
    );
    return '$_temp0';
  }

  @override
  String autoTuneBannerText(int count, int cycles) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تعديل مقترح لميزانيتك بناءً على آخر $cycles شهور',
      few: '$count تعديلات مقترحة لميزانيتك بناءً على آخر $cycles شهور',
      two: 'تعديلان مقترحان لميزانيتك بناءً على آخر $cycles شهور',
      one: 'تعديل واحد مقترح لميزانيتك بناءً على آخر $cycles شهور',
    );
    return '$_temp0';
  }

  @override
  String matchingTransactionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عملية',
      few: '$count عمليات',
      two: 'عمليتين',
      one: 'عملية واحدة',
    );
    return '$_temp0';
  }

  @override
  String showMatchingTransactions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'عرض $count عملية',
      few: 'عرض $count عمليات',
      two: 'عرض عمليتين',
      one: 'عرض عملية واحدة',
      zero: 'لا توجد عمليات مطابقة',
    );
    return '$_temp0';
  }

  @override
  String get keepSafetyCopy => 'الاحتفاظ بنسخة أمان';

  @override
  String get keepSafetyCopySubtitle =>
      'حفظ بياناتك الحالية أولاً حتى يمكنك التراجع عن الاستعادة';

  @override
  String get undoRestoreTitle => 'التراجع عن آخر استعادة';

  @override
  String get undoRestoreDialogTitle => 'التراجع عن آخر استعادة؟';

  @override
  String get undoRestoreAction => 'تراجع';

  @override
  String get undoRestoreDone =>
      'تم التراجع عن الاستعادة. عادت بياناتك السابقة.';

  @override
  String get preservePin => 'الحفاظ على رمز PIN الحالي';

  @override
  String get preservePinSubtitle => 'الاحتفاظ برمز PIN المفعل حالياً';

  @override
  String get enterAppPin => 'أدخل رمز PIN';

  @override
  String get setAppPin => 'تعيين رمز PIN من 4 أرقام';

  @override
  String get confirmAppPin => 'تأكيد رمز PIN';

  @override
  String get unlockFinancesSubtitle => 'افتح حسابك المالي في باي دايل';

  @override
  String get choosePinSubtitle => 'اختر رمزاً من 4 أرقام لحماية تطبيقك';

  @override
  String get reenterPinSubtitle => 'أعد إدخال رمز PIN المكون من 4 أرقام';

  @override
  String get pinsDoNotMatch => 'الرمزان غير متطابقين. حاول ثانية.';

  @override
  String restoreCompleted(int txCount, int catCount) {
    return 'تمت الاستعادة بنجاح! تم استرجاع $txCount عملية و $catCount فئة.';
  }

  @override
  String previousCycleShorter(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other:
          'كان الشهر السابق $days يوماً فقط، لذا الأرقام غير قابلة للمقارنة مباشرة.',
      few:
          'كان الشهر السابق $days أيام فقط، لذا الأرقام غير قابلة للمقارنة مباشرة.',
    );
    return '$_temp0';
  }

  @override
  String undoRestoreSubtitle(String date) {
    return 'إرجاع بياناتك كما كانت قبل الاستعادة في $date';
  }

  @override
  String undoRestoreDialogBody(String date) {
    return 'ستعود بياناتك كما كانت قبل الاستعادة في $date، بما في ذلك رمز PIN. سيُحذف كل ما أُضيف بعد تلك الاستعادة.';
  }

  @override
  String undoRestoreFailed(String e) {
    return 'تعذّر التراجع عن الاستعادة: $e';
  }

  @override
  String incorrectPinNotice(int remaining) {
    String _temp0 = intl.Intl.pluralLogic(
      remaining,
      locale: localeName,
      other: 'رمز خاطئ. تبقى لك $remaining محاولة.',
      few: 'رمز خاطئ. تبقى لك $remaining محاولات.',
      two: 'رمز خاطئ. تبقى لك محاولتان.',
      one: 'رمز خاطئ. تبقى لك محاولة واحدة.',
    );
    return '$_temp0';
  }

  @override
  String get accountsTitle => 'الحسابات والمحافظ';

  @override
  String get addAccount => 'إضافة حساب';

  @override
  String get editAccount => 'تعديل الحساب';

  @override
  String get accountNameLabel => 'اسم الحساب';

  @override
  String get accountTypeLabel => 'نوع الحساب';

  @override
  String get accountTypeCash => 'نقدي';

  @override
  String get accountTypeBank => 'حساب بنكي';

  @override
  String get accountTypeCard => 'بطاقة';

  @override
  String get accountTypeWallet => 'محفظة إلكترونية';

  @override
  String get openingBalanceLabel => 'الرصيد الافتتاحي';

  @override
  String get transferBetweenAccounts => 'تحويل بين الحسابات';

  @override
  String get fromAccountLabel => 'من حساب';

  @override
  String get toAccountLabel => 'إلى حساب';

  @override
  String get recentTransfers => 'أحدث التحويلات';

  @override
  String get noAccountsYet => 'لا توجد حسابات بعد';

  @override
  String get noAccountsDesc =>
      'تابع أرصدتك عبر النقد والبطاقات البنكية والمحافظ مثل إنستا باي وفودافون كاش.';

  @override
  String get transferRecordedNotice => 'تم تسجيل التحويل';

  @override
  String get sameAccountTransferError => 'اختر حسابين مختلفين';

  @override
  String get differentCurrencyTransferError =>
      'التحويل يتطلب حسابين بنفس العملة';

  @override
  String get accountLabel => 'الحساب';

  @override
  String get noneAccountOption => 'بدون';

  @override
  String get totalAccountsBalance => 'إجمالي الأرصدة';

  @override
  String get archiveAccount => 'أرشفة';

  @override
  String get currencyLabel => 'العملة';

  @override
  String get enterAccountName => 'يرجى إدخال اسم الحساب';

  @override
  String get manageToolBills => 'المجدولة';

  @override
  String get manageToolGoals => 'الأهداف';

  @override
  String get manageToolAccounts => 'الحسابات';

  @override
  String get manageToolPresets => 'الاختصارات';

  @override
  String get guideSkip => 'تخطي';

  @override
  String get guideNext => 'التالي';

  @override
  String get guideBack => 'السابق';

  @override
  String get guideGetStarted => 'ابدأ الآن';

  @override
  String get guideDone => 'تم';

  @override
  String guideStepCounter(int current, int total) {
    return '$current من $total';
  }

  @override
  String get guideSlide1Title => 'تتبّع مصروفاتك حسب دورتك المالية';

  @override
  String get guideSlide1Body =>
      'ينظّم باي دايل ميزانيتك حول يوم البداية الذي اخترته ويحسب لك الحد اليومي الآمن للإنفاق تلقائياً.';

  @override
  String get guideSlide1Point1 => 'تابع المتبقي والحد اليومي من الرئيسية';

  @override
  String get guideSlide1Point2 => 'تنقّل بين الدورات السابقة والحالية بسهولة';

  @override
  String get guideSlide2Title => 'سجّل معاملاتك في ثوانٍ';

  @override
  String get guideSlide2Body =>
      'اضغط + لتسجيل المصروفات أو الدخل بحاسبة مدمجة، واحفظ مشترياتك المتكررة كاختصارات بلمسة واحدة.';

  @override
  String get guideSlide2Point1 => 'حاسبة مدمجة لجمع أو تقسيم المبالغ مباشرة';

  @override
  String get guideSlide2Point2 => 'تراجع فوراً عند حذف أي معاملة بالخطأ';

  @override
  String get guideSlide3Title => 'الميزانيات والمجدولة والأهداف والحسابات';

  @override
  String get guideSlide3Body =>
      'من تبويب الإدارة يمكنك تعديل ميزانيات الفئات، متابعة الفواتير والدخل المجدول، بناء أهداف الادخار، وإدارة حساباتك ومحافظك.';

  @override
  String get guideSlide3Point1 => 'ميزانية ادخار تلقائية من فائض دخلك';

  @override
  String get guideSlide3Point2 =>
      'التحويلات بين الحسابات لا تؤثر على ميزانياتك';

  @override
  String get guideSlide4Title => 'خصوصية تامة وتحليلات ذكية';

  @override
  String get guideSlide4Body =>
      'كل بياناتك مشفّرة على جهازك بدون تتبع أو سحابة. استكشف أنماط إنفاقك في التحليلات وأنشئ نسخاً احتياطية مشفّرة من الإعدادات.';

  @override
  String get guideSlide4Point1 =>
      'توقعات نهاية الدورة وتنبيهات الأنماط بدون إنترنت';

  @override
  String get guideSlide4Point2 => 'قفل برمز PIN وبصمة ونسخ احتياطي بكلمة مرور';

  @override
  String get guideTipDismissTooltip => 'إخفاء النصيحة';

  @override
  String get guideTipDashboardTitle => 'بداية سريعة: الرئيسية';

  @override
  String get guideTipDashboardBody =>
      'اضغط + بالأسفل لتسجيل أول دخل أو مصروف، وسيتحدث الحد اليومي الآمن للإنفاق تلقائياً.';

  @override
  String get guideTipTransactionsTitle => 'نصيحة: البحث والتصفية والتراجع';

  @override
  String get guideTipTransactionsBody =>
      'صفِّ معاملاتك حسب الفئة أو النوع أو التاريخ، ويمكنك التراجع فوراً عند الحذف.';

  @override
  String get guideTipManageTitle => 'نصيحة: أدوات إدارة أموالك';

  @override
  String get guideTipManageBody =>
      'استخدم الأزرار العلوية للمجدولة والأهداف والحسابات والاختصارات، واضغط على أي فئة لتعديل ميزانيتها.';

  @override
  String get guideTipInsightsTitle => 'نصيحة: تحليلات أذكى مع الوقت';

  @override
  String get guideTipInsightsBody =>
      'الرسوم البيانية ومقارنات الدورات وأنماط الإنفاق تزداد دقة مع تسجيل معاملاتك عبر الدورات.';

  @override
  String get settingsAppGuideTitle => 'دليل التطبيق';

  @override
  String get settingsAppGuideSubtitle => 'جولة سريعة للتعرف على باي دايل';

  @override
  String get guidePreviewDailySafe => 'الحد اليومي الآمن اليوم';

  @override
  String get guidePreviewCoffee => 'قهوة';

  @override
  String get guidePreviewRide => 'مواصلات';

  @override
  String get guidePreviewOnDevice => 'مشفّر على جهازك';

  @override
  String get guidePreviewOfflineInsights => 'تحليلات بدون إنترنت';

  @override
  String get guideTipDashboardAction => 'سجّل أول معاملة';

  @override
  String get guideTipManageAction => 'إعداد الحسابات';

  @override
  String get guideResetTips => 'إظهار نصائح التبويبات مجدداً';

  @override
  String get guideResetTipsNotice => 'تمت إعادة تفعيل نصائح التبويبات';

  @override
  String guideDotTooltip(int step) {
    return 'الانتقال إلى الخطوة $step';
  }

  @override
  String get quickAddTitle => 'إضافة سريعة';

  @override
  String get quickAddVoiceButton => 'صوت';

  @override
  String get quickAddFabTooltip => 'إضافة سريعة بالكتابة';

  @override
  String get quickAddInputHint =>
      'اكتب بشكل طبيعي، مثال: \"180 أوبر من كاش امبارح\"';

  @override
  String get quickAddListening => 'جاري الاستماع… اتكلم براحتك';

  @override
  String get quickAddTapMicToSpeak =>
      'اضغط على الميكروفون للتحدث أو اكتب بالأعلى';

  @override
  String get quickAddMicUnavailable =>
      'الإدخال الصوتي غير متاح على هذا الجهاز — يمكنك الكتابة بشكل طبيعي.';

  @override
  String get quickAddMicDenied =>
      'تم رفض إذن الميكروفون — يمكنك الكتابة بشكل طبيعي.';

  @override
  String get quickAddMicNoMatch =>
      'لم ألتقط الصوت بوضوح — اضغط على الميكروفون وحاول مجدداً.';

  @override
  String get quickAddMicLanguageUnavailable =>
      'لغة الإملاء الصوتي غير مثبّتة على جهازك. نزّلها من إعدادات التعرف على الصوت بالنظام أو غيّر اللغة.';

  @override
  String get quickAddMicNetworkError =>
      'التعرف على الصوت يحتاج إلى اتصال بالإنترنت أو حزمة لغة بدون إنترنت.';

  @override
  String get quickAddPreviewTitle => 'معاينة';

  @override
  String get quickAddMissingAmount => 'أضف المبلغ';

  @override
  String get quickAddMissingCategory => 'اختر فئة';

  @override
  String get quickAddEditDetails => 'تعديل التفاصيل';

  @override
  String get quickAddSaveNow => 'حفظ';

  @override
  String get quickAddRefineWithAi => 'تحسين بالذكاء الاصطناعي';

  @override
  String get quickAddAiParsing => 'جاري التحليل بالذكاء الاصطناعي…';

  @override
  String get quickAddModeOffline => 'بدون إنترنت';

  @override
  String get quickAddModeAiReady => 'AI جاهز';

  @override
  String get quickAddModeAiBadge => 'تم التحليل بـ AI';

  @override
  String get quickAddAiFallbackNotice =>
      'الذكاء الاصطناعي غير متاح — تم التحليل محلياً';

  @override
  String quickAddSavedNotice(String amount) {
    return 'تم حفظ $amount';
  }

  @override
  String get quickAddSpeechLangAr => 'عربي';

  @override
  String get quickAddSpeechLangEn => 'EN';

  @override
  String get settingsQuickAddTitle => 'الإضافة السريعة والذكاء الاصطناعي';

  @override
  String get settingsQuickAddSubtitleOffline => 'تحليل نصي بدون إنترنت';

  @override
  String settingsQuickAddSubtitleAi(String provider) {
    return 'محلي + $provider AI مفعّل';
  }

  @override
  String get quickAddSettingsSpeechSection => 'التعرف على الصوت';

  @override
  String get quickAddSettingsSpeechLanguage => 'لغة الإملاء الصوتي';

  @override
  String get quickAddSpeechLocaleAuto => 'نفس لغة التطبيق';

  @override
  String get quickAddSpeechLocaleArEg => 'العربية (مصر)';

  @override
  String get quickAddSpeechLocaleArSa => 'العربية (السعودية)';

  @override
  String get quickAddSpeechLocaleEnUs => 'الإنجليزية (الولايات المتحدة)';

  @override
  String get quickAddSettingsAiSection =>
      'تحسين اختياري بالذكاء الاصطناعي (مفتاحك الخاص)';

  @override
  String get quickAddSettingsProviderLabel => 'مزوّد الذكاء الاصطناعي';

  @override
  String quickAddSettingsAiToggleTitle(String provider) {
    return 'تفعيل $provider AI';
  }

  @override
  String get quickAddSettingsAiToggleSubtitle =>
      'يحسّن فهم اللهجات العربية والجمل المركّبة عندما لا يكون التحليل المحلي متأكداً.';

  @override
  String quickAddSettingsPrivacyBody(String provider) {
    return 'الخصوصية أولاً: يُرسل فقط النص الذي تدخله مع أسماء الفئات والحسابات إلى $provider. لا تغادر أرصدتك أو سجل معاملاتك أو قاعدة بياناتك هاتفك أبداً. يُحفظ مفتاحك مشفّراً على هذا الجهاز ولا يُضمّن في النسخ الاحتياطية.';
  }

  @override
  String quickAddSettingsApiKeyLabel(String provider) {
    return 'مفتاح $provider API';
  }

  @override
  String get quickAddSettingsApiKeySaved =>
      'تم حفظ المفتاح بشكل آمن على هذا الجهاز';

  @override
  String get quickAddSettingsSaveKey => 'حفظ المفتاح';

  @override
  String get quickAddSettingsTestKey => 'اختبار المفتاح';

  @override
  String get quickAddSettingsRemoveKey => 'حذف المفتاح';

  @override
  String get quickAddSettingsTesting => 'جاري اختبار الاتصال…';

  @override
  String quickAddSettingsTestSuccess(String provider) {
    return 'تم الاتصال بـ $provider بنجاح';
  }

  @override
  String get quickAddSettingsTestFailed =>
      'تعذّر التحقق من المفتاح. تأكد من صحته ومن اتصالك بالإنترنت.';

  @override
  String get quickAddSettingsKeyRemoved =>
      'تم حذف المفتاح وإيقاف الذكاء الاصطناعي';

  @override
  String get manageCyclesTitle => 'إدارة الدورات';

  @override
  String get manageCyclesSubtitle => 'عرض الدورات المسجلة وحذف بيانات أي دورة';

  @override
  String get manageCyclesInfoBanner =>
      'حذف دورة سابقة يزيل جميع سجلاتها ويمحوها من السجل. أما مسح الدورة الحالية فيزيل سجلاتها ويعيد الميزانيات إلى القيم الافتراضية.';

  @override
  String get manageCyclesNoActivity => 'لا توجد حركات مسجلة';

  @override
  String manageCyclesTransactionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count معاملة',
      few: '$count معاملات',
      two: 'معاملتان',
      one: 'معاملة واحدة',
    );
    return '$_temp0';
  }

  @override
  String manageCyclesTransfersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تحويل',
      few: '$count تحويلات',
      two: 'تحويلان',
      one: 'تحويل واحد',
    );
    return '$_temp0';
  }

  @override
  String manageCyclesRecurringCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سجل مجدول',
      few: '$count سجلات مجدولة',
      two: 'سجلان مجدولان',
      one: 'سجل مجدول واحد',
    );
    return '$_temp0';
  }

  @override
  String manageCyclesSweepsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تحويل ادخار',
      few: '$count تحويلات ادخار',
      two: 'تحويلا ادخار',
      one: 'تحويل ادخار واحد',
    );
    return '$_temp0';
  }

  @override
  String get clearCycleAction => 'مسح البيانات';

  @override
  String get deleteCycleAction => 'حذف';

  @override
  String get deleteCycleDialogTitle => 'حذف الدورة؟';

  @override
  String get clearCycleDialogTitle => 'مسح بيانات الدورة الحالية؟';

  @override
  String deleteCycleDialogLead(String range) {
    return 'هل أنت متأكد أنك تريد حذف دورة $range؟ سيؤدي هذا إلى حذف ما يلي نهائيًا:';
  }

  @override
  String clearCycleDialogLead(String range) {
    return 'هل أنت متأكد أنك تريد مسح بيانات دورة $range؟ ستُعاد الميزانيات للافتراضي وسيُحذف ما يلي نهائيًا:';
  }

  @override
  String get deleteCycleBudgetsBullet =>
      'الميزانيات المخصصة والتنبيهات وسجل الدورة';

  @override
  String get clearCycleBudgetsBullet =>
      'الميزانيات المخصصة والتنبيهات (تُعاد للافتراضي)';

  @override
  String get deleteCycleCannotUndo => 'لا يمكن التراجع عن هذا الإجراء.';

  @override
  String get deleteCycleConfirmButton => 'حذف الدورة';

  @override
  String get clearCycleConfirmButton => 'مسح الدورة';

  @override
  String get cycleDeletedSnackbar => 'تم حذف بيانات الدورة.';

  @override
  String get cycleClearedSnackbar =>
      'تم مسح بيانات الدورة الحالية وإعادة ضبطها.';
}
