import 'package:flutter_basic/core/utils/date_time_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses backend dates as local time', () {
    final date = parseServerDate('2026-07-18T10:30:00Z');

    expect(date, DateTime(2026, 7, 18, 10, 30));
    expect(date!.isUtc, isFalse);
  });

  test('formats relative time', () {
    final now = DateTime(2026, 7, 18, 12);

    expect(formatTimeAgo(null, now: now), 'Recently');
    expect(
      formatTimeAgo(now.subtract(const Duration(seconds: 30)), now: now),
      'Just now',
    );
    expect(
      formatTimeAgo(now.subtract(const Duration(minutes: 5)), now: now),
      '5m',
    );
    expect(
      formatTimeAgo(now.subtract(const Duration(hours: 2)), now: now),
      '2h',
    );
    expect(
      formatTimeAgo(now.subtract(const Duration(days: 8)), now: now),
      '1w',
    );
  });

  test('sorts newer dates first and uses the id as a fallback', () {
    final older = DateTime(2026, 7, 19);
    final newer = DateTime(2026, 7, 20);

    expect(
      compareNewestFirst(
        firstDate: newer,
        secondDate: older,
        firstId: 1,
        secondId: 2,
      ),
      isNegative,
    );
    expect(
      compareNewestFirst(
        firstDate: null,
        secondDate: null,
        firstId: 2,
        secondId: 1,
      ),
      isNegative,
    );
  });
}
