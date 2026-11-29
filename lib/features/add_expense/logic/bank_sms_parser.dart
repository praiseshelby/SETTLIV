import '../../../data/models/expense.dart';

enum SmsTxnType { debit, credit, unknown }

enum SmsConfidence { high, low }

class BankSmsParseResult {
  final int? amountPaise;
  final SmsTxnType txnType;
  final String? merchant;
  final DateTime date;
  final ExpenseCategory category;
  final String? source;
  final SmsConfidence amountConfidence;
  final SmsConfidence merchantConfidence;
  final SmsConfidence dateConfidence;
  final SmsConfidence categoryConfidence;
  final bool hasAnyParsedField;

  const BankSmsParseResult({
    required this.amountPaise,
    required this.txnType,
    required this.merchant,
    required this.date,
    required this.category,
    required this.source,
    required this.amountConfidence,
    required this.merchantConfidence,
    required this.dateConfidence,
    required this.categoryConfidence,
    required this.hasAnyParsedField,
  });
}

class BankSmsParser {
  BankSmsParser._();

  static const Map<String, int> _months = {
    'jan': 1,
    'feb': 2,
    'mar': 3,
    'apr': 4,
    'may': 5,
    'jun': 6,
    'jul': 7,
    'aug': 8,
    'sep': 9,
    'sept': 9,
    'oct': 10,
    'nov': 11,
    'dec': 12,
  };

  static final RegExp _currencyAmountRegex = RegExp(
    r'(?:Rs\.?|INR|₹|rupees)\s*(-?\d+(?:,\d+)*(?:\.\d{1,2})?)',
    caseSensitive: false,
  );

  static final RegExp _debitKeywordRegex = RegExp(
    r'\b(paid|debited|spent|sent|withdrawn|purchase|txn\s+of|charged|payment\s+of|transferred|deducted)\b',
    caseSensitive: false,
  );

  static final RegExp _creditKeywordRegex = RegExp(
    r'\b(credited|received|refund|cashback|deposited|reversed)\b',
    caseSensitive: false,
  );

  static final RegExp _balanceKeywordRegex = RegExp(
    r'\b(bal|avl|avbl|available|balance|limit|due|min|outstanding)\b',
    caseSensitive: false,
  );

  static final RegExp _boilerplateRegex = RegExp(
    r'(?:'
    r'Always wear seat\s*belt[^.]*\.?|'
    r'In case of emergency[^.]*\.?|'
    r'Call\s+\+?\d[\d\s-]{6,}\s+for\s+(?:discrepancy|help|support|queries)[^.]*\.?|'
    r'(?:If\s+not\s+(?:done|you)|Not\s+you\??|To\s+dispute|Report\s+fraud|SMS\s+BLOCK)[^.]*\.?|'
    r'kindly\s+call\s+(?:NHAI\s+)?Helpline\s+\d+[^.]*\.?'
    r')',
    caseSensitive: false,
  );

  static String stripBoilerplate(String raw) {
    return raw
        .replaceAll(_boilerplateRegex, ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  static BankSmsParseResult parse(String rawSms, {DateTime? now}) {
    final referenceNow = now ?? DateTime.now();
    final cleaned = stripBoilerplate(rawSms);

    if (cleaned.isEmpty) {
      return BankSmsParseResult(
        amountPaise: null,
        txnType: SmsTxnType.unknown,
        merchant: null,
        date: referenceNow,
        category: ExpenseCategory.other,
        source: null,
        amountConfidence: SmsConfidence.low,
        merchantConfidence: SmsConfidence.low,
        dateConfidence: SmsConfidence.low,
        categoryConfidence: SmsConfidence.low,
        hasAnyParsedField: false,
      );
    }

    // 1. Score currency-tagged amount candidates
    final amountExtraction = _extractBestAmount(cleaned);
    final int? amountPaise = amountExtraction.paise;
    final SmsTxnType txnType = amountExtraction.txnType;

    // 2. Extract date (+ time if present)
    final dateExtraction = _extractDate(cleaned, referenceNow);

    // 3. Extract source (bank / FASTag / UPI)
    final String? source = _extractSource(cleaned);

    // 4. Extract merchant
    final String? merchant = amountPaise != null
        ? _extractMerchant(cleaned, source: source)
        : null;

    // 5. Infer category from merchant + cleaned SMS
    final category = _inferCategory(
      merchant != null ? '$merchant $cleaned' : cleaned,
    );

    final bool hasAny = amountPaise != null || merchant != null;

    return BankSmsParseResult(
      amountPaise: amountPaise,
      txnType: txnType,
      merchant: merchant,
      date: dateExtraction.date,
      category: category,
      source: source,
      amountConfidence:
          amountExtraction.score >= 30 ? SmsConfidence.high : SmsConfidence.low,
      merchantConfidence:
          merchant != null ? SmsConfidence.high : SmsConfidence.low,
      dateConfidence:
          dateExtraction.found ? SmsConfidence.high : SmsConfidence.low,
      categoryConfidence: category != ExpenseCategory.other
          ? SmsConfidence.high
          : SmsConfidence.low,
      hasAnyParsedField: hasAny,
    );
  }

  static ({int? paise, SmsTxnType txnType, int score}) _extractBestAmount(
    String text,
  ) {
    final matches = _currencyAmountRegex.allMatches(text).toList();
    if (matches.isEmpty) {
      return (paise: null, txnType: SmsTxnType.unknown, score: 0);
    }

    int? bestPaise;
    int bestScore = -9999;
    SmsTxnType bestTxnType = SmsTxnType.unknown;

    for (final m in matches) {
      final rawNum = m.group(1);
      if (rawNum == null) continue;

      final isNegative = rawNum.startsWith('-');
      final unsignedStr = rawNum.replaceAll('-', '').replaceAll(',', '');
      final digitsOnly = unsignedStr.split('.').first;

      // Never treat 10+ digit bare numbers (phone numbers) as amounts.
      if (digitsOnly.length >= 10) continue;

      final parsedValue = double.tryParse(unsignedStr);
      if (parsedValue == null || parsedValue <= 0) continue;
      final paise = (parsedValue * 100).round();
      if (paise <= 0) continue;

      int score = 10;
      SmsTxnType localType = SmsTxnType.unknown;

      // Inspect context before & after the match
      final beforeStart = (m.start - 40).clamp(0, text.length);
      final beforeCtx = text.substring(beforeStart, m.start);
      final afterEnd = (m.end + 45).clamp(0, text.length);
      final afterCtx = text.substring(m.end, afterEnd);
      final rawNearBefore =
          text.substring((m.start - 22).clamp(0, text.length), m.start);
      // Only check the current clause (after last period/semicolon/newline).
      final clauseSep = rawNearBefore.lastIndexOf(RegExp(r'[.;\n]'));
      final nearBefore20 = clauseSep == -1
          ? rawNearBefore
          : rawNearBefore.substring(clauseSep + 1);

      if (isNegative) {
        score -= 120;
      }
      if (_balanceKeywordRegex.hasMatch(nearBefore20)) {
        score -= 100;
      }

      if (_debitKeywordRegex.hasMatch(beforeCtx) ||
          _debitKeywordRegex.hasMatch(afterCtx)) {
        score += 50;
        localType = SmsTxnType.debit;
      } else if (_creditKeywordRegex.hasMatch(beforeCtx) ||
          _creditKeywordRegex.hasMatch(afterCtx)) {
        score += 50;
        localType = SmsTxnType.credit;
      } else {
        // Wider window check for debit/credit
        final wideStart = (m.start - 80).clamp(0, text.length);
        final wideEnd = (m.end + 80).clamp(0, text.length);
        final wideCtx = text.substring(wideStart, wideEnd);
        if (_debitKeywordRegex.hasMatch(wideCtx)) {
          score += 25;
          localType = SmsTxnType.debit;
        } else if (_creditKeywordRegex.hasMatch(wideCtx)) {
          score += 25;
          localType = SmsTxnType.credit;
        }
      }

      if (score > bestScore) {
        bestScore = score;
        bestPaise = paise;
        bestTxnType = localType;
      }
    }

    if (bestPaise == null || bestScore <= 0) {
      return (paise: null, txnType: SmsTxnType.unknown, score: bestScore);
    }
    return (paise: bestPaise, txnType: bestTxnType, score: bestScore);
  }

  static ({DateTime date, bool found}) _extractDate(
    String text,
    DateTime fallback,
  ) {
    // 1. DD-MMM-YYYY or DD MMM YYYY or DD-MMM-YY or DDMMMYY (e.g. 14-Nov-2026, 14Nov26)
    final namedMonthRegex = RegExp(
      r'\b(\d{1,2})[\s\-\/]?([A-Za-z]{3,4})[\s\-\/]?(\d{2,4})(?:\s+(\d{1,2}):(\d{2})(?::(\d{2}))?)?\b',
      caseSensitive: false,
    );
    for (final m in namedMonthRegex.allMatches(text)) {
      final month = _months[m.group(2)!.toLowerCase()];
      if (month == null) continue;
      final day = int.tryParse(m.group(1)!);
      var year = int.tryParse(m.group(3)!);
      if (day == null || year == null || day < 1 || day > 31) continue;
      if (year < 100) year += 2000;
      final hour = int.tryParse(m.group(4) ?? '') ?? 0;
      final minute = int.tryParse(m.group(5) ?? '') ?? 0;
      final second = int.tryParse(m.group(6) ?? '') ?? 0;
      return (
        date: DateTime(year, month, day, hour, minute, second),
        found: true,
      );
    }

    // 2. Numeric DD-MM-YYYY or DD/MM/YYYY or DD/MM/YY
    final numericRegex = RegExp(
      r'\b(\d{1,2})[\-\/](\d{1,2})[\-\/](\d{2,4})(?:\s+(\d{1,2}):(\d{2})(?::(\d{2}))?)?\b',
    );
    for (final m in numericRegex.allMatches(text)) {
      final day = int.tryParse(m.group(1)!);
      final month = int.tryParse(m.group(2)!);
      var year = int.tryParse(m.group(3)!);
      if (day == null ||
          month == null ||
          year == null ||
          day < 1 ||
          day > 31 ||
          month < 1 ||
          month > 12) {
        continue;
      }
      if (year < 100) year += 2000;
      final hour = int.tryParse(m.group(4) ?? '') ?? 0;
      final minute = int.tryParse(m.group(5) ?? '') ?? 0;
      final second = int.tryParse(m.group(6) ?? '') ?? 0;
      return (
        date: DateTime(year, month, day, hour, minute, second),
        found: true,
      );
    }

    return (date: fallback, found: false);
  }

  static String? _extractSource(String text) {
    // "via Federal Bank FASTag"
    final viaMatch = RegExp(
      r'\bvia\s+([A-Za-z0-9\s]{2,32}?)(?=\s*(?:\.|,|Bal\b|Avl\b|Ref\b|UPI\b|$))',
      caseSensitive: false,
    ).firstMatch(text);
    if (viaMatch != null) {
      final candidate = viaMatch.group(1)!.trim();
      if (candidate.isNotEmpty) return candidate;
    }

    // Trailing "-Federal Bank" or "HDFC Bank" etc.
    final bankMatch = RegExp(
      r'\b(Federal Bank(?:\s+FASTag)?|HDFC Bank|ICICI Bank|Axis Bank|Kotak(?:\s+Mahindra)?\s+Bank|SBI|State Bank of India|Yes Bank|IDFC First Bank|IndusInd Bank)\b',
      caseSensitive: false,
    ).firstMatch(text);
    if (bankMatch != null) {
      return bankMatch.group(1)!.trim();
    }
    return null;
  }

  static String? _extractMerchant(String text, {String? source}) {
    // Check "VPA <handle>" or "Info: <text>" or "for / at / to / towards <merchant>"
    final patterns = <RegExp>[
      RegExp(
        r'\bInfo:\s*([A-Za-z0-9\s@._/\-]{2,60}?)(?=\s*(?:\b(?:on|via|for|ref|UPI|date|period|Bal|Avl)\b|\.|,|$))',
        caseSensitive: false,
      ),
      RegExp(
        r'\bVPA\s+([A-Za-z0-9._\-]+@[A-Za-z0-9._\-]+)',
        caseSensitive: false,
      ),
      RegExp(
        r'\b(?:for|at|to|towards)\s+([A-Za-z0-9\s@._&\-]{2,60}?)(?=\s*(?:\b(?:on|via|for|refno|ref|UPI|date|period|Bal|Avl|from|a/c|acct|account)\b|\d{1,2}[\-\/][A-Za-z0-9]{2,3}[\-\/]\d{2,4}|\.(?:\s|$)|,|$))',
        caseSensitive: false,
      ),
    ];

    for (final regex in patterns) {
      for (final m in regex.allMatches(text)) {
        var raw = m.group(1)?.trim() ?? '';
        if (raw.isEmpty) continue;

        // Skip vehicle plates like KL10AJ2490 or masked accounts like XX1234
        if (RegExp(r'^[A-Z]{2}\d{1,2}[A-Z]{1,3}\d{3,4}$', caseSensitive: false)
                .hasMatch(raw) ||
            RegExp(r'^(?:X+|[*]+)\d{2,6}$', caseSensitive: false)
                .hasMatch(raw) ||
            RegExp(r'^\d+$').hasMatch(raw)) {
          continue;
        }

        // If Info: UPI/123456/Merchant -> pick last meaningful segment
        if (raw.toUpperCase().startsWith('UPI/')) {
          final parts = raw.split('/').where((s) => s.trim().isNotEmpty).toList();
          raw = parts.lastWhere(
            (p) => !RegExp(r'^\d+$').hasMatch(p.trim()) && p.toUpperCase() != 'UPI',
            orElse: () => '',
          );
          if (raw.isEmpty) continue;
        }

        // Strip UPI handle to readable name: e.g. swiggy.order@okicici -> Swiggy Order
        if (raw.contains('@')) {
          raw = raw.split('@').first;
          raw = raw.replaceAll(RegExp(r'[._\-]+'), ' ').trim();
        }

        if (source != null && raw.toLowerCase() == source.toLowerCase()) {
          continue;
        }

        final cleaned = raw.replaceAll(RegExp(r'\s+'), ' ').trim();
        if (cleaned.length < 2) continue;
        return _toTitleCase(cleaned);
      }
    }
    return null;
  }

  static String _toTitleCase(String input) {
    return input
        .split(' ')
        .where((w) => w.isNotEmpty)
        .map((w) {
          if (w.length == 1) return w.toUpperCase();
          return w[0].toUpperCase() + w.substring(1).toLowerCase();
        })
        .join(' ');
  }

  static ExpenseCategory _inferCategory(String text) {
    final lower = text.toLowerCase();
    if (RegExp(r'\b(toll|fastag|nhai|highway|uber|ola|rapido|cab|taxi|metro|irctc|flight|indigo|air\s*india|fuel|petrol|diesel|bpcl|hpcl|iocl|parking)\b')
        .hasMatch(lower)) {
      return ExpenseCategory.travel;
    }
    if (RegExp(r'\b(swiggy|zomato|eats|restaurant|cafe|coffee|starbucks|dominos|pizza|mcdonald|kfc|bakery|food|dinner|lunch|breakfast)\b')
        .hasMatch(lower)) {
      return ExpenseCategory.food;
    }
    if (RegExp(r'\b(bigbasket|blinkit|zepto|instamart|dmart|supermarket|grocery|groceries|mart|fresh)\b')
        .hasMatch(lower)) {
      return ExpenseCategory.groceries;
    }
    if (RegExp(r'\b(airtel|jio|vodafone|bescom|electricity|water|gas|broadband|wifi|bill|recharge|tata\s*power|mahadiscom|postpaid|prepaid)\b')
        .hasMatch(lower)) {
      return ExpenseCategory.bills;
    }
    if (RegExp(r'\b(airbnb|oyo|hotel|resort|stay|hostel|lodge)\b')
        .hasMatch(lower)) {
      return ExpenseCategory.stay;
    }
    if (RegExp(r'\b(rent|nobroker|society|maintenance|lease)\b')
        .hasMatch(lower)) {
      return ExpenseCategory.rent;
    }
    if (RegExp(r'\b(bookmyshow|pvr|inox|netflix|spotify|prime|steam|gaming|movie|cinema)\b')
        .hasMatch(lower)) {
      return ExpenseCategory.fun;
    }
    return ExpenseCategory.other;
  }
}
