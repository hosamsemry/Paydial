import 'package:paydial/core/money/money.dart';
import 'package:paydial/features/transactions/domain/transaction_model.dart';

/// Confidence level assigned to an individual parsed field.
enum FieldConfidence {
  /// Explicitly stated or unambiguously matched in the utterance.
  high,

  /// Inferred from defaults, local history, or weak hints.
  inferred,

  /// Could not be determined from the utterance.
  missing,
}

/// Which parser produced a [QuickAddDraft].
enum QuickAddParseSource {
  offline,
  ai,
}

/// Structured transaction draft extracted from a natural-language or voice
/// utterance. Always presented confirm-first before persisting to the ledger.
class QuickAddDraft {
  final TransactionType type;
  final Money? amount;
  final String? currencyCode;
  final String? categoryId;
  final String? accountId;
  final DateTime date;
  final String? note;
  final String rawInput;
  final QuickAddParseSource source;

  final FieldConfidence amountConfidence;
  final FieldConfidence categoryConfidence;
  final FieldConfidence accountConfidence;
  final FieldConfidence dateConfidence;
  final FieldConfidence typeConfidence;

  /// Optional non-fatal notice (e.g. "AI unavailable, used offline parser").
  final String? fallbackReason;

  const QuickAddDraft({
    required this.type,
    required this.amount,
    this.currencyCode,
    this.categoryId,
    this.accountId,
    required this.date,
    this.note,
    required this.rawInput,
    this.source = QuickAddParseSource.offline,
    this.amountConfidence = FieldConfidence.missing,
    this.categoryConfidence = FieldConfidence.missing,
    this.accountConfidence = FieldConfidence.inferred,
    this.dateConfidence = FieldConfidence.inferred,
    this.typeConfidence = FieldConfidence.inferred,
    this.fallbackReason,
  });

  /// Whether this draft has the minimum required fields for 1-tap Save
  /// (positive amount, plus a category for expenses).
  bool get isReadyForOneTapSave {
    if (amount == null || amount!.minorUnits <= 0) return false;
    if (type == TransactionType.expense &&
        (categoryId == null || categoryId!.isEmpty)) {
      return false;
    }
    return true;
  }

  /// Whether the offline result is weak enough that an opt-in AI pass could
  /// meaningfully improve it.
  bool get hasLowConfidence =>
      amountConfidence != FieldConfidence.high ||
      (type == TransactionType.expense &&
          categoryConfidence == FieldConfidence.missing);

  QuickAddDraft copyWith({
    TransactionType? type,
    Money? amount,
    bool clearAmount = false,
    String? currencyCode,
    String? categoryId,
    bool clearCategory = false,
    String? accountId,
    bool clearAccount = false,
    DateTime? date,
    String? note,
    String? rawInput,
    QuickAddParseSource? source,
    FieldConfidence? amountConfidence,
    FieldConfidence? categoryConfidence,
    FieldConfidence? accountConfidence,
    FieldConfidence? dateConfidence,
    FieldConfidence? typeConfidence,
    String? fallbackReason,
    bool clearFallbackReason = false,
  }) {
    return QuickAddDraft(
      type: type ?? this.type,
      amount: clearAmount ? null : (amount ?? this.amount),
      currencyCode: currencyCode ?? this.currencyCode,
      categoryId: clearCategory ? null : (categoryId ?? this.categoryId),
      accountId: clearAccount ? null : (accountId ?? this.accountId),
      date: date ?? this.date,
      note: note ?? this.note,
      rawInput: rawInput ?? this.rawInput,
      source: source ?? this.source,
      amountConfidence: amountConfidence ?? this.amountConfidence,
      categoryConfidence: categoryConfidence ?? this.categoryConfidence,
      accountConfidence: accountConfidence ?? this.accountConfidence,
      dateConfidence: dateConfidence ?? this.dateConfidence,
      typeConfidence: typeConfidence ?? this.typeConfidence,
      fallbackReason: clearFallbackReason
          ? null
          : (fallbackReason ?? this.fallbackReason),
    );
  }
}
