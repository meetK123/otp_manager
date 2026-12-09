import '../entities/app_rule.dart';
import '../entities/filter_settings.dart';
import '../entities/notification_item.dart';

abstract class NotificationRepository {
  Stream<NotificationItem> get liveNotifications;

  Future<bool> isListenerEnabled();
  Future<void> openListenerSettings();
  Future<List<NotificationItem>> getNotifications();
  Future<NotificationItem> simulateNotification({
    required String appName,
    required String title,
    required String body,
  });
  Future<void> copyToClipboard(String text, {bool isOtp = false});
  Future<void> dismissNotification(String key);
  Future<void> markRead(int id);
  Future<void> cleanNotification(int id);
  Future<int> cleanExpiredOtps();
  Future<int> cleanAllPromos();
  Future<void> deleteNotification(int id);
  Future<void> clearAll();
  Future<FilterSettings> getSettings();
  Future<FilterSettings> updateSettings(FilterSettings settings);
  Future<List<InstalledAppInfo>> getInstalledApps();
  Future<void> setAppRule(String packageName, AppRuleMode rule);
}
