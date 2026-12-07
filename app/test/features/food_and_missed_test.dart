import 'package:diet_exercise/core/clock.dart';
import 'package:diet_exercise/core/day.dart';
import 'package:diet_exercise/data/database.dart';
import 'package:diet_exercise/data/repositories/food_repository.dart';
import 'package:diet_exercise/data/repositories/log_repository.dart';
import 'package:diet_exercise/features/checkin/checkin_cubit.dart';
import 'package:diet_exercise/features/checkin/day_sections.dart';
import 'package:diet_exercise/features/checkin/session_section.dart';
import 'package:diet_exercise/features/week/week_page.dart';
import 'package:diet_exercise/logic/day_export.dart';
import 'package:diet_exercise/logic/rules.dart';
import 'package:diet_exercise/logic/weekly_review.dart';
import 'package:diet_exercise/ui/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

/// Food typed without numbers, sessions replaced by something else, and the
/// one-time repair of rounds counted before "count = done".
void main() {
  // Week 1: Wed 2 Strength A, Thu 3 run, Fri 4 Strength B, Sat 5 run,
  // Sun 6 walk, Mon 7 Strength A, Tue 8 run.
  final thursday = Day(2026, 12, 3);
  final friday = Day(2026, 12, 4);

  late AppDatabase db;
  late FixedClock clock;
  late LogRepository logs;
  late FoodRepository foods;

  Future<void> openDb() async {
    db = memoryDb();
    clock = FixedClock(DateTime(2026, 12, 4, 9));
    logs = LogRepository(db, clock: clock);
    foods = FoodRepository(db, clock: clock);
    await foods.seedMissing();
  }

  // Widget tests open the database inside runAsync instead.
  void useDb() {
    setUp(openDb);
    tearDown(() => db.close());
  }

  CheckInCubit checkIn(Day day) => CheckInCubit(
    logs: logs,
    foods: foods,
    plan: plan,
    targets: targets,
    profile: profile,
    day: day,
    clock: clock,
  );

  RuleResult rule(CheckInView view, RuleId id) =>
      view.rules.firstWhere((r) => r.id == id);

  group('food without numbers', () {
    useDb();

    test('typed food without numbers makes the day incomplete, not zero, '
        'until its numbers are added', () async {
      final cubit = checkIn(friday);
      addTearDown(cubit.close);
      await cubit.load();
      var view = (cubit.state as CheckInReady).view;
      await cubit.addFood(view.foods.first); // scoop, 25 g, 120 kcal
      await cubit.addTypedFood('dal bhat');
      await cubit.setWeight(70.4);
      await cubit.setMove(500);

      view = (cubit.state as CheckInReady).view;
      expect(view.snapshot.foodComplete, isFalse);
      expect(view.snapshot.foodWithoutNumbers.single.name, 'dal bhat');
      expect(view.deficit, isNull);
      for (final id in [RuleId.protein, RuleId.calories, RuleId.deficit]) {
        expect(rule(view, id).status, RuleStatus.incomplete, reason: '$id');
        expect(
          rule(view, id).detail,
          'incomplete: dal bhat has no numbers',
          reason: '$id',
        );
      }

      var lines = (await cubit.dayText()).split('\n');
      expect(
        lines,
        containsAllInOrder([
          'CHECK-IN 2026-12-04',
          'Protein and calories incomplete: dal bhat has no numbers',
          'Food: scoop; dal bhat',
        ]),
      );
      expect(lines.any((l) => l.startsWith('Protein 25 g')), isFalse);
      expect(lines.any((l) => l.startsWith('Deficit')), isFalse);

      // Protein alone isn't enough: the calories are still unknown.
      final id = view.snapshot.food.firstWhere((f) => f.foodItemId == null).id;
      await cubit.setFoodNumbers(id, 18, null);
      view = (cubit.state as CheckInReady).view;
      expect(view.snapshot.foodComplete, isFalse);
      expect(rule(view, RuleId.protein).status, RuleStatus.incomplete);

      await cubit.setFoodNumbers(id, 18, 450);
      view = (cubit.state as CheckInReady).view;
      expect(view.snapshot.foodComplete, isTrue);
      expect(view.snapshot.proteinG, 43);
      expect(view.snapshot.kcal, 570);
      expect(view.deficit, isNotNull);
      expect(rule(view, RuleId.protein).status, RuleStatus.fail);
      expect(rule(view, RuleId.protein).detail, '77 g short');
      expect(rule(view, RuleId.calories).status, RuleStatus.pass);
      expect(rule(view, RuleId.calories).detail, '570 kcal');

      lines = (await cubit.dayText()).split('\n');
      expect(
        lines,
        contains('Protein 43 g · Calories 570 (target 120 / 1,800)'),
      );
      expect(lines.any((l) => l.contains('incomplete')), isFalse);
      expect(lines.any((l) => l.startsWith('Deficit ~')), isTrue);
    });

    test('typed food with its numbers counts like a chip', () async {
      await logs.addTypedFood(friday, 'green tea', proteinG: 0, kcal: 0);
      final s = await logs.snapshot(friday);
      expect(s.foodComplete, isTrue);
      expect(s.kcal, 0);
    });

    test('what is already known still decides a rule: protein reached stays '
        'reached, calories over stay over', () async {
      await logs.addTypedFood(friday, 'feast', proteinG: 130, kcal: 2000);
      await logs.addTypedFood(friday, 'dessert');
      final rules = checkRules(
        snapshot: await logs.snapshot(friday),
        scheduled: plan.sessionFor(friday),
        profile: profile,
        targets: targets,
        today: friday,
      );
      final protein = rules.firstWhere((r) => r.id == RuleId.protein);
      final calories = rules.firstWhere((r) => r.id == RuleId.calories);
      expect(protein.status, RuleStatus.pass);
      expect(protein.detail, 'at least 130 g');
      expect(calories.status, RuleStatus.fail);
      expect(calories.detail, 'at least 150 kcal over');
    });

    test('several items without numbers are named together', () async {
      await logs.addTypedFood(friday, 'dal bhat');
      await logs.addTypedFood(friday, 'milk tea');
      await logs.addTypedFood(friday, '2 rotis');
      expect(
        withoutNumbersText(await logs.snapshot(friday)),
        'dal bhat, milk tea and 2 rotis have no numbers',
      );
    });
  });

  group('a session replaced by something else', () {
    useDb();

    test('changing "skipped" to "did something else" keeps one answer, and '
        'the rule, the export and the week say what was done', () async {
      final cubit = checkIn(thursday);
      addTearDown(cubit.close);
      await cubit.load();

      await cubit.answerMissed((
        kind: MissedKind.skipped,
        reason: MissedReason.travel,
        note: null,
      ));
      var view = (cubit.state as CheckInReady).view;
      expect(rule(view, RuleId.session).status, RuleStatus.fail);

      await cubit.answerMissed((
        kind: MissedKind.replaced,
        reason: null,
        note: '5-hour hike',
      ));
      view = (cubit.state as CheckInReady).view;
      final answer = view.snapshot.missedOn!;
      expect(answer.kind, MissedKind.replaced);
      expect(answer.reason, isNull);
      expect(answer.note, '5-hour hike');
      expect(await db.select(db.missedSessions).get(), hasLength(1));
      expect(view.snapshot.trained, isTrue);
      expect(rule(view, RuleId.session).status, RuleStatus.replaced);
      expect(
        rule(view, RuleId.session).detail,
        'did something else: 5-hour hike',
      );

      // The answer was given on Friday, so Friday's export carries it.
      final lines = buildDayExport(
        snapshot: await logs.snapshot(friday),
        plan: plan,
        profile: profile,
        targets: targets,
      ).format().split('\n');
      expect(lines, contains('Replaced: Thu run — 5-hour hike'));
      expect(lines.any((l) => l.startsWith('Missed:')), isFalse);

      final week = WeekCubit(logs, plan, Day(2026, 12, 10));
      addTearDown(week.close);
      await week.show(thursday);
      final row = (week.state as WeekReady).days[3];
      expect(row.day, thursday);
      expect(row.status, DayStatus.replaced);
      expect(row.instead, '5-hour hike');
    });

    test('the weekly review counts replaced sessions as trained and leaves '
        'incomplete food days out of the protein average', () async {
      await logs.addTypedFood(
        Day(2026, 12, 2),
        'lunch',
        proteinG: 120,
        kcal: 1700,
      );
      await logs.addTypedFood(thursday, 'dinner', proteinG: 100, kcal: 1600);
      await logs.addTypedFood(friday, 'momo');
      await logs.answerMissed(
        day: thursday,
        sessionId: 'run',
        kind: MissedKind.replaced,
        note: '5-hour hike',
      );
      await logs.answerMissed(
        day: Day(2026, 12, 5),
        sessionId: 'run',
        kind: MissedKind.skipped,
        reason: MissedReason.travel,
      );

      final lines = formatWeeklyReview(
        week: await logs.snapshots(Day(2026, 12, 2), Day(2026, 12, 8)),
        previousWeek: await logs.snapshots(Day(2026, 11, 25), Day(2026, 12, 1)),
        exerciseHistory: await logs.exerciseHistory(Day(2026, 12, 8)),
        startWaistCm: null,
        plan: plan,
        profile: profile,
        targets: targets,
        today: Day(2026, 12, 9),
      ).split('\n');
      expect(lines, contains('Sessions 0 of 7 completed, 1 replaced'));
      expect(
        lines,
        contains(
          'Protein average 110 g a day (2 days logged, 1 incomplete '
          'left out)',
        ),
      );
      expect(
        lines,
        contains('  Protein ≥ 120 g 1/7 (4 not logged, 1 incomplete)'),
      );
      expect(lines, contains('  Scheduled session completed 0/7 (1 replaced)'));
      // Thursday's hike counts as training, so the gap runs from Friday.
      expect(
        lines,
        contains('Longest gap between sessions 5 days (Fri 4 – Tue 8 Dec)'),
      );
      expect(lines, contains('Replaced: Thu run — 5-hour hike'));
      expect(lines, contains('Missed: Sat run — skipped, travel'));
    });
  });

  group('rounds counted before "count = done"', () {
    useDb();

    test('the repair fills the counted rounds of Wednesday\'s session, keeps '
        'what was entered, and leaves later sessions alone', () async {
      // Wednesday 2 Dec as the old build saved it: an effort on the squat,
      // push-ups typed for two rounds (which counted two rounds), one press.
      final wednesday = Day(2026, 12, 2);
      await logs.setEffort(
        wednesday,
        'strength-a',
        'goblet-squat',
        Effort.failure,
      );
      await logs.setReps(wednesday, 'strength-a', 'push-up', 0, 10);
      await logs.setReps(wednesday, 'strength-a', 'push-up', 1, 9);
      await logs.setReps(
        wednesday,
        'strength-a',
        'one-arm-overhead-press',
        0,
        10,
      );
      // Friday is after the rule: a gap there was left on purpose.
      await logs.setReps(friday, 'strength-b', 'reverse-lunge', 1, 12);

      var wed = await logs.snapshot(wednesday);
      expect(wed.roundsDone, 2);
      expect(wed.exerciseLog('goblet-squat')?.reps, isEmpty);
      expect(wed.exerciseLog('plank'), isNull);

      expect(await logs.repairCountedRounds(plan), 1);
      wed = await logs.snapshot(wednesday);
      List<int?>? reps(String id) => wed.exerciseLog(id)?.reps;
      expect(wed.roundsDone, 2);
      expect(reps('goblet-squat'), [15, 15]);
      expect(wed.exerciseLog('goblet-squat')?.effort, Effort.failure);
      expect(reps('push-up'), [10, 9]);
      expect(reps('one-arm-overhead-press'), [10, 12]);
      expect(reps('plank'), [45, 45]);
      expect(reps('concentration-curl'), [12, 12]);

      final fri = await logs.snapshot(friday);
      expect(fri.exerciseLog('reverse-lunge')?.reps, [null, 12]);
      expect(fri.exerciseLog('one-arm-row'), isNull);

      // Running it again changes nothing.
      await logs.repairCountedRounds(plan);
      expect(
        (await logs.snapshot(wednesday)).exerciseLog('goblet-squat')?.reps,
        [15, 15],
      );
    });
  });

  group('on screen', () {
    late CheckInCubit cubit;

    Future<void> open(
      WidgetTester tester,
      Day day,
      Widget Function(CheckInView) section,
    ) async {
      await tester.runAsync(() async {
        await openDb();
        cubit = checkIn(day);
        await cubit.load();
      });
      await tester.binding.setSurfaceSize(const Size(430, 932));
      await tester.pumpWidget(
        MaterialApp(
          theme: buildTheme(),
          home: BlocProvider.value(
            value: cubit,
            child: Scaffold(
              body: SingleChildScrollView(
                child: BlocBuilder<CheckInCubit, CheckInState>(
                  builder: (context, state) => state is CheckInReady
                      ? section(state.view)
                      : const SizedBox(),
                ),
              ),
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
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
    }

    Finder padKey(String label) => find.descendant(
      of: find.byType(BottomSheet),
      matching: find.text(label),
    );

    testWidgets('typed food asks for protein and calories; an empty pad '
        'leaves it marked "no numbers" until they are added', (tester) async {
      await open(tester, friday, (view) => FoodSection(view: view));
      await tester.enterText(find.byType(TextField), 'dal bhat');
      await tester.pump();
      await tap(tester, find.text('Add'));

      expect(find.text('Protein in dal bhat'), findsOneWidget);
      await tap(tester, padKey('1'));
      await tap(tester, padKey('8'));
      await tap(tester, padKey('Done'));
      expect(find.text('Calories in dal bhat'), findsOneWidget);
      await tap(tester, padKey('Done')); // left empty: not known

      expect(find.text('dal bhat · no numbers'), findsOneWidget);
      expect(
        find.textContaining('Tap food marked "no numbers"'),
        findsOneWidget,
      );
      var food = (cubit.state as CheckInReady).view.snapshot.food.single;
      expect(food.proteinG, 18);
      expect(food.kcal, isNull);

      // A tap on it asks again, starting from what is known.
      await tap(tester, find.text('dal bhat · no numbers'));
      expect(find.text('Protein in dal bhat'), findsOneWidget);
      await tap(tester, padKey('Done'));
      for (final k in ['4', '5', '0', 'Done']) {
        await tap(tester, padKey(k));
      }
      expect(find.text('dal bhat · 18 g · 450 kcal'), findsOneWidget);
      expect(find.textContaining('Tap food marked "no numbers"'), findsNothing);
      food = (cubit.state as CheckInReady).view.snapshot.food.single;
      expect(food.kcal, 450);
      await close(tester);
    });

    testWidgets('red chips stay hidden until searched for; one found by '
        'search is logged marked red and the search clears', (tester) async {
      await open(tester, friday, (view) => FoodSection(view: view));
      const beer = 'Beer, 650 ml bottle';
      expect(find.text('Banana'), findsOneWidget);
      expect(find.text(beer), findsNothing);
      expect(
        find.text('Red food shows when you search for it.'),
        findsOneWidget,
      );

      await tester.enterText(find.byType(TextField), 'beer');
      await tester.pump();
      expect(find.text(beer), findsOneWidget);
      expect(find.text('Banana'), findsNothing);
      expect(
        find.text('Not here? Add saves it as typed food.'),
        findsOneWidget,
      );
      final shape =
          tester
                  .widget<Material>(
                    find
                        .ancestor(
                          of: find.text(beer),
                          matching: find.byType(Material),
                        )
                        .first,
                  )
                  .shape!
              as RoundedRectangleBorder;
      expect(shape.side.color, Palette.red);

      await tap(tester, find.text(beer));
      final eaten = find.text('beer · 2 g'); // the short name
      expect(eaten, findsOneWidget);
      expect(find.text(beer), findsNothing); // hidden again
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        isEmpty,
      );
      final chip = tester.widget<InputChip>(
        find.ancestor(of: eaten, matching: find.byType(InputChip)),
      );
      expect(chip.side?.color, Palette.red);
      expect(chip.tooltip, 'Red food: off the plan');
      final food = (cubit.state as CheckInReady).view.snapshot.food.single;
      expect(food.foodItemId, 'seed-beer');
      expect(food.kcal, 290);

      // Nothing matches: Add saves it as typed food.
      await tester.enterText(find.byType(TextField), 'thukpa');
      await tester.pump();
      expect(
        find.text('No chip matches. Add saves it as typed food.'),
        findsOneWidget,
      );
      await close(tester);
    });

    testWidgets('a long green list shows the first chips and folds the '
        'rest; an eaten chip stays out of the fold', (tester) async {
      await open(tester, friday, (view) => FoodSection(view: view));
      const dal = 'Dal, 1 bowl'; // past the first chips
      final more = find.textContaining(RegExp(r'^Show \d+ more$'));
      expect(find.text('Banana'), findsOneWidget);
      expect(find.text(dal), findsNothing);
      expect(more, findsOneWidget);

      await tap(tester, more);
      expect(find.text(dal), findsOneWidget);
      expect(more, findsNothing);
      await tap(tester, find.text('Show fewer'));
      expect(find.text(dal), findsNothing);
      expect(more, findsOneWidget);

      // Found by search and eaten: it stays in view once the search clears.
      await tester.enterText(find.byType(TextField), 'dal');
      await tester.pump();
      await tap(tester, find.text(dal));
      expect(find.text('$dal  ×1'), findsOneWidget);
      expect(more, findsOneWidget);
      await close(tester);
    });

    testWidgets('a past day with nothing logged asks what happened, and '
        '"Did something else" saves the note', (tester) async {
      await open(tester, thursday, (view) => SessionSection(view: view));
      expect(find.text('Nothing logged.'), findsOneWidget);
      await tap(tester, find.text('Say what happened'));

      expect(find.text('What happened to Thursday\'s run?'), findsOneWidget);
      await tap(tester, find.text('Did something else'));
      expect(find.text('What did you do instead?'), findsOneWidget);
      await tester.enterText(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.byType(TextField),
        ),
        '5-hour hike',
      );
      await tester.pump();
      await tap(tester, find.text('Save'));

      expect(find.text('Did something else: 5-hour hike.'), findsOneWidget);
      // The button now offers to change the answer.
      expect(find.text('Say what happened'), findsNothing);
      final answer = (cubit.state as CheckInReady).view.snapshot.missedOn!;
      expect(answer.kind, MissedKind.replaced);
      expect(answer.note, '5-hour hike');
      await close(tester);
    });
  });
}
