import 'dart:async';
import 'package:flutter/foundation.dart';

import '../../domain/entities/daily_digest.dart';
import '../../domain/entities/filter_settings.dart';
import '../../domain/entities/notification_item.dart';
import '../../domain/repositories/notification_repository.dart';

class DigestController extends ChangeNotifier {
  DigestController(this._repo);

  final NotificationRepository _repo;

  List<NotificationItem> _items = [];
  FilterSettings _settings = const FilterSettings();
  bool _listenerEnabled = false;
  bool _loading = true;
  DateTime _now = DateTime.now();

  StreamSubscription<NotificationItem>? _sub;
  Timer? _ticker;

  List<NotificationItem> get items => _items;
  FilterSettings get settings => _settings;
  bool get listenerEnabled => _listenerEnabled;
  bool get loading => _loading;
  DateTime get now => _now;

  DailyDigest get todayDigest => DailyDigest.fromItems(_items, _now);

  List<NotificationItem> get otpItems =>
      _items.where((i) => i.category == NotificationCategory.otp).toList();

  List<NotificationItem> get deliveryItems =>
      _items.where((i) => i.category == NotificationCategory.delivery).toList();

  List<NotificationItem> get promoItems =>
      _items.where((i) => i.category == NotificationCategory.promo).toList();

  Future<void> init() async {
    _loading = true;
    notifyListeners();

    await refreshAll();

    _sub?.cancel();
    _sub = _repo.liveNotifications.listen((item) {
      _items = [item, ..._items.where((existing) => existing.id != item.id)];
      notifyListeners();
    });

    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      _now = DateTime.now();
      if (_settings.autoCleanExpiredOtp && _hasUncleanedExpiredOtp()) {
        cleanExpiredOtps();
      } else {
        notifyListeners();
      }
    });
  }

  bool _hasUncleanedExpiredOtp() {
    return _items.any((i) =>
        i.category == NotificationCategory.otp &&
        !i.isCleaned &&
        i.isExpiredAt(_now));
  }

  Future<void> refreshAll() async {
    _listenerEnabled = await _repo.isListenerEnabled();
    _settings = await _repo.getSettings();
    _items = await _repo.getNotifications();
    _now = DateTime.now();
    _loading = false;
    notifyListeners();
  }

  Future<void> refreshPermission() async {
    _listenerEnabled = await _repo.isListenerEnabled();
    notifyListeners();
  }

  Future<void> openListenerSettings() => _repo.openListenerSettings();

  Future<void> copyCode(String code) => _repo.copyToClipboard(code);

  Future<NotificationItem> simulate({
    required String appName,
    required String title,
    required String body,
  }) async {
    final created = await _repo.simulateNotification(
      appName: appName,
      title: title,
      body: body,
    );
    _items = [created, ..._items];
    notifyListeners();
    return created;
  }

  Future<int> cleanExpiredOtps() async {
    final count = await _repo.cleanExpiredOtps();
    if (count > 0) {
      _items = await _repo.getNotifications();
      notifyListeners();
    }
    return count;
  }

  Future<int> cleanAllPromos() async {
    final count = await _repo.cleanAllPromos();
    if (count > 0) {
      _items = await _repo.getNotifications();
      notifyListeners();
    }
    return count;
  }

  Future<void> cleanItem(int id) async {
    await _repo.cleanNotification(id);
    _items = _items
        .map((i) => i.id == id ? i.copyWith(isCleaned: true) : i)
        .toList();
    notifyListeners();
  }

  Future<void> deleteItem(int id) async {
    await _repo.deleteNotification(id);
    _items = _items.where((i) => i.id != id).toList();
    notifyListeners();
  }

  Future<void> clearAll() async {
    await _repo.clearAll();
    _items = [];
    notifyListeners();
  }

  Future<void> updateSettings(FilterSettings updated) async {
    _settings = await _repo.updateSettings(updated);
    notifyListeners();
  }

  @override
  void dispose() {
    _sub?.cancel();
    _ticker?.cancel();
    super.dispose();
  }
}
