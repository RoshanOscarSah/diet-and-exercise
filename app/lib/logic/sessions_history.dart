import '../core/day.dart';

/// One day of the plan, for streaks and gaps: was a session scheduled, and
/// was it completed?
class PlanDay {
  const PlanDay({
    required this.day,
    required this.scheduled,
    required this.completed,
    this.trained = false,
  });

  final Day day;
  final bool scheduled;

  /// The scheduled session was done in full.
  final bool completed;

  /// Any session was logged that day, scheduled or not.
  final bool trained;
}

/// Scheduled sessions completed in a row, counting back from [today].
///
/// Days with nothing scheduled are skipped, not counted. Today counts if it is
/// already done; if it isn't yet, the streak runs from yesterday, so an
/// unfinished morning doesn't break it. [days] can be in any order.
int currentStreak(Iterable<PlanDay> days, Day today) {
  final byDay = {for (final d in days) d.day: d};
  if (byDay.isEmpty) return 0;
  final first = byDay.keys.reduce((a, b) => a.isBefore(b) ? a : b);
  var streak = 0;
  for (var d = today; !d.isBefore(first); d = d.addDays(-1)) {
    final entry = byDay[d];
    if (entry == null || !entry.scheduled) continue;
    if (entry.completed) {
      streak++;
    } else if (d == today) {
      continue;
    } else {
      break;
    }
  }
  return streak;
}

/// The longest run of consecutive days in [days] with no session logged.
class Gap {
  const Gap(this.first, this.last);

  final Day first;
  final Day last;
  int get days => first.daysUntil(last) + 1;
}

Gap? longestGap(Iterable<PlanDay> days) {
  final sorted = [...days]..sort((a, b) => a.day.compareTo(b.day));
  Gap? best;
  Day? runStart;
  Day? runEnd;
  void close() {
    if (runStart != null) {
      final gap = Gap(runStart!, runEnd!);
      if (best == null || gap.days > best!.days) best = gap;
    }
    runStart = null;
    runEnd = null;
  }

  for (final d in sorted) {
    if (d.trained) {
      close();
    } else {
      if (runStart != null && runEnd!.addDays(1) != d.day) close();
      runStart ??= d.day;
      runEnd = d.day;
    }
  }
  close();
  return best;
}

/// A new best single round for an exercise.
class PersonalBest {
  const PersonalBest({
    required this.exerciseId,
    required this.value,
    required this.previous,
    required this.day,
  });

  final String exerciseId;
  final int value;

  /// The best before this one.
  final int previous;
  final Day day;
}

/// One exercise's values on one day.
class ExerciseDay {
  const ExerciseDay(this.day, this.exerciseId, this.values);

  final Day day;
  final String exerciseId;
  final List<int> values;
}

/// Personal bests set between [from] and [to] (both included): days where an
/// exercise's best single round beat every earlier day's. The first time an
/// exercise is logged sets a baseline, not a best.
List<PersonalBest> personalBests(
  Iterable<ExerciseDay> history, {
  required Day from,
  required Day to,
}) {
  final sorted = [...history]..sort((a, b) => a.day.compareTo(b.day));
  final best = <String, int>{};
  final found = <String, PersonalBest>{};
  for (final e in sorted) {
    if (e.values.isEmpty || e.day.isAfter(to)) continue;
    final top = e.values.reduce((a, b) => a > b ? a : b);
    final before = best[e.exerciseId];
    if (before != null && top > before && !e.day.isBefore(from)) {
      final earlier = found[e.exerciseId];
      found[e.exerciseId] = PersonalBest(
        exerciseId: e.exerciseId,
        value: top,
        previous: earlier?.previous ?? before,
        day: e.day,
      );
    }
    if (before == null || top > before) best[e.exerciseId] = top;
  }
  return found.values.toList();
}

/// Days from [from] to [until] (both included) whose scheduled session has no
/// entry and hasn't been asked about yet, oldest first.
List<Day> unansweredMissedDays({
  required Day from,
  required Day until,
  required bool Function(Day) isScheduled,
  required Set<Day> logged,
  required Set<Day> asked,
}) => [
  for (final d in daysBetween(from, until))
    if (isScheduled(d) && !logged.contains(d) && !asked.contains(d)) d,
];
