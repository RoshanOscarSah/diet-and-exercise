import 'package:drift/drift.dart';

import '../../content/plan.dart';
import '../../core/clock.dart';
import '../../core/day.dart';
import '../../core/ids.dart';
import '../../logic/day_snapshot.dart';
import '../../logic/sessions_history.dart';
import '../database.dart';

/// Reads and writes the daily log: body, sleep, session, food, missed
/// sessions. Every write stamps `updatedAt`, which backup merges compare.
class LogRepository {
  LogRepository(this._db, {this.clock = const Clock()});

  final AppDatabase _db;
  final Clock clock;

  DateTime get _now => clock.now().toUtc();

  // ── Reading ──────────────────────────────────────────────

  Future<DaySnapshot> snapshot(Day day) async =>
      (await snapshots(day, day)).single;

  /// One snapshot per day from [from] to [to], both included.
  Future<List<DaySnapshot>> snapshots(Day from, Day to) async {
    final a = from.key;
    final b = to.key;
    final logs = await (_db.select(
      _db.dayLogs,
    )..where((t) => t.date.isBetweenValues(a, b))).get();
    final sessions = await (_db.select(
      _db.sessionLogs,
    )..where((t) => t.date.isBetweenValues(a, b))).get();
    final sessionIds = [for (final s in sessions) s.id];
    final exercises = sessionIds.isEmpty
        ? <ExerciseLog>[]
        : await (_db.select(
            _db.exerciseLogs,
          )..where((t) => t.sessionLogId.isIn(sessionIds))).get();
    final food =
        await (_db.select(_db.foodEntries)
              ..where((t) => t.date.isBetweenValues(a, b))
              ..orderBy([(t) => OrderingTerm.asc(t.eatenAt)]))
            .get();
    final missed = await (_db.select(
      _db.missedSessions,
    )..orderBy([(t) => OrderingTerm.asc(t.date)])).get();
    final missedByDay = {for (final m in missed) m.date: m};
    final weights = await _weightsUpTo(b);

    final logByDay = {for (final l in logs) l.date: l};
    final sessionByDay = {for (final s in sessions) s.date: s};
    return [
      for (final day in daysBetween(from, to))
        DaySnapshot(
          day: day,
          log: logByDay[day.key],
          session: sessionByDay[day.key],
          exercises: [
            for (final e in exercises)
              if (e.sessionLogId == sessionByDay[day.key]?.id) e,
          ],
          food: [
            for (final f in food)
              if (f.date == day.key) f,
          ],
          missedAnswered: [
            for (final m in missed)
              if (Day.of(m.answeredAt) == day) m,
          ],
          missedOn: missedByDay[day.key],
          latestWeightKg: _latestWeight(weights, day.key),
        ),
    ];
  }

  Future<List<(String, double)>> _weightsUpTo(String key) async {
    final rows =
        await (_db.select(_db.dayLogs)
              ..where(
                (t) =>
                    (t.weightKg.isNotNull() | t.healthWeightKg.isNotNull()) &
                    t.date.isSmallerOrEqualValue(key),
              )
              ..orderBy([(t) => OrderingTerm.asc(t.date)]))
            .get();
    return [for (final r in rows) (r.date, r.weight!)];
  }

  double? _latestWeight(List<(String, double)> weights, String key) {
    double? latest;
    for (final (date, kg) in weights) {
      if (date.compareTo(key) > 0) break;
      latest = kg;
    }
    return latest;
  }

  /// The most recent session of [sessionId] before [day], with its reps:
  /// "Last time: 7, 6, 5". Null if there is none.
  Future<LastTime?> lastTime(String sessionId, Day day) async {
    final session =
        await (_db.select(_db.sessionLogs)
              ..where(
                (t) =>
                    t.sessionId.equals(sessionId) &
                    t.date.isSmallerThanValue(day.key),
              )
              ..orderBy([(t) => OrderingTerm.desc(t.date)])
              ..limit(1))
            .getSingleOrNull();
    if (session == null) return null;
    final logs = await (_db.select(
      _db.exerciseLogs,
    )..where((t) => t.sessionLogId.equals(session.id))).get();
    return LastTime(
      day: Day.parse(session.date),
      reps: {for (final l in logs) l.exerciseId: l.reps},
      efforts: {for (final l in logs) l.exerciseId: l.effort},
    );
  }

  /// Every exercise's entered values by day, up to [to], for personal bests.
  Future<List<ExerciseDay>> exerciseHistory(Day to) async {
    final query = _db.select(_db.exerciseLogs).join([
      innerJoin(
        _db.sessionLogs,
        _db.sessionLogs.id.equalsExp(_db.exerciseLogs.sessionLogId),
      ),
    ])..where(_db.sessionLogs.date.isSmallerOrEqualValue(to.key));
    final rows = await query.get();
    return [
      for (final row in rows)
        ExerciseDay(
          Day.parse(row.readTable(_db.sessionLogs).date),
          row.readTable(_db.exerciseLogs).exerciseId,
          [for (final v in row.readTable(_db.exerciseLogs).reps) ?v],
        ),
    ];
  }

  /// The earliest day with a day log or a session, or null if none.
  Future<Day?> firstLoggedDay() async {
    final day =
        await (_db.select(_db.dayLogs)
              ..orderBy([(t) => OrderingTerm.asc(t.date)])
              ..limit(1))
            .getSingleOrNull();
    final session =
        await (_db.select(_db.sessionLogs)
              ..orderBy([(t) => OrderingTerm.asc(t.date)])
              ..limit(1))
            .getSingleOrNull();
    final keys = [?day?.date, ?session?.date]..sort();
    return keys.isEmpty ? null : Day.parse(keys.first);
  }

  /// The first waist measurement ever logged.
  Future<double?> firstWaistCm() async {
    final row =
        await (_db.select(_db.dayLogs)
              ..where((t) => t.waistCm.isNotNull())
              ..orderBy([(t) => OrderingTerm.asc(t.date)])
              ..limit(1))
            .getSingleOrNull();
    return row?.waistCm;
  }

  /// Days between [from] and [to] with a session entry of any kind.
  Future<Set<Day>> daysWithSessionEntry(Day from, Day to) async {
    final snaps = await snapshots(from, to);
    return {
      for (final s in snaps)
        if (s.hasSessionEntry) s.day,
    };
  }

  Future<Set<Day>> missedAskedDays() async {
    final rows = await _db.select(_db.missedSessions).get();
    return {for (final r in rows) Day.parse(r.date)};
  }

  // ── Day log ──────────────────────────────────────────────

  /// Writes the given fields of [day]'s log, creating the row if needed.
  /// Fields left absent in [fields] keep their values.
  Future<void> updateDay(Day day, DayLogsCompanion fields) async {
    await _db
        .into(_db.dayLogs)
        .insert(
          fields.copyWith(date: Value(day.key), updatedAt: Value(_now)),
          onConflict: DoUpdate((_) => fields.copyWith(updatedAt: Value(_now))),
        );
  }

  // ── Session ──────────────────────────────────────────────

  Future<SessionLog> _sessionRow(Day day, String sessionId) async {
    final existing = await (_db.select(
      _db.sessionLogs,
    )..where((t) => t.date.equals(day.key))).getSingleOrNull();
    if (existing != null) return existing;
    final row = SessionLogsCompanion.insert(
      id: newId(),
      date: day.key,
      sessionId: sessionId,
      updatedAt: _now,
    );
    await _db.into(_db.sessionLogs).insert(row);
    return (_db.select(
      _db.sessionLogs,
    )..where((t) => t.date.equals(day.key))).getSingle();
  }

  Future<void> _touchSession(String id) =>
      (_db.update(_db.sessionLogs)..where((t) => t.id.equals(id))).write(
        SessionLogsCompanion(updatedAt: Value(_now)),
      );

  /// Switches [day] to a different session. The old session's reps and
  /// efforts are removed, since they belong to other exercises.
  Future<void> chooseSession(Day day, String sessionId) =>
      _db.transaction(() async {
        final row = await _sessionRow(day, sessionId);
        if (row.sessionId == sessionId) return;
        await (_db.delete(
          _db.exerciseLogs,
        )..where((t) => t.sessionLogId.equals(row.id))).go();
        await (_db.update(
          _db.sessionLogs,
        )..where((t) => t.id.equals(row.id))).write(
          SessionLogsCompanion(
            sessionId: Value(sessionId),
            rounds: const Value(0),
            done: const Value(false),
            updatedAt: Value(_now),
          ),
        );
      });

  /// Sets the rounds count. Values in the rounds past it are cleared, typed
  /// or not: a round with values counts as done, so keeping them would put
  /// the count straight back.
  Future<void> setRounds(Day day, String sessionId, int rounds) =>
      _db.transaction(() async {
        final row = await _sessionRow(day, sessionId);
        final keep = rounds < 0 ? 0 : rounds;
        final exercises = await (_db.select(
          _db.exerciseLogs,
        )..where((t) => t.sessionLogId.equals(row.id))).get();
        for (final e in exercises) {
          if (e.reps.length <= keep) continue;
          final reps = e.reps.sublist(0, keep);
          while (reps.isNotEmpty && reps.last == null) {
            reps.removeLast();
          }
          await (_db.update(_db.exerciseLogs)..where(
                (t) =>
                    t.sessionLogId.equals(row.id) &
                    t.exerciseId.equals(e.exerciseId),
              ))
              .write(
                ExerciseLogsCompanion(
                  reps: Value(reps),
                  updatedAt: Value(_now),
                ),
              );
        }
        await (_db.update(
          _db.sessionLogs,
        )..where((t) => t.id.equals(row.id))).write(
          SessionLogsCompanion(rounds: Value(keep), updatedAt: Value(_now)),
        );
      });

  /// Marks [rounds] rounds done (never lowering the count) and fills every
  /// empty value in those rounds from [suggested]: exercise id to one
  /// suggestion per round, null where there is none. Values already entered
  /// stay as they are.
  Future<void> completeRounds(
    Day day,
    String sessionId,
    int rounds,
    Map<String, List<int?>> suggested,
  ) => _db.transaction(() async {
    final session = await _sessionRow(day, sessionId);
    for (final MapEntry(key: exerciseId, value: suggestions)
        in suggested.entries) {
      final existing = await _exerciseRow(session.id, exerciseId);
      final reps = [...?existing?.reps];
      var changed = false;
      for (var r = 0; r < rounds && r < suggestions.length; r++) {
        final s = suggestions[r];
        if (s == null) continue;
        while (reps.length <= r) {
          reps.add(null);
        }
        if (reps[r] == null) {
          reps[r] = s;
          changed = true;
        }
      }
      if (!changed) continue;
      await _db
          .into(_db.exerciseLogs)
          .insertOnConflictUpdate(
            ExerciseLogsCompanion.insert(
              sessionLogId: session.id,
              exerciseId: exerciseId,
              reps: reps,
              effort: Value(existing?.effort),
              updatedAt: _now,
            ),
          );
    }
    await (_db.update(
      _db.sessionLogs,
    )..where((t) => t.id.equals(session.id))).write(
      SessionLogsCompanion(
        rounds: Value(rounds > session.rounds ? rounds : session.rounds),
        updatedAt: Value(_now),
      ),
    );
  });

  Future<void> setDone(Day day, String sessionId, bool done) =>
      _db.transaction(() async {
        final row = await _sessionRow(day, sessionId);
        await (_db.update(
          _db.sessionLogs,
        )..where((t) => t.id.equals(row.id))).write(
          SessionLogsCompanion(done: Value(done), updatedAt: Value(_now)),
        );
      });

  /// Sets the value for [round] (0-based) of [exerciseId]; null clears it.
  /// Entering a value in a later round raises the rounds count to match.
  Future<void> setReps(
    Day day,
    String sessionId,
    String exerciseId,
    int round,
    int? value,
  ) => _db.transaction(() async {
    final session = await _sessionRow(day, sessionId);
    final existing = await _exerciseRow(session.id, exerciseId);
    final reps = [...?existing?.reps];
    while (reps.length <= round) {
      reps.add(null);
    }
    reps[round] = value;
    while (reps.isNotEmpty && reps.last == null) {
      reps.removeLast();
    }
    await _db
        .into(_db.exerciseLogs)
        .insertOnConflictUpdate(
          ExerciseLogsCompanion.insert(
            sessionLogId: session.id,
            exerciseId: exerciseId,
            reps: reps,
            effort: Value(existing?.effort),
            updatedAt: _now,
          ),
        );
    if (value != null && round + 1 > session.rounds) {
      await (_db.update(
        _db.sessionLogs,
      )..where((t) => t.id.equals(session.id))).write(
        SessionLogsCompanion(rounds: Value(round + 1), updatedAt: Value(_now)),
      );
    } else {
      await _touchSession(session.id);
    }
  });

  Future<void> setEffort(
    Day day,
    String sessionId,
    String exerciseId,
    Effort? effort,
  ) => _db.transaction(() async {
    final session = await _sessionRow(day, sessionId);
    final existing = await _exerciseRow(session.id, exerciseId);
    await _db
        .into(_db.exerciseLogs)
        .insertOnConflictUpdate(
          ExerciseLogsCompanion.insert(
            sessionLogId: session.id,
            exerciseId: exerciseId,
            reps: existing?.reps ?? const [],
            effort: Value(effort),
            updatedAt: _now,
          ),
        );
    await _touchSession(session.id);
  });

  Future<ExerciseLog?> _exerciseRow(String sessionLogId, String exerciseId) =>
      (_db.select(_db.exerciseLogs)..where(
            (t) =>
                t.sessionLogId.equals(sessionLogId) &
                t.exerciseId.equals(exerciseId),
          ))
          .getSingleOrNull();

  // ── Food ─────────────────────────────────────────────────

  /// One tap on a chip. [eatenAt] defaults to now; for a past day it is noon
  /// of that day, so the entry stays on the right date.
  Future<void> addFood(Day day, FoodItem item) {
    final now = clock.now();
    final eatenAt = Day.of(now) == day
        ? now
        : day.startLocal.add(const Duration(hours: 12));
    return _db
        .into(_db.foodEntries)
        .insert(
          FoodEntriesCompanion.insert(
            id: newId(),
            date: day.key,
            foodItemId: Value(item.id),
            name: item.shortName,
            proteinG: Value(item.proteinG),
            kcal: Value(item.kcal),
            eatenAt: eatenAt.toUtc(),
            updatedAt: _now,
          ),
        );
  }

  /// Food typed in rather than tapped on a chip, with its protein and
  /// calories if they are known. Without them the day is incomplete until
  /// they are added with [setFoodNumbers]. On a past day it takes this time
  /// of day, so several typed items keep the order they were entered in.
  Future<String> addTypedFood(
    Day day,
    String name, {
    double? proteinG,
    int? kcal,
  }) async {
    final now = clock.now().toLocal();
    final eatenAt = Day.of(now) == day
        ? now
        : day.startLocal.add(
            Duration(hours: now.hour, minutes: now.minute, seconds: now.second),
          );
    final id = newId();
    await _db
        .into(_db.foodEntries)
        .insert(
          FoodEntriesCompanion.insert(
            id: id,
            date: day.key,
            name: name,
            proteinG: Value(proteinG),
            kcal: Value(kcal),
            eatenAt: eatenAt.toUtc(),
            updatedAt: _now,
          ),
        );
    return id;
  }

  /// Sets (or clears, with null) the protein and calories of one food entry.
  Future<void> setFoodNumbers(String entryId, double? proteinG, int? kcal) =>
      (_db.update(_db.foodEntries)..where((t) => t.id.equals(entryId))).write(
        FoodEntriesCompanion(
          proteinG: Value(proteinG),
          kcal: Value(kcal),
          updatedAt: Value(_now),
        ),
      );

  Future<void> removeFood(String entryId) =>
      (_db.delete(_db.foodEntries)..where((t) => t.id.equals(entryId))).go();

  // ── Missed sessions ──────────────────────────────────────

  Future<void> answerMissed({
    required Day day,
    required String sessionId,
    MissedKind? kind,
    MissedReason? reason,
    String? note,
  }) => _db
      .into(_db.missedSessions)
      .insertOnConflictUpdate(
        MissedSessionsCompanion.insert(
          date: day.key,
          sessionId: sessionId,
          kind: Value(kind),
          reason: Value(reason),
          note: Value(note),
          answeredAt: _now,
          updatedAt: _now,
        ),
      );

  // ── Repairs ──────────────────────────────────────────────

  /// The day the "count = done" rule began: from build 1.0.0+2, raising the
  /// round count saves every empty cell in the counted rounds.
  static final countDoneRuleFrom = Day(2026, 12, 4);

  /// Applies the "count = done" rule to circuits logged before it existed
  /// ([countDoneRuleFrom]), which could count two rounds yet keep only the
  /// cells that were tapped: each empty cell in a counted round takes the
  /// number it showed (last time's value for that round, else the target).
  /// Values entered are kept, and exercises with no suggestion stay empty.
  /// Returns how many sessions were looked at.
  Future<int> repairCountedRounds(Plan plan) async {
    final sessions =
        await (_db.select(_db.sessionLogs)
              ..where((t) => t.date.isSmallerThanValue(countDoneRuleFrom.key))
              ..orderBy([(t) => OrderingTerm.asc(t.date)]))
            .get();
    var looked = 0;
    for (final s in sessions) {
      final def = plan.sessions[s.sessionId];
      if (def == null || !def.isCircuit) continue;
      final day = Day.parse(s.date);
      final rounds = (await snapshot(day)).roundsDone;
      if (rounds == 0) continue;
      final last = await lastTime(def.id, day);
      await completeRounds(day, def.id, rounds, {
        for (final ex in plan.exercisesFor(def, day))
          ex.id: [
            for (var r = 0; r < rounds; r++)
              ex.suggestionFor(r, last?.reps[ex.id]),
          ],
      });
      looked++;
    }
    return looked;
  }
}

/// The previous session of the same type, for "Last time: 7, 6, 5".
class LastTime {
  const LastTime({
    required this.day,
    required this.reps,
    required this.efforts,
  });

  final Day day;
  final Map<String, List<int?>> reps;
  final Map<String, Effort?> efforts;
}
