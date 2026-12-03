import 'dart:io';

import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'app/app.dart';
import 'app/services.dart';
import 'backup/backup_folders.dart';
import 'content/plan.dart';
import 'content/targets.dart';
import 'data/database.dart';
import 'data/health/health_source.dart';
import 'data/notifications/notifier.dart';
import 'data/repositories/backup_repository.dart';
import 'data/repositories/food_repository.dart';
import 'data/repositories/health_repository.dart';
import 'data/repositories/log_repository.dart';
import 'data/repositories/photo_repository.dart';
import 'data/repositories/reminder_repository.dart';
import 'data/repositories/settings_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  // The database lives in Application Support, not Documents: Documents is
  // visible in the Files app, and only backups belong there.
  final db = AppDatabase(
    driftDatabase(
      name: 'diet_exercise',
      native: const DriftNativeOptions(
        databaseDirectory: getApplicationSupportDirectory,
      ),
    ),
  );
  final plan = Plan.fromJsonString(
    await rootBundle.loadString('assets/exercises.json'),
  );
  final targets = Targets.fromJsonString(
    await rootBundle.loadString('assets/targets.json'),
  );
  final settings = SettingsRepository(db);
  // Progress photos: private to the app, never in iCloud.
  final photos = PhotoRepository(
    () async => Directory(
      p.join((await getApplicationSupportDirectory()).path, 'photos'),
    ),
  );

  final logs = LogRepository(db);

  runApp(
    DietExerciseApp(
      services: Services(
        db: db,
        plan: plan,
        targets: targets,
        logs: logs,
        foods: FoodRepository(db),
        settings: settings,
        backups: BackupRepository(
          db,
          settings,
          BackupFolders(),
          autoBackupsKept: targets.autoBackupsKept,
          exportReminderDays: targets.exportReminderDays,
          photos: photos,
        ),
        photos: photos,
        health: HealthRepository(db, settings, AppleHealth()),
        reminders: ReminderRepository(
          db: db,
          settings: settings,
          logs: logs,
          photos: photos,
          plan: plan,
          photoEveryDays: targets.photoEveryDays,
          notifier: LocalNotifier(),
        ),
      ),
    ),
  );
}
