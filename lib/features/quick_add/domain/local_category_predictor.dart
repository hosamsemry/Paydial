import 'package:paydial/features/categories/domain/category.dart';
import 'package:paydial/features/quick_add/domain/transaction_text_parser.dart';
import 'package:paydial/features/transactions/domain/transaction_model.dart';

/// Minimal, privacy-safe training sample from past user transactions
/// (only note, categoryId, and type — never amounts or balances).
class CategoryHistorySample {
  final String note;
  final String categoryId;
  final TransactionType type;

  const CategoryHistorySample({
    required this.note,
    required this.categoryId,
    required this.type,
  });
}

/// Result of predicting a category from local user history.
class CategoryPrediction {
  final String categoryId;
  final double score;

  const CategoryPrediction({
    required this.categoryId,
    required this.score,
  });
}

/// Lightweight, 100% offline category predictor trained on the user's own
/// past transaction notes using normalized token-frequency / TF-IDF scoring.
class LocalCategoryPredictor {
  /// Stopwords ignored during token matching so prepositions/verbs don't skew
  /// category predictions.
  static const Set<String> _stopwords = {
    'the', 'for', 'from', 'with', 'paid', 'spent', 'bought', 'got', 'received',
    'today', 'yesterday', 'egp', 'sar', 'aed', 'usd', 'eur', 'gbp', 'cash',
    'card', 'bank', 'wallet', 'my', 'at', 'in', 'on', 'to', 'of', 'and',
    'من', 'في', 'علي', 'الي', 'عن', 'مع', 'دفعت', 'صرفت', 'اشتريت', 'قبضت',
    'استلمت', 'جنيه', 'ريال', 'درهم', 'دولار', 'امبارح', 'امس', 'النهارده',
    'اليوم', 'كاش', 'كارت', 'محفظه', 'بنك',
  };

  /// `token -> (categoryId -> weighted count)` separated by transaction type.
  final Map<TransactionType, Map<String, Map<String, double>>> _tokenCounts;
  final Map<TransactionType, Map<String, double>> _categoryTotals;

  LocalCategoryPredictor._(this._tokenCounts, this._categoryTotals);

  factory LocalCategoryPredictor.empty() => LocalCategoryPredictor._(
        {TransactionType.expense: {}, TransactionType.income: {}},
        {TransactionType.expense: {}, TransactionType.income: {}},
      );

  /// Builds an index from historical samples ordered newest-first.
  /// Newer samples receive slightly higher recency weight.
  factory LocalCategoryPredictor.fromSamples(
    List<CategoryHistorySample> samples,
  ) {
    final tokenCounts = <TransactionType, Map<String, Map<String, double>>>{
      TransactionType.expense: {},
      TransactionType.income: {},
    };
    final categoryTotals = <TransactionType, Map<String, double>>{
      TransactionType.expense: {},
      TransactionType.income: {},
    };

    for (int i = 0; i < samples.length; i++) {
      final sample = samples[i];
      if (sample.categoryId.isEmpty || sample.note.trim().isEmpty) continue;
      // Gentle recency boost: newest gets 1.5x, oldest approaches 1.0x.
      final recencyWeight = 1.0 + (0.5 / (1 + i / 25));
      final tokens = _meaningfulTokens(sample.note);
      if (tokens.isEmpty) continue;

      final typeMap = tokenCounts[sample.type]!;
      final totals = categoryTotals[sample.type]!;
      totals[sample.categoryId] =
          (totals[sample.categoryId] ?? 0) + recencyWeight;

      for (final token in tokens.toSet()) {
        final byCategory = typeMap.putIfAbsent(token, () => {});
        byCategory[sample.categoryId] =
            (byCategory[sample.categoryId] ?? 0) + recencyWeight;
      }
    }

    return LocalCategoryPredictor._(tokenCounts, categoryTotals);
  }

  static List<String> _meaningfulTokens(String text) {
    return tokenizeQuickAddText(text)
        .where((t) => !_stopwords.contains(t) && !RegExp(r'^\d+$').hasMatch(t))
        .toList(growable: false);
  }

  /// Predicts the most likely active category matching [type] for [utterance],
  /// or `null` if no meaningful overlap exists.
  CategoryPrediction? predict({
    required String utterance,
    required TransactionType type,
    required List<Category> activeCategories,
  }) {
    final tokens = _meaningfulTokens(utterance);
    if (tokens.isEmpty) return null;

    final allowedIds = activeCategories
        .where((c) =>
            c.isActive &&
            !isSavingsCategoryName(c.name) &&
            (type == TransactionType.income ? c.type.isIncome : c.type.isExpense))
        .map((c) => c.id)
        .toSet();
    if (allowedIds.isEmpty) return null;

    final typeMap = _tokenCounts[type] ?? const {};
    final totals = _categoryTotals[type] ?? const {};
    if (typeMap.isEmpty) return null;

    final scores = <String, double>{};
    for (final token in tokens.toSet()) {
      final byCategory = typeMap[token];
      if (byCategory == null || byCategory.isEmpty) continue;
      // Token specificity: tokens that strongly point to 1 category weigh more
      // than generic words spread across many categories.
      final totalForToken =
          byCategory.values.fold<double>(0, (sum, v) => sum + v);
      if (totalForToken <= 0) continue;

      for (final entry in byCategory.entries) {
        if (!allowedIds.contains(entry.key)) continue;
        final purity = entry.value / totalForToken;
        final catTotal = totals[entry.key] ?? 1.0;
        final frequencyBoost = (entry.value / (catTotal + 1.0)).clamp(0.1, 1.0);
        // Combined score rewards both category purity and repeated history.
        final contribution = purity * (0.6 + 0.4 * frequencyBoost) *
            (entry.value >= 2 ? 1.25 : 1.0);
        scores[entry.key] = (scores[entry.key] ?? 0) + contribution;
      }
    }

    if (scores.isEmpty) return null;

    String? bestId;
    double bestScore = 0;
    for (final entry in scores.entries) {
      if (entry.value > bestScore) {
        bestScore = entry.value;
        bestId = entry.key;
      }
    }

    if (bestId == null || bestScore < 0.45) return null;
    return CategoryPrediction(categoryId: bestId, score: bestScore);
  }
}
