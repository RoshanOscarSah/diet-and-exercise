import 'dart:convert';
import 'dart:io';

import 'package:diet_exercise/app_version.dart';
import 'package:diet_exercise/backup/backup_folders.dart';
import 'package:diet_exercise/backup/backup_format.dart';
import 'package:diet_exercise/core/day.dart';
import 'package:diet_exercise/data/database.dart';
import 'package:diet_exercise/data/migrations.dart';
import 'package:diet_exercise/data/repositories/backup_repository.dart';
import 'package:diet_exercise/data/repositories/settings_repository.dart';
import 'package:diet_exercise/logic/food_line.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';
import 'sample_data.dart';

File dump(int v) => File('drift_schemas/default/drift_schema_v$v.json');
File fixture(int v) => File('test/fixtures/backups/backup_v$v.json');

/// table → its columns, from a drift_dev schema dump.
Map<String, Set<String>> columnsOf(File file) {
  final json = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
  return {
    for (final e
        in (json['entities']! as List<Object?>).cast<Map<String, Object?>>())
      if (e['type'] == 'table')
        (e['data']! as Map<String, Object?>)['name']! as String: {
          for (final c
              in ((e['data']! as Map<String, Object?>)['columns']!
                      as List<Object?>)
                  .cast<Map<String, Object?>>())
            c['name']! as String,
        },
  };
}

void main() {
  test('the database declares the current schema version', () {
    final db = memoryDb();
    addTearDown(db.close);
    expect(db.schemaVersion, currentSchemaVersion);
  });

  test('app_version.dart matches pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final version = RegExp(
      r'^version:\s*(\S+)',
      multiLine: true,
    ).firstMatch(pubspec)!.group(1);
    expect(appVersion, version);
  });

  test('a new database records its version in the ledger', () async {
    final db = memoryDb();
    addTearDown(db.close);
    final ledger = await SettingsRepository(db).migrationLedger();
    expect([for (final r in ledger) r.version], [currentSchemaVersion]);
  });

  test('every schema version has a schema dump and a backup fixture', () {
    for (var v = 1; v <= currentSchemaVersion; v++) {
      expect(
        dump(v).existsSync(),
        isTrue,
        reason: 'run drift_dev make-migrations for v$v',
      );
      expect(
        fixture(v).existsSync(),
        isTrue,
        reason: 'add test/fixtures/backups/backup_v$v.json',
      );
    }
  });

  test('every migration step exists, and none is missing', () {
    for (var v = 2; v <= currentSchemaVersion; v++) {
      expect(migrationSteps[v], isNotNull, reason: 'no migration step to v$v');
    }
  });

  test('no schema version drops a table or a column', () {
    for (var v = 2; v <= currentSchemaVersion; v++) {
      final before = columnsOf(dump(v - 1));
      final after = columnsOf(dump(v));
      for (final table in before.entries) {
        expect(
          after.keys,
          contains(table.key),
          reason: 'v$v drops the table ${table.key}',
        );
        expect(
          after[table.key],
          containsAll(table.value),
          reason: 'v$v drops a column of ${table.key}',
        );
      }
    }
  });

  for (var v = 1; v <= currentSchemaVersion; v++) {
    test('a v$v backup still imports into the current schema', () async {
      final preview = readBackup(fixture(v).readAsStringSync());
      expect(preview.fileSchemaVersion, v);
      expect(preview.needsUpgrade, v < currentSchemaVersion);

      final dir = await Directory.systemTemp.createTemp('fixture');
      addTearDown(() => dir.delete(recursive: true));
      final db = memoryDb();
      addTearDown(db.close);
      final repo = BackupRepository(
        db,
        SettingsRepository(db),
        BackupFolders(locate: () async => BackupLocation(dir, inICloud: false)),
      );
      final result = await repo.import(preview, ImportMode.merge);
      expect(result.added, preview.data.totalRecords);
      expect((await repo.readAll()).totalRecords, preview.data.totalRecords);
      expect(await SettingsRepository(db).profile(), isNotNull);
    });
  }

  test('chips in a backup from before the labels come in green; a v4 '
      'backup keeps each chip\'s label', () {
    final v3 = readBackup(fixture(3).readAsStringSync()).data;
    expect(v3.foodItems, isNotEmpty);
    expect({for (final c in v3.foodItems) c.rating}, {FoodRating.green});

    final v4 = readBackup(fixture(4).readAsStringSync()).data;
    FoodRating label(String id) =>
        v4.foodItems.firstWhere((c) => c.id == id).rating;
    expect(label('seed-dal'), FoodRating.green);
    expect(label('seed-beer'), FoodRating.red);
  });

  test('a v2 backup\'s free-text food comes in as food without numbers', () {
    final data = readBackup(fixture(2).readAsStringSync()).data;
    final moved = [
      for (final e in data.foodEntries)
        if (e.id.startsWith('note-')) e,
    ];
    expect(
      [for (final e in moved) e.id],
      [movedFoodNoteId('2026-12-02'), movedFoodNoteId('2026-12-04')],
    );
    for (final e in moved) {
      expect(e.name, 'green tea; momo, 4 pieces');
      expect(e.foodItemId, isNull);
      expect(e.proteinG, isNull);
      expect(e.kcal, isNull);
      expect(
        e.eatenAt.isAtSameMomentAs(movedFoodNoteTime(Day.parse(e.date))),
        isTrue,
      );
    }
    // Chip taps keep their numbers.
    for (final e in data.foodEntries.where((e) => e.foodItemId != null)) {
      expect(e.proteinG, isNotNull);
      expect(e.kcal, isNotNull);
    }
  });

  // Writes the fixture for the current version. Run once per schema change:
  //   WRITE_FIXTURE=1 fvm flutter test test/data/migration_test.dart
  test(
    'write the fixture for this version',
    () async {
      final db = memoryDb();
      addTearDown(db.close);
      await seedSample(db);
      final dir = await Directory.systemTemp.createTemp('fixture');
      addTearDown(() => dir.delete(recursive: true));
      final repo = BackupRepository(
        db,
        SettingsRepository(db),
        BackupFolders(locate: () async => BackupLocation(dir, inICloud: false)),
      );
      final text = backupText(
        encodeBackup(
          await repo.readAll(),
          exportedAt: DateTime.utc(2026, 12, 4, 15),
        ),
      );
      await fixture(currentSchemaVersion).writeAsString(text);
    },
    skip: Platform.environment['WRITE_FIXTURE'] == null
        ? 'set WRITE_FIXTURE=1 to rewrite'
        : false,
  );
}
