import 'package:flutter_test/flutter_test.dart';
import 'package:paydial/core/money/money.dart';
import 'package:paydial/features/accounts/domain/account.dart';
import 'package:paydial/features/categories/domain/category.dart';
import 'package:paydial/features/quick_add/domain/local_category_predictor.dart';
import 'package:paydial/features/quick_add/domain/offline_quick_add_parser.dart';
import 'package:paydial/features/quick_add/domain/quick_add_draft.dart';
import 'package:paydial/features/quick_add/domain/transaction_text_parser.dart';
import 'package:paydial/features/transactions/domain/transaction_model.dart';

void main() {
  const parser = OfflineQuickAddParser();
  // Saturday 2026-12-05
  final now = DateTime(2026, 12, 5, 14, 30);
  final created = DateTime(2026, 1, 1);

  final enCategories = [
    Category(
      id: 'cat_food',
      name: 'Food & Dining',
      type: CategoryType.expense,
      createdAt: created,
      updatedAt: created,
    ),
    Category(
      id: 'cat_groceries',
      name: 'Groceries',
      type: CategoryType.expense,
      createdAt: created,
      updatedAt: created,
    ),
    Category(
      id: 'cat_transport',
      name: 'Transport',
      type: CategoryType.expense,
      createdAt: created,
      updatedAt: created,
    ),
    Category(
      id: 'cat_bills',
      name: 'Bills & Utilities',
      type: CategoryType.expense,
      createdAt: created,
      updatedAt: created,
    ),
    Category(
      id: 'cat_rent',
      name: 'Rent',
      type: CategoryType.expense,
      createdAt: created,
      updatedAt: created,
    ),
    Category(
      id: 'cat_health',
      name: 'Health',
      type: CategoryType.expense,
      createdAt: created,
      updatedAt: created,
    ),
    Category(
      id: 'cat_shopping',
      name: 'Shopping',
      type: CategoryType.expense,
      createdAt: created,
      updatedAt: created,
    ),
    Category(
      id: 'cat_savings',
      name: 'Savings',
      type: CategoryType.expense,
      createdAt: created,
      updatedAt: created,
    ),
    Category(
      id: 'cat_salary',
      name: 'Salary',
      type: CategoryType.income,
      createdAt: created,
      updatedAt: created,
    ),
    Category(
      id: 'cat_bonus',
      name: 'Bonus',
      type: CategoryType.income,
      createdAt: created,
      updatedAt: created,
    ),
  ];

  final arCategories = [
    Category(
      id: 'ar_food',
      name: 'أكل ومطاعم',
      type: CategoryType.expense,
      createdAt: created,
      updatedAt: created,
    ),
    Category(
      id: 'ar_groceries',
      name: 'سوبرماركت',
      type: CategoryType.expense,
      createdAt: created,
      updatedAt: created,
    ),
    Category(
      id: 'ar_transport',
      name: 'مواصلات',
      type: CategoryType.expense,
      createdAt: created,
      updatedAt: created,
    ),
    Category(
      id: 'ar_bills',
      name: 'فواتير',
      type: CategoryType.expense,
      createdAt: created,
      updatedAt: created,
    ),
    Category(
      id: 'ar_health',
      name: 'صحة',
      type: CategoryType.expense,
      createdAt: created,
      updatedAt: created,
    ),
    Category(
      id: 'ar_savings',
      name: 'مدخرات',
      type: CategoryType.expense,
      createdAt: created,
      updatedAt: created,
    ),
    Category(
      id: 'ar_salary',
      name: 'مرتب',
      type: CategoryType.income,
      createdAt: created,
      updatedAt: created,
    ),
    Category(
      id: 'ar_bonus',
      name: 'مكافأة',
      type: CategoryType.income,
      createdAt: created,
      updatedAt: created,
    ),
  ];

  final accounts = [
    Account(
      id: 'acc_instapay',
      name: 'InstaPay',
      type: AccountType.wallet,
      currencyCode: 'EGP',
      openingBalance: const Money.zero(),
      isDefault: true,
      createdAt: created,
      updatedAt: created,
    ),
    Account(
      id: 'acc_cib',
      name: 'CIB',
      type: AccountType.bank,
      currencyCode: 'EGP',
      openingBalance: const Money.zero(),
      createdAt: created,
      updatedAt: created,
    ),
    Account(
      id: 'acc_vfcash',
      name: 'Vodafone Cash',
      type: AccountType.wallet,
      currencyCode: 'EGP',
      openingBalance: const Money.zero(),
      createdAt: created,
      updatedAt: created,
    ),
  ];

  QuickAddDraft parseEn(
    String input, {
    LocalCategoryPredictor? predictor,
    AppCurrency currency = AppCurrency.egp,
  }) {
    return parser.parseSync(
      QuickAddParseContext(
        rawInput: input,
        now: now,
        languageCode: 'en',
        categories: enCategories,
        accounts: accounts,
        defaultCurrency: currency,
        historyPredictor: predictor,
      ),
    );
  }

  QuickAddDraft parseAr(
    String input, {
    LocalCategoryPredictor? predictor,
    AppCurrency currency = AppCurrency.egp,
  }) {
    return parser.parseSync(
      QuickAddParseContext(
        rawInput: input,
        now: now,
        languageCode: 'ar',
        categories: arCategories,
        accounts: accounts,
        defaultCurrency: currency,
        historyPredictor: predictor,
      ),
    );
  }

  group('English utterances', () {
    test('simple item and amount defaults account to None (not InstaPay)', () {
      final d = parseEn('coffee 85');
      expect(d.type, TransactionType.expense);
      expect(d.amount, Money.fromMajorUnits(85));
      expect(d.categoryId, 'cat_food');
      expect(d.accountId, isNull);
      expect(d.date, DateTime(2026, 12, 5));
      expect(d.note, 'coffee');
      expect(d.isReadyForOneTapSave, isTrue);
    });

    test('saying cash chooses None in accounts even when InstaPay is default', () {
      final d = parseEn('coffee 85 cash');
      expect(d.amount, Money.fromMajorUnits(85));
      expect(d.categoryId, 'cat_food');
      expect(d.accountId, isNull);
      expect(d.accountConfidence, FieldConfidence.high);
      expect(d.note, 'coffee');
    });

    test('saying instapay or vodafone cash selects that e-wallet', () {
      final d1 = parseEn('coffee 85 instapay');
      expect(d1.accountId, 'acc_instapay');
      final d2 = parseEn('coffee 85 vodafone cash');
      expect(d2.accountId, 'acc_vfcash');
    });

    test('grouped thousands with decimals, account, and relative date', () {
      final d = parseEn('paid 1,250.50 rent from CIB yesterday');
      expect(d.type, TransactionType.expense);
      expect(d.amount, Money.parse('1250.50'));
      expect(d.categoryId, 'cat_rent');
      expect(d.accountId, 'acc_cib');
      expect(d.accountConfidence, FieldConfidence.high);
      expect(d.date, DateTime(2026, 12, 4));
      expect(d.dateConfidence, FieldConfidence.high);
    });

    test('income utterance with salary keyword', () {
      final d = parseEn('received 15000 salary from CIB');
      expect(d.type, TransactionType.income);
      expect(d.typeConfidence, FieldConfidence.high);
      expect(d.amount, Money.fromMajorUnits(15000));
      expect(d.categoryId, 'cat_salary');
      expect(d.accountId, 'acc_cib');
    });

    test('spoken English number words', () {
      final d = parseEn('spent fifty on uber');
      expect(d.amount, Money.fromMajorUnits(50));
      expect(d.categoryId, 'cat_transport');
    });

    test('N days ago date does not steal amount', () {
      final d = parseEn('pharmacy 320 2 days ago');
      expect(d.amount, Money.fromMajorUnits(320));
      expect(d.date, DateTime(2026, 12, 3));
      expect(d.categoryId, 'cat_health');
    });

    test('explicit weekday date (last Friday from Saturday Dec 5 -> Dec 4)', () {
      final d = parseEn('dinner 450 last friday');
      expect(d.amount, Money.fromMajorUnits(450));
      expect(d.date, DateTime(2026, 12, 4));
      expect(d.categoryId, 'cat_food');
    });

    test('explicit DD/MM date', () {
      final d = parseEn('internet bill 290 on 01/12');
      expect(d.amount, Money.fromMajorUnits(290));
      expect(d.date, DateTime(2026, 12, 1));
      expect(d.categoryId, 'cat_bills');
    });

    test('explicit USD currency symbol', () {
      final d = parseEn(r'netflix $15');
      expect(d.amount, Money.fromMajorUnits(15));
      expect(d.currencyCode, 'USD');
    });
  });

  group('Arabic (Egyptian, Gulf, MSA) & Franco-Arabic utterances', () {
    test('Egyptian Arabic with Eastern numerals, Uber, CIB, yesterday', () {
      final d = parseAr('دفعت ١٨٠ جنيه أوبر للمطار من CIB امبارح');
      expect(d.type, TransactionType.expense);
      expect(d.amount, Money.fromMajorUnits(180));
      expect(d.currencyCode, 'EGP');
      expect(d.categoryId, 'ar_transport');
      expect(d.accountId, 'acc_cib');
      expect(d.date, DateTime(2026, 12, 4));
      expect(d.note, contains('أوبر'));
    });

    test('attached Arabic preposition ب before digits and كاش selects None', () {
      final d = parseAr('قهوة ب٧٥ كاش');
      expect(d.amount, Money.fromMajorUnits(75));
      expect(d.categoryId, 'ar_food');
      expect(d.accountId, isNull);
      expect(d.accountConfidence, FieldConfidence.high);
    });

    test('Arabic spoken compound number: مية وخمسين سوبرماركت', () {
      final d = parseAr('مية وخمسين سوبرماركت');
      expect(d.amount, Money.fromMajorUnits(150));
      expect(d.categoryId, 'ar_groceries');
    });

    test('Arabic spoken thousands + half: ألف ونص ايجار/فواتير', () {
      final d = parseAr('دفعت ألف ونص فاتورة كهرباء أول امبارح');
      expect(d.amount, Money.fromMajorUnits(1500));
      expect(d.categoryId, 'ar_bills');
      expect(d.date, DateTime(2026, 12, 3));
    });

    test('Arabic number + ونص fractional suffix: 10 ونص قهوة', () {
      final d = parseAr('10 ونص قهوة');
      expect(d.amount, Money.parse('10.50'));
      expect(d.categoryId, 'ar_food');
    });

    test('Arabic income utterance: قبضت ٥٠٠٠ مكافأة', () {
      final d = parseAr('قبضت ٥٠٠٠ مكافأة');
      expect(d.type, TransactionType.income);
      expect(d.amount, Money.fromMajorUnits(5000));
      expect(d.categoryId, 'ar_bonus');
    });

    test('Gulf Arabic with SAR currency', () {
      final d = parseAr('صرفت 45 ريال كوفي', currency: AppCurrency.sar);
      expect(d.amount, Money.fromMajorUnits(45));
      expect(d.currencyCode, 'SAR');
      expect(d.categoryId, 'ar_food');
    });

    test('Gulf Arabic with AED currency', () {
      final d = parseAr('فاتورة نت 250 درهم', currency: AppCurrency.aed);
      expect(d.amount, Money.fromMajorUnits(250));
      expect(d.currencyCode, 'AED');
      expect(d.categoryId, 'ar_bills');
    });

    test('Franco-Arabic mixed utterance with account and yesterday', () {
      final d = parseEn('120 talabat men cib embara7');
      expect(d.amount, Money.fromMajorUnits(120));
      expect(d.categoryId, 'cat_food');
      expect(d.accountId, 'acc_cib');
      expect(d.date, DateTime(2026, 12, 4));
    });

    test('Arabic diacritics and orthographic variants fold cleanly', () {
      final d = parseAr('دَفَعْتُ 200 صَيْدَلِيَّة امس');
      expect(d.amount, Money.fromMajorUnits(200));
      expect(d.categoryId, 'ar_health');
      expect(d.date, DateTime(2026, 12, 4));
    });

    test('Arabic sentence with quantity vs price and definite article (السوق + 2 كيلو موز ب 20 جنيه)', () {
      final dAr = parseAr('انا رحت السوق و اشتريت 2 كيلو موز ب 20 جنيه');
      expect(dAr.type, TransactionType.expense);
      expect(dAr.amount, Money.fromMajorUnits(20));
      expect(dAr.currencyCode, 'EGP');
      expect(dAr.categoryId, 'ar_groceries');
      expect(dAr.accountId, isNull);
      expect(dAr.isReadyForOneTapSave, isTrue);

      // Same Arabic utterance when user has English category names (e.g. Groceries).
      final dEnCats = parseEn('انا رحت السوق و اشتريت 2 كيلو موز ب 20 جنيه');
      expect(dEnCats.amount, Money.fromMajorUnits(20));
      expect(dEnCats.categoryId, 'cat_groceries');
      expect(dEnCats.isReadyForOneTapSave, isTrue);
    });

    test('Arabic definite article الـ matches categories (رحت الصيدلية ب 90)', () {
      final d = parseAr('رحت الصيدلية وجبت دوا ب 90');
      expect(d.amount, Money.fromMajorUnits(90));
      expect(d.categoryId, 'ar_health');
    });

    test('English quantity vs total price (bought 3 cups of coffee for 240)', () {
      final d = parseEn('bought 3 cups of coffee for 240');
      expect(d.amount, Money.fromMajorUnits(240));
      expect(d.categoryId, 'cat_food');
    });
  });

  group('Edge cases & guardrails', () {
    test('rejects ambiguous separator per Paydial Money rules', () {
      final d = parseEn('coffee 12,3456');
      expect(d.amount, isNull);
      expect(d.amountConfidence, FieldConfidence.missing);
      expect(d.isReadyForOneTapSave, isFalse);
    });

    test('accepts unambiguous decimal comma (12,5 -> 12.50)', () {
      final d = parseEn('coffee 12,5');
      expect(d.amount, Money.parse('12.50'));
    });

    test('empty input returns safe empty draft', () {
      final d = parseEn('   ');
      expect(d.amount, isNull);
      expect(d.categoryId, isNull);
      expect(d.isReadyForOneTapSave, isFalse);
    });

    test('missing amount blocks 1-tap save even if category matched', () {
      final d = parseEn('uber to airport');
      expect(d.amount, isNull);
      expect(d.categoryId, 'cat_transport');
      expect(d.isReadyForOneTapSave, isFalse);
      expect(d.hasLowConfidence, isTrue);
    });

    test('unknown merchant without history leaves category missing (never guesses Savings)', () {
      final d = parseEn('400 zyxwidget');
      expect(d.amount, Money.fromMajorUnits(400));
      expect(d.categoryId, isNull);
      expect(d.categoryConfidence, FieldConfidence.missing);
      expect(d.isReadyForOneTapSave, isFalse);
    });

    test('local history predictor teaches custom merchant offline', () {
      final predictor = LocalCategoryPredictor.fromSamples([
        const CategoryHistorySample(
          note: 'zyxwidget monthly box',
          categoryId: 'cat_shopping',
          type: TransactionType.expense,
        ),
        const CategoryHistorySample(
          note: 'zyxwidget order',
          categoryId: 'cat_shopping',
          type: TransactionType.expense,
        ),
      ]);
      final d = parseEn('400 zyxwidget', predictor: predictor);
      expect(d.categoryId, 'cat_shopping');
      expect(d.isReadyForOneTapSave, isTrue);
    });
  });
}
