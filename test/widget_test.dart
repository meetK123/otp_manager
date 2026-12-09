import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otp_manager/domain/entities/app_rule.dart';
import 'package:otp_manager/domain/entities/daily_digest.dart';
import 'package:otp_manager/domain/entities/filter_settings.dart';
import 'package:otp_manager/domain/entities/notification_item.dart';
import 'package:otp_manager/domain/repositories/notification_repository.dart';
import 'package:otp_manager/domain/services/notification_classifier.dart';
import 'package:otp_manager/main.dart';
import 'package:otp_manager/presentation/controllers/digest_controller.dart';

class _FakeRepo implements NotificationRepository {
  @override
  Stream<NotificationItem> get liveNotifications => const Stream.empty();
  @override
  Future<bool> isListenerEnabled() async => true;
  @override
  Future<void> openListenerSettings() async {}
  @override
  Future<List<NotificationItem>> getNotifications() async => [];
  @override
  Future<NotificationItem> simulateNotification({
    required String appName,
    required String title,
    required String body,
  }) async =>
      NotificationItem(
        id: 1,
        packageName: 'com.test',
        appName: appName,
        title: title,
        body: body,
        category: NotificationCategory.otp,
        extractedCode: '123456',
        timestamp: DateTime.now(),
      );
  @override
  Future<void> copyToClipboard(String text, {bool isOtp = false}) async {}
  @override
  Future<void> dismissNotification(String key) async {}
  @override
  Future<void> markRead(int id) async {}
  @override
  Future<void> cleanNotification(int id) async {}
  @override
  Future<int> cleanExpiredOtps() async => 0;
  @override
  Future<int> cleanAllPromos() async => 0;
  @override
  Future<void> deleteNotification(int id) async {}
  @override
  Future<void> clearAll() async {}
  @override
  Future<FilterSettings> getSettings() async => const FilterSettings();
  @override
  Future<FilterSettings> updateSettings(FilterSettings s) async => s;
  @override
  Future<List<InstalledAppInfo>> getInstalledApps() async => const [];
  @override
  Future<void> setAppRule(String packageName, AppRuleMode rule) async {}
}

void main() {
  test('NotificationClassifier detects OTP, delivery, finance, promo', () {
    final otp = NotificationClassifier.classify(
      appName: 'HDFC Bank',
      title: 'Verification OTP',
      body: 'Your OTP is 482910. Valid for 3 mins.',
    );
    expect(otp.category, NotificationCategory.otp);
    expect(otp.extractedCode, '482910');

    final delivery = NotificationClassifier.classify(
      appName: 'Amazon',
      title: 'Out for delivery',
      body: 'Package arriving today. Tracking ID: TBA994812004123',
    );
    expect(delivery.category, NotificationCategory.delivery);
    expect(delivery.extractedCode, 'TBA994812004123');
    expect(delivery.carrierName, 'Amazon');

    final financeInr = NotificationClassifier.classify(
      appName: 'ICICI',
      title: 'UPI Payment',
      body: 'Rs. 450.00 debited from your account via UPI.',
    );
    expect(financeInr.category, NotificationCategory.finance);
    expect(financeInr.extractedCode, 'Rs. 450.00');

    final financeUsd = NotificationClassifier.classify(
      appName: 'Chase',
      title: 'Card Charged',
      body: 'You spent \$29.99 at Store.',
    );
    expect(financeUsd.category, NotificationCategory.finance);
    expect(financeUsd.extractedCode, '\$29.99');

    final promo = NotificationClassifier.classify(
      appName: 'MegaShop',
      title: 'FLASH SALE 70% OFF',
      body: 'Limited time coupon! Shop now.',
    );
    expect(promo.category, NotificationCategory.promo);
  });

  test('DailyDigest summarizes today notifications', () {
    final now = DateTime.now();
    final items = [
      NotificationItem(
        id: 1,
        packageName: 'p1',
        appName: 'HDFC',
        title: 'OTP',
        body: '123456',
        category: NotificationCategory.otp,
        extractedCode: '123456',
        timestamp: now,
        expiresAt: now.add(const Duration(minutes: 3)),
      ),
      NotificationItem(
        id: 2,
        packageName: 'p2',
        appName: 'MegaShop',
        title: 'Sale',
        body: '50% off',
        category: NotificationCategory.promo,
        timestamp: now,
        isCleaned: true,
      ),
    ];
    final digest = DailyDigest.fromItems(items, now);
    expect(digest.activeOtpCount, 1);
    expect(digest.promoCleanedCount, 1);
  });

  testWidgets('Home dashboard shows badge, filter chips, and NavigationBar', (
    tester,
  ) async {
    final controller = DigestController(_FakeRepo());
    await controller.init();
    await tester.pumpWidget(OtpManagerApp(controller: controller));
    await tester.pumpAndSettle();

    expect(
      find.text('Offline Verified: No Internet Permission'),
      findsOneWidget,
    );
    expect(find.byType(FilterChip), findsNWidgets(5));

    final navBar = find.byType(NavigationBar);
    expect(navBar, findsOneWidget);
    expect(
      find.descendant(of: navBar, matching: find.text('Apps')),
      findsOneWidget,
    );

    controller.dispose();
  });
}
