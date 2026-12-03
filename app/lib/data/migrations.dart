import 'package:drift/drift.dart';

import 'database.dart';

/// The schema version this build of the app writes, for both the database and
/// backup files.
const currentSchemaVersion = 2;

/// One step of the migration runner.
class MigrationStep {
  const MigrationStep(this.description, this.run);

  final String description;
  final Future<void> Function(Migrator m, AppDatabase db) run;
}

/// The step that brings the database *to* each version, keyed by that version.
///
/// Rules (the README explains them):
/// - Every schema change gets a step here, a schema dump
///   (`dart run drift_dev make-migrations`), and a backup fixture in
///   test/fixtures/backups/.
/// - Never drop or rename a column or table. Add the new one, copy across,
///   and stop reading the old one.
///
/// Example for a future v2:
/// ```dart
/// 2: MigrationStep('Add steps to day logs', (m, db) async {
///   await m.addColumn(db.dayLogs, db.dayLogs.steps);
/// }),
/// ```
final Map<int, MigrationStep> migrationSteps = {
  2: MigrationStep('Add Apple Health values to day logs', (m, db) async {
    final t = db.dayLogs;
    for (final column in [
      t.healthSteps,
      t.healthExerciseMinutes,
      t.healthMoveKcal,
      t.healthWeightKg,
      t.healthBedMinute,
      t.healthWakeMinute,
      t.healthReadAt,
    ]) {
      await m.addColumn(t, column);
    }
  }),
};
