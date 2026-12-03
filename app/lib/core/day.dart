import 'package:flutter/foundation.dart';

/// A calendar date with no time of day, such as 2026-12-04.
///
/// Every record in the logbook belongs to a [Day]. Arithmetic runs on UTC
/// midnights, so adding days never lands on 23:00 or 01:00 because of a
/// daylight-saving change.
@immutable
class Day implements Comparable<Day> {
  // Not const: the constructor checks the date is real.
  // ignore: prefer_const_constructors_in_immutables
  Day(int year, int month, int day) : _utc = DateTime.utc(year, month, day) {
    if (_utc.year != year || _utc.month != month || _utc.day != day) {
      throw ArgumentError('Not a real date: $year-$month-$day');
    }
  }

  const Day._(this._utc);

  /// The local calendar date of [moment].
  factory Day.of(DateTime moment) {
    final local = moment.toLocal();
    return Day(local.year, local.month, local.day);
  }

  /// Parses `YYYY-MM-DD`. Throws [FormatException] on anything else.
  factory Day.parse(String key) {
    final match = _pattern.firstMatch(key);
    if (match == null) throw FormatException('Not a date (YYYY-MM-DD)', key);
    try {
      return Day(
        int.parse(match.group(1)!),
        int.parse(match.group(2)!),
        int.parse(match.group(3)!),
      );
    } on ArgumentError {
      throw FormatException('Not a real date', key);
    }
  }

  /// Parses `YYYY-MM-DD`, or returns null.
  static Day? tryParse(String? key) {
    if (key == null) return null;
    try {
      return Day.parse(key);
    } on FormatException {
      return null;
    }
  }

  static final RegExp _pattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

  final DateTime _utc;

  int get year => _utc.year;
  int get month => _utc.month;
  int get day => _utc.day;

  /// 1 = Monday … 7 = Sunday, as in [DateTime.weekday].
  int get weekday => _utc.weekday;

  Day addDays(int days) => Day._(_utc.add(Duration(days: days)));

  /// Whole days from this date to [other]; negative when [other] is earlier.
  int daysUntil(Day other) => other._utc.difference(_utc).inDays;

  /// The Monday of this date's Monday-to-Sunday week.
  Day get monday => addDays(-(weekday - 1));

  bool isBefore(Day other) => compareTo(other) < 0;
  bool isAfter(Day other) => compareTo(other) > 0;

  /// `YYYY-MM-DD`, the form used in the database and in exports.
  String get key =>
      '${year.toString().padLeft(4, '0')}-${_two(month)}-${_two(day)}';

  /// Local midnight at the start of this date.
  DateTime get startLocal => DateTime(year, month, day);

  static String _two(int n) => n.toString().padLeft(2, '0');

  @override
  int compareTo(Day other) => _utc.compareTo(other._utc);

  @override
  bool operator ==(Object other) => other is Day && other._utc == _utc;

  @override
  int get hashCode => _utc.hashCode;

  @override
  String toString() => key;
}

/// Days from [first] to [last], both included. Empty when [last] is earlier.
Iterable<Day> daysBetween(Day first, Day last) sync* {
  for (var d = first; !d.isAfter(last); d = d.addDays(1)) {
    yield d;
  }
}

const weekdayShort = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const weekdayLong = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];
const monthLong = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];
const monthShort = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// "Thursday 3 December"
String longDate(Day d) =>
    '${weekdayLong[d.weekday - 1]} ${d.day} ${monthLong[d.month - 1]}';

/// "3 Dec 2026"
String shortDate(Day d) => '${d.day} ${monthShort[d.month - 1]} ${d.year}';
