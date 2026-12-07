import 'dart:convert';
import 'dart:io';

import 'package:diet_exercise/app/app_cubit.dart';
import 'package:diet_exercise/core/day.dart';
import 'package:diet_exercise/data/database.dart';
import 'package:diet_exercise/data/repositories/settings_repository.dart';
import 'package:diet_exercise/features/backup/backup_cubit.dart';
import 'package:diet_exercise/features/backup/backup_page.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../app_harness.dart';
import '../data/sample_data.dart';

/// The Backup screen, end to end against real files: export, the preview of
/// a picked file, merge, replace and undo.
void main() {
  // Monday 7 Dec 2026, 9 am.
  final monday = DateTime(2026, 12, 7, 9);
  final sunday = Day(2026, 12, 6);

  late TestApp t;
  late AppCubit app;
  late BackupCubit cubit;
  PickedFile? picked;
  var replaced = 0;

  Future<void> open(
    WidgetTester tester, {
    bool inICloud = true,
    Future<void> Function()? before,
  }) async {
    await phoneSize(tester);
    picked = null;
    replaced = 0;
    await tester.runAsync(() async {
      t = await TestApp.open(monday, inICloud: inICloud);
      await seedSample(t.db);
      app = await t.start();
      await before?.call();
      cubit = BackupCubit(
        backups: t.services.backups,
        settings: t.settings,
        pickFile: () async => picked,
        onDataReplaced: () async {
          replaced++;
          t.services.dataReplaced();
          await app.reload();
        },
      );
      await cubit.load();
    });
    await tester.pumpWidget(
      t.wrap(app, BlocProvider.value(value: cubit, child: const BackupPage())),
    );
    await settle(tester);
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() async {
      await cubit.close();
      await app.close();
      await t.close();
    });
  }

  /// A backup of the data as it is now, as if picked in Files.
  Future<void> pickCurrentData(WidgetTester tester) async {
    await tester.runAsync(() async {
      final file = await t.services.backups.exportJson();
      picked = (name: 'backup.json', bytes: await file.readAsBytes());
    });
  }

  Future<int> dayLogCount(WidgetTester tester) async =>
      (await tester.runAsync(() => t.db.select(t.db.dayLogs).get()))!.length;

  Future<void> logSundayWeight(WidgetTester tester) => tester.runAsync(
    () =>
        t.logs.updateDay(sunday, const DayLogsCompanion(weightKg: Value(79.9))),
  );

  Finder banner(String text) => find.textContaining(text);

  /// Taps [label], then waits for the work it starts to finish.
  Future<void> run(WidgetTester tester, String label) async {
    await tapAndSettle(tester, find.text(label));
    await settleUntil(tester, () => cubit.state is! BackupWorking);
  }

  /// The notice banner sits at the top of the list.
  Future<void> toTop(WidgetTester tester) async {
    await tester.drag(find.byType(ListView).first, const Offset(0, 3000));
    await tester.pumpAndSettle();
  }

  /// The backups to restore from sit at the foot of the list.
  Future<void> toList(WidgetTester tester, Finder item) => tester
      .scrollUntilVisible(item, 300, scrollable: find.byType(Scrollable).first);

  testWidgets('shows where backups go and when each kind last ran', (
    tester,
  ) async {
    await open(tester);
    expect(find.text('iCloud Drive › Diet & Exercise'), findsOneWidget);
    expect(find.textContaining('isn\'t available'), findsNothing);
    expect(find.text('never'), findsOneWidget); // no export yet
    // The launch wrote an automatic backup, listed to restore from (the
    // list shows the file's own time, so only the kind is checked there).
    expect(find.text('7 Dec 2026, 09:00'), findsOneWidget);
    await toList(tester, find.textContaining('Automatic · '));
    expect(find.textContaining('Automatic · '), findsOneWidget);
    expect(find.text('Undo the last import'), findsNothing);
    await close(tester);
  });

  testWidgets('without iCloud Drive it says the backups stay on this phone', (
    tester,
  ) async {
    await open(tester, inICloud: false);
    expect(find.text('On My iPhone › Diet & Exercise'), findsOneWidget);
    expect(
      find.textContaining('iCloud Drive isn\'t available'),
      findsOneWidget,
    );
    await close(tester);
  });

  testWidgets('a failed automatic backup is shown, not hidden', (tester) async {
    await open(
      tester,
      before: () => t.settings.setMeta(
        SettingsRepository.lastAutoBackupError,
        'the disk is full',
      ),
    );
    expect(
      find.text('The last automatic backup failed: the disk is full'),
      findsOneWidget,
    );
    await close(tester);
  });

  testWidgets('"Export backup" saves the file and says where it went', (
    tester,
  ) async {
    await open(tester);
    await run(tester, 'Export backup (JSON)');

    await toTop(tester);

    expect(
      banner(
        'Saved to iCloud Drive › Diet & Exercise › '
        'diet-and-exercise-backup-2026-12-07.json.',
      ),
      findsOneWidget,
    );
    expect(find.text('never'), findsNothing);
    expect(
      File(
        p.join(t.backupFolder.path, 'diet-and-exercise-backup-2026-12-07.json'),
      ).existsSync(),
      isTrue,
    );
    await close(tester);
  });

  testWidgets('"Export everything" says where the folder went and that the '
      'photos are in it', (tester) async {
    await open(tester);
    await run(tester, 'Export everything (JSON + photos)');
    await toTop(tester);
    expect(
      banner(
        'Saved the folder iCloud Drive › Diet & Exercise › '
        'diet-and-exercise-everything-2026-12-07, with the JSON backup and '
        'the progress photos.',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('phase 2'), findsNothing);
    await close(tester);
  });

  testWidgets('a picked file is previewed before anything is written; '
      'Merge brings back what is missing here and says what it did', (
    tester,
  ) async {
    await open(tester);
    await pickCurrentData(tester);
    await logSundayWeight(tester); // only here, after the file was made
    await tester.runAsync(
      () => (t.db.delete(
        t.db.dayLogs,
      )..where((r) => r.date.equals('2026-12-04'))).go(),
    );
    final before = await dayLogCount(tester);

    await tapAndSettle(tester, find.text('Choose a file in Files…'));
    expect(find.text('BACKUP.JSON'), findsOneWidget);
    expect(find.textContaining('1 Dec 2026 – 4 Dec 2026'), findsOneWidget);
    expect(await dayLogCount(tester), before, reason: 'nothing written yet');

    await run(tester, 'Merge: the newer copy of each record wins');
    await toTop(tester);
    expect(banner('Merged backup.json: 1 added, 0 updated, '), findsOneWidget);
    expect(await dayLogCount(tester), before + 1);
    expect(replaced, 1);
    expect(app.state, isA<AppReady>());
    // Sunday's weight, logged after the file, is still here.
    final sundayLog = await tester.runAsync(() => t.logs.snapshot(sunday));
    expect(sundayLog!.log!.weightKg, 79.9);
    expect(find.text('Undo the last import'), findsOneWidget);
    await close(tester);
  });

  testWidgets('Replace asks first; Cancel there writes nothing', (
    tester,
  ) async {
    await open(tester);
    await pickCurrentData(tester);
    await logSundayWeight(tester);
    final before = await dayLogCount(tester);

    await tapAndSettle(tester, find.text('Choose a file in Files…'));
    await tapAndSettle(tester, find.text('Replace everything on this phone'));
    expect(find.text('Replace everything?'), findsOneWidget);
    await tapAndSettle(tester, find.text('Cancel'));

    expect(await dayLogCount(tester), before);
    expect(replaced, 0);
    expect(find.text('Undo the last import'), findsNothing);
    await close(tester);
  });

  testWidgets('Replace swaps in the file\'s records, and Undo puts back '
      'what was here before', (tester) async {
    await open(tester);
    await pickCurrentData(tester);
    await logSundayWeight(tester); // lost by the replace, back after undo
    final before = await dayLogCount(tester);

    await tapAndSettle(tester, find.text('Choose a file in Files…'));
    await tapAndSettle(tester, find.text('Replace everything on this phone'));
    await run(tester, 'Replace');

    await toTop(tester);

    expect(banner('Replaced everything with backup.json.'), findsOneWidget);
    expect(await dayLogCount(tester), before - 1);
    expect(replaced, 1);

    await tapAndSettle(tester, find.text('Undo the last import'));
    expect(find.text('Undo the last import?'), findsOneWidget);
    await run(tester, 'Undo');

    await toTop(tester);

    expect(
      banner('Back to how it was before the last import.'),
      findsOneWidget,
    );
    expect(await dayLogCount(tester), before);
    expect(replaced, 2);
    expect(find.text('Undo the last import'), findsNothing);
    await close(tester);
  });

  testWidgets('Cancel on the preview writes nothing', (tester) async {
    await open(tester);
    await pickCurrentData(tester);
    await tapAndSettle(tester, find.text('Choose a file in Files…'));
    await tapAndSettle(tester, find.text('Cancel'));
    expect(find.byType(BottomSheet), findsNothing);
    expect(replaced, 0);
    expect(find.text('Undo the last import'), findsNothing);
    await close(tester);
  });

  testWidgets('a file that is not a backup is refused with its name and the '
      'reason; closing Files without a choice does nothing', (tester) async {
    await open(tester);
    await tapAndSettle(tester, find.text('Choose a file in Files…'));
    expect(find.byType(BottomSheet), findsNothing);

    picked = (name: 'notes.json', bytes: utf8.encode('hello'));
    await tapAndSettle(tester, find.text('Choose a file in Files…'));
    expect(find.textContaining('notes.json: '), findsOneWidget);
    expect(find.byType(BottomSheet), findsNothing);
    expect(replaced, 0);
    await close(tester);
  });

  testWidgets('one of the listed backups can be previewed to restore from', (
    tester,
  ) async {
    await open(tester);
    await toList(tester, find.textContaining('Automatic · '));
    await tapAndSettle(tester, find.textContaining('Automatic · '));
    await settleUntil(
      tester,
      () => find.byType(BottomSheet).evaluate().isNotEmpty,
    );
    expect(
      find.textContaining('DIET-AND-EXERCISE-AUTO-2026-12-07'),
      findsOneWidget,
    );
    await tapAndSettle(tester, find.text('Cancel'));
    await close(tester);
  });
}
