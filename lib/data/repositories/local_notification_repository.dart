import '../../domain/entities/app_rule.dart';
import '../../domain/entities/filter_settings.dart';
import '../../domain/entities/notification_item.dart';
import '../../domain/repositories/notification_repository.dart';
import '../datasources/android_notification_source.dart';

class LocalNotificationRepository implements NotificationRepository {
  LocalNotificationRepository(this._source);

  final AndroidNotificationSource _source;

  @override
  Stream<NotificationItem> get liveNotifications =>
      _source.eventStream.map(NotificationItem.fromMap);

  @override
  Future<bool> isListenerEnabled() => _source.isListenerEnabled();

  @override
  Future<void> openListenerSettings() => _source.openListenerSettings();

  @override
  Future<List<NotificationItem>> getNotifications() async {
    final list = await _source.getNotifications();
    return list.map(NotificationItem.fromMap).toList();
  }

  @override
  Future<NotificationItem> simulateNotification({
    required String appName,
    required String title,
    required String body,
  }) async {
    final map = await _source.simulateNotification(
      appName: appName,
      title: title,
      body: body,
    );
    return NotificationItem.fromMap(map);
  }

  @override
  Future<void> copyToClipboard(String text, {bool isOtp = false}) =>
      _source.copyToClipboard(text, isOtp: isOtp);

  @override
  Future<void> dismissNotification(String key) =>
      _source.dismissNotification(key);

  @override
  Future<void> markRead(int id) => _source.markRead(id);

  @override
  Future<void> cleanNotification(int id) => _source.cleanNotification(id);

  @override
  Future<int> cleanExpiredOtps() => _source.cleanExpiredOtps();

  @override
  Future<int> cleanAllPromos() => _source.cleanAllPromos();

  @override
  Future<void> deleteNotification(int id) => _source.deleteNotification(id);

  @override
  Future<void> clearAll() => _source.clearAll();

  @override
  Future<FilterSettings> getSettings() async {
    final map = await _source.getSettings();
    return FilterSettings.fromMap(map);
  }

  @override
  Future<FilterSettings> updateSettings(FilterSettings settings) async {
    final map = await _source.updateSettings(settings.toMap());
    return FilterSettings.fromMap(map);
  }

  @override
  Future<List<InstalledAppInfo>> getInstalledApps() async {
    final list = await _source.getInstalledApps();
    return list.map(InstalledAppInfo.fromMap).toList();
  }

  @override
  Future<void> setAppRule(String packageName, AppRuleMode rule) =>
      _source.setAppRule(packageName, rule.name);
}
