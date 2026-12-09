class DateFormatter {
  static String formatTime(DateTime dt) {
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  static String formatRelativeDay(DateTime dt, DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(dt.year, dt.month, dt.day);
    final diff = today.difference(target).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}';
  }

  static String formatCountdown(DateTime? expiresAt, DateTime now) {
    if (expiresAt == null) return '';
    final diff = expiresAt.difference(now);
    if (diff.isNegative || diff.inSeconds == 0) return 'Expired';
    if (diff.inMinutes >= 1) {
      return '${diff.inMinutes}m ${diff.inSeconds % 60}s left';
    }
    return '${diff.inSeconds}s left';
  }
}
