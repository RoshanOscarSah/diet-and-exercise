// dart format width=80
// ignore_for_file: unused_local_variable, unused_import
import 'package:drift/drift.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:diet_exercise/data/database.dart';
import 'package:flutter_test/flutter_test.dart';

import 'generated/schema.dart';

import 'generated/schema_v1.dart' as v1;
import 'generated/schema_v2.dart' as v2;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  group('simple database migrations', () {
    // These simple tests verify all possible schema updates with a simple (no
    // data) migration. This is a quick way to ensure that written database
    // migrations properly alter the schema.
    const versions = GeneratedHelper.versions;
    for (final (i, fromVersion) in versions.indexed) {
      group('from $fromVersion', () {
        for (final toVersion in versions.skip(i + 1)) {
          test('to $toVersion', () async {
            final schema = await verifier.schemaAt(fromVersion);
            final db = AppDatabase(schema.newConnection());
            await verifier.migrateAndValidate(db, toVersion);
            await db.close();
          });
        }
      });
    }
  });

  // Every real migration keeps the data: a v1 database with rows in it is
  // upgraded, and each row comes out unchanged, with the new columns empty.
  test('migration from v1 to v2 keeps every row', () async {
    const updated = '2026-12-04T01:00:00.000Z';
    final oldDayLogs = [
      const v1.DayLogsData(
        date: '2026-12-04',
        weightKg: 70.4,
        waistCm: 96.0,
        bedMinute: 1380,
        wakeMinute: 390,
        moveKcal: 640,
        halfRice: 1,
        fried: 0,
        ateOut: 0,
        foodNote: 'green tea',
        note: 'knee felt fine',
        updatedAt: updated,
      ),
    ];
    final expectedDayLogs = [
      const v2.DayLogsData(
        date: '2026-12-04',
        weightKg: 70.4,
        waistCm: 96.0,
        bedMinute: 1380,
        wakeMinute: 390,
        moveKcal: 640,
        halfRice: 1,
        fried: 0,
        ateOut: 0,
        foodNote: 'green tea',
        note: 'knee felt fine',
        updatedAt: updated,
      ),
    ];
    final oldSessions = [
      const v1.SessionLogsData(
        id: 's1',
        date: '2026-12-04',
        sessionId: 'strength-b',
        rounds: 3,
        done: 0,
        updatedAt: updated,
      ),
    ];
    final oldExercises = [
      const v1.ExerciseLogsData(
        sessionLogId: 's1',
        exerciseId: 'reverse-lunge',
        reps: '[12,12,12]',
        effort: 'right',
        updatedAt: updated,
      ),
    ];
    final oldSettings = [
      const v1.SettingsData(
        key: 'profile',
        value: '{"heightCm":168}',
        updatedAt: updated,
      ),
    ];

    await verifier.testWithDataIntegrity(
      oldVersion: 1,
      newVersion: 2,
      createOld: v1.DatabaseAtV1.new,
      createNew: v2.DatabaseAtV2.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch.insertAll(oldDb.dayLogs, oldDayLogs);
        batch.insertAll(oldDb.sessionLogs, oldSessions);
        batch.insertAll(oldDb.exerciseLogs, oldExercises);
        batch.insertAll(oldDb.settings, oldSettings);
        batch.insert(
          oldDb.schemaMigrations,
          const v1.SchemaMigrationsData(
            version: 1,
            description: 'Created at this version',
            appliedAt: updated,
          ),
        );
      },
      validateItems: (newDb) async {
        expect(await newDb.select(newDb.dayLogs).get(), expectedDayLogs);
        expect((await newDb.select(newDb.sessionLogs).get()).single.rounds, 3);
        expect(
          (await newDb.select(newDb.exerciseLogs).get()).single.reps,
          '[12,12,12]',
        );
        expect(
          (await newDb.select(newDb.settings).get()).single.key,
          'profile',
        );
        final ledger = await newDb.select(newDb.schemaMigrations).get();
        expect([for (final r in ledger) r.version], [1, 2]);
      },
    );
  });
}
