import 'dart:io';

import 'package:diet_exercise/core/clock.dart';
import 'package:diet_exercise/core/day.dart';
import 'package:diet_exercise/data/database.dart';
import 'package:diet_exercise/data/repositories/food_repository.dart';
import 'package:diet_exercise/data/repositories/log_repository.dart';
import 'package:diet_exercise/data/repositories/photo_repository.dart';
import 'package:diet_exercise/features/checkin/checkin_cubit.dart';
import 'package:diet_exercise/features/progress/progress_cubit.dart';
import 'package:diet_exercise/features/week/week_page.dart';
import 'package:diet_exercise/features/workout/workout_page.dart';
import 'package:diet_exercise/ui/theme.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../helpers.dart';

void main() {
  // Friday 4 Dec 2026 is Strength B: lunge, row, RDL, side plank, curl.
  final friday = Day(2026, 12, 4);

  group('WorkoutPage', () {
    late AppDatabase db;
    late FixedClock clock;
    late CheckInCubit cubit;

    Future<void> open(WidgetTester tester) async {
      await tester.runAsync(() async {
        db = memoryDb();
        clock = FixedClock(DateTime(2026, 12, 4, 7));
        final foods = FoodRepository(db, clock: clock);
        await foods.seedIfEmpty();
        cubit = CheckInCubit(
          logs: LogRepository(db, clock: clock),
          foods: foods,
          plan: plan,
          targets: targets,
          profile: profile,
          day: friday,
          clock: clock,
        );
        await cubit.load();
      });
      await tester.binding.setSurfaceSize(const Size(430, 932));
      await tester.pumpWidget(
        MaterialApp(
          theme: buildTheme(),
          home: BlocProvider.value(
            value: cubit,
            child: WorkoutPage(
              restSeconds: 60,
              clock: clock,
              demoVideos: false,
            ),
          ),
        ),
      );
      await tester.pump();
    }

    Future<void> close(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(() async {
        await cubit.close();
        await db.close();
      });
      await tester.binding.setSurfaceSize(null);
    }

    Future<void> tap(WidgetTester tester, Finder f) async {
      await tester.tap(f);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('one exercise per page with cues, then a hold timer that '
        'counts down and says when time is up', (tester) async {
      await open(tester);
      expect(find.text('Strength B'), findsOneWidget);
      expect(find.text('EXERCISE 1 OF 5'), findsOneWidget);
      expect(find.text('Round 1 of 3'), findsOneWidget);
      expect(find.text('Rest 60 s'), findsOneWidget);

      for (var i = 0; i < 3; i++) {
        await tap(tester, find.text('Next'));
      }
      expect(find.text('EXERCISE 4 OF 5'), findsOneWidget);
      expect(find.text('TIMER'), findsOneWidget);
      expect(find.text('0:30'), findsOneWidget);

      await tester.tap(find.text('Start'));
      await tester.pump();
      expect(find.text('HOLD'), findsOneWidget);
      clock.moment = clock.moment.add(const Duration(seconds: 12));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('0:18'), findsOneWidget);

      await tester.tap(find.text('Stop'));
      await tester.pump();
      expect(find.text('STOPPED'), findsOneWidget);
      clock.moment = clock.moment.add(const Duration(seconds: 20));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('0:18'), findsOneWidget);

      await tester.tap(find.text('Start'));
      await tester.pump();
      clock.moment = clock.moment.add(const Duration(seconds: 19));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('TIME\'S UP'), findsOneWidget);
      expect(find.text('0:00'), findsOneWidget);

      await tester.tap(find.text('Reset'));
      await tester.pump();
      expect(find.text('0:30'), findsOneWidget);
      await close(tester);
    });

    testWidgets('the curl that closes Strength B carries the Finisher tag', (
      tester,
    ) async {
      await open(tester);
      expect(find.text('EXERCISE 1 OF 5'), findsOneWidget);
      expect(find.text('Finisher'), findsNothing);

      for (var i = 0; i < 4; i++) {
        await tap(tester, find.text('Next'));
      }
      expect(find.text('EXERCISE 5 OF 5'), findsOneWidget);
      expect(find.text('Concentration curl'), findsOneWidget);
      expect(find.text('Finisher'), findsOneWidget);
      await close(tester);
    });

    testWidgets('logging on the page is the check-in; "Round done" counts '
        'the round, starts the rest and goes back to the first exercise', (
      tester,
    ) async {
      await open(tester);
      // The outlined round-1 cell offers the target: one tap takes it.
      await tap(tester, find.text('12').first);
      var view = (cubit.state as CheckInReady).view;
      expect(view.snapshot.exerciseLog('reverse-lunge')!.reps, [12]);
      // Logging raised the day's count, but the screen stays on round 1.
      expect(find.text('Round 1 of 3'), findsOneWidget);

      for (var i = 0; i < 4; i++) {
        await tap(tester, find.text('Next'));
      }
      expect(find.text('Round done'), findsOneWidget);
      await tap(tester, find.text('Round done'));
      view = (cubit.state as CheckInReady).view;
      expect(view.snapshot.roundsDone, 1);
      expect(find.text('Round 2 of 3'), findsOneWidget);
      expect(find.text('EXERCISE 1 OF 5'), findsOneWidget);
      expect(find.text('1:00'), findsOneWidget);
      expect(find.text('Resting · tap to stop'), findsOneWidget);

      clock.moment = clock.moment.add(const Duration(seconds: 61));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Rest over'), findsOneWidget);
      clock.moment = clock.moment.add(const Duration(seconds: 7));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Rest 60 s'), findsOneWidget);

      // Rounds 2 and 3, then Finish.
      for (var round = 2; round <= 3; round++) {
        for (var i = 0; i < 4; i++) {
          await tap(tester, find.text('Next'));
        }
        await tap(tester, find.text('Round done'));
        // Stop the rest so the next round starts at once.
        if (find.text('Resting · tap to stop').evaluate().isNotEmpty) {
          await tap(tester, find.text('Resting · tap to stop'));
        }
      }
      view = (cubit.state as CheckInReady).view;
      expect(view.snapshot.roundsDone, 3);
      // Every round is logged for every exercise, at the numbers the cells
      // showed, though only one cell was ever tapped.
      for (final ex in view.exercises) {
        final shown = ex.target;
        expect(view.snapshot.exerciseLog(ex.id)?.reps, [shown, shown, shown]);
      }
      expect(find.text('All 3 rounds done'), findsOneWidget);
      expect(find.text('Finish'), findsOneWidget);
      await close(tester);
    });
  });

  group('screens behind the check-in', () {
    late AppDatabase db;
    late LogRepository logs;
    final clock = FixedClock(DateTime(2026, 12, 10, 9));

    setUp(() {
      db = memoryDb();
      logs = LogRepository(db, clock: clock);
    });
    tearDown(() => db.close());

    Future<void> strengthB(Day day, {int lunge = 12, int rounds = 3}) async {
      await logs.chooseSession(day, 'strength-b');
      for (final id in plan.sessions['strength-b']!.exerciseIds) {
        for (var r = 0; r < rounds; r++) {
          await logs.setReps(
            day,
            'strength-b',
            id,
            r,
            id == 'reverse-lunge' ? lunge : 10,
          );
        }
      }
    }

    test('the week shows done, missed, rest and upcoming days', () async {
      // Week of 7 Dec: Mon strength done, Tue run missed, Wed half done.
      await logs.chooseSession(Day(2026, 12, 7), 'strength-a');
      for (final id in plan.sessions['strength-a']!.exerciseIds) {
        for (var r = 0; r < 3; r++) {
          await logs.setReps(Day(2026, 12, 7), 'strength-a', id, r, 10);
        }
      }
      await logs.setReps(Day(2026, 12, 9), 'strength-b', 'one-arm-row', 0, 9);

      final cubit = WeekCubit(logs, plan, Day(2026, 12, 10));
      addTearDown(cubit.close);
      await cubit.show(Day(2026, 12, 10));
      final s = cubit.state as WeekReady;
      expect(s.monday, Day(2026, 12, 7));
      expect(
        [for (final d in s.days) d.status],
        [
          DayStatus.done,
          DayStatus.missed,
          DayStatus.partial,
          DayStatus.upcoming,
          DayStatus.upcoming,
          DayStatus.upcoming,
          DayStatus.upcoming,
        ],
      );
      expect(s.days[1].session?.id, 'run');

      // Nothing before the first tracked day counts as missed.
      final late = WeekCubit(
        logs,
        plan,
        Day(2026, 12, 10),
        firstDay: Day(2026, 12, 9),
      );
      addTearDown(late.close);
      await late.show(Day(2026, 12, 10));
      expect((late.state as WeekReady).days[1].status, DayStatus.beforeStart);
    });

    test('progress: weight averages, a new best and the photo days', () async {
      final root = await Directory.systemTemp.createTemp('progress-test');
      addTearDown(() => root.delete(recursive: true));
      final photos = PhotoRepository(
        () async => Directory(p.join(root.path, 'photos')),
        exclude: (_) async {},
      );
      await photos.save(
        Day(2026, 12, 2),
        Pose.front,
        File(p.join(root.path, 'x.jpg'))..writeAsBytesSync([1]),
      );
      await logs.updateDay(
        Day(2026, 12, 2),
        const DayLogsCompanion(weightKg: Value(81.0)),
      );
      await logs.updateDay(
        Day(2026, 12, 3),
        const DayLogsCompanion(weightKg: Value(80.0)),
      );
      // Health weight counts when nothing was typed.
      await logs.updateDay(
        Day(2026, 12, 9),
        const DayLogsCompanion(healthWeightKg: Value(79.0)),
      );
      await strengthB(Day(2026, 12, 4), lunge: 12);
      await strengthB(Day(2026, 12, 9), lunge: 14);

      final cubit = ProgressCubit(
        logs: logs,
        photos: photos,
        plan: plan,
        profile: profile,
        clock: clock,
      );
      addTearDown(cubit.close);
      await cubit.load();
      final v = (cubit.state as ProgressReady).view;
      expect(v.weight.first.value, 81.0);
      expect(v.weight.last.day, Day(2026, 12, 10));
      expect(v.weight.last.value, 79.0); // 2 and 3 Dec are out of the window
      final lunge = v.bests.firstWhere((b) => b.name == 'Reverse lunge');
      expect(lunge.best.value, 14);
      expect(lunge.best.previous, 12);
      expect(lunge.isNew, isTrue);
      expect(v.photoDays, [Day(2026, 12, 2)]);
      expect(v.weeks.map((w) => w.monday), [
        Day(2026, 11, 30),
        Day(2026, 12, 7),
      ]);
    });
  });
}
