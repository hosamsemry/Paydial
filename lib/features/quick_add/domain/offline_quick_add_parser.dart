import 'package:paydial/core/money/money.dart';
import 'package:paydial/features/accounts/domain/account.dart';
import 'package:paydial/features/categories/domain/category.dart';
import 'package:paydial/features/quick_add/domain/quick_add_draft.dart';
import 'package:paydial/features/quick_add/domain/transaction_text_parser.dart';
import 'package:paydial/features/transactions/domain/transaction_model.dart';

/// Deterministic, 100% offline bilingual (Arabic + English + Franco-Arabic)
/// transaction parser.
///
/// Always validates amounts through Paydial's exact [Money] parser so
/// floating-point drift and ambiguous separators are never silently accepted.
class OfflineQuickAddParser implements TransactionTextParser {
  const OfflineQuickAddParser();

  @override
  Future<QuickAddDraft> parse(QuickAddParseContext context) async {
    return parseSync(context);
  }

  QuickAddDraft parseSync(QuickAddParseContext context) {
    final raw = context.rawInput.trim();
    final baseDate = DateTime(
      context.now.year,
      context.now.month,
      context.now.day,
    );

    if (raw.isEmpty) {
      return QuickAddDraft(
        type: TransactionType.expense,
        amount: null,
        currencyCode: context.defaultCurrency.code,
        accountId: null,
        date: baseDate,
        note: null,
        rawInput: raw,
        source: QuickAddParseSource.offline,
        amountConfidence: FieldConfidence.missing,
        categoryConfidence: FieldConfidence.missing,
        accountConfidence: FieldConfidence.inferred,
        dateConfidence: FieldConfidence.inferred,
        typeConfidence: FieldConfidence.inferred,
      );
    }

    // 1. Extract date first so day numbers (e.g. "2 days ago", "5/12") never
    //    get mistaken for monetary amounts.
    final dateResult = _extractDate(raw, baseDate);
    var working = dateResult.remaining;

    // 2. Extract monetary amount BEFORE stripping currency so price cues like
    //    "ب 20 جنيه" beat quantity numbers like "2 كيلو".
    final amountResult = _extractAmount(working);
    working = amountResult.remaining;

    // 3. Detect & strip explicit currency cue (scanning date-cleaned text so
    //    adjacent currency tokens like "$15" are still detected).
    final currencyResult = _extractCurrency(
      dateResult.remaining,
      working,
      context.defaultCurrency,
    );
    working = currencyResult.remaining;

    // 4. Detect transaction type (expense vs income).
    final typeResult = _detectType(raw);

    // 5. Match account (explicit name/alias vs default account).
    final accountResult = _matchAccount(
      raw: raw,
      working: working,
      accounts: context.activeAccounts,
      defaultAccount: context.defaultAccount,
    );
    working = accountResult.remaining;

    // 6. Match category (exact name -> local history -> bilingual keywords).
    final categoryResult = _matchCategory(
      raw: raw,
      type: typeResult.type,
      categories: context.activeCategories,
      context: context,
    );

    // 7. Build a clean, readable note from whatever descriptive text remains.
    final note = _cleanNote(working);

    return QuickAddDraft(
      type: typeResult.type,
      amount: amountResult.amount,
      currencyCode: currencyResult.currency.code,
      categoryId: categoryResult.categoryId,
      accountId: accountResult.accountId,
      date: dateResult.date,
      note: note,
      rawInput: raw,
      source: QuickAddParseSource.offline,
      amountConfidence: amountResult.confidence,
      categoryConfidence: categoryResult.confidence,
      accountConfidence: accountResult.confidence,
      dateConfidence: dateResult.confidence,
      typeConfidence: typeResult.confidence,
    );
  }

  // ---------------------------------------------------------------------------
  // 1. Date extraction
  // ---------------------------------------------------------------------------

  ({DateTime date, FieldConfidence confidence, String remaining}) _extractDate(
    String input,
    DateTime today,
  ) {
    final norm = normalizeQuickAddText(input);

    // Multi-word / higher-priority phrases first so "أول امبارح" beats "امبارح".
    final relativePatterns = <(RegExp, int)>[
      (RegExp(r'(?:^|\s)(?:day\s+before\s+yesterday|اول\s+امبارح|اول\s+امس)(?=\s|$)'), -2),
      (RegExp(r'(?:^|\s)(?:من\s+يومين|قبل\s+يومين)(?=\s|$)'), -2),
      (RegExp(r'(?:^|\s)(?:yesterday|embara7|embare7|embar7|امبارح|امس|البارحه|البارح)(?=\s|$)'), -1),
      (RegExp(r'(?:^|\s)(?:today|النهارده|اليوم)(?=\s|$)'), 0),
    ];

    for (final (pattern, offset) in relativePatterns) {
      final m = pattern.firstMatch(norm);
      if (m != null) {
        return (
          date: DateTime(today.year, today.month, today.day + offset),
          confidence: FieldConfidence.high,
          remaining: _removeNormalizedSpan(input, m.start, m.end),
        );
      }
    }

    // "N days ago" / "من N ايام"
    final nDaysEn = RegExp(r'(?:^|\s)(\d{1,2})\s+days?\s+ago(?=\s|$)').firstMatch(norm);
    if (nDaysEn != null) {
      final days = int.tryParse(nDaysEn.group(1)!);
      if (days != null && days >= 0 && days <= 90) {
        return (
          date: DateTime(today.year, today.month, today.day - days),
          confidence: FieldConfidence.high,
          remaining: _removeNormalizedSpan(input, nDaysEn.start, nDaysEn.end),
        );
      }
    }

    final nDaysAr = RegExp(r'(?:^|\s)(?:من|قبل)\s+(\d{1,2})\s+(?:ايام|يوم)(?=\s|$)').firstMatch(norm);
    if (nDaysAr != null) {
      final days = int.tryParse(nDaysAr.group(1)!);
      if (days != null && days >= 0 && days <= 90) {
        return (
          date: DateTime(today.year, today.month, today.day - days),
          confidence: FieldConfidence.high,
          remaining: _removeNormalizedSpan(input, nDaysAr.start, nDaysAr.end),
        );
      }
    }

    // Explicit ISO date YYYY-MM-DD
    final isoMatch = RegExp(r'(?:^|\s)(20\d{2})-(\d{1,2})-(\d{1,2})(?=\s|$)').firstMatch(norm);
    if (isoMatch != null) {
      final y = int.parse(isoMatch.group(1)!);
      final mo = int.parse(isoMatch.group(2)!);
      final d = int.parse(isoMatch.group(3)!);
      if (mo >= 1 && mo <= 12 && d >= 1 && d <= 31) {
        return (
          date: DateTime(y, mo, d),
          confidence: FieldConfidence.high,
          remaining: _removeNormalizedSpan(input, isoMatch.start, isoMatch.end),
        );
      }
    }

    // Explicit DD/MM(/YYYY)
    final slashMatch = RegExp(r'(?:^|\s)(\d{1,2})/(\d{1,2})(?:/(20\d{2}))?(?=\s|$)').firstMatch(norm);
    if (slashMatch != null) {
      final d = int.parse(slashMatch.group(1)!);
      final mo = int.parse(slashMatch.group(2)!);
      final y = slashMatch.group(3) != null
          ? int.parse(slashMatch.group(3)!)
          : today.year;
      if (mo >= 1 && mo <= 12 && d >= 1 && d <= 31) {
        var candidate = DateTime(y, mo, d);
        final sevenDaysAhead = DateTime(today.year, today.month, today.day + 7);
        if (slashMatch.group(3) == null && candidate.isAfter(sevenDaysAhead)) {
          candidate = DateTime(y - 1, mo, d);
        }
        return (
          date: candidate,
          confidence: FieldConfidence.high,
          remaining: _removeNormalizedSpan(input, slashMatch.start, slashMatch.end),
        );
      }
    }

    // Weekday names ("last friday" / "الجمعه اللي فاتت" / "الخميس الماضي")
    final weekdayMap = <String, int>{
      'monday': DateTime.monday,
      'الاثنين': DateTime.monday,
      'الاتنين': DateTime.monday,
      'tuesday': DateTime.tuesday,
      'الثلاثاء': DateTime.tuesday,
      'التلات': DateTime.tuesday,
      'wednesday': DateTime.wednesday,
      'الاربعاء': DateTime.wednesday,
      'الاربع': DateTime.wednesday,
      'thursday': DateTime.thursday,
      'الخميس': DateTime.thursday,
      'friday': DateTime.friday,
      'الجمعه': DateTime.friday,
      'saturday': DateTime.saturday,
      'السبت': DateTime.saturday,
      'sunday': DateTime.sunday,
      'الاحد': DateTime.sunday,
      'الحد': DateTime.sunday,
    };

    for (final entry in weekdayMap.entries) {
      final pattern = RegExp(
        '(?:^|\\s)(?:last\\s+${entry.key}|(?:يوم\\s+)?${entry.key}(?:\\s+(?:اللي\\s+فاتت?|الماضي|الماضيه))?)(?=\\s|\$)',
      );
      final m = pattern.firstMatch(norm);
      if (m != null) {
        var diff = today.weekday - entry.value;
        if (diff <= 0) diff += 7;
        return (
          date: DateTime(today.year, today.month, today.day - diff),
          confidence: FieldConfidence.high,
          remaining: _removeNormalizedSpan(input, m.start, m.end),
        );
      }
    }

    return (
      date: today,
      confidence: FieldConfidence.inferred,
      remaining: input,
    );
  }

  // ---------------------------------------------------------------------------
  // 2. Currency extraction
  // ---------------------------------------------------------------------------

  ({AppCurrency currency, String remaining}) _extractCurrency(
    String sourceForDetection,
    String working,
    AppCurrency fallback,
  ) {
    final normSource = normalizeQuickAddText(sourceForDetection);
    final normWorking = normalizeQuickAddText(working);

    final rules = <(RegExp, AppCurrency)>[
      (RegExp(r'(?:^|\s)(?:egp|ج\.م|جنيهات|جنيه|جني|l\.e\.?)(?=\s|$)'), AppCurrency.egp),
      (RegExp(r'(?:^|\s)(?:sar|ر\.س|ريالات|ريال|s\.r\.?)(?=\s|$)'), AppCurrency.sar),
      (RegExp(r'(?:^|\s)(?:aed|د\.إ|دراهم|درهم)(?=\s|$)'), AppCurrency.aed),
      (RegExp(r'(?:^|\s)(?:usd|dollars?|دولارات|دولار)(?=\s|$)'), AppCurrency.usd),
      (RegExp(r'\$'), AppCurrency.usd),
      (RegExp(r'(?:^|\s)(?:eur|euros?|يورو)(?=\s|$)'), AppCurrency.eur),
      (RegExp(r'€'), AppCurrency.eur),
      (RegExp(r'(?:^|\s)(?:gbp|pounds?|استرليني|باوند)(?=\s|$)'), AppCurrency.gbp),
      (RegExp(r'£'), AppCurrency.gbp),
    ];

    for (final (pattern, currency) in rules) {
      if (pattern.hasMatch(normSource)) {
        final inWorking = pattern.firstMatch(normWorking);
        final cleaned = inWorking != null
            ? _removeNormalizedSpan(working, inWorking.start, inWorking.end)
            : working;
        return (currency: currency, remaining: cleaned);
      }
    }

    return (currency: fallback, remaining: working);
  }

  // ---------------------------------------------------------------------------
  // 3. Amount extraction (scored numeric tokens + Arabic/English spoken numbers)
  // ---------------------------------------------------------------------------

  static final RegExp _currencyCueAfter = RegExp(
    r'^(?:egp|sar|aed|usd|eur|gbp|l\.e\.?|s\.r\.?|dollars?|euros?|pounds?|ج\.م|جنيهات|جنيه|جني|ر\.س|ريالات|ريال|د\.إ|دراهم|درهم|دولارات|دولار|يورو|استرليني|باوند|\$|€|£)(?=\s|$)',
  );

  static final RegExp _currencyCueBefore = RegExp(
    r'(?:^|\s)(?:egp|sar|aed|usd|eur|gbp|\$|€|£)\s*$',
  );

  static final RegExp _priceCueBefore = RegExp(
    r'(?:^|\s)(?:ب|بـ|بمبلغ|بسعر|تمنه|حسابه|حساب|دفع|دفعت|صرفت|for|total|cost|paid|spent|at)\s*$',
  );

  static final RegExp _quantityUnitAfter = RegExp(
    r'^(?:كيلو|كجم|جرام|غرام|لتر|متر|علبه|علب|كيس|اكياس|قطعه|قطع|حبه|حبات|زجاجه|ازازه|كوب|كوبايه|كوبايات|رغيف|ارغفه|دست|دسته|كرتونه|شخص|اشخاص|افراد|شهور|شهر|ايام|يوم|اسابيع|kg|kilo|kilos|g|gm|gram|grams|l|liter|liters|ml|pcs|piece|pieces|pack|packs|box|boxes|cup|cups|bottle|bottles|items?|people|months?)(?=\s|$)',
  );

  ({Money? amount, FieldConfidence confidence, String remaining}) _extractAmount(
    String input,
  ) {
    final normalizedDigits = Money.normalizeDigits(input)
        .replaceAll('٫', '.')
        .replaceAll('٬', ',')
        .replaceAll('،', ',');

    // Match numeric tokens, optionally preceded by currency symbol ($, €, £) or
    // Arabic preposition "ب" (e.g. "ب75", "بـ180", "$15").
    final numberRegex = RegExp(r'(?:^|\s)(?:[\$€£]|بـ?)?(\d+(?:[.,]\d+)*)(?=\s|$)');
    final matches = numberRegex.allMatches(normalizedDigits).toList();

    if (matches.isNotEmpty) {
      ({RegExpMatch match, Money money, int score})? best;

      for (final m in matches) {
        final token = m.group(1)!;
        final parsed = _tryParseStrictMoney(token);
        if (parsed == null) {
          if (matches.length == 1) {
            return (
              amount: null,
              confidence: FieldConfidence.missing,
              remaining: input,
            );
          }
          continue;
        }
        if (parsed.minorUnits <= 0) continue;

        final fullToken = m.group(0)!.trim();
        final beforeNorm = normalizeQuickAddText(
          normalizedDigits.substring(0, m.start),
        );
        final afterNorm = normalizeQuickAddText(
          normalizedDigits.substring(m.end),
        );

        var score = 0;
        // Strong currency cue right next to the number (e.g. "20 جنيه", "$15").
        if (fullToken.startsWith(r'$') ||
            fullToken.startsWith('€') ||
            fullToken.startsWith('£') ||
            _currencyCueAfter.hasMatch(afterNorm) ||
            _currencyCueBefore.hasMatch(beforeNorm)) {
          score += 100;
        }
        // Price preposition cue right before the number (e.g. "ب 20", "ب٧٥", "for 240").
        if (fullToken.startsWith('ب') || _priceCueBefore.hasMatch(beforeNorm)) {
          score += 60;
        }
        // Penalize quantity numbers followed by a unit (e.g. "2 كيلو", "3 cups").
        if (_quantityUnitAfter.hasMatch(afterNorm)) {
          score -= 80;
        }

        // Prefer higher score; on ties with multiple numbers, prefer the later
        // number (people usually say quantity before price: "2 كيلو موز 20").
        if (best == null || score >= best.score) {
          best = (match: m, money: parsed, score: score);
        }
      }

      if (best != null) {
        final m = best.match;
        var finalMoney = best.money;
        var spanStart = m.start;
        var spanEnd = m.end;

        // Also strip a standalone Arabic "ب" immediately before the amount
        // (e.g. "ب 20" -> strips "ب 20" cleanly).
        final beforeRaw = input.substring(0, m.start);
        final standaloneBa = RegExp(r'(?:^|\s)بـ?\s*$').firstMatch(beforeRaw);
        if (standaloneBa != null) {
          spanStart = standaloneBa.start;
        }

        // Check for spoken half/quarter suffix right after the number
        // (e.g. "10 ونص" -> 10.50, "20 وربع" -> 20.25).
        final afterNorm = normalizeQuickAddText(
          normalizedDigits.substring(m.end),
        );
        final fracSuffix =
            RegExp(r'^(ونص|ونصف|وربع|وتلت|وثلث)(?=\s|$)').firstMatch(afterNorm);
        if (fracSuffix != null) {
          final frac = fracSuffix.group(1)!;
          final addMinor = (frac == 'ونص' || frac == 'ونصف')
              ? 50
              : (frac == 'وربع' ? 25 : 33);
          finalMoney = Money.fromMinorUnits(finalMoney.minorUnits + addMinor);
          final suffixInOrig = RegExp(
            r'^\s*(?:ونص|ونصف|وربع|وتلت|وثلث)',
          ).firstMatch(input.substring(m.end));
          if (suffixInOrig != null) {
            spanEnd = m.end + suffixInOrig.end;
          }
        }

        final remaining =
            '${input.substring(0, spanStart)} ${input.substring(spanEnd)}'
                .replaceAll(RegExp(r'\s+'), ' ')
                .trim();
        return (
          amount: finalMoney,
          confidence: FieldConfidence.high,
          remaining: remaining,
        );
      }
    }

    // Fallback: parse spoken Arabic or English number words (e.g. "مية وخمسين", "الف ونص", "fifty").
    final spoken = _extractSpokenNumber(input);
    if (spoken != null) {
      return (
        amount: spoken.amount,
        confidence: FieldConfidence.high,
        remaining: spoken.remaining,
      );
    }

    return (
      amount: null,
      confidence: FieldConfidence.missing,
      remaining: input,
    );
  }

  Money? _tryParseStrictMoney(String token) {
    try {
      final money = Money.parse(token);
      return money.minorUnits > 0 ? money : null;
    } on FormatException {
      return null;
    } on RangeError {
      return null;
    }
  }

  ({Money amount, String remaining})? _extractSpokenNumber(String input) {
    final words = input.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return null;

    int? startIdx;
    int endIdx = -1;
    double total = 0;
    double current = 0;
    bool hasValue = false;

    for (int i = 0; i < words.length; i++) {
      var w = normalizeQuickAddText(words[i]);
      // Strip leading Arabic conjunction "و" or preposition "ب" for spoken numbers
      // (e.g. "وخمسين" -> "خمسين", "بميه" -> "ميه"), but keep "واحد" intact.
      if (w.startsWith('و') && w.length > 2 && w != 'واحد' && w != 'واحده') {
        final withoutWaw = w.substring(1);
        if (_spokenArabicValues.containsKey(withoutWaw) ||
            withoutWaw == 'نص' ||
            withoutWaw == 'نصف' ||
            withoutWaw == 'ربع') {
          w = withoutWaw;
        }
      } else if (w.startsWith('ب') && w.length > 2) {
        final withoutBa = w.substring(1);
        if (_spokenArabicValues.containsKey(withoutBa)) {
          w = withoutBa;
        }
      }

      if (w == 'and' || w == 'و') {
        if (hasValue) {
          endIdx = i;
          continue;
        }
        continue;
      }

      if (hasValue && (w == 'نص' || w == 'نصف' || w == 'half')) {
        // "ألف ونص" = 1500; "عشرة ونص" = 10.50.
        if ((total + current) >= 1000 && (total + current) % 1000 == 0) {
          current += 500;
        } else {
          current += 0.5;
        }
        endIdx = i;
        continue;
      }

      if (hasValue && (w == 'ربع' || w == 'quarter')) {
        if ((total + current) >= 1000 && (total + current) % 1000 == 0) {
          current += 250;
        } else {
          current += 0.25;
        }
        endIdx = i;
        continue;
      }

      final arVal = _spokenArabicValues[w];
      final enVal = _spokenEnglishValues[w];
      final val = arVal ?? enVal;

      if (val != null) {
        startIdx ??= i;
        endIdx = i;
        hasValue = true;
        if (val == 1000 && current > 0 && current < 1000) {
          total += current * 1000;
          current = 0;
        } else if (val == 100 && current > 0 && current < 10) {
          current = current * 100;
        } else {
          current += val;
        }
      } else if (hasValue) {
        break;
      }
    }

    final sum = total + current;
    if (!hasValue || startIdx == null || sum <= 0) return null;

    // Trim trailing standalone conjunction if it wasn't followed by a number.
    while (endIdx > startIdx) {
      final tail = normalizeQuickAddText(words[endIdx]);
      if (tail == 'and' || tail == 'و') {
        endIdx--;
      } else {
        break;
      }
    }

    final remainingWords = [
      ...words.sublist(0, startIdx),
      ...words.sublist(endIdx + 1),
    ];
    return (
      amount: Money.fromMajorUnits(sum),
      remaining: remainingWords.join(' ').trim(),
    );
  }

  static const Map<String, double> _spokenArabicValues = {
    'واحد': 1,
    'واحده': 1,
    'اتنين': 2,
    'اثنين': 2,
    'تلاته': 3,
    'ثلاثه': 3,
    'اربعه': 4,
    'خمسه': 5,
    'سته': 6,
    'سبعه': 7,
    'تمانيه': 8,
    'ثمانيه': 8,
    'تسعه': 9,
    'عشره': 10,
    'حداشر': 11,
    'اتناشر': 12,
    'تلتاشر': 13,
    'اربعتاشر': 14,
    'خمستاشر': 15,
    'خمسطاشر': 15,
    'ستاشر': 16,
    'سبعتاشر': 17,
    'تمنتاشر': 18,
    'تسعتاشر': 19,
    'عشرين': 20,
    'عشرون': 20,
    'تلاتين': 30,
    'ثلاثين': 30,
    'ثلاثون': 30,
    'اربعين': 40,
    'اربعون': 40,
    'خمسين': 50,
    'خمسون': 50,
    'ستين': 60,
    'ستون': 60,
    'سبعين': 70,
    'سبعون': 70,
    'تمانين': 80,
    'ثمانين': 80,
    'ثمانون': 80,
    'تسعين': 90,
    'تسعون': 90,
    'ميه': 100,
    'مايه': 100,
    'مائه': 100,
    'ميتين': 200,
    'مئتين': 200,
    'مائتين': 200,
    'تلتميه': 300,
    'تلتمايه': 300,
    'ثلاثميه': 300,
    'ثلاثمائه': 300,
    'ربعميه': 400,
    'ربعمايه': 400,
    'اربعمائه': 400,
    'خمسميه': 500,
    'خمسمايه': 500,
    'خمسمائه': 500,
    'ستميه': 600,
    'ستمايه': 600,
    'ستمائه': 600,
    'سبعميه': 700,
    'سبعمايه': 700,
    'سبعمائه': 700,
    'تمنميه': 800,
    'ثمنميه': 800,
    'ثمانمائه': 800,
    'تسعميه': 900,
    'تسعمايه': 900,
    'تسعمائه': 900,
    'الف': 1000,
    'الفين': 2000,
    'تلتالاف': 3000,
    'تلاتالاف': 3000,
    'خمسالاف': 5000,
    'عشرالاف': 10000,
  };

  static const Map<String, double> _spokenEnglishValues = {
    'one': 1,
    'two': 2,
    'three': 3,
    'four': 4,
    'five': 5,
    'six': 6,
    'seven': 7,
    'eight': 8,
    'nine': 9,
    'ten': 10,
    'eleven': 11,
    'twelve': 12,
    'fifteen': 15,
    'twenty': 20,
    'thirty': 30,
    'forty': 40,
    'fifty': 50,
    'sixty': 60,
    'seventy': 70,
    'eighty': 80,
    'ninety': 90,
    'hundred': 100,
    'thousand': 1000,
  };

  // ---------------------------------------------------------------------------
  // 4. Transaction type detection
  // ---------------------------------------------------------------------------

  ({TransactionType type, FieldConfidence confidence}) _detectType(String raw) {
    final norm = normalizeQuickAddText(raw);

    const incomeKeywords = [
      'received',
      'salary',
      'paycheck',
      'payroll',
      'bonus',
      'refund',
      'cashback',
      'dividend',
      'income',
      'earned',
      'freelance',
      'deposit',
      'قبضت',
      'استلمت',
      'جالي',
      'وصلي',
      'تحويل وارد',
      'مرتب',
      'راتب',
      'معاش',
      'مكافاه',
      'بونص',
      'دخل',
      'ارباح',
      'استرداد',
      'فريلانس',
    ];

    const expenseKeywords = [
      'spent',
      'paid',
      'bought',
      'purchase',
      'ordered',
      'bill',
      'expense',
      'دفعت',
      'صرفت',
      'اشتريت',
      'جبت',
      'حاسبت',
      'فاتوره',
      'مصروف',
    ];

    for (final kw in incomeKeywords) {
      if (_containsWholePhrase(norm, kw)) {
        return (type: TransactionType.income, confidence: FieldConfidence.high);
      }
    }

    for (final kw in expenseKeywords) {
      if (_containsWholePhrase(norm, kw)) {
        return (type: TransactionType.expense, confidence: FieldConfidence.high);
      }
    }

    return (type: TransactionType.expense, confidence: FieldConfidence.inferred);
  }

  // ---------------------------------------------------------------------------
  // 5. Account matching
  // ---------------------------------------------------------------------------

  ({String? accountId, FieldConfidence confidence, String remaining}) _matchAccount({
    required String raw,
    required String working,
    required List<Account> accounts,
    required Account? defaultAccount,
  }) {
    if (accounts.isEmpty) {
      return (
        accountId: null,
        confidence: FieldConfidence.missing,
        remaining: working,
      );
    }

    final normWorking = normalizeQuickAddText(working);

    // 1. Direct match against user's actual non-cash account names first
    //    (longest name first so e.g. "Vodafone Cash" beats bare "cash").
    final sortedAccounts = [...accounts]
      ..sort((a, b) => b.name.length.compareTo(a.name.length));

    for (final account in sortedAccounts) {
      final normName = normalizeQuickAddText(account.name);
      if (normName.length < 2) continue;
      // Reserve bare "cash" / "كاش" / "نقدي" for explicit "None" account below.
      if (const {'cash', 'كاش', 'نقدي'}.contains(normName)) continue;

      final withPrep = RegExp(
        '(?:^|\\s)(?:from|via|by|using|with|on|men|من|علي|عن\\s+طريق|بواسطه|ب)\\s+${RegExp.escape(normName)}(?=\\s|\$)',
      ).firstMatch(normWorking);
      if (withPrep != null) {
        return (
          accountId: account.id,
          confidence: FieldConfidence.high,
          remaining: _removeNormalizedSpan(working, withPrep.start, withPrep.end),
        );
      }

      final bare = RegExp(
        '(?:^|\\s)${RegExp.escape(normName)}(?=\\s|\$)',
      ).firstMatch(normWorking);
      if (bare != null) {
        return (
          accountId: account.id,
          confidence: FieldConfidence.high,
          remaining: _removeNormalizedSpan(working, bare.start, bare.end),
        );
      }
    }

    // 2. Explicit "cash" / "none" cues always resolve to None (accountId: null)
    //    and strip the cue cleanly from the note.
    const cashNoneAliases = [
      'cash',
      'كاش',
      'نقدي',
      'فلوس',
      'none',
      'no account',
      'بدون حساب',
    ];
    for (final alias in cashNoneAliases) {
      final pattern = RegExp(
        '(?:^|\\s)(?:(?:from|via|by|with|men|من|ب)\\s+)?${RegExp.escape(alias)}(?=\\s|\$)',
      );
      final m = pattern.firstMatch(normWorking);
      if (m != null) {
        return (
          accountId: null,
          confidence: FieldConfidence.high,
          remaining: _removeNormalizedSpan(working, m.start, m.end),
        );
      }
    }

    // 3. Non-cash account type aliases (e.g. "wallet"/"محفظه", "card"/"كارت").
    final typeAliases = <AccountType, List<String>>{
      AccountType.wallet: [
        'wallet',
        'e-wallet',
        'ewallet',
        'محفظه',
        'فودافون كاش',
        'انستاباي',
        'instapay',
      ],
      AccountType.card: [
        'card',
        'visa',
        'mastercard',
        'credit',
        'debit',
        'كارت',
        'فيزا',
        'بطاقه',
      ],
      AccountType.bank: ['bank', 'بنك', 'حساب بنكي'],
    };

    for (final entry in typeAliases.entries) {
      final matchingAccounts =
          accounts.where((a) => a.type == entry.key).toList();
      if (matchingAccounts.isEmpty) continue;

      for (final alias in entry.value) {
        final pattern = RegExp(
          '(?:^|\\s)(?:(?:from|via|by|with|men|من|ب)\\s+)?${RegExp.escape(alias)}(?=\\s|\$)',
        );
        final m = pattern.firstMatch(normWorking);
        if (m != null) {
          final target = matchingAccounts.firstWhere(
            (a) => a.isDefault,
            orElse: () => matchingAccounts.first,
          );
          return (
            accountId: target.id,
            confidence: FieldConfidence.high,
            remaining: _removeNormalizedSpan(working, m.start, m.end),
          );
        }
      }
    }

    // 4. Default to None (matching AddEditTransactionDialog) so unmentioned
    //    transactions never silently charge a bank/e-wallet account.
    return (
      accountId: null,
      confidence: FieldConfidence.inferred,
      remaining: working,
    );
  }

  // ---------------------------------------------------------------------------
  // 6. Category matching (Direct -> Local History -> Bilingual Keyword Map)
  // ---------------------------------------------------------------------------

  ({String? categoryId, FieldConfidence confidence}) _matchCategory({
    required String raw,
    required TransactionType type,
    required List<Category> categories,
    required QuickAddParseContext context,
  }) {
    final normRaw = normalizeQuickAddText(raw);
    final eligible = categories
        .where((c) =>
            c.isActive &&
            (type == TransactionType.income ? c.type.isIncome : c.type.isExpense))
        .toList();

    if (eligible.isEmpty) {
      return (categoryId: null, confidence: FieldConfidence.missing);
    }

    // 6a. Exact/normalized match against the user's own category names.
    //     Only match Savings if explicitly named.
    final sortedByLen = [...eligible]
      ..sort((a, b) => b.name.length.compareTo(a.name.length));

    for (final cat in sortedByLen) {
      final normName = normalizeQuickAddText(cat.name);
      if (normName.length < 2) continue;
      if (_containsWholePhrase(normRaw, normName)) {
        return (categoryId: cat.id, confidence: FieldConfidence.high);
      }
    }

    // Non-savings categories for automatic inference.
    final inferable = eligible
        .where((c) => !isSavingsCategoryName(c.name))
        .toList();
    if (inferable.isEmpty) {
      return (categoryId: null, confidence: FieldConfidence.missing);
    }

    // 6b. Local user history learner (TF-IDF / token frequency over past notes).
    final historyMatch = context.historyPredictor?.predict(
      utterance: raw,
      type: type,
      activeCategories: inferable,
    );
    if (historyMatch != null) {
      return (
        categoryId: historyMatch.categoryId,
        confidence: historyMatch.score >= 0.75
            ? FieldConfidence.high
            : FieldConfidence.inferred,
      );
    }

    // 6c. Curated bilingual keyword -> category concept matching.
    for (final group in _categoryConceptGroups) {
      if (group.type != type) continue;
      final hitKeyword = group.utteranceKeywords.any(
        (kw) => _containsWholePhrase(normRaw, kw),
      );
      if (!hitKeyword) continue;

      // Iterate patterns in priority order so e.g. Groceries/سوبرماركت beats
      // the fallback Food/أكل when both exist.
      for (final pattern in group.categoryNamePatterns) {
        for (final cat in inferable) {
          final normCatName = normalizeQuickAddText(cat.name);
          if (normCatName.contains(pattern)) {
            return (categoryId: cat.id, confidence: FieldConfidence.inferred);
          }
        }
      }
    }

    return (categoryId: null, confidence: FieldConfidence.missing);
  }

  // ---------------------------------------------------------------------------
  // 7. Note cleanup
  // ---------------------------------------------------------------------------

  String? _cleanNote(String working) {
    var cleaned = working.trim();
    if (cleaned.isEmpty) return null;

    // Strip leading transaction verbs & filler prepositions while preserving
    // original capitalization and Arabic orthography of the actual description.
    final leadingFillers = RegExp(
      r'^(?:i\s+)?(?:paid|spent|bought|ordered|got|received|for|on|at|to|from|دفعت|صرفت|اشتريت|جبت|قبضت|استلمت|على|علي|في|من|لـ?|بـ?)\s+',
      caseSensitive: false,
    );
    var changed = true;
    while (changed) {
      final next = cleaned.replaceFirst(leadingFillers, '').trim();
      changed = next != cleaned;
      cleaned = next;
    }

    // Strip dangling trailing prepositions ("from", "men", "من", "ب").
    cleaned = cleaned
        .replaceFirst(
          RegExp(r'\s+(?:from|via|by|with|for|at|on|men|من|في|على|علي|ب)$',
              caseSensitive: false),
          '',
        )
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    if (cleaned.isEmpty) return null;
    // Strip isolated punctuation left over after removing tokens.
    cleaned = cleaned.replaceAll(RegExp(r'^[\s\-:,،.]+|[\s\-:,،.]+$'), '').trim();
    return cleaned.isEmpty ? null : cleaned;
  }

  // ---------------------------------------------------------------------------
  // Utilities
  // ---------------------------------------------------------------------------

  static bool _containsWholePhrase(String normalizedText, String phrase) {
    final isArabicPhrase = RegExp(r'^[\u0621-\u064A]').hasMatch(phrase);
    final arabicPrefix = isArabicPhrase ? r'(?:[وف]?[بلك]?(?:ال)?)?' : '';
    final pattern = RegExp(
      '(?:^|[\\s.,،؛:()\\-/])$arabicPrefix${RegExp.escape(phrase)}(?=[\\s.,،؛:()\\-/]|\$)',
    );
    return pattern.hasMatch(normalizedText);
  }

  /// Removes a span matched on normalized text from the original string cleanly.
  /// Falls back to removing by normalized token sequence if lengths diverged
  /// (e.g. when Arabic diacritics were stripped).
  static String _removeNormalizedSpan(String original, int start, int end) {
    final norm = normalizeQuickAddText(original);
    if (norm.length == original.length &&
        start >= 0 &&
        end <= original.length &&
        start <= end) {
      return ('${original.substring(0, start)} ${original.substring(end)}')
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();
    }
    // Length differed (diacritics/tatweel present): remove matching phrase words.
    final matchedTokens = tokenizeQuickAddText(norm.substring(start, end)).toSet();
    if (matchedTokens.isEmpty) return original;
    final kept = original.split(RegExp(r'\s+')).where((word) {
      final normWord = normalizeQuickAddText(word);
      return !matchedTokens.contains(normWord);
    });
    return kept.join(' ').trim();
  }

  static const List<_CategoryConceptGroup> _categoryConceptGroups = [
    _CategoryConceptGroup(
      type: TransactionType.expense,
      categoryNamePatterns: [
        'transport', 'commute', 'fuel', 'car', 'uber', 'مواصلات', 'تنقل', 'بنزين', 'سياره',
      ],
      utteranceKeywords: [
        'uber', 'careem', 'indrive', 'didi', 'taxi', 'metro', 'bus', 'train',
        'fuel', 'gas', 'petrol', 'parking', 'toll', 'flight',
        'اوبر', 'كريم', 'تاكسي', 'مترو', 'اتوبيس', 'مواصلات', 'بنزين', 'سولار',
        'ركنه', 'باركنج', 'قطر', 'قطار', 'طيران', 'مطار',
      ],
    ),
    _CategoryConceptGroup(
      type: TransactionType.expense,
      categoryNamePatterns: [
        'grocer', 'supermarket', 'market', 'بقاله', 'سوبرماركت', 'مقاضي', 'خضار', 'سوق', 'food', 'طعام', 'اكل',
      ],
      utteranceKeywords: [
        'grocery', 'groceries', 'supermarket', 'market', 'carrefour', 'spinneys', 'lulu',
        'hyper', 'bakery', 'bread', 'milk', 'vegetables', 'fruits', 'banana', 'bananas',
        'apple', 'apples', 'tomato', 'tomatoes', 'potato', 'eggs', 'cheese', 'meat', 'chicken', 'fish',
        'سوبرماركت', 'سوبر ماركت', 'بقاله', 'سوق', 'كارفور', 'فتح الله', 'كازيون',
        'خضار', 'خضروات', 'فاكهه', 'فواكه', 'موز', 'تفاح', 'طماطم', 'بطاطس', 'بصل', 'خيار',
        'برتقال', 'عنب', 'فراوله', 'مانجا', 'بطيخ', 'جوافه', 'بيض', 'جبنه', 'جبن', 'زبادي',
        'زيت', 'سكر', 'رز', 'ارز', 'مكرونه', 'سمك',
        'عيش', 'خبز', 'لبن', 'حليب', 'لحمه', 'فراخ', 'دجاج', 'مقاضي',
      ],
    ),
    _CategoryConceptGroup(
      type: TransactionType.expense,
      categoryNamePatterns: [
        'food', 'dining', 'restaurant', 'coffee', 'cafe', 'اكل', 'طعام', 'مطاعم', 'كافيه', 'قهوه',
      ],
      utteranceKeywords: [
        'coffee', 'cafe', 'latte', 'espresso', 'tea', 'lunch', 'dinner', 'breakfast',
        'restaurant', 'burger', 'pizza', 'sushi', 'shawarma', 'kfc', 'mcdonalds',
        'starbucks', 'talabat', 'elmenus', 'hungerstation', 'deliveroo', 'snack', 'food',
        'قهوه', 'كوفي', 'شاي', 'كافيه', 'مطعم', 'فطار', 'غدا', 'غداء', 'عشا', 'عشاء',
        'برجر', 'بيتزا', 'شاورما', 'كشري', 'فول', 'طعميه', 'طلبات', 'اكل', 'ساندوتش', 'حلويات',
      ],
    ),
    _CategoryConceptGroup(
      type: TransactionType.expense,
      categoryNamePatterns: [
        'rent', 'housing', 'home', 'ايجار', 'سكن', 'منزل', 'بيت', 'bills', 'فواتير',
      ],
      utteranceKeywords: [
        'rent', 'maintenance', 'plumber', 'electrician', 'furniture',
        'ايجار', 'سكن', 'صيانه', 'سباك', 'كهربائي', 'نجار', 'بواب',
      ],
    ),
    _CategoryConceptGroup(
      type: TransactionType.expense,
      categoryNamePatterns: [
        'bill', 'utilit', 'internet', 'phone', 'subscription', 'فواتير', 'خدمات', 'اتصالات', 'انترنت',
      ],
      utteranceKeywords: [
        'electricity', 'water', 'internet', 'wifi', 'mobile', 'phone', 'recharge',
        'vodafone', 'orange', 'etisalat', 'we', 'stc', 'du', 'subscription', 'bill',
        'كهربا', 'كهرباء', 'مياه', 'ميه', 'غاز', 'نت', 'انترنت', 'موبايل', 'شحن',
        'رصيد', 'باقه', 'فاتوره', 'اشتراك',
      ],
    ),
    _CategoryConceptGroup(
      type: TransactionType.expense,
      categoryNamePatterns: [
        'health', 'medical', 'pharmacy', 'doctor', 'صحه', 'علاج', 'طبي', 'صيدليه', 'دواء',
      ],
      utteranceKeywords: [
        'pharmacy', 'medicine', 'doctor', 'clinic', 'hospital', 'dentist', 'lab', 'vitamins',
        'صيدليه', 'دوا', 'دواء', 'علاج', 'دكتور', 'طبيب', 'عياده', 'مستشفي', 'كشف', 'تحليل', 'اسنان',
      ],
    ),
    _CategoryConceptGroup(
      type: TransactionType.expense,
      categoryNamePatterns: [
        'shop', 'cloth', 'personal', 'تسوق', 'ملابس', 'شخصي', 'مشتريات',
      ],
      utteranceKeywords: [
        'clothes', 'shirt', 'shoes', 'jacket', 'jeans', 'amazon', 'noon', 'jumia',
        'barber', 'haircut', 'perfume', 'gift', 'shopping',
        'هدوم', 'ملابس', 'قميص', 'بنطلون', 'جزمه', 'حذاء', 'امازون', 'نون', 'حلاق', 'هديه', 'تسوق',
      ],
    ),
    _CategoryConceptGroup(
      type: TransactionType.expense,
      categoryNamePatterns: [
        'entertain', 'fun', 'leisure', 'gym', 'ترفيه', 'خروج', 'رياضه',
      ],
      utteranceKeywords: [
        'cinema', 'movie', 'netflix', 'spotify', 'youtube', 'game', 'playstation', 'gym',
        'سينما', 'فيلم', 'نتفلكس', 'سبوتيفاي', 'جيم', 'نادي', 'بلايستيشن', 'خروجه',
      ],
    ),
    _CategoryConceptGroup(
      type: TransactionType.expense,
      categoryNamePatterns: [
        'educat', 'course', 'book', 'تعليم', 'دراسه', 'كتب', 'كورسات',
      ],
      utteranceKeywords: [
        'course', 'book', 'tuition', 'school', 'university', 'udemy',
        'كورس', 'كتاب', 'كتب', 'مدرسه', 'جامعه', 'دروس', 'مصاريف دراسه',
      ],
    ),
    _CategoryConceptGroup(
      type: TransactionType.income,
      categoryNamePatterns: [
        'salary', 'wage', 'مرتب', 'راتب', 'معاش', 'دخل',
      ],
      utteranceKeywords: [
        'salary', 'paycheck', 'payroll', 'مرتب', 'راتب', 'معاش', 'قبضت',
      ],
    ),
    _CategoryConceptGroup(
      type: TransactionType.income,
      categoryNamePatterns: [
        'freelance', 'side', 'business', 'عمل حر', 'فريلانس', 'اضافي',
      ],
      utteranceKeywords: [
        'freelance', 'client', 'project', 'فريلانس', 'مشروع', 'عميل',
      ],
    ),
    _CategoryConceptGroup(
      type: TransactionType.income,
      categoryNamePatterns: [
        'bonus', 'gift', 'refund', 'other', 'مكافاه', 'هديه', 'اخري',
      ],
      utteranceKeywords: [
        'bonus', 'refund', 'cashback', 'gift', 'مكافاه', 'بونص', 'استرداد', 'كاش باك',
      ],
    ),
  ];
}

class _CategoryConceptGroup {
  final TransactionType type;
  final List<String> categoryNamePatterns;
  final List<String> utteranceKeywords;

  const _CategoryConceptGroup({
    required this.type,
    required this.categoryNamePatterns,
    required this.utteranceKeywords,
  });
}
