import 'package:flutter/services.dart';

import '../../core/constants/app_channels.dart';

class AndroidNotificationSource {
  AndroidNotificationSource({
    MethodChannel? methodChannel,
    EventChannel? eventChannel,
  })  : _method = methodChannel ?? const MethodChannel(AppChannels.methodChannel),
        _events = eventChannel ?? const EventChannel(AppChannels.eventChannel);

  final MethodChannel _method;
  final EventChannel _events;

  Stream<Map<dynamic, dynamic>> get eventStream {
    return _events
        .receiveBroadcastStream()
        .where((event) => event is Map)
        .map((event) => event as Map<dynamic, dynamic>);
  }

  Future<bool> isListenerEnabled() async =>
      await _method.invokeMethod<bool>('isListenerEnabled') ?? false;

  Future<void> openListenerSettings() async =>
      _method.invokeMethod<void>('openListenerSettings');

  Future<List<Map<dynamic, dynamic>>> getNotifications() async {
    final result = await _method.invokeListMethod<dynamic>('getNotifications');
    if (result == null) return const [];
    return result.whereType<Map<dynamic, dynamic>>().toList();
  }

  Future<Map<dynamic, dynamic>> simulateNotification({
    required String appName,
    required String title,
    required String body,
  }) async {
    final res = await _method.invokeMethod<Map<dynamic, dynamic>>(
      'simulateNotification',
      {
        'appName': appName,
        'packageName': 'com.local.simulator',
        'title': title,
        'body': body,
      },
    );
    return res ?? <dynamic, dynamic>{};
  }

  Future<void> copyToClipboard(String text, {bool isOtp = false}) async {
    await _method.invokeMethod<void>(
      'copyToClipboard',
      {'text': text, 'isOtp': isOtp},
    );
  }

  Future<void> dismissNotification(String key) async =>
      _method.invokeMethod<void>('dismissNotification', {'key': key});

  Future<void> markRead(int id) async =>
      _method.invokeMethod<void>('markRead', {'id': id});

  Future<void> cleanNotification(int id) async =>
      _method.invokeMethod<void>('cleanNotification', {'id': id});

  Future<int> cleanExpiredOtps() async =>
      await _method.invokeMethod<int>('cleanExpiredOtps') ?? 0;

  Future<int> cleanAllPromos() async =>
      await _method.invokeMethod<int>('cleanAllPromos') ?? 0;

  Future<void> deleteNotification(int id) async =>
      _method.invokeMethod<void>('deleteNotification', {'id': id});

  Future<void> clearAll() async => _method.invokeMethod<void>('clearAll');

  Future<Map<dynamic, dynamic>> getSettings() async {
    final res = await _method.invokeMethod<Map<dynamic, dynamic>>('getSettings');
    return res ?? <dynamic, dynamic>{};
  }

  Future<Map<dynamic, dynamic>> updateSettings(Map<String, dynamic> map) async {
    final res = await _method.invokeMethod<Map<dynamic, dynamic>>(
      'updateSettings',
      map,
    );
    return res ?? <dynamic, dynamic>{};
  }

  Future<List<Map<dynamic, dynamic>>> getInstalledApps() async {
    final res = await _method.invokeListMethod<dynamic>('getInstalledApps');
    if (res == null) return const [];
    return res.whereType<Map<dynamic, dynamic>>().toList();
  }

  Future<void> setAppRule(String packageName, String rule) async {
    await _method.invokeMethod<void>(
      'setAppRule',
      {'packageName': packageName, 'rule': rule},
    );
  }
}
