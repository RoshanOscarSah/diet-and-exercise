import 'package:diet_exercise/core/day.dart';
import 'package:diet_exercise/logic/reminders.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

void main() {
  // Thursday 3 Dec 2026 is a run day; Friday is Strength B; the plan starts
  // on Wednesday 2 Dec.
  final thursday = Day(2026, 12, 3);

  ReminderInputs inputs(
    DateTime now, {
    String? todaySessionId,
    bool todaySessionLogged = false,
    bool todayHasFood = false,
    Day? latestPhotoSet,
    Day? photosSnoozedUntil,
    Day? lastWaistDay,
    Day? startDate,
  }) => ReminderInputs(
    now: now,
    plan: plan,
    startDate: startDate ?? Day(2026, 12, 2),
    todaySessionId: todaySessionId,
    todaySessionLogged: todaySessionLogged,
    todayHasFood: todayHasFood,
    latestPhotoSet: latestPhotoSet,
    photoEveryDays: 30,
    photosSnoozedUntil: photosSnoozedUntil,
    lastWaistDay: lastWaistDay,
  );

  List<PlannedReminder> of(List<PlannedReminder> all, ReminderKind kind) => [
    for (final r in all)
      if (r.kind == kind) r,
  ];

  final defaults = ReminderPrefs.defaults();

  group('planReminders', () {
    test('a fresh morning: the day\'s session, the evening check-in, and '
        'first photos and waist', () {
      final all = planReminders(defaults, inputs(DateTime(2026, 12, 3, 6)));

      final workouts = of(all, ReminderKind.workout);
      expect(workouts, hasLength(reminderDaysAhead));
      expect(workouts.first.at, DateTime(2026, 12, 3, 7, 30));
      expect(workouts.first.title, 'Run block today');
      expect(workouts.first.body, '15 min walk, 30 min run, 15 min walk.');
      expect(workouts[1].title, 'Strength B today');
      expect(
        workouts[1].body,
        '3 rounds: reverse lunge, one-arm row, romanian deadlift, '
        'side plank, concentration curl.',
      );
      expect(workouts[3].title, 'Easy walk today');

      final checkIns = of(all, ReminderKind.checkIn);
      expect(checkIns, hasLength(reminderDaysAhead));
      expect(checkIns.first.at, DateTime(2026, 12, 3, 21));
      expect(checkIns.first.body, 'Still to log today: food and the run.');
      expect(checkIns[1].body, 'Still to log today: food and Strength B.');

      final photos = of(all, ReminderKind.photos).single;
      expect(photos.at, DateTime(2026, 12, 3, 8));
      expect(photos.body, contains('first front, side and back'));
      expect(of(all, ReminderKind.waist).single.at, DateTime(2026, 12, 3, 7));

      // In time order, with an id per kind and day.
      expect(all.first.kind, ReminderKind.waist);
      expect({for (final r in all) r.id}, hasLength(all.length));
    });

    test('the evening reminder names only what is still missing, and goes '
        'when nothing is', () {
      final noon = DateTime(2026, 12, 3, 12);
      var all = planReminders(defaults, inputs(noon, todayHasFood: true));
      expect(
        of(all, ReminderKind.checkIn).first.body,
        'Still to log today: the run.',
      );

      all = planReminders(
        defaults,
        inputs(noon, todayHasFood: true, todaySessionLogged: true),
      );
      final checkIns = of(all, ReminderKind.checkIn);
      expect(checkIns.first.at, DateTime(2026, 12, 4, 21));
      expect(checkIns, hasLength(reminderDaysAhead - 1));
    });

    test('a logged session drops today\'s workout reminder', () {
      final all = planReminders(
        defaults,
        inputs(DateTime(2026, 12, 3, 6), todaySessionLogged: true),
      );
      expect(of(all, ReminderKind.workout).first.at.day, 4);
    });

    test('a session picked for today replaces the scheduled one', () {
      final all = planReminders(
        defaults,
        inputs(DateTime(2026, 12, 3, 6), todaySessionId: 'strength-b'),
      );
      expect(of(all, ReminderKind.workout).first.title, 'Strength B today');
      expect(
        of(all, ReminderKind.checkIn).first.body,
        'Still to log today: food and Strength B.',
      );
    });

    test('times already gone today move to tomorrow', () {
      final all = planReminders(defaults, inputs(DateTime(2026, 12, 3, 22)));
      expect(all.every((r) => Day.of(r.at).isAfter(thursday)), isTrue);
      expect(of(all, ReminderKind.photos).single.at, DateTime(2026, 12, 4, 8));
      expect(of(all, ReminderKind.waist).single.at, DateTime(2026, 12, 4, 7));
      expect(of(all, ReminderKind.workout), hasLength(reminderDaysAhead - 1));
    });

    test('photos come a month after the last set, or after a snooze', () {
      final now = DateTime(2026, 12, 3, 6);
      var photos = of(
        planReminders(defaults, inputs(now, latestPhotoSet: Day(2026, 12, 2))),
        ReminderKind.photos,
      ).single;
      expect(photos.at, DateTime(2027, 1, 1, 8));
      expect(photos.body, contains('A month since the last set'));

      // Overdue: the next morning slot, today.
      photos = of(
        planReminders(defaults, inputs(now, latestPhotoSet: Day(2026, 10, 1))),
        ReminderKind.photos,
      ).single;
      expect(photos.at, DateTime(2026, 12, 3, 8));

      // "Remind me tomorrow".
      photos = of(
        planReminders(
          defaults,
          inputs(
            now,
            latestPhotoSet: Day(2026, 10, 1),
            photosSnoozedUntil: Day(2026, 12, 4),
          ),
        ),
        ReminderKind.photos,
      ).single;
      expect(photos.at, DateTime(2026, 12, 4, 8));
    });

    test('the waist comes a week after the last one', () {
      final all = planReminders(
        defaults,
        inputs(DateTime(2026, 12, 3, 6), lastWaistDay: Day(2026, 12, 2)),
      );
      expect(of(all, ReminderKind.waist).single.at, DateTime(2026, 12, 9, 7));
    });

    test('nothing before the first tracked day', () {
      final all = planReminders(
        defaults,
        inputs(DateTime(2026, 11, 30, 6), startDate: Day(2026, 12, 2)),
      );
      expect(
        all.every((r) => !Day.of(r.at).isBefore(Day(2026, 12, 2))),
        isTrue,
      );
      expect(of(all, ReminderKind.photos).single.at, DateTime(2026, 12, 2, 8));
    });

    test('each reminder follows its own switch and time', () {
      final now = DateTime(2026, 12, 3, 6);
      var prefs = defaults
          .withSetting(
            ReminderKind.workout,
            const ReminderSetting(on: false, minute: 450),
          )
          .withSetting(
            ReminderKind.checkIn,
            const ReminderSetting(on: true, minute: 20 * 60 + 30),
          );
      var all = planReminders(prefs, inputs(now));
      expect(of(all, ReminderKind.workout), isEmpty);
      expect(
        of(all, ReminderKind.checkIn).first.at,
        DateTime(2026, 12, 3, 20, 30),
      );

      for (final k in ReminderKind.values) {
        prefs = prefs.withSetting(k, prefs[k].copyWith(on: false));
      }
      expect(prefs.anyOn, isFalse);
      all = planReminders(prefs, inputs(now));
      expect(all, isEmpty);
    });
  });

  group('ReminderPrefs', () {
    test('round-trips through JSON', () {
      final prefs = ReminderPrefs.defaults().withSetting(
        ReminderKind.photos,
        const ReminderSetting(on: false, minute: 615),
      );
      final back = ReminderPrefs.fromJson(prefs.toJson());
      expect(back, prefs);
      expect(back[ReminderKind.photos].minute, 615);
    });

    test('falls back to the defaults for anything unreadable', () {
      expect(ReminderPrefs.fromJson(null), ReminderPrefs.defaults());
      expect(ReminderPrefs.fromJson('not json'), ReminderPrefs.defaults());
      final partly = ReminderPrefs.fromJson(
        '{"workout":{"on":false,"at":360},"checkIn":{"on":true,"at":9999}}',
      );
      expect(partly[ReminderKind.workout].on, isFalse);
      expect(partly[ReminderKind.workout].minute, 360);
      expect(partly[ReminderKind.checkIn].minute, 21 * 60);
      expect(
        partly[ReminderKind.photos],
        ReminderPrefs.defaults()[ReminderKind.photos],
      );
    });
  });
}
