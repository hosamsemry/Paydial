import 'package:paydial/core/money/money.dart';
import 'package:paydial/features/accounts/domain/account.dart';
import 'package:paydial/features/categories/domain/category.dart';
import 'package:paydial/features/quick_add/domain/local_category_predictor.dart';
import 'package:paydial/features/quick_add/domain/quick_add_draft.dart';

/// Input context provided to any [TransactionTextParser].
///
/// Intentionally contains no balances or raw ledger amounts so cloud/AI
/// implementations can never leak sensitive financial totals.
class QuickAddParseContext {
  final String rawInput;
  final DateTime now;
  final String languageCode;
  final List<Category> categories;
  final List<Account> accounts;
  final AppCurrency defaultCurrency;
  final LocalCategoryPredictor? historyPredictor;

  const QuickAddParseContext({
    required this.rawInput,
    required this.now,
    required this.languageCode,
    required this.categories,
    required this.accounts,
    required this.defaultCurrency,
    this.historyPredictor,
  });

  List<Category> get activeCategories =>
      categories.where((c) => c.isActive).toList(growable: false);

  List<Account> get activeAccounts =>
      accounts.where((a) => !a.isArchived).toList(growable: false);

  Account? get defaultAccount {
    final active = activeAccounts;
    if (active.isEmpty) return null;
    for (final a in active) {
      if (a.isDefault) return a;
    }
    return active.first;
  }
}

/// Pluggable contract implemented by both the instant offline parser and the
/// optional opt-in AI parser.
abstract class TransactionTextParser {
  Future<QuickAddDraft> parse(QuickAddParseContext context);
}

/// Normalizes Arabic and Latin text for reliable matching across dialects:
/// strips Arabic diacritics/tatweel, folds alef/ta-marbuta/alef-maksura forms,
/// normalizes Eastern Arabic/Persian digits, and lowercases Latin characters.
String normalizeQuickAddText(String input) {
  var s = Money.normalizeDigits(input).toLowerCase();
  // Remove Arabic harakat (diacritics) and tatweel.
  s = s.replaceAll(RegExp(r'[\u064B-\u065F\u0670\u0640]'), '');
  // Normalize common Arabic orthographic variants.
  s = s
      .replaceAll('أ', 'ا')
      .replaceAll('إ', 'ا')
      .replaceAll('آ', 'ا')
      .replaceAll('ٱ', 'ا')
      .replaceAll('ة', 'ه')
      .replaceAll('ى', 'ي')
      .replaceAll('ؤ', 'و')
      .replaceAll('ئ', 'ي');
  return s.trim();
}

/// Splits normalized text into meaningful word tokens (Arabic + Latin + digits).
List<String> tokenizeQuickAddText(String input) {
  final normalized = normalizeQuickAddText(input);
  final matches = RegExp(r'[a-z0-9\u0621-\u064A]+').allMatches(normalized);
  return matches
      .map((m) => m.group(0)!)
      .where((t) => t.length >= 2)
      .toList(growable: false);
}
