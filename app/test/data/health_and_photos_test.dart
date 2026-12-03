import 'dart:io';

import 'package:diet_exercise/backup/backup_folders.dart';
import 'package:diet_exercise/core/clock.dart';
import 'package:diet_exercise/core/day.dart';
import 'package:diet_exercise/data/database.dart';
import 'package:diet_exercise/data/health/health_source.dart';
import 'package:diet_exercise/data/repositories/backup_repository.dart';
import 'package:diet_exercise/data/repositories/health_repository.dart';
import 'package:diet_exercise/data/repositories/log_repository.dart';
import 'package:diet_exercise/data/repositories/photo_repository.dart';
import 'package:diet_exercise/data/repositories/settings_repository.dart';
import 'package:diet_exercise/logic/day_export.dart';
import 'package:diet_exercise/logic/health_day.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../helpers.dart';

class FakeHealth implements HealthSource {
  HealthDay next = const HealthDay();
  bool asked = false;
  bool fail = false;

  @override
  Future<void> requestAccess() async => asked = true;

  @override
  Future<HealthDay> read(Day day) async {
    if (fail) throw StateError('Health unavailable');
    return next;
  }
}

void main() {
  final day = Day(2026, 12, 3);
  final clock = FixedClock(DateTime(2026, 12, 3, 9));

  group('HealthRepository', () {
    late AppDatabase db;
    late FakeHealth source;
    late HealthRepository health;
    late LogRepository logs;

    setUp(() {
      db = memoryDb();
      source = FakeHealth();
      health = HealthRepository(
        db,
        SettingsRepository(db, clock: clock),
        source,
        clock: clock,
      );
      logs = LogRepository(db, clock: clock);
    });
    tearDown(() => db.close());

    test('reads nothing until connected, and asks once on connect', () async {
      source.next = const HealthDay(steps: 9000);
      expect(await health.refresh(day), isFalse);
      expect((await logs.snapshot(day)).log, isNull);

      await health.connect();
      expect(source.asked, isTrue);
      expect(await health.connected(), isTrue);
      expect((await logs.snapshot(day)).log!.healthSteps, 9000);

      await health.disconnect();
      expect(await health.connected(), isFalse);
      // Values already read stay.
      expect((await logs.snapshot(day)).log!.healthSteps, 9000);
    });

    test('fills in what was not typed; a typed value always wins', () async {
      await health.connect();
      await logs.updateDay(day, const DayLogsCompanion(weightKg: Value(79.6)));
      source.next = const HealthDay(
        steps: 11250,
        exerciseMinutes: 62,
        moveKcal: 610,
        weightKg: 80.2,
        bedMinute: 23 * 60 + 10,
        wakeMinute: 6 * 60 + 40,
      );
      expect(await health.refresh(day), isTrue);
      final log = (await logs.snapshot(day)).log!;
      expect(log.weight, 79.6);
      expect(log.weightFromHealth, isFalse);
      expect(log.move, 610);
      expect(log.moveFromHealth, isTrue);
      expect(log.sleep, (23 * 60 + 10, 6 * 60 + 40));
      expect(log.healthReadAt, isNotNull);

      final text = buildDayExport(
        snapshot: await logs.snapshot(day),
        plan: plan,
        targets: targets,
        profile: profile,
      ).format();
      expect(text, contains('Steps 11,250'));
    });

    test('a failed read or an empty day leaves the log alone', () async {
      await health.connect();
      source.fail = true;
      expect(await health.refresh(day), isFalse);
      source.fail = false;
      source.next = const HealthDay();
      expect(await health.refresh(day), isTrue);
      expect((await logs.snapshot(day)).log, isNull);
    });

    test('nothing is written when Health has nothing new', () async {
      await health.connect();
      source.next = const HealthDay(steps: 500);
      await health.refresh(day);
      final first = (await logs.snapshot(day)).log!.updatedAt;
      clock.moment = clock.moment.add(const Duration(hours: 1));
      await health.refresh(day);
      expect((await logs.snapshot(day)).log!.updatedAt, first);
      clock.moment = DateTime(2026, 12, 3, 9);
    });
  });

  group('PhotoRepository', () {
    late Directory root;
    late List<String> excluded;
    late PhotoRepository photos;

    setUp(() async {
      root = await Directory.systemTemp.createTemp('photos-test');
      excluded = [];
      photos = PhotoRepository(
        () async => Directory(p.join(root.path, 'photos')),
        exclude: (path) async => excluded.add(path),
      );
    });
    tearDown(() => root.delete(recursive: true));

    Future<File> picture(String name) async =>
        File(p.join(root.path, name))..writeAsBytesSync([1, 2, 3]);

    test('saves, lists, replaces and deletes; the folder is kept out of '
        'device backups', () async {
      expect(await photos.all(), isEmpty);
      expect(excluded, [p.join(root.path, 'photos')]);

      await photos.save(day, Pose.back, await picture('a.jpg'));
      await photos.save(day, Pose.front, await picture('b.jpg'));
      await photos.save(Day(2026, 11, 3), Pose.side, await picture('c.jpg'));
      final again = await photos.save(
        day,
        Pose.front,
        File(p.join(root.path, 'd.jpg'))..writeAsBytesSync([9]),
      );

      final all = await photos.all();
      expect(
        [for (final x in all) '${x.day.key} ${x.pose.name}'],
        ['2026-11-03 side', '2026-12-03 front', '2026-12-03 back'],
      );
      expect(again.file.readAsBytesSync(), [9]);
      expect(await photos.setDays(), [Day(2026, 11, 3), day]);

      await photos.delete(all.first);
      expect(await photos.setDays(), [day]);
      expect(excluded, hasLength(1));
    });

    test('"Export everything" copies the photos; the JSON has none', () async {
      await photos.save(day, Pose.front, await picture('a.jpg'));
      final db = memoryDb();
      addTearDown(db.close);
      final out = Directory(p.join(root.path, 'export'));
      final backups = BackupRepository(
        db,
        SettingsRepository(db, clock: clock),
        BackupFolders(locate: () async => BackupLocation(out, inICloud: false)),
        clock: clock,
        photos: photos,
      );
      final folder = await backups.exportEverything();
      final copied = File(
        p.join(folder.path, 'photos', '2026-12-03_front.jpg'),
      );
      expect(copied.existsSync(), isTrue);
      final json = folder
          .listSync()
          .whereType<File>()
          .singleWhere((f) => f.path.endsWith('.json'))
          .readAsStringSync();
      expect(json, isNot(contains('.jpg')));
    });
  });
}
