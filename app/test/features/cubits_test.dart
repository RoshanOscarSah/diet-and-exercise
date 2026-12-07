import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:diet_exercise/backup/backup_folders.dart';
import 'package:diet_exercise/backup/backup_format.dart';
import 'package:diet_exercise/core/clock.dart';
import 'package:diet_exercise/core/day.dart';
import 'package:diet_exercise/data/database.dart';
import 'package:diet_exercise/data/repositories/backup_repository.dart';
import 'package:diet_exercise/data/repositories/food_repository.dart';
import 'package:diet_exercise/data/repositories/log_repository.dart';
import 'package:diet_exercise/data/repositories/settings_repository.dart';
import 'package:diet_exercise/features/backup/backup_cubit.dart';
import 'package:diet_exercise/features/checkin/checkin_cubit.dart';
import 'package:diet_exercise/logic/rules.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers.dart';

class MockBackups extends Mock implements BackupRepository {}

class MockSettings extends Mock implements SettingsRepository {}

void main() {
  group('CheckInCubit', () {
    test(
      'a tap saves at once and the totals, rules and export follow',
      () async {
        final db = memoryDb();
        addTearDown(db.close);
        final clock = FixedClock(DateTime(2026, 12, 4, 9));
        final foods = FoodRepository(db, clock: clock);
        await foods.seedMissing();
        final cubit = CheckInCubit(
          logs: LogRepository(db, clock: clock),
          foods: foods,
          plan: plan,
          targets: targets,
          profile: profile,
          day: Day(2026, 12, 4),
          clock: clock,
        );
        addTearDown(cubit.close);
        await cubit.load();

        var view = (cubit.state as CheckInReady).view;
        expect(view.session?.id, 'strength-b');
        expect(view.foods, hasLength(FoodRepository.seed.length));
        expect(
          view.rules.firstWhere((r) => r.id == RuleId.session).status,
          RuleStatus.pending,
        );

        await cubit.addFood(view.foods.first); // scoop, 25 g
        await cubit.setReps(
          'reverse-lunge',
          2,
          12,
        ); // round 3 counts three rounds done, filling the empty ones
        await cubit.setWeight(70.4);
        view = (cubit.state as CheckInReady).view;
        expect(view.snapshot.proteinG, 25);
        expect(view.snapshot.roundsDone, 3);
        expect(
          view.rules.firstWhere((r) => r.id == RuleId.protein).detail,
          '95 g short',
        );

        final text = await cubit.dayText();
        expect(
          text.split('\n'),
          containsAllInOrder([
            'CHECK-IN 2026-12-04',
            'Weight 70.4 kg',
            'Session: Strength B — 3 rounds',
            '  Reverse lunge 12/12/12',
            'Protein 25 g · Calories 120 (target 120 / 1,800)',
            'Food: scoop',
          ]),
        );
      },
    );

    test('a round counted done takes the numbers its empty cells show, '
        'keeps what was entered, and leaves push-ups to be typed', () async {
      // Wednesday 2 Dec (Strength A), filled in the next day as on the
      // phone: an effort, push-ups typed for two rounds, one press changed.
      final db = memoryDb();
      addTearDown(db.close);
      final clock = FixedClock(DateTime(2026, 12, 3, 20));
      final foods = FoodRepository(db, clock: clock);
      await foods.seedMissing();
      final cubit = CheckInCubit(
        logs: LogRepository(db, clock: clock),
        foods: foods,
        plan: plan,
        targets: targets,
        profile: profile,
        day: Day(2026, 12, 2),
        clock: clock,
      );
      addTearDown(cubit.close);
      await cubit.load();
      var view = (cubit.state as CheckInReady).view;
      expect(view.session?.id, 'strength-a');
      List<int?> reps(String id) =>
          view.snapshot.exerciseLog(id)?.reps ?? const [];

      await cubit.setEffort('goblet-squat', Effort.failure);
      await cubit.setReps('push-up', 0, 10);
      await cubit.setReps('push-up', 1, 9); // the count goes to 2
      await cubit.setReps('one-arm-overhead-press', 0, 10);

      view = (cubit.state as CheckInReady).view;
      expect(view.snapshot.roundsDone, 2);
      expect(reps('goblet-squat'), [15, 15]);
      expect(view.snapshot.exerciseLog('goblet-squat')?.effort, Effort.failure);
      expect(reps('push-up'), [10, 9]);
      expect(reps('one-arm-overhead-press'), [10, 12]);
      expect(reps('plank'), [45, 45]);
      expect(reps('concentration-curl'), [12, 12]);

      final text = await cubit.dayText();
      expect(
        text.split('\n'),
        containsAllInOrder([
          'Session: Strength A — 2 rounds',
          '  Goblet squat 15/15',
          '  Push-ups 10/9',
          '  One-arm overhead press 10/12',
          '  Plank 45/45 s',
          '  Concentration curl 12/12',
        ]),
      );

      // Lowering the count clears the rounds it drops, typed values too, so
      // − undoes a +. The effort stays...
      await cubit.setRounds(1);
      view = (cubit.state as CheckInReady).view;
      expect(view.snapshot.roundsDone, 1);
      expect(reps('goblet-squat'), [15]);
      expect(reps('push-up'), [10]);
      expect(reps('one-arm-overhead-press'), [10]);
      expect(reps('plank'), [45]);
      expect(view.snapshot.exerciseLog('goblet-squat')?.effort, Effort.failure);

      // ...and + fills the rounds again from what their cells show.
      await cubit.setRounds(3);
      view = (cubit.state as CheckInReady).view;
      expect(view.snapshot.roundsDone, 3);
      expect(reps('goblet-squat'), [15, 15, 15]);
      expect(reps('one-arm-overhead-press'), [10, 12, 12]);
      expect(reps('plank'), [45, 45, 45]);
      expect(reps('push-up'), [10]);

      // Down to none, nothing is left but the effort.
      await cubit.setRounds(0);
      view = (cubit.state as CheckInReady).view;
      expect(view.snapshot.roundsDone, 0);
      expect(reps('goblet-squat'), isEmpty);
      expect(reps('push-up'), isEmpty);
    });
  });

  group('BackupCubit never fails silently', () {
    late MockBackups backups;
    late MockSettings settings;
    final location = BackupLocation(Directory.systemTemp, inICloud: true);

    setUp(() {
      backups = MockBackups();
      settings = MockSettings();
      when(() => backups.location()).thenAnswer((_) async => location);
      when(() => backups.list()).thenAnswer((_) async => const []);
      when(() => backups.lastImportSnapshot()).thenAnswer((_) async => null);
      when(() => settings.metaTime(any())).thenAnswer((_) async => null);
      when(() => settings.meta(any())).thenAnswer((_) async => null);
    });

    BackupCubit build({PickedFile? picked}) => BackupCubit(
      backups: backups,
      settings: settings,
      pickFile: () async => picked,
      onDataReplaced: () async {},
    );

    blocTest<BackupCubit, BackupState>(
      'a rejected file shows its reason',
      setUp: () =>
          when(() => backups.previewBytes(any()))
              .thenThrow(const BackupRejected('not a backup')),
      build: () => build(picked: (name: 'x.json', bytes: [1])),
      act: (c) async {
        await c.load();
        await c.pickAndPreview();
      },
      skip: 1,
      expect: () => [
        isA<BackupError>().having(
          (s) => s.message,
          'message',
          'x.json: not a backup',
        ),
      ],
    );

    blocTest<BackupCubit, BackupState>(
      'an export that throws shows the error',
      setUp: () =>
          when(() => backups.exportJson())
              .thenThrow(const FileSystemException('disk full')),
      build: build,
      act: (c) async {
        await c.load();
        await c.exportJson();
      },
      skip: 1,
      expect: () => [
        isA<BackupWorking>(),
        isA<BackupError>().having(
          (s) => s.message,
          'message',
          contains('disk full'),
        ),
      ],
    );

    blocTest<BackupCubit, BackupState>(
      'cancelling Files changes nothing',
      build: build,
      act: (c) async {
        await c.load();
        await c.pickAndPreview();
      },
      expect: () => [isA<BackupIdle>()],
    );
  });
}
