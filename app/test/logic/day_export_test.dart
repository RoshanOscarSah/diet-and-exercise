import 'package:diet_exercise/core/clock.dart';
import 'package:diet_exercise/core/day.dart';
import 'package:diet_exercise/data/database.dart';
import 'package:diet_exercise/data/repositories/log_repository.dart';
import 'package:diet_exercise/logic/day_export.dart';
import 'package:diet_exercise/logic/food_line.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

/// The example from the spec, character for character.
const specExample = '''CHECK-IN 2026-12-04
Weight 70.4 kg · Waist 96.0 cm (WHtR 0.571)
Sleep 23:00–06:30 (7.5 h)
Session: Strength B — 3 rounds
  Reverse lunge 12/12/12
  One-arm row 12/12/12
  Romanian deadlift 15/15/15
  Side plank 30/30/30 s
  Concentration curl 12/12/10
Effort: lunge right · row easy · RDL right · side plank failure · curl right
Protein 118 g · Calories 1,790 (target 120 / 1,800)
Deficit ~430 kcal
Half rice ✓ · Fried ✗ · Ate out ✗
Steps 9,120 · Exercise 74 min · Move 640 kcal
Food: scoop+banana; green tea+chana; veg khana half rice+2 eggs; fruit+tea;
  2 eggs; chicken khana half rice
Missed: Tue run — skipped, travel
Notes: knee felt fine''';

const foods = [
  'scoop+banana',
  'green tea+chana',
  'veg khana half rice+2 eggs',
  'fruit+tea',
  '2 eggs',
  'chicken khana half rice',
];

void main() {
  test('formats the spec example exactly', () {
    final export = DayExport(
      day: Day(2026, 12, 4),
      weightKg: 70.4,
      waistCm: 96,
      heightCm: 168,
      bedMinute: 23 * 60,
      wakeMinute: 6 * 60 + 30,
      session: const SessionExport(
        title: 'Strength B',
        isCircuit: true,
        rounds: 3,
        exercises: [
          ExerciseExport(
            name: 'Reverse lunge',
            short: 'lunge',
            values: [12, 12, 12],
            timed: false,
            effort: Effort.right,
          ),
          ExerciseExport(
            name: 'One-arm row',
            short: 'row',
            values: [12, 12, 12],
            timed: false,
            effort: Effort.easy,
          ),
          ExerciseExport(
            name: 'Romanian deadlift',
            short: 'RDL',
            values: [15, 15, 15],
            timed: false,
            effort: Effort.right,
          ),
          ExerciseExport(
            name: 'Side plank',
            short: 'side plank',
            values: [30, 30, 30],
            timed: true,
            effort: Effort.failure,
          ),
          ExerciseExport(
            name: 'Concentration curl',
            short: 'curl',
            values: [12, 12, 10],
            timed: false,
            effort: Effort.right,
          ),
        ],
      ),
      proteinG: 118,
      kcal: 1790,
      proteinTarget: 120,
      kcalTarget: 1800,
      deficitKcal: 431,
      halfRice: true,
      fried: false,
      ateOut: false,
      steps: 9120,
      exerciseMinutes: 74,
      moveKcal: 640,
      foodSegments: foods,
      missed: const ['Tue run — skipped, travel'],
      note: 'knee felt fine',
    );
    expect(export.format(), specExample);
  });

  test('leaves out every line with no data', () {
    final export = DayExport(
      day: Day(2026, 12, 4),
      proteinTarget: 120,
      kcalTarget: 1800,
    );
    expect(export.format(), 'CHECK-IN 2026-12-04');

    final some = DayExport(
      day: Day(2026, 12, 4),
      weightKg: 70.4,
      fried: true,
      proteinTarget: 120,
      kcalTarget: 1800,
      note: '  ',
    );
    expect(some.format(), 'CHECK-IN 2026-12-04\nWeight 70.4 kg\nFried ✓');
  });

  test('a run prints only once marked done', () {
    expect(
      const SessionExport(title: 'Run block', isCircuit: false).lines(),
      isEmpty,
    );
    expect(
      const SessionExport(
        title: 'Run block',
        isCircuit: false,
        done: true,
      ).lines(),
      ['Session: Run block — done'],
    );
  });

  test('a note over several lines stays on one', () {
    final export = DayExport(
      day: Day(2026, 12, 4),
      proteinTarget: 120,
      kcalTarget: 1800,
      note: 'knee fine\nslept badly',
    );
    expect(export.format().split('\n').last, 'Notes: knee fine; slept badly');
  });

  group('Food line', () {
    test('wraps at 80 characters, only between segments', () {
      final lines = wrapSegments('Food: ', foods);
      expect(lines, [
        'Food: scoop+banana; green tea+chana; veg khana half rice+2 eggs; fruit+tea;',
        '  2 eggs; chicken khana half rice',
      ]);
      expect(lines.every((l) => l.length <= 80), isTrue);
    });

    test('a segment longer than a line keeps a line to itself', () {
      final long = 'x' * 90;
      expect(wrapSegments('Food: ', ['a', long, 'b']), [
        'Food: a;',
        '  $long;',
        '  b',
      ]);
    });

    test('groups chip taps within 30 minutes into one meal; typed food is '
        'always an item of its own', () {
      FoodEntry entry(
        String name,
        int hour,
        int minute, {
        bool typed = false,
      }) => FoodEntry(
        id: name,
        date: '2026-12-04',
        foodItemId: typed ? null : 'chip-$name',
        name: name,
        proteinG: typed ? null : 1,
        kcal: typed ? null : 1,
        eatenAt: DateTime(2026, 12, 4, hour, minute),
        updatedAt: DateTime(2026, 12, 4),
      );
      final segments = foodSegments([
        entry('banana', 7, 20),
        entry('scoop', 7, 0),
        entry('chana', 10, 0),
        entry('dal bhat', 10, 10, typed: true),
        entry('tea', 10, 20),
        entry('fruit', 11, 1),
        entry('momo, 6 pieces; lassi', 21, 0, typed: true),
      ]);
      expect(segments, [
        'scoop+banana',
        'chana',
        'dal bhat',
        'tea',
        'fruit',
        'momo, 6 pieces; lassi',
      ]);
    });

    test('typed food is stored on one line', () {
      expect(
        typedFoodName('  momo, 6 pieces \n\n lassi '),
        'momo, 6 pieces; lassi',
      );
      expect(typedFoodName(' \n '), '');
    });
  });

  test('builds the spec example from the database', () async {
    final db = memoryDb();
    addTearDown(db.close);
    final day = Day(2026, 12, 4);
    final logs = LogRepository(db, clock: FixedClock(DateTime(2026, 12, 4, 7)));

    await logs.updateDay(
      day,
      const DayLogsCompanion(
        weightKg: Value(70.4),
        waistCm: Value(96),
        bedMinute: Value(23 * 60),
        wakeMinute: Value(6 * 60 + 30),
        moveKcal: Value(640),
        halfRice: Value(true),
        fried: Value(false),
        ateOut: Value(false),
        note: Value('knee felt fine'),
      ),
    );

    final session = plan.sessionFor(day)!;
    expect(session.id, 'strength-b');
    const reps = {
      'reverse-lunge': [12, 12, 12],
      'one-arm-row': [12, 12, 12],
      'romanian-deadlift': [15, 15, 15],
      'side-plank': [30, 30, 30],
      'concentration-curl': [12, 12, 10],
    };
    const efforts = {
      'reverse-lunge': Effort.right,
      'one-arm-row': Effort.easy,
      'romanian-deadlift': Effort.right,
      'side-plank': Effort.failure,
      'concentration-curl': Effort.right,
    };
    for (final e in reps.entries) {
      for (var round = 0; round < 3; round++) {
        await logs.setReps(day, session.id, e.key, round, e.value[round]);
      }
      await logs.setEffort(day, session.id, e.key, efforts[e.key]);
    }

    // Chosen so the totals are the example's: 118 g and 1,790 kcal.
    final eaten = [
      ('scoop', 25.0, 120, 7, 0),
      ('banana', 1.0, 105, 7, 5),
      ('green tea', 0.0, 0, 10, 0),
      ('chana', 8.0, 160, 10, 10),
      ('veg khana half rice', 18.0, 480, 13, 0),
      ('2 eggs', 12.0, 140, 13, 10),
      ('fruit', 1.0, 80, 16, 0),
      ('tea', 2.0, 60, 16, 5),
      ('2 eggs', 12.0, 140, 18, 0),
      ('chicken khana half rice', 39.0, 505, 20, 0),
    ];
    var n = 0;
    for (final (name, protein, kcal, h, m) in eaten) {
      await db
          .into(db.foodEntries)
          .insert(
            FoodEntriesCompanion.insert(
              id: 'e$n',
              date: day.key,
              foodItemId: Value('chip-${n++}'),
              name: name,
              proteinG: Value(protein),
              kcal: Value(kcal),
              eatenAt: DateTime(2026, 12, 4, h, m).toUtc(),
              updatedAt: DateTime.utc(2026, 12, 4),
            ),
          );
    }

    // Asked about on the morning of the 4th, so it travels with that day.
    await logs.answerMissed(
      day: Day(2026, 12, 1),
      sessionId: 'run',
      kind: MissedKind.skipped,
      reason: MissedReason.travel,
    );

    // 0.95 makes the example's "~430" with a 30-year-old; the maths is tested
    // on its own below.
    final text = buildDayExport(
      snapshot: await logs.snapshot(day),
      plan: plan,
      profile: profile.copyWith(activeEnergyFactor: () => 0.95),
      targets: targets,
    ).format();

    // Steps and Exercise minutes arrive with HealthKit (phase 3).
    expect(
      text,
      specExample.replaceFirst('Steps 9,120 · Exercise 74 min · ', ''),
    );
  });
}
