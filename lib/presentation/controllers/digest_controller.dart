import 'dart:async';
import 'package:flutter/foundation.dart';

import '../../domain/entities/app_rule.dart';
import '../../domain/entities/daily_digest.dart';
import '../../domain/entities/filter_settings.dart';
import '../../domain/entities/home_filter.dart';
import '../../domain/entities/notification_item.dart';
import '../../domain/repositories/notification_repository.dart';

export '../../domain/entities/home_filter.dart';

class DigestController extends ChangeNotifier {
  DigestController(this._repo);

  final NotificationRepository _repo;

  List<NotificationItem> _items = [];
  List<InstalledAppInfo> _installedApps = [];
  FilterSettings _settings = const FilterSettings();
  bool _listenerEnabled = false;
  bool _loading = true;
  bool _loadingApps = false;
  DateTime _now = DateTime.now();

  HomeFilterChip _activeFilter = HomeFilterChip.all;
  String _searchQuery = '';
  StreamSubscription<NotificationItem>? _sub;
  Timer? _ticker;

  List<NotificationItem> get items => _items;
  List<InstalledAppInfo> get installedApps => _installedApps;
  FilterSettings get settings => _settings;
  bool get listenerEnabled => _listenerEnabled;
  bool get loading => _loading;
  bool get loadingApps => _loadingApps;
  DateTime get now => _now;
  HomeFilterChip get activeFilter => _activeFilter;
  String get searchQuery => _searchQuery;

  DailyDigest get todayDigest => DailyDigest.fromItems(_items, _now);
  int get totalSpamBlocked => _items.where((i) => i.isCleaned).length;

  NotificationItem? get latestOtp => _items
      .where((i) => i.category == NotificationCategory.otp && i.extractedCode != null)
      .firstOrNull;

  List<NotificationItem> get filteredTimeline =>
      _activeFilter.apply(_items, _searchQuery);

  List<NotificationItem> get otpItems => _items.where((i) => i.category == NotificationCategory.otp).toList();
  List<NotificationItem> get deliveryItems => _items.where((i) => i.category == NotificationCategory.delivery).toList();

  Future<void> init() async {
    _loading = true;
    notifyListeners();
    await refreshAll();

    _sub?.cancel();
    _sub = _repo.liveNotifications.listen((item) {
      _items = [item, ..._items.where((existing) => existing.id != item.id)];
      if (item.category == NotificationCategory.otp &&
          _settings.autoCopyOtp &&
          item.extractedCode != null) {
        _settings = _settings.copyWith(totalOtpsCopied: _settings.totalOtpsCopied + 1);
      }
      notifyListeners();
    });

    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      _now = DateTime.now();
      final activeOtps = _items.where((i) =>
          i.category == NotificationCategory.otp && !i.isCleaned && i.expiresAt != null);
      if (_settings.autoCleanExpiredOtp && activeOtps.any((i) => i.isExpiredAt(_now))) {
        cleanExpiredOtps();
      } else if (activeOtps.isNotEmpty) {
        notifyListeners();
      }
    });
  }

  Future<void> refreshAll() async {
    _listenerEnabled = await _repo.isListenerEnabled();
    _settings = await _repo.getSettings();
    _items = await _repo.getNotifications();
    _now = DateTime.now();
    _loading = false;
    notifyListeners();
  }

  Future<void> loadInstalledApps() async {
    _loadingApps = true;
    notifyListeners();
    _installedApps = await _repo.getInstalledApps();
    _loadingApps = false;
    notifyListeners();
  }

  Future<void> setAppRule(String packageName, AppRuleMode rule) async {
    await _repo.setAppRule(packageName, rule);
    _installedApps = _installedApps
        .map((a) => a.packageName == packageName ? a.copyWith(rule: rule) : a)
        .toList();
    notifyListeners();
  }

  void setFilter(HomeFilterChip chip) {
    _activeFilter = chip;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> refreshPermission() async {
    _listenerEnabled = await _repo.isListenerEnabled();
    notifyListeners();
  }
  Future<void> openListenerSettings() => _repo.openListenerSettings();

  Future<void> copyCode(String code, {bool isOtp = false}) async {
    await _repo.copyToClipboard(code, isOtp: isOtp);
    if (isOtp) {
      _settings = _settings.copyWith(totalOtpsCopied: _settings.totalOtpsCopied + 1);
      notifyListeners();
    }
  }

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
    _settings = await _repo.getSettings();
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
    _items = _items.map((i) => i.id == id ? i.copyWith(isCleaned: true) : i).toList();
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
    _settings = _settings.copyWith(totalOtpsCopied: 0);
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
