import 'package:flutter_test/flutter_test.dart';
import 'package:money_tracker/core/date/budget_cycle.dart';
import 'package:money_tracker/core/money/money.dart';
import 'package:money_tracker/features/bills/domain/recurring_bill.dart';
import 'package:money_tracker/features/presets/domain/transaction_preset.dart';
import 'package:money_tracker/features/reports/domain/spending_pattern_service.dart';
import 'package:money_tracker/features/transactions/domain/transaction_model.dart';

void main() {
  const service = SpendingPatternService();

  final cycleSep = BudgetCycle(
    id: 'sep',
    startDate: DateTime(2026, 9, 1),
    endDate: DateTime(2026, 9, 30),
  );
  final cycleOct = BudgetCycle(
    id: 'oct',
    startDate: DateTime(2026, 10, 1),
    endDate: DateTime(2026, 10, 31),
  );
  final cycleNov = BudgetCycle(
    id: 'nov',
    startDate: DateTime(2026, 11, 1),
    endDate: DateTime(2026, 11, 30),
  );
  final allCycles = [cycleSep, cycleOct, cycleNov];

  TransactionModel makeTx({
    required String id,
    required int major,
    required DateTime date,
    String? categoryId = 'food',
    String? categoryName = 'Food',
    String? note,
  }) {
    return TransactionModel(
      id: id,
      type: TransactionType.expense,
      amount: Money.fromMajorUnits(major),
      categoryId: categoryId,
      categoryName: categoryName,
      note: note,
      date: date,
      createdAt: date,
      updatedAt: date,
    );
  }

  group('SpendingPatternService', () {
    test('detects hidden recurring bill across cycles and skips already-tracked bills', () {
      final txs = [
        makeTx(
          id: 'b1',
          major: 450,
          date: DateTime(2026, 9, 5),
          categoryId: 'util',
          categoryName: 'Internet',
          note: 'WE Internet',
        ),
        makeTx(
          id: 'b2',
          major: 460,
          date: DateTime(2026, 10, 6),
          categoryId: 'util',
          categoryName: 'Internet',
          note: '  we   internet ',
        ),
        makeTx(
          id: 'b3',
          major: 455,
          date: DateTime(2026, 11, 5),
          categoryId: 'util',
          categoryName: 'Internet',
          note: 'WE Internet',
        ),
      ];

      final nudges = service.detect(
        currentCycle: cycleNov,
        allCycles: allCycles,
        allTransactions: txs,
        existingBills: const [],
        billPaymentTransactionIds: const {},
        existingPresets: const [],
        today: DateTime(2026, 11, 12),
      );

      final billNudge = nudges.whereType<RecurringBillNudge>().single;
      expect(billNudge.title, 'WE Internet');
      expect(billNudge.cycleCount, 3);
      expect(billNudge.typicalDayOfMonth, 5);
      expect(billNudge.estimatedAmount, Money.fromMajorUnits(455));
      // Paid Nov 5 -> today is Nov 12 (within 15 days) -> next due is Dec 5.
      expect(billNudge.nextSuggestedDueDate, DateTime(2026, 12, 5));

      // Even on the exact day it was paid (Nov 5), next due advances to Dec 5, not today.
      final onPaidDay = service.detect(
        currentCycle: cycleNov,
        allCycles: allCycles,
        allTransactions: txs,
        existingBills: const [],
        billPaymentTransactionIds: const {},
        existingPresets: const [],
        today: DateTime(2026, 11, 5),
      );
      expect(
        onPaidDay.whereType<RecurringBillNudge>().single.nextSuggestedDueDate,
        DateTime(2026, 12, 5),
      );

      // Once tracked as an active RecurringBill, it disappears.
      final trackedBill = RecurringBill(
        id: 'bill1',
        title: 'we internet',
        type: TransactionType.expense,
        amount: Money.fromMajorUnits(455),
        frequency: BillFrequency.monthly,
        anchorDate: DateTime(2026, 11, 5),
        isVariable: false,
        isActive: true,
        createdAt: DateTime(2026, 11, 5),
        updatedAt: DateTime(2026, 11, 5),
      );
      final afterTracked = service.detect(
        currentCycle: cycleNov,
        allCycles: allCycles,
        allTransactions: txs,
        existingBills: [trackedBill],
        billPaymentTransactionIds: const {},
        existingPresets: const [],
        today: DateTime(2026, 11, 12),
      );
      expect(afterTracked.whereType<RecurringBillNudge>(), isEmpty);
    });

    test('detects frequent repeated expense as 1-tap preset and skips existing presets', () {
      final txs = [
        makeTx(id: 'm1', major: 20, date: DateTime(2026, 11, 2), categoryId: 'tr', categoryName: 'Transport', note: 'Metro'),
        makeTx(id: 'm2', major: 20, date: DateTime(2026, 11, 4), categoryId: 'tr', categoryName: 'Transport', note: 'Metro'),
        makeTx(id: 'm3', major: 20, date: DateTime(2026, 11, 6), categoryId: 'tr', categoryName: 'Transport', note: 'metro'),
        makeTx(id: 'm4', major: 20, date: DateTime(2026, 11, 9), categoryId: 'tr', categoryName: 'Transport', note: 'Metro'),
      ];

      final nudges = service.detect(
        currentCycle: cycleNov,
        allCycles: allCycles,
        allTransactions: txs,
        existingBills: const [],
        billPaymentTransactionIds: const {},
        existingPresets: const [],
        today: DateTime(2026, 11, 12),
      );

      final presetNudge = nudges.whereType<PresetSuggestionNudge>().single;
      expect(presetNudge.title, 'Metro');
      expect(presetNudge.amount, Money.fromMajorUnits(20));
      expect(presetNudge.occurrences, 4);

      // Once saved as a preset, it is no longer suggested.
      final existingPreset = TransactionPreset(
        id: 'p1',
        title: 'Metro',
        type: TransactionType.expense,
        amount: Money.fromMajorUnits(20),
        categoryId: 'tr',
        createdAt: DateTime(2026, 11, 10),
      );
      final afterSaved = service.detect(
        currentCycle: cycleNov,
        allCycles: allCycles,
        allTransactions: txs,
        existingBills: const [],
        billPaymentTransactionIds: const {},
        existingPresets: [existingPreset],
        today: DateTime(2026, 11, 12),
      );
      expect(afterSaved.whereType<PresetSuggestionNudge>(), isEmpty);
    });

    test('detects category pace anomaly vs same elapsed day in prior cycles', () {
      // Day 10 of Nov: Transport spent 1,000 across 2 days.
      // In Sep & Oct first 10 days: Transport spent 500 each (avg 500 -> +100% anomaly).
      // Rent spent 4,000 -> fixed category, must NEVER trigger pace anomaly!
      final txs = [
        makeTx(id: 's1', major: 250, date: DateTime(2026, 9, 3), categoryId: 'tr', categoryName: 'Transport'),
        makeTx(id: 's2', major: 250, date: DateTime(2026, 9, 7), categoryId: 'tr', categoryName: 'Transport'),
        makeTx(id: 'o1', major: 300, date: DateTime(2026, 10, 2), categoryId: 'tr', categoryName: 'Transport'),
        makeTx(id: 'o2', major: 200, date: DateTime(2026, 10, 8), categoryId: 'tr', categoryName: 'Transport'),
        makeTx(id: 'n1', major: 500, date: DateTime(2026, 11, 3), categoryId: 'tr', categoryName: 'Transport'),
        makeTx(id: 'n2', major: 500, date: DateTime(2026, 11, 8), categoryId: 'tr', categoryName: 'Transport'),
        // Fixed obligation category
        makeTx(id: 'rs', major: 2000, date: DateTime(2026, 9, 2), categoryId: 'rent', categoryName: 'Rent'),
        makeTx(id: 'ro', major: 2000, date: DateTime(2026, 10, 2), categoryId: 'rent', categoryName: 'Rent'),
        makeTx(id: 'rn1', major: 3000, date: DateTime(2026, 11, 2), categoryId: 'rent', categoryName: 'Rent'),
        makeTx(id: 'rn2', major: 3000, date: DateTime(2026, 11, 5), categoryId: 'rent', categoryName: 'Rent'),
      ];

      final nudges = service.detect(
        currentCycle: cycleNov,
        allCycles: allCycles,
        allTransactions: txs,
        existingBills: const [],
        billPaymentTransactionIds: const {},
        existingPresets: const [],
        today: DateTime(2026, 11, 10),
      );

      final anomaly = nudges.whereType<PaceAnomalyNudge>().single;
      expect(anomaly.categoryId, 'tr');
      expect(anomaly.percentAboveAverage, 100);
      expect(anomaly.elapsedDays, 10);
    });

    test('detects Thu-Sat weekend spending habit and respects dismissed IDs', () {
      // Nov 2026: Nov 5 = Thu, Nov 6 = Fri, Nov 7 = Sat, Nov 12 = Thu, Nov 13 = Fri, Nov 10 = Tue
      final txs = [
        makeTx(id: 'w1', major: 300, date: DateTime(2026, 11, 5), categoryId: 'social', categoryName: 'Social Life'),
        makeTx(id: 'w2', major: 250, date: DateTime(2026, 11, 6), categoryId: 'social', categoryName: 'Social Life'),
        makeTx(id: 'w3', major: 250, date: DateTime(2026, 11, 7), categoryId: 'social', categoryName: 'Social Life'),
        makeTx(id: 'w4', major: 200, date: DateTime(2026, 11, 12), categoryId: 'social', categoryName: 'Social Life'),
        makeTx(id: 'w5', major: 200, date: DateTime(2026, 11, 13), categoryId: 'social', categoryName: 'Social Life'),
        makeTx(id: 'w6', major: 100, date: DateTime(2026, 11, 10), categoryId: 'social', categoryName: 'Social Life'),
      ];

      final nudges = service.detect(
        currentCycle: cycleNov,
        allCycles: allCycles,
        allTransactions: txs,
        existingBills: const [],
        billPaymentTransactionIds: const {},
        existingPresets: const [],
        today: DateTime(2026, 11, 15),
      );

      final habit = nudges.whereType<WeekendHabitNudge>().single;
      expect(habit.categoryId, 'social');
      expect(habit.weekendPercent, 92);

      // Dismissing hides it permanently.
      final afterDismiss = service.detect(
        currentCycle: cycleNov,
        allCycles: allCycles,
        allTransactions: txs,
        existingBills: const [],
        billPaymentTransactionIds: const {},
        existingPresets: const [],
        today: DateTime(2026, 11, 15),
        dismissedNudgeIds: {habit.id},
      );
      expect(afterDismiss, isEmpty);
    });
  });
}
