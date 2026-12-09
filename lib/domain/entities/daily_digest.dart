import 'notification_item.dart';

class DailyDigest {
  const DailyDigest({
    required this.importantItems,
    required this.deliveryItems,
    required this.financeItems,
    required this.activeOtpCount,
    required this.expiredOtpCleanedCount,
    required this.promoCleanedCount,
    required this.promoPendingCount,
    required this.groupedByApp,
  });

  final List<NotificationItem> importantItems;
  final List<NotificationItem> deliveryItems;
  final List<NotificationItem> financeItems;
  final int activeOtpCount;
  final int expiredOtpCleanedCount;
  final int promoCleanedCount;
  final int promoPendingCount;
  final Map<String, List<NotificationItem>> groupedByApp;

  factory DailyDigest.fromItems(List<NotificationItem> items, DateTime now) {
    final startOfDay = DateTime(now.year, now.month, now.day);
    final todayItems =
        items.where((i) => !i.timestamp.isBefore(startOfDay)).toList();

    final finance = todayItems
        .where((i) => i.category == NotificationCategory.finance)
        .toList();
    final important = todayItems
        .where((i) =>
            i.category == NotificationCategory.important ||
            i.category == NotificationCategory.other)
        .toList();
    final deliveries = todayItems
        .where((i) => i.category == NotificationCategory.delivery)
        .toList();
    final activeOtps = todayItems
        .where((i) =>
            i.category == NotificationCategory.otp &&
            !i.isCleaned &&
            !i.isExpiredAt(now))
        .length;
    final cleanedOtps = todayItems
        .where((i) => i.category == NotificationCategory.otp && i.isCleaned)
        .length;
    final promoCleaned = todayItems
        .where((i) => i.category == NotificationCategory.promo && i.isCleaned)
        .length;
    final promoPending = todayItems
        .where((i) => i.category == NotificationCategory.promo && !i.isCleaned)
        .length;

    final grouped = <String, List<NotificationItem>>{};
    for (final item in [...finance, ...important, ...deliveries]) {
      grouped.putIfAbsent(item.appName, () => []).add(item);
    }

    return DailyDigest(
      importantItems: important,
      deliveryItems: deliveries,
      financeItems: finance,
      activeOtpCount: activeOtps,
      expiredOtpCleanedCount: cleanedOtps,
      promoCleanedCount: promoCleaned,
      promoPendingCount: promoPending,
      groupedByApp: grouped,
    );
  }
}
