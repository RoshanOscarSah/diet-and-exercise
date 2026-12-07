import 'dart:convert';
import 'dart:io';

import 'package:diet_exercise/backup/backup_folders.dart';
import 'package:diet_exercise/backup/backup_format.dart';
import 'package:diet_exercise/core/clock.dart';
import 'package:diet_exercise/data/database.dart';
import 'package:diet_exercise/data/migrations.dart';
import 'package:diet_exercise/data/repositories/backup_repository.dart';
import 'package:diet_exercise/data/repositories/food_repository.dart';
import 'package:diet_exercise/data/repositories/settings_repository.dart';
import 'package:diet_exercise/features/backup/backup_cubit.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../helpers.dart';
import 'sample_data.dart';

void main() {
  late Directory dir;
  late AppDatabase db;
  late FixedClock clock;
  late BackupRepository backups;
  late SettingsRepository settings;

  BackupRepository repoFor(AppDatabase database) => BackupRepository(
    database,
    SettingsRepository(database, clock: clock),
    BackupFolders(locate: () async => BackupLocation(dir, inICloud: true)),
    clock: clock,
  );

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('backup-test');
    db = memoryDb();
    clock = FixedClock(DateTime(2026, 12, 4, 21));
    settings = SettingsRepository(db, clock: clock);
    backups = repoFor(db);
    await seedSample(db);
  });

  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

  group('export', () {
    test('writes a pretty-printed file with a full manifest', () async {
      final file = await backups.exportJson();
      expect(p.basename(file.path), 'diet-and-exercise-backup-2026-12-04.json');
      final text = await file.readAsString();
      expect(text, contains('\n  "manifest": {\n'));
      final manifest =
          (jsonDecode(text) as Map<String, Object?>)['manifest']!
              as Map<String, Object?>;
      expect(manifest['format'], 'diet-and-exercise-backup');
      expect(manifest['schemaVersion'], currentSchemaVersion);
      expect(manifest['appVersion'], isA<String>());
      expect(
        manifest['exportedAt'],
        DateTime(2026, 12, 4, 21).toUtc().toIso8601String(),
      );
      final counts = manifest['recordCounts']! as Map<String, Object?>;
      expect(counts['dayLogs'], 3);
      expect(counts['foodItems'], FoodRepository.seed.length);
      expect(counts['missedSessions'], 2);
      expect(manifest['dateRange'], {'from': '2026-12-01', 'to': '2026-12-04'});
      expect(await File('${file.path}.part').exists(), isFalse);
      expect(
        (await settings.metaTime(SettingsRepository.lastManualExportAt))!
            .isAtSameMomentAs(clock.now()),
        isTrue,
      );
    });

    test(
      '"Export everything" writes a folder with the JSON and a photos folder',
      () async {
        final folder = await backups.exportEverything();
        expect(
          p.basename(folder.path),
          'diet-and-exercise-everything-2026-12-04',
        );
        expect(
          await File(
            p.join(folder.path, 'diet-and-exercise-backup-2026-12-04.json'),
          ).exists(),
          isTrue,
        );
        expect(await Directory(p.join(folder.path, 'photos')).exists(), isTrue);
      },
    );
  });

  group('import', () {
    test('a round trip through replace gives back the same data', () async {
      final file = await backups.exportJson();
      final other = memoryDb();
      addTearDown(other.close);
      final otherRepo = repoFor(other);
      final preview = await otherRepo.preview(file);
      expect(
        preview.summary,
        '${preview.data.totalRecords} records, 1 Dec 2026 – 4 Dec 2026, schema v$currentSchemaVersion.',
      );
      await otherRepo.import(preview, ImportMode.replace);
      expect(
        dataHash(await otherRepo.readAll()),
        dataHash(await backups.readAll()),
      );
    });

    test('merge: the newer copy of each record wins, and a snapshot is taken first', () async {
      final file = await backups.exportJson();
      // Here: 2 Dec changed later than the file; 4 Dec deleted.
      clock.moment = DateTime(2026, 12, 5, 9);
      await db
          .update(db.dayLogs)
          .replace(
            (await (db.select(
              db.dayLogs,
            )..where((t) => t.date.equals('2026-12-02'))).getSingle()).copyWith(
              note: const Value('changed after export'),
              updatedAt: clock.now().toUtc(),
            ),
          );
      await (db.delete(
        db.dayLogs,
      )..where((t) => t.date.equals('2026-12-04'))).go();

      final preview = await backups.preview(file);
      final result = await backups.import(preview, ImportMode.merge);
      expect(result.added, 1); // 4 Dec, deleted here
      expect(result.updated, 0);
      expect(result.kept, 1); // 2 Dec, changed here after the export
      expect(
        result.same,
        preview.data.totalRecords - 2,
        reason: 'everything else is in both exactly as it is',
      );
      expect(
        mergeSummary('backup.json', result),
        'Merged backup.json: 1 added, 0 updated, ${result.same} already up '
        'to date, 1 kept because the copy here was newer.',
      );
      final notes = {
        for (final r in await db.select(db.dayLogs).get()) r.date: r.note,
      };
      expect(notes, {
        '2026-12-02': 'changed after export',
        '2026-12-03': null,
        '2026-12-04': 'sample note',
      });
      expect(p.split(result.snapshot.path), contains('Before import'));
    });

    test('undo puts back the data as it was before the import', () async {
      final before = dataHash(await backups.readAll());
      final empty = memoryDb();
      addTearDown(empty.close);
      final emptyFile = File(p.join(dir.path, 'empty.json'));
      await emptyFile.writeAsString(
        backupText(
          encodeBackup(await repoFor(empty).readAll(), exportedAt: clock.now()),
        ),
      );

      await backups.import(
        await backups.preview(emptyFile),
        ImportMode.replace,
      );
      expect((await backups.readAll()).totalRecords, 0);
      expect(await backups.lastImportSnapshot(), isNotNull);

      await backups.undoLastImport();
      expect(dataHash(await backups.readAll()), before);
      expect(await backups.lastImportSnapshot(), isNull);
      await expectLater(
        backups.undoLastImport(),
        throwsA(isA<BackupRejected>()),
      );
    });
  });

  group('a rejected file says exactly why', () {
    Future<String> reason(String text) async {
      try {
        readBackup(text);
      } on BackupRejected catch (e) {
        return e.reason;
      }
      fail('accepted');
    }

    late Map<String, Object?> valid;
    setUp(() async {
      valid = jsonDecode(
        backupText(
          encodeBackup(await backups.readAll(), exportedAt: clock.now()),
        ),
      ) as Map<String, Object?>;
    });
    Map<String, Object?> manifest() =>
        valid['manifest']! as Map<String, Object?>;

    test(
      'not JSON',
      () async => expect(
        await reason('{"manifest": '),
        startsWith('This file isn\'t valid JSON'),
      ),
    );
    test(
      'no manifest',
      () async => expect(await reason('{}'), contains('has no manifest')),
    );
    test('another format', () async {
      manifest()['format'] = 'something-else';
      expect(
        await reason(jsonEncode(valid)),
        contains('format "something-else"'),
      );
    });
    test('made by a newer app', () async {
      manifest()['schemaVersion'] = 99;
      expect(
        await reason(jsonEncode(valid)),
        contains('newer version of the app (schema v99)'),
      );
    });
    test('a record missing', () async {
      (valid['dayLogs']! as List<Object?>).removeLast();
      expect(
        await reason(jsonEncode(valid)),
        'The manifest says 3 dayLogs but the file has 2. '
        'The file may be cut short or edited. Nothing was imported.',
      );
    });
    test('a field of the wrong type names its path', () async {
      ((valid['dayLogs']! as List<Object?>).first!
              as Map<String, Object?>)['weightKg'] =
          'heavy';
      final r = await reason(jsonEncode(valid));
      expect(r, contains('dayLogs[0].weightKg'));
    });
    test('the same day twice', () async {
      final days = valid['dayLogs']! as List<Object?>;
      days.add(days.first);
      manifest()['recordCounts'] = {
        ...manifest()['recordCounts']! as Map<String, Object?>,
        'dayLogs': 4,
      };
      expect(await reason(jsonEncode(valid)), contains('twice'));
    });
    test('a file that is not text', () {
      expect(
        () => backups.previewBytes([0xff, 0xfe, 0x00]),
        throwsA(isA<BackupRejected>()),
      );
    });
  });

  group('automatic backups', () {
    test('only when the data changed, keeping the newest seven', () async {
      final first = await backups.autoBackupIfChanged();
      expect(first, isNotNull);
      expect(await backups.autoBackupIfChanged(), isNull);
      for (var i = 0; i < 9; i++) {
        clock.moment = clock.moment.add(const Duration(minutes: 1));
        await settings.saveProfile(
          (await settings.profile())!.copyWith(age: 41 + i),
        );
        expect(await backups.autoBackupIfChanged(), isNotNull);
      }
      final kept = (await Directory(
        p.join(dir.path, 'Automatic'),
      ).list().toList()).whereType<File>().toList();
      expect(kept, hasLength(7));
      expect(kept.any((f) => f.path == first!.path), isFalse);
    });

    test('a failure is recorded for the Backup screen', () async {
      final broken = BackupRepository(
        db,
        settings,
        BackupFolders(
          locate: () async =>
              throw const FileSystemException('iCloud unavailable'),
        ),
        clock: clock,
      );
      await expectLater(
        broken.autoBackupIfChanged(),
        throwsA(isA<FileSystemException>()),
      );
      expect(
        await settings.meta(SettingsRepository.lastAutoBackupError),
        contains('iCloud unavailable'),
      );
    });
  });

  test(
    'the export reminder: due after 14 days, snoozed until tomorrow',
    () async {
      await settings.setMetaTime(
        SettingsRepository.firstLaunchAt,
        DateTime(2026, 11, 20, 9),
      );
      clock.moment = DateTime(2026, 12, 3, 9);
      expect(await backups.exportReminderDue(), isFalse);
      clock.moment = DateTime(2026, 12, 4, 9);
      expect(await backups.exportReminderDue(), isTrue);
      await backups.snoozeReminder();
      clock.moment = DateTime(2026, 12, 4, 23, 59);
      expect(await backups.exportReminderDue(), isFalse);
      clock.moment = DateTime(2026, 12, 5, 0, 1);
      expect(await backups.exportReminderDue(), isTrue);
      await backups.exportJson();
      expect(await backups.exportReminderDue(), isFalse);
    },
  );

  test('the backup list finds manual, automatic and before-import files', () async {
    await backups.exportJson();
    await backups.autoBackupIfChanged();
    final kinds = {for (final f in await backups.list()) f.kind};
    expect(kinds, {'Manual', 'Automatic'});
    final label = (await backups.list())
        .firstWhere((f) => f.kind == 'Automatic')
        .label;
    expect(
      label,
      startsWith(
        'iCloud Drive › Diet & Exercise › Automatic › diet-and-exercise-auto-',
      ),
    );
  });
}
