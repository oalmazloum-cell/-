const _weekdays = [
  'الإثنين',
  'الثلاثاء',
  'الأربعاء',
  'الخميس',
  'الجمعة',
  'السبت',
  'الأحد',
];

/// Time like `10:24 ص` / `7:45 م`.
String formatTime(DateTime t) {
  final hour12 = t.hour % 12 == 0 ? 12 : t.hour % 12;
  final minute = t.minute.toString().padLeft(2, '0');
  return '$hour12:$minute ${t.hour < 12 ? 'ص' : 'م'}';
}

/// Date like `3/12/2026`.
String formatDate(DateTime t) => '${t.day}/${t.month}/${t.year}';

/// Human-friendly label: `اليوم · 10:24 ص`, `أمس · …`, weekday within a
/// week, otherwise the date.
String formatRelative(DateTime t, {DateTime? now}) {
  final current = now ?? DateTime.now();
  final today = DateTime(current.year, current.month, current.day);
  final day = DateTime(t.year, t.month, t.day);
  final diff = today.difference(day).inDays;
  final String dayLabel;
  if (diff == 0) {
    dayLabel = 'اليوم';
  } else if (diff == 1) {
    dayLabel = 'أمس';
  } else if (diff > 1 && diff < 7) {
    dayLabel = _weekdays[t.weekday - 1];
  } else {
    dayLabel = formatDate(t);
  }
  return '$dayLabel · ${formatTime(t)}';
}
