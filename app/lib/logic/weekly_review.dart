import '../content/plan.dart';
import '../content/targets.dart';
import '../core/day.dart';
import '../core/format.dart';
import '../data/database.dart';
import 'body.dart';
import 'day_export.dart';
import 'day_snapshot.dart';
import 'profile.dart';
import 'rules.dart';
import 'sessions_history.dart';

/// The 7-day block pasted for the weekly review.
///
/// ```text
/// WEEKLY REVIEW 2026-11-28 – 2026-12-04
/// Weight 7-day average 70.6 kg (previous 7 days 71.1 kg, -0.5 kg)
/// Waist 96.0 cm (WHtR 0.571) · start 96.5 cm
/// Sessions 4 of 6 completed, 1 replaced
/// Protein average 112 g a day (5 days logged, 1 incomplete left out)
/// On target:
///   Protein ≥ 120 g 3/7 (1 not logged, 1 incomplete)
///   Scheduled session completed 4/6 (1 replaced)
///   ...
/// Longest gap between sessions 2 days (Tue 1 – Wed 2 Dec)
/// Personal bests: Push-ups 8 (was 7) · Plank 50 s (was 45 s)
/// Missed: Tue run — skipped, travel
/// Replaced: Sun run — 5-hour hike
/// ```
/// Lines with no data are left out. A day with food that has no numbers is
/// left out of the protein average, never counted as if that food were
/// nothing. Missed and replaced sessions are this week's scheduled ones,
/// whenever they were answered.
String formatWeeklyReview({
  required List<DaySnapshot> week,
  required List<DaySnapshot> previousWeek,
  required List<ExerciseDay> exerciseHistory,
  required double? startWaistCm,
  required Plan plan,
  required Profile profile,
  required Targets targets,
  required Day today,
}) {
  final days = [...week]..sort((a, b) => a.day.compareTo(b.day));
  final first = days.first.day;
  final last = days.last.day;
  final lines = <String>['WEEKLY REVIEW ${first.key} – ${last.key}'];

  // Weight: averages, never single days.
  double? average(Iterable<DaySnapshot> ds) {
    final ws = [for (final d in ds) ?d.log?.weight];
    return ws.isEmpty ? null : ws.reduce((a, b) => a + b) / ws.length;
  }

  final avg = average(days);
  if (avg != null) {
    final prev = average(previousWeek);
    final change = prev == null ? '' : ', ${_signed(avg - prev)} kg';
    lines.add(
      'Weight 7-day average ${oneDecimal(avg)} kg'
      '${prev == null ? '' : ' (previous 7 days ${oneDecimal(prev)} kg$change)'}',
    );
  }

  // Waist: the latest measurement in the week.
  final waistDay = days.lastWhere(
    (d) => d.log?.waistCm != null,
    orElse: () => DaySnapshot(day: first),
  );
  final waist = waistDay.log?.waistCm;
  if (waist != null) {
    final ratio = whtrText(waistToHeight(waist, profile.heightCm));
    final start = startWaistCm == null
        ? ''
        : ' · start ${oneDecimal(startWaistCm)} cm';
    lines.add('Waist ${oneDecimal(waist)} cm (WHtR $ratio)$start');
  }

  // Sessions.
  final planDays = [
    for (final d in days)
      PlanDay(
        day: d.day,
        scheduled: plan.sessionFor(d.day) != null,
        completed: completesScheduled(d, plan.sessionFor(d.day)),
        trained: d.trained,
      ),
  ];
  final scheduled = planDays.where((d) => d.scheduled).length;
  if (scheduled > 0) {
    final completed = planDays.where((d) => d.scheduled && d.completed).length;
    final replaced = days
        .where((d) => plan.sessionFor(d.day) != null && d.replaced)
        .length;
    lines.add(
      'Sessions $completed of $scheduled completed'
      '${replaced > 0 ? ', $replaced replaced' : ''}',
    );
  }

  // Protein: only days where every food has its numbers.
  final foodDays = days.where((d) => d.foodComplete).toList();
  final incompleteDays = days.where((d) => d.hasFood && !d.foodComplete);
  if (foodDays.isNotEmpty) {
    final protein =
        foodDays.fold<double>(0, (s, d) => s + d.proteinG) / foodDays.length;
    final left = incompleteDays.length;
    lines.add(
      'Protein average ${protein.round()} g a day '
      '(${foodDays.length} ${foodDays.length == 1 ? 'day' : 'days'} logged'
      '${left > 0 ? ', $left incomplete left out' : ''})',
    );
  } else if (incompleteDays.isNotEmpty) {
    final left = incompleteDays.length;
    lines.add(
      'Protein average unknown ($left ${left == 1 ? 'day' : 'days'} '
      'incomplete)',
    );
  }

  // Days on target per rule.
  final results = [
    for (final d in days)
      checkRules(
        snapshot: d,
        scheduled: plan.sessionFor(d.day),
        profile: profile,
        targets: targets,
        today: today,
      ),
  ];
  final ruleLines = <String>[];
  for (final id in RuleId.values) {
    final forRule = [
      for (final r in results)
        for (final x in r)
          if (x.id == id) x,
    ];
    if (forRule.isEmpty) continue;
    final counted = forRule
        .where((r) => r.status != RuleStatus.pending)
        .toList();
    if (counted.isEmpty ||
        counted.every((r) => r.status == RuleStatus.noData)) {
      continue;
    }
    int count(RuleStatus status) =>
        counted.where((r) => r.status == status).length;
    final notes = [
      if (count(RuleStatus.noData) > 0)
        '${count(RuleStatus.noData)} not logged',
      if (count(RuleStatus.incomplete) > 0)
        '${count(RuleStatus.incomplete)} incomplete',
      if (count(RuleStatus.replaced) > 0)
        '${count(RuleStatus.replaced)} replaced',
    ];
    ruleLines.add(
      '  ${forRule.first.label} ${count(RuleStatus.pass)}/${counted.length}'
      '${notes.isEmpty ? '' : ' (${notes.join(', ')})'}',
    );
  }
  if (ruleLines.isNotEmpty) {
    lines
      ..add('On target:')
      ..addAll(ruleLines);
  }

  // Longest gap.
  final gap = longestGap(planDays);
  if (planDays.any((d) => d.trained)) {
    if (gap == null) {
      lines.add('Longest gap between sessions 0 days');
    } else {
      final range = gap.days == 1
          ? '${weekdayShort[gap.first.weekday - 1]} ${gap.first.day} ${monthShort[gap.first.month - 1]}'
          : '${weekdayShort[gap.first.weekday - 1]} ${gap.first.day} – '
                '${weekdayShort[gap.last.weekday - 1]} ${gap.last.day} ${monthShort[gap.last.month - 1]}';
      lines.add(
        'Longest gap between sessions ${gap.days} ${gap.days == 1 ? 'day' : 'days'} ($range)',
      );
    }
  }

  // Personal bests.
  final bests = personalBests(exerciseHistory, from: first, to: last);
  if (bests.isNotEmpty) {
    final week = plan.weekPlanFor(last);
    final parts = [
      for (final pb in bests)
        if (plan.exercise(pb.exerciseId, week) case final ex?)
          '${ex.logName} ${pb.value}${ex.isTimed ? ' s' : ''} '
              '(was ${pb.previous}${ex.isTimed ? ' s' : ''})',
    ];
    if (parts.isNotEmpty) lines.add('Personal bests: ${parts.join(' · ')}');
  }

  // This week's missed and replaced sessions, whenever they were answered.
  for (final d in days) {
    final m = d.missedOn;
    if (m == null || d.hasSessionEntry) continue;
    lines.add(
      isReplaced(m)
          ? 'Replaced: ${replacedText(m, plan)}'
          : 'Missed: ${missedText(m, plan)}',
    );
  }

  return lines.join('\n');
}

String _signed(double v) {
  final s = v.abs().toStringAsFixed(1);
  if (s == '0.0') return '0.0';
  return v < 0 ? '-$s' : '+$s';
}
