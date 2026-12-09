String formatRelativeDay(DateTime date, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  final yesterday = DateTime(now.year, now.month, now.day - 1);
  final dateOnly = DateTime(date.year, date.month, date.day);

  final timeString =
      '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';

  if (dateOnly == today) {
    return 'hoje, $timeString';
  } else if (dateOnly == yesterday) {
    return 'ontem, $timeString';
  } else {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month, $timeString';
  }
}
