enum NotificationCategory {
  otp,
  finance,
  delivery,
  important,
  promo,
  other;

  static NotificationCategory fromString(String value) {
    return NotificationCategory.values.firstWhere(
      (c) => c.name == value,
      orElse: () => NotificationCategory.other,
    );
  }

  String get label {
    switch (this) {
      case NotificationCategory.otp:
        return 'OTP';
      case NotificationCategory.finance:
        return 'Finance';
      case NotificationCategory.delivery:
        return 'Delivery';
      case NotificationCategory.important:
        return 'Important';
      case NotificationCategory.promo:
        return 'Promo';
      case NotificationCategory.other:
        return 'Other';
    }
  }
}

class NotificationItem {
  const NotificationItem({
    required this.id,
    required this.packageName,
    required this.appName,
    required this.title,
    required this.body,
    required this.category,
    required this.timestamp,
    this.notifKey,
    this.extractedCode,
    this.carrierName,
    this.expiresAt,
    this.isRead = false,
    this.isCleaned = false,
  });

  final int id;
  final String? notifKey;
  final String packageName;
  final String appName;
  final String title;
  final String body;
  final NotificationCategory category;
  final String? extractedCode;
  final String? carrierName;
  final DateTime timestamp;
  final DateTime? expiresAt;
  final bool isRead;
  final bool isCleaned;

  bool isExpiredAt(DateTime now) {
    if (category != NotificationCategory.otp || expiresAt == null) return false;
    return !expiresAt!.isAfter(now);
  }

  NotificationItem copyWith({bool? isRead, bool? isCleaned}) {
    return NotificationItem(
      id: id,
      notifKey: notifKey,
      packageName: packageName,
      appName: appName,
      title: title,
      body: body,
      category: category,
      extractedCode: extractedCode,
      carrierName: carrierName,
      timestamp: timestamp,
      expiresAt: expiresAt,
      isRead: isRead ?? this.isRead,
      isCleaned: isCleaned ?? this.isCleaned,
    );
  }

  factory NotificationItem.fromMap(Map<dynamic, dynamic> map) {
    final expiresMs = map['expiresAtMs'] as int?;
    return NotificationItem(
      id: (map['id'] as num?)?.toInt() ?? 0,
      notifKey: map['notifKey'] as String?,
      packageName: (map['packageName'] as String?) ?? '',
      appName: (map['appName'] as String?) ?? 'Unknown',
      title: (map['title'] as String?) ?? '',
      body: (map['body'] as String?) ?? '',
      category: NotificationCategory.fromString(
        (map['category'] as String?) ?? 'other',
      ),
      extractedCode: map['extractedCode'] as String?,
      carrierName: map['carrierName'] as String?,
      timestamp: DateTime.fromMillisecondsSinceEpoch(
        (map['timestampMs'] as num?)?.toInt() ?? 0,
      ),
      expiresAt: expiresMs == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(expiresMs),
      isRead: (map['isRead'] as bool?) ?? false,
      isCleaned: (map['isCleaned'] as bool?) ?? false,
    );
  }
}
