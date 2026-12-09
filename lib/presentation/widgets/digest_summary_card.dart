import 'package:material_ui/material_ui.dart';

import '../../domain/entities/daily_digest.dart';

class DigestSummaryCard extends StatelessWidget {
  const DigestSummaryCard({super.key, required this.digest});

  final DailyDigest digest;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card.filled(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Today\'s Digest',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: scheme.onPrimaryContainer,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _StatTile(
                  label: 'Important',
                  value: '${digest.importantItems.length}',
                  color: scheme.onPrimaryContainer,
                ),
                _StatTile(
                  label: 'Deliveries',
                  value: '${digest.deliveryItems.length}',
                  color: scheme.onPrimaryContainer,
                ),
                _StatTile(
                  label: 'Active OTPs',
                  value: '${digest.activeOtpCount}',
                  color: scheme.onPrimaryContainer,
                ),
                _StatTile(
                  label: 'Spam Cleaned',
                  value: '${digest.promoCleanedCount}',
                  color: scheme.onPrimaryContainer,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
          ),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: color.withValues(alpha: 0.85),
                ),
          ),
        ],
      ),
    );
  }
}
