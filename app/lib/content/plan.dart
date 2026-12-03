import 'dart:convert';

import '../core/day.dart';

/// The workout plan from exercises.json.
///
/// The rules (carried over from the retired website, so the plan reads the
/// same as it did there):
/// - Week 1 is the Monday-to-Sunday week that contains [startDate].
/// - An entry in `weeks` can rename its own week and change the schedule or any
///   exercise's fields from that week on, until a later entry changes them.
/// - "strength" days rotate through [strengthOrder] across the calendar,
///   counted from [startDate], which gets the first entry.
class Plan {
  Plan._({
    required this.equipment,
    required this.restSeconds,
    required this.startDate,
    required this.strengthOrder,
    required List<WeekEntry> weeks,
    required this.schedule,
    required this.sessions,
    required Map<String, Map<String, Object?>> exercises,
  }) : _weeks = [...weeks]..sort((a, b) => a.week.compareTo(b.week)),
       _exercises = exercises; // ignore: prefer_initializing_formals

  factory Plan.fromJsonString(String source) =>
      Plan.fromJson(jsonDecode(source) as Map<String, Object?>);

  factory Plan.fromJson(Map<String, Object?> json) {
    final sessions = <String, SessionDef>{};
    (json['sessions']! as Map<String, Object?>).forEach((id, value) {
      sessions[id] = SessionDef.fromJson(id, value! as Map<String, Object?>);
    });
    final exercises = <String, Map<String, Object?>>{};
    (json['exercises']! as Map<String, Object?>).forEach((id, value) {
      exercises[id] = Map<String, Object?>.from(value! as Map);
    });
    return Plan._(
      equipment: json['equipment'] as String? ?? '',
      restSeconds: (json['restSeconds'] as num?)?.toInt() ?? 60,
      startDate: Day.parse(json['startDate']! as String),
      strengthOrder: [
        for (final id in json['strengthOrder']! as List<Object?>) id! as String,
      ],
      weeks: [
        for (final w in (json['weeks'] as List<Object?>? ?? const []))
          WeekEntry.fromJson(w! as Map<String, Object?>),
      ],
      schedule: _schedule(json['schedule']),
      sessions: sessions,
      exercises: exercises,
    );
  }

  final String equipment;
  final int restSeconds;
  final Day startDate;
  final List<String> strengthOrder;
  final Map<String, String> schedule;
  final Map<String, SessionDef> sessions;
  final List<WeekEntry> _weeks;
  final Map<String, Map<String, Object?>> _exercises;

  final Map<int, WeekPlan> _weekCache = {};
  final Map<Day, String?> _sessionCache = {};

  static const weekdayKeys = ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'];

  static Map<String, String> _schedule(Object? raw) => {
    for (final e in (raw! as Map<String, Object?>).entries)
      e.key: e.value! as String,
  };

  /// The plan's week number for [day]: 1 for the week containing [startDate],
  /// 0 for the week before it, and so on.
  int weekNumberFor(Day day) =>
      (startDate.monday.daysUntil(day.monday) / 7).floor() + 1;

  /// The plan as it stands in week [number], with every earlier change applied.
  WeekPlan weekPlan(int number) => _weekCache.putIfAbsent(number, () {
    var schedule = this.schedule;
    final overrides = <String, Map<String, Object?>>{};
    String? name;
    for (final w in _weeks.where((w) => w.week <= number)) {
      if (w.schedule != null) schedule = w.schedule!;
      w.exercises.forEach((id, fields) {
        overrides[id] = {...?overrides[id], ...fields};
      });
      if (w.week == number && w.name != null) name = w.name;
    }
    return WeekPlan(
      number: number,
      name: name ?? (number >= 1 ? 'Week $number' : 'Before week 1'),
      schedule: schedule,
      overrides: overrides,
    );
  });

  WeekPlan weekPlanFor(Day day) => weekPlan(weekNumberFor(day));

  /// What the schedule says for [day]: `strength`, `run`, `walk`, a session
  /// id, or null if the day has nothing planned.
  String? plannedFor(Day day) =>
      weekPlanFor(day).schedule[weekdayKeys[day.weekday - 1]];

  bool isStrengthDay(Day day) => plannedFor(day) == 'strength';

  /// The session scheduled on [day], such as `strength-a` or `run`, or null.
  String? sessionIdFor(Day day) => _sessionCache.putIfAbsent(day, () {
    final planned = plannedFor(day);
    if (planned == null) return null;
    final id = planned == 'strength' ? _strengthSessionFor(day) : planned;
    return sessions.containsKey(id) ? id : null;
  });

  SessionDef? sessionFor(Day day) {
    final id = sessionIdFor(day);
    return id == null ? null : sessions[id];
  }

  String _strengthSessionFor(Day day) {
    var count = 0;
    if (!day.isBefore(startDate)) {
      for (var d = startDate; d.isBefore(day); d = d.addDays(1)) {
        if (isStrengthDay(d)) count++;
      }
    } else {
      for (var d = day; d.isBefore(startDate); d = d.addDays(1)) {
        if (isStrengthDay(d)) count--;
      }
    }
    final n = strengthOrder.length;
    return strengthOrder[((count % n) + n) % n];
  }

  /// An exercise as it stands in [week]: its base entry plus that week's
  /// changes. Null for an unknown id.
  ExerciseDef? exercise(String id, WeekPlan week) {
    final base = _exercises[id];
    if (base == null) return null;
    return ExerciseDef.fromJson(id, {...base, ...?week.overrides[id]});
  }

  /// The exercises of [session] as they stand on [day].
  List<ExerciseDef> exercisesFor(SessionDef session, Day day) {
    final week = weekPlanFor(day);
    return [for (final id in session.exerciseIds) ?exercise(id, week)];
  }

  /// All exercise ids in the plan, in file order.
  Iterable<String> get exerciseIds => _exercises.keys;
}

class WeekEntry {
  const WeekEntry({
    required this.week,
    this.name,
    this.schedule,
    this.exercises = const {},
  });

  factory WeekEntry.fromJson(Map<String, Object?> json) => WeekEntry(
    week: (json['week']! as num).toInt(),
    name: json['name'] as String?,
    schedule: json['schedule'] == null
        ? null
        : Plan._schedule(json['schedule']),
    exercises: {
      for (final e
          in (json['exercises'] as Map<String, Object?>? ?? const {}).entries)
        e.key: Map<String, Object?>.from(e.value! as Map),
    },
  );

  final int week;
  final String? name;
  final Map<String, String>? schedule;
  final Map<String, Map<String, Object?>> exercises;
}

class WeekPlan {
  const WeekPlan({
    required this.number,
    required this.name,
    required this.schedule,
    required this.overrides,
  });

  final int number;
  final String name;
  final Map<String, String> schedule;
  final Map<String, Map<String, Object?>> overrides;

  /// "Week 3", or "Before week 1".
  String get label => number >= 1 ? 'Week $number' : name;
}

enum SessionKind { circuit, blocks }

class SessionDef {
  const SessionDef({
    required this.id,
    required this.title,
    required this.kind,
    required this.summary,
    required this.exerciseIds,
    required this.rounds,
    required this.blocks,
  });

  factory SessionDef.fromJson(String id, Map<String, Object?> json) =>
      SessionDef(
        id: id,
        title: json['title']! as String,
        kind: json['kind'] == 'circuit'
            ? SessionKind.circuit
            : SessionKind.blocks,
        summary: json['summary'] as String? ?? '',
        exerciseIds: [
          for (final e in (json['exercises'] as List<Object?>? ?? const []))
            e! as String,
        ],
        rounds: (json['rounds'] as num?)?.toInt() ?? 3,
        blocks: [
          for (final b in (json['blocks'] as List<Object?>? ?? const []))
            SessionBlock.fromJson(b! as Map<String, Object?>),
        ],
      );

  final String id;
  final String title;
  final SessionKind kind;
  final String summary;
  final List<String> exerciseIds;

  /// Planned rounds for a circuit.
  final int rounds;
  final List<SessionBlock> blocks;

  bool get isCircuit => kind == SessionKind.circuit;

  /// "15 min walk, 30 min run, 15 min walk"
  String get blocksText =>
      blocks.map((b) => '${b.duration} ${b.label.toLowerCase()}').join(', ');

  /// How a missed session reads in the export: "run", "easy walk",
  /// "Strength A".
  String get shortLabel => isCircuit
      ? title
      : title.toLowerCase().replaceAll(RegExp(r'\s+block$'), '');
}

class SessionBlock {
  const SessionBlock({required this.label, required this.duration});

  factory SessionBlock.fromJson(Map<String, Object?> json) => SessionBlock(
    label: json['label']! as String,
    duration: json['duration']! as String,
  );

  final String label;
  final String duration;
}

class ExerciseDef {
  const ExerciseDef({
    required this.id,
    required this.name,
    required this.dose,
    required this.logName,
    required this.logShort,
    this.target,
    this.timer,
    this.finisher = false,
    this.cues = const [],
    this.video,
    this.videoCredit,
    this.formGuide,
  });

  factory ExerciseDef.fromJson(String id, Map<String, Object?> json) {
    final log = json['log'] as Map<String, Object?>? ?? const {};
    final name = json['name']! as String;
    final video = json['video'] as Map<String, Object?>?;
    final src = video?['src'] as String?;
    return ExerciseDef(
      id: id,
      name: name,
      dose: json['dose'] as String? ?? '',
      logName: log['name'] as String? ?? name,
      logShort: log['short'] as String? ?? name.toLowerCase(),
      target: (log['target'] as num?)?.toInt(),
      timer: (json['timer'] as num?)?.toInt(),
      finisher: json['finisher'] == true,
      cues: [
        for (final c in (json['cues'] as List<Object?>? ?? const []))
          c! as String,
      ],
      // exercises.json's "videos/x.mp4" is bundled as "assets/videos/x.mp4".
      video: src == null ? null : 'assets/$src',
      videoCredit: video?['credit'] as String?,
      formGuide: json['musclewiki'] as String?,
    );
  }

  final String id;

  /// The full name on the workout screen: "Reverse lunge, dumbbell in one hand".
  final String name;

  /// "12 per leg", "45 s".
  final String dose;

  /// The name used in the log and the export: "Reverse lunge".
  final String logName;

  /// The one-word label in the export's Effort line: "lunge".
  final String logShort;

  /// Reps (or seconds, for a held exercise) to offer when nothing was logged
  /// last time. Null when the dose isn't a fixed number, as for push-ups.
  final int? target;

  /// Seconds, for held exercises such as the plank.
  final int? timer;

  /// Shown with a "Finisher" tag beside its name.
  final bool finisher;

  /// The number an empty round shows faintly, and takes when that round is
  /// marked done: last time's value for the round, else [target].
  int? suggestionFor(int round, List<int?>? lastTime) {
    if (lastTime != null && round < lastTime.length) {
      final last = lastTime[round];
      if (last != null) return last;
    }
    return target;
  }

  /// How to do it, one line each.
  final List<String> cues;

  /// The bundled demo clip, an asset path, or null.
  final String? video;
  final String? videoCredit;

  /// The exercise's MuscleWiki page. Their clips may be shared only with a
  /// link back, so the workout screen shows it under the clip.
  final String? formGuide;

  /// Held exercises are logged in seconds.
  bool get isTimed => timer != null;
  String get unit => isTimed ? 's' : 'reps';
}
