import 'package:diet_exercise/app/app_cubit.dart';
import 'package:diet_exercise/core/day.dart';
import 'package:diet_exercise/data/database.dart';
import 'package:diet_exercise/data/repositories/settings_repository.dart';
import 'package:diet_exercise/features/checkin/home_page.dart';
import 'package:diet_exercise/features/checkin/session_section.dart';
import 'package:diet_exercise/features/workout/workout_page.dart';
import 'package:diet_exercise/logic/day_snapshot.dart';
import 'package:diet_exercise/logic/health_day.dart';
import 'package:diet_exercise/logic/profile.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../app_harness.dart';

/// The check-in's sections, used the way they are on the phone: the
/// session (rounds, reps, effort, changing it, what happened on a missed
/// day), body, sleep, food, diet, the note, the rules and the copy buttons.
/// All numbers are made up.
void main() {
  // Monday 7 Dec 2026, 9 am: Strength A is scheduled. The plan started
  // Wednesday 2 Dec, also Strength A.
  final monday = Day(2026, 12, 7);
  final sunday = Day(2026, 12, 6);
  final wednesday = Day(2026, 12, 2);
  final someone = Profile(
    heightCm: 170,
    age: 35,
    sex: Sex.male,
    startDate: wednesday,
  );

  late TestApp t;
  late AppCubit app;

  Future<void> open(
    WidgetTester tester, {
    Future<void> Function()? data,
  }) async {
    await phoneSize(tester);
    await tester.runAsync(() async {
      t = await TestApp.open(DateTime(2026, 12, 7, 9));
      await t.settings.saveProfile(someone);
      await t.settings.setMeta(
        SettingsRepository.photosSnoozedUntil,
        Day(2027, 1, 31).key,
      );
      await data?.call();
      app = await t.start();
    });
    await tester.pumpWidget(t.wrap(app, const HomePage()));
    await settleUntil(tester, () => find.text('PROTEIN').evaluate().isNotEmpty);
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() async {
      await app.close();
      await t.close();
    });
  }

  Future<DaySnapshot> snap(WidgetTester tester, Day day) async =>
      (await tester.runAsync(() => t.logs.snapshot(day)))!;

  /// Moves the check-in until [f] is built, then brings it into view. It
  /// moves the list itself rather than dragging, which a text box under the
  /// finger would take.
  Future<void> scrollTo(WidgetTester tester, Finder f) async {
    final position = tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position;
    if (f.evaluate().isEmpty) {
      position.jumpTo(0);
      await tester.pump();
    }
    for (var i = 0; i < 60 && f.evaluate().isEmpty; i++) {
      position.jumpTo(
        (position.pixels + 200).clamp(0, position.maxScrollExtent),
      );
      await tester.pump();
    }
    await tester.ensureVisible(f.first);
    await tester.pumpAndSettle();
  }

  /// Scrolls [f] into view and taps it.
  Future<void> tapOn(WidgetTester tester, Finder f) async {
    await scrollTo(tester, f);
    await tapAndSettle(tester, f);
  }

  Finder sheet(String label) =>
      find.descendant(of: find.byType(BottomSheet), matching: find.text(label));

  /// Types [digits] on the number pad, then Done.
  Future<void> pad(WidgetTester tester, String digits) async {
    for (final k in digits.split('')) {
      await tapAndSettle(tester, sheet(k));
    }
    await tapAndSettle(tester, sheet('Done'));
  }

  Finder exercise(String name) =>
      find.ancestor(of: find.text(name), matching: find.byType(ExerciseRow));

  /// The cell for round [n] (from 1) of [name].
  Finder cell(String name, int n) => find.ancestor(
    of: find.descendant(of: exercise(name), matching: find.text('R$n')),
    matching: find.byType(InkWell),
  );

  /// The Text shown in [name]'s cell for round [n].
  String cellText(WidgetTester tester, String name, int n) => tester
      .widget<Text>(
        find.descendant(of: cell(name, n), matching: find.byType(Text)).first,
      )
      .data!;

  Finder textButton(String label) => find.widgetWithText(TextButton, label);

  group('session', () {
    testWidgets('today\'s circuit: a tapped empty cell takes the number it '
        'shows, a filled one opens the pad, and the count follows', (
      tester,
    ) async {
      await open(tester);
      expect(find.text('Strength A'), findsOneWidget);
      expect(find.text('3 rounds · first time logged'), findsOneWidget);
      expect(find.text('Start workout'), findsOneWidget);

      await scrollTo(tester, cell('Goblet squat', 1));
      expect(cellText(tester, 'Goblet squat', 1), '15');
      expect(cellText(tester, 'Push-ups', 1), '+');
      await scrollTo(tester, cell('Plank', 1));
      expect(cellText(tester, 'Plank', 1), '45s');

      // Taking the squat's 15 counts round 1 done and fills the rest of it.
      await tapOn(tester, cell('Goblet squat', 1));
      await settleUntil(
        tester,
        () => find.text('1 of 3 rounds').evaluate().isNotEmpty,
      );
      var s = await snap(tester, monday);
      expect(s.roundsDone, 1);
      expect(s.exerciseLog('goblet-squat')!.reps, [15]);
      expect(s.exerciseLog('one-arm-overhead-press')!.reps, [12]);
      expect(s.exerciseLog('plank')!.reps, [45]);
      // Push-ups have no target: they wait to be typed.
      expect(s.exerciseLog('push-up'), isNull);

      // A filled cell opens the pad on its value.
      await tapOn(tester, cell('Goblet squat', 1));
      expect(sheet('Goblet squat, round 1'), findsOneWidget);
      expect(sheet('15 reps'), findsOneWidget);
      await pad(tester, '18');
      await tapOn(tester, cell('Push-ups', 1));
      await pad(tester, '20');
      await tapOn(tester, cell('Plank', 1));
      expect(sheet('Seconds held'), findsOneWidget);
      await tapAndSettle(tester, sheet('Clear'));
      // Closing the pad without a choice keeps the value.
      await tapOn(tester, cell('Concentration curl', 1));
      await tester.tapAt(const Offset(200, 40));
      await settle(tester);

      s = await snap(tester, monday);
      expect(s.exerciseLog('goblet-squat')!.reps, [18]);
      expect(s.exerciseLog('push-up')!.reps, [20]);
      expect(s.exerciseLog('plank')!.reps.whereType<int>(), isEmpty);
      expect(s.exerciseLog('concentration-curl')!.reps, [12]);

      // Effort: a tap sets it, a second tap clears it.
      final failure = find.descendant(
        of: exercise('Goblet squat'),
        matching: find.text('Hit failure'),
      );
      await tapOn(tester, failure);
      expect(
        (await snap(tester, monday)).exerciseLog('goblet-squat')!.effort,
        Effort.failure,
      );
      await tapOn(tester, failure);
      expect(
        (await snap(tester, monday)).exerciseLog('goblet-squat')!.effort,
        isNull,
      );

      // The stepper: + counts the next round done and fills it.
      await tapOn(tester, find.byTooltip('One round more'));
      await settleUntil(
        tester,
        () => find.text('2 of 3 rounds').evaluate().isNotEmpty,
      );
      expect((await snap(tester, monday)).exerciseLog('goblet-squat')!.reps, [
        18,
        15,
      ]);
      // − takes the round back off and clears what + filled in.
      await tapOn(tester, find.byTooltip('One round fewer'));
      await settleUntil(
        tester,
        () => find.text('1 of 3 rounds').evaluate().isNotEmpty,
      );
      expect((await snap(tester, monday)).exerciseLog('goblet-squat')!.reps, [
        18,
      ]);
      await scrollTo(tester, cell('Goblet squat', 2));
      expect(cellText(tester, 'Goblet squat', 2), '15');
      await scrollTo(tester, find.text('Carry on with the workout'));

      await close(tester);
    });

    testWidgets('with an earlier Strength A logged, its numbers show as last '
        'time and best, and beating the best says so', (tester) async {
      await open(
        tester,
        data: () async {
          for (final (round, reps) in [12, 11, 10].indexed) {
            await t.logs.setReps(
              wednesday,
              'strength-a',
              'goblet-squat',
              round,
              reps,
            );
          }
        },
      );
      expect(find.text('Last Strength A: Wed 2 Dec'), findsOneWidget);
      await scrollTo(tester, find.text('Last time: 12, 11, 10'));
      expect(
        find.descendant(
          of: exercise('Goblet squat'),
          matching: find.text('Best: 12'),
        ),
        findsOneWidget,
      );
      expect(cellText(tester, 'Goblet squat', 2), '11');

      await tapOn(tester, cell('Goblet squat', 1));
      await tapOn(tester, cell('Goblet squat', 1));
      await pad(tester, '14');
      await settleUntil(
        tester,
        () => find.text('New best: 14 (was 12)').evaluate().isNotEmpty,
      );

      await close(tester);
    });

    testWidgets('changing the session: the list marks the scheduled and '
        'current one, and logged reps are only dropped after asking', (
      tester,
    ) async {
      await open(tester);
      await tapOn(tester, cell('Goblet squat', 1));

      await tapAndSettle(tester, textButton('Change'));
      expect(find.text('Which session?'), findsOneWidget);
      expect(
        find.descendant(
          of: find.widgetWithText(ListTile, 'Strength A'),
          matching: find.text('Scheduled'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.widgetWithText(ListTile, 'Strength A'),
          matching: find.byIcon(Icons.check),
        ),
        findsOneWidget,
      );

      await tapAndSettle(tester, find.text('Run block'));
      expect(find.text('Change session?'), findsOneWidget);
      await tapAndSettle(tester, find.text('Keep'));
      expect(find.text('Strength A'), findsOneWidget);
      expect((await snap(tester, monday)).session!.sessionId, 'strength-a');

      // Picking the one already chosen does nothing.
      await tapAndSettle(tester, textButton('Change'));
      await tapAndSettle(tester, find.widgetWithText(ListTile, 'Strength A'));
      expect(find.text('Change session?'), findsNothing);

      await tapAndSettle(tester, textButton('Change'));
      await tapAndSettle(tester, find.text('Run block'));
      await tapAndSettle(
        tester,
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Change'),
        ),
      );
      await settleUntil(
        tester,
        () => find.text('Scheduled: Strength A').evaluate().isNotEmpty,
      );
      expect(find.text('Run block'), findsOneWidget);
      expect(find.text('15 min walk, 30 min run, 15 min walk'), findsOneWidget);
      expect((await snap(tester, monday)).exercises, isEmpty);

      await tapOn(tester, find.text('Mark done'));
      await settleUntil(
        tester,
        () => find.widgetWithText(FilledButton, 'Done').evaluate().isNotEmpty,
      );
      expect((await snap(tester, monday)).session!.done, isTrue);
      await tapOn(tester, find.widgetWithText(FilledButton, 'Done'));
      await settleUntil(
        tester,
        () => find.text('Mark done').evaluate().isNotEmpty,
      );

      // Nothing logged now, so a change needs no question.
      await tapOn(tester, textButton('Change'));
      await tapAndSettle(tester, find.text('Easy walk'));
      expect(find.text('Change session?'), findsNothing);
      await settleUntil(
        tester,
        () => find.text('Easy walk').evaluate().isNotEmpty,
      );
      expect((await snap(tester, monday)).session!.sessionId, 'walk');

      await close(tester);
    });

    testWidgets('Start workout opens the workout on today\'s session', (
      tester,
    ) async {
      await open(tester);
      await tapOn(tester, find.text('Start workout'));
      expect(find.byType(WorkoutPage), findsOneWidget);
      expect(find.text('EXERCISE 1 OF 5'), findsOneWidget);

      await close(tester);
    });

    testWidgets('a missed day says what happened, and the answer can be '
        'given and changed', (tester) async {
      await open(tester);
      await tapAndSettle(tester, find.byTooltip('Previous day'));
      expect(find.text('Easy walk'), findsOneWidget);
      expect(find.text('Nothing logged.'), findsOneWidget);
      expect(find.text('Start workout'), findsNothing);

      await tapAndSettle(tester, textButton('Say what happened'));
      expect(
        find.text('What happened to Sunday\'s easy walk?'),
        findsOneWidget,
      );
      await tapAndSettle(tester, find.text('Did something else'));
      await tester.enterText(find.byType(TextField).last, 'Yoga');
      await tester.pump();
      await tapAndSettle(tester, find.text('Save'));
      await settleUntil(
        tester,
        () => find.text('Did something else: Yoga.').evaluate().isNotEmpty,
      );

      Future<void> change() => tapAndSettle(tester, textButton('Change').last);

      await change();
      await tapAndSettle(tester, find.text('Skipped it'));
      await tapAndSettle(tester, find.text('Travel'));
      await settleUntil(
        tester,
        () => find.text('Skipped: travel.').evaluate().isNotEmpty,
      );

      await change();
      await tapAndSettle(tester, find.text('Did it, forgot to log'));
      await tapAndSettle(tester, find.text('Unwell'));
      await settleUntil(
        tester,
        () => find.text('Done, not logged: unwell.').evaluate().isNotEmpty,
      );

      // Cancel leaves the answer as it was.
      await change();
      await tapAndSettle(tester, find.text('Cancel'));
      expect(find.text('Done, not logged: unwell.'), findsOneWidget);
      final s = await snap(tester, sunday);
      expect(s.missedOn!.kind, MissedKind.forgotten);
      expect(s.missedOn!.reason, MissedReason.unwell);

      // Marking it done after all takes the question away.
      await tapOn(tester, find.text('Mark done'));
      await settleUntil(
        tester,
        () => find.text('Done, not logged: unwell.').evaluate().isEmpty,
      );

      await close(tester);
    });
  });

  group('body and sleep', () {
    testWidgets('weight, waist and Move come from the pad, Clear empties '
        'them, and a waist shows against height', (tester) async {
      await open(tester);

      await tapOn(tester, find.text('Morning weight'));
      await pad(tester, '81.4');
      await tapOn(tester, find.text('Waist, weekly'));
      expect(sheet('Waist at the navel'), findsOneWidget);
      await pad(tester, '90');
      await tapOn(tester, find.text('Watch Move'));
      expect(
        sheet('The red ring\'s number in Fitness, for the whole day.'),
        findsOneWidget,
      );
      await pad(tester, '450');
      await settleUntil(
        tester,
        () => find.textContaining('0.529').evaluate().isNotEmpty,
      );
      var log = (await snap(tester, monday)).log!;
      expect(log.weightKg, 81.4);
      expect(log.waistCm, 90);
      expect(log.moveKcal, 450);

      for (final tile in ['Morning weight', 'Waist, weekly', 'Watch Move']) {
        await tapOn(tester, find.text(tile));
        await tapAndSettle(tester, sheet('Clear'));
      }
      log = (await snap(tester, monday)).log!;
      expect(log.weightKg, isNull);
      expect(log.waistCm, isNull);
      expect(log.moveKcal, isNull);

      await close(tester);
    });

    testWidgets('what Apple Health had is marked, and a number typed over '
        'Move replaces it', (tester) async {
      await open(
        tester,
        data: () async {
          await t.settings.setMeta(SettingsRepository.healthConnected, 'true');
          t.health.next = const HealthDay(
            weightKg: 80.2,
            moveKcal: 520,
            steps: 6000,
            exerciseMinutes: 35,
          );
          await t.logs.updateDay(
            wednesday,
            const DayLogsCompanion(waistCm: Value(89)),
          );
        },
      );
      await scrollTo(tester, find.textContaining('from Apple Health'));
      expect(
        find.text('6,000 steps · 35 min exercise, from Apple Health'),
        findsOneWidget,
      );
      expect(find.text('from Health'), findsNWidgets(2));
      expect(find.textContaining('last measured 89.0 cm'), findsOneWidget);

      await tapOn(tester, find.text('Watch Move'));
      expect(
        sheet(
          'Health says 520. Type a number to use yours instead; '
          'clear it to go back to Health.',
        ),
        findsOneWidget,
      );
      await pad(tester, '600');
      await settleUntil(
        tester,
        () => find.text('from Health').evaluate().length == 1,
      );
      final log = (await snap(tester, monday)).log!;
      expect(log.moveKcal, 600);
      expect(log.move, 600);

      await close(tester);
    });

    testWidgets('bed and wake times come from the wheel and give the hours; '
        'Clear empties one', (tester) async {
      await open(tester);

      await tapOn(tester, find.text('Bed, last night'));
      expect(sheet('Went to bed'), findsOneWidget);
      await tapAndSettle(tester, sheet('Done'));
      await tapOn(tester, find.text('Woke up'));
      await tapAndSettle(tester, sheet('Done'));
      await settleUntil(tester, () => find.text('7.5 h').evaluate().isNotEmpty);
      var log = (await snap(tester, monday)).log!;
      expect((log.bedMinute, log.wakeMinute), (23 * 60, 6 * 60 + 30));

      await tapOn(tester, find.text('Bed, last night'));
      await tapAndSettle(tester, sheet('Clear'));
      await settleUntil(tester, () => find.text('7.5 h').evaluate().isEmpty);
      log = (await snap(tester, monday)).log!;
      expect(log.bedMinute, isNull);
      expect(log.wakeMinute, 6 * 60 + 30);

      // Closing the wheel without a choice changes nothing.
      await tapOn(tester, find.text('Woke up'));
      await tester.tapAt(const Offset(200, 40));
      await settle(tester);
      expect((await snap(tester, monday)).log!.wakeMinute, 6 * 60 + 30);

      await close(tester);
    });

    testWidgets('"Same as the night before" copies the last night\'s times', (
      tester,
    ) async {
      await open(
        tester,
        data: () => t.logs.updateDay(
          sunday,
          const DayLogsCompanion(
            bedMinute: Value(23 * 60 + 30),
            wakeMinute: Value(7 * 60),
          ),
        ),
      );
      final same = find.text('Same as the night before (23:30–07:00)');
      await tapOn(tester, same);
      await settleUntil(tester, () => same.evaluate().isEmpty);
      expect(find.text('7.5 h'), findsOneWidget);
      final log = (await snap(tester, monday)).log!;
      expect((log.bedMinute, log.wakeMinute), (23 * 60 + 30, 7 * 60));

      await close(tester);
    });

    testWidgets('changing one of Health\'s sleep times keeps the other as '
        'typed', (tester) async {
      await open(
        tester,
        data: () async {
          await t.settings.setMeta(SettingsRepository.healthConnected, 'true');
          t.health.next = const HealthDay(
            bedMinute: 22 * 60 + 45,
            wakeMinute: 6 * 60 + 15,
          );
        },
      );
      await scrollTo(tester, find.text('Woke up'));
      expect(find.text('from Health'), findsNWidgets(2));

      await tapOn(tester, find.text('Woke up'));
      await tapAndSettle(tester, sheet('Done'));
      await settleUntil(
        tester,
        () => find.text('from Health').evaluate().isEmpty,
      );
      var log = (await snap(tester, monday)).log!;
      expect((log.bedMinute, log.wakeMinute), (22 * 60 + 45, 6 * 60 + 15));

      await tapOn(tester, find.text('Bed, last night'));
      await tapAndSettle(tester, sheet('Done'));
      log = (await snap(tester, monday)).log!;
      expect((log.bedMinute, log.wakeMinute), (22 * 60 + 45, 6 * 60 + 15));

      await close(tester);
    });
  });

  group('food', () {
    testWidgets('Done on a search that finds nothing adds it as typed food; '
        'the cross clears the search', (tester) async {
      await open(tester);
      final box = find.widgetWithText(TextField, 'Search or type food');
      await scrollTo(tester, box);
      await tester.enterText(box, 'Zzz stew');
      await tester.pump();
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await settle(tester);
      expect(sheet('Protein in Zzz stew'), findsOneWidget);
      await tapAndSettle(tester, sheet('Done'));
      await tapAndSettle(tester, sheet('Done'));
      await settleUntil(
        tester,
        () => find.text('Zzz stew · no numbers').evaluate().isNotEmpty,
      );

      await tester.enterText(box, 'egg');
      await tester.pump();
      await tapAndSettle(tester, find.byTooltip('Clear the search'));
      expect(find.byTooltip('Clear the search'), findsNothing);

      await tapAndSettle(tester, find.byTooltip('Remove Zzz stew'));
      await settleUntil(
        tester,
        () => find.text('Zzz stew · no numbers').evaluate().isEmpty,
      );
      expect((await snap(tester, monday)).food, isEmpty);

      await close(tester);
    });

    testWidgets('Edit chips opens Food chips; a chip hidden there leaves the '
        'check-in on the way back', (tester) async {
      await open(tester);
      final chips = (await tester.runAsync(() => t.services.foods.active()))!;
      final first = chips.first;
      await scrollTo(tester, find.text(first.name));

      await tapOn(tester, textButton('Edit chips'));
      expect(find.widgetWithText(AppBar, 'Food chips'), findsOneWidget);
      await tester.runAsync(() => t.services.foods.archive(first.id));
      await tester.pageBack();
      await settleUntil(tester, () => find.text(first.name).evaluate().isEmpty);

      await close(tester);
    });
  });

  group('diet, note, rules and the coach', () {
    Finder answerIn(String question, String yesNo) => find.descendant(
      of: find
          .ancestor(of: find.text(question), matching: find.byType(Row))
          .first,
      matching: find.text(yesNo),
    );

    Future<void> answer(
      WidgetTester tester,
      String question,
      String yesNo,
    ) async {
      await scrollTo(tester, find.text(question));
      await tapOn(tester, answerIn(question, yesNo));
    }

    testWidgets('the diet questions take yes or no, and a second tap clears '
        'the answer; the rule follows', (tester) async {
      await open(tester);

      await answer(tester, 'Half rice at every khana?', 'Yes');
      await answer(tester, 'Anything deep-fried?', 'No');
      await answer(tester, 'Ate out or drank alcohol?', 'No');
      var log = (await snap(tester, monday)).log!;
      expect((log.halfRice, log.fried, log.ateOut), (true, false, false));
      await scrollTo(tester, find.text('all three kept'));

      await answer(tester, 'Anything deep-fried?', 'Yes');
      await scrollTo(tester, find.text('Half rice · no fried · no eating out'));
      await settleUntil(
        tester,
        () => find.text('all three kept').evaluate().isEmpty,
      );

      await answer(tester, 'Half rice at every khana?', 'Yes');
      log = (await snap(tester, monday)).log!;
      expect(log.halfRice, isNull);
      expect(log.fried, isTrue);

      await close(tester);
    });

    testWidgets('the note saves itself a moment after typing stops, and '
        'when leaving the day', (tester) async {
      await open(tester);
      final note = find.widgetWithText(
        TextField,
        'How it went, anything the coach should know.',
      );
      await scrollTo(tester, note);

      await tester.enterText(note, 'Felt strong');
      await tester.pump(const Duration(milliseconds: 500));
      await settle(tester, rounds: 1);
      expect((await snap(tester, monday)).log?.note, isNull);
      await tester.pump(const Duration(milliseconds: 500));
      await settle(tester);
      expect((await snap(tester, monday)).log!.note, 'Felt strong');

      // Cleared, the note is gone rather than blank.
      await tester.enterText(note, '   ');
      await tester.pump(const Duration(seconds: 1));
      await settle(tester);
      expect((await snap(tester, monday)).log!.note, isNull);

      // Typed and left at once: moving to another day still saves it.
      await tester.enterText(note, 'Knee a bit sore');
      await tester.pump();
      await tapOn(tester, find.byTooltip('Previous day'));
      expect(find.text('Sunday 6 December'), findsOneWidget);
      await settle(tester);
      expect((await snap(tester, monday)).log!.note, 'Knee a bit sore');

      await close(tester);
    });

    testWidgets('the rules show what passed, what failed and why, with the '
        'deficit explained', (tester) async {
      await open(
        tester,
        data: () async {
          await t.logs.addTypedFood(
            monday,
            'Chicken and rice',
            proteinG: 130,
            kcal: 1900,
          );
          await t.logs.updateDay(
            monday,
            const DayLogsCompanion(weightKg: Value(80), moveKcal: Value(400)),
          );
        },
      );
      await scrollTo(tester, find.text('Calories ≤ 1,850'));

      String mark(String label) => tester
          .widget<Text>(
            find
                .descendant(
                  of: find
                      .ancestor(
                        of: find.text(label),
                        matching: find.byType(Row),
                      )
                      .first,
                  matching: find.byType(Text),
                )
                .first,
          )
          .data!;

      expect(mark('Protein ≥ 120 g'), '✓');
      expect(mark('Calories ≤ 1,850'), '✗');
      await scrollTo(tester, find.textContaining('Deficit = resting energy'));
      expect(find.textContaining('Move × 0.'), findsOneWidget);

      await close(tester);
    });

    testWidgets('the three copy buttons put this day, the last 7 days and '
        'the weekly review on the clipboard', (tester) async {
      final copied = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied.add((call.arguments as Map)['text'] as String);
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await open(tester);

      await tapOn(tester, find.text('Copy this day'));
      await settleUntil(tester, () => copied.length == 1);
      expect(copied.last, startsWith('CHECK-IN 2026-12-07'));
      expect(find.text('Copied this day.'), findsOneWidget);

      await tapOn(tester, find.text('Copy the last 7 days'));
      await settleUntil(tester, () => copied.length == 2);
      expect(copied.last, startsWith('CHECK-IN 2026-12-01'));
      expect(RegExp('CHECK-IN ').allMatches(copied.last), hasLength(7));

      await tapOn(tester, find.text('Copy the weekly review'));
      await settleUntil(tester, () => copied.length == 3);
      expect(copied.last, startsWith('WEEKLY REVIEW 2026-12-01 – 2026-12-07'));

      await close(tester);
    });
  });
}
