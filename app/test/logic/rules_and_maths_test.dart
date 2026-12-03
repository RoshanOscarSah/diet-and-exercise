import 'package:diet_exercise/core/day.dart';
import 'package:diet_exercise/data/database.dart';
import 'package:diet_exercise/logic/body.dart';
import 'package:diet_exercise/logic/day_snapshot.dart';
import 'package:diet_exercise/logic/energy.dart';
import 'package:diet_exercise/logic/profile.dart';
import 'package:diet_exercise/logic/rules.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

final friday = Day(2026, 12, 4); // Strength B
final now = DateTime.utc(2026, 12, 4);

DayLog log({
  double? weight,
  int? bed,
  int? wake,
  int? move,
  bool? halfRice,
  bool? fried,
  bool? ateOut,
}) => DayLog(
  date: friday.key,
  weightKg: weight,
  bedMinute: bed,
  wakeMinute: wake,
  moveKcal: move,
  halfRice: halfRice,
  fried: fried,
  ateOut: ateOut,
  updatedAt: now,
);

FoodEntry food(double protein, int kcal) => FoodEntry(
  id: '$protein-$kcal',
  date: friday.key,
  name: 'x',
  proteinG: protein,
  kcal: kcal,
  eatenAt: now,
  updatedAt: now,
);

RuleResult rule(RuleId id, DaySnapshot s, {Day? today}) => checkRules(
  snapshot: s,
  scheduled: plan.sessionFor(s.day),
  profile: profile,
  targets: targets,
  today: today ?? friday.addDays(1),
).firstWhere((r) => r.id == id);

void main() {
  group('energy', () {
    test('Mifflin–St Jeor: 71 kg, 168 cm, 30, male is 1,615 kcal', () {
      expect(
        restingKcal(weightKg: 71, heightCm: 168, age: 30, sex: Sex.male),
        1615,
      );
      expect(
        restingKcal(weightKg: 71, heightCm: 168, age: 30, sex: Sex.female),
        1449,
      );
    });

    test('deficit counts only the factor of Move', () {
      // 1,615 + 640 × 0.75 − 1,790 = 305
      expect(
        deficitKcal(
          restingKcal: 1615,
          moveKcal: 640,
          activeFactor: 0.75,
          intakeKcal: 1790,
        ),
        305,
      );
      expect(
        deficitKcal(
          restingKcal: 1615,
          moveKcal: 0,
          activeFactor: 0.75,
          intakeKcal: 2000,
        ),
        -385,
      );
      expect(roundToTen(305), 310);
      expect(roundToTen(304.9), 300);
      expect(roundToTen(-385), -390); // halves round away from zero
    });

    test('deficitFor uses the profile factor over targets.json, and needs Move, food and a weight', () {
      final s = DaySnapshot(
        day: friday,
        log: log(move: 640),
        food: [food(100, 1790)],
        latestWeightKg: 71,
      );
      expect(deficitFor(s, profile, targets), closeTo(305, 0.001));
      expect(
        deficitFor(s, profile.copyWith(activeEnergyFactor: () => 0.5), targets),
        closeTo(145, 0.001),
      );
      expect(
        deficitFor(
          DaySnapshot(day: friday, log: log(move: 640), latestWeightKg: 71),
          profile,
          targets,
        ),
        isNull,
      );
      expect(
        deficitFor(
          DaySnapshot(day: friday, food: [food(1, 1)], latestWeightKg: 71),
          profile,
          targets,
        ),
        isNull,
      );
      expect(
        deficitFor(
          DaySnapshot(day: friday, log: log(move: 1), food: [food(1, 1)]),
          profile,
          targets,
        ),
        isNull,
      );
    });
  });

  group('body', () {
    test('waist ÷ height and the bands', () {
      expect(whtrText(waistToHeight(96, 168)), '0.571');
      final bands = targets.waistToHeightBands;
      expect([for (final b in bands) b.ratio], [0.58, 0.50, 0.45]);
      final at96 = waistStanding(waistToHeight(96, 168), bands);
      expect(at96.passed?.ratio, 0.58);
      expect(at96.next?.ratio, 0.50);
      expect(waistStanding(0.60, bands).passed, isNull);
      expect(waistStanding(0.44, bands).next, isNull);
      expect(waistCmText(waistForRatio(0.50, 168)), '84 cm');
    });

    test('sleep across midnight and after it', () {
      expect(sleepHours(23 * 60, 6 * 60 + 30), 7.5);
      expect(sleepHours(60, 7 * 60), 6);
      expect(sleepHours(22 * 60 + 15, 22 * 60 + 15), 0);
    });
  });

  group('rules', () {
    test('protein shows the gap', () {
      final r = rule(
        RuleId.protein,
        DaySnapshot(day: friday, food: [food(88, 1000)]),
      );
      expect(r.label, 'Protein ≥ 120 g');
      expect((r.status, r.detail), (RuleStatus.fail, '32 g short'));
      expect(
        rule(
          RuleId.protein,
          DaySnapshot(day: friday, food: [food(120, 1)]),
        ).status,
        RuleStatus.pass,
      );
      expect(
        rule(RuleId.protein, DaySnapshot(day: friday)).status,
        RuleStatus.noData,
      );
    });

    test('calories pass up to 1,850', () {
      expect(
        rule(
          RuleId.calories,
          DaySnapshot(day: friday, food: [food(1, 1850)]),
        ).status,
        RuleStatus.pass,
      );
      final over = rule(
        RuleId.calories,
        DaySnapshot(day: friday, food: [food(1, 1900)]),
      );
      expect((over.status, over.detail), (RuleStatus.fail, '50 kcal over'));
    });

    test('deficit passes at 400 and says what is missing', () {
      final pass = rule(
        RuleId.deficit,
        DaySnapshot(
          day: friday,
          log: log(move: 800),
          food: [food(1, 1600)],
          latestWeightKg: 71,
        ),
      ); // 1,615 + 600 − 1,600 = 615
      expect((pass.status, pass.detail), (RuleStatus.pass, '~620 kcal'));
      final missing = rule(RuleId.deficit, DaySnapshot(day: friday));
      expect(missing.detail, 'needs food and Move kcal and a weight');
    });

    test(
      'session: pending today, failed afterwards, passed with every round',
      () {
        final empty = DaySnapshot(day: friday);
        expect(
          rule(RuleId.session, empty, today: friday).status,
          RuleStatus.pending,
        );
        expect(rule(RuleId.session, empty).status, RuleStatus.fail);
        expect(rule(RuleId.session, empty).detail, 'Strength B not logged');

        ExerciseLog ex(String id, List<int?> reps) => ExerciseLog(
          sessionLogId: 's',
          exerciseId: id,
          reps: reps,
          updatedAt: now,
        );
        final session = SessionLog(
          id: 's',
          date: friday.key,
          sessionId: 'strength-b',
          rounds: 3,
          done: false,
          updatedAt: now,
        );
        final full = DaySnapshot(
          day: friday,
          session: session,
          exercises: [
            ex('reverse-lunge', [12, 12, 12]),
          ],
        );
        expect(rule(RuleId.session, full).status, RuleStatus.pass);
      },
    );

    test('no session rule on a day with nothing scheduled', () {
      // Week 1 starts on Wednesday 2 December; Monday 30 November is before it.
      final ids = checkRules(
        snapshot: DaySnapshot(day: Day(2026, 11, 30)),
        scheduled: null,
        profile: profile,
        targets: targets,
        today: friday,
      ).map((r) => r.id);
      expect(ids, isNot(contains(RuleId.session)));
    });

    test('sleep ≥ 7 h', () {
      expect(
        rule(
          RuleId.sleep,
          DaySnapshot(
            day: friday,
            log: log(bed: 23 * 60, wake: 6 * 60),
          ),
        ).status,
        RuleStatus.pass,
      );
      final short = rule(
        RuleId.sleep,
        DaySnapshot(
          day: friday,
          log: log(bed: 0, wake: 6 * 60 + 30),
        ),
      );
      expect(
        (short.status, short.detail),
        (RuleStatus.fail, '6.5 h, 0.5 h short'),
      );
    });

    test('diet: any one broken fails; all three answered passes', () {
      expect(
        rule(
          RuleId.diet,
          DaySnapshot(
            day: friday,
            log: log(halfRice: true, fried: false, ateOut: false),
          ),
        ).status,
        RuleStatus.pass,
      );
      final fried = rule(
        RuleId.diet,
        DaySnapshot(day: friday, log: log(halfRice: true, fried: true)),
      );
      expect((fried.status, fried.detail), (RuleStatus.fail, 'fried'));
      expect(
        rule(RuleId.diet, DaySnapshot(day: friday)).status,
        RuleStatus.noData,
      );
    });
  });
}
