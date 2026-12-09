import 'package:material_ui/material_ui.dart';

import '../../domain/entities/notification_item.dart';
import '../controllers/digest_controller.dart';
import '../widgets/digest_summary_card.dart';
import '../widgets/latest_otp_card.dart';
import '../widgets/notification_card.dart';
import '../widgets/offline_badge.dart';

class DigestPage extends StatelessWidget {
  const DigestPage({super.key, required this.controller});

  final DigestController controller;

  @override
  Widget build(BuildContext context) {
    final digest = controller.todayDigest;
    final latestOtp = controller.latestOtp;
    final timeline = controller.filteredTimeline;
    final scheme = Theme.of(context).colorScheme;

    return RefreshIndicator(
      onRefresh: controller.refreshAll,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 88),
        children: [
          const OfflinePrivacyBadge(),
          DigestSummaryCard(
            digest: digest,
            totalOtpsCopied: controller.settings.totalOtpsCopied,
            totalSpamBlocked: controller.totalSpamBlocked,
          ),
          if (latestOtp != null)
            LatestOtpCard(
              item: latestOtp,
              now: controller.now,
              onCopy: () => _copyWithFeedback(
                context,
                latestOtp.extractedCode!,
                isOtp: true,
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: SearchBar(
              hintText: 'Search notification history...',
              leading: const Icon(Icons.search_rounded),
              elevation: const WidgetStatePropertyAll(0),
              onChanged: controller.setSearchQuery,
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              children: HomeFilterChip.values.map((chip) {
                final label = switch (chip) {
                  HomeFilterChip.all => 'All',
                  HomeFilterChip.otps => 'OTPs',
                  HomeFilterChip.finance => 'Finance',
                  HomeFilterChip.delivery => 'Delivery',
                  HomeFilterChip.muted => 'Muted',
                };
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(label),
                    selected: controller.activeFilter == chip,
                    onSelected: (_) => controller.setFilter(chip),
                  ),
                );
              }).toList(),
            ),
          ),
          if (timeline.isEmpty)
            Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                children: [
                  Icon(
                    Icons.inbox_outlined,
                    size: 48,
                    color: scheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'No notifications in this view',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Tap "Test Filter" or grant notification access to capture alerts.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            )
          else
            for (final item in timeline)
              NotificationCard(
                item: item,
                now: controller.now,
                onCopy: item.extractedCode == null
                    ? null
                    : () => _copyWithFeedback(
                          context,
                          item.extractedCode!,
                          isOtp: item.category == NotificationCategory.otp,
                        ),
                onClean: () => controller.cleanItem(item.id),
                onDelete: () => controller.deleteItem(item.id),
              ),
        ],
      ),
    );
  }

  void _copyWithFeedback(
    BuildContext context,
    String code, {
    required bool isOtp,
  }) {
    controller.copyCode(code, isOtp: isOtp);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Copied $code to clipboard')),
    );
  }
}
