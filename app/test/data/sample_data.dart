import 'package:diet_exercise/core/clock.dart';
import 'package:diet_exercise/core/day.dart';
import 'package:diet_exercise/data/database.dart';
import 'package:diet_exercise/data/repositories/food_repository.dart';
import 'package:diet_exercise/data/repositories/log_repository.dart';
import 'package:diet_exercise/data/repositories/settings_repository.dart';
import 'package:diet_exercise/logic/profile.dart';
import 'package:drift/drift.dart' show Value;

/// Made-up records covering every table. Never real body data: the repository
/// is public.
Future<void> seedSample(AppDatabase db, {DateTime? at}) async {
  final clock = FixedClock(at ?? DateTime.utc(2026, 12, 4, 8));
  final logs = LogRepository(db, clock: clock);
  final foods = FoodRepository(db, clock: clock);
  await SettingsRepository(db, clock: clock).saveProfile(
    Profile(
      heightCm: 175,
      age: 40,
      sex: Sex.female,
      startDate: Day(2026, 12, 2),
      activeEnergyFactor: 0.7,
    ),
  );
  await foods.seedIfEmpty();
  final scoop = (await foods.active()).first;
  for (final day in [Day(2026, 12, 2), Day(2026, 12, 4)]) {
    await logs.updateDay(
      day,
      const DayLogsCompanion(
        weightKg: Value(80.5),
        waistCm: Value(90),
        bedMinute: Value(22 * 60 + 45),
        wakeMinute: Value(6 * 60 + 15),
        moveKcal: Value(500),
        halfRice: Value(true),
        fried: Value(false),
        ateOut: Value(false),
        note: Value('sample note'),
      ),
    );
    await logs.addFood(day, scoop);
  }
  // Typed food: one with its numbers, one without (schema v3).
  await logs.addTypedFood(Day(2026, 12, 2), 'green tea', proteinG: 0, kcal: 0);
  await logs.addTypedFood(Day(2026, 12, 4), 'momo, 4 pieces');
  await logs.setReps(Day(2026, 12, 2), 'strength-a', 'push-up', 0, 7);
  await logs.setReps(Day(2026, 12, 2), 'strength-a', 'push-up', 1, 6);
  await logs.setReps(Day(2026, 12, 2), 'strength-a', 'plank', 0, 45);
  await logs.setEffort(
    Day(2026, 12, 2),
    'strength-a',
    'push-up',
    Effort.failure,
  );
  // A day where only Apple Health has the numbers (schema v2).
  await logs.updateDay(
    Day(2026, 12, 3),
    DayLogsCompanion(
      healthSteps: const Value(11250),
      healthExerciseMinutes: const Value(62),
      healthMoveKcal: const Value(610),
      healthWeightKg: const Value(80.2),
      healthBedMinute: const Value(23 * 60 + 10),
      healthWakeMinute: const Value(6 * 60 + 40),
      healthReadAt: Value(DateTime.utc(2026, 12, 3, 16)),
    ),
  );
  await logs.chooseSession(Day(2026, 12, 3), 'run');
  await logs.setDone(Day(2026, 12, 3), 'run', true);
  await logs.answerMissed(
    day: Day(2026, 12, 1),
    sessionId: 'run',
    kind: MissedKind.skipped,
    reason: MissedReason.work,
  );
  // Something else done instead, with what it was (schema v3).
  await logs.answerMissed(
    day: Day(2026, 12, 4),
    sessionId: 'strength-b',
    kind: MissedKind.replaced,
    note: 'long hike',
  );
}
