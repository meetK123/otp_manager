import 'package:material_ui/material_ui.dart';

import '../controllers/digest_controller.dart';
import '../widgets/digest_summary_card.dart';
import '../widgets/notification_card.dart';

class DigestPage extends StatelessWidget {
  const DigestPage({super.key, required this.controller});

  final DigestController controller;

  @override
  Widget build(BuildContext context) {
    final digest = controller.todayDigest;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return RefreshIndicator(
      onRefresh: controller.refreshAll,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 88),
        children: [
          DigestSummaryCard(digest: digest),
          if (digest.groupedByApp.isEmpty && controller.promoItems.isEmpty)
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
                    'No notifications captured yet',
                    style: textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Tap "Test Filter" below or grant notification access to see your daily digest.',
                    textAlign: TextAlign.center,
                    style: textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          if (digest.groupedByApp.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Text(
                'Today\'s Important Summary',
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            for (final entry in digest.groupedByApp.entries) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 2),
                child: Text(
                  '${entry.key} (${entry.value.length})',
                  style: textTheme.labelLarge?.copyWith(color: scheme.primary),
                ),
              ),
              for (final item in entry.value)
                NotificationCard(
                  item: item,
                  now: controller.now,
                  onCopy: item.extractedCode == null
                      ? null
                      : () => _copyWithFeedback(context, item.extractedCode!),
                  onClean: () => controller.cleanItem(item.id),
                  onDelete: () => controller.deleteItem(item.id),
                ),
            ],
          ],
          if (controller.promoItems.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Row(
                children: [
                  Text(
                    'Filtered Promo & Spam',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  if (digest.promoPendingCount > 0)
                    TextButton(
                      onPressed: controller.cleanAllPromos,
                      child: const Text('Clean All'),
                    ),
                ],
              ),
            ),
            for (final item in controller.promoItems.take(10))
              NotificationCard(
                item: item,
                now: controller.now,
                onClean: () => controller.cleanItem(item.id),
                onDelete: () => controller.deleteItem(item.id),
              ),
          ],
        ],
      ),
    );
  }

  void _copyWithFeedback(BuildContext context, String code) {
    controller.copyCode(code);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Copied $code to clipboard')),
    );
  }
}
