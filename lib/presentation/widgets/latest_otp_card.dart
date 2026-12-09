import 'package:material_ui/material_ui.dart';

import '../../core/utils/date_formatter.dart';
import '../../domain/entities/notification_item.dart';

class LatestOtpCard extends StatelessWidget {
  const LatestOtpCard({
    super.key,
    required this.item,
    required this.now,
    required this.onCopy,
  });

  final NotificationItem item;
  final DateTime now;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final expired = item.isExpiredAt(now);

    return Card.filled(
      margin: const EdgeInsets.fromLTRB(16, 6, 16, 8),
      color: expired ? scheme.surfaceContainerHigh : scheme.tertiaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Latest OTP · ${item.appName}',
                    style: textTheme.labelMedium?.copyWith(
                      color: expired
                          ? scheme.onSurfaceVariant
                          : scheme.onTertiaryContainer,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.extractedCode ?? '',
                    style: textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                      color: expired
                          ? scheme.onSurface
                          : scheme.onTertiaryContainer,
                    ),
                  ),
                  if (item.expiresAt != null)
                    Text(
                      DateFormatter.formatCountdown(item.expiresAt, now),
                      style: textTheme.labelSmall?.copyWith(
                        color: expired ? scheme.error : scheme.onTertiaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
            ),
            FilledButton.icon(
              onPressed: onCopy,
              icon: const Icon(Icons.copy_rounded, size: 18),
              label: const Text('Copy'),
            ),
          ],
        ),
      ),
    );
  }
}
