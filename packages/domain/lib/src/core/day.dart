import 'package:equatable/equatable.dart';

/// A day someone chooses, such as a tasting date, without a time or time zone.
/// As a moment, midnight in Lisbon would be the day before in New York.
final class Day extends Equatable {
  const new(this.year, this.month, this.day);

  /// The day of [moment], as its own time zone sees it.
  factory of(DateTime moment) {
    return Day(moment.year, moment.month, moment.day);
  }

  /// Reads a day written as `2026-12-26`.
  factory parse(String text) => Day.of(DateTime.parse(text));

  final int year;
  final int month;
  final int day;

  bool isAfter(Day other) => toDateTime().isAfter(other.toDateTime());

  /// Midnight of this day, for calendars and for writing it in words.
  DateTime toDateTime() => DateTime(year, month, day);

  /// `2026-12-26`, as the server reads it.
  @override
  String toString() {
    final paddedMonth = month.toString().padLeft(2, '0');
    final paddedDay = day.toString().padLeft(2, '0');
    return '${year.toString().padLeft(4, '0')}-$paddedMonth-$paddedDay';
  }

  @override
  List<Object?> get props => [year, month, day];
}
