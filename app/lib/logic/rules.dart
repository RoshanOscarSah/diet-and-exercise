import '../content/plan.dart';
import '../content/targets.dart';
import '../core/day.dart';
import '../core/format.dart';
import '../data/database.dart';
import 'day_snapshot.dart';
import 'energy.dart';
import 'profile.dart';

/// A rule check is a plain pass or fail. There is no score.
enum RuleStatus {
  pass,
  fail,

  /// Nothing logged that the rule needs.
  noData,

  /// Food was logged, but some of it has no protein or calories, so the
  /// day can't be judged either way.
  incomplete,

  /// Today, and not done yet.
  pending,

  /// The scheduled session wasn't done, but something else was instead.
  replaced,
}

enum RuleId { protein, calories, deficit, session, sleep, diet }

class RuleResult {
  const RuleResult(this.id, this.label, this.status, this.detail);

  final RuleId id;

  /// "Protein ≥ 120 g"
  final String label;
  final RuleStatus status;

  /// "32 g short", "1,790 kcal", "not logged"
  final String detail;
}

/// The day's rule checks, in the order the check-in shows them.
List<RuleResult> checkRules({
  required DaySnapshot snapshot,
  required SessionDef? scheduled,
  required Profile profile,
  required Targets targets,
  required Day today,
}) => [
  _protein(snapshot, targets),
  _calories(snapshot, targets),
  _deficit(snapshot, profile, targets),
  if (scheduled != null) _session(snapshot, scheduled, today),
  _sleep(snapshot, targets),
  _diet(snapshot),
];

/// "dal bhat has no numbers", "dal bhat and 2 rotis have no numbers"
String withoutNumbersText(DaySnapshot s) {
  final names = [for (final f in s.foodWithoutNumbers) f.name];
  final list = names.length == 1
      ? names.single
      : '${names.take(names.length - 1).join(', ')} and ${names.last}';
  return '$list ${names.length == 1 ? 'has' : 'have'} no numbers';
}

RuleResult _protein(DaySnapshot s, Targets t) {
  final label = 'Protein ≥ ${trimmedDecimal(t.proteinMinG)} g';
  if (!s.hasFood) {
    return RuleResult(
      RuleId.protein,
      label,
      RuleStatus.noData,
      'no food logged',
    );
  }
  // Food without numbers can only add protein, so a target already reached
  // stays reached.
  final protein = s.proteinG;
  if (protein >= t.proteinMinG) {
    return RuleResult(
      RuleId.protein,
      label,
      RuleStatus.pass,
      s.foodComplete ? '${protein.round()} g' : 'at least ${protein.round()} g',
    );
  }
  if (!s.foodComplete) {
    return RuleResult(
      RuleId.protein,
      label,
      RuleStatus.incomplete,
      'incomplete: ${withoutNumbersText(s)}',
    );
  }
  final gap = (t.proteinMinG - protein).ceil();
  return RuleResult(RuleId.protein, label, RuleStatus.fail, '$gap g short');
}

RuleResult _calories(DaySnapshot s, Targets t) {
  final label = 'Calories ≤ ${thousands(t.caloriesMax)}';
  if (!s.hasFood) {
    return RuleResult(
      RuleId.calories,
      label,
      RuleStatus.noData,
      'no food logged',
    );
  }
  // Food without numbers can only add calories, so a day already over stays
  // over; one under can't be judged until every item has its numbers.
  final kcal = s.kcal;
  if (kcal > t.caloriesMax) {
    return RuleResult(
      RuleId.calories,
      label,
      RuleStatus.fail,
      '${s.foodComplete ? '' : 'at least '}'
      '${thousands(kcal - t.caloriesMax)} kcal over',
    );
  }
  if (!s.foodComplete) {
    return RuleResult(
      RuleId.calories,
      label,
      RuleStatus.incomplete,
      'incomplete: ${withoutNumbersText(s)}',
    );
  }
  return RuleResult(
    RuleId.calories,
    label,
    RuleStatus.pass,
    '${thousands(kcal)} kcal',
  );
}

RuleResult _deficit(DaySnapshot s, Profile p, Targets t) {
  final label = 'Deficit ≥ ${thousands(t.deficitMinKcal)} kcal';
  // Counting only the food with numbers: the real deficit is this or less.
  final known = deficitBeforeUnknownFood(s, p, t);
  if (known == null) {
    final missing = [
      if (!s.hasFood) 'food',
      if (s.log?.move == null) 'Move kcal',
      if (s.latestWeightKg == null) 'a weight',
    ];
    return RuleResult(
      RuleId.deficit,
      label,
      RuleStatus.noData,
      'needs ${missing.join(' and ')}',
    );
  }
  final shown = roundToTen(known);
  if (!s.foodComplete && known >= t.deficitMinKcal) {
    return RuleResult(
      RuleId.deficit,
      label,
      RuleStatus.incomplete,
      'incomplete: ${withoutNumbersText(s)}',
    );
  }
  if (known >= t.deficitMinKcal) {
    return RuleResult(
      RuleId.deficit,
      label,
      RuleStatus.pass,
      '~${thousands(shown)} kcal',
    );
  }
  final short = thousands(roundToTen(t.deficitMinKcal - known));
  return RuleResult(
    RuleId.deficit,
    label,
    RuleStatus.fail,
    s.foodComplete
        ? '~${thousands(shown)} kcal, $short short'
        : 'under ~${thousands(shown)} kcal, at least $short short',
  );
}

RuleResult _session(DaySnapshot s, SessionDef scheduled, Day today) {
  final label = 'Scheduled session completed';
  if (completesScheduled(s, scheduled)) {
    final detail = scheduled.isCircuit
        ? '${scheduled.title}, ${s.roundsDone} rounds'
        : scheduled.title;
    return RuleResult(RuleId.session, label, RuleStatus.pass, detail);
  }
  if (s.replaced) {
    final note = s.missedOn?.note?.trim();
    return RuleResult(
      RuleId.session,
      label,
      RuleStatus.replaced,
      note == null || note.isEmpty
          ? 'did something else'
          : 'did something else: $note',
    );
  }
  final logged = s.session;
  final String detail;
  if (logged == null || !s.hasSessionEntry) {
    detail = '${scheduled.title} not logged';
  } else if (logged.sessionId != scheduled.id) {
    detail = 'logged a different session';
  } else if (scheduled.isCircuit) {
    detail = '${s.roundsDone} of ${scheduled.rounds} rounds';
  } else {
    detail = 'not marked done';
  }
  final status = s.day == today ? RuleStatus.pending : RuleStatus.fail;
  return RuleResult(RuleId.session, label, status, detail);
}

RuleResult _sleep(DaySnapshot s, Targets t) {
  final label = 'Sleep ≥ ${trimmedDecimal(t.sleepMinHours)} h';
  final hours = s.sleepHoursValue;
  if (hours == null) {
    return RuleResult(
      RuleId.sleep,
      label,
      RuleStatus.noData,
      'bed and wake time needed',
    );
  }
  if (hours >= t.sleepMinHours) {
    return RuleResult(
      RuleId.sleep,
      label,
      RuleStatus.pass,
      '${trimmedDecimal(hours)} h',
    );
  }
  return RuleResult(
    RuleId.sleep,
    label,
    RuleStatus.fail,
    '${trimmedDecimal(hours)} h, ${trimmedDecimal(t.sleepMinHours - hours)} h short',
  );
}

RuleResult _diet(DaySnapshot s) {
  const label = 'Half rice · no fried · no eating out';
  final log = s.log;
  final broken = [
    if (log?.halfRice == false) 'not half rice',
    if (log?.fried == true) 'fried',
    if (log?.ateOut == true) 'ate out',
  ];
  if (broken.isNotEmpty) {
    return RuleResult(RuleId.diet, label, RuleStatus.fail, broken.join(', '));
  }
  final answered = [
    log?.halfRice,
    log?.fried,
    log?.ateOut,
  ].where((v) => v != null).length;
  if (answered < 3) {
    return RuleResult(
      RuleId.diet,
      label,
      RuleStatus.noData,
      '$answered of 3 answered',
    );
  }
  return RuleResult(RuleId.diet, label, RuleStatus.pass, 'all three kept');
}
