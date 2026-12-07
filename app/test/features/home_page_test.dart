import 'dart:io';

import 'package:diet_exercise/app/app_cubit.dart';
import 'package:diet_exercise/core/day.dart';
import 'package:diet_exercise/data/database.dart';
import 'package:diet_exercise/data/repositories/settings_repository.dart';
import 'package:diet_exercise/features/checkin/home_page.dart';
import 'package:diet_exercise/logic/health_day.dart';
import 'package:diet_exercise/logic/profile.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../app_harness.dart';

/// The check-in screen: the header and day moves, the totals, the questions
/// it asks on opening, the way to the other screens, and what happens when
/// the app comes back from the background. All numbers are made up.
void main() {
  // Monday 7 Dec 2026, 9 am; the plan started Wednesday 2 Dec.
  final monday = Day(2026, 12, 7);
  final sunday = Day(2026, 12, 6);
  final saturday = Day(2026, 12, 5);
  final someone = Profile(
    heightCm: 170,
    age: 35,
    sex: Sex.male,
    startDate: Day(2026, 12, 2),
  );

  late TestApp t;
  late AppCubit app;

  /// Opens the check-in on Monday. [photosDue] leaves the monthly photo
  /// question on; every other test snoozes it out of the way. [data] runs
  /// before the app starts.
  Future<void> open(
    WidgetTester tester, {
    Future<void> Function()? data,
    bool photosDue = false,
    bool waitForCheckIn = true,
  }) async {
    await phoneSize(tester);
    await tester.runAsync(() async {
      t = await TestApp.open(DateTime(2026, 12, 7, 9));
      await t.settings.saveProfile(someone);
      if (!photosDue) {
        await t.settings.setMeta(
          SettingsRepository.photosSnoozedUntil,
          Day(2027, 1, 31).key,
        );
      }
      await data?.call();
      app = await t.start();
    });
    await tester.pumpWidget(t.wrap(app, const HomePage()));
    if (waitForCheckIn) {
      await settleUntil(
        tester,
        () => find.text('PROTEIN').evaluate().isNotEmpty,
      );
    }
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() async {
      await app.close();
      await t.close();
    });
  }

  Finder tooltip(String name) => find.byTooltip(name);

  IconButton button(WidgetTester tester, String name) =>
      tester.widget<IconButton>(
        find.ancestor(of: tooltip(name), matching: find.byType(IconButton)),
      );

  Future<void> scrollTo(WidgetTester tester, Finder f) => tester
      .scrollUntilVisible(f, 300, scrollable: find.byType(Scrollable).first);

  testWidgets('opens on today, with the week, the date and the totals against '
      'the targets; there is no next day yet', (tester) async {
    await open(tester);

    expect(find.text('TODAY · WEEK 2'), findsOneWidget);
    expect(find.text('Monday 7 December'), findsOneWidget);
    expect(find.text('0 / 120 g'), findsOneWidget);
    expect(find.text('0 / 1,800'), findsOneWidget);
    expect(find.textContaining('Incomplete'), findsNothing);
    expect(button(tester, 'Next day').onPressed, isNull);
    expect(button(tester, 'Previous day').onPressed, isNotNull);

    await close(tester);
  });

  testWidgets('the arrows move a day at a time, never past today, and '
      'tapping the date goes back to today', (tester) async {
    await open(tester);

    await tapAndSettle(tester, tooltip('Previous day'));
    expect(find.text('Sunday 6 December'), findsOneWidget);
    expect(find.text('YESTERDAY · WEEK 1'), findsOneWidget);
    expect(button(tester, 'Next day').onPressed, isNotNull);

    await tapAndSettle(tester, tooltip('Previous day'));
    expect(find.text('Saturday 5 December'), findsOneWidget);
    expect(find.text('WEEK 1'), findsOneWidget);

    await tapAndSettle(tester, tooltip('Next day'));
    expect(find.text('Sunday 6 December'), findsOneWidget);

    await tapAndSettle(tester, find.text('Sunday 6 December'));
    expect(find.text('Monday 7 December'), findsOneWidget);
    expect(find.text('TODAY · WEEK 2'), findsOneWidget);

    // Tapping the date on today does nothing.
    await tapAndSettle(tester, find.text('Monday 7 December'));
    expect(find.text('Monday 7 December'), findsOneWidget);

    await close(tester);
  });

  testWidgets('the totals add up the food, tick protein once it reaches the '
      'target, and show "+?" with the names of food that has no '
      'numbers', (tester) async {
    await open(
      tester,
      data: () async {
        await t.logs.addTypedFood(monday, 'Lentils', proteinG: 80, kcal: 1200);
        await t.logs.addTypedFood(monday, 'Eggs', proteinG: 45, kcal: 700);
      },
    );

    expect(find.text('125 / 120 g  ✓'), findsOneWidget);
    expect(find.text('1,900 / 1,800'), findsOneWidget);
    expect(find.textContaining('Incomplete'), findsNothing);

    // Food added somewhere else, such as an import, reaches the page.
    await tester.runAsync(() async {
      await t.logs.addTypedFood(monday, 'Curry');
      await t.logs.addTypedFood(monday, 'Rice');
    });
    t.services.dataReplaced();
    await settleUntil(
      tester,
      () => find.textContaining('Incomplete').evaluate().isNotEmpty,
    );
    expect(find.text('125+? / 120 g  ✓'), findsOneWidget);
    expect(find.text('1,900+? / 1,800'), findsOneWidget);
    expect(
      find.text('Incomplete: Curry and Rice have no numbers'),
      findsOneWidget,
    );

    await close(tester);
  });

  testWidgets('a day that can\'t be read says so under the header', (
    tester,
  ) async {
    await open(tester, waitForCheckIn: false, data: () async {});
    // Break the food table after launch, so only the check-in fails.
    await tester.runAsync(
      () => t.db.customStatement('DROP TABLE food_entries'),
    );
    t.services.dataReplaced();
    await settleUntil(
      tester,
      () => find
          .textContaining('This day couldn\'t be loaded')
          .evaluate()
          .isNotEmpty,
    );
    expect(find.text('Monday 7 December'), findsOneWidget);
    expect(find.text('PROTEIN'), findsNothing);

    await close(tester);
  });

  testWidgets('a new height reaches the open check-in straight away', (
    tester,
  ) async {
    await open(
      tester,
      data: () =>
          t.logs.updateDay(monday, const DayLogsCompanion(waistCm: Value(89))),
    );
    final ratio = find.textContaining('Waist ÷ height');
    await scrollTo(tester, ratio);
    expect(find.textContaining('0.524'), findsOneWidget);

    await tester.runAsync(
      () => app.updateProfile(
        Profile(
          heightCm: 178,
          age: 35,
          sex: Sex.male,
          startDate: someone.startDate,
        ),
      ),
    );
    await settleUntil(
      tester,
      () => find.textContaining('0.500').evaluate().isNotEmpty,
    );

    await close(tester);
  });

  group('questions on opening', () {
    testWidgets('a scheduled session with no entry is asked about, one day '
        'at a time, and each answer is kept', (tester) async {
      await open(
        tester,
        waitForCheckIn: false,
        // First opened on Saturday: Saturday's run and Sunday's walk have
        // no entry.
        data: () => t.settings.setMetaTime(
          SettingsRepository.firstLaunchAt,
          DateTime(2026, 12, 5, 8),
        ),
      );
      await settleUntil(
        tester,
        () => find.text('Saturday\'s run has no entry').evaluate().isNotEmpty,
      );

      await tapAndSettle(tester, find.text('Did something else'));
      expect(find.text('What did you do instead?'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Long hike');
      await tester.pump();
      await tapAndSettle(tester, find.text('Save'));

      await settleUntil(
        tester,
        () =>
            find.text('Sunday\'s easy walk has no entry').evaluate().isNotEmpty,
      );
      // Back from the reasons leads to the three choices again.
      await tapAndSettle(tester, find.text('Skipped it'));
      expect(find.text('Why was it skipped?'), findsOneWidget);
      await tapAndSettle(tester, find.text('Back'));
      await tapAndSettle(tester, find.text('Did it, forgot to log'));
      expect(find.text('Why wasn\'t it logged?'), findsOneWidget);
      await tapAndSettle(tester, find.text('Tired'));

      await settleUntil(
        tester,
        () => find.text('PROTEIN').evaluate().isNotEmpty,
      );
      expect(find.textContaining('has no entry'), findsNothing);
      expect((app.state as AppReady).missedDays, isEmpty);

      final sat = (await tester.runAsync(() => t.logs.snapshot(saturday)))!;
      final sun = (await tester.runAsync(() => t.logs.snapshot(sunday)))!;
      expect(sat.missedOn!.kind, MissedKind.replaced);
      expect(sat.missedOn!.note, 'Long hike');
      expect(sun.missedOn!.kind, MissedKind.forgotten);
      expect(sun.missedOn!.reason, MissedReason.tired);

      await close(tester);
    });

    testWidgets('"Don\'t ask about this day" closes the question for good', (
      tester,
    ) async {
      await open(
        tester,
        waitForCheckIn: false,
        data: () => t.settings.setMetaTime(
          SettingsRepository.firstLaunchAt,
          DateTime(2026, 12, 6, 8),
        ),
      );
      await settleUntil(
        tester,
        () =>
            find.text('Sunday\'s easy walk has no entry').evaluate().isNotEmpty,
      );
      expect(find.text('SUNDAY 6 DECEMBER'), findsOneWidget);
      await tapAndSettle(tester, find.text('Don\'t ask about this day'));
      await settleUntil(
        tester,
        () => find.text('PROTEIN').evaluate().isNotEmpty,
      );

      final asked = await tester.runAsync(() => t.logs.missedAskedDays());
      expect(asked, contains(sunday));

      await close(tester);
    });

    Future<void> exportOverdue() => t.settings.setMetaTime(
      SettingsRepository.lastManualExportAt,
      DateTime(2026, 11, 20, 9),
    );

    testWidgets('an export two weeks overdue: "Remind me tomorrow" keeps it '
        'quiet until tomorrow', (tester) async {
      await open(tester, waitForCheckIn: false, data: exportOverdue);
      await settleUntil(
        tester,
        () => find.text('Time to export').evaluate().isNotEmpty,
      );
      await tapAndSettle(tester, find.text('Remind me tomorrow'));
      await settleUntil(
        tester,
        () => find.text('PROTEIN').evaluate().isNotEmpty,
      );

      expect((app.state as AppReady).exportReminderDue, isFalse);
      expect(
        await tester.runAsync(() => t.services.backups.exportReminderDue()),
        isFalse,
      );
      t.clock.moment = DateTime(2026, 12, 8, 9);
      expect(
        await tester.runAsync(() => t.services.backups.exportReminderDue()),
        isTrue,
      );

      await close(tester);
    });

    testWidgets('"Export now" opens Backup and writes the export', (
      tester,
    ) async {
      await open(tester, waitForCheckIn: false, data: exportOverdue);
      await settleUntil(
        tester,
        () => find.text('Time to export').evaluate().isNotEmpty,
      );
      await tapAndSettle(tester, find.text('Export now'));
      await settleUntil(
        tester,
        () => find.textContaining('Saved to').evaluate().isNotEmpty,
      );
      expect(find.text('Backup'), findsOneWidget);
      expect((app.state as AppReady).exportReminderDue, isFalse);
      final exports = t.backupFolder.listSync().whereType<File>().where(
        (f) => p.extension(f.path) == '.json',
      );
      expect(exports, hasLength(1));

      await tester.pageBack();
      await settleUntil(
        tester,
        () => find.text('PROTEIN').evaluate().isNotEmpty,
      );

      await close(tester);
    });

    testWidgets('the first photo question: "Remind me tomorrow" snoozes it a '
        'day', (tester) async {
      await open(tester, waitForCheckIn: false, photosDue: true);
      await settleUntil(
        tester,
        () => find.text('Progress photos').evaluate().isNotEmpty,
      );
      expect(find.textContaining('front, side and back'), findsOneWidget);
      await tapAndSettle(tester, find.text('Remind me tomorrow'));
      await settleUntil(
        tester,
        () => find.text('PROTEIN').evaluate().isNotEmpty,
      );

      expect((app.state as AppReady).photosDue, isFalse);
      expect(
        await tester.runAsync(
          () => t.settings.meta(SettingsRepository.photosSnoozedUntil),
        ),
        Day(2026, 12, 8).key,
      );

      await close(tester);
    });

    testWidgets('a month after the last photos, "Take them now" opens Photos '
        'and asks for the front photo', (tester) async {
      await open(
        tester,
        waitForCheckIn: false,
        photosDue: true,
        data: () async {
          // A set from early November, more than 30 days ago.
          final folder = Directory(p.join(t.root.path, 'photos'));
          await folder.create(recursive: true);
          for (final pose in ['front', 'side', 'back']) {
            await File(p.join(folder.path, '2026-11-01_$pose.jpg'))
                .writeAsBytes([0]);
          }
        },
      );
      await settleUntil(
        tester,
        () => find.text('Monthly photos are due').evaluate().isNotEmpty,
      );
      await tapAndSettle(tester, find.text('Take them now'));
      await settleUntil(
        tester,
        () => find.text('Front photo').evaluate().isNotEmpty,
      );
      expect((app.state as AppReady).photosDue, isFalse);

      await close(tester);
    });
  });

  group('header', () {
    testWidgets('This week opens the week, and a day picked there opens its '
        'check-in', (tester) async {
      await open(tester);
      await tapAndSettle(tester, tooltip('This week'));
      await settleUntil(
        tester,
        () => find.text('The week').evaluate().isNotEmpty,
      );
      await tapAndSettle(tester, tooltip('Previous week'));
      await settleUntil(
        tester,
        () => find.text('30 Nov – 6 Dec').evaluate().isNotEmpty,
      );
      await tapAndSettle(tester, find.text('4'));
      await settleUntil(
        tester,
        () => find.text('Friday 4 December').evaluate().isNotEmpty,
      );
      expect(find.text('WEEK 1'), findsOneWidget);

      // Leaving without picking keeps the day.
      await tapAndSettle(tester, tooltip('This week'));
      await settleUntil(
        tester,
        () => find.text('The week').evaluate().isNotEmpty,
      );
      await tester.pageBack();
      await settle(tester);
      expect(find.text('Friday 4 December'), findsOneWidget);

      await close(tester);
    });

    testWidgets('Progress and Settings open their screens', (tester) async {
      await open(tester);
      await tapAndSettle(tester, tooltip('Progress'));
      await settleUntil(
        tester,
        () => find.byType(ListView).evaluate().isNotEmpty,
      );
      expect(find.widgetWithText(AppBar, 'Progress'), findsOneWidget);
      await tester.pageBack();
      await settle(tester);

      await tapAndSettle(tester, tooltip('Settings'));
      expect(find.widgetWithText(AppBar, 'Settings'), findsOneWidget);
      await tester.pageBack();
      await settle(tester);
      expect(find.text('Monday 7 December'), findsOneWidget);

      await close(tester);
    });
  });

  group('Apple Health and coming back', () {
    Future<void> connectHealth() async {
      await t.settings.setMeta(SettingsRepository.healthConnected, 'true');
      t.health.next = const HealthDay(steps: 1200);
    }

    Finder steps(String n) => find.textContaining('$n steps');

    void lifecycle(WidgetTester tester, List<AppLifecycleState> states) {
      for (final state in states) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
    }

    // The steps iOS goes through: to the home screen and back.
    void toBackground(WidgetTester tester) => lifecycle(tester, const [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]);
    void toFront(WidgetTester tester) => lifecycle(tester, const [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]);

    testWidgets('pulling down reads Apple Health again', (tester) async {
      await open(tester, data: connectHealth);
      await scrollTo(tester, steps('1,200'));

      t.health.next = const HealthDay(steps: 4800);
      final list = find.byType(Scrollable).first;
      await tester.drag(list, const Offset(0, 3000));
      await tester.pumpAndSettle();
      await tester.fling(list, const Offset(0, 400), 1000);
      // The indicator's own animation runs before it calls for the refresh.
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      await settle(tester);
      expect(
        (await tester.runAsync(() => t.logs.snapshot(monday)))!
            .log!
            .healthSteps,
        4800,
      );
      await scrollTo(tester, steps('4,800'));

      await close(tester);
    });

    testWidgets('back on the same day, Health is read again in place; a '
        'short trip to Control Center reads nothing', (tester) async {
      await open(tester, data: connectHealth);
      await scrollTo(tester, steps('1,200'));

      t.health.next = const HealthDay(steps: 2500);
      lifecycle(tester, const [
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]);
      await settle(tester);
      expect(steps('1,200'), findsOneWidget);

      toBackground(tester);
      toFront(tester);
      await settleUntil(tester, () => steps('2,500').evaluate().isNotEmpty);
      // Still the same day, in the same place on the page.
      expect(
        find.text('Monday 7 December', skipOffstage: false),
        findsOneWidget,
      );

      await close(tester);
    });

    testWidgets('back on a new day, today moves on to the new day', (
      tester,
    ) async {
      await open(tester);
      toBackground(tester);
      t.clock.moment = DateTime(2026, 12, 8, 7);
      toFront(tester);
      await settleUntil(
        tester,
        () => find.text('Tuesday 8 December').evaluate().isNotEmpty,
      );
      expect(find.text('TODAY · WEEK 2'), findsOneWidget);
      expect(button(tester, 'Next day').onPressed, isNull);

      await close(tester);
    });

    testWidgets('back on a new day, an earlier day being looked at stays', (
      tester,
    ) async {
      await open(tester);
      await tapAndSettle(tester, tooltip('Previous day'));
      await tapAndSettle(tester, tooltip('Previous day'));
      expect(find.text('Saturday 5 December'), findsOneWidget);

      toBackground(tester);
      t.clock.moment = DateTime(2026, 12, 8, 7);
      toFront(tester);
      await settle(tester);
      expect(find.text('Saturday 5 December'), findsOneWidget);

      // Today is now Tuesday, so two steps on reach Monday, then Tuesday.
      await tapAndSettle(tester, tooltip('Next day'));
      await tapAndSettle(tester, tooltip('Next day'));
      expect(find.text('YESTERDAY · WEEK 2'), findsOneWidget);
      await tapAndSettle(tester, tooltip('Next day'));
      expect(find.text('Tuesday 8 December'), findsOneWidget);
      expect(find.text('TODAY · WEEK 2'), findsOneWidget);

      await close(tester);
    });
  });
}
