import '../models/transaction_model.dart';

class TransactionParser {
  TransactionModel? parseMessage(String message, DateTime date) {
    final upperMessage = message.toUpperCase();

    // Determine transaction type
    String? type;
    if (_isDebit(upperMessage)) {
      type = 'debit';
    } else if (_isCredit(upperMessage)) {
      type = 'credit';
    } else {
      return null; // Not a transaction message
    }

    // Extract amount
    final amount = _extractAmount(message);
    if (amount == null || amount <= 0) return null;

    // Extract merchant/description
    final title = _extractTitle(message);

    // Auto-categorize
    final category = _autoCategorizeSMS(message);

    return TransactionModel(
      title: title,
      amount: amount,
      type: type,
      category: category,
      date: date,
      originalMessage: message,
      isManual: false,
    );
  }

  bool _isDebit(String message) {
    final debitKeywords = [
      'DEBITED',
      'DEBIT',
      'SPENT',
      'WITHDRAWN',
      'PAID',
      'PURCHASE',
      'PAYMENT',
      'SENT',
      'TRANSFER TO',
      'USED',
      'CHARGED',
    ];

    return debitKeywords.any((keyword) => message.contains(keyword));
  }

  bool _isCredit(String message) {
    final creditKeywords = [
      'CREDITED',
      'CREDIT',
      'RECEIVED',
      'DEPOSIT',
      'REFUND',
      'CASHBACK',
      'SALARY',
      'TRANSFER FROM',
      'ADDED',
    ];

    return creditKeywords.any((keyword) => message.contains(keyword));
  }

  double? _extractAmount(String message) {
    // Common patterns for amount in Indian and UAE banking SMS
    // Rs.1,234.56, Rs 1234.56, INR 1234.56, AED 1234.56, 1234.56, etc.
    final patterns = [
      // INR patterns
      RegExp(r'(?:RS\.?|INR\.?|₹)\s*(\d+(?:,\d+)*(?:\.\d+)?)', caseSensitive: false),
      // AED patterns
      RegExp(r'(?:AED\.?|DHS\.?)\s*(\d+(?:,\d+)*(?:\.\d+)?)', caseSensitive: false),
      // Amount with currency keyword
      RegExp(r'(?:AMOUNT|AMT)(?:\s+OF)?:?\s*(?:RS\.?|INR\.?|₹|AED\.?|DHS\.?)?\s*(\d+(?:,\d+)*(?:\.\d+)?)', caseSensitive: false),
      // Currency after amount
      RegExp(r'(\d+(?:,\d+)*(?:\.\d+)?)\s*(?:RS\.?|INR\.?|₹|AED\.?|DHS\.?)', caseSensitive: false),
    ];

    for (var pattern in patterns) {
      final match = pattern.firstMatch(message);
      if (match != null) {
        final amountStr = match.group(1)?.replaceAll(',', '');
        if (amountStr != null) {
          return double.tryParse(amountStr);
        }
      }
    }

    // Fallback: find any number that looks like money
    final fallbackPattern = RegExp(r'\b(\d+(?:,\d+)*(?:\.\d{1,2})?)\b');
    final matches = fallbackPattern.allMatches(message);
    for (var match in matches) {
      final amountStr = match.group(1)?.replaceAll(',', '');
      final amount = double.tryParse(amountStr ?? '');
      if (amount != null && amount > 0 && amount < 10000000) {
        return amount;
      }
    }

    return null;
  }

  String _extractTitle(String message) {
    // Try to extract merchant name or transaction description
    final upperMessage = message.toUpperCase();

    // Look for common patterns
    final patterns = [
      RegExp(r'(?:AT|TO|FROM)\s+([A-Z0-9\s\-\.]+?)(?:\s+ON|\s+FOR|\s+A\/C|\s+REF)', caseSensitive: false),
      RegExp(r'(?:PAID TO|SENT TO|RECEIVED FROM)\s+([A-Z0-9\s\-\.]+?)(?:\s+ON|\s+UPI|\s+REF)', caseSensitive: false),
      RegExp(r'VPA\s+([A-Za-z0-9@\.\-]+)', caseSensitive: false),
    ];

    for (var pattern in patterns) {
      final match = pattern.firstMatch(message);
      if (match != null) {
        var title = match.group(1)?.trim() ?? '';
        if (title.isNotEmpty && title.length > 2) {
          return _cleanTitle(title);
        }
      }
    }

    // If no specific pattern found, use a generic title based on type
    if (upperMessage.contains('DEBIT') || upperMessage.contains('PAID')) {
      return 'Payment';
    } else if (upperMessage.contains('CREDIT') || upperMessage.contains('RECEIVED')) {
      return 'Received';
    }

    return 'Transaction';
  }

  String _cleanTitle(String title) {
    // Clean up the title
    title = title.trim();
    if (title.length > 50) {
      title = title.substring(0, 50);
    }
    return title;
  }

  String _autoCategorizeSMS(String message) {
    final upperMessage = message.toUpperCase();

    // Food & Dining
    if (_containsAny(upperMessage, [
      'SWIGGY',
      'ZOMATO',
      'UBER EATS',
      'DOMINOS',
      'PIZZA',
      'RESTAURANT',
      'FOOD',
      'CAFE',
      'STARBUCKS',
      'MCDONALD',
      'KFC',
    ])) {
      return 'Food & Dining';
    }

    // Shopping
    if (_containsAny(upperMessage, [
      'AMAZON',
      'FLIPKART',
      'MYNTRA',
      'AJIO',
      'SHOPPING',
      'MALL',
      'STORE',
      'RETAIL',
      // UAE
      'NOON',
      'CARREFOUR',
      'LULU',
      'SHARAF DG',
    ])) {
      return 'Shopping';
    }

    // Transportation
    if (_containsAny(upperMessage, [
      'UBER',
      'OLA',
      'RAPIDO',
      'PETROL',
      'FUEL',
      'PARKING',
      'TOLL',
      'METRO',
      'BUS',
      'RAILWAY',
      'TRAIN',
      // UAE
      'CAREEM',
      'RTA',
      'SALIK',
      'EMARAT',
      'ENOC',
      'ADNOC',
    ])) {
      return 'Transportation';
    }

    // Bills & Utilities
    if (_containsAny(upperMessage, [
      'ELECTRICITY',
      'WATER',
      'GAS',
      'INTERNET',
      'BROADBAND',
      'MOBILE',
      'RECHARGE',
      'BILL PAYMENT',
      'UTILITY',
      // UAE
      'DEWA',
      'SEWA',
      'FEWA',
      'ETISALAT',
      'DU',
    ])) {
      return 'Bills & Utilities';
    }

    // Entertainment
    if (_containsAny(upperMessage, [
      'NETFLIX',
      'AMAZON PRIME',
      'HOTSTAR',
      'SPOTIFY',
      'MOVIE',
      'THEATER',
      'CINEMA',
      'BOOKMYSHOW',
    ])) {
      return 'Entertainment';
    }

    // Healthcare
    if (_containsAny(upperMessage, [
      'PHARMACY',
      'HOSPITAL',
      'DOCTOR',
      'MEDICAL',
      'APOLLO',
      'CLINIC',
      'HEALTH',
    ])) {
      return 'Healthcare';
    }

    // Groceries
    if (_containsAny(upperMessage, [
      'BIGBASKET',
      'GROFERS',
      'BLINKIT',
      'DUNZO',
      'GROCERY',
      'SUPERMARKET',
      'DMART',
      // UAE
      'INSTASHOP',
      'ELGROCER',
      'KIBSONS',
    ])) {
      return 'Groceries';
    }

    // Salary/Income
    if (_containsAny(upperMessage, [
      'SALARY',
      'CREDITED',
      'INCOME',
      'EARNING',
    ])) {
      return 'Salary';
    }

    return 'Other';
  }

  bool _containsAny(String text, List<String> keywords) {
    return keywords.any((keyword) => text.contains(keyword));
  }
}
