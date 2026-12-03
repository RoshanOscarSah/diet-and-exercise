import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import 'app/app.dart';
import 'app/services.dart';
import 'backup/backup_folders.dart';
import 'content/plan.dart';
import 'content/targets.dart';
import 'data/database.dart';
import 'data/repositories/backup_repository.dart';
import 'data/repositories/food_repository.dart';
import 'data/repositories/log_repository.dart';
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

  runApp(
    DietExerciseApp(
      services: Services(
        db: db,
        plan: plan,
        targets: targets,
        logs: LogRepository(db),
        foods: FoodRepository(db),
        settings: settings,
        backups: BackupRepository(
          db,
          settings,
          BackupFolders(),
          autoBackupsKept: targets.autoBackupsKept,
          exportReminderDays: targets.exportReminderDays,
        ),
      ),
    ),
  );
}
