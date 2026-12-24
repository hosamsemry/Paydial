// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Paydial';

  @override
  String get cancel => 'Cancel';

  @override
  String get close => 'Close';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get update => 'Update';

  @override
  String get create => 'Create';

  @override
  String get confirm => 'Confirm';

  @override
  String get confirmAndContinue => 'Confirm & Continue';

  @override
  String get undo => 'Undo';

  @override
  String get dismiss => 'Dismiss';

  @override
  String get manage => 'Manage';

  @override
  String get summary => 'Summary';

  @override
  String get viewAll => 'View All';

  @override
  String get newLabel => 'New';

  @override
  String get reset => 'Reset';

  @override
  String get recorded => 'Recorded';

  @override
  String get error => 'Error';

  @override
  String get somethingWentWrong => 'Couldn\'t load data. Please try again.';

  @override
  String get retry => 'Retry';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get uncategorized => 'Uncategorized';

  @override
  String get all => 'All';

  @override
  String get expenses => 'Expenses';

  @override
  String get income => 'Income';

  @override
  String get expense => 'Expense';

  @override
  String get cycleLabel => 'Cycle:';

  @override
  String get allCategories => 'All Categories';

  @override
  String get noCategoriesYet => 'No categories created yet.';

  @override
  String get noTransactionsYet => 'No transactions yet.';

  @override
  String get filterOptions => 'Filter Options';

  @override
  String get closeSearch => 'Close Search';

  @override
  String get searchNotes => 'Search Notes';

  @override
  String get dateRange => 'Date Range';

  @override
  String get filtersCleared => 'Filters cleared';

  @override
  String spentPrefix(String amt) {
    return 'Spent: $amt';
  }

  @override
  String incomePrefix(String amt) {
    return 'Income: $amt';
  }

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navTransactions => 'Transactions';

  @override
  String get navBudgets => 'Manage';

  @override
  String get navInsights => 'Insights';

  @override
  String get navSettings => 'Settings';

  @override
  String get welcomeTitle => 'Welcome to Paydial';

  @override
  String get welcomeSubtitle => 'Choose your preferred language to continue';

  @override
  String get languageSelectInstruction =>
      'You can change the language anytime in Settings';

  @override
  String get setupCycleTitle => 'Determine Budget Cycle';

  @override
  String get setupCycleDescription =>
      'Determine your monthly budget cycle start and end days to begin tracking your finances.';

  @override
  String get calendarMonth => 'Calendar Month';

  @override
  String get calendarMonthSubtitle =>
      'Runs from the 1st to the last day of each month';

  @override
  String get customPaydayCycle => 'Custom Payday Cycle';

  @override
  String get customPaydayCycleSubtitle =>
      'Starts on your payday and ends the day before next payday';

  @override
  String get cycleStartDayLabel => 'Monthly Cycle Start Day';

  @override
  String cycleSummaryPreview(int day, int endDay) {
    return 'Cycle: Day $day to Day $endDay of following month';
  }

  @override
  String get currentBudgetCycle => 'CURRENT BUDGET CYCLE';

  @override
  String get pastBudgetCycle => 'PAST BUDGET CYCLE';

  @override
  String get previousCycleTooltip => 'Previous cycle';

  @override
  String get nextCycleTooltip => 'Next cycle';

  @override
  String get cycleCompleted => 'Completed';

  @override
  String get avgDailySpend => 'AVG / DAY';

  @override
  String cycleDaysCount(int days) {
    return '$days days';
  }

  @override
  String get totalBudget => 'Total Budget';

  @override
  String get spent => 'Spent';

  @override
  String get remaining => 'Remaining';

  @override
  String get remainingBudget => 'REMAINING BUDGET';

  @override
  String ofTotal(String total) {
    return 'of $total';
  }

  @override
  String get safeDailySpend => 'Safe Daily Spend';

  @override
  String get safeDailySpendSubtitle =>
      'Recommended daily pace to stay on budget';

  @override
  String overDailyPaceBadge(String amt) {
    return '⚠️ Over pace (+$amt)';
  }

  @override
  String safeDailyPaceBadge(String amt) {
    return 'Safe: ~$amt/d';
  }

  @override
  String get onTrack => 'On Track';

  @override
  String get pacingFast => 'Pacing Fast';

  @override
  String get overBudget => 'Over Budget';

  @override
  String get todaysSpending => 'TODAY\'S SPENDING';

  @override
  String get cycleSpent => 'CYCLE SPENT';

  @override
  String get overDailyPace => 'Over daily pace';

  @override
  String safeLeft(String amt) {
    return '$amt safe left';
  }

  @override
  String get noSpendingToday => 'No expenses logged today';

  @override
  String get categoryBudgets => 'CATEGORY BUDGETS';

  @override
  String get recentTransactions => 'Recent Transactions';

  @override
  String get quickPresets => 'QUICK PRESETS';

  @override
  String addedPresetNotice(String title, String amount) {
    return 'Added \"$title\" ($amount)';
  }

  @override
  String percentOfBudget(String pct) {
    return '$pct% of budget';
  }

  @override
  String get noBudgetSetShort => 'No budget set';

  @override
  String get lifetimeSavingsVault => 'Lifetime Savings Vault';

  @override
  String get vaultAccumulatedBalance =>
      'Accumulated surplus saved across all cycles';

  @override
  String lastSweptNotice(String amount, String date) {
    return '+$amount swept on $date';
  }

  @override
  String get cycleCloseoutTitle => 'Cycle Closeout: Great Job!';

  @override
  String cycleCloseoutMessage(String range, String surplus) {
    return 'You completed ($range) with a surplus of $surplus! Tap to sweep into your vault.';
  }

  @override
  String get sweepToVault => 'Sweep to Vault';

  @override
  String sweptSuccess(String amount) {
    return 'Swept $amount into Savings Vault!';
  }

  @override
  String get deposit => 'Deposit';

  @override
  String get withdraw => 'Withdraw';

  @override
  String get manageSavingsVault => 'Manage Savings Vault';

  @override
  String get depositDescription =>
      'Add external or cash savings directly to the vault';

  @override
  String get withdrawDescription =>
      'Withdraw funds for emergency expenses or planned goals';

  @override
  String get cannotWithdrawOverdraft =>
      'Cannot withdraw more than available vault balance';

  @override
  String get autoBalancedBadge => 'Auto-balanced';

  @override
  String get savingsCategoryName => 'Savings';

  @override
  String get searchNotesHint => 'Search notes...';

  @override
  String get noTransactionsFound => 'No transactions found for this cycle.';

  @override
  String get addTransaction => 'Add Transaction';

  @override
  String get editTransaction => 'Edit Transaction';

  @override
  String get amountLabel => 'Amount';

  @override
  String get amountHint => '0.00 or math like 50+20*2';

  @override
  String get mathPreview => 'Evaluates to:';

  @override
  String get categoryLabelRequired => 'Category (Required)';

  @override
  String get categoryLabelOptional => 'Category (Optional)';

  @override
  String get transactionDate => 'Date';

  @override
  String get noteOptional => 'Note (Optional)';

  @override
  String get noteHint => 'e.g. Weekly family groceries';

  @override
  String get updateTransactionButton => 'Update Transaction';

  @override
  String get saveTransactionButton => 'Save Transaction';

  @override
  String get newExpenseCategory => 'New Expense Category';

  @override
  String get newIncomeCategory => 'New Income Category';

  @override
  String get nameRequired => 'Name is required';

  @override
  String get enterValidAmount => 'Enter a valid amount';

  @override
  String get amountCannotBeNegative => 'Amount cannot be negative';

  @override
  String get enterValidAmountOrExpr =>
      'Enter a valid amount or expression (e.g. 45 + 30)';

  @override
  String get selectCategoryForExpense =>
      'Please select a category for this expense';

  @override
  String deletedTransactionNotice(String name, String amount) {
    return 'Deleted $name ($amount)';
  }

  @override
  String get budgetsAndInsights => 'Budgets & Insights';

  @override
  String get tabCycleBudgets => 'Cycle Budgets';

  @override
  String get tabCategories => 'Categories';

  @override
  String get tabInsights => 'Insights';

  @override
  String get expenseEnvelopes => 'Expense Envelopes';

  @override
  String get incomeSources => 'Income Sources';

  @override
  String defaultAllocationText(String amt) {
    return 'Default: $amt';
  }

  @override
  String expectedIncomeText(String amt) {
    return 'Default: $amt';
  }

  @override
  String get editEnvelope => 'Edit Envelope';

  @override
  String get allSections => 'All';

  @override
  String get cashFlowTrendSection => 'Cash Flow';

  @override
  String get categoryDistributionSection => 'Categories';

  @override
  String get cycleOverCycleSection => 'MoM Comparison';

  @override
  String get budgetVsActualSection => 'Budget vs Actual';

  @override
  String get budgetCycleLabel => 'Budget Cycle:';

  @override
  String get editBudget => 'Edit Budget';

  @override
  String editBudgetForCategory(String name) {
    return 'Edit Budget: $name';
  }

  @override
  String get budgetedAmount => 'Budgeted Amount';

  @override
  String get updateDefaultAllocationForFuture =>
      'Also update default allocation for future cycles';

  @override
  String get cycleAppliesUpcomingNote =>
      'This new amount will apply to this cycle AND all future cycles.';

  @override
  String cycleAppliesCurrentOnlyNote(String label) {
    return 'This change affects only this cycle ($label). Future cycles will use your category default.';
  }

  @override
  String get noExpenseCategoriesFound => 'No expense categories found';

  @override
  String get createCategoriesToTrackDesc =>
      'Create categories to track your spending against monthly budgets.';

  @override
  String get addAnotherCategory => 'Add Another Category';

  @override
  String percentUsed(String pct) {
    return '$pct% used';
  }

  @override
  String get noBudgetSet => 'No budget set (Spending exceeds budget)';

  @override
  String get overspent => 'Overspent';

  @override
  String get nearLimit => 'Near limit';

  @override
  String get addCategory => 'Add Category';

  @override
  String get addExpenseCategory => 'Add Expense Category';

  @override
  String get addIncomeCategory => 'Add Income Category';

  @override
  String get categoryNameLabel => 'Category Name';

  @override
  String get expenseCategoryNameLabel => 'Expense Category Name';

  @override
  String get incomeCategoryNameLabel => 'Income Category Name';

  @override
  String get defaultBudgetDesc => 'Default monthly budget for future cycles';

  @override
  String get defaultIncomeDesc =>
      'Pre-fills when logging this income. Does not add to your balance.';

  @override
  String get editingDefaultBudgetNote =>
      'Editing the default allocation applies to upcoming cycles. To modify this month\'s budget, use the Budgets tab.';

  @override
  String editCategoryName(String name) {
    return 'Edit \"$name\"';
  }

  @override
  String deleteCategoryName(String name) {
    return 'Delete \"$name\"?';
  }

  @override
  String get deleteCategoryConfirmTitle => 'Delete this category?';

  @override
  String get deleteCategoryConfirmBody =>
      'Are you sure you want to delete this category?\n\nExisting transactions will remain in your history with the category name preserved.';

  @override
  String get tabExpenseCategories => 'Expense Categories';

  @override
  String get tabIncomeCategories => 'Income Categories';

  @override
  String get noExpenseCategories => 'No Expense Categories';

  @override
  String get noIncomeCategories => 'No Income Categories';

  @override
  String get noExpenseCategoriesDesc =>
      'Add categories to allocate budgets and track your expenses.';

  @override
  String get noIncomeCategoriesDesc =>
      'Add income categories to track your salary, bonuses, or freelance income.';

  @override
  String get addFirstExpenseCategory => 'Add First Expense Category';

  @override
  String get addFirstIncomeCategory => 'Add First Income Category';

  @override
  String defaultBudgetPrefix(String amt) {
    return 'Default Budget: $amt';
  }

  @override
  String expectedIncomePrefix(String amt) {
    return 'Default Amount: $amt';
  }

  @override
  String autoFilledFromCategory(String category) {
    return 'Auto-filled from $category · tap to edit';
  }

  @override
  String get incomeCategorySubtitle => 'Income Category';

  @override
  String get cycleSummaryTitle => 'Cycle Summary';

  @override
  String get budgetCyclePeriod => 'Budget Cycle Period';

  @override
  String get totalIncomeLabel => 'Total Income';

  @override
  String get totalExpensesLabel => 'Total Expenses';

  @override
  String get totalBudgetedLabel => 'Total Budgeted';

  @override
  String get plannedSavingsLabel => 'Planned Savings';

  @override
  String get overspentCategoriesLabel => 'Overspent Categories';

  @override
  String get overspentShortLabel => 'Overspent';

  @override
  String get budgetBalanceAnalysis => 'Budget Balance Analysis';

  @override
  String get positiveUnusedTotal => 'Positive Unused Total';

  @override
  String get positiveUnusedDesc => 'Sum of non-overspent remaining budgets';

  @override
  String get netRemainingTotalLabel => 'Net Remaining Total';

  @override
  String get netRemainingDesc => 'After deducting category overspending';

  @override
  String get perCategoryBreakdown => 'Per-Category Breakdown';

  @override
  String get colCategory => 'Category';

  @override
  String get colBudget => 'Budget';

  @override
  String get colSpent => 'Spent';

  @override
  String get colRemaining => 'Remaining';

  @override
  String get quickTransactionPresets => 'Quick Transaction Presets';

  @override
  String get noPresetsCreatedYet => 'No Presets Created Yet';

  @override
  String get presetsDescription =>
      'Create custom 1-tap shortcuts for repetitive expenses or recurring income like Coffee, Metro, or Salary.';

  @override
  String get createFirstPreset => 'Create First Preset';

  @override
  String get addPresetTooltip => 'Add Preset';

  @override
  String get newQuickPreset => 'New Quick Preset';

  @override
  String get editQuickPreset => 'Edit Preset';

  @override
  String get presetTitleLabel => 'Preset Title';

  @override
  String get presetTitleHint => 'e.g. Morning Espresso, Metro Ticket';

  @override
  String get noCategory => 'No Category';

  @override
  String get defaultNoteOptional => 'Default Note (Optional)';

  @override
  String get titleRequired => 'Title is required';

  @override
  String get enterAmountGreaterThanZero =>
      'Enter a valid amount greater than 0';

  @override
  String deletedPresetNotice(String title) {
    return 'Deleted preset \"$title\"';
  }

  @override
  String get savingsGoalsTitle => 'Savings goals';

  @override
  String get newGoal => 'New goal';

  @override
  String get editGoal => 'Edit goal';

  @override
  String get vaultTotal => 'Vault total';

  @override
  String get unassignedSavings => 'Unassigned';

  @override
  String get unassignedHint => 'Savings not given to a goal yet.';

  @override
  String get addMoney => 'Add';

  @override
  String get takeOutMoney => 'Take out';

  @override
  String get moveMoney => 'Move';

  @override
  String get goalsSectionHint =>
      'Drag to reorder. At cycle close, the top goal is filled first.';

  @override
  String get achievedGoals => 'Achieved';

  @override
  String get noGoalsYet => 'Give your savings a purpose';

  @override
  String get noGoalsDescription =>
      'Create goals like Eid, a car or an emergency fund. When each cycle closes, the surplus fills their monthly plans first.';

  @override
  String get createFirstGoal => 'Create your first goal';

  @override
  String goalProgress(String saved, String target) {
    return '$saved of $target';
  }

  @override
  String get goalOnTrack => 'On track';

  @override
  String get goalBehind => 'Behind';

  @override
  String get goalAchieved => 'Achieved';

  @override
  String goalNeedsPerCycle(String amount, String date) {
    return 'Needs $amount a cycle to reach it by $date';
  }

  @override
  String goalProjection(String date) {
    return 'At this pace: $date';
  }

  @override
  String get goalNoPaceYet => 'Nothing saved recently';

  @override
  String goalPlanLine(String amount) {
    return 'Plan: $amount a cycle';
  }

  @override
  String get goalNameLabel => 'Goal name';

  @override
  String get goalNameHint => 'e.g. Eid, Car, Emergency fund';

  @override
  String get goalTargetLabel => 'Target amount';

  @override
  String get goalTargetDateLabel => 'Target date (optional)';

  @override
  String get noTargetDate => 'No date';

  @override
  String get clearDate => 'Clear date';

  @override
  String get goalMonthlyPlanLabel => 'Plan per cycle (optional)';

  @override
  String get goalMonthlyPlanHelper =>
      'What this goal takes from each cycle\'s surplus.';

  @override
  String goalSuggestPlan(String amount) {
    return 'Use $amount';
  }

  @override
  String get goalStartingAmountLabel => 'Start with money from Unassigned';

  @override
  String availableAmount(String amount) {
    return 'Available: $amount';
  }

  @override
  String get goalIconLabel => 'Icon';

  @override
  String get targetMustBePositive => 'Enter a target greater than 0';

  @override
  String get amountExceedsAvailable => 'That is more than is available';

  @override
  String addMoneyTo(String name) {
    return 'Add to \"$name\"';
  }

  @override
  String takeOutFrom(String name) {
    return 'Take out of \"$name\"';
  }

  @override
  String moveFrom(String name) {
    return 'Move from \"$name\"';
  }

  @override
  String get moveToLabel => 'To';

  @override
  String get takeOutHint =>
      'Taking savings out does not count as spending in your cycle budget.';

  @override
  String savedToNotice(String amount, String name) {
    return 'Added $amount to \"$name\"';
  }

  @override
  String tookOutNotice(String amount, String name) {
    return 'Took $amount out of \"$name\"';
  }

  @override
  String movedNotice(String amount, String name) {
    return 'Moved $amount to \"$name\"';
  }

  @override
  String get undoNotPossible =>
      'Can\'t undo: that money has already been moved or spent.';

  @override
  String deleteGoalTitle(String name) {
    return 'Delete \"$name\"?';
  }

  @override
  String deleteGoalBody(String amount) {
    return '$amount goes back to Unassigned. Its history is kept.';
  }

  @override
  String goalDeletedNotice(String name) {
    return 'Deleted \"$name\"';
  }

  @override
  String goalReachedTitle(String name) {
    return 'You reached \"$name\"!';
  }

  @override
  String goalReachedBody(String amount) {
    return 'You saved $amount. Well done!';
  }

  @override
  String get great => 'Great';

  @override
  String get savingsHistory => 'History';

  @override
  String get noSavingsHistory => 'No activity yet.';

  @override
  String get sweepSplitTitle => 'Split the surplus';

  @override
  String get editSplit => 'Edit split';

  @override
  String get applySplit => 'Apply';

  @override
  String splitExceedsSurplus(String amount) {
    return 'That adds up to more than the surplus ($amount)';
  }

  @override
  String get vaultCardSubtitleEmpty => 'Tap to add savings goals';

  @override
  String vaultCardGoalLine(String name, int percent) {
    return '$name · $percent%';
  }

  @override
  String get billsTitle => 'Recurring';

  @override
  String get addBill => 'Add recurring';

  @override
  String get newBill => 'New recurring';

  @override
  String get editBill => 'Edit recurring';

  @override
  String get noBillsYet => 'No recurring items yet';

  @override
  String get billsEmptyDescription =>
      'Add rent, subscriptions, phone and internet, or your salary. Paydial reminds you before each one is due and sets the money aside in your daily safe-to-spend.';

  @override
  String get addFirstBill => 'Add your first recurring';

  @override
  String get monthlyBills => 'Bills per month';

  @override
  String get dueThisCycle => 'Still due this cycle';

  @override
  String billsSetAsideNote(String amount) {
    return 'Daily safe-to-spend already sets aside $amount for bills due before the cycle ends.';
  }

  @override
  String get needsAttention => 'Needs attention';

  @override
  String get allBills => 'All recurring';

  @override
  String get billPaused => 'Paused';

  @override
  String get pauseBill => 'Pause';

  @override
  String get resumeBill => 'Resume';

  @override
  String nextDueOn(String date) {
    return 'Next: $date';
  }

  @override
  String approxAmount(String amount) {
    return 'about $amount';
  }

  @override
  String get billsDueSoon => 'Due soon';

  @override
  String get seeAllBills => 'All recurring';

  @override
  String get markBillPaid => 'Paid';

  @override
  String get markBillReceived => 'Received';

  @override
  String get skipBill => 'Skip';

  @override
  String billPaidNotice(String title) {
    return 'Logged \"$title\"';
  }

  @override
  String billSkippedNotice(String title) {
    return 'Skipped \"$title\" this time';
  }

  @override
  String billDeletedNotice(String title) {
    return 'Deleted \"$title\"';
  }

  @override
  String deleteBillTitle(String title) {
    return 'Delete \"$title\"?';
  }

  @override
  String get deleteBillBody =>
      'Payments already logged stay in your transactions.';

  @override
  String get billCategoryMissing =>
      'This bill\'s category was deleted. Choose a new category to pay it.';

  @override
  String payBillTitle(String title) {
    return 'Pay \"$title\"';
  }

  @override
  String receiveBillTitle(String title) {
    return 'Receive \"$title\"';
  }

  @override
  String get billDueDateLabel => 'Due date';

  @override
  String get billPaidOnLabel => 'Date paid';

  @override
  String get billTitleLabel => 'Name';

  @override
  String get billTitleHint => 'e.g. Rent, Netflix, Salary';

  @override
  String get variableAmountLabel => 'Amount changes each time';

  @override
  String get variableAmountHint =>
      'You\'ll enter the amount when you pay. Until then this one is used as an estimate.';

  @override
  String get repeatsLabel => 'Repeats';

  @override
  String get frequencyWeekly => 'Weekly';

  @override
  String get frequencyMonthly => 'Monthly';

  @override
  String get frequencyYearly => 'Yearly';

  @override
  String get frequencyEveryCycle => 'Every cycle (payday)';

  @override
  String get nextDueDateLabel => 'Next due date';

  @override
  String everyCycleHint(int day) {
    return 'On your cycle start day (day $day of each month)';
  }

  @override
  String get reminderLabel => 'Reminder';

  @override
  String get billHistory => 'History';

  @override
  String get billNoHistory => 'Nothing paid or skipped yet.';

  @override
  String get billSkipped => 'Skipped';

  @override
  String billReminderTitle(String title) {
    return 'Coming up: $title';
  }

  @override
  String get reportsAndAnalysis => 'Reports & Analysis';

  @override
  String get reportCycleLabel => 'Report Cycle:';

  @override
  String get tabCategoryReport => 'Category';

  @override
  String get tabBudgetVsActualReport => 'Budget vs Actual';

  @override
  String get tabCycleVsPrevReport => 'Cycle vs Prev';

  @override
  String get tabCashFlowTrend => 'Cash Flow (MoM)';

  @override
  String get noExpensesRecordedInCycle => 'No expenses recorded in this cycle.';

  @override
  String get totalCycleExpenses => 'Total Cycle Expenses';

  @override
  String get expenseBreakdown => 'Expense Breakdown';

  @override
  String get tapSliceToInspect => 'Tap slice to inspect';

  @override
  String get clearFilter => 'Clear';

  @override
  String get allCycleExpensesTitle => 'Cycle Expenses';

  @override
  String categoryTransactionsTitle(String categoryName) {
    return '$categoryName Transactions';
  }

  @override
  String filteredByCategory(String categoryName) {
    return 'Filtered: $categoryName';
  }

  @override
  String pctOfTotalExpenses(String pct) {
    return '$pct% of total expenses';
  }

  @override
  String get totalActualSpent => 'Total Actual Spent';

  @override
  String overAmount(String amt) {
    return '$amt Over';
  }

  @override
  String get limitReachedBadge => '100% Used';

  @override
  String underAmount(String amt) {
    return '$amt Under';
  }

  @override
  String budgetPrefix(String amt) {
    return 'Budget: $amt';
  }

  @override
  String actualPrefix(String amt) {
    return 'Actual: $amt';
  }

  @override
  String get totalSpendingVariance => 'TOTAL SPENDING VARIANCE';

  @override
  String get identical => 'Identical';

  @override
  String get spendIncreased => 'Spend increased';

  @override
  String get spendDecreased => 'Spend decreased';

  @override
  String differenceVsLastCycle(String diff) {
    return '$diff vs last cycle';
  }

  @override
  String comparingCyclesText(String c1, String c2) {
    return 'Comparing: $c1 vs $c2';
  }

  @override
  String get spendingIncreasedDesc =>
      'You have spent more in this cycle compared to the previous cycle.';

  @override
  String get spendingDecreasedDesc =>
      'Excellent! You reduced expenses and saved more this cycle.';

  @override
  String get spendingMatchesDesc => 'Spending matches previous cycle exactly.';

  @override
  String get cycleComparisonTitle => 'Cycle-over-Cycle Comparison';

  @override
  String get freshInstallNotice =>
      'Complete your first cycle to unlock comparative velocity and historical trends.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get sectionLanguage => 'LANGUAGE';

  @override
  String get currentLanguageLabel => 'App Language';

  @override
  String get sectionAppearance => 'APPEARANCE';

  @override
  String get themeModeLabel => 'Theme Mode';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'System';

  @override
  String get sectionCurrency => 'CURRENCY';

  @override
  String get primaryCurrencyLabel => 'Primary Currency';

  @override
  String get primaryCurrencySubtitle =>
      'Displayed on summary cards; lists use clean numbers';

  @override
  String get sectionSecurity => 'SECURITY';

  @override
  String get pinLock => 'PIN Lock';

  @override
  String get pinLockSubtitle => 'Protect Paydial when paused';

  @override
  String get biometricLock => 'Biometric Unlock';

  @override
  String get changePin => 'Change PIN';

  @override
  String get disablePin => 'Disable PIN';

  @override
  String get pinEnabledSuccess => 'PIN Lock enabled successfully!';

  @override
  String get pinDisabledSuccess => 'PIN Lock disabled.';

  @override
  String get settingsBudgetMoneyTitle => 'Cycle & Currency';

  @override
  String get settingsLanguageAppearanceTitle => 'Language & Appearance';

  @override
  String get settingsPrivacySecurityTitle => 'Privacy & Security';

  @override
  String get settingsRemindersTitle => 'Reminders';

  @override
  String get aboutTitle => 'About Paydial';

  @override
  String versionLabel(String version) {
    return 'Version $version';
  }

  @override
  String get aboutTagline => 'Private, offline budgeting';

  @override
  String get aboutPrivacyTitle => 'Your privacy';

  @override
  String get aboutPrivacyOffline =>
      'All your data stays on this phone. Paydial has no internet access.';

  @override
  String get aboutPrivacyNoTracking =>
      'No accounts, ads, analytics or tracking.';

  @override
  String get aboutPrivacyBackups =>
      'Your data only leaves the phone when you export a backup or file yourself.';

  @override
  String get aboutLicense => 'Licensed under the Apache License 2.0';

  @override
  String get settingsBackupExportTitle => 'Backup & Export';

  @override
  String get backupNudgeTitle => 'Back up your data';

  @override
  String get backupNudgeBody =>
      'Your data lives only on this phone. Keep a backup in case it is lost or reset.';

  @override
  String get backupNudgeAction => 'Back up';

  @override
  String get statusOn => 'On';

  @override
  String get statusOff => 'Off';

  @override
  String settingsCycleSummary(int day) {
    return 'Cycle starts on day $day';
  }

  @override
  String get pinOnSummary => 'PIN lock on';

  @override
  String get pinOffSummary => 'No PIN lock';

  @override
  String get biometricOnSummary => 'Fingerprint / face';

  @override
  String reminderSummary(String time) {
    return 'Daily at $time';
  }

  @override
  String get sectionBudgetCycle => 'BUDGET CYCLE';

  @override
  String get cycleStartDay => 'Cycle Start Day';

  @override
  String get sectionNotifications => 'NOTIFICATIONS & REMINDERS';

  @override
  String get dailyEveningReminder => 'Daily Evening Reminder';

  @override
  String scheduledForTime(String time) {
    return 'Scheduled for $time daily';
  }

  @override
  String get remindMeToLogDaily => 'Remind me to log daily expenses';

  @override
  String get reminderTime => 'Reminder Time';

  @override
  String get notificationPermissionDenied =>
      'Notification permission was not granted.';

  @override
  String get sectionDataManagement => 'DATA MANAGEMENT';

  @override
  String get exportTransactionsCsv => 'Export All Transactions (CSV)';

  @override
  String get exportCycleSummaryCsv => 'Export Budget Cycle Summary (CSV)';

  @override
  String get backupAndRestore => 'Backup & Restore';

  @override
  String get createBackup => 'Create Backup';

  @override
  String get restoreBackup => 'Restore from Backup';

  @override
  String get protectBackupTitle => 'Protect with a password';

  @override
  String get protectBackupSubtitle =>
      'Recommended. Without a password, anyone who gets the file can read your finances.';

  @override
  String get backupPasswordLabel => 'Password';

  @override
  String get backupPasswordConfirmLabel => 'Confirm password';

  @override
  String backupPasswordTooShort(int min) {
    return 'Use at least $min characters';
  }

  @override
  String get backupPasswordsDoNotMatch => 'Passwords do not match';

  @override
  String get backupPasswordForgetWarning =>
      'If you forget this password, this backup cannot be restored.';

  @override
  String get backupUnprotectedWarning =>
      'This backup will be readable by anyone who gets the file.';

  @override
  String get exportBackupAction => 'Export';

  @override
  String get encryptedBackupTitle => 'Protected Backup';

  @override
  String get encryptedBackupBody =>
      'Enter the password used when this backup was created.';

  @override
  String get wrongBackupPassword => 'Wrong password, or the file is damaged.';

  @override
  String get unlockBackupAction => 'Unlock';

  @override
  String get restoreBackupDialogTitle => 'Restore Backup?';

  @override
  String get incomeUpper => 'INCOME';

  @override
  String get noTransactionsPreviousCycle =>
      'Previous cycle has no recorded transactions yet. Comparative trends will enrich as you log across cycles.';

  @override
  String get expensesLabel => 'Expenses';

  @override
  String get incomeLabel => 'Income';

  @override
  String get netSavingsLabel => 'Net Savings';

  @override
  String prevPrefix(String val) {
    return 'Prev: $val';
  }

  @override
  String currentPrefix(String val) {
    return 'Current: $val';
  }

  @override
  String previousPrefix(String val) {
    return 'Previous: $val';
  }

  @override
  String get categoryVarianceTitle => 'Category-by-Category Variance';

  @override
  String get noCategorySpendingEither =>
      'No category spending recorded in either cycle.';

  @override
  String get noCyclesRecordedYet => 'No budget cycles recorded yet.';

  @override
  String get newBadge => 'New';

  @override
  String get sameBadge => 'Same';

  @override
  String get noDataAvailable => 'No budget cycle data available.';

  @override
  String get netCashFlow => 'Net Cash Flow';

  @override
  String get cycleStartDayDialogTitle => 'Cycle Start Day';

  @override
  String get cycleStartDayDialogDesc =>
      'Select the day of the month when your salary is credited or your budget cycle begins.';

  @override
  String get firstCalendarMonth => '1st (Calendar Month)';

  @override
  String get twentyFifthPayday => '25th (Payday Default)';

  @override
  String get customStartDayHeader => 'CUSTOM START DAY (1 - 31)';

  @override
  String get cyclePreviewHeader => 'Cycle Preview:';

  @override
  String get dayOnePreviewDesc =>
      'Runs from 1st to the last day of each month.';

  @override
  String dayLatePreviewDesc(int day) {
    return 'Runs from Day $day (or month-end) to the day before next cycle. Months with fewer days automatically snap to their last day.';
  }

  @override
  String dayNormalPreviewDesc(int day, int endDay) {
    return 'Runs from Day $day to Day $endDay of the following month.';
  }

  @override
  String cycleStartDayUpdatedToast(int day) {
    return 'Budget cycle start day updated to Day $day.';
  }

  @override
  String dayLabel(int day) {
    return 'Day $day';
  }

  @override
  String get calendarMonthSubtitleSettings =>
      'Day 1 • Calendar Month (1st to end of month)';

  @override
  String get paydaySubtitleSettings => 'Day 25 • Monthly Payday (25th to 24th)';

  @override
  String customDaySubtitleSettings(int day, int endDay) {
    return 'Day $day (Day $day to Day $endDay of next month)';
  }

  @override
  String get groceriesGymHint => 'e.g. Groceries, Gym, Coffee';

  @override
  String get salaryFreelanceHint => 'e.g. Salary, Freelance';

  @override
  String get tapToRecordInstantly => 'Tap to record instantly';

  @override
  String get groceriesHint => 'e.g. Groceries';

  @override
  String get dailyCommuteHint => 'e.g. Daily commute';

  @override
  String get healthPharmacyHint => 'e.g. Health & Pharmacy';

  @override
  String get freelanceDesignHint => 'e.g. Freelance Design';

  @override
  String failedToCreate(String e) {
    return 'Failed to create: $e';
  }

  @override
  String failedToSave(String e) {
    return 'Failed to save: $e';
  }

  @override
  String failedToUpdate(String e) {
    return 'Failed to update: $e';
  }

  @override
  String failedToDelete(String e) {
    return 'Failed to delete: $e';
  }

  @override
  String exportFailed(String e) {
    return 'Export failed: $e';
  }

  @override
  String backupFailed(String e) {
    return 'Backup failed: $e';
  }

  @override
  String restoreFailed(String e) {
    return 'Restore failed: $e';
  }

  @override
  String failedToAddPreset(String e) {
    return 'Failed to add preset transaction: $e';
  }

  @override
  String errorSavingTransaction(String e) {
    return 'Error saving transaction: $e';
  }

  @override
  String get newBudgetCycleNotificationTitle => 'New Budget Cycle Started';

  @override
  String get newBudgetCycleNotificationBody =>
      'Your new budget cycle starts today! Review your category allocations.';

  @override
  String get eveningCheckinNotificationTitle => 'Paydial Evening Check-in 🌙';

  @override
  String get eveningCheckinNotificationBody =>
      'Did you spend anything today? Tap to record your expenses.';

  @override
  String get budgetExceededNotificationTitle => 'Budget Exceeded!';

  @override
  String budgetExceededNotificationBody(String cat, String amt) {
    return 'You have exceeded your budget for $cat by $amt.';
  }

  @override
  String get budgetLimitReachedNotificationTitle => 'Budget Limit Reached!';

  @override
  String budgetLimitReachedNotificationBody(String cat) {
    return 'You have used 100% of your budget for $cat.';
  }

  @override
  String get budgetWarningNotificationTitle => 'Budget Warning (80%)';

  @override
  String budgetWarningNotificationBody(String cat, String pct) {
    return '$cat has reached $pct% of its budget.';
  }

  @override
  String get setUpYourCategories => 'Set Up Your Categories';

  @override
  String get onboardingCategoryDescription =>
      'Choose your expense categories and their fixed default budget amounts.';

  @override
  String get addCustomCategory => 'Add Custom Category';

  @override
  String get startBudgeting => 'Start Budgeting';

  @override
  String get selectAtLeastOneCategory =>
      'Please select at least one category to get started.';

  @override
  String defaultBudgetForCategory(String name) {
    return 'Default Budget for $name';
  }

  @override
  String get nameIsRequired => 'Name is required';

  @override
  String get enterValidBudgetAmount => 'Enter a valid budget amount';

  @override
  String get budgetCannotBeNegative => 'Budget cannot be negative';

  @override
  String get failedToCompleteSetupMsg => 'Failed to complete setup';

  @override
  String get utilitiesHint => 'e.g. Utilities';

  @override
  String get add => 'Add';

  @override
  String get budget => 'Budget';

  @override
  String get nearLimitSheetTitle => 'Near Budget Limit (≥ 80%)';

  @override
  String get tapToViewDetails => 'Tap for details • Swipe to dismiss';

  @override
  String get viewTransactions => 'View Transactions';

  @override
  String get dismissAlert => 'Dismiss Alert';

  @override
  String andMoreCount(int count) {
    return '+$count more';
  }

  @override
  String get paydayForecastTitle => 'Payday Forecast';

  @override
  String forecastOnTrackHeadline(String amount) {
    return 'At this pace, you\'ll finish with $amount left before payday.';
  }

  @override
  String forecastShortfallNoDaysHeadline(String amount) {
    return 'At this pace, you\'ll finish $amount over budget.';
  }

  @override
  String forecastDailyCapTip(String amount) {
    return 'Aim for $amount/day to stay on track';
  }

  @override
  String forecastCurrentPaceLabel(String amount) {
    return 'Daily pace: $amount/day';
  }

  @override
  String get forecastBurningFastHeader => 'Burning faster than planned';

  @override
  String forecastCategoryCapSuggestion(String amount) {
    return 'Try $amount/day';
  }

  @override
  String get smartInsightsTitle => 'Smart Insights';

  @override
  String nudgeRecurringBillBody(
    String title,
    String amount,
    int dayOfMonth,
    int cycleCount,
  ) {
    return 'You paid \"$title\" (~$amount) around day $dayOfMonth across $cycleCount cycles — track it as a recurring bill?';
  }

  @override
  String get nudgeAddAsBill => 'Add as bill';

  @override
  String nudgePresetBody(String title, String amount, int occurrences) {
    return 'You logged \"$title\" ($amount) $occurrences times recently — save as a 1-tap preset?';
  }

  @override
  String get nudgeSavePreset => 'Save preset';

  @override
  String nudgePresetSaved(String title) {
    return 'Saved \"$title\" to Quick Presets';
  }

  @override
  String nudgePaceAnomalyBody(
    String category,
    int percentAbove,
    int elapsedDays,
  ) {
    return '$category is $percentAbove% higher than your usual pace by day $elapsedDays.';
  }

  @override
  String nudgeWeekendHabitBody(String category, int weekendPercent) {
    return '$weekendPercent% of your $category spending happens Thu–Sat.';
  }

  @override
  String get nudgeInspect => 'Inspect';

  @override
  String get autoTuneBudgetsTitle => 'Auto-Tune Budgets';

  @override
  String autoTuneSubtitle(int cycles) {
    return 'Based on your actual spending across the last $cycles closed cycles';
  }

  @override
  String get autoTuneNotEnoughHistoryTitle => 'More history needed';

  @override
  String get autoTuneNotEnoughHistoryBody =>
      'Complete at least 2 budget cycles so Paydial can learn your real spending pattern and suggest accurate adjustments.';

  @override
  String get autoTuneAlreadyBalancedTitle => 'Your budgets look well-balanced!';

  @override
  String autoTuneAlreadyBalancedBody(int cycles) {
    return 'Your current envelopes already match your typical spending across the last $cycles cycles.';
  }

  @override
  String get autoTuneSwapsHeader => 'Suggested zero-sum swaps';

  @override
  String autoTuneSwapLine(String amount, String fromCat, String toCat) {
    return 'Move $amount from $fromCat → $toCat';
  }

  @override
  String get autoTuneReviewHeader => 'Review envelope changes';

  @override
  String autoTuneReasonOver(String median, int over, int total) {
    return 'Typical: $median · over budget in $over/$total cycles';
  }

  @override
  String autoTuneReasonUnder(String median, int under, int total) {
    return 'Typical: $median · unused in $under/$total cycles';
  }

  @override
  String autoTuneReasonTypical(String median) {
    return 'Typical spend: $median';
  }

  @override
  String get autoTuneUpdateDefaults =>
      'Also update default budgets for future cycles';

  @override
  String get autoTuneNetBalanced => 'Net change: 0 (fully balanced)';

  @override
  String autoTuneNetDelta(String signedAmount) {
    return 'Net budget change: $signedAmount';
  }

  @override
  String get autoTuneReviewAction => 'Review';

  @override
  String get filtersSheetTitle => 'Filter Transactions';

  @override
  String get filterTypeSection => 'Type';

  @override
  String get filterCategorySection => 'Category';

  @override
  String get filterDateSection => 'Date';

  @override
  String get filterSortSection => 'Sort by';

  @override
  String get datePresetFullCycle => 'Full cycle';

  @override
  String get datePresetLast7Days => 'Last 7 days';

  @override
  String get datePresetCustom => 'Custom range…';

  @override
  String get sortNewest => 'Newest';

  @override
  String get sortOldest => 'Oldest';

  @override
  String get sortHighestAmount => 'Highest';

  @override
  String get sortLowestAmount => 'Lowest';

  @override
  String get clearAllFilters => 'Clear all';

  @override
  String get noMatchingTransactionsHint =>
      'Try adjusting your search or clearing some filters';

  @override
  String get biometricUnlockReason => 'Authenticate to unlock Paydial';

  @override
  String get savingsAutoAbsorbHint =>
      'Savings automatically absorbs unallocated cycle income (Total Income minus other category budgets).';

  @override
  String get pinProtectedSubtitle => 'App is protected with a 4-digit PIN';

  @override
  String get biometricsUnsupportedNotice =>
      'Biometric authentication is not supported or enrolled on this device.';

  @override
  String get biometricEnableReason =>
      'Confirm biometrics to enable quick unlock';

  @override
  String vaultLastSweptLabel(String formattedAmount) {
    return 'Last swept +$formattedAmount';
  }

  @override
  String get cycleClosedSurplusHeader => 'CYCLE CLOSED — UNSPENT SURPLUS';

  @override
  String cycleClosedSurplusHeadline(String formattedAmount) {
    return 'You saved $formattedAmount from your last budget cycle!';
  }

  @override
  String get cycleClosedSurplusBody =>
      'Sweep this surplus into your Lifetime Savings Vault to preserve your hard-earned progress.';

  @override
  String get calendarMonthStartBadge => 'Starts: 1st';

  @override
  String get calendarMonthEndBadge => 'Ends: Last Day';

  @override
  String get selectCycleStartDayHeader => 'SELECT CYCLE START DAY (1 - 31)';

  @override
  String cycleStartDayBadge(int day, String ordinal) {
    return 'Starts: $ordinal';
  }

  @override
  String get activeCycleRangeLabel => 'Active Cycle Range:';

  @override
  String get selectCycleOptionHint =>
      'Select one of the options above to configure your monthly cycle.';

  @override
  String get cycleSetupSettingsNote =>
      'You can always modify your cycle start and end days later in Settings.';

  @override
  String get preparingBackupNotice => 'Preparing Paydial backup...';

  @override
  String backupReadyNotice(String fileName) {
    return 'Backup ready: $fileName';
  }

  @override
  String get backupSnapshotCreatedOn => 'Backup snapshot created on:';

  @override
  String get restoreDataButton => 'Restore Data';

  @override
  String get createBackupSubtitle =>
      'Save complete snapshot (.json) to storage or cloud';

  @override
  String get restoreBackupSubtitle =>
      'Restore transactions, budgets, categories & presets';

  @override
  String get exportTransactionsCsvSubtitle =>
      'Download complete transaction ledger in CSV format';

  @override
  String get exportCycleSummaryCsvSubtitle =>
      'Category budget breakdown and net balance summary';

  @override
  String get pickDateShort => 'Pick date';

  @override
  String envelopeRemainingShort(String amount) {
    return '$amount left';
  }

  @override
  String envelopeOverByShort(String amount) {
    return 'Over by $amount';
  }

  @override
  String get selectCycleTitle => 'Select Budget Cycle';

  @override
  String get currentCycleBadge => 'Current';

  @override
  String get pinBackspaceTooltip => 'Delete digit';

  @override
  String get pinBiometricTooltip => 'Unlock with biometrics';

  @override
  String onboardingStepLabel(int step, int total) {
    return 'Step $step of $total';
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
      other: '$count expenses',
      one: '1 expense',
      zero: '0 expenses',
    );
    return '$_temp0';
  }

  @override
  String categoriesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categories',
      one: '1 category',
    );
    return '$_temp0';
  }

  @override
  String overspentAlert(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count categories have reached or exceeded the budget! Review your category allocations.',
      one:
          '1 category has reached or exceeded the budget! Review your category allocations.',
    );
    return '$_temp0';
  }

  @override
  String nearLimitAlert(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categories are approaching budget limit (≥ 80%).',
      one: '1 category is approaching budget limit (≥ 80%).',
    );
    return '$_temp0';
  }

  @override
  String daysRemaining(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days left',
      one: '1 day left',
    );
    return '$_temp0';
  }

  @override
  String daysLeftLabel(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'days left',
      one: 'day left',
    );
    return '$_temp0';
  }

  @override
  String forecastShortfallHeadline(String amount, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other:
          'At this pace, you\'ll run $amount short — running out $days days before payday.',
      one:
          'At this pace, you\'ll run $amount short — running out 1 day before payday.',
    );
    return '$_temp0';
  }

  @override
  String forecastCategoryEarlyWarning(String category, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$category may run out $days days early',
      one: '$category may run out 1 day early',
    );
    return '$_temp0';
  }

  @override
  String autoTuneApplyButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Apply $count changes',
      one: 'Apply 1 change',
    );
    return '$_temp0';
  }

  @override
  String autoTuneAppliedSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Updated $count budget envelopes',
      one: 'Updated 1 budget envelope',
    );
    return '$_temp0';
  }

  @override
  String autoTuneBannerText(int count, int cycles) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count budget improvements found from your last $cycles cycles',
      one: '1 budget improvement found from your last $cycles cycles',
    );
    return '$_temp0';
  }

  @override
  String matchingTransactionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions',
      one: '1 transaction',
    );
    return '$_temp0';
  }

  @override
  String showMatchingTransactions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Show $count transactions',
      one: 'Show 1 transaction',
      zero: 'No matching transactions',
    );
    return '$_temp0';
  }

  @override
  String get keepSafetyCopy => 'Keep a safety copy';

  @override
  String get keepSafetyCopySubtitle =>
      'Save your current data first so you can undo the restore';

  @override
  String get undoRestoreTitle => 'Undo last restore';

  @override
  String get undoRestoreDialogTitle => 'Undo last restore?';

  @override
  String get undoRestoreAction => 'Undo restore';

  @override
  String get undoRestoreDone => 'Restore undone. Your previous data is back.';

  @override
  String get preservePin => 'Preserve device PIN lock';

  @override
  String get preservePinSubtitle => 'Keep your currently active PIN code';

  @override
  String get enterAppPin => 'Enter App PIN';

  @override
  String get setAppPin => 'Set a 4-Digit PIN';

  @override
  String get confirmAppPin => 'Confirm Your PIN';

  @override
  String get unlockFinancesSubtitle => 'Unlock your Paydial finances';

  @override
  String get choosePinSubtitle => 'Choose a 4-digit code to protect your app';

  @override
  String get reenterPinSubtitle => 'Re-enter your 4-digit PIN';

  @override
  String get pinsDoNotMatch => 'PINs do not match. Try again.';

  @override
  String restoreCompleted(int txCount, int catCount) {
    return 'Restore completed! Restored $txCount transactions and $catCount categories.';
  }

  @override
  String previousCycleShorter(int days) {
    return 'The previous cycle was only $days days, so the totals aren\'t directly comparable.';
  }

  @override
  String undoRestoreSubtitle(String date) {
    return 'Bring back your data from before the restore on $date';
  }

  @override
  String undoRestoreDialogBody(String date) {
    return 'Your data goes back to how it was before the restore on $date, including your PIN. Anything added since that restore will be removed.';
  }

  @override
  String undoRestoreFailed(String e) {
    return 'Could not undo the restore: $e';
  }

  @override
  String incorrectPinNotice(int remaining) {
    String _temp0 = intl.Intl.pluralLogic(
      remaining,
      locale: localeName,
      other: 'Incorrect PIN. $remaining attempts remaining.',
      one: 'Incorrect PIN. 1 attempt remaining.',
    );
    return '$_temp0';
  }

  @override
  String get accountsTitle => 'Accounts & Wallets';

  @override
  String get addAccount => 'Add Account';

  @override
  String get editAccount => 'Edit Account';

  @override
  String get accountNameLabel => 'Account Name';

  @override
  String get accountTypeLabel => 'Account Type';

  @override
  String get accountTypeCash => 'Cash';

  @override
  String get accountTypeBank => 'Bank';

  @override
  String get accountTypeCard => 'Card';

  @override
  String get accountTypeWallet => 'E-Wallet';

  @override
  String get openingBalanceLabel => 'Opening Balance';

  @override
  String get transferBetweenAccounts => 'Transfer';

  @override
  String get fromAccountLabel => 'From Account';

  @override
  String get toAccountLabel => 'To Account';

  @override
  String get recentTransfers => 'Recent Transfers';

  @override
  String get noAccountsYet => 'No accounts yet';

  @override
  String get noAccountsDesc =>
      'Track balances across cash, bank cards, and wallets like InstaPay or Vodafone Cash.';

  @override
  String get transferRecordedNotice => 'Transfer recorded';

  @override
  String get sameAccountTransferError => 'Choose two different accounts';

  @override
  String get differentCurrencyTransferError =>
      'Transfers require accounts with the same currency';

  @override
  String get accountLabel => 'Account';

  @override
  String get noneAccountOption => 'None';

  @override
  String get totalAccountsBalance => 'Total Balance';

  @override
  String get archiveAccount => 'Archive';

  @override
  String get currencyLabel => 'Currency';

  @override
  String get enterAccountName => 'Please enter an account name';

  @override
  String get manageToolBills => 'Recurring';

  @override
  String get manageToolGoals => 'Goals';

  @override
  String get manageToolAccounts => 'Accounts';

  @override
  String get manageToolPresets => 'Presets';

  @override
  String get guideSkip => 'Skip';

  @override
  String get guideNext => 'Next';

  @override
  String get guideBack => 'Back';

  @override
  String get guideGetStarted => 'Get Started';

  @override
  String get guideDone => 'Done';

  @override
  String guideStepCounter(int current, int total) {
    return '$current of $total';
  }

  @override
  String get guideSlide1Title => 'Track by Your Payday Cycle';

  @override
  String get guideSlide1Body =>
      'Paydial organizes your budget around your chosen start day and calculates a live daily Safe-to-Spend pace.';

  @override
  String get guideSlide1Point1 =>
      'See remaining budget & daily pace on Dashboard';

  @override
  String get guideSlide1Point2 =>
      'Switch between past and current cycles anytime';

  @override
  String get guideSlide2Title => 'Log in Seconds';

  @override
  String get guideSlide2Body =>
      'Tap + anywhere to log expenses or income with built-in math, and save frequent items as 1-tap Presets.';

  @override
  String get guideSlide2Point1 =>
      'Built-in calculator for split or multi-item totals';

  @override
  String get guideSlide2Point2 =>
      'Delete with instant Undo if you make a mistake';

  @override
  String get guideSlide3Title => 'Envelopes, Recurring, Goals & Wallets';

  @override
  String get guideSlide3Body =>
      'Open the Manage tab to customize category budgets, track recurring bills and income, grow savings goals, and keep accounts in sync.';

  @override
  String get guideSlide3Point1 =>
      'Auto-calculated Savings envelope from leftover income';

  @override
  String get guideSlide3Point2 =>
      'Transfers between accounts never skew your budgets';

  @override
  String get guideSlide4Title => '100% Private & Smart Insights';

  @override
  String get guideSlide4Body =>
      'Everything stays encrypted on your phone with zero cloud tracking. Explore trends in Insights and create encrypted backups in Settings.';

  @override
  String get guideSlide4Point1 =>
      'Payday forecasts & spending pattern nudges offline';

  @override
  String get guideSlide4Point2 =>
      'Optional PIN, biometric lock & encrypted backups';

  @override
  String get guideTipDismissTooltip => 'Dismiss tip';

  @override
  String get guideTipDashboardTitle => 'Quick Start: Dashboard';

  @override
  String get guideTipDashboardBody =>
      'Tap + below to log your first income or expense. Your daily Safe-to-Spend updates automatically as you log.';

  @override
  String get guideTipTransactionsTitle => 'Tip: Search, Filter & Undo';

  @override
  String get guideTipTransactionsBody =>
      'Filter by category, type, or date, and delete with instant Undo if you ever slip up.';

  @override
  String get guideTipManageTitle => 'Tip: Your Financial Toolkit';

  @override
  String get guideTipManageBody =>
      'Use the top pills for Recurring, Savings Goals, Accounts, and 1-tap Presets. Tap any envelope below to adjust its cycle budget.';

  @override
  String get guideTipInsightsTitle => 'Tip: Smarter Over Time';

  @override
  String get guideTipInsightsBody =>
      'Charts, cycle comparisons, and offline spending patterns grow richer as you log transactions across cycles.';

  @override
  String get settingsAppGuideTitle => 'App Guide';

  @override
  String get settingsAppGuideSubtitle => 'Quick tour of how Paydial works';

  @override
  String get guidePreviewDailySafe => 'SAFE TO SPEND TODAY';

  @override
  String get guidePreviewCoffee => 'Coffee';

  @override
  String get guidePreviewRide => 'Ride';

  @override
  String get guidePreviewOnDevice => 'Encrypted on device';

  @override
  String get guidePreviewOfflineInsights => '100% offline insights';

  @override
  String get guideTipDashboardAction => 'Log first transaction';

  @override
  String get guideTipManageAction => 'Set up accounts';

  @override
  String get guideResetTips => 'Show tab tips again';

  @override
  String get guideResetTipsNotice => 'Tab tips restored';

  @override
  String guideDotTooltip(int step) {
    return 'Go to step $step';
  }

  @override
  String get quickAddTitle => 'Quick Add';

  @override
  String get quickAddVoiceButton => 'Voice';

  @override
  String get quickAddFabTooltip => 'Voice & text quick add';

  @override
  String get quickAddInputHint =>
      'Type or speak, e.g. \"180 Uber from Cash yesterday\"';

  @override
  String get quickAddListening => 'Listening… speak naturally';

  @override
  String get quickAddTapMicToSpeak => 'Tap mic to speak or type above';

  @override
  String get quickAddMicUnavailable =>
      'Voice input isn\'t available on this device — you can still type naturally.';

  @override
  String get quickAddMicDenied =>
      'Microphone permission denied — you can still type naturally.';

  @override
  String get quickAddMicNoMatch =>
      'Didn\'t catch that — tap the mic and try speaking again.';

  @override
  String get quickAddMicLanguageUnavailable =>
      'This speech language isn\'t installed on your device. Download it in system Speech settings or switch language.';

  @override
  String get quickAddMicNetworkError =>
      'Voice recognition needs an internet connection or an offline speech pack.';

  @override
  String get quickAddPreviewTitle => 'Preview';

  @override
  String get quickAddMissingAmount => 'Add amount';

  @override
  String get quickAddMissingCategory => 'Pick category';

  @override
  String get quickAddEditDetails => 'Edit details';

  @override
  String get quickAddSaveNow => 'Save';

  @override
  String get quickAddRefineWithAi => 'Refine with AI';

  @override
  String get quickAddAiParsing => 'Refining with AI…';

  @override
  String get quickAddModeOffline => 'Offline';

  @override
  String get quickAddModeAiReady => 'AI ready';

  @override
  String get quickAddModeAiBadge => 'Parsed with AI';

  @override
  String get quickAddAiFallbackNotice => 'AI unavailable — used offline parser';

  @override
  String quickAddSavedNotice(String amount) {
    return 'Saved $amount';
  }

  @override
  String get quickAddSpeechLangAr => 'AR';

  @override
  String get quickAddSpeechLangEn => 'EN';

  @override
  String get settingsQuickAddTitle => 'Quick Add & AI';

  @override
  String get settingsQuickAddSubtitleOffline => 'Offline voice & text parser';

  @override
  String settingsQuickAddSubtitleAi(String provider) {
    return 'Offline + $provider AI enabled';
  }

  @override
  String get quickAddSettingsSpeechSection => 'Voice Recognition';

  @override
  String get quickAddSettingsSpeechLanguage => 'Speech language';

  @override
  String get quickAddSpeechLocaleAuto => 'Match app language';

  @override
  String get quickAddSpeechLocaleArEg => 'Arabic (Egypt)';

  @override
  String get quickAddSpeechLocaleArSa => 'Arabic (Saudi Arabia)';

  @override
  String get quickAddSpeechLocaleEnUs => 'English (US)';

  @override
  String get quickAddSettingsAiSection => 'Optional AI Enhancement (BYOK)';

  @override
  String get quickAddSettingsProviderLabel => 'AI Provider';

  @override
  String quickAddSettingsAiToggleTitle(String provider) {
    return 'Enable $provider AI';
  }

  @override
  String get quickAddSettingsAiToggleSubtitle =>
      'Improves complex Arabic dialect and ambiguous phrasing when offline parsing isn\'t sure.';

  @override
  String quickAddSettingsPrivacyBody(String provider) {
    return 'Privacy first: only the sentence you enter plus your category and account names are sent to $provider. Balances, amounts history, and your database never leave your phone. Your API key is stored encrypted on this device and never included in backups.';
  }

  @override
  String quickAddSettingsApiKeyLabel(String provider) {
    return '$provider API key';
  }

  @override
  String get quickAddSettingsApiKeySaved =>
      'API key saved securely on this device';

  @override
  String get quickAddSettingsSaveKey => 'Save key';

  @override
  String get quickAddSettingsTestKey => 'Test key';

  @override
  String get quickAddSettingsRemoveKey => 'Remove key';

  @override
  String get quickAddSettingsTesting => 'Testing connection…';

  @override
  String quickAddSettingsTestSuccess(String provider) {
    return 'Connected to $provider successfully';
  }

  @override
  String get quickAddSettingsTestFailed =>
      'Couldn\'t verify key. Check your key and internet connection.';

  @override
  String get quickAddSettingsKeyRemoved => 'API key removed and AI disabled';

  @override
  String get manageCyclesTitle => 'Manage Cycles';

  @override
  String get manageCyclesSubtitle =>
      'View recorded cycles and remove cycle data';

  @override
  String get manageCyclesInfoBanner =>
      'Deleting a past cycle removes all of its records and removes it from history. Clearing the current cycle removes its records and resets budgets to defaults.';

  @override
  String get manageCyclesNoActivity => 'No activity recorded';

  @override
  String manageCyclesTransactionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions',
      one: '1 transaction',
    );
    return '$_temp0';
  }

  @override
  String manageCyclesTransfersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transfers',
      one: '1 transfer',
    );
    return '$_temp0';
  }

  @override
  String manageCyclesRecurringCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recurring records',
      one: '1 recurring record',
    );
    return '$_temp0';
  }

  @override
  String manageCyclesSweepsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count savings sweeps',
      one: '1 savings sweep',
    );
    return '$_temp0';
  }

  @override
  String get clearCycleAction => 'Clear data';

  @override
  String get deleteCycleAction => 'Delete';

  @override
  String get deleteCycleDialogTitle => 'Delete cycle?';

  @override
  String get clearCycleDialogTitle => 'Clear current cycle?';

  @override
  String deleteCycleDialogLead(String range) {
    return 'Are you sure you want to delete $range? This will permanently remove:';
  }

  @override
  String clearCycleDialogLead(String range) {
    return 'Are you sure you want to clear $range? This will reset budgets to defaults and permanently remove:';
  }

  @override
  String get deleteCycleBudgetsBullet =>
      'Custom category budgets, alerts, and cycle history entry';

  @override
  String get clearCycleBudgetsBullet =>
      'Custom category budgets and alerts (reset to defaults)';

  @override
  String get deleteCycleCannotUndo => 'This action cannot be undone.';

  @override
  String get deleteCycleConfirmButton => 'Delete cycle';

  @override
  String get clearCycleConfirmButton => 'Clear cycle';

  @override
  String get cycleDeletedSnackbar => 'Cycle data removed.';

  @override
  String get cycleClearedSnackbar => 'Current cycle cleared and reset.';
}
