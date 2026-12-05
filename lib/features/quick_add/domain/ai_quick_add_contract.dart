import 'dart:convert';

import 'package:paydial/core/money/money.dart';
import 'package:paydial/features/categories/domain/category.dart';
import 'package:paydial/features/quick_add/domain/quick_add_draft.dart';
import 'package:paydial/features/quick_add/domain/transaction_text_parser.dart';
import 'package:paydial/features/transactions/domain/transaction_model.dart';

/// Supported opt-in BYOK cloud AI providers for Quick Add.
enum AiQuickAddProvider {
  gemini(
    code: 'gemini',
    displayName: 'Gemini',
    serviceName: 'Google Gemini',
    defaultModel: 'gemini-2.5-flash',
    keyHintEn: 'Paste your Google AI Studio key',
    keyHintAr: 'الصق مفتاحك من Google AI Studio',
    secretStorageKey: 'quick_add_gemini_api_key',
  ),
  openai(
    code: 'openai',
    displayName: 'OpenAI',
    serviceName: 'OpenAI',
    defaultModel: 'gpt-4o-mini',
    keyHintEn: 'Paste your OpenAI key (sk-...)',
    keyHintAr: 'الصق مفتاح OpenAI الخاص بك (sk-...)',
    secretStorageKey: 'quick_add_openai_api_key',
  ),
  deepseek(
    code: 'deepseek',
    displayName: 'DeepSeek',
    serviceName: 'DeepSeek',
    defaultModel: 'deepseek-chat',
    keyHintEn: 'Paste your DeepSeek API key',
    keyHintAr: 'الصق مفتاح DeepSeek الخاص بك',
    secretStorageKey: 'quick_add_deepseek_api_key',
  ),
  groq(
    code: 'groq',
    displayName: 'Groq',
    serviceName: 'Groq',
    defaultModel: 'llama-3.3-70b-versatile',
    keyHintEn: 'Paste your Groq API key (gsk_...)',
    keyHintAr: 'الصق مفتاح Groq الخاص بك (gsk_...)',
    secretStorageKey: 'quick_add_groq_api_key',
  );

  final String code;
  final String displayName;
  final String serviceName;
  final String defaultModel;
  final String keyHintEn;
  final String keyHintAr;
  final String secretStorageKey;

  const AiQuickAddProvider({
    required this.code,
    required this.displayName,
    required this.serviceName,
    required this.defaultModel,
    required this.keyHintEn,
    required this.keyHintAr,
    required this.secretStorageKey,
  });

  static AiQuickAddProvider fromCode(String? raw) {
    for (final p in values) {
      if (p.code == raw) return p;
    }
    return AiQuickAddProvider.gemini;
  }
}

/// Exception thrown when an opt-in cloud AI Quick-Add call cannot complete.
class AiQuickAddException implements Exception {
  final String code;
  final String message;

  const AiQuickAddException(this.code, this.message);

  @override
  String toString() => 'AiQuickAddException($code): $message';
}

/// Shared contract for all opt-in cloud AI parsers (Gemini, OpenAI, DeepSeek, Groq).
abstract class AiQuickAddParser implements TransactionTextParser {
  Future<bool> testApiKey(String apiKey);
}

/// Shared system prompt enforced across every provider.
const String quickAddAiSystemInstruction =
    'You extract a single personal finance transaction from short English, '
    'Arabic (including Egyptian and Gulf dialects), or Franco-Arabic text. '
    'Return ONLY a single JSON object with these keys: '
    '"type" ("expense" or "income", default "expense"), '
    '"amount" (plain ASCII decimal string like "180" or "1250.50", or null if no amount is stated — never guess), '
    '"currencyCode" (one of "EGP", "SAR", "AED", "USD", "EUR", "GBP", "NONE", or null), '
    '"categoryName" (must exactly match one item from expenseCategories if expense or incomeCategories if income, or null if unsure), '
    '"accountName" (must exactly match one item from accounts ONLY if explicitly mentioned; return null if the user says "cash", "كاش", "none", or does not mention an account), '
    '"dateIso" (YYYY-MM-DD resolved relative to today), '
    '"note" (concise cleaned description in the original language, or null).';

/// Builds the minimal, privacy-sanitized user payload shared by all providers.
/// Never includes balances, transaction history, internal DB IDs, or Savings.
String buildSanitizedQuickAddPayload(QuickAddParseContext context) {
  final todayIso = _formatIsoDate(context.now);
  final expenseCategories = context.activeCategories
      .where((c) => c.type.isExpense && !isSavingsCategoryName(c.name))
      .map((c) => c.name)
      .toList(growable: false);
  final incomeCategories = context.activeCategories
      .where((c) => c.type.isIncome)
      .map((c) => c.name)
      .toList(growable: false);
  final accountNames =
      context.activeAccounts.map((a) => a.name).toList(growable: false);

  return jsonEncode({
    'utterance': context.rawInput.trim(),
    'locale': context.languageCode,
    'today': todayIso,
    'defaultCurrency': context.defaultCurrency.code,
    'expenseCategories': expenseCategories,
    'incomeCategories': incomeCategories,
    'accounts': accountNames,
  });
}

/// Strips optional markdown code fences and decodes a JSON object string.
Map<String, dynamic> decodeQuickAddJsonObject(String rawText) {
  final cleaned = rawText
      .trim()
      .replaceFirst(RegExp(r'^```json\s*', caseSensitive: false), '')
      .replaceFirst(RegExp(r'^```\s*'), '')
      .replaceFirst(RegExp(r'\s*```$'), '')
      .trim();
  final decoded = jsonDecode(cleaned);
  if (decoded is! Map<String, dynamic>) {
    throw const FormatException('Extracted payload is not a JSON object');
  }
  return decoded;
}

/// Converts a provider's decoded JSON response into a strictly validated
/// [QuickAddDraft] using Paydial's exact [Money] parser and existing IDs.
QuickAddDraft validateQuickAddAiJson(
  Map<String, dynamic> json,
  QuickAddParseContext context,
) {
  // 1. Type
  final rawType = (json['type'] as String?)?.toLowerCase().trim();
  final type = rawType == 'income'
      ? TransactionType.income
      : TransactionType.expense;

  // 2. Amount — strictly validated through Paydial's exact Money parser.
  Money? amount;
  final rawAmount = json['amount'];
  if (rawAmount is String && rawAmount.trim().isNotEmpty) {
    try {
      final candidate = Money.parse(rawAmount.trim());
      if (candidate.minorUnits > 0) {
        amount = candidate;
      }
    } catch (_) {
      amount = null;
    }
  } else if (rawAmount is num && rawAmount > 0) {
    try {
      amount = Money.fromMajorUnits(rawAmount);
    } catch (_) {
      amount = null;
    }
  }

  // 3. Currency
  final rawCurrency = (json['currencyCode'] as String?)?.trim().toUpperCase();
  final currencyCode =
      rawCurrency != null &&
              AppCurrency.values.any((c) => c.code == rawCurrency)
          ? rawCurrency
          : context.defaultCurrency.code;

  // 4. Category — strictly mapped back to an existing active Category ID.
  String? categoryId;
  final rawCategoryName = (json['categoryName'] as String?)?.trim();
  if (rawCategoryName != null && rawCategoryName.isNotEmpty) {
    final normTarget = normalizeQuickAddText(rawCategoryName);
    for (final cat in context.activeCategories) {
      final typeMatches = type == TransactionType.income
          ? cat.type.isIncome
          : cat.type.isExpense;
      if (!typeMatches) continue;
      if (normalizeQuickAddText(cat.name) == normTarget) {
        categoryId = cat.id;
        break;
      }
    }
  }

  // 5. Account — strictly mapped back to an existing active Account ID.
  //    Explicit "cash" / "none" or unmentioned accounts stay null (None).
  String? accountId;
  var accountConfidence = FieldConfidence.inferred;
  final rawAccountName = (json['accountName'] as String?)?.trim();
  if (rawAccountName != null && rawAccountName.isNotEmpty) {
    final normTarget = normalizeQuickAddText(rawAccountName);
    if (const {'cash', 'كاش', 'نقدي', 'none', 'بدون حساب'}
        .contains(normTarget)) {
      accountId = null;
      accountConfidence = FieldConfidence.high;
    } else {
      for (final acc in context.activeAccounts) {
        if (normalizeQuickAddText(acc.name) == normTarget) {
          accountId = acc.id;
          accountConfidence = FieldConfidence.high;
          break;
        }
      }
    }
  }

  // 6. Date
  final baseToday = DateTime(
    context.now.year,
    context.now.month,
    context.now.day,
  );
  DateTime resolvedDate = baseToday;
  var dateConfidence = FieldConfidence.inferred;
  final rawDateIso = (json['dateIso'] as String?)?.trim();
  if (rawDateIso != null && rawDateIso.isNotEmpty) {
    final parsedDate = DateTime.tryParse(rawDateIso);
    if (parsedDate != null &&
        parsedDate.year >= 2000 &&
        parsedDate.year <= 2100) {
      resolvedDate = DateTime(
        parsedDate.year,
        parsedDate.month,
        parsedDate.day,
      );
      dateConfidence = FieldConfidence.high;
    }
  }

  // 7. Note
  final rawNote = (json['note'] as String?)?.trim();
  final note = (rawNote != null && rawNote.isNotEmpty) ? rawNote : null;

  return QuickAddDraft(
    type: type,
    amount: amount,
    currencyCode: currencyCode,
    categoryId: categoryId,
    accountId: accountId,
    date: resolvedDate,
    note: note,
    rawInput: context.rawInput.trim(),
    source: QuickAddParseSource.ai,
    amountConfidence:
        amount != null ? FieldConfidence.high : FieldConfidence.missing,
    categoryConfidence:
        categoryId != null ? FieldConfidence.high : FieldConfidence.missing,
    accountConfidence: accountConfidence,
    dateConfidence: dateConfidence,
    typeConfidence: FieldConfidence.high,
  );
}

String _formatIsoDate(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}
