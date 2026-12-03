import 'package:diet_exercise/core/day.dart';
import 'package:diet_exercise/logic/countdown.dart';
import 'package:diet_exercise/logic/health_day.dart';
import 'package:diet_exercise/logic/progress.dart';
import 'package:diet_exercise/logic/sessions_history.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('rollingAverage', () {
    test('averages the 7 days ending on each day and leaves gaps', () {
      final points = rollingAverage([
        ChartPoint(Day(2026, 12, 1), 80),
        ChartPoint(Day(2026, 12, 2), 82),
        ChartPoint(Day(2026, 12, 20), 78),
      ]);
      expect(points.first, ChartPoint(Day(2026, 12, 1), 80));
      expect(points[1], ChartPoint(Day(2026, 12, 2), 81));
      // 1 and 2 Dec fall out of the window on 8 and 9 Dec.
      expect(points.last, ChartPoint(Day(2026, 12, 20), 78));
      expect(points.map((p) => p.day), contains(Day(2026, 12, 8)));
      expect(points.map((p) => p.day), isNot(contains(Day(2026, 12, 9))));
      expect(points.map((p) => p.day), isNot(contains(Day(2026, 12, 19))));
    });

    test('runs on to "until" while the window still holds a value', () {
      final points = rollingAverage([
        ChartPoint(Day(2026, 12, 1), 80),
      ], until: Day(2026, 12, 4));
      expect(points, hasLength(4));
      expect(points.every((p) => p.value == 80), isTrue);
    });

    test('nothing measured, nothing drawn', () {
      expect(rollingAverage(const []), isEmpty);
    });
  });

  test('sessionsPerWeek counts scheduled, completed and trained days', () {
    final weeks = sessionsPerWeek([
      PlanDay(day: Day(2026, 11, 30), scheduled: true, completed: true),
      PlanDay(day: Day(2026, 12, 1), scheduled: true, completed: false),
      PlanDay(
        day: Day(2026, 12, 6),
        scheduled: false,
        completed: false,
        trained: true,
      ),
      PlanDay(day: Day(2026, 12, 7), scheduled: true, completed: true),
    ]);
    expect(weeks, hasLength(2));
    expect(weeks[0].monday, Day(2026, 11, 30));
    expect(weeks[0].completed, 1);
    expect(weeks[0].scheduled, 2);
    expect(weeks[0].trained, 1);
    expect(weeks[1].completed, 1);
  });

  test('bestsByExercise keeps the best round, its day and what it beat', () {
    final bests = bestsByExercise([
      ExerciseDay(Day(2026, 12, 4), 'push-up', const [10, 12, 9]),
      ExerciseDay(Day(2026, 12, 2), 'push-up', const [11]),
      ExerciseDay(Day(2026, 12, 6), 'push-up', const [12]),
      ExerciseDay(Day(2026, 12, 2), 'plank', const [45]),
      ExerciseDay(Day(2026, 12, 3), 'plank', const []),
    ]);
    expect(bests['push-up']!.value, 12);
    expect(bests['push-up']!.day, Day(2026, 12, 4)); // a tie isn't a new best
    expect(bests['push-up']!.previous, 11);
    expect(bests['plank']!.value, 45);
    expect(bests['plank']!.previous, isNull);
  });

  group('photosDue', () {
    final today = Day(2026, 12, 31);
    test('due with no photos, and 30 days after the last set', () {
      expect(photosDue(latestSet: null, today: today, everyDays: 30), isTrue);
      expect(
        photosDue(latestSet: Day(2026, 12, 1), today: today, everyDays: 30),
        isTrue,
      );
      expect(
        photosDue(latestSet: Day(2026, 12, 2), today: today, everyDays: 30),
        isFalse,
      );
    });
    test('a snooze until tomorrow wins until tomorrow', () {
      expect(
        photosDue(
          latestSet: null,
          today: today,
          everyDays: 30,
          snoozedUntil: Day(2027, 1, 1),
        ),
        isFalse,
      );
      expect(
        photosDue(
          latestSet: null,
          today: Day(2027, 1, 1),
          everyDays: 30,
          snoozedUntil: Day(2027, 1, 1),
        ),
        isTrue,
      );
    });
  });

  test('comparisonSet picks last month, else the set just before', () {
    final sets = [Day(2026, 10, 1), Day(2026, 11, 2), Day(2026, 11, 20)];
    expect(comparisonSet(sets, Day(2026, 12, 1)), Day(2026, 11, 2));
    expect(comparisonSet(sets, Day(2026, 11, 20)), Day(2026, 10, 1));
    expect(comparisonSet(sets, Day(2026, 11, 2)), Day(2026, 10, 1));
    expect(comparisonSet(sets, Day(2026, 10, 1)), isNull);
    expect(
      comparisonSet([Day(2026, 11, 28)], Day(2026, 12, 1)),
      Day(2026, 11, 28),
    );
  });

  group('Apple Health day', () {
    final day = Day(2026, 12, 3);
    test('the night runs from the first falling asleep to the last waking', () {
      final times = sleepTimes([
        (DateTime(2026, 12, 2, 23, 10), DateTime(2026, 12, 3, 2, 0)),
        (DateTime(2026, 12, 3, 2, 20), DateTime(2026, 12, 3, 6, 40)),
        // An afternoon nap is outside the window.
        (DateTime(2026, 12, 3, 15, 0), DateTime(2026, 12, 3, 15, 40)),
        // The night before last is outside it too.
        (DateTime(2026, 12, 1, 23, 0), DateTime(2026, 12, 2, 7, 0)),
      ], day);
      expect(times, (23 * 60 + 10, 6 * 60 + 40));
    });

    test('sleep running past the window is cut at its edge', () {
      expect(
        sleepTimes([
          (DateTime(2026, 12, 2, 17, 0), DateTime(2026, 12, 3, 15, 0)),
        ], day),
        (18 * 60, 14 * 60),
      );
    });

    test('no sleep recorded gives nothing', () {
      expect(sleepTimes(const [], day), isNull);
    });

    test('the morning weight is the earliest weighing', () {
      expect(
        morningWeight([
          (DateTime(2026, 12, 3, 20), 81.0),
          (DateTime(2026, 12, 3, 7), 80.2),
        ]),
        80.2,
      );
      expect(morningWeight(const []), isNull);
    });

    test('an empty day is empty', () {
      expect(const HealthDay().isEmpty, isTrue);
      expect(const HealthDay(steps: 1).isEmpty, isFalse);
    });
  });

  group('Countdown', () {
    final t0 = DateTime(2026, 12, 3, 7);
    test('counts against the clock and fires once at zero', () {
      final c = Countdown(const Duration(seconds: 60));
      expect(c.idle, isTrue);
      c.start(t0);
      expect(c.secondsLeft(t0), 60);
      expect(c.secondsLeft(t0.add(const Duration(milliseconds: 500))), 60);
      expect(c.secondsLeft(t0.add(const Duration(seconds: 59))), 1);
      expect(c.tick(t0.add(const Duration(seconds: 30))), isFalse);
      // A late tick (the phone was locked) still ends it, once.
      expect(c.tick(t0.add(const Duration(minutes: 5))), isTrue);
      expect(c.tick(t0.add(const Duration(minutes: 6))), isFalse);
      expect(c.over, isTrue);
      expect(c.secondsLeft(t0.add(const Duration(minutes: 6))), 0);
    });

    test('stop pauses, start carries on, reset goes back to the top', () {
      final c = Countdown(const Duration(seconds: 45));
      c.start(t0);
      c.stop(t0.add(const Duration(seconds: 15)));
      expect(c.paused, isTrue);
      expect(c.secondsLeft(t0.add(const Duration(hours: 1))), 30);
      c.start(t0.add(const Duration(seconds: 100)));
      expect(c.secondsLeft(t0.add(const Duration(seconds: 110))), 20);
      c.reset();
      expect(c.idle, isTrue);
      expect(c.secondsLeft(t0), 45);
    });

    test('starting again after time is up starts from the top', () {
      final c = Countdown(const Duration(seconds: 30));
      c.start(t0);
      c.tick(t0.add(const Duration(seconds: 31)));
      c.start(t0.add(const Duration(seconds: 40)));
      expect(c.over, isFalse);
      expect(c.secondsLeft(t0.add(const Duration(seconds: 40))), 30);
    });

    test('clock text', () {
      expect(clockText(60), '1:00');
      expect(clockText(45), '0:45');
      expect(clockText(5), '0:05');
    });
  });
}
