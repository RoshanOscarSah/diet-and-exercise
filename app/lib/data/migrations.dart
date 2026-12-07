import 'package:drift/drift.dart';

import '../core/day.dart';
import '../logic/food_line.dart';
import 'database.dart';

/// The schema version this build of the app writes, for both the database and
/// backup files.
const currentSchemaVersion = 4;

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
  3: MigrationStep(
    'Food entries without numbers; free-text food moved into food entries; '
    'a note on missed sessions',
    (m, db) async {
      // Protein and calories become optional: typed food may not have them.
      await m.alterTable(TableMigration(db.foodEntries));
      await m.addColumn(db.missedSessions, db.missedSessions.note);
      await moveFoodNotes(db);
    },
  ),
  // Every chip so far is green; new chips come from FoodRepository.seed.
  4: MigrationStep('A green or red label on food chips', (m, db) async {
    await m.addColumn(db.foodItems, db.foodItems.rating);
  }),
};

/// Moves each day's free-text food box into a food entry with no numbers,
/// so the day reads as incomplete rather than as if that food were nothing.
/// The box is then emptied: nothing reads it any more.
Future<void> moveFoodNotes(AppDatabase db) async {
  final rows = await (db.select(
    db.dayLogs,
  )..where((t) => t.foodNote.isNotNull())).get();
  for (final row in rows) {
    final name = typedFoodName(row.foodNote!);
    if (name.isNotEmpty) {
      await db
          .into(db.foodEntries)
          .insertOnConflictUpdate(
            FoodEntriesCompanion.insert(
              id: movedFoodNoteId(row.date),
              date: row.date,
              name: name,
              eatenAt: movedFoodNoteTime(Day.parse(row.date)),
              updatedAt: row.updatedAt,
            ),
          );
    }
    await (db.update(db.dayLogs)..where((t) => t.date.equals(row.date))).write(
      const DayLogsCompanion(foodNote: Value(null)),
    );
  }
}
