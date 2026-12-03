import 'dart:io';

import 'package:diet_exercise/core/clock.dart';
import 'package:diet_exercise/core/day.dart';
import 'package:diet_exercise/data/database.dart';
import 'package:diet_exercise/data/notifications/notifier.dart';
import 'package:diet_exercise/data/repositories/food_repository.dart';
import 'package:diet_exercise/data/repositories/log_repository.dart';
import 'package:diet_exercise/data/repositories/photo_repository.dart';
import 'package:diet_exercise/data/repositories/reminder_repository.dart';
import 'package:diet_exercise/data/repositories/settings_repository.dart';
import 'package:diet_exercise/features/settings/reminders_section.dart';
import 'package:diet_exercise/logic/reminders.dart';
import 'package:diet_exercise/ui/theme.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../helpers.dart';

/// Records what would reach iOS.
class FakeNotifier implements Notifier {
  bool allowed = true;
  int asked = 0;
  int openedSettings = 0;
  List<PlannedReminder>? scheduled;

  @override
  Future<bool> permitted() async => allowed;

  @override
  Future<bool> requestPermission() async {
    asked++;
    return allowed;
  }

  @override
  Future<void> replaceAll(List<PlannedReminder> reminders) async =>
      scheduled = reminders;

  @override
  Future<void> openSettings() async => openedSettings++;
}

void main() {
  late AppDatabase db;
  late SettingsRepository settings;
  late LogRepository logs;
  late FakeNotifier notifier;
  late ReminderRepository reminders;
  late Directory root;
  late PhotoRepository photos;
  // Thursday 3 Dec 2026, a run day, early morning.
  final clock = FixedClock(DateTime(2026, 12, 3, 6));
  final thursday = Day(2026, 12, 3);

  setUp(() async {
    db = memoryDb();
    settings = SettingsRepository(db, clock: clock);
    logs = LogRepository(db, clock: clock);
    notifier = FakeNotifier();
    root = await Directory.systemTemp.createTemp('reminders-test');
    photos = PhotoRepository(
      () async => Directory(p.join(root.path, 'photos')),
      exclude: (_) async {},
    );
    reminders = ReminderRepository(
      db: db,
      settings: settings,
      logs: logs,
      photos: photos,
      plan: plan,
      photoEveryDays: targets.photoEveryDays,
      notifier: notifier,
      clock: clock,
    );
  });

  tearDown(() async {
    await db.close();
    await root.delete(recursive: true);
  });

  List<PlannedReminder> of(ReminderKind kind) => [
    for (final r in notifier.scheduled!)
      if (r.kind == kind) r,
  ];

  group('ReminderRepository', () {
    test('nothing is scheduled before the profile exists', () async {
      notifier.scheduled = null;
      expect(await reminders.sync(), isEmpty);
      expect(notifier.scheduled, isEmpty);
    });

    test('plans from the log: what was logged today shapes tonight', () async {
      await settings.saveProfile(profile);
      await reminders.sync();
      expect(
        of(ReminderKind.checkIn).first.body,
        'Still to log today: food and the run.',
      );

      await FoodRepository(db, clock: clock).seedIfEmpty();
      await logs.addFood(thursday, (await db.select(db.foodItems).get()).first);
      await logs.chooseSession(thursday, 'run');
      await logs.setDone(thursday, 'run', true);
      await logs.updateDay(
        Day(2026, 12, 1),
        const DayLogsCompanion(waistCm: Value(90.0)),
      );
      await photos.save(
        Day(2026, 12, 2),
        Pose.front,
        File(p.join(root.path, 'x.jpg'))..writeAsBytesSync([1]),
      );
      await reminders.sync();

      // Today is done: the next workout and check-in are Friday's.
      expect(of(ReminderKind.workout).first.at, DateTime(2026, 12, 4, 7, 30));
      expect(of(ReminderKind.checkIn).first.at, DateTime(2026, 12, 4, 21));
      expect(of(ReminderKind.waist).single.at, DateTime(2026, 12, 8, 7));
      expect(of(ReminderKind.photos).single.at, DateTime(2027, 1, 1, 8));
    });

    test('settings are kept on this phone and drive the plan', () async {
      await settings.saveProfile(profile);
      var prefs = await reminders.prefs();
      expect(prefs, ReminderPrefs.defaults());
      prefs = prefs.withSetting(
        ReminderKind.workout,
        const ReminderSetting(on: true, minute: 18 * 60),
      );
      await reminders.savePrefs(prefs);
      expect(await reminders.prefs(), prefs);
      await reminders.sync();
      expect(of(ReminderKind.workout).first.at, DateTime(2026, 12, 3, 18));
    });

    test('without permission nothing is handed to iOS', () async {
      await settings.saveProfile(profile);
      notifier.allowed = false;
      expect(await reminders.sync(), isEmpty);
      expect(notifier.scheduled, isNull);
    });

    test('the permission sheet is shown once', () async {
      await settings.saveProfile(profile);
      expect(await reminders.askOnce(), isTrue);
      expect(await reminders.askOnce(), isTrue);
      expect(notifier.asked, 1);
    });

    test('with every reminder off, the sheet is not shown and nothing is '
        'scheduled', () async {
      await settings.saveProfile(profile);
      var prefs = ReminderPrefs.defaults();
      for (final k in ReminderKind.values) {
        prefs = prefs.withSetting(k, prefs[k].copyWith(on: false));
      }
      await reminders.savePrefs(prefs);
      expect(await reminders.askOnce(), isFalse);
      expect(notifier.asked, 0);
      await reminders.sync();
      expect(notifier.scheduled, isEmpty);
    });
  });

  group('Reminders section', () {
    Future<RemindersCubit> pump(WidgetTester tester) async {
      late RemindersCubit cubit;
      await tester.runAsync(() async {
        await settings.saveProfile(profile);
        cubit = RemindersCubit(reminders);
        await cubit.load();
      });
      await tester.binding.setSurfaceSize(const Size(430, 1400));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        MaterialApp(
          theme: buildTheme(),
          home: Scaffold(
            body: SingleChildScrollView(
              child: BlocProvider.value(
                value: cubit,
                child: const RemindersSection(),
              ),
            ),
          ),
        ),
      );
      return cubit;
    }

    Future<void> settle(WidgetTester tester) async {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('every reminder with its time and a switch; turning one off '
        'saves and re-plans', (tester) async {
      final cubit = await pump(tester);
      for (final k in ReminderKind.values) {
        expect(find.text(k.label), findsOneWidget);
      }
      expect(find.text('07:30'), findsOneWidget);
      expect(find.text('21:00'), findsOneWidget);
      expect(find.byType(Switch), findsNWidgets(ReminderKind.values.length));
      expect(find.textContaining('Notifications are off'), findsNothing);

      notifier.scheduled = null;
      await tester.tap(find.byType(Switch).first);
      // Saving and re-planning touch the database and the photo folder:
      // let real time pass and pump until the re-plan lands.
      for (var i = 0; i < 100 && notifier.scheduled == null; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump();
      }
      expect(cubit.state.prefs[ReminderKind.workout].on, isFalse);
      late ReminderPrefs saved;
      await tester.runAsync(() async => saved = await reminders.prefs());
      expect(saved[ReminderKind.workout].on, isFalse);
      expect(
        notifier.scheduled!.any((r) => r.kind == ReminderKind.workout),
        isFalse,
      );
      await tester.runAsync(cubit.close);
    });

    testWidgets('when iOS has notifications off, it says so and offers '
        'iOS Settings', (tester) async {
      notifier.allowed = false;
      final cubit = await pump(tester);
      expect(find.textContaining('Notifications are off'), findsOneWidget);
      await tester.tap(find.text('Open iOS Settings'));
      await settle(tester);
      expect(notifier.openedSettings, 1);
      await tester.runAsync(cubit.close);
    });
  });
}
