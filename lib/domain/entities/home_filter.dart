import 'notification_item.dart';

enum HomeFilterChip {
  all,
  otps,
  finance,
  delivery,
  muted;

  String get label => switch (this) {
        HomeFilterChip.all => 'All',
        HomeFilterChip.otps => 'OTPs',
        HomeFilterChip.finance => 'Finance',
        HomeFilterChip.delivery => 'Delivery',
        HomeFilterChip.muted => 'Muted',
      };

  List<NotificationItem> apply(List<NotificationItem> items, String query) {
    final q = query.trim().toLowerCase();
    return items.where((item) {
      final matchesChip = switch (this) {
        HomeFilterChip.all => true,
        HomeFilterChip.otps => item.category == NotificationCategory.otp,
        HomeFilterChip.finance => item.category == NotificationCategory.finance,
        HomeFilterChip.delivery => item.category == NotificationCategory.delivery,
        HomeFilterChip.muted =>
          item.isCleaned || item.category == NotificationCategory.promo,
      };
      if (!matchesChip) return false;
      if (q.isEmpty) return true;
      return item.appName.toLowerCase().contains(q) ||
          item.title.toLowerCase().contains(q) ||
          item.body.toLowerCase().contains(q) ||
          (item.extractedCode?.toLowerCase().contains(q) ?? false);
    }).toList();
  }
}
