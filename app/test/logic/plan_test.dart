import 'dart:io';

import 'package:diet_exercise/content/plan.dart';
import 'package:diet_exercise/core/day.dart';
import 'package:flutter_test/flutter_test.dart';

/// The real exercises.json, through the app's link to it.
Plan realPlan() =>
    Plan.fromJsonString(File('assets/exercises.json').readAsStringSync());

Map<String, Object?> planJson({
  String startDate = '2026-12-02',
  List<Map<String, Object?>> weeks = const [],
}) => {
  'startDate': startDate,
  'strengthOrder': ['strength-a', 'strength-b'],
  'weeks': weeks,
  'schedule': {
    'mon': 'strength',
    'tue': 'run',
    'wed': 'strength',
    'thu': 'run',
    'fri': 'strength',
    'sat': 'run',
    'sun': 'walk',
  },
  'sessions': {
    'strength-a': {
      'title': 'Strength A',
      'kind': 'circuit',
      'exercises': ['plank'],
      'rounds': 3,
    },
    'strength-b': {
      'title': 'Strength B',
      'kind': 'circuit',
      'exercises': ['plank'],
      'rounds': 3,
    },
    'run': {'title': 'Run block', 'kind': 'blocks', 'blocks': <Object?>[]},
    'walk': {'title': 'Easy walk', 'kind': 'blocks', 'blocks': <Object?>[]},
  },
  'exercises': {
    'plank': {
      'name': 'Plank',
      'dose': '45 s',
      'timer': 45,
      'log': {'name': 'Plank', 'short': 'plank', 'target': 45},
    },
  },
};

Day d(String key) => Day.parse(key);

void main() {
  group('Day', () {
    test('parses and prints YYYY-MM-DD', () {
      expect(d('2026-12-04').key, '2026-12-04');
      expect(d('2026-12-04').weekday, DateTime.friday);
    });

    test('rejects impossible dates', () {
      expect(() => Day.parse('2026-02-30'), throwsFormatException);
      expect(() => Day.parse('2026-13-01'), throwsFormatException);
      expect(() => Day.parse('4 Dec'), throwsFormatException);
    });

    test('adds days across month and year ends', () {
      expect(d('2026-12-31').addDays(1), d('2027-01-01'));
      expect(d('2027-03-01').addDays(-1), d('2027-02-28'));
      expect(d('2028-03-01').addDays(-1), d('2028-02-29'));
    });

    test('monday is the start of the Monday-to-Sunday week', () {
      expect(d('2026-12-02').monday, d('2026-11-30'));
      expect(d('2026-12-06').monday, d('2026-11-30'));
      expect(d('2026-12-07').monday, d('2026-12-07'));
    });
  });

  group('week numbering', () {
    final plan = Plan.fromJson(planJson());

    test('week 1 is the Monday-to-Sunday week containing the start date', () {
      expect(plan.weekNumberFor(d('2026-11-30')), 1);
      expect(plan.weekNumberFor(d('2026-12-02')), 1);
      expect(plan.weekNumberFor(d('2026-12-06')), 1);
      expect(plan.weekNumberFor(d('2026-12-07')), 2);
      expect(plan.weekNumberFor(d('2026-12-13')), 2);
      expect(plan.weekNumberFor(d('2027-03-14')), 15);
    });

    test('weeks before the start count down from 0', () {
      expect(plan.weekNumberFor(d('2026-11-29')), 0);
      expect(plan.weekNumberFor(d('2026-11-23')), 0);
      expect(plan.weekNumberFor(d('2026-11-22')), -1);
    });

    test('names: a week entry names only its own week', () {
      final named = Plan.fromJson(
        planJson(
          weeks: [
            {'week': 1, 'name': 'The first week'},
          ],
        ),
      );
      expect(named.weekPlan(1).name, 'The first week');
      expect(named.weekPlan(2).name, 'Week 2');
      expect(named.weekPlan(0).name, 'Before week 1');
    });
  });

  group('A/B rotation across the calendar', () {
    final plan = Plan.fromJson(planJson());

    test('the start date is Strength A', () {
      expect(plan.sessionIdFor(d('2026-12-02')), 'strength-a');
    });

    test('week 1 runs B, A, B and week 2 runs A, B, A', () {
      expect(
        plan.sessionIdFor(d('2026-11-30')),
        'strength-b',
      ); // Mon, before the start
      expect(plan.sessionIdFor(d('2026-12-02')), 'strength-a'); // Wed
      expect(plan.sessionIdFor(d('2026-12-04')), 'strength-b'); // Fri
      expect(plan.sessionIdFor(d('2026-12-07')), 'strength-a'); // Mon
      expect(plan.sessionIdFor(d('2026-12-09')), 'strength-b'); // Wed
      expect(plan.sessionIdFor(d('2026-12-11')), 'strength-a'); // Fri
    });

    test('alternates without a break for months, not resetting each week', () {
      String? previous;
      var strengthDays = 0;
      for (final day in daysBetween(d('2026-12-02'), d('2027-06-30'))) {
        final id = plan.sessionIdFor(day);
        if (id == 'strength-a' || id == 'strength-b') {
          expect(id, isNot(previous), reason: '$day repeats $previous');
          previous = id;
          strengthDays++;
        }
      }
      expect(strengthDays, greaterThan(80));
    });

    test('non-strength days come straight from the schedule', () {
      expect(plan.sessionIdFor(d('2026-12-01')), 'run'); // Tue
      expect(plan.sessionIdFor(d('2026-12-06')), 'walk'); // Sun
    });

    test(
      'a week that changes the schedule shifts the rotation from then on',
      () {
        // From week 2, Saturday is a strength day too: four a week.
        final changed = Plan.fromJson(
          planJson(
            weeks: [
              {
                'week': 2,
                'schedule': {
                  'mon': 'strength',
                  'tue': 'run',
                  'wed': 'strength',
                  'thu': 'run',
                  'fri': 'strength',
                  'sat': 'strength',
                  'sun': 'walk',
                },
              },
            ],
          ),
        );
        expect(changed.sessionIdFor(d('2026-12-05')), 'run'); // week 1 Sat
        expect(
          changed.sessionIdFor(d('2026-12-11')),
          'strength-a',
        ); // week 2 Fri
        expect(
          changed.sessionIdFor(d('2026-12-12')),
          'strength-b',
        ); // week 2 Sat
        expect(
          changed.sessionIdFor(d('2026-12-14')),
          'strength-a',
        ); // week 3 Mon
      },
    );
  });

  group('week overrides', () {
    final plan = Plan.fromJson(
      planJson(
        weeks: [
          {
            'week': 3,
            'exercises': {
              'plank': {'dose': '60 s', 'timer': 60},
            },
          },
          {
            'week': 5,
            'exercises': {
              'plank': {'dose': '75 s'},
            },
          },
        ],
      ),
    );

    test('apply from their week and carry forward', () {
      expect(plan.exercise('plank', plan.weekPlan(2))!.timer, 45);
      expect(plan.exercise('plank', plan.weekPlan(3))!.timer, 60);
      expect(plan.exercise('plank', plan.weekPlan(4))!.dose, '60 s');
      expect(plan.exercise('plank', plan.weekPlan(5))!.dose, '75 s');
      // Fields the later week doesn't mention keep the earlier change.
      expect(plan.exercise('plank', plan.weekPlan(5))!.timer, 60);
    });
  });

  group('the real exercises.json', () {
    final plan = realPlan();

    test('loads, and matches the website for week 1', () {
      expect(plan.startDate, d('2026-12-02'));
      expect(plan.weekPlan(1).name, 'The first week');
      expect(plan.sessionIdFor(d('2026-11-30')), 'strength-b');
      expect(plan.sessionIdFor(d('2026-12-02')), 'strength-a');
      expect(plan.sessionIdFor(d('2026-12-04')), 'strength-b');
    });

    test('every session exercise exists, with an export name and label', () {
      for (final session in plan.sessions.values) {
        final exercises = plan.exercisesFor(session, d('2026-12-04'));
        expect(
          exercises.length,
          session.exerciseIds.length,
          reason: session.id,
        );
        for (final e in exercises) {
          expect(e.logName, isNotEmpty);
          expect(e.logShort, isNotEmpty);
        }
      }
    });

    test('circuits are 3 rounds', () {
      expect(plan.sessions['strength-a']!.rounds, 3);
      expect(plan.sessions['strength-b']!.rounds, 3);
    });

    test('export names match the coach format', () {
      final b = plan.exercisesFor(
        plan.sessions['strength-b']!,
        d('2026-12-04'),
      );
      expect(
        [for (final e in b) e.logName],
        [
          'Reverse lunge',
          'One-arm row',
          'Romanian deadlift',
          'Side plank',
          'Concentration curl',
        ],
      );
      expect(
        [for (final e in b) e.logShort],
        ['lunge', 'row', 'RDL', 'side plank', 'curl'],
      );
    });
  });
}
