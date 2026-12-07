// dart format width=80
// ignore_for_file: unused_local_variable, unused_import
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift_dev/api/migrations_native.dart';
import 'package:diet_exercise/core/day.dart';
import 'package:diet_exercise/data/database.dart';
import 'package:diet_exercise/logic/food_line.dart';
import 'package:flutter_test/flutter_test.dart';

import 'generated/schema.dart';

import 'generated/schema_v1.dart' as v1;
import 'generated/schema_v2.dart' as v2;
import 'generated/schema_v3.dart' as v3;
import 'generated/schema_v4.dart' as v4;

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

  // v3: protein and calories become optional, each day's free-text food box
  // becomes a food entry with no numbers, and missed sessions get a note.
  test('migration from v2 to v3 moves free-text food into entries '
      'without numbers and keeps every other row', () async {
    const updated = '2026-12-04T01:00:00.000Z';
    const eaten = '2026-12-03T06:00:00.000Z';
    final ledger = [
      const v2.SchemaMigrationsData(
        version: 1,
        description: 'Created at this version',
        appliedAt: updated,
      ),
      const v2.SchemaMigrationsData(
        version: 2,
        description: 'Add Apple Health values to day logs',
        appliedAt: updated,
      ),
    ];

    await verifier.testWithDataIntegrity(
      oldVersion: 2,
      newVersion: 3,
      createOld: v2.DatabaseAtV2.new,
      createNew: v3.DatabaseAtV3.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch.insertAll(oldDb.dayLogs, [
          const v2.DayLogsData(
            date: '2026-12-02',
            foodNote: 'dal bhat\nmilk tea',
            note: 'knee felt fine',
            updatedAt: updated,
          ),
          const v2.DayLogsData(
            date: '2026-12-03',
            weightKg: 70.4,
            updatedAt: updated,
          ),
          const v2.DayLogsData(
            date: '2026-12-04',
            foodNote: '  ',
            updatedAt: updated,
          ),
        ]);
        batch.insert(
          oldDb.foodEntries,
          const v2.FoodEntriesData(
            id: 'e1',
            date: '2026-12-03',
            foodItemId: 'scoop',
            name: 'scoop',
            proteinG: 25,
            kcal: 120,
            eatenAt: eaten,
            updatedAt: updated,
          ),
        );
        batch.insert(
          oldDb.missedSessions,
          const v2.MissedSessionsData(
            date: '2026-12-01',
            sessionId: 'run',
            kind: 'skipped',
            reason: 'travel',
            answeredAt: updated,
            updatedAt: updated,
          ),
        );
        batch.insertAll(oldDb.schemaMigrations, ledger);
      },
      validateItems: (newDb) async {
        // The box is emptied on every day; the other columns are untouched.
        final days = await newDb.select(newDb.dayLogs).get();
        expect([for (final d in days) d.foodNote], [null, null, null]);
        expect(days.first.note, 'knee felt fine');
        expect(days[1].weightKg, 70.4);

        final food = await (newDb.select(
          newDb.foodEntries,
        )..orderBy([(t) => OrderingTerm.asc(t.date)])).get();
        expect(food, hasLength(2)); // a blank box adds nothing
        final moved = food.first;
        expect(moved.id, movedFoodNoteId('2026-12-02'));
        expect(moved.date, '2026-12-02');
        expect(moved.foodItemId, isNull);
        expect(moved.name, 'dal bhat; milk tea');
        expect(moved.proteinG, isNull);
        expect(moved.kcal, isNull);
        expect(
          DateTime.parse(moved.eatenAt)
              .isAtSameMomentAs(movedFoodNoteTime(Day(2026, 12, 2))),
          isTrue,
        );
        expect(moved.updatedAt, updated);
        // A chip tap keeps its numbers.
        expect(
          food.last,
          const v3.FoodEntriesData(
            id: 'e1',
            date: '2026-12-03',
            foodItemId: 'scoop',
            name: 'scoop',
            proteinG: 25,
            kcal: 120,
            eatenAt: eaten,
            updatedAt: updated,
          ),
        );

        final missed = (await newDb.select(newDb.missedSessions).get()).single;
        expect(missed.kind, 'skipped');
        expect(missed.reason, 'travel');
        expect(missed.note, isNull);

        final rows = await newDb.select(newDb.schemaMigrations).get();
        expect([for (final r in rows) r.version], [1, 2, 3]);
      },
    );
  });

  test('migration from v3 to v4 labels every existing chip green and '
      'keeps it as it was', () async {
    const updated = '2026-12-06T01:00:00.000Z';
    final ledger = [
      for (final (v, what) in [
        (1, 'Created at this version'),
        (2, 'Add Apple Health values to day logs'),
        (3, 'Food without numbers'),
      ])
        v3.SchemaMigrationsData(
          version: v,
          description: what,
          appliedAt: updated,
        ),
    ];

    await verifier.testWithDataIntegrity(
      oldVersion: 3,
      newVersion: 4,
      createOld: v3.DatabaseAtV3.new,
      createNew: v4.DatabaseAtV4.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch.insertAll(oldDb.foodItems, [
          const v3.FoodItemsData(
            id: 'scoop',
            name: '1 scoop protein in water',
            shortName: 'scoop',
            proteinG: 25,
            kcal: 120,
            sortOrder: 0,
            archived: 0,
            updatedAt: updated,
          ),
          const v3.FoodItemsData(
            id: 'old',
            name: 'An archived chip',
            shortName: 'old',
            proteinG: 3,
            kcal: 90,
            sortOrder: 1,
            archived: 1,
            updatedAt: updated,
          ),
        ]);
        batch.insertAll(oldDb.schemaMigrations, ledger);
      },
      validateItems: (newDb) async {
        final chips = await (newDb.select(
          newDb.foodItems,
        )..orderBy([(t) => OrderingTerm.asc(t.sortOrder)])).get();
        expect([for (final c in chips) c.id], ['scoop', 'old']);
        expect([for (final c in chips) c.rating], ['green', 'green']);
        expect(chips.first.proteinG, 25);
        expect(chips.first.kcal, 120);
        expect(chips.last.archived, 1);
        expect(chips.last.updatedAt, updated);

        final rows = await newDb.select(newDb.schemaMigrations).get();
        expect([for (final r in rows) r.version], [1, 2, 3, 4]);
      },
    );
  });
}
