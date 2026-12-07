import '../content/plan.dart';
import '../content/targets.dart';
import '../core/day.dart';
import '../data/database.dart';
import 'body.dart';
import 'energy.dart';
import 'profile.dart';

/// Everything logged for one day, read from the database in one go.
class DaySnapshot {
  const DaySnapshot({
    required this.day,
    this.log,
    this.session,
    this.exercises = const [],
    this.food = const [],
    this.missedAnswered = const [],
    this.missedOn,
    this.latestWeightKg,
  });

  final Day day;
  final DayLog? log;
  final SessionLog? session;
  final List<ExerciseLog> exercises;

  /// In the order they were eaten.
  final List<FoodEntry> food;

  /// Missed-session answers given on this day (about earlier days).
  final List<MissedSession> missedAnswered;

  /// The answer about this day's own scheduled session, if it was missed:
  /// skipped, forgotten, or replaced by something else.
  final MissedSession? missedOn;

  /// The most recent weight on or before [day], for the resting-energy
  /// estimate. May come from an earlier day.
  final double? latestWeightKg;

  ExerciseLog? exerciseLog(String exerciseId) {
    for (final e in exercises) {
      if (e.exerciseId == exerciseId) return e;
    }
    return null;
  }

  /// Anything eaten was logged, with or without numbers.
  bool get hasFood => food.isNotEmpty;

  /// Food logged without protein or calories. While there is any, the day's
  /// totals are incomplete: they are never reported as if it were nothing.
  List<FoodEntry> get foodWithoutNumbers => [
    for (final f in food)
      if (f.proteinG == null || f.kcal == null) f,
  ];

  /// Food was logged, and every item has its numbers.
  bool get foodComplete => hasFood && foodWithoutNumbers.isEmpty;

  /// Protein and calories of the food whose numbers are known. Only the day's
  /// total when [foodComplete]; otherwise the real total is higher.
  double get proteinG => food.fold(0, (sum, f) => sum + (f.proteinG ?? 0));
  int get kcal => food.fold(0, (sum, f) => sum + (f.kcal ?? 0));

  /// The scheduled session wasn't logged, but something else was done
  /// instead.
  bool get replaced =>
      !hasSessionEntry && missedOn?.kind == MissedKind.replaced;

  /// A session was logged, or something else was done in place of one.
  bool get trained => hasSessionEntry || replaced;

  /// True when the session row holds anything: rounds, reps, effort or done.
  bool get hasSessionEntry {
    final s = session;
    if (s == null) return false;
    return s.rounds > 0 ||
        s.done ||
        exercises.any((e) => e.reps.any((r) => r != null) || e.effort != null);
  }

  double? get sleepHoursValue {
    final sleep = log?.sleep;
    if (sleep == null) return null;
    return sleepHours(sleep.$1, sleep.$2);
  }

  /// Rounds actually done: the larger of the rounds count and the last round
  /// with any reps entered.
  int get roundsDone {
    var rounds = session?.rounds ?? 0;
    for (final e in exercises) {
      for (var i = e.reps.length - 1; i >= 0; i--) {
        if (e.reps[i] != null) {
          if (i + 1 > rounds) rounds = i + 1;
          break;
        }
      }
    }
    return rounds;
  }
}

/// Whether [snapshot]'s session completes the session [scheduled] for that
/// day: the same session, with every planned round (a circuit) or marked done
/// (a run or walk).
bool completesScheduled(DaySnapshot snapshot, SessionDef? scheduled) {
  final s = snapshot.session;
  if (s == null || scheduled == null || s.sessionId != scheduled.id) {
    return false;
  }
  return scheduled.isCircuit ? snapshot.roundsDone >= scheduled.rounds : s.done;
}

/// The day's estimated deficit, or null when Move, a weight or any of the
/// food's numbers are missing.
double? deficitFor(DaySnapshot snapshot, Profile profile, Targets targets) {
  if (!snapshot.foodComplete) return null;
  return deficitBeforeUnknownFood(snapshot, profile, targets);
}

/// The deficit counting only the food whose numbers are known: the real one
/// is this or lower. Null when Move, a weight or all food is missing.
double? deficitBeforeUnknownFood(
  DaySnapshot snapshot,
  Profile profile,
  Targets targets,
) {
  final move = snapshot.log?.move;
  final weight = snapshot.latestWeightKg;
  if (move == null || weight == null || !snapshot.hasFood) return null;
  final resting = restingKcal(
    weightKg: weight,
    heightCm: profile.heightCm,
    age: profile.age,
    sex: profile.sex,
  );
  return deficitKcal(
    restingKcal: resting,
    moveKcal: move,
    activeFactor: profile.activeEnergyFactor ?? targets.activeEnergyFactor,
    intakeKcal: snapshot.kcal,
  );
}
