import 'package:diet_exercise/app/app_cubit.dart';
import 'package:diet_exercise/core/day.dart';
import 'package:diet_exercise/data/database.dart';
import 'package:diet_exercise/features/week/week_page.dart';
import 'package:diet_exercise/logic/profile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../app_harness.dart';
import '../helpers.dart';

/// The week view: each day's plan and how it went, moving between weeks,
/// and picking a day to open. The log is made up.
void main() {
  // Monday 7 Dec 2026, 9 am. The profile starts Wednesday 2 Dec, the plan's
  // first day; Monday 30 Nov and Tuesday 1 Dec come before it.
  final someone = Profile(
    heightCm: 170,
    age: 35,
    sex: Sex.male,
    startDate: Day(2026, 12, 2),
  );

  late TestApp t;
  late AppCubit app;

  /// What the week view handed back when it closed.
  Day? picked;
  var closed = false;

  Future<void> open(
    WidgetTester tester, {
    Day? showing,
    Future<void> Function()? data,
  }) async {
    picked = null;
    closed = false;
    await phoneSize(tester);
    await tester.runAsync(() async {
      t = await TestApp.open(DateTime(2026, 12, 7, 9));
      await t.settings.saveProfile(someone);
      await data?.call();
      app = await t.start();
    });
    await tester.pumpWidget(
      t.wrap(
        app,
        Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () async {
                  picked = await Navigator.of(context)
                      .push(WeekPage.route(showing ?? Day(2026, 12, 7)));
                  closed = true;
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tapAndSettle(tester, find.text('open'));
    await settleUntil(
      tester,
      () => find.byType(ListView).evaluate().isNotEmpty,
    );
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() async {
      await app.close();
      await t.close();
    });
  }

  IconButton button(WidgetTester tester, String name) =>
      tester.widget<IconButton>(
        find.ancestor(
          of: find.byTooltip(name),
          matching: find.byType(IconButton),
        ),
      );

  /// The row for the day of the month [date].
  Finder row(int date) =>
      find.ancestor(of: find.text('$date'), matching: find.byType(InkWell));

  /// The text in the row for [date], joined.
  String rowText(WidgetTester tester, int date) => [
    for (final e
        in find
            .descendant(of: row(date), matching: find.byType(Text))
            .evaluate())
      (e.widget as Text).data,
  ].join(' | ');

  Future<void> showWeek(
    WidgetTester tester,
    String tooltip,
    String title,
  ) async {
    await tapAndSettle(tester, find.byTooltip(tooltip));
    await settleUntil(tester, () => find.text(title).evaluate().isNotEmpty);
  }

  testWidgets('this week: the plan for each day, today marked, and the '
      'days still to come', (tester) async {
    await open(tester);

    expect(find.text('The week'), findsOneWidget);
    expect(find.text('7 Dec – 13 Dec'), findsOneWidget);
    expect(
      rowText(tester, 7),
      'MON | 7 | Strength A | 3 rounds · 5 exercises | Today | ',
    );
    expect(rowText(tester, 8), startsWith('TUE | 8 | Run block | '));
    expect(rowText(tester, 13), startsWith('SUN | 13 | Easy walk | '));

    await close(tester);
  });

  testWidgets('last week shows what was done, half done, swapped, done '
      'instead, missed, and the days before the first tracked day', (
    tester,
  ) async {
    await open(
      tester,
      data: () async {
        final wed = Day(2026, 12, 2);
        final thu = Day(2026, 12, 3);
        final fri = Day(2026, 12, 4);
        final sat = Day(2026, 12, 5);
        // Wednesday: every round of Strength A.
        final strengthA = plan.sessionIdFor(wed)!;
        await t.logs.chooseSession(wed, strengthA);
        await t.logs.setRounds(wed, strengthA, 3);
        // Thursday: a walk in place of the run.
        await t.logs.chooseSession(thu, 'walk');
        await t.logs.setDone(thu, 'walk', true);
        // Friday: one round of Strength B's three.
        final strengthB = plan.sessionIdFor(fri)!;
        await t.logs.chooseSession(fri, strengthB);
        await t.logs.setRounds(fri, strengthB, 1);
        // Saturday: something else, said when asked.
        await t.logs.answerMissed(
          day: sat,
          sessionId: 'run',
          kind: MissedKind.replaced,
          note: 'Long hike',
        );
        // Sunday: nothing at all.
      },
    );
    await showWeek(tester, 'Previous week', '30 Nov – 6 Dec');

    expect(rowText(tester, 30), startsWith('MON | 30 | Strength '));
    expect(rowText(tester, 30), endsWith('| Before your first tracked day | '));
    expect(rowText(tester, 1), endsWith('Before your first tracked day | '));
    expect(rowText(tester, 2), startsWith('WED | 2 | Strength A'));
    expect(rowText(tester, 2), endsWith('| ✓'));
    expect(rowText(tester, 3), contains('Did Easy walk instead'));
    expect(rowText(tester, 3), endsWith('| ½'));
    expect(rowText(tester, 4), startsWith('FRI | 4 | Strength B'));
    expect(rowText(tester, 4), endsWith('| ½'));
    expect(rowText(tester, 5), contains('Instead: Long hike'));
    expect(rowText(tester, 5), endsWith('| ↺'));
    expect(rowText(tester, 6), endsWith('| ✗'));

    await close(tester);
  });

  testWidgets('a day swapped without saying what for reads "Did something '
      'else instead"', (tester) async {
    await open(
      tester,
      data: () => t.logs.answerMissed(
        day: Day(2026, 12, 5),
        sessionId: 'run',
        kind: MissedKind.replaced,
        note: '  ',
      ),
    );
    await showWeek(tester, 'Previous week', '30 Nov – 6 Dec');
    expect(rowText(tester, 5), contains('Did something else instead'));

    await close(tester);
  });

  testWidgets('the weeks go back freely, but only two weeks ahead', (
    tester,
  ) async {
    await open(tester);

    await showWeek(tester, 'Next week', '14 Dec – 20 Dec');
    expect(button(tester, 'Next week').onPressed, isNull);

    await showWeek(tester, 'Previous week', '7 Dec – 13 Dec');
    await showWeek(tester, 'Previous week', '30 Nov – 6 Dec');
    await showWeek(tester, 'Previous week', '23 Nov – 29 Nov');
    expect(find.text('BEFORE WEEK 1'), findsOneWidget);
    expect(button(tester, 'Next week').onPressed, isNotNull);

    await close(tester);
  });

  testWidgets('tapping a past day or today hands it back; a day still to '
      'come does nothing', (tester) async {
    await open(tester);

    await tester.tap(row(9));
    await settle(tester);
    expect(closed, isFalse);
    expect(find.text('The week'), findsOneWidget);

    await tapAndSettle(tester, row(7));
    expect(closed, isTrue);
    expect(picked, Day(2026, 12, 7));

    await close(tester);
  });

  testWidgets('opened on an earlier day, it shows that day\'s week; going '
      'back without a pick hands back nothing', (tester) async {
    await open(tester, showing: Day(2026, 12, 3));
    expect(find.text('30 Nov – 6 Dec'), findsOneWidget);
    expect(find.text('Today'), findsNothing);

    await tapAndSettle(tester, row(3));
    expect(picked, Day(2026, 12, 3));

    await tapAndSettle(tester, find.text('open'));
    await settleUntil(
      tester,
      () => find.byType(ListView).evaluate().isNotEmpty,
    );
    await tester.pageBack();
    await settle(tester);
    expect(closed, isTrue);
    expect(picked, isNull);

    await close(tester);
  });

  testWidgets('a week that can\'t be read says so', (tester) async {
    await open(tester);
    await tester.runAsync(
      () => t.db.customStatement('DROP TABLE session_logs'),
    );
    await tapAndSettle(tester, find.byTooltip('Previous week'));
    await settleUntil(
      tester,
      () => find
          .textContaining('This week couldn\'t be loaded')
          .evaluate()
          .isNotEmpty,
    );

    await close(tester);
  });
}
