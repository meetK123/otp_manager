import 'package:material_ui/material_ui.dart';

import '../../domain/entities/notification_item.dart';
import '../controllers/digest_controller.dart';
import '../widgets/notification_card.dart';

class DeliveriesPage extends StatelessWidget {
  const DeliveriesPage({super.key, required this.controller});

  final DigestController controller;

  @override
  Widget build(BuildContext context) {
    final deliveries = controller.deliveryItems;
    final grouped = <String, List<NotificationItem>>{};
    for (final item in deliveries) {
      final key = item.carrierName ?? item.appName;
      grouped.putIfAbsent(key, () => []).add(item);
    }

    if (deliveries.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.local_shipping_outlined,
                size: 48,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              const SizedBox(height: 12),
              Text(
                'No delivery alerts yet',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                'Tracking numbers and courier alerts will be organized here automatically.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.only(top: 8, bottom: 88),
      children: [
        for (final entry in grouped.entries) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Text(
              '${entry.key} (${entry.value.length})',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
          for (final item in entry.value)
            NotificationCard(
              item: item,
              now: controller.now,
              onCopy: item.extractedCode == null
                  ? null
                  : () {
                      controller.copyCode(item.extractedCode!);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Copied tracking ${item.extractedCode}',
                          ),
                        ),
                      );
                    },
              onDelete: () => controller.deleteItem(item.id),
            ),
        ],
      ],
    );
  }
}
