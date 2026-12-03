import 'package:diet_exercise/core/day.dart';
import 'package:diet_exercise/data/database.dart';
import 'package:diet_exercise/logic/day_snapshot.dart';
import 'package:diet_exercise/logic/sessions_history.dart';
import 'package:diet_exercise/logic/weekly_review.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

Day d(int month, int day) => Day(month == 1 ? 2027 : 2026, month, day);

PlanDay pd(
  Day day, {
  bool scheduled = true,
  bool completed = false,
  bool? trained,
}) => PlanDay(
  day: day,
  scheduled: scheduled,
  completed: completed,
  trained: trained ?? completed,
);

void main() {
  group('streak', () {
    test(
      'counts completed scheduled days back from today, skipping rest days',
      () {
        final days = [
          pd(d(12, 1), completed: false),
          pd(d(12, 2), completed: true),
          pd(d(12, 3), scheduled: false),
          pd(d(12, 4), completed: true),
          pd(d(12, 5), completed: true),
        ];
        expect(currentStreak(days, d(12, 5)), 3);
      },
    );

    test(
      'an unfinished today does not break it; an unfinished yesterday does',
      () {
        final days = [
          pd(d(12, 3), completed: true),
          pd(d(12, 4), completed: true),
          pd(d(12, 5)),
        ];
        expect(currentStreak(days, d(12, 5)), 2);
        expect(currentStreak(days, d(12, 6)), 0);
        expect(currentStreak(const [], d(12, 5)), 0);
      },
    );
  });

  group('longest gap', () {
    test('the longest run of days with nothing logged', () {
      final days = [
        pd(d(12, 1), completed: true),
        pd(d(12, 2)),
        pd(d(12, 3), completed: true),
        pd(d(12, 4)),
        pd(d(12, 5), scheduled: false),
        pd(d(12, 6)),
        pd(d(12, 7), completed: true),
      ];
      final gap = longestGap(days)!;
      expect((gap.first, gap.last, gap.days), (d(12, 4), d(12, 6), 3));
    });

    test('a day off the plan with a session logged still closes a gap', () {
      final days = [
        pd(d(12, 1)),
        pd(d(12, 2), scheduled: false, trained: true),
        pd(d(12, 3)),
      ];
      expect(longestGap(days)!.days, 1);
    });

    test('none when every day trained', () {
      expect(longestGap([pd(d(12, 1), completed: true)]), isNull);
    });
  });

  group('personal bests', () {
    test('beats every earlier day; the first log is a baseline', () {
      final history = [
        ExerciseDay(d(12, 2), 'push-ups', [7, 6, 5]),
        ExerciseDay(d(12, 4), 'push-ups', [7, 7, 6]),
        ExerciseDay(d(12, 9), 'push-ups', [8, 7, 6]),
        ExerciseDay(d(12, 11), 'push-ups', [9, 8, 7]),
        ExerciseDay(d(12, 9), 'plank', [45]),
      ];
      final bests = personalBests(history, from: d(12, 7), to: d(12, 13));
      expect(bests, hasLength(1));
      expect(
        (bests.single.value, bests.single.previous, bests.single.day),
        (9, 7, d(12, 11)),
      );
      expect(personalBests(history, from: d(12, 1), to: d(12, 3)), isEmpty);
    });
  });

  test('missed days: scheduled, not logged, not asked yet, oldest first', () {
    final missed = unansweredMissedDays(
      from: d(12, 2),
      until: d(12, 8),
      isScheduled: (day) => plan.sessionIdFor(day) != null,
      logged: {d(12, 2), d(12, 4)},
      asked: {d(12, 3)},
    );
    expect(missed, [d(12, 5), d(12, 6), d(12, 7), d(12, 8)]);
  });

  test('weekly review', () {
    final at = DateTime.utc(2026, 12, 8);
    DaySnapshot day(
      Day date, {
      double? weight,
      double? waist,
      double protein = 0,
      int kcal = 0,
      bool food = true,
    }) => DaySnapshot(
      day: date,
      log: DayLog(
        date: date.key,
        weightKg: weight,
        waistCm: waist,
        updatedAt: at,
      ),
      food: food
          ? [
              FoodEntry(
                id: date.key,
                date: date.key,
                name: 'x',
                proteinG: protein,
                kcal: kcal,
                eatenAt: at,
                updatedAt: at,
              ),
            ]
          : const [],
      latestWeightKg: weight,
    );
    // Wed 2 – Tue 8 December: Wed A, Thu run, Fri B, Sat run, Sun walk, Mon A, Tue run.
    final week = [
      day(d(12, 2), weight: 71.0, waist: 96.5, protein: 125, kcal: 1700),
      day(d(12, 3), weight: 70.8, protein: 110, kcal: 1900),
      day(d(12, 4), protein: 120, kcal: 1800),
      day(d(12, 5), food: false),
      day(d(12, 6), weight: 70.4, protein: 100, kcal: 1750),
      day(d(12, 7), weight: 70.2, waist: 96.0, protein: 130, kcal: 1820),
      day(d(12, 8), protein: 115, kcal: 1600),
    ];
    final text = formatWeeklyReview(
      week: week,
      previousWeek: [day(d(11, 30), weight: 71.4)],
      exerciseHistory: [
        ExerciseDay(d(11, 30), 'push-up', [7]),
        ExerciseDay(d(12, 7), 'push-up', [8]),
      ],
      startWaistCm: 96.5,
      plan: plan,
      profile: profile,
      targets: targets,
      today: d(12, 9),
    );
    final lines = text.split('\n');
    expect(lines.first, 'WEEKLY REVIEW 2026-12-02 – 2026-12-08');
    expect(
      lines,
      contains(
        'Weight 7-day average 70.6 kg (previous 7 days 71.4 kg, -0.8 kg)',
      ),
    );
    expect(lines, contains('Waist 96.0 cm (WHtR 0.571) · start 96.5 cm'));
    expect(lines, contains('Sessions 0 of 7 completed'));
    expect(lines, contains('Protein average 117 g a day (6 days logged)'));
    expect(lines, contains('On target:'));
    expect(lines, contains('  Protein ≥ 120 g 3/7 (1 not logged)'));
    expect(lines, contains('  Calories ≤ 1,850 5/7 (1 not logged)'));
    expect(lines, contains('Personal bests: Push-ups 8 (was 7)'));
    // Nothing logged as a session all week, so no gap line.
    expect(lines.any((l) => l.startsWith('Longest gap')), isFalse);
  });
}
