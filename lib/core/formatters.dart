/// Small formatting helpers. The demo is English only, so this avoids pulling
/// in `intl` for two strings.
String formatClockTime(DateTime time) =>
    '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

/// "Today, 14:30" for a due date on the same day, otherwise "31 Dec, 14:30".
String formatDueLabel(DateTime due, {DateTime? now}) {
  final DateTime reference = now ?? DateTime.now();
  final String clock = formatClockTime(due);
  final bool sameDay = due.year == reference.year &&
      due.month == reference.month &&
      due.day == reference.day;
  if (sameDay) {
    return 'Today, $clock';
  }
  const List<String> months = <String>[
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  return '${due.day} ${months[due.month - 1]}, $clock';
}
