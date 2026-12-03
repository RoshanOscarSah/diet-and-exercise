import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../content/plan.dart';
import '../core/day.dart';

/// The reminders the app can send. Each is on or off on its own, at its own
/// time of day.
enum ReminderKind {
  workout(
    label: 'Workout days',
    about: 'The day\'s session and what is in it.',
    defaultMinute: 7 * 60 + 30,
  ),
  checkIn(
    label: 'Evening check-in',
    about: 'Only when food or the session is still unlogged.',
    defaultMinute: 21 * 60,
  ),
  photos(
    label: 'Progress photos',
    about: 'Front, side and back, once a month.',
    defaultMinute: 8 * 60,
  ),
  waist(
    label: 'Weekly waist',
    about: 'When a week has passed since the last waist.',
    defaultMinute: 7 * 60,
  );

  const ReminderKind({
    required this.label,
    required this.about,
    required this.defaultMinute,
  });

  final String label;
  final String about;

  /// Minutes after midnight.
  final int defaultMinute;
}

/// One reminder's setting: on or off, and when (minutes after midnight).
@immutable
class ReminderSetting {
  const ReminderSetting({required this.on, required this.minute});

  final bool on;
  final int minute;

  ReminderSetting copyWith({bool? on, int? minute}) =>
      ReminderSetting(on: on ?? this.on, minute: minute ?? this.minute);

  @override
  bool operator ==(Object other) =>
      other is ReminderSetting && other.on == on && other.minute == minute;

  @override
  int get hashCode => Object.hash(on, minute);
}

/// Every reminder's setting. Kept on this phone only: reminders belong to a
/// device, so backups don't carry them.
@immutable
class ReminderPrefs {
  const ReminderPrefs._(this._settings);

  /// Everything on, at each reminder's default time.
  factory ReminderPrefs.defaults() => ReminderPrefs._({
    for (final k in ReminderKind.values)
      k: ReminderSetting(on: true, minute: k.defaultMinute),
  });

  /// Reads what [toJson] wrote. Anything missing or unreadable falls back to
  /// the default for that reminder.
  factory ReminderPrefs.fromJson(String? json) {
    final defaults = ReminderPrefs.defaults();
    if (json == null) return defaults;
    Object? decoded;
    try {
      decoded = jsonDecode(json);
    } on FormatException {
      return defaults;
    }
    if (decoded is! Map) return defaults;
    return ReminderPrefs._({
      for (final k in ReminderKind.values)
        k: switch (decoded[k.name]) {
          {'on': final bool on, 'at': final int at} when at >= 0 && at < 1440 =>
            ReminderSetting(on: on, minute: at),
          _ => defaults[k],
        },
    });
  }

  final Map<ReminderKind, ReminderSetting> _settings;

  ReminderSetting operator [](ReminderKind kind) => _settings[kind]!;

  ReminderPrefs withSetting(ReminderKind kind, ReminderSetting setting) =>
      ReminderPrefs._({..._settings, kind: setting});

  bool get anyOn => _settings.values.any((s) => s.on);

  String toJson() => jsonEncode({
    for (final MapEntry(:key, :value) in _settings.entries)
      key.name: {'on': value.on, 'at': value.minute},
  });

  @override
  bool operator ==(Object other) =>
      other is ReminderPrefs &&
      ReminderKind.values.every((k) => other[k] == this[k]);

  @override
  int get hashCode => Object.hashAll(ReminderKind.values.map((k) => this[k]));
}

/// A notification to show at [at], local time.
@immutable
class PlannedReminder {
  const PlannedReminder({
    required this.id,
    required this.kind,
    required this.at,
    required this.title,
    required this.body,
  });

  /// Stable per kind and day, so a re-plan replaces rather than duplicates.
  final int id;
  final ReminderKind kind;
  final DateTime at;
  final String title;
  final String body;

  @override
  String toString() => '$id ${kind.name} $at "$title" "$body"';
}

/// What the planner needs from the log.
class ReminderInputs {
  const ReminderInputs({
    required this.now,
    required this.plan,
    required this.startDate,
    this.todaySessionId,
    this.todaySessionLogged = false,
    this.todayHasFood = false,
    this.latestPhotoSet,
    required this.photoEveryDays,
    this.photosSnoozedUntil,
    this.lastWaistDay,
  });

  final DateTime now;
  final Plan plan;

  /// The first tracked day: nothing is planned before it.
  final Day startDate;

  /// Today's session if one was picked or logged, which may differ from the
  /// schedule's.
  final String? todaySessionId;
  final bool todaySessionLogged;
  final bool todayHasFood;

  final Day? latestPhotoSet;
  final int photoEveryDays;
  final Day? photosSnoozedUntil;

  final Day? lastWaistDay;
}

/// How many days ahead the daily reminders are planned. The app re-plans
/// every time it opens or goes to the background, so this only matters when
/// it isn't opened for a while.
const reminderDaysAhead = 7;

/// The reminders to schedule from [inputs.now] on.
///
/// Workout and evening reminders are planned for each of the next
/// [reminderDaysAhead] days; photos and waist once, on the next morning they
/// are due. Anything already done today is left out, and the evening
/// reminder names only what is still missing.
List<PlannedReminder> planReminders(
  ReminderPrefs prefs,
  ReminderInputs inputs,
) {
  final now = inputs.now;
  final today = Day.of(now);
  final plan = inputs.plan;
  final out = <PlannedReminder>[];

  DateTime at(Day d, int minute) =>
      DateTime(d.year, d.month, d.day, minute ~/ 60, minute % 60);

  SessionDef? sessionOn(Day d) {
    if (d == today && inputs.todaySessionId != null) {
      return plan.sessions[inputs.todaySessionId] ?? plan.sessionFor(d);
    }
    return plan.sessionFor(d);
  }

  for (var i = 0; i < reminderDaysAhead; i++) {
    final d = today.addDays(i);
    if (d.isBefore(inputs.startDate)) continue;
    final session = sessionOn(d);
    final sessionLogged = d == today && inputs.todaySessionLogged;

    final workout = prefs[ReminderKind.workout];
    final workoutAt = at(d, workout.minute);
    if (workout.on &&
        session != null &&
        !sessionLogged &&
        workoutAt.isAfter(now)) {
      out.add(
        PlannedReminder(
          id: 1000 + i,
          kind: ReminderKind.workout,
          at: workoutAt,
          title: '${session.title} today',
          body: _sessionBody(plan, session, d),
        ),
      );
    }

    final checkIn = prefs[ReminderKind.checkIn];
    final checkInAt = at(d, checkIn.minute);
    final missing = [
      if (!(d == today && inputs.todayHasFood)) 'food',
      if (session != null && !sessionLogged)
        session.isCircuit ? session.title : 'the ${session.shortLabel}',
    ];
    if (checkIn.on && missing.isNotEmpty && checkInAt.isAfter(now)) {
      out.add(
        PlannedReminder(
          id: 2000 + i,
          kind: ReminderKind.checkIn,
          at: checkInAt,
          title: 'Check-in',
          body: 'Still to log today: ${missing.join(' and ')}.',
        ),
      );
    }
  }

  // Once, on the next morning on or after [due].
  DateTime nextSlot(Day due, int minute) {
    var d = due.isBefore(today) ? today : due;
    if (d.isBefore(inputs.startDate)) d = inputs.startDate;
    var when = at(d, minute);
    if (!when.isAfter(now)) when = at(d.addDays(1), minute);
    return when;
  }

  final photos = prefs[ReminderKind.photos];
  if (photos.on) {
    final latest = inputs.latestPhotoSet;
    var due = latest == null ? today : latest.addDays(inputs.photoEveryDays);
    final snoozed = inputs.photosSnoozedUntil;
    if (snoozed != null && snoozed.isAfter(due)) due = snoozed;
    out.add(
      PlannedReminder(
        id: 3000,
        kind: ReminderKind.photos,
        at: nextSlot(due, photos.minute),
        title: 'Progress photos',
        body: latest == null
            ? 'Take your first front, side and back photos, to compare '
                  'against each month.'
            : 'A month since the last set: take front, side and back '
                  'photos today.',
      ),
    );
  }

  final waist = prefs[ReminderKind.waist];
  if (waist.on) {
    final last = inputs.lastWaistDay;
    out.add(
      PlannedReminder(
        id: 4000,
        kind: ReminderKind.waist,
        at: nextSlot(last == null ? today : last.addDays(7), waist.minute),
        title: 'Weekly waist',
        body: 'Measure your waist at the navel, before breakfast.',
      ),
    );
  }

  out.sort((a, b) => a.at.compareTo(b.at));
  return out;
}

/// "3 rounds: goblet squat, push-ups, …" or "15 min walk, 30 min run, …".
String _sessionBody(Plan plan, SessionDef session, Day day) {
  if (!session.isCircuit) {
    final blocks = session.blocksText;
    return blocks.isEmpty ? session.summary : '${_cap(blocks)}.';
  }
  final names = [
    for (final e in plan.exercisesFor(session, day)) e.logName.toLowerCase(),
  ];
  return '${session.rounds} rounds: ${names.join(', ')}.';
}

String _cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
