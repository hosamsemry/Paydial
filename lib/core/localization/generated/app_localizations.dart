import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Paydial'**
  String get appName;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @update.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get update;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @confirmAndContinue.
  ///
  /// In en, this message translates to:
  /// **'Confirm & Continue'**
  String get confirmAndContinue;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @dismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dismiss;

  /// No description provided for @manage.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get manage;

  /// No description provided for @summary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get summary;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get viewAll;

  /// No description provided for @newLabel.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newLabel;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @recorded.
  ///
  /// In en, this message translates to:
  /// **'Recorded'**
  String get recorded;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load data. Please try again.'**
  String get somethingWentWrong;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @uncategorized.
  ///
  /// In en, this message translates to:
  /// **'Uncategorized'**
  String get uncategorized;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @expenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get expenses;

  /// No description provided for @income.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get income;

  /// No description provided for @expense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get expense;

  /// No description provided for @cycleLabel.
  ///
  /// In en, this message translates to:
  /// **'Cycle:'**
  String get cycleLabel;

  /// No description provided for @allCategories.
  ///
  /// In en, this message translates to:
  /// **'All Categories'**
  String get allCategories;

  /// No description provided for @noCategoriesYet.
  ///
  /// In en, this message translates to:
  /// **'No categories created yet.'**
  String get noCategoriesYet;

  /// No description provided for @noTransactionsYet.
  ///
  /// In en, this message translates to:
  /// **'No transactions yet.'**
  String get noTransactionsYet;

  /// No description provided for @filterOptions.
  ///
  /// In en, this message translates to:
  /// **'Filter Options'**
  String get filterOptions;

  /// No description provided for @closeSearch.
  ///
  /// In en, this message translates to:
  /// **'Close Search'**
  String get closeSearch;

  /// No description provided for @searchNotes.
  ///
  /// In en, this message translates to:
  /// **'Search Notes'**
  String get searchNotes;

  /// No description provided for @dateRange.
  ///
  /// In en, this message translates to:
  /// **'Date Range'**
  String get dateRange;

  /// No description provided for @filtersCleared.
  ///
  /// In en, this message translates to:
  /// **'Filters cleared'**
  String get filtersCleared;

  /// No description provided for @spentPrefix.
  ///
  /// In en, this message translates to:
  /// **'Spent: {amt}'**
  String spentPrefix(String amt);

  /// No description provided for @incomePrefix.
  ///
  /// In en, this message translates to:
  /// **'Income: {amt}'**
  String incomePrefix(String amt);

  /// No description provided for @navDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get navDashboard;

  /// No description provided for @navTransactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get navTransactions;

  /// No description provided for @navBudgets.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get navBudgets;

  /// No description provided for @navInsights.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get navInsights;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Paydial'**
  String get welcomeTitle;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your preferred language to continue'**
  String get welcomeSubtitle;

  /// No description provided for @languageSelectInstruction.
  ///
  /// In en, this message translates to:
  /// **'You can change the language anytime in Settings'**
  String get languageSelectInstruction;

  /// No description provided for @setupCycleTitle.
  ///
  /// In en, this message translates to:
  /// **'Determine Budget Cycle'**
  String get setupCycleTitle;

  /// No description provided for @setupCycleDescription.
  ///
  /// In en, this message translates to:
  /// **'Determine your monthly budget cycle start and end days to begin tracking your finances.'**
  String get setupCycleDescription;

  /// No description provided for @calendarMonth.
  ///
  /// In en, this message translates to:
  /// **'Calendar Month'**
  String get calendarMonth;

  /// No description provided for @calendarMonthSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Runs from the 1st to the last day of each month'**
  String get calendarMonthSubtitle;

  /// No description provided for @customPaydayCycle.
  ///
  /// In en, this message translates to:
  /// **'Custom Payday Cycle'**
  String get customPaydayCycle;

  /// No description provided for @customPaydayCycleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Starts on your payday and ends the day before next payday'**
  String get customPaydayCycleSubtitle;

  /// No description provided for @cycleStartDayLabel.
  ///
  /// In en, this message translates to:
  /// **'Monthly Cycle Start Day'**
  String get cycleStartDayLabel;

  /// No description provided for @cycleSummaryPreview.
  ///
  /// In en, this message translates to:
  /// **'Cycle: Day {day} to Day {endDay} of following month'**
  String cycleSummaryPreview(int day, int endDay);

  /// No description provided for @currentBudgetCycle.
  ///
  /// In en, this message translates to:
  /// **'CURRENT BUDGET CYCLE'**
  String get currentBudgetCycle;

  /// No description provided for @pastBudgetCycle.
  ///
  /// In en, this message translates to:
  /// **'PAST BUDGET CYCLE'**
  String get pastBudgetCycle;

  /// No description provided for @previousCycleTooltip.
  ///
  /// In en, this message translates to:
  /// **'Previous cycle'**
  String get previousCycleTooltip;

  /// No description provided for @nextCycleTooltip.
  ///
  /// In en, this message translates to:
  /// **'Next cycle'**
  String get nextCycleTooltip;

  /// No description provided for @cycleCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get cycleCompleted;

  /// No description provided for @avgDailySpend.
  ///
  /// In en, this message translates to:
  /// **'AVG / DAY'**
  String get avgDailySpend;

  /// No description provided for @cycleDaysCount.
  ///
  /// In en, this message translates to:
  /// **'{days} days'**
  String cycleDaysCount(int days);

  /// No description provided for @totalBudget.
  ///
  /// In en, this message translates to:
  /// **'Total Budget'**
  String get totalBudget;

  /// No description provided for @spent.
  ///
  /// In en, this message translates to:
  /// **'Spent'**
  String get spent;

  /// No description provided for @remaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get remaining;

  /// No description provided for @remainingBudget.
  ///
  /// In en, this message translates to:
  /// **'REMAINING BUDGET'**
  String get remainingBudget;

  /// No description provided for @ofTotal.
  ///
  /// In en, this message translates to:
  /// **'of {total}'**
  String ofTotal(String total);

  /// No description provided for @safeDailySpend.
  ///
  /// In en, this message translates to:
  /// **'Safe Daily Spend'**
  String get safeDailySpend;

  /// No description provided for @safeDailySpendSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Recommended daily pace to stay on budget'**
  String get safeDailySpendSubtitle;

  /// No description provided for @overDailyPaceBadge.
  ///
  /// In en, this message translates to:
  /// **'⚠️ Over pace (+{amt})'**
  String overDailyPaceBadge(String amt);

  /// No description provided for @safeDailyPaceBadge.
  ///
  /// In en, this message translates to:
  /// **'Safe: ~{amt}/d'**
  String safeDailyPaceBadge(String amt);

  /// No description provided for @onTrack.
  ///
  /// In en, this message translates to:
  /// **'On Track'**
  String get onTrack;

  /// No description provided for @pacingFast.
  ///
  /// In en, this message translates to:
  /// **'Pacing Fast'**
  String get pacingFast;

  /// No description provided for @overBudget.
  ///
  /// In en, this message translates to:
  /// **'Over Budget'**
  String get overBudget;

  /// No description provided for @todaysSpending.
  ///
  /// In en, this message translates to:
  /// **'TODAY\'S SPENDING'**
  String get todaysSpending;

  /// No description provided for @cycleSpent.
  ///
  /// In en, this message translates to:
  /// **'CYCLE SPENT'**
  String get cycleSpent;

  /// No description provided for @overDailyPace.
  ///
  /// In en, this message translates to:
  /// **'Over daily pace'**
  String get overDailyPace;

  /// No description provided for @safeLeft.
  ///
  /// In en, this message translates to:
  /// **'{amt} safe left'**
  String safeLeft(String amt);

  /// No description provided for @noSpendingToday.
  ///
  /// In en, this message translates to:
  /// **'No expenses logged today'**
  String get noSpendingToday;

  /// No description provided for @categoryBudgets.
  ///
  /// In en, this message translates to:
  /// **'CATEGORY BUDGETS'**
  String get categoryBudgets;

  /// No description provided for @recentTransactions.
  ///
  /// In en, this message translates to:
  /// **'Recent Transactions'**
  String get recentTransactions;

  /// No description provided for @quickPresets.
  ///
  /// In en, this message translates to:
  /// **'QUICK PRESETS'**
  String get quickPresets;

  /// No description provided for @addedPresetNotice.
  ///
  /// In en, this message translates to:
  /// **'Added \"{title}\" ({amount})'**
  String addedPresetNotice(String title, String amount);

  /// No description provided for @percentOfBudget.
  ///
  /// In en, this message translates to:
  /// **'{pct}% of budget'**
  String percentOfBudget(String pct);

  /// No description provided for @noBudgetSetShort.
  ///
  /// In en, this message translates to:
  /// **'No budget set'**
  String get noBudgetSetShort;

  /// No description provided for @lifetimeSavingsVault.
  ///
  /// In en, this message translates to:
  /// **'Lifetime Savings Vault'**
  String get lifetimeSavingsVault;

  /// No description provided for @vaultAccumulatedBalance.
  ///
  /// In en, this message translates to:
  /// **'Accumulated surplus saved across all cycles'**
  String get vaultAccumulatedBalance;

  /// No description provided for @lastSweptNotice.
  ///
  /// In en, this message translates to:
  /// **'+{amount} swept on {date}'**
  String lastSweptNotice(String amount, String date);

  /// No description provided for @cycleCloseoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Cycle Closeout: Great Job!'**
  String get cycleCloseoutTitle;

  /// No description provided for @cycleCloseoutMessage.
  ///
  /// In en, this message translates to:
  /// **'You completed ({range}) with a surplus of {surplus}! Tap to sweep into your vault.'**
  String cycleCloseoutMessage(String range, String surplus);

  /// No description provided for @sweepToVault.
  ///
  /// In en, this message translates to:
  /// **'Sweep to Vault'**
  String get sweepToVault;

  /// No description provided for @sweptSuccess.
  ///
  /// In en, this message translates to:
  /// **'Swept {amount} into Savings Vault!'**
  String sweptSuccess(String amount);

  /// No description provided for @deposit.
  ///
  /// In en, this message translates to:
  /// **'Deposit'**
  String get deposit;

  /// No description provided for @withdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get withdraw;

  /// No description provided for @manageSavingsVault.
  ///
  /// In en, this message translates to:
  /// **'Manage Savings Vault'**
  String get manageSavingsVault;

  /// No description provided for @depositDescription.
  ///
  /// In en, this message translates to:
  /// **'Add external or cash savings directly to the vault'**
  String get depositDescription;

  /// No description provided for @withdrawDescription.
  ///
  /// In en, this message translates to:
  /// **'Withdraw funds for emergency expenses or planned goals'**
  String get withdrawDescription;

  /// No description provided for @cannotWithdrawOverdraft.
  ///
  /// In en, this message translates to:
  /// **'Cannot withdraw more than available vault balance'**
  String get cannotWithdrawOverdraft;

  /// No description provided for @autoBalancedBadge.
  ///
  /// In en, this message translates to:
  /// **'Auto-balanced'**
  String get autoBalancedBadge;

  /// No description provided for @savingsCategoryName.
  ///
  /// In en, this message translates to:
  /// **'Savings'**
  String get savingsCategoryName;

  /// No description provided for @searchNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Search notes...'**
  String get searchNotesHint;

  /// No description provided for @noTransactionsFound.
  ///
  /// In en, this message translates to:
  /// **'No transactions found for this cycle.'**
  String get noTransactionsFound;

  /// No description provided for @addTransaction.
  ///
  /// In en, this message translates to:
  /// **'Add Transaction'**
  String get addTransaction;

  /// No description provided for @editTransaction.
  ///
  /// In en, this message translates to:
  /// **'Edit Transaction'**
  String get editTransaction;

  /// No description provided for @amountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amountLabel;

  /// No description provided for @amountHint.
  ///
  /// In en, this message translates to:
  /// **'0.00 or math like 50+20*2'**
  String get amountHint;

  /// No description provided for @mathPreview.
  ///
  /// In en, this message translates to:
  /// **'Evaluates to:'**
  String get mathPreview;

  /// No description provided for @categoryLabelRequired.
  ///
  /// In en, this message translates to:
  /// **'Category (Required)'**
  String get categoryLabelRequired;

  /// No description provided for @categoryLabelOptional.
  ///
  /// In en, this message translates to:
  /// **'Category (Optional)'**
  String get categoryLabelOptional;

  /// No description provided for @transactionDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get transactionDate;

  /// No description provided for @noteOptional.
  ///
  /// In en, this message translates to:
  /// **'Note (Optional)'**
  String get noteOptional;

  /// No description provided for @noteHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Weekly family groceries'**
  String get noteHint;

  /// No description provided for @updateTransactionButton.
  ///
  /// In en, this message translates to:
  /// **'Update Transaction'**
  String get updateTransactionButton;

  /// No description provided for @saveTransactionButton.
  ///
  /// In en, this message translates to:
  /// **'Save Transaction'**
  String get saveTransactionButton;

  /// No description provided for @newExpenseCategory.
  ///
  /// In en, this message translates to:
  /// **'New Expense Category'**
  String get newExpenseCategory;

  /// No description provided for @newIncomeCategory.
  ///
  /// In en, this message translates to:
  /// **'New Income Category'**
  String get newIncomeCategory;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get nameRequired;

  /// No description provided for @enterValidAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount'**
  String get enterValidAmount;

  /// No description provided for @amountCannotBeNegative.
  ///
  /// In en, this message translates to:
  /// **'Amount cannot be negative'**
  String get amountCannotBeNegative;

  /// No description provided for @enterValidAmountOrExpr.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount or expression (e.g. 45 + 30)'**
  String get enterValidAmountOrExpr;

  /// No description provided for @selectCategoryForExpense.
  ///
  /// In en, this message translates to:
  /// **'Please select a category for this expense'**
  String get selectCategoryForExpense;

  /// No description provided for @deletedTransactionNotice.
  ///
  /// In en, this message translates to:
  /// **'Deleted {name} ({amount})'**
  String deletedTransactionNotice(String name, String amount);

  /// No description provided for @budgetsAndInsights.
  ///
  /// In en, this message translates to:
  /// **'Budgets & Insights'**
  String get budgetsAndInsights;

  /// No description provided for @tabCycleBudgets.
  ///
  /// In en, this message translates to:
  /// **'Cycle Budgets'**
  String get tabCycleBudgets;

  /// No description provided for @tabCategories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get tabCategories;

  /// No description provided for @tabInsights.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get tabInsights;

  /// No description provided for @expenseEnvelopes.
  ///
  /// In en, this message translates to:
  /// **'Expense Envelopes'**
  String get expenseEnvelopes;

  /// No description provided for @incomeSources.
  ///
  /// In en, this message translates to:
  /// **'Income Sources'**
  String get incomeSources;

  /// No description provided for @defaultAllocationText.
  ///
  /// In en, this message translates to:
  /// **'Default: {amt}'**
  String defaultAllocationText(String amt);

  /// No description provided for @expectedIncomeText.
  ///
  /// In en, this message translates to:
  /// **'Default: {amt}'**
  String expectedIncomeText(String amt);

  /// No description provided for @editEnvelope.
  ///
  /// In en, this message translates to:
  /// **'Edit Envelope'**
  String get editEnvelope;

  /// No description provided for @allSections.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allSections;

  /// No description provided for @cashFlowTrendSection.
  ///
  /// In en, this message translates to:
  /// **'Cash Flow'**
  String get cashFlowTrendSection;

  /// No description provided for @categoryDistributionSection.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categoryDistributionSection;

  /// No description provided for @cycleOverCycleSection.
  ///
  /// In en, this message translates to:
  /// **'MoM Comparison'**
  String get cycleOverCycleSection;

  /// No description provided for @budgetVsActualSection.
  ///
  /// In en, this message translates to:
  /// **'Budget vs Actual'**
  String get budgetVsActualSection;

  /// No description provided for @budgetCycleLabel.
  ///
  /// In en, this message translates to:
  /// **'Budget Cycle:'**
  String get budgetCycleLabel;

  /// No description provided for @editBudget.
  ///
  /// In en, this message translates to:
  /// **'Edit Budget'**
  String get editBudget;

  /// No description provided for @editBudgetForCategory.
  ///
  /// In en, this message translates to:
  /// **'Edit Budget: {name}'**
  String editBudgetForCategory(String name);

  /// No description provided for @budgetedAmount.
  ///
  /// In en, this message translates to:
  /// **'Budgeted Amount'**
  String get budgetedAmount;

  /// No description provided for @updateDefaultAllocationForFuture.
  ///
  /// In en, this message translates to:
  /// **'Also update default allocation for future cycles'**
  String get updateDefaultAllocationForFuture;

  /// No description provided for @cycleAppliesUpcomingNote.
  ///
  /// In en, this message translates to:
  /// **'This new amount will apply to this cycle AND all future cycles.'**
  String get cycleAppliesUpcomingNote;

  /// No description provided for @cycleAppliesCurrentOnlyNote.
  ///
  /// In en, this message translates to:
  /// **'This change affects only this cycle ({label}). Future cycles will use your category default.'**
  String cycleAppliesCurrentOnlyNote(String label);

  /// No description provided for @noExpenseCategoriesFound.
  ///
  /// In en, this message translates to:
  /// **'No expense categories found'**
  String get noExpenseCategoriesFound;

  /// No description provided for @createCategoriesToTrackDesc.
  ///
  /// In en, this message translates to:
  /// **'Create categories to track your spending against monthly budgets.'**
  String get createCategoriesToTrackDesc;

  /// No description provided for @addAnotherCategory.
  ///
  /// In en, this message translates to:
  /// **'Add Another Category'**
  String get addAnotherCategory;

  /// No description provided for @percentUsed.
  ///
  /// In en, this message translates to:
  /// **'{pct}% used'**
  String percentUsed(String pct);

  /// No description provided for @noBudgetSet.
  ///
  /// In en, this message translates to:
  /// **'No budget set (Spending exceeds budget)'**
  String get noBudgetSet;

  /// No description provided for @overspent.
  ///
  /// In en, this message translates to:
  /// **'Overspent'**
  String get overspent;

  /// No description provided for @nearLimit.
  ///
  /// In en, this message translates to:
  /// **'Near limit'**
  String get nearLimit;

  /// No description provided for @addCategory.
  ///
  /// In en, this message translates to:
  /// **'Add Category'**
  String get addCategory;

  /// No description provided for @addExpenseCategory.
  ///
  /// In en, this message translates to:
  /// **'Add Expense Category'**
  String get addExpenseCategory;

  /// No description provided for @addIncomeCategory.
  ///
  /// In en, this message translates to:
  /// **'Add Income Category'**
  String get addIncomeCategory;

  /// No description provided for @categoryNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Category Name'**
  String get categoryNameLabel;

  /// No description provided for @expenseCategoryNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Expense Category Name'**
  String get expenseCategoryNameLabel;

  /// No description provided for @incomeCategoryNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Income Category Name'**
  String get incomeCategoryNameLabel;

  /// No description provided for @defaultBudgetDesc.
  ///
  /// In en, this message translates to:
  /// **'Default monthly budget for future cycles'**
  String get defaultBudgetDesc;

  /// No description provided for @defaultIncomeDesc.
  ///
  /// In en, this message translates to:
  /// **'Pre-fills when logging this income. Does not add to your balance.'**
  String get defaultIncomeDesc;

  /// No description provided for @editingDefaultBudgetNote.
  ///
  /// In en, this message translates to:
  /// **'Editing the default allocation applies to upcoming cycles. To modify this month\'s budget, use the Budgets tab.'**
  String get editingDefaultBudgetNote;

  /// No description provided for @editCategoryName.
  ///
  /// In en, this message translates to:
  /// **'Edit \"{name}\"'**
  String editCategoryName(String name);

  /// No description provided for @deleteCategoryName.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"?'**
  String deleteCategoryName(String name);

  /// No description provided for @deleteCategoryConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this category?'**
  String get deleteCategoryConfirmTitle;

  /// No description provided for @deleteCategoryConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this category?\n\nExisting transactions will remain in your history with the category name preserved.'**
  String get deleteCategoryConfirmBody;

  /// No description provided for @tabExpenseCategories.
  ///
  /// In en, this message translates to:
  /// **'Expense Categories'**
  String get tabExpenseCategories;

  /// No description provided for @tabIncomeCategories.
  ///
  /// In en, this message translates to:
  /// **'Income Categories'**
  String get tabIncomeCategories;

  /// No description provided for @noExpenseCategories.
  ///
  /// In en, this message translates to:
  /// **'No Expense Categories'**
  String get noExpenseCategories;

  /// No description provided for @noIncomeCategories.
  ///
  /// In en, this message translates to:
  /// **'No Income Categories'**
  String get noIncomeCategories;

  /// No description provided for @noExpenseCategoriesDesc.
  ///
  /// In en, this message translates to:
  /// **'Add categories to allocate budgets and track your expenses.'**
  String get noExpenseCategoriesDesc;

  /// No description provided for @noIncomeCategoriesDesc.
  ///
  /// In en, this message translates to:
  /// **'Add income categories to track your salary, bonuses, or freelance income.'**
  String get noIncomeCategoriesDesc;

  /// No description provided for @addFirstExpenseCategory.
  ///
  /// In en, this message translates to:
  /// **'Add First Expense Category'**
  String get addFirstExpenseCategory;

  /// No description provided for @addFirstIncomeCategory.
  ///
  /// In en, this message translates to:
  /// **'Add First Income Category'**
  String get addFirstIncomeCategory;

  /// No description provided for @defaultBudgetPrefix.
  ///
  /// In en, this message translates to:
  /// **'Default Budget: {amt}'**
  String defaultBudgetPrefix(String amt);

  /// No description provided for @expectedIncomePrefix.
  ///
  /// In en, this message translates to:
  /// **'Default Amount: {amt}'**
  String expectedIncomePrefix(String amt);

  /// No description provided for @autoFilledFromCategory.
  ///
  /// In en, this message translates to:
  /// **'Auto-filled from {category} · tap to edit'**
  String autoFilledFromCategory(String category);

  /// No description provided for @incomeCategorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Income Category'**
  String get incomeCategorySubtitle;

  /// No description provided for @cycleSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Cycle Summary'**
  String get cycleSummaryTitle;

  /// No description provided for @budgetCyclePeriod.
  ///
  /// In en, this message translates to:
  /// **'Budget Cycle Period'**
  String get budgetCyclePeriod;

  /// No description provided for @totalIncomeLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Income'**
  String get totalIncomeLabel;

  /// No description provided for @totalExpensesLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Expenses'**
  String get totalExpensesLabel;

  /// No description provided for @totalBudgetedLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Budgeted'**
  String get totalBudgetedLabel;

  /// No description provided for @plannedSavingsLabel.
  ///
  /// In en, this message translates to:
  /// **'Planned Savings'**
  String get plannedSavingsLabel;

  /// No description provided for @overspentCategoriesLabel.
  ///
  /// In en, this message translates to:
  /// **'Overspent Categories'**
  String get overspentCategoriesLabel;

  /// No description provided for @overspentShortLabel.
  ///
  /// In en, this message translates to:
  /// **'Overspent'**
  String get overspentShortLabel;

  /// No description provided for @budgetBalanceAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Budget Balance Analysis'**
  String get budgetBalanceAnalysis;

  /// No description provided for @positiveUnusedTotal.
  ///
  /// In en, this message translates to:
  /// **'Positive Unused Total'**
  String get positiveUnusedTotal;

  /// No description provided for @positiveUnusedDesc.
  ///
  /// In en, this message translates to:
  /// **'Sum of non-overspent remaining budgets'**
  String get positiveUnusedDesc;

  /// No description provided for @netRemainingTotalLabel.
  ///
  /// In en, this message translates to:
  /// **'Net Remaining Total'**
  String get netRemainingTotalLabel;

  /// No description provided for @netRemainingDesc.
  ///
  /// In en, this message translates to:
  /// **'After deducting category overspending'**
  String get netRemainingDesc;

  /// No description provided for @perCategoryBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Per-Category Breakdown'**
  String get perCategoryBreakdown;

  /// No description provided for @colCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get colCategory;

  /// No description provided for @colBudget.
  ///
  /// In en, this message translates to:
  /// **'Budget'**
  String get colBudget;

  /// No description provided for @colSpent.
  ///
  /// In en, this message translates to:
  /// **'Spent'**
  String get colSpent;

  /// No description provided for @colRemaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get colRemaining;

  /// No description provided for @quickTransactionPresets.
  ///
  /// In en, this message translates to:
  /// **'Quick Transaction Presets'**
  String get quickTransactionPresets;

  /// No description provided for @noPresetsCreatedYet.
  ///
  /// In en, this message translates to:
  /// **'No Presets Created Yet'**
  String get noPresetsCreatedYet;

  /// No description provided for @presetsDescription.
  ///
  /// In en, this message translates to:
  /// **'Create custom 1-tap shortcuts for repetitive expenses or recurring income like Coffee, Metro, or Salary.'**
  String get presetsDescription;

  /// No description provided for @createFirstPreset.
  ///
  /// In en, this message translates to:
  /// **'Create First Preset'**
  String get createFirstPreset;

  /// No description provided for @addPresetTooltip.
  ///
  /// In en, this message translates to:
  /// **'Add Preset'**
  String get addPresetTooltip;

  /// No description provided for @newQuickPreset.
  ///
  /// In en, this message translates to:
  /// **'New Quick Preset'**
  String get newQuickPreset;

  /// No description provided for @editQuickPreset.
  ///
  /// In en, this message translates to:
  /// **'Edit Preset'**
  String get editQuickPreset;

  /// No description provided for @presetTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Preset Title'**
  String get presetTitleLabel;

  /// No description provided for @presetTitleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Morning Espresso, Metro Ticket'**
  String get presetTitleHint;

  /// No description provided for @noCategory.
  ///
  /// In en, this message translates to:
  /// **'No Category'**
  String get noCategory;

  /// No description provided for @defaultNoteOptional.
  ///
  /// In en, this message translates to:
  /// **'Default Note (Optional)'**
  String get defaultNoteOptional;

  /// No description provided for @titleRequired.
  ///
  /// In en, this message translates to:
  /// **'Title is required'**
  String get titleRequired;

  /// No description provided for @enterAmountGreaterThanZero.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount greater than 0'**
  String get enterAmountGreaterThanZero;

  /// No description provided for @deletedPresetNotice.
  ///
  /// In en, this message translates to:
  /// **'Deleted preset \"{title}\"'**
  String deletedPresetNotice(String title);

  /// No description provided for @savingsGoalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Savings goals'**
  String get savingsGoalsTitle;

  /// No description provided for @newGoal.
  ///
  /// In en, this message translates to:
  /// **'New goal'**
  String get newGoal;

  /// No description provided for @editGoal.
  ///
  /// In en, this message translates to:
  /// **'Edit goal'**
  String get editGoal;

  /// No description provided for @vaultTotal.
  ///
  /// In en, this message translates to:
  /// **'Vault total'**
  String get vaultTotal;

  /// No description provided for @unassignedSavings.
  ///
  /// In en, this message translates to:
  /// **'Unassigned'**
  String get unassignedSavings;

  /// No description provided for @unassignedHint.
  ///
  /// In en, this message translates to:
  /// **'Savings not given to a goal yet.'**
  String get unassignedHint;

  /// No description provided for @addMoney.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addMoney;

  /// No description provided for @takeOutMoney.
  ///
  /// In en, this message translates to:
  /// **'Take out'**
  String get takeOutMoney;

  /// No description provided for @moveMoney.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get moveMoney;

  /// No description provided for @goalsSectionHint.
  ///
  /// In en, this message translates to:
  /// **'Drag to reorder. At cycle close, the top goal is filled first.'**
  String get goalsSectionHint;

  /// No description provided for @achievedGoals.
  ///
  /// In en, this message translates to:
  /// **'Achieved'**
  String get achievedGoals;

  /// No description provided for @noGoalsYet.
  ///
  /// In en, this message translates to:
  /// **'Give your savings a purpose'**
  String get noGoalsYet;

  /// No description provided for @noGoalsDescription.
  ///
  /// In en, this message translates to:
  /// **'Create goals like Eid, a car or an emergency fund. When each cycle closes, the surplus fills their monthly plans first.'**
  String get noGoalsDescription;

  /// No description provided for @createFirstGoal.
  ///
  /// In en, this message translates to:
  /// **'Create your first goal'**
  String get createFirstGoal;

  /// No description provided for @goalProgress.
  ///
  /// In en, this message translates to:
  /// **'{saved} of {target}'**
  String goalProgress(String saved, String target);

  /// No description provided for @goalOnTrack.
  ///
  /// In en, this message translates to:
  /// **'On track'**
  String get goalOnTrack;

  /// No description provided for @goalBehind.
  ///
  /// In en, this message translates to:
  /// **'Behind'**
  String get goalBehind;

  /// No description provided for @goalAchieved.
  ///
  /// In en, this message translates to:
  /// **'Achieved'**
  String get goalAchieved;

  /// No description provided for @goalNeedsPerCycle.
  ///
  /// In en, this message translates to:
  /// **'Needs {amount} a cycle to reach it by {date}'**
  String goalNeedsPerCycle(String amount, String date);

  /// No description provided for @goalProjection.
  ///
  /// In en, this message translates to:
  /// **'At this pace: {date}'**
  String goalProjection(String date);

  /// No description provided for @goalNoPaceYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing saved recently'**
  String get goalNoPaceYet;

  /// No description provided for @goalPlanLine.
  ///
  /// In en, this message translates to:
  /// **'Plan: {amount} a cycle'**
  String goalPlanLine(String amount);

  /// No description provided for @goalNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Goal name'**
  String get goalNameLabel;

  /// No description provided for @goalNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Eid, Car, Emergency fund'**
  String get goalNameHint;

  /// No description provided for @goalTargetLabel.
  ///
  /// In en, this message translates to:
  /// **'Target amount'**
  String get goalTargetLabel;

  /// No description provided for @goalTargetDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Target date (optional)'**
  String get goalTargetDateLabel;

  /// No description provided for @noTargetDate.
  ///
  /// In en, this message translates to:
  /// **'No date'**
  String get noTargetDate;

  /// No description provided for @clearDate.
  ///
  /// In en, this message translates to:
  /// **'Clear date'**
  String get clearDate;

  /// No description provided for @goalMonthlyPlanLabel.
  ///
  /// In en, this message translates to:
  /// **'Plan per cycle (optional)'**
  String get goalMonthlyPlanLabel;

  /// No description provided for @goalMonthlyPlanHelper.
  ///
  /// In en, this message translates to:
  /// **'What this goal takes from each cycle\'s surplus.'**
  String get goalMonthlyPlanHelper;

  /// No description provided for @goalSuggestPlan.
  ///
  /// In en, this message translates to:
  /// **'Use {amount}'**
  String goalSuggestPlan(String amount);

  /// No description provided for @goalStartingAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Start with money from Unassigned'**
  String get goalStartingAmountLabel;

  /// No description provided for @availableAmount.
  ///
  /// In en, this message translates to:
  /// **'Available: {amount}'**
  String availableAmount(String amount);

  /// No description provided for @goalIconLabel.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get goalIconLabel;

  /// No description provided for @targetMustBePositive.
  ///
  /// In en, this message translates to:
  /// **'Enter a target greater than 0'**
  String get targetMustBePositive;

  /// No description provided for @amountExceedsAvailable.
  ///
  /// In en, this message translates to:
  /// **'That is more than is available'**
  String get amountExceedsAvailable;

  /// No description provided for @addMoneyTo.
  ///
  /// In en, this message translates to:
  /// **'Add to \"{name}\"'**
  String addMoneyTo(String name);

  /// No description provided for @takeOutFrom.
  ///
  /// In en, this message translates to:
  /// **'Take out of \"{name}\"'**
  String takeOutFrom(String name);

  /// No description provided for @moveFrom.
  ///
  /// In en, this message translates to:
  /// **'Move from \"{name}\"'**
  String moveFrom(String name);

  /// No description provided for @moveToLabel.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get moveToLabel;

  /// No description provided for @takeOutHint.
  ///
  /// In en, this message translates to:
  /// **'Taking savings out does not count as spending in your cycle budget.'**
  String get takeOutHint;

  /// No description provided for @savedToNotice.
  ///
  /// In en, this message translates to:
  /// **'Added {amount} to \"{name}\"'**
  String savedToNotice(String amount, String name);

  /// No description provided for @tookOutNotice.
  ///
  /// In en, this message translates to:
  /// **'Took {amount} out of \"{name}\"'**
  String tookOutNotice(String amount, String name);

  /// No description provided for @movedNotice.
  ///
  /// In en, this message translates to:
  /// **'Moved {amount} to \"{name}\"'**
  String movedNotice(String amount, String name);

  /// No description provided for @undoNotPossible.
  ///
  /// In en, this message translates to:
  /// **'Can\'t undo: that money has already been moved or spent.'**
  String get undoNotPossible;

  /// No description provided for @deleteGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"?'**
  String deleteGoalTitle(String name);

  /// No description provided for @deleteGoalBody.
  ///
  /// In en, this message translates to:
  /// **'{amount} goes back to Unassigned. Its history is kept.'**
  String deleteGoalBody(String amount);

  /// No description provided for @goalDeletedNotice.
  ///
  /// In en, this message translates to:
  /// **'Deleted \"{name}\"'**
  String goalDeletedNotice(String name);

  /// No description provided for @goalReachedTitle.
  ///
  /// In en, this message translates to:
  /// **'You reached \"{name}\"!'**
  String goalReachedTitle(String name);

  /// No description provided for @goalReachedBody.
  ///
  /// In en, this message translates to:
  /// **'You saved {amount}. Well done!'**
  String goalReachedBody(String amount);

  /// No description provided for @great.
  ///
  /// In en, this message translates to:
  /// **'Great'**
  String get great;

  /// No description provided for @savingsHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get savingsHistory;

  /// No description provided for @noSavingsHistory.
  ///
  /// In en, this message translates to:
  /// **'No activity yet.'**
  String get noSavingsHistory;

  /// No description provided for @sweepSplitTitle.
  ///
  /// In en, this message translates to:
  /// **'Split the surplus'**
  String get sweepSplitTitle;

  /// No description provided for @editSplit.
  ///
  /// In en, this message translates to:
  /// **'Edit split'**
  String get editSplit;

  /// No description provided for @applySplit.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get applySplit;

  /// No description provided for @splitExceedsSurplus.
  ///
  /// In en, this message translates to:
  /// **'That adds up to more than the surplus ({amount})'**
  String splitExceedsSurplus(String amount);

  /// No description provided for @vaultCardSubtitleEmpty.
  ///
  /// In en, this message translates to:
  /// **'Tap to add savings goals'**
  String get vaultCardSubtitleEmpty;

  /// No description provided for @vaultCardGoalLine.
  ///
  /// In en, this message translates to:
  /// **'{name} · {percent}%'**
  String vaultCardGoalLine(String name, int percent);

  /// No description provided for @billsTitle.
  ///
  /// In en, this message translates to:
  /// **'Recurring'**
  String get billsTitle;

  /// No description provided for @addBill.
  ///
  /// In en, this message translates to:
  /// **'Add recurring'**
  String get addBill;

  /// No description provided for @newBill.
  ///
  /// In en, this message translates to:
  /// **'New recurring'**
  String get newBill;

  /// No description provided for @editBill.
  ///
  /// In en, this message translates to:
  /// **'Edit recurring'**
  String get editBill;

  /// No description provided for @noBillsYet.
  ///
  /// In en, this message translates to:
  /// **'No recurring items yet'**
  String get noBillsYet;

  /// No description provided for @billsEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'Add rent, subscriptions, phone and internet, or your salary. Paydial reminds you before each one is due and sets the money aside in your daily safe-to-spend.'**
  String get billsEmptyDescription;

  /// No description provided for @addFirstBill.
  ///
  /// In en, this message translates to:
  /// **'Add your first recurring'**
  String get addFirstBill;

  /// No description provided for @monthlyBills.
  ///
  /// In en, this message translates to:
  /// **'Bills per month'**
  String get monthlyBills;

  /// No description provided for @dueThisCycle.
  ///
  /// In en, this message translates to:
  /// **'Still due this cycle'**
  String get dueThisCycle;

  /// No description provided for @billsSetAsideNote.
  ///
  /// In en, this message translates to:
  /// **'Daily safe-to-spend already sets aside {amount} for bills due before the cycle ends.'**
  String billsSetAsideNote(String amount);

  /// No description provided for @needsAttention.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get needsAttention;

  /// No description provided for @allBills.
  ///
  /// In en, this message translates to:
  /// **'All recurring'**
  String get allBills;

  /// No description provided for @billPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get billPaused;

  /// No description provided for @pauseBill.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pauseBill;

  /// No description provided for @resumeBill.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resumeBill;

  /// No description provided for @nextDueOn.
  ///
  /// In en, this message translates to:
  /// **'Next: {date}'**
  String nextDueOn(String date);

  /// No description provided for @approxAmount.
  ///
  /// In en, this message translates to:
  /// **'about {amount}'**
  String approxAmount(String amount);

  /// No description provided for @billsDueSoon.
  ///
  /// In en, this message translates to:
  /// **'Due soon'**
  String get billsDueSoon;

  /// No description provided for @seeAllBills.
  ///
  /// In en, this message translates to:
  /// **'All recurring'**
  String get seeAllBills;

  /// No description provided for @markBillPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get markBillPaid;

  /// No description provided for @markBillReceived.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get markBillReceived;

  /// No description provided for @skipBill.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skipBill;

  /// No description provided for @billPaidNotice.
  ///
  /// In en, this message translates to:
  /// **'Logged \"{title}\"'**
  String billPaidNotice(String title);

  /// No description provided for @billSkippedNotice.
  ///
  /// In en, this message translates to:
  /// **'Skipped \"{title}\" this time'**
  String billSkippedNotice(String title);

  /// No description provided for @billDeletedNotice.
  ///
  /// In en, this message translates to:
  /// **'Deleted \"{title}\"'**
  String billDeletedNotice(String title);

  /// No description provided for @deleteBillTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{title}\"?'**
  String deleteBillTitle(String title);

  /// No description provided for @deleteBillBody.
  ///
  /// In en, this message translates to:
  /// **'Payments already logged stay in your transactions.'**
  String get deleteBillBody;

  /// No description provided for @billCategoryMissing.
  ///
  /// In en, this message translates to:
  /// **'This bill\'s category was deleted. Choose a new category to pay it.'**
  String get billCategoryMissing;

  /// No description provided for @payBillTitle.
  ///
  /// In en, this message translates to:
  /// **'Pay \"{title}\"'**
  String payBillTitle(String title);

  /// No description provided for @receiveBillTitle.
  ///
  /// In en, this message translates to:
  /// **'Receive \"{title}\"'**
  String receiveBillTitle(String title);

  /// No description provided for @billDueDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get billDueDateLabel;

  /// No description provided for @billPaidOnLabel.
  ///
  /// In en, this message translates to:
  /// **'Date paid'**
  String get billPaidOnLabel;

  /// No description provided for @billTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get billTitleLabel;

  /// No description provided for @billTitleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Rent, Netflix, Salary'**
  String get billTitleHint;

  /// No description provided for @variableAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount changes each time'**
  String get variableAmountLabel;

  /// No description provided for @variableAmountHint.
  ///
  /// In en, this message translates to:
  /// **'You\'ll enter the amount when you pay. Until then this one is used as an estimate.'**
  String get variableAmountHint;

  /// No description provided for @repeatsLabel.
  ///
  /// In en, this message translates to:
  /// **'Repeats'**
  String get repeatsLabel;

  /// No description provided for @frequencyWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get frequencyWeekly;

  /// No description provided for @frequencyMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get frequencyMonthly;

  /// No description provided for @frequencyYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get frequencyYearly;

  /// No description provided for @frequencyEveryCycle.
  ///
  /// In en, this message translates to:
  /// **'Every cycle (payday)'**
  String get frequencyEveryCycle;

  /// No description provided for @nextDueDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Next due date'**
  String get nextDueDateLabel;

  /// No description provided for @everyCycleHint.
  ///
  /// In en, this message translates to:
  /// **'On your cycle start day (day {day} of each month)'**
  String everyCycleHint(int day);

  /// No description provided for @reminderLabel.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get reminderLabel;

  /// No description provided for @billHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get billHistory;

  /// No description provided for @billNoHistory.
  ///
  /// In en, this message translates to:
  /// **'Nothing paid or skipped yet.'**
  String get billNoHistory;

  /// No description provided for @billSkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get billSkipped;

  /// No description provided for @billReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Coming up: {title}'**
  String billReminderTitle(String title);

  /// No description provided for @reportsAndAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Reports & Analysis'**
  String get reportsAndAnalysis;

  /// No description provided for @reportCycleLabel.
  ///
  /// In en, this message translates to:
  /// **'Report Cycle:'**
  String get reportCycleLabel;

  /// No description provided for @tabCategoryReport.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get tabCategoryReport;

  /// No description provided for @tabBudgetVsActualReport.
  ///
  /// In en, this message translates to:
  /// **'Budget vs Actual'**
  String get tabBudgetVsActualReport;

  /// No description provided for @tabCycleVsPrevReport.
  ///
  /// In en, this message translates to:
  /// **'Cycle vs Prev'**
  String get tabCycleVsPrevReport;

  /// No description provided for @tabCashFlowTrend.
  ///
  /// In en, this message translates to:
  /// **'Cash Flow (MoM)'**
  String get tabCashFlowTrend;

  /// No description provided for @noExpensesRecordedInCycle.
  ///
  /// In en, this message translates to:
  /// **'No expenses recorded in this cycle.'**
  String get noExpensesRecordedInCycle;

  /// No description provided for @totalCycleExpenses.
  ///
  /// In en, this message translates to:
  /// **'Total Cycle Expenses'**
  String get totalCycleExpenses;

  /// No description provided for @expenseBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Expense Breakdown'**
  String get expenseBreakdown;

  /// No description provided for @tapSliceToInspect.
  ///
  /// In en, this message translates to:
  /// **'Tap slice to inspect'**
  String get tapSliceToInspect;

  /// No description provided for @clearFilter.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearFilter;

  /// No description provided for @allCycleExpensesTitle.
  ///
  /// In en, this message translates to:
  /// **'Cycle Expenses'**
  String get allCycleExpensesTitle;

  /// No description provided for @categoryTransactionsTitle.
  ///
  /// In en, this message translates to:
  /// **'{categoryName} Transactions'**
  String categoryTransactionsTitle(String categoryName);

  /// No description provided for @filteredByCategory.
  ///
  /// In en, this message translates to:
  /// **'Filtered: {categoryName}'**
  String filteredByCategory(String categoryName);

  /// No description provided for @pctOfTotalExpenses.
  ///
  /// In en, this message translates to:
  /// **'{pct}% of total expenses'**
  String pctOfTotalExpenses(String pct);

  /// No description provided for @totalActualSpent.
  ///
  /// In en, this message translates to:
  /// **'Total Actual Spent'**
  String get totalActualSpent;

  /// No description provided for @overAmount.
  ///
  /// In en, this message translates to:
  /// **'{amt} Over'**
  String overAmount(String amt);

  /// No description provided for @limitReachedBadge.
  ///
  /// In en, this message translates to:
  /// **'100% Used'**
  String get limitReachedBadge;

  /// No description provided for @underAmount.
  ///
  /// In en, this message translates to:
  /// **'{amt} Under'**
  String underAmount(String amt);

  /// No description provided for @budgetPrefix.
  ///
  /// In en, this message translates to:
  /// **'Budget: {amt}'**
  String budgetPrefix(String amt);

  /// No description provided for @actualPrefix.
  ///
  /// In en, this message translates to:
  /// **'Actual: {amt}'**
  String actualPrefix(String amt);

  /// No description provided for @totalSpendingVariance.
  ///
  /// In en, this message translates to:
  /// **'TOTAL SPENDING VARIANCE'**
  String get totalSpendingVariance;

  /// No description provided for @identical.
  ///
  /// In en, this message translates to:
  /// **'Identical'**
  String get identical;

  /// No description provided for @spendIncreased.
  ///
  /// In en, this message translates to:
  /// **'Spend increased'**
  String get spendIncreased;

  /// No description provided for @spendDecreased.
  ///
  /// In en, this message translates to:
  /// **'Spend decreased'**
  String get spendDecreased;

  /// No description provided for @differenceVsLastCycle.
  ///
  /// In en, this message translates to:
  /// **'{diff} vs last cycle'**
  String differenceVsLastCycle(String diff);

  /// No description provided for @comparingCyclesText.
  ///
  /// In en, this message translates to:
  /// **'Comparing: {c1} vs {c2}'**
  String comparingCyclesText(String c1, String c2);

  /// No description provided for @spendingIncreasedDesc.
  ///
  /// In en, this message translates to:
  /// **'You have spent more in this cycle compared to the previous cycle.'**
  String get spendingIncreasedDesc;

  /// No description provided for @spendingDecreasedDesc.
  ///
  /// In en, this message translates to:
  /// **'Excellent! You reduced expenses and saved more this cycle.'**
  String get spendingDecreasedDesc;

  /// No description provided for @spendingMatchesDesc.
  ///
  /// In en, this message translates to:
  /// **'Spending matches previous cycle exactly.'**
  String get spendingMatchesDesc;

  /// No description provided for @cycleComparisonTitle.
  ///
  /// In en, this message translates to:
  /// **'Cycle-over-Cycle Comparison'**
  String get cycleComparisonTitle;

  /// No description provided for @freshInstallNotice.
  ///
  /// In en, this message translates to:
  /// **'Complete your first cycle to unlock comparative velocity and historical trends.'**
  String get freshInstallNotice;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @sectionLanguage.
  ///
  /// In en, this message translates to:
  /// **'LANGUAGE'**
  String get sectionLanguage;

  /// No description provided for @currentLanguageLabel.
  ///
  /// In en, this message translates to:
  /// **'App Language'**
  String get currentLanguageLabel;

  /// No description provided for @sectionAppearance.
  ///
  /// In en, this message translates to:
  /// **'APPEARANCE'**
  String get sectionAppearance;

  /// No description provided for @themeModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Theme Mode'**
  String get themeModeLabel;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @sectionCurrency.
  ///
  /// In en, this message translates to:
  /// **'CURRENCY'**
  String get sectionCurrency;

  /// No description provided for @primaryCurrencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Primary Currency'**
  String get primaryCurrencyLabel;

  /// No description provided for @primaryCurrencySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Displayed on summary cards; lists use clean numbers'**
  String get primaryCurrencySubtitle;

  /// No description provided for @sectionSecurity.
  ///
  /// In en, this message translates to:
  /// **'SECURITY'**
  String get sectionSecurity;

  /// No description provided for @pinLock.
  ///
  /// In en, this message translates to:
  /// **'PIN Lock'**
  String get pinLock;

  /// No description provided for @pinLockSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Protect Paydial when paused'**
  String get pinLockSubtitle;

  /// No description provided for @biometricLock.
  ///
  /// In en, this message translates to:
  /// **'Biometric Unlock'**
  String get biometricLock;

  /// No description provided for @changePin.
  ///
  /// In en, this message translates to:
  /// **'Change PIN'**
  String get changePin;

  /// No description provided for @disablePin.
  ///
  /// In en, this message translates to:
  /// **'Disable PIN'**
  String get disablePin;

  /// No description provided for @pinEnabledSuccess.
  ///
  /// In en, this message translates to:
  /// **'PIN Lock enabled successfully!'**
  String get pinEnabledSuccess;

  /// No description provided for @pinDisabledSuccess.
  ///
  /// In en, this message translates to:
  /// **'PIN Lock disabled.'**
  String get pinDisabledSuccess;

  /// No description provided for @settingsBudgetMoneyTitle.
  ///
  /// In en, this message translates to:
  /// **'Cycle & Currency'**
  String get settingsBudgetMoneyTitle;

  /// No description provided for @settingsLanguageAppearanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Language & Appearance'**
  String get settingsLanguageAppearanceTitle;

  /// No description provided for @settingsPrivacySecurityTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy & Security'**
  String get settingsPrivacySecurityTitle;

  /// No description provided for @settingsRemindersTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get settingsRemindersTitle;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About Paydial'**
  String get aboutTitle;

  /// No description provided for @versionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String versionLabel(String version);

  /// No description provided for @aboutTagline.
  ///
  /// In en, this message translates to:
  /// **'Private, offline budgeting'**
  String get aboutTagline;

  /// No description provided for @aboutPrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your privacy'**
  String get aboutPrivacyTitle;

  /// No description provided for @aboutPrivacyOffline.
  ///
  /// In en, this message translates to:
  /// **'All your data stays on this phone. Paydial has no internet access.'**
  String get aboutPrivacyOffline;

  /// No description provided for @aboutPrivacyNoTracking.
  ///
  /// In en, this message translates to:
  /// **'No accounts, ads, analytics or tracking.'**
  String get aboutPrivacyNoTracking;

  /// No description provided for @aboutPrivacyBackups.
  ///
  /// In en, this message translates to:
  /// **'Your data only leaves the phone when you export a backup or file yourself.'**
  String get aboutPrivacyBackups;

  /// No description provided for @aboutLicense.
  ///
  /// In en, this message translates to:
  /// **'Licensed under the Apache License 2.0'**
  String get aboutLicense;

  /// No description provided for @settingsBackupExportTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup & Export'**
  String get settingsBackupExportTitle;

  /// No description provided for @backupNudgeTitle.
  ///
  /// In en, this message translates to:
  /// **'Back up your data'**
  String get backupNudgeTitle;

  /// No description provided for @backupNudgeBody.
  ///
  /// In en, this message translates to:
  /// **'Your data lives only on this phone. Keep a backup in case it is lost or reset.'**
  String get backupNudgeBody;

  /// No description provided for @backupNudgeAction.
  ///
  /// In en, this message translates to:
  /// **'Back up'**
  String get backupNudgeAction;

  /// No description provided for @statusOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get statusOn;

  /// No description provided for @statusOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get statusOff;

  /// No description provided for @settingsCycleSummary.
  ///
  /// In en, this message translates to:
  /// **'Cycle starts on day {day}'**
  String settingsCycleSummary(int day);

  /// No description provided for @pinOnSummary.
  ///
  /// In en, this message translates to:
  /// **'PIN lock on'**
  String get pinOnSummary;

  /// No description provided for @pinOffSummary.
  ///
  /// In en, this message translates to:
  /// **'No PIN lock'**
  String get pinOffSummary;

  /// No description provided for @biometricOnSummary.
  ///
  /// In en, this message translates to:
  /// **'Fingerprint / face'**
  String get biometricOnSummary;

  /// No description provided for @reminderSummary.
  ///
  /// In en, this message translates to:
  /// **'Daily at {time}'**
  String reminderSummary(String time);

  /// No description provided for @sectionBudgetCycle.
  ///
  /// In en, this message translates to:
  /// **'BUDGET CYCLE'**
  String get sectionBudgetCycle;

  /// No description provided for @cycleStartDay.
  ///
  /// In en, this message translates to:
  /// **'Cycle Start Day'**
  String get cycleStartDay;

  /// No description provided for @sectionNotifications.
  ///
  /// In en, this message translates to:
  /// **'NOTIFICATIONS & REMINDERS'**
  String get sectionNotifications;

  /// No description provided for @dailyEveningReminder.
  ///
  /// In en, this message translates to:
  /// **'Daily Evening Reminder'**
  String get dailyEveningReminder;

  /// No description provided for @scheduledForTime.
  ///
  /// In en, this message translates to:
  /// **'Scheduled for {time} daily'**
  String scheduledForTime(String time);

  /// No description provided for @remindMeToLogDaily.
  ///
  /// In en, this message translates to:
  /// **'Remind me to log daily expenses'**
  String get remindMeToLogDaily;

  /// No description provided for @reminderTime.
  ///
  /// In en, this message translates to:
  /// **'Reminder Time'**
  String get reminderTime;

  /// No description provided for @notificationPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Notification permission was not granted.'**
  String get notificationPermissionDenied;

  /// No description provided for @sectionDataManagement.
  ///
  /// In en, this message translates to:
  /// **'DATA MANAGEMENT'**
  String get sectionDataManagement;

  /// No description provided for @exportTransactionsCsv.
  ///
  /// In en, this message translates to:
  /// **'Export All Transactions (CSV)'**
  String get exportTransactionsCsv;

  /// No description provided for @exportCycleSummaryCsv.
  ///
  /// In en, this message translates to:
  /// **'Export Budget Cycle Summary (CSV)'**
  String get exportCycleSummaryCsv;

  /// No description provided for @backupAndRestore.
  ///
  /// In en, this message translates to:
  /// **'Backup & Restore'**
  String get backupAndRestore;

  /// No description provided for @createBackup.
  ///
  /// In en, this message translates to:
  /// **'Create Backup'**
  String get createBackup;

  /// No description provided for @restoreBackup.
  ///
  /// In en, this message translates to:
  /// **'Restore from Backup'**
  String get restoreBackup;

  /// No description provided for @protectBackupTitle.
  ///
  /// In en, this message translates to:
  /// **'Protect with a password'**
  String get protectBackupTitle;

  /// No description provided for @protectBackupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Recommended. Without a password, anyone who gets the file can read your finances.'**
  String get protectBackupSubtitle;

  /// No description provided for @backupPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get backupPasswordLabel;

  /// No description provided for @backupPasswordConfirmLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get backupPasswordConfirmLabel;

  /// No description provided for @backupPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Use at least {min} characters'**
  String backupPasswordTooShort(int min);

  /// No description provided for @backupPasswordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get backupPasswordsDoNotMatch;

  /// No description provided for @backupPasswordForgetWarning.
  ///
  /// In en, this message translates to:
  /// **'If you forget this password, this backup cannot be restored.'**
  String get backupPasswordForgetWarning;

  /// No description provided for @backupUnprotectedWarning.
  ///
  /// In en, this message translates to:
  /// **'This backup will be readable by anyone who gets the file.'**
  String get backupUnprotectedWarning;

  /// No description provided for @exportBackupAction.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get exportBackupAction;

  /// No description provided for @encryptedBackupTitle.
  ///
  /// In en, this message translates to:
  /// **'Protected Backup'**
  String get encryptedBackupTitle;

  /// No description provided for @encryptedBackupBody.
  ///
  /// In en, this message translates to:
  /// **'Enter the password used when this backup was created.'**
  String get encryptedBackupBody;

  /// No description provided for @wrongBackupPassword.
  ///
  /// In en, this message translates to:
  /// **'Wrong password, or the file is damaged.'**
  String get wrongBackupPassword;

  /// No description provided for @unlockBackupAction.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get unlockBackupAction;

  /// No description provided for @restoreBackupDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore Backup?'**
  String get restoreBackupDialogTitle;

  /// No description provided for @incomeUpper.
  ///
  /// In en, this message translates to:
  /// **'INCOME'**
  String get incomeUpper;

  /// No description provided for @noTransactionsPreviousCycle.
  ///
  /// In en, this message translates to:
  /// **'Previous cycle has no recorded transactions yet. Comparative trends will enrich as you log across cycles.'**
  String get noTransactionsPreviousCycle;

  /// No description provided for @expensesLabel.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get expensesLabel;

  /// No description provided for @incomeLabel.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get incomeLabel;

  /// No description provided for @netSavingsLabel.
  ///
  /// In en, this message translates to:
  /// **'Net Savings'**
  String get netSavingsLabel;

  /// No description provided for @prevPrefix.
  ///
  /// In en, this message translates to:
  /// **'Prev: {val}'**
  String prevPrefix(String val);

  /// No description provided for @currentPrefix.
  ///
  /// In en, this message translates to:
  /// **'Current: {val}'**
  String currentPrefix(String val);

  /// No description provided for @previousPrefix.
  ///
  /// In en, this message translates to:
  /// **'Previous: {val}'**
  String previousPrefix(String val);

  /// No description provided for @categoryVarianceTitle.
  ///
  /// In en, this message translates to:
  /// **'Category-by-Category Variance'**
  String get categoryVarianceTitle;

  /// No description provided for @noCategorySpendingEither.
  ///
  /// In en, this message translates to:
  /// **'No category spending recorded in either cycle.'**
  String get noCategorySpendingEither;

  /// No description provided for @noCyclesRecordedYet.
  ///
  /// In en, this message translates to:
  /// **'No budget cycles recorded yet.'**
  String get noCyclesRecordedYet;

  /// No description provided for @newBadge.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newBadge;

  /// No description provided for @sameBadge.
  ///
  /// In en, this message translates to:
  /// **'Same'**
  String get sameBadge;

  /// No description provided for @noDataAvailable.
  ///
  /// In en, this message translates to:
  /// **'No budget cycle data available.'**
  String get noDataAvailable;

  /// No description provided for @netCashFlow.
  ///
  /// In en, this message translates to:
  /// **'Net Cash Flow'**
  String get netCashFlow;

  /// No description provided for @cycleStartDayDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Cycle Start Day'**
  String get cycleStartDayDialogTitle;

  /// No description provided for @cycleStartDayDialogDesc.
  ///
  /// In en, this message translates to:
  /// **'Select the day of the month when your salary is credited or your budget cycle begins.'**
  String get cycleStartDayDialogDesc;

  /// No description provided for @firstCalendarMonth.
  ///
  /// In en, this message translates to:
  /// **'1st (Calendar Month)'**
  String get firstCalendarMonth;

  /// No description provided for @twentyFifthPayday.
  ///
  /// In en, this message translates to:
  /// **'25th (Payday Default)'**
  String get twentyFifthPayday;

  /// No description provided for @customStartDayHeader.
  ///
  /// In en, this message translates to:
  /// **'CUSTOM START DAY (1 - 31)'**
  String get customStartDayHeader;

  /// No description provided for @cyclePreviewHeader.
  ///
  /// In en, this message translates to:
  /// **'Cycle Preview:'**
  String get cyclePreviewHeader;

  /// No description provided for @dayOnePreviewDesc.
  ///
  /// In en, this message translates to:
  /// **'Runs from 1st to the last day of each month.'**
  String get dayOnePreviewDesc;

  /// No description provided for @dayLatePreviewDesc.
  ///
  /// In en, this message translates to:
  /// **'Runs from Day {day} (or month-end) to the day before next cycle. Months with fewer days automatically snap to their last day.'**
  String dayLatePreviewDesc(int day);

  /// No description provided for @dayNormalPreviewDesc.
  ///
  /// In en, this message translates to:
  /// **'Runs from Day {day} to Day {endDay} of the following month.'**
  String dayNormalPreviewDesc(int day, int endDay);

  /// No description provided for @cycleStartDayUpdatedToast.
  ///
  /// In en, this message translates to:
  /// **'Budget cycle start day updated to Day {day}.'**
  String cycleStartDayUpdatedToast(int day);

  /// No description provided for @dayLabel.
  ///
  /// In en, this message translates to:
  /// **'Day {day}'**
  String dayLabel(int day);

  /// No description provided for @calendarMonthSubtitleSettings.
  ///
  /// In en, this message translates to:
  /// **'Day 1 • Calendar Month (1st to end of month)'**
  String get calendarMonthSubtitleSettings;

  /// No description provided for @paydaySubtitleSettings.
  ///
  /// In en, this message translates to:
  /// **'Day 25 • Monthly Payday (25th to 24th)'**
  String get paydaySubtitleSettings;

  /// No description provided for @customDaySubtitleSettings.
  ///
  /// In en, this message translates to:
  /// **'Day {day} (Day {day} to Day {endDay} of next month)'**
  String customDaySubtitleSettings(int day, int endDay);

  /// No description provided for @groceriesGymHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Groceries, Gym, Coffee'**
  String get groceriesGymHint;

  /// No description provided for @salaryFreelanceHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Salary, Freelance'**
  String get salaryFreelanceHint;

  /// No description provided for @tapToRecordInstantly.
  ///
  /// In en, this message translates to:
  /// **'Tap to record instantly'**
  String get tapToRecordInstantly;

  /// No description provided for @groceriesHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Groceries'**
  String get groceriesHint;

  /// No description provided for @dailyCommuteHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Daily commute'**
  String get dailyCommuteHint;

  /// No description provided for @healthPharmacyHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Health & Pharmacy'**
  String get healthPharmacyHint;

  /// No description provided for @freelanceDesignHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Freelance Design'**
  String get freelanceDesignHint;

  /// No description provided for @failedToCreate.
  ///
  /// In en, this message translates to:
  /// **'Failed to create: {e}'**
  String failedToCreate(String e);

  /// No description provided for @failedToSave.
  ///
  /// In en, this message translates to:
  /// **'Failed to save: {e}'**
  String failedToSave(String e);

  /// No description provided for @failedToUpdate.
  ///
  /// In en, this message translates to:
  /// **'Failed to update: {e}'**
  String failedToUpdate(String e);

  /// No description provided for @failedToDelete.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete: {e}'**
  String failedToDelete(String e);

  /// No description provided for @exportFailed.
  ///
  /// In en, this message translates to:
  /// **'Export failed: {e}'**
  String exportFailed(String e);

  /// No description provided for @backupFailed.
  ///
  /// In en, this message translates to:
  /// **'Backup failed: {e}'**
  String backupFailed(String e);

  /// No description provided for @restoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Restore failed: {e}'**
  String restoreFailed(String e);

  /// No description provided for @failedToAddPreset.
  ///
  /// In en, this message translates to:
  /// **'Failed to add preset transaction: {e}'**
  String failedToAddPreset(String e);

  /// No description provided for @errorSavingTransaction.
  ///
  /// In en, this message translates to:
  /// **'Error saving transaction: {e}'**
  String errorSavingTransaction(String e);

  /// No description provided for @newBudgetCycleNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'New Budget Cycle Started'**
  String get newBudgetCycleNotificationTitle;

  /// No description provided for @newBudgetCycleNotificationBody.
  ///
  /// In en, this message translates to:
  /// **'Your new budget cycle starts today! Review your category allocations.'**
  String get newBudgetCycleNotificationBody;

  /// No description provided for @eveningCheckinNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Paydial Evening Check-in 🌙'**
  String get eveningCheckinNotificationTitle;

  /// No description provided for @eveningCheckinNotificationBody.
  ///
  /// In en, this message translates to:
  /// **'Did you spend anything today? Tap to record your expenses.'**
  String get eveningCheckinNotificationBody;

  /// No description provided for @budgetExceededNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Budget Exceeded!'**
  String get budgetExceededNotificationTitle;

  /// No description provided for @budgetExceededNotificationBody.
  ///
  /// In en, this message translates to:
  /// **'You have exceeded your budget for {cat} by {amt}.'**
  String budgetExceededNotificationBody(String cat, String amt);

  /// No description provided for @budgetLimitReachedNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Budget Limit Reached!'**
  String get budgetLimitReachedNotificationTitle;

  /// No description provided for @budgetLimitReachedNotificationBody.
  ///
  /// In en, this message translates to:
  /// **'You have used 100% of your budget for {cat}.'**
  String budgetLimitReachedNotificationBody(String cat);

  /// No description provided for @budgetWarningNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Budget Warning (80%)'**
  String get budgetWarningNotificationTitle;

  /// No description provided for @budgetWarningNotificationBody.
  ///
  /// In en, this message translates to:
  /// **'{cat} has reached {pct}% of its budget.'**
  String budgetWarningNotificationBody(String cat, String pct);

  /// No description provided for @setUpYourCategories.
  ///
  /// In en, this message translates to:
  /// **'Set Up Your Categories'**
  String get setUpYourCategories;

  /// No description provided for @onboardingCategoryDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose your expense categories and their fixed default budget amounts.'**
  String get onboardingCategoryDescription;

  /// No description provided for @addCustomCategory.
  ///
  /// In en, this message translates to:
  /// **'Add Custom Category'**
  String get addCustomCategory;

  /// No description provided for @startBudgeting.
  ///
  /// In en, this message translates to:
  /// **'Start Budgeting'**
  String get startBudgeting;

  /// No description provided for @selectAtLeastOneCategory.
  ///
  /// In en, this message translates to:
  /// **'Please select at least one category to get started.'**
  String get selectAtLeastOneCategory;

  /// No description provided for @defaultBudgetForCategory.
  ///
  /// In en, this message translates to:
  /// **'Default Budget for {name}'**
  String defaultBudgetForCategory(String name);

  /// No description provided for @nameIsRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get nameIsRequired;

  /// No description provided for @enterValidBudgetAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid budget amount'**
  String get enterValidBudgetAmount;

  /// No description provided for @budgetCannotBeNegative.
  ///
  /// In en, this message translates to:
  /// **'Budget cannot be negative'**
  String get budgetCannotBeNegative;

  /// No description provided for @failedToCompleteSetupMsg.
  ///
  /// In en, this message translates to:
  /// **'Failed to complete setup'**
  String get failedToCompleteSetupMsg;

  /// No description provided for @utilitiesHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Utilities'**
  String get utilitiesHint;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @budget.
  ///
  /// In en, this message translates to:
  /// **'Budget'**
  String get budget;

  /// No description provided for @nearLimitSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Near Budget Limit (≥ 80%)'**
  String get nearLimitSheetTitle;

  /// No description provided for @tapToViewDetails.
  ///
  /// In en, this message translates to:
  /// **'Tap for details • Swipe to dismiss'**
  String get tapToViewDetails;

  /// No description provided for @viewTransactions.
  ///
  /// In en, this message translates to:
  /// **'View Transactions'**
  String get viewTransactions;

  /// No description provided for @dismissAlert.
  ///
  /// In en, this message translates to:
  /// **'Dismiss Alert'**
  String get dismissAlert;

  /// No description provided for @andMoreCount.
  ///
  /// In en, this message translates to:
  /// **'+{count} more'**
  String andMoreCount(int count);

  /// No description provided for @paydayForecastTitle.
  ///
  /// In en, this message translates to:
  /// **'Payday Forecast'**
  String get paydayForecastTitle;

  /// No description provided for @forecastOnTrackHeadline.
  ///
  /// In en, this message translates to:
  /// **'At this pace, you\'ll finish with {amount} left before payday.'**
  String forecastOnTrackHeadline(String amount);

  /// No description provided for @forecastShortfallNoDaysHeadline.
  ///
  /// In en, this message translates to:
  /// **'At this pace, you\'ll finish {amount} over budget.'**
  String forecastShortfallNoDaysHeadline(String amount);

  /// No description provided for @forecastDailyCapTip.
  ///
  /// In en, this message translates to:
  /// **'Aim for {amount}/day to stay on track'**
  String forecastDailyCapTip(String amount);

  /// No description provided for @forecastCurrentPaceLabel.
  ///
  /// In en, this message translates to:
  /// **'Daily pace: {amount}/day'**
  String forecastCurrentPaceLabel(String amount);

  /// No description provided for @forecastBurningFastHeader.
  ///
  /// In en, this message translates to:
  /// **'Burning faster than planned'**
  String get forecastBurningFastHeader;

  /// No description provided for @forecastCategoryCapSuggestion.
  ///
  /// In en, this message translates to:
  /// **'Try {amount}/day'**
  String forecastCategoryCapSuggestion(String amount);

  /// No description provided for @smartInsightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Smart Insights'**
  String get smartInsightsTitle;

  /// No description provided for @nudgeRecurringBillBody.
  ///
  /// In en, this message translates to:
  /// **'You paid \"{title}\" (~{amount}) around day {dayOfMonth} across {cycleCount} cycles — track it as a recurring bill?'**
  String nudgeRecurringBillBody(
    String title,
    String amount,
    int dayOfMonth,
    int cycleCount,
  );

  /// No description provided for @nudgeAddAsBill.
  ///
  /// In en, this message translates to:
  /// **'Add as bill'**
  String get nudgeAddAsBill;

  /// No description provided for @nudgePresetBody.
  ///
  /// In en, this message translates to:
  /// **'You logged \"{title}\" ({amount}) {occurrences} times recently — save as a 1-tap preset?'**
  String nudgePresetBody(String title, String amount, int occurrences);

  /// No description provided for @nudgeSavePreset.
  ///
  /// In en, this message translates to:
  /// **'Save preset'**
  String get nudgeSavePreset;

  /// No description provided for @nudgePresetSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved \"{title}\" to Quick Presets'**
  String nudgePresetSaved(String title);

  /// No description provided for @nudgePaceAnomalyBody.
  ///
  /// In en, this message translates to:
  /// **'{category} is {percentAbove}% higher than your usual pace by day {elapsedDays}.'**
  String nudgePaceAnomalyBody(
    String category,
    int percentAbove,
    int elapsedDays,
  );

  /// No description provided for @nudgeWeekendHabitBody.
  ///
  /// In en, this message translates to:
  /// **'{weekendPercent}% of your {category} spending happens Thu–Sat.'**
  String nudgeWeekendHabitBody(String category, int weekendPercent);

  /// No description provided for @nudgeInspect.
  ///
  /// In en, this message translates to:
  /// **'Inspect'**
  String get nudgeInspect;

  /// No description provided for @autoTuneBudgetsTitle.
  ///
  /// In en, this message translates to:
  /// **'Auto-Tune Budgets'**
  String get autoTuneBudgetsTitle;

  /// No description provided for @autoTuneSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Based on your actual spending across the last {cycles} closed cycles'**
  String autoTuneSubtitle(int cycles);

  /// No description provided for @autoTuneNotEnoughHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'More history needed'**
  String get autoTuneNotEnoughHistoryTitle;

  /// No description provided for @autoTuneNotEnoughHistoryBody.
  ///
  /// In en, this message translates to:
  /// **'Complete at least 2 budget cycles so Paydial can learn your real spending pattern and suggest accurate adjustments.'**
  String get autoTuneNotEnoughHistoryBody;

  /// No description provided for @autoTuneAlreadyBalancedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your budgets look well-balanced!'**
  String get autoTuneAlreadyBalancedTitle;

  /// No description provided for @autoTuneAlreadyBalancedBody.
  ///
  /// In en, this message translates to:
  /// **'Your current envelopes already match your typical spending across the last {cycles} cycles.'**
  String autoTuneAlreadyBalancedBody(int cycles);

  /// No description provided for @autoTuneSwapsHeader.
  ///
  /// In en, this message translates to:
  /// **'Suggested zero-sum swaps'**
  String get autoTuneSwapsHeader;

  /// No description provided for @autoTuneSwapLine.
  ///
  /// In en, this message translates to:
  /// **'Move {amount} from {fromCat} → {toCat}'**
  String autoTuneSwapLine(String amount, String fromCat, String toCat);

  /// No description provided for @autoTuneReviewHeader.
  ///
  /// In en, this message translates to:
  /// **'Review envelope changes'**
  String get autoTuneReviewHeader;

  /// No description provided for @autoTuneReasonOver.
  ///
  /// In en, this message translates to:
  /// **'Typical: {median} · over budget in {over}/{total} cycles'**
  String autoTuneReasonOver(String median, int over, int total);

  /// No description provided for @autoTuneReasonUnder.
  ///
  /// In en, this message translates to:
  /// **'Typical: {median} · unused in {under}/{total} cycles'**
  String autoTuneReasonUnder(String median, int under, int total);

  /// No description provided for @autoTuneReasonTypical.
  ///
  /// In en, this message translates to:
  /// **'Typical spend: {median}'**
  String autoTuneReasonTypical(String median);

  /// No description provided for @autoTuneUpdateDefaults.
  ///
  /// In en, this message translates to:
  /// **'Also update default budgets for future cycles'**
  String get autoTuneUpdateDefaults;

  /// No description provided for @autoTuneNetBalanced.
  ///
  /// In en, this message translates to:
  /// **'Net change: 0 (fully balanced)'**
  String get autoTuneNetBalanced;

  /// No description provided for @autoTuneNetDelta.
  ///
  /// In en, this message translates to:
  /// **'Net budget change: {signedAmount}'**
  String autoTuneNetDelta(String signedAmount);

  /// No description provided for @autoTuneReviewAction.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get autoTuneReviewAction;

  /// No description provided for @filtersSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter Transactions'**
  String get filtersSheetTitle;

  /// No description provided for @filterTypeSection.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get filterTypeSection;

  /// No description provided for @filterCategorySection.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get filterCategorySection;

  /// No description provided for @filterDateSection.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get filterDateSection;

  /// No description provided for @filterSortSection.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get filterSortSection;

  /// No description provided for @datePresetFullCycle.
  ///
  /// In en, this message translates to:
  /// **'Full cycle'**
  String get datePresetFullCycle;

  /// No description provided for @datePresetLast7Days.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get datePresetLast7Days;

  /// No description provided for @datePresetCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom range…'**
  String get datePresetCustom;

  /// No description provided for @sortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get sortNewest;

  /// No description provided for @sortOldest.
  ///
  /// In en, this message translates to:
  /// **'Oldest'**
  String get sortOldest;

  /// No description provided for @sortHighestAmount.
  ///
  /// In en, this message translates to:
  /// **'Highest'**
  String get sortHighestAmount;

  /// No description provided for @sortLowestAmount.
  ///
  /// In en, this message translates to:
  /// **'Lowest'**
  String get sortLowestAmount;

  /// No description provided for @clearAllFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get clearAllFilters;

  /// No description provided for @noMatchingTransactionsHint.
  ///
  /// In en, this message translates to:
  /// **'Try adjusting your search or clearing some filters'**
  String get noMatchingTransactionsHint;

  /// No description provided for @biometricUnlockReason.
  ///
  /// In en, this message translates to:
  /// **'Authenticate to unlock Paydial'**
  String get biometricUnlockReason;

  /// No description provided for @savingsAutoAbsorbHint.
  ///
  /// In en, this message translates to:
  /// **'Savings automatically absorbs unallocated cycle income (Total Income minus other category budgets).'**
  String get savingsAutoAbsorbHint;

  /// No description provided for @pinProtectedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'App is protected with a 4-digit PIN'**
  String get pinProtectedSubtitle;

  /// No description provided for @biometricsUnsupportedNotice.
  ///
  /// In en, this message translates to:
  /// **'Biometric authentication is not supported or enrolled on this device.'**
  String get biometricsUnsupportedNotice;

  /// No description provided for @biometricEnableReason.
  ///
  /// In en, this message translates to:
  /// **'Confirm biometrics to enable quick unlock'**
  String get biometricEnableReason;

  /// No description provided for @vaultLastSweptLabel.
  ///
  /// In en, this message translates to:
  /// **'Last swept +{formattedAmount}'**
  String vaultLastSweptLabel(String formattedAmount);

  /// No description provided for @cycleClosedSurplusHeader.
  ///
  /// In en, this message translates to:
  /// **'CYCLE CLOSED — UNSPENT SURPLUS'**
  String get cycleClosedSurplusHeader;

  /// No description provided for @cycleClosedSurplusHeadline.
  ///
  /// In en, this message translates to:
  /// **'You saved {formattedAmount} from your last budget cycle!'**
  String cycleClosedSurplusHeadline(String formattedAmount);

  /// No description provided for @cycleClosedSurplusBody.
  ///
  /// In en, this message translates to:
  /// **'Sweep this surplus into your Lifetime Savings Vault to preserve your hard-earned progress.'**
  String get cycleClosedSurplusBody;

  /// No description provided for @calendarMonthStartBadge.
  ///
  /// In en, this message translates to:
  /// **'Starts: 1st'**
  String get calendarMonthStartBadge;

  /// No description provided for @calendarMonthEndBadge.
  ///
  /// In en, this message translates to:
  /// **'Ends: Last Day'**
  String get calendarMonthEndBadge;

  /// No description provided for @selectCycleStartDayHeader.
  ///
  /// In en, this message translates to:
  /// **'SELECT CYCLE START DAY (1 - 31)'**
  String get selectCycleStartDayHeader;

  /// No description provided for @cycleStartDayBadge.
  ///
  /// In en, this message translates to:
  /// **'Starts: {ordinal}'**
  String cycleStartDayBadge(int day, String ordinal);

  /// No description provided for @activeCycleRangeLabel.
  ///
  /// In en, this message translates to:
  /// **'Active Cycle Range:'**
  String get activeCycleRangeLabel;

  /// No description provided for @selectCycleOptionHint.
  ///
  /// In en, this message translates to:
  /// **'Select one of the options above to configure your monthly cycle.'**
  String get selectCycleOptionHint;

  /// No description provided for @cycleSetupSettingsNote.
  ///
  /// In en, this message translates to:
  /// **'You can always modify your cycle start and end days later in Settings.'**
  String get cycleSetupSettingsNote;

  /// No description provided for @preparingBackupNotice.
  ///
  /// In en, this message translates to:
  /// **'Preparing Paydial backup...'**
  String get preparingBackupNotice;

  /// No description provided for @backupReadyNotice.
  ///
  /// In en, this message translates to:
  /// **'Backup ready: {fileName}'**
  String backupReadyNotice(String fileName);

  /// No description provided for @backupSnapshotCreatedOn.
  ///
  /// In en, this message translates to:
  /// **'Backup snapshot created on:'**
  String get backupSnapshotCreatedOn;

  /// No description provided for @restoreDataButton.
  ///
  /// In en, this message translates to:
  /// **'Restore Data'**
  String get restoreDataButton;

  /// No description provided for @createBackupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Save complete snapshot (.json) to storage or cloud'**
  String get createBackupSubtitle;

  /// No description provided for @restoreBackupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Restore transactions, budgets, categories & presets'**
  String get restoreBackupSubtitle;

  /// No description provided for @exportTransactionsCsvSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Download complete transaction ledger in CSV format'**
  String get exportTransactionsCsvSubtitle;

  /// No description provided for @exportCycleSummaryCsvSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Category budget breakdown and net balance summary'**
  String get exportCycleSummaryCsvSubtitle;

  /// No description provided for @pickDateShort.
  ///
  /// In en, this message translates to:
  /// **'Pick date'**
  String get pickDateShort;

  /// No description provided for @envelopeRemainingShort.
  ///
  /// In en, this message translates to:
  /// **'{amount} left'**
  String envelopeRemainingShort(String amount);

  /// No description provided for @envelopeOverByShort.
  ///
  /// In en, this message translates to:
  /// **'Over by {amount}'**
  String envelopeOverByShort(String amount);

  /// No description provided for @selectCycleTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Budget Cycle'**
  String get selectCycleTitle;

  /// No description provided for @currentCycleBadge.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get currentCycleBadge;

  /// No description provided for @pinBackspaceTooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete digit'**
  String get pinBackspaceTooltip;

  /// No description provided for @pinBiometricTooltip.
  ///
  /// In en, this message translates to:
  /// **'Unlock with biometrics'**
  String get pinBiometricTooltip;

  /// No description provided for @onboardingStepLabel.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String onboardingStepLabel(int step, int total);

  /// No description provided for @englishLanguage.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get englishLanguage;

  /// No description provided for @arabicLanguage.
  ///
  /// In en, this message translates to:
  /// **'عربي'**
  String get arabicLanguage;

  /// No description provided for @expensesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{0 expenses} =1{1 expense} other{{count} expenses}}'**
  String expensesCount(int count);

  /// No description provided for @categoriesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 category} other{{count} categories}}'**
  String categoriesCount(int count);

  /// No description provided for @overspentAlert.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 category has reached or exceeded the budget! Review your category allocations.} other{{count} categories have reached or exceeded the budget! Review your category allocations.}}'**
  String overspentAlert(int count);

  /// No description provided for @nearLimitAlert.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 category is approaching budget limit (≥ 80%).} other{{count} categories are approaching budget limit (≥ 80%).}}'**
  String nearLimitAlert(int count);

  /// No description provided for @daysRemaining.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day left} other{{days} days left}}'**
  String daysRemaining(int days);

  /// No description provided for @daysLeftLabel.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{day left} other{days left}}'**
  String daysLeftLabel(int days);

  /// No description provided for @forecastShortfallHeadline.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{At this pace, you\'ll run {amount} short — running out 1 day before payday.} other{At this pace, you\'ll run {amount} short — running out {days} days before payday.}}'**
  String forecastShortfallHeadline(String amount, int days);

  /// No description provided for @forecastCategoryEarlyWarning.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{{category} may run out 1 day early} other{{category} may run out {days} days early}}'**
  String forecastCategoryEarlyWarning(String category, int days);

  /// No description provided for @autoTuneApplyButton.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Apply 1 change} other{Apply {count} changes}}'**
  String autoTuneApplyButton(int count);

  /// No description provided for @autoTuneAppliedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Updated 1 budget envelope} other{Updated {count} budget envelopes}}'**
  String autoTuneAppliedSnackbar(int count);

  /// No description provided for @autoTuneBannerText.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 budget improvement found from your last {cycles} cycles} other{{count} budget improvements found from your last {cycles} cycles}}'**
  String autoTuneBannerText(int count, int cycles);

  /// No description provided for @matchingTransactionsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 transaction} other{{count} transactions}}'**
  String matchingTransactionsCount(int count);

  /// No description provided for @showMatchingTransactions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No matching transactions} =1{Show 1 transaction} other{Show {count} transactions}}'**
  String showMatchingTransactions(int count);

  /// No description provided for @keepSafetyCopy.
  ///
  /// In en, this message translates to:
  /// **'Keep a safety copy'**
  String get keepSafetyCopy;

  /// No description provided for @keepSafetyCopySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Save your current data first so you can undo the restore'**
  String get keepSafetyCopySubtitle;

  /// No description provided for @undoRestoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Undo last restore'**
  String get undoRestoreTitle;

  /// No description provided for @undoRestoreDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Undo last restore?'**
  String get undoRestoreDialogTitle;

  /// No description provided for @undoRestoreAction.
  ///
  /// In en, this message translates to:
  /// **'Undo restore'**
  String get undoRestoreAction;

  /// No description provided for @undoRestoreDone.
  ///
  /// In en, this message translates to:
  /// **'Restore undone. Your previous data is back.'**
  String get undoRestoreDone;

  /// No description provided for @preservePin.
  ///
  /// In en, this message translates to:
  /// **'Preserve device PIN lock'**
  String get preservePin;

  /// No description provided for @preservePinSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Keep your currently active PIN code'**
  String get preservePinSubtitle;

  /// No description provided for @enterAppPin.
  ///
  /// In en, this message translates to:
  /// **'Enter App PIN'**
  String get enterAppPin;

  /// No description provided for @setAppPin.
  ///
  /// In en, this message translates to:
  /// **'Set a 4-Digit PIN'**
  String get setAppPin;

  /// No description provided for @confirmAppPin.
  ///
  /// In en, this message translates to:
  /// **'Confirm Your PIN'**
  String get confirmAppPin;

  /// No description provided for @unlockFinancesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock your Paydial finances'**
  String get unlockFinancesSubtitle;

  /// No description provided for @choosePinSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a 4-digit code to protect your app'**
  String get choosePinSubtitle;

  /// No description provided for @reenterPinSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Re-enter your 4-digit PIN'**
  String get reenterPinSubtitle;

  /// No description provided for @pinsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'PINs do not match. Try again.'**
  String get pinsDoNotMatch;

  /// No description provided for @restoreCompleted.
  ///
  /// In en, this message translates to:
  /// **'Restore completed! Restored {txCount} transactions and {catCount} categories.'**
  String restoreCompleted(int txCount, int catCount);

  /// No description provided for @previousCycleShorter.
  ///
  /// In en, this message translates to:
  /// **'The previous cycle was only {days} days, so the totals aren\'t directly comparable.'**
  String previousCycleShorter(int days);

  /// No description provided for @undoRestoreSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Bring back your data from before the restore on {date}'**
  String undoRestoreSubtitle(String date);

  /// No description provided for @undoRestoreDialogBody.
  ///
  /// In en, this message translates to:
  /// **'Your data goes back to how it was before the restore on {date}, including your PIN. Anything added since that restore will be removed.'**
  String undoRestoreDialogBody(String date);

  /// No description provided for @undoRestoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not undo the restore: {e}'**
  String undoRestoreFailed(String e);

  /// No description provided for @incorrectPinNotice.
  ///
  /// In en, this message translates to:
  /// **'{remaining, plural, =1{Incorrect PIN. 1 attempt remaining.} other{Incorrect PIN. {remaining} attempts remaining.}}'**
  String incorrectPinNotice(int remaining);

  /// No description provided for @accountsTitle.
  ///
  /// In en, this message translates to:
  /// **'Accounts & Wallets'**
  String get accountsTitle;

  /// No description provided for @addAccount.
  ///
  /// In en, this message translates to:
  /// **'Add Account'**
  String get addAccount;

  /// No description provided for @editAccount.
  ///
  /// In en, this message translates to:
  /// **'Edit Account'**
  String get editAccount;

  /// No description provided for @accountNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Account Name'**
  String get accountNameLabel;

  /// No description provided for @accountTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Account Type'**
  String get accountTypeLabel;

  /// No description provided for @accountTypeCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get accountTypeCash;

  /// No description provided for @accountTypeBank.
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get accountTypeBank;

  /// No description provided for @accountTypeCard.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get accountTypeCard;

  /// No description provided for @accountTypeWallet.
  ///
  /// In en, this message translates to:
  /// **'E-Wallet'**
  String get accountTypeWallet;

  /// No description provided for @openingBalanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Opening Balance'**
  String get openingBalanceLabel;

  /// No description provided for @transferBetweenAccounts.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get transferBetweenAccounts;

  /// No description provided for @fromAccountLabel.
  ///
  /// In en, this message translates to:
  /// **'From Account'**
  String get fromAccountLabel;

  /// No description provided for @toAccountLabel.
  ///
  /// In en, this message translates to:
  /// **'To Account'**
  String get toAccountLabel;

  /// No description provided for @recentTransfers.
  ///
  /// In en, this message translates to:
  /// **'Recent Transfers'**
  String get recentTransfers;

  /// No description provided for @noAccountsYet.
  ///
  /// In en, this message translates to:
  /// **'No accounts yet'**
  String get noAccountsYet;

  /// No description provided for @noAccountsDesc.
  ///
  /// In en, this message translates to:
  /// **'Track balances across cash, bank cards, and wallets like InstaPay or Vodafone Cash.'**
  String get noAccountsDesc;

  /// No description provided for @transferRecordedNotice.
  ///
  /// In en, this message translates to:
  /// **'Transfer recorded'**
  String get transferRecordedNotice;

  /// No description provided for @sameAccountTransferError.
  ///
  /// In en, this message translates to:
  /// **'Choose two different accounts'**
  String get sameAccountTransferError;

  /// No description provided for @differentCurrencyTransferError.
  ///
  /// In en, this message translates to:
  /// **'Transfers require accounts with the same currency'**
  String get differentCurrencyTransferError;

  /// No description provided for @accountLabel.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountLabel;

  /// No description provided for @noneAccountOption.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get noneAccountOption;

  /// No description provided for @totalAccountsBalance.
  ///
  /// In en, this message translates to:
  /// **'Total Balance'**
  String get totalAccountsBalance;

  /// No description provided for @archiveAccount.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get archiveAccount;

  /// No description provided for @currencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get currencyLabel;

  /// No description provided for @enterAccountName.
  ///
  /// In en, this message translates to:
  /// **'Please enter an account name'**
  String get enterAccountName;

  /// No description provided for @manageToolBills.
  ///
  /// In en, this message translates to:
  /// **'Recurring'**
  String get manageToolBills;

  /// No description provided for @manageToolGoals.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get manageToolGoals;

  /// No description provided for @manageToolAccounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get manageToolAccounts;

  /// No description provided for @manageToolPresets.
  ///
  /// In en, this message translates to:
  /// **'Presets'**
  String get manageToolPresets;

  /// No description provided for @guideSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get guideSkip;

  /// No description provided for @guideNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get guideNext;

  /// No description provided for @guideBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get guideBack;

  /// No description provided for @guideGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get guideGetStarted;

  /// No description provided for @guideDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get guideDone;

  /// No description provided for @guideStepCounter.
  ///
  /// In en, this message translates to:
  /// **'{current} of {total}'**
  String guideStepCounter(int current, int total);

  /// No description provided for @guideSlide1Title.
  ///
  /// In en, this message translates to:
  /// **'Track by Your Payday Cycle'**
  String get guideSlide1Title;

  /// No description provided for @guideSlide1Body.
  ///
  /// In en, this message translates to:
  /// **'Paydial organizes your budget around your chosen start day and calculates a live daily Safe-to-Spend pace.'**
  String get guideSlide1Body;

  /// No description provided for @guideSlide1Point1.
  ///
  /// In en, this message translates to:
  /// **'See remaining budget & daily pace on Dashboard'**
  String get guideSlide1Point1;

  /// No description provided for @guideSlide1Point2.
  ///
  /// In en, this message translates to:
  /// **'Switch between past and current cycles anytime'**
  String get guideSlide1Point2;

  /// No description provided for @guideSlide2Title.
  ///
  /// In en, this message translates to:
  /// **'Log in Seconds'**
  String get guideSlide2Title;

  /// No description provided for @guideSlide2Body.
  ///
  /// In en, this message translates to:
  /// **'Tap + anywhere to log expenses or income with built-in math, and save frequent items as 1-tap Presets.'**
  String get guideSlide2Body;

  /// No description provided for @guideSlide2Point1.
  ///
  /// In en, this message translates to:
  /// **'Built-in calculator for split or multi-item totals'**
  String get guideSlide2Point1;

  /// No description provided for @guideSlide2Point2.
  ///
  /// In en, this message translates to:
  /// **'Delete with instant Undo if you make a mistake'**
  String get guideSlide2Point2;

  /// No description provided for @guideSlide3Title.
  ///
  /// In en, this message translates to:
  /// **'Envelopes, Recurring, Goals & Wallets'**
  String get guideSlide3Title;

  /// No description provided for @guideSlide3Body.
  ///
  /// In en, this message translates to:
  /// **'Open the Manage tab to customize category budgets, track recurring bills and income, grow savings goals, and keep accounts in sync.'**
  String get guideSlide3Body;

  /// No description provided for @guideSlide3Point1.
  ///
  /// In en, this message translates to:
  /// **'Auto-calculated Savings envelope from leftover income'**
  String get guideSlide3Point1;

  /// No description provided for @guideSlide3Point2.
  ///
  /// In en, this message translates to:
  /// **'Transfers between accounts never skew your budgets'**
  String get guideSlide3Point2;

  /// No description provided for @guideSlide4Title.
  ///
  /// In en, this message translates to:
  /// **'100% Private & Smart Insights'**
  String get guideSlide4Title;

  /// No description provided for @guideSlide4Body.
  ///
  /// In en, this message translates to:
  /// **'Everything stays encrypted on your phone with zero cloud tracking. Explore trends in Insights and create encrypted backups in Settings.'**
  String get guideSlide4Body;

  /// No description provided for @guideSlide4Point1.
  ///
  /// In en, this message translates to:
  /// **'Payday forecasts & spending pattern nudges offline'**
  String get guideSlide4Point1;

  /// No description provided for @guideSlide4Point2.
  ///
  /// In en, this message translates to:
  /// **'Optional PIN, biometric lock & encrypted backups'**
  String get guideSlide4Point2;

  /// No description provided for @guideTipDismissTooltip.
  ///
  /// In en, this message translates to:
  /// **'Dismiss tip'**
  String get guideTipDismissTooltip;

  /// No description provided for @guideTipDashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick Start: Dashboard'**
  String get guideTipDashboardTitle;

  /// No description provided for @guideTipDashboardBody.
  ///
  /// In en, this message translates to:
  /// **'Tap + below to log your first income or expense. Your daily Safe-to-Spend updates automatically as you log.'**
  String get guideTipDashboardBody;

  /// No description provided for @guideTipTransactionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Tip: Search, Filter & Undo'**
  String get guideTipTransactionsTitle;

  /// No description provided for @guideTipTransactionsBody.
  ///
  /// In en, this message translates to:
  /// **'Filter by category, type, or date, and delete with instant Undo if you ever slip up.'**
  String get guideTipTransactionsBody;

  /// No description provided for @guideTipManageTitle.
  ///
  /// In en, this message translates to:
  /// **'Tip: Your Financial Toolkit'**
  String get guideTipManageTitle;

  /// No description provided for @guideTipManageBody.
  ///
  /// In en, this message translates to:
  /// **'Use the top pills for Recurring, Savings Goals, Accounts, and 1-tap Presets. Tap any envelope below to adjust its cycle budget.'**
  String get guideTipManageBody;

  /// No description provided for @guideTipInsightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Tip: Smarter Over Time'**
  String get guideTipInsightsTitle;

  /// No description provided for @guideTipInsightsBody.
  ///
  /// In en, this message translates to:
  /// **'Charts, cycle comparisons, and offline spending patterns grow richer as you log transactions across cycles.'**
  String get guideTipInsightsBody;

  /// No description provided for @settingsAppGuideTitle.
  ///
  /// In en, this message translates to:
  /// **'App Guide'**
  String get settingsAppGuideTitle;

  /// No description provided for @settingsAppGuideSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Quick tour of how Paydial works'**
  String get settingsAppGuideSubtitle;

  /// No description provided for @guidePreviewDailySafe.
  ///
  /// In en, this message translates to:
  /// **'SAFE TO SPEND TODAY'**
  String get guidePreviewDailySafe;

  /// No description provided for @guidePreviewCoffee.
  ///
  /// In en, this message translates to:
  /// **'Coffee'**
  String get guidePreviewCoffee;

  /// No description provided for @guidePreviewRide.
  ///
  /// In en, this message translates to:
  /// **'Ride'**
  String get guidePreviewRide;

  /// No description provided for @guidePreviewOnDevice.
  ///
  /// In en, this message translates to:
  /// **'Encrypted on device'**
  String get guidePreviewOnDevice;

  /// No description provided for @guidePreviewOfflineInsights.
  ///
  /// In en, this message translates to:
  /// **'100% offline insights'**
  String get guidePreviewOfflineInsights;

  /// No description provided for @guideTipDashboardAction.
  ///
  /// In en, this message translates to:
  /// **'Log first transaction'**
  String get guideTipDashboardAction;

  /// No description provided for @guideTipManageAction.
  ///
  /// In en, this message translates to:
  /// **'Set up accounts'**
  String get guideTipManageAction;

  /// No description provided for @guideResetTips.
  ///
  /// In en, this message translates to:
  /// **'Show tab tips again'**
  String get guideResetTips;

  /// No description provided for @guideResetTipsNotice.
  ///
  /// In en, this message translates to:
  /// **'Tab tips restored'**
  String get guideResetTipsNotice;

  /// No description provided for @guideDotTooltip.
  ///
  /// In en, this message translates to:
  /// **'Go to step {step}'**
  String guideDotTooltip(int step);

  /// No description provided for @quickAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick Add'**
  String get quickAddTitle;

  /// No description provided for @quickAddVoiceButton.
  ///
  /// In en, this message translates to:
  /// **'Voice'**
  String get quickAddVoiceButton;

  /// No description provided for @quickAddFabTooltip.
  ///
  /// In en, this message translates to:
  /// **'Voice & text quick add'**
  String get quickAddFabTooltip;

  /// No description provided for @quickAddInputHint.
  ///
  /// In en, this message translates to:
  /// **'Type or speak, e.g. \"180 Uber from Cash yesterday\"'**
  String get quickAddInputHint;

  /// No description provided for @quickAddListening.
  ///
  /// In en, this message translates to:
  /// **'Listening… speak naturally'**
  String get quickAddListening;

  /// No description provided for @quickAddTapMicToSpeak.
  ///
  /// In en, this message translates to:
  /// **'Tap mic to speak or type above'**
  String get quickAddTapMicToSpeak;

  /// No description provided for @quickAddMicUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Voice input isn\'t available on this device — you can still type naturally.'**
  String get quickAddMicUnavailable;

  /// No description provided for @quickAddMicDenied.
  ///
  /// In en, this message translates to:
  /// **'Microphone permission denied — you can still type naturally.'**
  String get quickAddMicDenied;

  /// No description provided for @quickAddMicNoMatch.
  ///
  /// In en, this message translates to:
  /// **'Didn\'t catch that — tap the mic and try speaking again.'**
  String get quickAddMicNoMatch;

  /// No description provided for @quickAddMicLanguageUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This speech language isn\'t installed on your device. Download it in system Speech settings or switch language.'**
  String get quickAddMicLanguageUnavailable;

  /// No description provided for @quickAddMicNetworkError.
  ///
  /// In en, this message translates to:
  /// **'Voice recognition needs an internet connection or an offline speech pack.'**
  String get quickAddMicNetworkError;

  /// No description provided for @quickAddPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get quickAddPreviewTitle;

  /// No description provided for @quickAddMissingAmount.
  ///
  /// In en, this message translates to:
  /// **'Add amount'**
  String get quickAddMissingAmount;

  /// No description provided for @quickAddMissingCategory.
  ///
  /// In en, this message translates to:
  /// **'Pick category'**
  String get quickAddMissingCategory;

  /// No description provided for @quickAddEditDetails.
  ///
  /// In en, this message translates to:
  /// **'Edit details'**
  String get quickAddEditDetails;

  /// No description provided for @quickAddSaveNow.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get quickAddSaveNow;

  /// No description provided for @quickAddRefineWithAi.
  ///
  /// In en, this message translates to:
  /// **'Refine with AI'**
  String get quickAddRefineWithAi;

  /// No description provided for @quickAddAiParsing.
  ///
  /// In en, this message translates to:
  /// **'Refining with AI…'**
  String get quickAddAiParsing;

  /// No description provided for @quickAddModeOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get quickAddModeOffline;

  /// No description provided for @quickAddModeAiReady.
  ///
  /// In en, this message translates to:
  /// **'AI ready'**
  String get quickAddModeAiReady;

  /// No description provided for @quickAddModeAiBadge.
  ///
  /// In en, this message translates to:
  /// **'Parsed with AI'**
  String get quickAddModeAiBadge;

  /// No description provided for @quickAddAiFallbackNotice.
  ///
  /// In en, this message translates to:
  /// **'AI unavailable — used offline parser'**
  String get quickAddAiFallbackNotice;

  /// No description provided for @quickAddSavedNotice.
  ///
  /// In en, this message translates to:
  /// **'Saved {amount}'**
  String quickAddSavedNotice(String amount);

  /// No description provided for @quickAddSpeechLangAr.
  ///
  /// In en, this message translates to:
  /// **'AR'**
  String get quickAddSpeechLangAr;

  /// No description provided for @quickAddSpeechLangEn.
  ///
  /// In en, this message translates to:
  /// **'EN'**
  String get quickAddSpeechLangEn;

  /// No description provided for @settingsQuickAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick Add & AI'**
  String get settingsQuickAddTitle;

  /// No description provided for @settingsQuickAddSubtitleOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline voice & text parser'**
  String get settingsQuickAddSubtitleOffline;

  /// No description provided for @settingsQuickAddSubtitleAi.
  ///
  /// In en, this message translates to:
  /// **'Offline + {provider} AI enabled'**
  String settingsQuickAddSubtitleAi(String provider);

  /// No description provided for @quickAddSettingsSpeechSection.
  ///
  /// In en, this message translates to:
  /// **'Voice Recognition'**
  String get quickAddSettingsSpeechSection;

  /// No description provided for @quickAddSettingsSpeechLanguage.
  ///
  /// In en, this message translates to:
  /// **'Speech language'**
  String get quickAddSettingsSpeechLanguage;

  /// No description provided for @quickAddSpeechLocaleAuto.
  ///
  /// In en, this message translates to:
  /// **'Match app language'**
  String get quickAddSpeechLocaleAuto;

  /// No description provided for @quickAddSpeechLocaleArEg.
  ///
  /// In en, this message translates to:
  /// **'Arabic (Egypt)'**
  String get quickAddSpeechLocaleArEg;

  /// No description provided for @quickAddSpeechLocaleArSa.
  ///
  /// In en, this message translates to:
  /// **'Arabic (Saudi Arabia)'**
  String get quickAddSpeechLocaleArSa;

  /// No description provided for @quickAddSpeechLocaleEnUs.
  ///
  /// In en, this message translates to:
  /// **'English (US)'**
  String get quickAddSpeechLocaleEnUs;

  /// No description provided for @quickAddSettingsAiSection.
  ///
  /// In en, this message translates to:
  /// **'Optional AI Enhancement (BYOK)'**
  String get quickAddSettingsAiSection;

  /// No description provided for @quickAddSettingsProviderLabel.
  ///
  /// In en, this message translates to:
  /// **'AI Provider'**
  String get quickAddSettingsProviderLabel;

  /// No description provided for @quickAddSettingsAiToggleTitle.
  ///
  /// In en, this message translates to:
  /// **'Enable {provider} AI'**
  String quickAddSettingsAiToggleTitle(String provider);

  /// No description provided for @quickAddSettingsAiToggleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Improves complex Arabic dialect and ambiguous phrasing when offline parsing isn\'t sure.'**
  String get quickAddSettingsAiToggleSubtitle;

  /// No description provided for @quickAddSettingsPrivacyBody.
  ///
  /// In en, this message translates to:
  /// **'Privacy first: only the sentence you enter plus your category and account names are sent to {provider}. Balances, amounts history, and your database never leave your phone. Your API key is stored encrypted on this device and never included in backups.'**
  String quickAddSettingsPrivacyBody(String provider);

  /// No description provided for @quickAddSettingsApiKeyLabel.
  ///
  /// In en, this message translates to:
  /// **'{provider} API key'**
  String quickAddSettingsApiKeyLabel(String provider);

  /// No description provided for @quickAddSettingsApiKeySaved.
  ///
  /// In en, this message translates to:
  /// **'API key saved securely on this device'**
  String get quickAddSettingsApiKeySaved;

  /// No description provided for @quickAddSettingsSaveKey.
  ///
  /// In en, this message translates to:
  /// **'Save key'**
  String get quickAddSettingsSaveKey;

  /// No description provided for @quickAddSettingsTestKey.
  ///
  /// In en, this message translates to:
  /// **'Test key'**
  String get quickAddSettingsTestKey;

  /// No description provided for @quickAddSettingsRemoveKey.
  ///
  /// In en, this message translates to:
  /// **'Remove key'**
  String get quickAddSettingsRemoveKey;

  /// No description provided for @quickAddSettingsTesting.
  ///
  /// In en, this message translates to:
  /// **'Testing connection…'**
  String get quickAddSettingsTesting;

  /// No description provided for @quickAddSettingsTestSuccess.
  ///
  /// In en, this message translates to:
  /// **'Connected to {provider} successfully'**
  String quickAddSettingsTestSuccess(String provider);

  /// No description provided for @quickAddSettingsTestFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t verify key. Check your key and internet connection.'**
  String get quickAddSettingsTestFailed;

  /// No description provided for @quickAddSettingsKeyRemoved.
  ///
  /// In en, this message translates to:
  /// **'API key removed and AI disabled'**
  String get quickAddSettingsKeyRemoved;

  /// No description provided for @manageCyclesTitle.
  ///
  /// In en, this message translates to:
  /// **'Manage Cycles'**
  String get manageCyclesTitle;

  /// No description provided for @manageCyclesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'View recorded cycles and remove cycle data'**
  String get manageCyclesSubtitle;

  /// No description provided for @manageCyclesInfoBanner.
  ///
  /// In en, this message translates to:
  /// **'Deleting a past cycle removes all of its records and removes it from history. Clearing the current cycle removes its records and resets budgets to defaults.'**
  String get manageCyclesInfoBanner;

  /// No description provided for @manageCyclesNoActivity.
  ///
  /// In en, this message translates to:
  /// **'No activity recorded'**
  String get manageCyclesNoActivity;

  /// No description provided for @manageCyclesTransactionsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 transaction} other{{count} transactions}}'**
  String manageCyclesTransactionsCount(int count);

  /// No description provided for @manageCyclesTransfersCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 transfer} other{{count} transfers}}'**
  String manageCyclesTransfersCount(int count);

  /// No description provided for @manageCyclesRecurringCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 recurring record} other{{count} recurring records}}'**
  String manageCyclesRecurringCount(int count);

  /// No description provided for @manageCyclesSweepsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 savings sweep} other{{count} savings sweeps}}'**
  String manageCyclesSweepsCount(int count);

  /// No description provided for @clearCycleAction.
  ///
  /// In en, this message translates to:
  /// **'Clear data'**
  String get clearCycleAction;

  /// No description provided for @deleteCycleAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteCycleAction;

  /// No description provided for @deleteCycleDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete cycle?'**
  String get deleteCycleDialogTitle;

  /// No description provided for @clearCycleDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear current cycle?'**
  String get clearCycleDialogTitle;

  /// No description provided for @deleteCycleDialogLead.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete {range}? This will permanently remove:'**
  String deleteCycleDialogLead(String range);

  /// No description provided for @clearCycleDialogLead.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to clear {range}? This will reset budgets to defaults and permanently remove:'**
  String clearCycleDialogLead(String range);

  /// No description provided for @deleteCycleBudgetsBullet.
  ///
  /// In en, this message translates to:
  /// **'Custom category budgets, alerts, and cycle history entry'**
  String get deleteCycleBudgetsBullet;

  /// No description provided for @clearCycleBudgetsBullet.
  ///
  /// In en, this message translates to:
  /// **'Custom category budgets and alerts (reset to defaults)'**
  String get clearCycleBudgetsBullet;

  /// No description provided for @deleteCycleCannotUndo.
  ///
  /// In en, this message translates to:
  /// **'This action cannot be undone.'**
  String get deleteCycleCannotUndo;

  /// No description provided for @deleteCycleConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'Delete cycle'**
  String get deleteCycleConfirmButton;

  /// No description provided for @clearCycleConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'Clear cycle'**
  String get clearCycleConfirmButton;

  /// No description provided for @cycleDeletedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Cycle data removed.'**
  String get cycleDeletedSnackbar;

  /// No description provided for @cycleClearedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Current cycle cleared and reset.'**
  String get cycleClearedSnackbar;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
