import 'package:flutter_test/flutter_test.dart';
import 'package:gigconnect/core/format/kl_time.dart';
import 'package:gigconnect/core/format/money.dart';

void main() {
  test('money follows the brand rule: RM, no space, two decimals', () {
    expect(formatRm(9600), 'RM96.00');
    expect(formatRm(960), 'RM9.60');
    expect(formatRm(10560), 'RM105.60');
    expect(formatRm(5), 'RM0.05');
    expect(formatRm(124850), 'RM1,248.50');
  });

  test('a typed pay rate becomes sen', () {
    expect(parseRm('16'), 1600);
    expect(parseRm('16.5'), 1650);
    expect(parseRm(' RM 16.50 '), 1650);
    expect(parseRm('16.505'), isNull);
    expect(parseRm('sixteen'), isNull);
    expect(parseRm(''), isNull);
  });

  test('paid hours go in half-hour steps', () {
    expect(parseHours('6'), 360);
    expect(parseHours('6.5'), 390);
    expect(parseHours('6.25'), isNull);
    expect(parseHours('0'), isNull);
    expect(formatHours(360), '6');
    expect(formatHours(390), '6.5');
  });

  test('times are Kuala Lumpur times, whatever the phone is set to', () {
    // Sat 21 Nov 2026, 8:00am in Kuala Lumpur is midnight UTC.
    final start = KlTime.instant(2026, 11, 21, 8, 0);
    final end = KlTime.instant(2026, 11, 21, 14, 0);
    expect(start, DateTime.utc(2026, 11, 21, 0, 0));
    expect(KlTime.date(start), 'Sat, 21 Nov 2026');
    expect(KlTime.time(start), '8:00am');
    expect(KlTime.time(end), '2:00pm');
    expect(KlTime.shift(start, end), 'Sat 21 Nov, 8am–2pm');
    // 11:30pm UTC on Friday is already Saturday morning in Kuala Lumpur.
    expect(KlTime.date(DateTime.utc(2026, 11, 20, 23, 30)), 'Sat, 21 Nov 2026');
    expect(KlTime.time(DateTime.utc(2026, 11, 20, 23, 30)), '7:30am');
    expect(KlTime.clock(0, 5), '12:05am');
    expect(KlTime.clock(12, 0), '12:00pm');
  });
}
