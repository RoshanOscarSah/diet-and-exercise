import '../core/day.dart';

/// What Apple Health has for one day. Every field may be missing.
class HealthDay {
  const HealthDay({
    this.steps,
    this.exerciseMinutes,
    this.moveKcal,
    this.weightKg,
    this.bedMinute,
    this.wakeMinute,
  });

  final int? steps;
  final int? exerciseMinutes;

  /// Active energy: the Watch's Move ring.
  final int? moveKcal;

  /// The day's first weighing, the morning weight.
  final double? weightKg;

  /// The night before the day, as minutes after midnight.
  final int? bedMinute;
  final int? wakeMinute;

  bool get isEmpty =>
      steps == null &&
      exerciseMinutes == null &&
      moveKcal == null &&
      weightKg == null &&
      bedMinute == null &&
      wakeMinute == null;
}

/// The window a day's night of sleep is read from: 6 PM the evening before
/// to 2 PM on the day, so an afternoon nap doesn't count as the night.
(DateTime, DateTime) nightWindow(Day day) => (
  day.addDays(-1).startLocal.add(const Duration(hours: 18)),
  day.startLocal.add(const Duration(hours: 14)),
);

/// Bed and wake time from the asleep intervals Health recorded in the
/// night's window: the first falling asleep and the last waking. Returns
/// null when there is nothing to go on.
(int, int)? sleepTimes(Iterable<(DateTime, DateTime)> asleep, Day day) {
  final (from, to) = nightWindow(day);
  DateTime? first;
  DateTime? last;
  for (final (start, end) in asleep) {
    final s = start.toLocal();
    final e = end.toLocal();
    if (!e.isAfter(from) || !s.isBefore(to) || !e.isAfter(s)) continue;
    final clampedStart = s.isBefore(from) ? from : s;
    final clampedEnd = e.isAfter(to) ? to : e;
    if (first == null || clampedStart.isBefore(first)) first = clampedStart;
    if (last == null || clampedEnd.isAfter(last)) last = clampedEnd;
  }
  if (first == null || last == null) return null;
  return (first.hour * 60 + first.minute, last.hour * 60 + last.minute);
}

/// The morning weight: the earliest weighing of the day.
double? morningWeight(Iterable<(DateTime, double)> weighings) {
  (DateTime, double)? first;
  for (final w in weighings) {
    if (first == null || w.$1.isBefore(first.$1)) first = w;
  }
  return first?.$2;
}
