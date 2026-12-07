import 'dart:convert';
import 'dart:io';

import 'package:diet_exercise/app/app_cubit.dart';
import 'package:diet_exercise/core/day.dart';
import 'package:diet_exercise/data/database.dart';
import 'package:diet_exercise/data/repositories/photo_repository.dart';
import 'package:diet_exercise/features/progress/progress_page.dart';
import 'package:diet_exercise/logic/profile.dart';
import 'package:diet_exercise/ui/widgets/line_chart.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../app_harness.dart';
import '../helpers.dart';

/// The Progress screen: 7-day averages, sessions per week and the streak,
/// personal bests, and the way to the photos. All numbers are made up.
void main() {
  // Monday 7 Dec 2026, 9 am; the plan started Wednesday 2 Dec.
  final monday = Day(2026, 12, 7);
  final wednesday = Day(2026, 12, 2);
  final someone = Profile(
    heightCm: 170,
    age: 35,
    sex: Sex.male,
    startDate: wednesday,
  );

  late TestApp t;
  late AppCubit app;

  Future<void> open(
    WidgetTester tester, {
    Future<void> Function()? data,
  }) async {
    await phoneSize(tester);
    await tester.runAsync(() async {
      t = await TestApp.open(DateTime(2026, 12, 7, 9));
      await t.settings.saveProfile(someone);
      await data?.call();
      app = await t.start();
    });
    await tester.pumpWidget(
      t.wrap(
        app,
        Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () =>
                    Navigator.of(context).push(ProgressPage.route()),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tapAndSettle(tester, find.text('open'));
    await settleUntil(
      tester,
      () => find.byType(ListView).evaluate().isNotEmpty,
    );
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() async {
      await app.close();
      await t.close();
    });
  }

  Future<void> scrollTo(WidgetTester tester, Finder f) => tester
      .scrollUntilVisible(f, 300, scrollable: find.byType(Scrollable).first);

  testWidgets('before anything is logged, each part says what will appear', (
    tester,
  ) async {
    await open(tester);
    expect(find.text('No weights logged yet.'), findsOneWidget);
    expect(find.text('No waist measured yet.'), findsOneWidget);
    expect(find.text('0  scheduled sessions done in a row'), findsOneWidget);
    await scrollTo(tester, find.text('Bests appear once reps are logged.'));
    await scrollTo(
      tester,
      find.text('None yet. Taken monthly; stored only on this phone.'),
    );
    expect(find.byType(LineChart), findsNothing);
    await close(tester);
  });

  testWidgets('weight and waist as 7-day averages with the change since the '
      'first; sessions per week and the streak; bests with what they beat', (
    tester,
  ) async {
    await open(
      tester,
      data: () async {
        final logs = t.logs;
        await logs.updateDay(
          wednesday,
          const DayLogsCompanion(weightKg: Value(80.0), waistCm: Value(90)),
        );
        await logs.updateDay(
          monday,
          const DayLogsCompanion(weightKg: Value(79.0), waistCm: Value(88)),
        );
        // Saturday's run and Sunday's walk done: a streak of 2.
        for (final d in [Day(2026, 12, 5), Day(2026, 12, 6)]) {
          await logs.chooseSession(d, plan.sessionIdFor(d)!);
          await logs.setDone(d, plan.sessionIdFor(d)!, true);
        }
        // Push-ups: 8 on Wednesday, 10 today, a new best. Plank: 40 s.
        await logs.setReps(wednesday, 'strength-a', 'push-up', 0, 8);
        await logs.setReps(wednesday, 'strength-a', 'plank', 0, 40);
        await logs.setReps(monday, 'strength-a', 'push-up', 0, 10);
      },
    );

    // Both averages take in Wednesday and today.
    expect(find.text('79.5 kg'), findsOneWidget);
    expect(find.text('−0.5 kg since 2 Dec'), findsOneWidget);
    expect(find.text('89.0 cm · WHtR 0.524'), findsOneWidget);
    expect(find.text('−1.0 cm since 2 Dec'), findsOneWidget);
    expect(find.byType(LineChart), findsWidgets);

    await scrollTo(tester, find.text('2  scheduled sessions done in a row'));
    expect(find.text('Week of 30 Nov'), findsOneWidget);
    expect(find.text('2 of 5'), findsOneWidget);

    await scrollTo(tester, find.text('Push-ups'));
    expect(find.text('10'), findsOneWidget);
    expect(find.text('set 7 Dec · was 8'), findsOneWidget);
    expect(find.text('NEW'), findsOneWidget);
    await scrollTo(tester, find.text('40 s'));
    expect(find.text('set 2 Dec'), findsWidgets);
    await close(tester);
  });

  testWidgets('the photos row says when the last set was taken and opens '
      'the photos', (tester) async {
    await open(
      tester,
      data: () async {
        // A 1×1 PNG: made up, never a real photo.
        final source = File(p.join(t.root.path, 'pixel.png'))
          ..writeAsBytesSync(
            base64Decode(
              'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk'
              '+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
            ),
          );
        await t.services.photos.save(monday, Pose.front, source);
      },
    );
    final row = find.text('Last taken 7 Dec 2026 · 1 set');
    await scrollTo(tester, row);
    await tapAndSettle(tester, row);
    await settleUntil(
      tester,
      () => find.text('Retake today\'s photos').evaluate().isNotEmpty,
    );
    expect(find.text('Progress photos'), findsOneWidget);

    await tapAndSettle(tester, find.byTooltip('Back'));
    await settleUntil(tester, () => row.evaluate().isNotEmpty);
    await close(tester);
  });
}
