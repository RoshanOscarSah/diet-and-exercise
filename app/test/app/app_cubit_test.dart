import 'dart:io';

import 'package:diet_exercise/app/app_cubit.dart';
import 'package:diet_exercise/core/day.dart';
import 'package:diet_exercise/data/database.dart';
import 'package:diet_exercise/data/repositories/settings_repository.dart';
import 'package:diet_exercise/logic/profile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../app_harness.dart';
import '../helpers.dart';

/// What the app does on launch: the profile check, the quiet automatic
/// backup, and the questions it asks once (missed sessions, an overdue
/// export, progress photos).
void main() {
  // Monday 7 Dec 2026, 9 am. The plan starts Wednesday 2 Dec.
  final monday = DateTime(2026, 12, 7, 9);
  final planStart = Day(2026, 12, 2);
  final someone = Profile(
    heightCm: 170,
    age: 35,
    sex: Sex.male,
    startDate: planStart,
  );

  late TestApp t;
  final cubits = <AppCubit>[];

  Future<AppCubit> start() async {
    final app = await t.start();
    cubits.add(app);
    return app;
  }

  AppReady ready(AppCubit app) => app.state as AppReady;

  setUp(() async => t = await TestApp.open(monday));
  tearDown(() async {
    for (final c in cubits) {
      await c.close();
    }
    cubits.clear();
    await t.close();
  });

  test('first launch asks for the profile, starting on the plan\'s first '
      'day, and remembers when the app was first opened', () async {
    final app = await start();
    expect(app.state, isA<AppNeedsProfile>());
    expect((app.state as AppNeedsProfile).defaultStart, planStart);
    expect(
      (await t.settings.metaTime(SettingsRepository.firstLaunchAt))!
          .isAtSameMomentAs(monday),
      isTrue,
    );
  });

  test('finishing onboarding saves the profile and starting weight, adds the '
      'food chips, writes the first automatic backup and asks for '
      'notifications once', () async {
    final app = await start();
    await app.completeOnboarding(profile: someone, startWeightKg: 82.5);

    final s = ready(app);
    expect(s.profile.heightCm, 170);
    expect(await t.settings.profile(), isNotNull);
    expect((await t.logs.snapshot(planStart)).log!.weightKg, 82.5);
    expect(await t.services.foods.active(), isNotEmpty);
    // Opened today, so nothing is missed and no export is overdue yet.
    expect(s.missedDays, isEmpty);
    expect(s.exportReminderDue, isFalse);
    // No photos were ever taken.
    expect(s.photosDue, isTrue);

    final automatic = Directory(p.join(t.backupFolder.path, 'Automatic'));
    expect(automatic.listSync(), hasLength(1));
    await pumpEventQueue();
    expect(t.notifier.asked, 1);
    expect(t.notifier.scheduled, isNotNull);
  });

  group('missed sessions', () {
    // Opened first on the plan's first day, so every scheduled day since is
    // a candidate.
    setUp(() async {
      await t.settings.saveProfile(someone);
      await t.settings.setMetaTime(
        SettingsRepository.firstLaunchAt,
        DateTime(2026, 12, 2, 8),
      );
    });

    List<Day> scheduledBetween(Day from, Day to) => [
      for (var d = from; !d.isAfter(to); d = d.addDays(1))
        if (plan.sessionIdFor(d) != null) d,
    ];

    test('asks about each scheduled day with no entry, oldest first, and '
        'never about one already logged or answered', () async {
      final thursday = Day(2026, 12, 3);
      await t.logs.chooseSession(thursday, plan.sessionIdFor(thursday)!);
      await t.logs.setDone(thursday, plan.sessionIdFor(thursday)!, true);
      await t.logs.answerMissed(
        day: planStart,
        sessionId: plan.sessionIdFor(planStart)!,
        kind: MissedKind.skipped,
        reason: MissedReason.work,
      );

      final app = await start();
      final expected = scheduledBetween(Day(2026, 12, 4), Day(2026, 12, 6));
      expect(expected, isNotEmpty);
      expect(ready(app).missedDays, expected);
      // Today is never asked about: there is still time.
      expect(ready(app).missedDays, isNot(contains(Day.of(monday))));
    });

    test('an answer is kept, so the day is not asked again on the next '
        'launch', () async {
      final app = await start();
      final first = ready(app).missedDays.first;
      await app.answerMissed(
        first,
        kind: MissedKind.replaced,
        note: 'long walk',
      );
      expect(ready(app).missedDays, isNot(contains(first)));

      final again = await start();
      expect(ready(again).missedDays, isNot(contains(first)));
    });

    test('dismissing without an answer also counts as asked', () async {
      final app = await start();
      final first = ready(app).missedDays.first;
      await app.answerMissed(first);
      final again = await start();
      expect(ready(again).missedDays, isNot(contains(first)));
    });
  });

  group('the export reminder', () {
    setUp(() async {
      await t.settings.saveProfile(someone);
      // First opened more than 14 days ago, never exported.
      await t.settings.setMetaTime(
        SettingsRepository.firstLaunchAt,
        DateTime(2026, 11, 20, 8),
      );
    });

    test('is due after 14 days without an export; "Remind me tomorrow" '
        'quiets it until tomorrow', () async {
      final app = await start();
      expect(ready(app).exportReminderDue, isTrue);

      await app.snoozeExportReminder();
      expect(ready(app).exportReminderDue, isFalse);
      expect(ready(await start()).exportReminderDue, isFalse);

      t.clock.moment = DateTime(2026, 12, 8, 9);
      expect(ready(await start()).exportReminderDue, isTrue);
    });

    test('an export resets the 14 days', () async {
      final app = await start();
      app.exportReminderHandled();
      expect(ready(app).exportReminderDue, isFalse);
      await t.services.backups.exportJson();
      t.clock.moment = DateTime(2026, 12, 20, 9);
      expect(ready(await start()).exportReminderDue, isFalse);
      t.clock.moment = DateTime(2026, 12, 21, 9);
      expect(ready(await start()).exportReminderDue, isTrue);
    });
  });

  test('the photo prompt: "Remind me tomorrow" quiets it until tomorrow, '
      'and taking them clears it', () async {
    await t.settings.saveProfile(someone);
    final app = await start();
    expect(ready(app).photosDue, isTrue);

    await app.snoozePhotos();
    expect(ready(app).photosDue, isFalse);
    expect(ready(await start()).photosDue, isFalse);

    t.clock.moment = DateTime(2026, 12, 8, 9);
    final tomorrow = await start();
    expect(ready(tomorrow).photosDue, isTrue);
    tomorrow.photosHandled();
    expect(ready(tomorrow).photosDue, isFalse);
  });

  test('a backup folder that can\'t be reached never stops the app; the '
      'error is kept for the Backup screen', () async {
    await t.close();
    t = await TestApp.open(monday, brokenFolder: true);
    await t.settings.saveProfile(someone);

    final app = await start();
    expect(app.state, isA<AppReady>());
    expect(
      await t.settings.meta(SettingsRepository.lastAutoBackupError),
      contains('no folder'),
    );
  });

  test('the one-time repair of counted rounds runs once per install', () async {
    await t.settings.saveProfile(someone);
    await start();
    expect(
      await t.settings.meta(SettingsRepository.countedRoundsRepaired),
      isNotNull,
    );
  });

  test('a changed profile shows at once; a profile gone after an import '
      'asks for it again', () async {
    await t.settings.saveProfile(someone);
    final app = await start();

    await app.updateProfile(someone.copyWith(age: 36));
    expect(ready(app).profile.age, 36);
    expect((await t.settings.profile())!.age, 36);

    await t.db.delete(t.db.settings).go();
    await app.reload();
    expect(app.state, isA<AppNeedsProfile>());
  });

  test('a database that can\'t be read says so instead of a blank '
      'screen', () async {
    await t.db.customStatement('DROP TABLE settings');
    final app = await start();
    expect(app.state, isA<AppFailed>());
    expect(
      (app.state as AppFailed).message,
      startsWith('The logbook couldn\'t open:'),
    );
  });
}
