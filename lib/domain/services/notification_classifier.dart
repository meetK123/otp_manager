import '../entities/notification_item.dart';

class ClassificationOutput {
  const ClassificationOutput({
    required this.category,
    this.extractedCode,
    this.carrierName,
  });

  final NotificationCategory category;
  final String? extractedCode;
  final String? carrierName;
}

class NotificationClassifier {
  static const _otpKeywords = [
    'otp', 'one time password', 'one-time password', 'verification code',
    'security code', 'auth code', 'login code', 'passcode', '2fa',
    'pin is', 'verify your', 'do not share',
  ];

  static const _promoKeywords = [
    '% off', 'sale', 'discount', 'cashback', 'limited time', 'offer',
    'promo', 'coupon', 'unsubscribe', 'flash deal', 'special price',
    'exclusive', 'free gift', 'shop now', 'order now', 'hurry', 'flat rs',
  ];

  static const _deliveryKeywords = [
    'shipped', 'out for delivery', 'delivered', 'arriving', 'dispatched',
    'in transit', 'tracking', 'awb', 'parcel', 'courier', 'order #', 'package',
  ];

  static const _financeKeywords = [
    'debited', 'credited', 'spent', 'transaction', 'payment', 'statement',
    'due', 'bank', 'upi', 'a/c', 'acct', 'balance', 'withdrawn', 'paid',
  ];

  static const _importantKeywords = [
    'alert', 'security', 'login', 'appointment', 'reminder', 'flight', 'ticket',
  ];

  static const _carriers = [
    'Amazon', 'Flipkart', 'FedEx', 'UPS', 'USPS', 'DHL',
    'Delhivery', 'BlueDart', 'DTDC', 'Ekart', 'Swiggy', 'Zomato',
  ];

  static final _otpRegex = RegExp(r'\b(\d{4,8})\b');
  static final _currencyRegex = RegExp(
    r'((?:₹|Rs\.?|INR|\$|USD)\s*[\d,]+(?:\.\d{1,2})?)',
    caseSensitive: false,
  );
  static final _trackingRegexes = [
    RegExp(
      r'(?:awb|tracking(?:\s*(?:id|no|number|#))?)[:\s#-]*([A-Z0-9-]{8,24})',
      caseSensitive: false,
    ),
    RegExp(r'\b(1Z[A-Z0-9]{16})\b'),
    RegExp(r'\b(TBA\d{12,})\b'),
    RegExp(r'\b([A-Z]{2}\d{9}[A-Z]{2})\b'),
  ];

  static ClassificationOutput classify({
    required String appName,
    required String title,
    required String body,
  }) {
    final combined = '$appName $title $body';
    final lower = combined.toLowerCase();

    if (_otpKeywords.any(lower.contains)) {
      final code = _extractOtp(combined);
      if (code != null) {
        return ClassificationOutput(
          category: NotificationCategory.otp,
          extractedCode: code,
        );
      }
    }

    if (_deliveryKeywords.any(lower.contains)) {
      final tracking = _extractTracking(combined);
      final carrier = _carriers
          .where((c) => lower.contains(c.toLowerCase()))
          .firstOrNull;
      return ClassificationOutput(
        category: NotificationCategory.delivery,
        extractedCode: tracking,
        carrierName: carrier,
      );
    }

    final amount = _currencyRegex.firstMatch(combined)?.group(1)?.trim();
    if (amount != null || _financeKeywords.any(lower.contains)) {
      return ClassificationOutput(
        category: NotificationCategory.finance,
        extractedCode: amount,
      );
    }

    if (_promoKeywords.any(lower.contains)) {
      return const ClassificationOutput(category: NotificationCategory.promo);
    }

    if (_importantKeywords.any(lower.contains)) {
      return const ClassificationOutput(
        category: NotificationCategory.important,
      );
    }

    return const ClassificationOutput(category: NotificationCategory.other);
  }

  static String? _extractOtp(String text) {
    for (final match in _otpRegex.allMatches(text)) {
      final code = match.group(1);
      if (code == null) continue;
      final asInt = int.tryParse(code);
      if (code.length == 4 && asInt != null && asInt >= 2020 && asInt <= 2035) {
        continue;
      }
      return code;
    }
    return null;
  }

  static String? _extractTracking(String text) {
    for (final regex in _trackingRegexes) {
      final match = regex.firstMatch(text);
      if (match != null && match.groupCount >= 1) {
        return match.group(1)?.toUpperCase();
      }
    }
    return null;
  }
}
