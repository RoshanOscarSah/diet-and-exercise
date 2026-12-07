import '../content/plan.dart';
import '../content/targets.dart';
import '../core/day.dart';
import '../core/format.dart';
import '../data/database.dart';
import 'body.dart';
import 'day_snapshot.dart';
import 'energy.dart';
import 'food_line.dart';
import 'profile.dart';
import 'rules.dart';

/// The plain-text check-in a coach parses. The format is fixed; see the
/// README. Any line with no data is left out, never printed empty.
///
/// ```text
/// CHECK-IN 2026-12-04
/// Weight 70.4 kg · Waist 96.0 cm (WHtR 0.571)
/// Sleep 23:00–06:30 (7.5 h)
/// Session: Strength B — 3 rounds
///   Reverse lunge 12/12/12
/// Effort: lunge right · row easy
/// Protein 118 g · Calories 1,790 (target 120 / 1,800)
/// Deficit ~430 kcal
/// Half rice ✓ · Fried ✗ · Ate out ✗
/// Steps 9,120 · Exercise 74 min · Move 640 kcal
/// Food: scoop+banana; green tea+chana
/// Missed: Tue run — skipped, travel
/// Replaced: Sun run — 5-hour hike
/// Notes: knee felt fine
/// ```
///
/// When any food has no protein or calories, the Protein line says so
/// instead of giving totals, and there is no Deficit line:
///
/// ```text
/// Protein and calories incomplete: dal bhat has no numbers
/// ```
class DayExport {
  const DayExport({
    required this.day,
    this.weightKg,
    this.waistCm,
    this.heightCm,
    this.bedMinute,
    this.wakeMinute,
    this.session,
    this.proteinG,
    this.kcal,
    this.foodIncomplete,
    required this.proteinTarget,
    required this.kcalTarget,
    this.deficitKcal,
    this.halfRice,
    this.fried,
    this.ateOut,
    this.steps,
    this.exerciseMinutes,
    this.moveKcal,
    this.foodSegments = const [],
    this.missed = const [],
    this.replaced = const [],
    this.note,
  });

  final Day day;
  final double? weightKg;
  final double? waistCm;
  final double? heightCm;
  final int? bedMinute;
  final int? wakeMinute;
  final SessionExport? session;

  /// Only when every food has its numbers; otherwise see [foodIncomplete].
  final double? proteinG;
  final int? kcal;

  /// "dal bhat has no numbers", when some food has no protein or calories.
  final String? foodIncomplete;
  final double proteinTarget;
  final int kcalTarget;
  final double? deficitKcal;
  final bool? halfRice;
  final bool? fried;
  final bool? ateOut;

  /// Steps and exercise minutes come only from Apple Health; Move is typed
  /// or from Health.
  final int? steps;
  final int? exerciseMinutes;
  final int? moveKcal;

  /// The Food line's parts, already grouped: "scoop+banana", "2 eggs".
  final List<String> foodSegments;

  /// "Tue run — skipped, travel"
  final List<String> missed;

  /// "Sun run — 5-hour hike"
  final List<String> replaced;
  final String? note;

  String format() {
    final lines = <String>['CHECK-IN ${day.key}'];

    final body = [
      if (weightKg != null) 'Weight ${oneDecimal(weightKg!)} kg',
      if (waistCm != null)
        heightCm == null
            ? 'Waist ${oneDecimal(waistCm!)} cm'
            : 'Waist ${oneDecimal(waistCm!)} cm '
                  '(WHtR ${whtrText(waistToHeight(waistCm!, heightCm!))})',
    ];
    if (body.isNotEmpty) lines.add(body.join(' · '));

    if (bedMinute != null && wakeMinute != null) {
      final hours = sleepHours(bedMinute!, wakeMinute!);
      lines.add(
        'Sleep ${clockTime(bedMinute!)}–${clockTime(wakeMinute!)} '
        '(${trimmedDecimal(hours)} h)',
      );
    }

    final s = session;
    if (s != null) lines.addAll(s.lines());

    if (proteinG != null && kcal != null) {
      lines.add(
        'Protein ${proteinG!.round()} g · Calories ${thousands(kcal!)} '
        '(target ${trimmedDecimal(proteinTarget)} / ${thousands(kcalTarget)})',
      );
    } else if (foodIncomplete != null) {
      lines.add('Protein and calories incomplete: $foodIncomplete');
    }

    if (deficitKcal != null) {
      lines.add('Deficit ~${thousands(roundToTen(deficitKcal!))} kcal');
    }

    String mark(bool v) => v ? '✓' : '✗';
    final adherence = [
      if (halfRice != null) 'Half rice ${mark(halfRice!)}',
      if (fried != null) 'Fried ${mark(fried!)}',
      if (ateOut != null) 'Ate out ${mark(ateOut!)}',
    ];
    if (adherence.isNotEmpty) lines.add(adherence.join(' · '));

    final activity = [
      if (steps != null) 'Steps ${thousands(steps!)}',
      if (exerciseMinutes != null) 'Exercise $exerciseMinutes min',
      if (moveKcal != null) 'Move ${thousands(moveKcal!)} kcal',
    ];
    if (activity.isNotEmpty) lines.add(activity.join(' · '));

    if (foodSegments.isNotEmpty) {
      lines.addAll(wrapSegments('Food: ', foodSegments));
    }

    for (final m in missed) {
      lines.add('Missed: $m');
    }
    for (final r in replaced) {
      lines.add('Replaced: $r');
    }

    final n = note?.trim();
    if (n != null && n.isNotEmpty) lines.add('Notes: ${_oneLine(n)}');

    return lines.join('\n');
  }
}

/// The session part of a check-in.
class SessionExport {
  const SessionExport({
    required this.title,
    required this.isCircuit,
    this.rounds = 0,
    this.done = false,
    this.exercises = const [],
  });

  final String title;
  final bool isCircuit;
  final int rounds;
  final bool done;
  final List<ExerciseExport> exercises;

  List<String> lines() {
    if (!isCircuit) return done ? ['Session: $title — done'] : const [];
    final withReps = exercises.where((e) => e.values.isNotEmpty).toList();
    if (rounds == 0 && withReps.isEmpty) return const [];
    final out = <String>[
      'Session: $title — $rounds ${rounds == 1 ? 'round' : 'rounds'}',
    ];
    for (final e in withReps) {
      out.add('  ${e.name} ${e.values.join('/')}${e.timed ? ' s' : ''}');
    }
    final efforts = [
      for (final e in exercises)
        if (e.effort != null) '${e.short} ${effortWord(e.effort!)}',
    ];
    if (efforts.isNotEmpty) out.add('Effort: ${efforts.join(' · ')}');
    return out;
  }
}

class ExerciseExport {
  const ExerciseExport({
    required this.name,
    required this.short,
    required this.values,
    required this.timed,
    this.effort,
  });

  final String name;
  final String short;

  /// The entered reps or seconds, round by round.
  final List<int> values;
  final bool timed;
  final Effort? effort;
}

String effortWord(Effort effort) => switch (effort) {
  Effort.easy => 'easy',
  Effort.right => 'right',
  Effort.failure => 'failure',
};

String missedReasonWord(MissedReason reason) => switch (reason) {
  MissedReason.travel => 'travel',
  MissedReason.work => 'work',
  MissedReason.tired => 'tired',
  MissedReason.unwell => 'unwell',
  MissedReason.noReason => 'no reason',
};

/// "Tue run — skipped, travel"
String missedText(MissedSession m, Plan plan) {
  final kind = m.kind;
  final String answer;
  if (kind == null) {
    answer = 'not answered';
  } else if (kind == MissedKind.replaced) {
    answer = 'did something else';
  } else {
    answer = [
      kind.name,
      if (m.reason != null) missedReasonWord(m.reason!),
    ].join(', ');
  }
  return '${_sessionOn(m, plan)} — $answer';
}

/// "Sun run — 5-hour hike", for a session replaced by something else.
String replacedText(MissedSession m, Plan plan) {
  final note = m.note?.trim();
  return '${_sessionOn(m, plan)} — '
      '${note == null || note.isEmpty ? 'something else' : _oneLine(note)}';
}

/// "Tue run"
String _sessionOn(MissedSession m, Plan plan) {
  final day = Day.parse(m.date);
  final label = plan.sessions[m.sessionId]?.shortLabel ?? m.sessionId;
  return '${weekdayShort[day.weekday - 1]} $label';
}

bool isReplaced(MissedSession m) => m.kind == MissedKind.replaced;

/// Builds the export for [snapshot] from the database records.
DayExport buildDayExport({
  required DaySnapshot snapshot,
  required Plan plan,
  required Profile profile,
  required Targets targets,
}) {
  final log = snapshot.log;
  SessionExport? session;
  final s = snapshot.session;
  final def = s == null ? null : plan.sessions[s.sessionId];
  if (s != null && def != null) {
    final planned = plan.exercisesFor(def, snapshot.day);
    final plannedIds = {for (final e in planned) e.id};
    final extra = [
      for (final e in snapshot.exercises)
        if (!plannedIds.contains(e.exerciseId))
          ?plan.exercise(e.exerciseId, plan.weekPlanFor(snapshot.day)),
    ];
    session = SessionExport(
      title: def.title,
      isCircuit: def.isCircuit,
      rounds: snapshot.roundsDone,
      done: s.done,
      exercises: [
        for (final ex in [...planned, ...extra])
          ExerciseExport(
            name: ex.logName,
            short: ex.logShort,
            timed: ex.isTimed,
            values: [
              for (final v
                  in snapshot.exerciseLog(ex.id)?.reps ?? const <int?>[])
                ?v,
            ],
            effort: snapshot.exerciseLog(ex.id)?.effort,
          ),
      ],
    );
  }

  return DayExport(
    day: snapshot.day,
    weightKg: log?.weight,
    waistCm: log?.waistCm,
    heightCm: profile.heightCm,
    bedMinute: log?.sleep?.$1,
    wakeMinute: log?.sleep?.$2,
    session: session,
    proteinG: snapshot.foodComplete ? snapshot.proteinG : null,
    kcal: snapshot.foodComplete ? snapshot.kcal : null,
    foodIncomplete: snapshot.hasFood && !snapshot.foodComplete
        ? withoutNumbersText(snapshot)
        : null,
    proteinTarget: targets.proteinMinG,
    kcalTarget: targets.caloriesTarget,
    deficitKcal: deficitFor(snapshot, profile, targets),
    halfRice: log?.halfRice,
    fried: log?.fried,
    ateOut: log?.ateOut,
    steps: log?.healthSteps,
    exerciseMinutes: log?.healthExerciseMinutes,
    moveKcal: log?.move,
    foodSegments: foodSegments(snapshot.food),
    missed: [
      for (final m in snapshot.missedAnswered)
        if (!isReplaced(m)) missedText(m, plan),
    ],
    replaced: [
      for (final m in snapshot.missedAnswered)
        if (isReplaced(m)) replacedText(m, plan),
    ],
    note: log?.note,
  );
}

String _oneLine(String text) => text.replaceAll(RegExp(r'\s*\n\s*'), '; ');
