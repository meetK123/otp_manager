import 'package:material_ui/material_ui.dart';

import '../../core/utils/date_formatter.dart';
import '../../domain/entities/notification_item.dart';

class NotificationCard extends StatelessWidget {
  const NotificationCard({
    super.key,
    required this.item,
    required this.now,
    this.onCopy,
    this.onClean,
    this.onDelete,
  });

  final NotificationItem item;
  final DateTime now;
  final VoidCallback? onCopy;
  final VoidCallback? onClean;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isExpired = item.isExpiredAt(now);

    return Card.filled(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      color: item.isCleaned
          ? scheme.surfaceContainerLow
          : scheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _CategoryChip(category: item.category, isCleaned: item.isCleaned),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    item.carrierName ?? item.appName,
                    style: textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  DateFormatter.formatTime(item.timestamp),
                  style: textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (item.title.isNotEmpty)
              Text(
                item.title,
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            if (item.body.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                item.body,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
            if (item.extractedCode != null) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isExpired
                          ? scheme.errorContainer
                          : scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      item.extractedCode!,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                        color: isExpired
                            ? scheme.onErrorContainer
                            : scheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  if (item.expiresAt != null)
                    Text(
                      DateFormatter.formatCountdown(item.expiresAt, now),
                      style: textTheme.labelMedium?.copyWith(
                        color: isExpired ? scheme.error : scheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  const Spacer(),
                  if (onCopy != null)
                    IconButton.filledTonal(
                      onPressed: onCopy,
                      icon: const Icon(Icons.copy_rounded, size: 18),
                      tooltip: 'Copy',
                    ),
                  if (onClean != null && !item.isCleaned)
                    IconButton(
                      onPressed: onClean,
                      icon: const Icon(Icons.cleaning_services_outlined, size: 18),
                      tooltip: 'Clean',
                    ),
                  if (onDelete != null)
                    IconButton(
                      onPressed: onDelete,
                      icon: const Icon(Icons.delete_outline, size: 20),
                      tooltip: 'Delete',
                    ),
                ],
              ),
            ] else if (onClean != null || onDelete != null) ...[
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (onClean != null && !item.isCleaned)
                    TextButton.icon(
                      onPressed: onClean,
                      icon: const Icon(Icons.cleaning_services_outlined, size: 18),
                      label: const Text('Clean'),
                    ),
                  if (onDelete != null)
                    IconButton(
                      onPressed: onDelete,
                      icon: const Icon(Icons.delete_outline, size: 20),
                      tooltip: 'Remove',
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({required this.category, required this.isCleaned});

  final NotificationCategory category;
  final bool isCleaned;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (bg, fg) = switch (category) {
      NotificationCategory.otp => (scheme.primaryContainer, scheme.onPrimaryContainer),
      NotificationCategory.finance => (scheme.tertiaryContainer, scheme.onTertiaryContainer),
      NotificationCategory.delivery => (scheme.secondaryContainer, scheme.onSecondaryContainer),
      NotificationCategory.promo => (scheme.errorContainer, scheme.onErrorContainer),
      NotificationCategory.important => (scheme.tertiaryContainer, scheme.onTertiaryContainer),
      NotificationCategory.other => (scheme.surfaceContainerHigh, scheme.onSurface),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        isCleaned ? '${category.label} · Cleaned' : category.label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: fg,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}
