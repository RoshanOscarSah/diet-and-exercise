import 'package:flutter_bloc/flutter_bloc.dart';

import '../../content/plan.dart';
import '../../core/clock.dart';
import '../../core/day.dart';
import '../../core/safe_emit.dart';
import '../../data/database.dart';
import '../../data/repositories/log_repository.dart';
import '../../data/repositories/photo_repository.dart';
import '../../logic/day_snapshot.dart';
import '../../logic/profile.dart';
import '../../logic/progress.dart';
import '../../logic/sessions_history.dart';

sealed class ProgressState {
  const ProgressState();
}

class ProgressLoading extends ProgressState {
  const ProgressLoading();
}

class ProgressFailed extends ProgressState {
  const ProgressFailed(this.message);

  final String message;
}

class ProgressReady extends ProgressState {
  const ProgressReady(this.view);

  final ProgressView view;
}

/// One exercise's best, as the Progress screen lists it.
class BestRow {
  const BestRow({
    required this.name,
    required this.best,
    required this.unit,
    required this.isNew,
  });

  final String name;
  final ExerciseBest best;
  final String unit;

  /// Set in the last 7 days, beating an earlier best.
  final bool isNew;
}

class ProgressView {
  const ProgressView({
    required this.today,
    required this.weight,
    required this.waist,
    required this.firstWeight,
    required this.firstWaist,
    required this.weeks,
    required this.streak,
    required this.bests,
    required this.photoDays,
  });

  final Day today;

  /// 7-day rolling averages.
  final List<ChartPoint> weight;
  final List<ChartPoint> waist;

  /// The first average, for "since 2 Dec".
  final ChartPoint? firstWeight;
  final ChartPoint? firstWaist;

  /// Sessions per week, oldest first, at most the last 8 weeks.
  final List<WeekCount> weeks;

  /// Scheduled sessions completed in a row.
  final int streak;
  final List<BestRow> bests;
  final List<Day> photoDays;
}

/// The Progress screen: trends, sessions per week, streak, bests.
class ProgressCubit extends Cubit<ProgressState> with SafeEmit<ProgressState> {
  ProgressCubit({
    required this._logs,
    required this._photos,
    required this._plan,
    required this._profile,
    this._clock = const Clock(),
  }) : super(const ProgressLoading());

  final LogRepository _logs;
  final PhotoRepository _photos;
  final Plan _plan;
  final Profile _profile;
  final Clock _clock;

  Future<void> load() async {
    try {
      final today = Day.of(_clock.now());
      final first = await _logs.firstLoggedDay();
      final from = first != null && first.isBefore(_profile.startDate)
          ? first
          : _profile.startDate;
      final snaps = from.isAfter(today)
          ? <DaySnapshot>[]
          : await _logs.snapshots(from, today);

      final weight = rollingAverage([
        for (final s in snaps)
          if (s.log?.weight case final kg?) ChartPoint(s.day, kg),
      ], until: today);
      final waist = rollingAverage([
        for (final s in snaps)
          if (s.log?.waistCm case final cm?) ChartPoint(s.day, cm),
      ], until: today);

      // Sessions count from the plan's first day: days before it were never
      // scheduled, even when a weight was logged on them.
      final planDays = [
        for (final s in snaps)
          if (!s.day.isBefore(_profile.startDate))
            PlanDay(
              day: s.day,
              scheduled: _plan.sessionFor(s.day) != null,
              completed: completesScheduled(s, _plan.sessionFor(s.day)),
              trained: s.hasSessionEntry,
            ),
      ];
      final weeks = sessionsPerWeek(planDays);

      final bests = bestsByExercise(await _logs.exerciseHistory(today));
      final week = _plan.weekPlanFor(today);
      final rows = <BestRow>[
        for (final id in _plan.exerciseIds)
          if (bests[id] case final b?)
            if (_plan.exercise(id, week) case final ex?)
              BestRow(
                name: ex.logName,
                best: b,
                unit: ex.isTimed ? ' s' : '',
                isNew: b.previous != null && b.day.daysUntil(today) < 7,
              ),
      ];

      safeEmit(
        ProgressReady(
          ProgressView(
            today: today,
            weight: weight,
            waist: waist,
            firstWeight: weight.firstOrNull,
            firstWaist: waist.firstOrNull,
            weeks: weeks.length > 8 ? weeks.sublist(weeks.length - 8) : weeks,
            streak: currentStreak(planDays, today),
            bests: rows,
            photoDays: await _photos.setDays(),
          ),
        ),
      );
    } catch (e) {
      safeEmit(ProgressFailed('Progress couldn\'t be loaded: $e'));
    }
  }
}
