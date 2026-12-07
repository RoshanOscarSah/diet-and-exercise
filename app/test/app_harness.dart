import 'dart:io';

import 'package:diet_exercise/app/app_cubit.dart';
import 'package:diet_exercise/app/services.dart';
import 'package:diet_exercise/backup/backup_folders.dart';
import 'package:diet_exercise/core/clock.dart';
import 'package:diet_exercise/data/database.dart';
import 'package:diet_exercise/data/repositories/backup_repository.dart';
import 'package:diet_exercise/data/repositories/food_repository.dart';
import 'package:diet_exercise/data/repositories/health_repository.dart';
import 'package:diet_exercise/data/repositories/log_repository.dart';
import 'package:diet_exercise/data/repositories/photo_repository.dart';
import 'package:diet_exercise/data/repositories/reminder_repository.dart';
import 'package:diet_exercise/data/repositories/settings_repository.dart';
import 'package:diet_exercise/ui/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import 'fakes.dart';
import 'helpers.dart';

/// Everything the app wires up in main.dart, on an in-memory database and a
/// temporary folder, with Apple Health and notifications faked. Test data is
/// made up: the repository is public.
class TestApp {
  TestApp._(this.services, this.root, this.health, this.notifier, this.clock);

  final Services services;
  final Directory root;
  final FakeHealth health;
  final FakeNotifier notifier;
  final FixedClock clock;

  AppDatabase get db => services.db;
  SettingsRepository get settings => services.settings;
  LogRepository get logs => services.logs;

  /// Where backups are written, as iCloud Drive › Diet & Exercise.
  Directory get backupFolder => Directory(p.join(root.path, 'backups'));

  /// [inICloud] false is a phone without iCloud Drive; [brokenFolder] is a
  /// backup folder that can't be reached at all.
  static Future<TestApp> open(
    DateTime now, {
    bool inICloud = true,
    bool brokenFolder = false,
  }) async {
    final db = memoryDb();
    final root = await Directory.systemTemp.createTemp('app-test');
    final clock = FixedClock(now);
    final settings = SettingsRepository(db, clock: clock);
    final logs = LogRepository(db, clock: clock);
    final photos = PhotoRepository(
      () async => Directory(p.join(root.path, 'photos')),
      exclude: (_) async {},
    );
    final health = FakeHealth();
    final notifier = FakeNotifier();
    final services = Services(
      db: db,
      plan: plan,
      targets: targets,
      logs: logs,
      foods: FoodRepository(db, clock: clock),
      settings: settings,
      backups: BackupRepository(
        db,
        settings,
        BackupFolders(
          locate: () async {
            if (brokenFolder) throw const FileSystemException('no folder');
            return BackupLocation(
              Directory(p.join(root.path, 'backups')),
              inICloud: inICloud,
            );
          },
        ),
        clock: clock,
        autoBackupsKept: targets.autoBackupsKept,
        exportReminderDays: targets.exportReminderDays,
        photos: photos,
      ),
      photos: photos,
      health: HealthRepository(db, settings, health, clock: clock),
      reminders: ReminderRepository(
        db: db,
        settings: settings,
        logs: logs,
        photos: photos,
        plan: plan,
        photoEveryDays: targets.photoEveryDays,
        notifier: notifier,
        clock: clock,
      ),
      clock: clock,
    );
    return TestApp._(services, root, health, notifier, clock);
  }

  /// The app's own cubit, started, as on launch.
  Future<AppCubit> start() async {
    final app = AppCubit(services);
    await app.start();
    return app;
  }

  Future<void> close() async {
    await db.close();
    if (await root.exists()) await root.delete(recursive: true);
  }

  /// [home] inside the providers and theme the real app gives every screen.
  Widget wrap(AppCubit app, Widget home) => RepositoryProvider.value(
    value: services,
    child: BlocProvider.value(
      value: app,
      child: MaterialApp(theme: buildTheme(), home: home),
    ),
  );
}

/// Lets real database and file work finish, then settles the frames. Drift
/// and dart:io need real time, which widget tests don't give on their own.
Future<void> settle(WidgetTester tester, {int rounds = 3}) async {
  for (var i = 0; i < rounds; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 30)),
    );
    await tester.pumpAndSettle();
  }
}

/// Taps [finder] after scrolling it into view, then [settle]s.
Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await settle(tester);
}

/// A phone-sized screen for the rest of the test.
Future<void> phoneSize(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(const Size(430, 932));
  addTearDown(() => tester.binding.setSurfaceSize(null));
}

/// Like [settle], but keeps going until [done] holds: an action that does
/// several rounds of real file and database work needs more than a few.
Future<void> settleUntil(
  WidgetTester tester,
  bool Function() done, {
  int maxRounds = 300,
}) async {
  for (var i = 0; i < maxRounds && !done(); i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 5)),
    );
    await tester.pump();
  }
  await tester.pumpAndSettle();
  expect(done(), isTrue, reason: 'still waiting after $maxRounds rounds');
}
