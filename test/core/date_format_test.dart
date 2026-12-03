import 'package:flutter_test/flutter_test.dart';
import 'package:hisabi/core/utils/date_format.dart';

void main() {
  final now = DateTime(2026, 12, 3, 18); // Thursday

  test('formats time in 12-hour Arabic style', () {
    expect(formatTime(DateTime(2026, 1, 1, 10, 4)), '10:04 ص');
    expect(formatTime(DateTime(2026, 1, 1, 19, 45)), '7:45 م');
    expect(formatTime(DateTime(2026, 1, 1, 0, 5)), '12:05 ص');
    expect(formatTime(DateTime(2026, 1, 1, 12, 0)), '12:00 م');
  });

  test('relative day labels', () {
    expect(
      formatRelative(DateTime(2026, 12, 3, 9), now: now),
      'اليوم · 9:00 ص',
    );
    expect(formatRelative(DateTime(2026, 12, 2, 13), now: now), 'أمس · 1:00 م');
    expect(
      formatRelative(DateTime(2026, 11, 30, 8), now: now),
      'الإثنين · 8:00 ص',
    );
    expect(
      formatRelative(DateTime(2026, 11, 20, 8), now: now),
      '20/11/2026 · 8:00 ص',
    );
  });
}
