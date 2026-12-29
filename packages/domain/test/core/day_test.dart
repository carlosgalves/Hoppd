import 'package:domain/core.dart';
import 'package:test/test.dart';

void main() {
  test('a day is the one on the device, without its time', () {
    expect(Day.of(DateTime(2026, 12, 26, 23, 59)), const Day(2026, 12, 26));
  });

  test('days are compared by year, month and day', () {
    const day = Day(2026, 12, 26);
    expect(const Day(2026, 12, 27).isAfter(day), isTrue);
    expect(const Day(2027, 1, 1).isAfter(day), isTrue);
    expect(day.isAfter(day), isFalse);
    expect(const Day(2026, 11, 30).isAfter(day), isFalse);
  });

  test('a day is written and read as 2026-03-04', () {
    expect(const Day(2026, 3, 4).toString(), '2026-03-04');
    expect(Day.parse('2026-03-04'), const Day(2026, 3, 4));
  });
}
