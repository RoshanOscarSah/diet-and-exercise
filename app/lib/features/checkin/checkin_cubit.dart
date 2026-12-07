import 'package:drift/drift.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../content/plan.dart';
import '../../content/targets.dart';
import '../../core/clock.dart';
import '../../core/day.dart';
import '../../core/safe_emit.dart';
import '../../data/database.dart';
import '../../data/repositories/food_repository.dart';
import '../../data/repositories/health_repository.dart';
import '../../data/repositories/log_repository.dart';
import '../../logic/day_export.dart';
import '../../logic/day_snapshot.dart';
import '../../logic/profile.dart';
import '../../logic/progress.dart';
import '../../logic/rules.dart';
import '../../logic/weekly_review.dart';

/// What happened to a missed session, as the missed-session sheet returns it.
typedef MissedAnswerFields = ({
  MissedKind kind,
  MissedReason? reason,
  String? note,
});

sealed class CheckInState {
  const CheckInState();
}

class CheckInLoading extends CheckInState {
  const CheckInLoading();
}

class CheckInFailed extends CheckInState {
  const CheckInFailed(this.message);

  final String message;
}

class CheckInReady extends CheckInState {
  const CheckInReady(this.view);

  final CheckInView view;
}

/// Everything the check-in screen shows for one day.
class CheckInView {
  const CheckInView({
    required this.day,
    required this.today,
    required this.week,
    required this.scheduled,
    required this.session,
    required this.allSessions,
    required this.exercises,
    required this.snapshot,
    required this.lastTime,
    required this.foods,
    required this.rules,
    required this.deficit,
    required this.previousNight,
    required this.latestWaistCm,
    required this.profile,
    required this.targets,
    this.bestBefore = const {},
  });

  final Day day;
  final Day today;
  final WeekPlan week;

  /// What the plan says for this day.
  final SessionDef? scheduled;

  /// The session being logged: the one already logged, else the scheduled one.
  final SessionDef? session;

  /// Every session in the plan, for "Change".
  final List<SessionDef> allSessions;
  final List<ExerciseDef> exercises;
  final DaySnapshot snapshot;
  final LastTime? lastTime;
  final List<FoodItem> foods;
  final List<RuleResult> rules;
  final double? deficit;

  /// Bed and wake time logged the day before, for "Same as last night".
  final (int, int)? previousNight;

  /// The most recent waist on or before this day, for the WHtR line.
  final double? latestWaistCm;
  final Profile profile;
  final Targets targets;

  /// Each exercise's best single round before this day, for "New best".
  final Map<String, int> bestBefore;

  bool get isToday => day == today;
  DayLog? get log => snapshot.log;
}

/// One day's check-in. Every change is saved at once; there is no Save button.
class CheckInCubit extends Cubit<CheckInState> with SafeEmit<CheckInState> {
  CheckInCubit({
    required this._logs,
    required this._foods,
    required this._plan,
    required this._targets,
    required this._profile,
    required this.day,
    this._clock = const Clock(),
    this._health,
  }) : super(const CheckInLoading());

  final LogRepository _logs;
  final FoodRepository _foods;
  final Plan _plan;
  final Targets _targets;
  Profile _profile;
  final Clock _clock;
  final HealthRepository? _health;
  final Day day;

  Day get _today => Day.of(_clock.now());

  void profileChanged(Profile profile) {
    _profile = profile;
    load();
  }

  /// Shows the day straight away, then reads Apple Health (if connected)
  /// and shows it again with what Health had.
  Future<void> start() async {
    await load();
    await refreshHealth();
  }

  /// Reads this day (and the night before it) from Apple Health again.
  Future<void> refreshHealth() async {
    final health = _health;
    if (health == null) return;
    if (await health.refresh(day)) await load();
  }

  Future<void> load() async {
    try {
      final snapshot = await _logs.snapshot(day);
      final previous = await _logs.snapshot(day.addDays(-1));
      final scheduled = _plan.sessionFor(day);
      final loggedId = snapshot.session?.sessionId;
      final session = loggedId != null
          ? _plan.sessions[loggedId] ?? scheduled
          : scheduled;
      final last = session == null
          ? null
          : await _logs.lastTime(session.id, day);
      final waists = await _logs.snapshots(day.addDays(-60), day);
      final latestWaist = [for (final s in waists) ?s.log?.waistCm].lastOrNull;
      final bests = bestsByExercise(
        await _logs.exerciseHistory(day.addDays(-1)),
      );
      final bed = previous.log?.sleep?.$1;
      final wake = previous.log?.sleep?.$2;
      safeEmit(
        CheckInReady(
          CheckInView(
            day: day,
            today: _today,
            week: _plan.weekPlanFor(day),
            scheduled: scheduled,
            session: session,
            allSessions: _plan.sessions.values.toList(),
            exercises: session == null
                ? const []
                : _plan.exercisesFor(session, day),
            snapshot: snapshot,
            lastTime: last,
            foods: await _foods.active(),
            rules: checkRules(
              snapshot: snapshot,
              scheduled: scheduled,
              profile: _profile,
              targets: _targets,
              today: _today,
            ),
            deficit: deficitFor(snapshot, _profile, _targets),
            previousNight: bed != null && wake != null ? (bed, wake) : null,
            latestWaistCm: latestWaist,
            profile: _profile,
            targets: _targets,
            bestBefore: {for (final b in bests.values) b.exerciseId: b.value},
          ),
        ),
      );
    } catch (e) {
      safeEmit(CheckInFailed('This day couldn\'t be loaded: $e'));
    }
  }

  Future<void> _save(Future<void> Function() write) async {
    try {
      await write();
    } finally {
      await load();
    }
  }

  CheckInView? get _view => switch (state) {
    CheckInReady(:final view) => view,
    _ => null,
  };

  String? get _sessionId => _view?.session?.id;

  // ── Session ──────────────────────────────────────────────

  Future<void> chooseSession(String sessionId) =>
      _save(() => _logs.chooseSession(day, sessionId));

  /// The rounds count. Raising it marks those rounds done (see
  /// [completeRounds]); lowering it clears the values in the rounds
  /// dropped, so the stepper's − undoes a +.
  Future<void> setRounds(int rounds) async {
    final view = _view;
    final id = _sessionId;
    if (view == null || id == null) return;
    if (rounds > view.snapshot.roundsDone) return completeRounds(rounds);
    await _save(() => _logs.setRounds(day, id, rounds));
  }

  /// Rounds 1 to [rounds] are done: every empty value in them takes the
  /// number it shows faintly (last time's, else the target), so the count
  /// and the log agree. Values typed or tapped already are kept, and
  /// exercises with no suggestion, such as push-ups, stay empty.
  ///
  /// Called whenever the count goes up: the stepper's +, the workout
  /// screen's "Round done", or a value typed into a later round.
  Future<void> completeRounds(int rounds) async {
    final view = _view;
    final id = _sessionId;
    if (view == null || id == null) return;
    await _save(
      () => _logs.completeRounds(day, id, rounds, _suggestions(view, rounds)),
    );
  }

  Map<String, List<int?>> _suggestions(CheckInView view, int rounds) => {
    for (final ex in view.exercises)
      ex.id: [
        for (var r = 0; r < rounds; r++)
          ex.suggestionFor(r, view.lastTime?.reps[ex.id]),
      ],
  };

  Future<void> setDone(bool done) async {
    final id = _sessionId;
    if (id != null) await _save(() => _logs.setDone(day, id, done));
  }

  /// Sets one round's value. A value in a round past the count raises the
  /// count, which marks the rounds up to it done (see [completeRounds]).
  Future<void> setReps(String exerciseId, int round, int? value) async {
    final view = _view;
    final id = _sessionId;
    if (view == null || id == null) return;
    final raises = value != null && round + 1 > view.snapshot.roundsDone;
    await _save(() async {
      await _logs.setReps(day, id, exerciseId, round, value);
      if (raises) {
        await _logs.completeRounds(
          day,
          id,
          round + 1,
          _suggestions(view, round + 1),
        );
      }
    });
  }

  /// Answers (or changes the answer to) what happened to this day's
  /// scheduled session: skipped, forgotten, or replaced by something else.
  Future<void> answerMissed(MissedAnswerFields answer) async {
    final scheduled = _view?.scheduled;
    if (scheduled == null) return;
    await _save(
      () => _logs.answerMissed(
        day: day,
        sessionId: scheduled.id,
        kind: answer.kind,
        reason: answer.reason,
        note: answer.note,
      ),
    );
  }

  Future<void> setEffort(String exerciseId, Effort? effort) async {
    final id = _sessionId;
    if (id != null) {
      await _save(() => _logs.setEffort(day, id, exerciseId, effort));
    }
  }

  // ── Day fields ───────────────────────────────────────────

  Future<void> _day(DayLogsCompanion fields) =>
      _save(() => _logs.updateDay(day, fields));

  Future<void> setWeight(double? kg) =>
      _day(DayLogsCompanion(weightKg: Value(kg)));
  Future<void> setWaist(double? cm) =>
      _day(DayLogsCompanion(waistCm: Value(cm)));
  Future<void> setMove(int? kcal) =>
      _day(DayLogsCompanion(moveKcal: Value(kcal)));
  Future<void> setBed(int? minute) =>
      _day(DayLogsCompanion(bedMinute: Value(minute)));
  Future<void> setWake(int? minute) =>
      _day(DayLogsCompanion(wakeMinute: Value(minute)));

  Future<void> setSleep(int bed, int wake) =>
      _day(DayLogsCompanion(bedMinute: Value(bed), wakeMinute: Value(wake)));

  Future<void> setHalfRice(bool? v) =>
      _day(DayLogsCompanion(halfRice: Value(v)));
  Future<void> setFried(bool? v) => _day(DayLogsCompanion(fried: Value(v)));
  Future<void> setAteOut(bool? v) => _day(DayLogsCompanion(ateOut: Value(v)));

  Future<void> setNote(String text) =>
      _day(DayLogsCompanion(note: Value(text.trim().isEmpty ? null : text)));

  // ── Food ─────────────────────────────────────────────────

  Future<void> addFood(FoodItem item) => _save(() => _logs.addFood(day, item));

  /// Typed food, with its numbers if known. Without them the day's totals
  /// are incomplete until they are added.
  Future<void> addTypedFood(String name, {double? proteinG, int? kcal}) =>
      _save(
        () => _logs.addTypedFood(day, name, proteinG: proteinG, kcal: kcal),
      );

  Future<void> setFoodNumbers(String entryId, double? proteinG, int? kcal) =>
      _save(() => _logs.setFoodNumbers(entryId, proteinG, kcal));
  Future<void> removeFood(String entryId) =>
      _save(() => _logs.removeFood(entryId));

  // ── Exports ──────────────────────────────────────────────

  /// The CHECK-IN block for this day.
  Future<String> dayText() async => buildDayExport(
    snapshot: await _logs.snapshot(day),
    plan: _plan,
    profile: _profile,
    targets: _targets,
  ).format();

  /// The CHECK-IN blocks for the 7 days ending on this day, oldest first.
  Future<String> weekText() async {
    final snaps = await _logs.snapshots(day.addDays(-6), day);
    return [
      for (final s in snaps)
        buildDayExport(
          snapshot: s,
          plan: _plan,
          profile: _profile,
          targets: _targets,
        ).format(),
    ].join('\n\n');
  }

  /// The WEEKLY REVIEW block for the 7 days ending on this day.
  Future<String> weeklyReviewText() async => formatWeeklyReview(
    week: await _logs.snapshots(day.addDays(-6), day),
    previousWeek: await _logs.snapshots(day.addDays(-13), day.addDays(-7)),
    exerciseHistory: await _logs.exerciseHistory(day),
    startWaistCm: await _logs.firstWaistCm(),
    plan: _plan,
    profile: _profile,
    targets: _targets,
    today: _today,
  );
}
