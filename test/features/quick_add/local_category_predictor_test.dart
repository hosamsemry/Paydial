import 'package:flutter_test/flutter_test.dart';
import 'package:paydial/features/categories/domain/category.dart';
import 'package:paydial/features/quick_add/domain/local_category_predictor.dart';
import 'package:paydial/features/transactions/domain/transaction_model.dart';

void main() {
  final created = DateTime(2026, 1, 1);
  final categories = [
    Category(
      id: 'food',
      name: 'Food',
      type: CategoryType.expense,
      createdAt: created,
      updatedAt: created,
    ),
    Category(
      id: 'transport',
      name: 'Transport',
      type: CategoryType.expense,
      createdAt: created,
      updatedAt: created,
    ),
    Category(
      id: 'savings',
      name: 'Savings',
      type: CategoryType.expense,
      createdAt: created,
      updatedAt: created,
    ),
    Category(
      id: 'freelance',
      name: 'Freelance',
      type: CategoryType.income,
      createdAt: created,
      updatedAt: created,
    ),
  ];

  test('learns custom Arabic & English merchants from past notes', () {
    final predictor = LocalCategoryPredictor.fromSamples(const [
      CategoryHistorySample(
        note: 'طلبات عشاء',
        categoryId: 'food',
        type: TransactionType.expense,
      ),
      CategoryHistorySample(
        note: 'طلبات غدا',
        categoryId: 'food',
        type: TransactionType.expense,
      ),
      CategoryHistorySample(
        note: 'Swvl morning ride',
        categoryId: 'transport',
        type: TransactionType.expense,
      ),
    ]);

    final arPred = predictor.predict(
      utterance: 'دفعت 140 طلبات',
      type: TransactionType.expense,
      activeCategories: categories,
    );
    expect(arPred?.categoryId, 'food');

    final enPred = predictor.predict(
      utterance: '50 swvl',
      type: TransactionType.expense,
      activeCategories: categories,
    );
    expect(enPred?.categoryId, 'transport');
  });

  test('respects transaction type separation and ignores Savings', () {
    final predictor = LocalCategoryPredictor.fromSamples(const [
      CategoryHistorySample(
        note: 'Upwork milestone',
        categoryId: 'freelance',
        type: TransactionType.income,
      ),
      CategoryHistorySample(
        note: 'Emergency stash',
        categoryId: 'savings',
        type: TransactionType.expense,
      ),
    ]);

    expect(
      predictor.predict(
        utterance: '500 upwork',
        type: TransactionType.expense,
        activeCategories: categories,
      ),
      isNull,
    );

    expect(
      predictor.predict(
        utterance: '500 upwork',
        type: TransactionType.income,
        activeCategories: categories,
      )?.categoryId,
      'freelance',
    );

    expect(
      predictor.predict(
        utterance: '200 emergency stash',
        type: TransactionType.expense,
        activeCategories: categories,
      ),
      isNull,
    );
  });
}
