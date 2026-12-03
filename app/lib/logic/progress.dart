import '../core/day.dart';
import 'sessions_history.dart';

/// One point on a progress chart.
class ChartPoint {
  const ChartPoint(this.day, this.value);

  final Day day;
  final double value;

  @override
  bool operator ==(Object other) =>
      other is ChartPoint && other.day == day && other.value == value;

  @override
  int get hashCode => Object.hash(day, value);

  @override
  String toString() => 'ChartPoint(${day.key}, $value)';
}

/// The trailing [window]-day average of [measurements], one point per day
/// from the first measurement to [until] (or the last measurement).
///
/// Each point averages the measurements in the [window] days ending on that
/// day. Days whose window holds no measurement get no point, so a long break
/// shows as a gap rather than a made-up line. Daily weight is noise; this is
/// what the chart draws instead.
List<ChartPoint> rollingAverage(
  Iterable<ChartPoint> measurements, {
  int window = 7,
  Day? until,
}) {
  final byDay = <Day, double>{for (final m in measurements) m.day: m.value};
  if (byDay.isEmpty) return const [];
  final days = byDay.keys.toList()..sort();
  final last = until != null && until.isAfter(days.last) ? until : days.last;
  final points = <ChartPoint>[];
  for (var d = days.first; !d.isAfter(last); d = d.addDays(1)) {
    var sum = 0.0;
    var n = 0;
    for (var back = 0; back < window; back++) {
      final v = byDay[d.addDays(-back)];
      if (v != null) {
        sum += v;
        n++;
      }
    }
    if (n > 0) points.add(ChartPoint(d, sum / n));
  }
  return points;
}

/// Sessions in one Monday-to-Sunday week.
class WeekCount {
  const WeekCount({
    required this.monday,
    required this.completed,
    required this.scheduled,
    required this.trained,
  });

  final Day monday;

  /// Scheduled sessions done in full.
  final int completed;
  final int scheduled;

  /// Days with any session logged, scheduled or not.
  final int trained;
}

/// Sessions per week, oldest week first, for every week [days] touches.
List<WeekCount> sessionsPerWeek(Iterable<PlanDay> days) {
  final weeks = <Day, List<PlanDay>>{};
  for (final d in days) {
    (weeks[d.day.monday] ??= []).add(d);
  }
  final mondays = weeks.keys.toList()..sort();
  return [
    for (final m in mondays)
      WeekCount(
        monday: m,
        completed: weeks[m]!.where((d) => d.scheduled && d.completed).length,
        scheduled: weeks[m]!.where((d) => d.scheduled).length,
        trained: weeks[m]!.where((d) => d.trained).length,
      ),
  ];
}

/// The best single round ever logged for one exercise.
class ExerciseBest {
  const ExerciseBest({
    required this.exerciseId,
    required this.value,
    required this.day,
    this.previous,
  });

  final String exerciseId;
  final int value;

  /// When it was first reached.
  final Day day;

  /// The best before [day], or null if [day] was the first time logged.
  final int? previous;
}

/// Every exercise's best single round in [history], with the day it was set
/// and what it beat.
Map<String, ExerciseBest> bestsByExercise(Iterable<ExerciseDay> history) {
  final sorted = [...history]..sort((a, b) => a.day.compareTo(b.day));
  final bests = <String, ExerciseBest>{};
  for (final e in sorted) {
    if (e.values.isEmpty) continue;
    final top = e.values.reduce((a, b) => a > b ? a : b);
    final before = bests[e.exerciseId];
    if (before == null || top > before.value) {
      bests[e.exerciseId] = ExerciseBest(
        exerciseId: e.exerciseId,
        value: top,
        day: e.day,
        previous: before?.value,
      );
    }
  }
  return bests;
}

/// Whether progress photos are due: none taken yet, or the latest set is
/// [everyDays] or more days old. A snooze until a later day wins.
bool photosDue({
  required Day? latestSet,
  required Day today,
  required int everyDays,
  Day? snoozedUntil,
}) {
  if (snoozedUntil != null && today.isBefore(snoozedUntil)) return false;
  if (latestSet == null) return true;
  return latestSet.daysUntil(today) >= everyDays;
}

/// The set to compare [current] against: the latest set at least
/// [minDaysApart] days before it ("last month"), else the one just before it.
Day? comparisonSet(List<Day> sets, Day current, {int minDaysApart = 25}) {
  final earlier = [
    for (final d in sets)
      if (d.isBefore(current)) d,
  ]..sort();
  if (earlier.isEmpty) return null;
  for (final d in earlier.reversed) {
    if (d.daysUntil(current) >= minDaysApart) return d;
  }
  return earlier.last;
}
