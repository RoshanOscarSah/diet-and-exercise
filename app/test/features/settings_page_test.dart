import 'package:diet_exercise/app/app_cubit.dart';
import 'package:diet_exercise/app_version.dart';
import 'package:diet_exercise/core/day.dart';
import 'package:diet_exercise/data/migrations.dart';
import 'package:diet_exercise/features/settings/settings_page.dart';
import 'package:diet_exercise/logic/health_day.dart';
import 'package:diet_exercise/logic/profile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../app_harness.dart';
import '../data/sample_data.dart';
import '../helpers.dart';

/// Settings: the profile, the share of Move that counts, Apple Health, the
/// links to Food chips and Backup, and the version.
void main() {
  // Monday 7 Dec 2026, 9 am. The made-up profile: 175 cm, 40, female,
  // starting Wednesday 2 Dec, 70 % of Move.
  final monday = DateTime(2026, 12, 7, 9);

  late TestApp t;
  late AppCubit app;

  Profile profile() => (app.state as AppReady).profile;

  Future<Profile> saved(WidgetTester tester) async =>
      (await tester.runAsync(() => t.settings.profile()))!;

  Future<void> open(WidgetTester tester) async {
    await phoneSize(tester);
    await tester.runAsync(() async {
      t = await TestApp.open(monday);
      await seedSample(t.db);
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
                    Navigator.of(context).push(SettingsPage.route()),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tapAndSettle(tester, find.text('open'));
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() async {
      await app.close();
      await t.close();
    });
  }

  Finder padKey(String label) =>
      find.descendant(of: find.byType(BottomSheet), matching: find.text(label));

  Future<void> type(WidgetTester tester, String digits) async {
    for (final d in digits.split('')) {
      await tester.tap(padKey(d).last); // the key, not the display
      await tester.pump();
    }
  }

  testWidgets('shows the profile, the share of Move and the version with '
      'the migrations applied', (tester) async {
    await open(tester);
    expect(find.text('175 cm'), findsOneWidget);
    expect(find.text('40 '), findsOneWidget);
    expect(find.text('Wednesday 2 December'), findsOneWidget);
    expect(find.text('70 %'), findsOneWidget);
    expect(find.textContaining('counts only 70 % of Move'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Migrations applied'), 300);
    expect(
      find.text('Version $appVersion · database schema v$currentSchemaVersion'),
      findsOneWidget,
    );
    expect(find.textContaining('v$currentSchemaVersion · '), findsOneWidget);
    await close(tester);
  });

  testWidgets('a height typed on the pad is saved; one out of range is '
      'ignored', (tester) async {
    await open(tester);
    await tapAndSettle(tester, find.text('175 cm'));
    expect(
      find.text('Used for waist ÷ height and resting energy.'),
      findsOneWidget,
    );
    await type(tester, '182');
    await tapAndSettle(tester, padKey('Done'));
    expect(profile().heightCm, 182);
    expect((await saved(tester)).heightCm, 182);
    expect(find.text('182 cm'), findsOneWidget);

    await tapAndSettle(tester, find.text('182 cm'));
    await type(tester, '99');
    await tapAndSettle(tester, padKey('Done'));
    expect(profile().heightCm, 182);
    await close(tester);
  });

  testWidgets('age and sex are saved', (tester) async {
    await open(tester);
    await tapAndSettle(tester, find.text('40 '));
    await type(tester, '41');
    await tapAndSettle(tester, padKey('Done'));
    expect(profile().age, 41);

    await tapAndSettle(tester, find.text('Male'));
    expect(profile().sex, Sex.male);
    expect((await saved(tester)).sex, Sex.male);
    await close(tester);
  });

  testWidgets('the share of Move: a typed percent is saved, and Clear goes '
      'back to the one in targets.json', (tester) async {
    await open(tester);
    await tapAndSettle(tester, find.text('70 %'));
    await type(tester, '65');
    await tapAndSettle(tester, padKey('Done'));
    expect(profile().activeEnergyFactor, 0.65);
    expect(find.text('65 %'), findsOneWidget);

    await tapAndSettle(tester, find.text('65 %'));
    await tapAndSettle(tester, padKey('Clear'));
    expect(profile().activeEnergyFactor, isNull);
    final fallback = (targets.activeEnergyFactor * 100).round();
    expect(find.text('$fallback %'), findsOneWidget);
    await close(tester);
  });

  testWidgets('the first tracked day can be moved with the date picker', (
    tester,
  ) async {
    await open(tester);
    await tapAndSettle(tester, find.text('Wednesday 2 December'));
    await tapAndSettle(tester, find.text('3'));
    await tapAndSettle(tester, find.text('OK'));
    expect(profile().startDate, Day(2026, 12, 3));
    expect(find.text('Thursday 3 December'), findsOneWidget);
    await close(tester);
  });

  testWidgets('Apple Health: connect, read again, a failed read is said '
      'plainly, and stop', (tester) async {
    await open(tester);
    final health = find.text('Connect Apple Health');
    await tester.scrollUntilVisible(health, 300);
    expect(find.textContaining('Not connected.'), findsOneWidget);

    t.health.next = const HealthDay(steps: 8000);
    await tapAndSettle(tester, health);
    await settleUntil(
      tester,
      () => find.text('Reading Apple Health.').evaluate().isNotEmpty,
    );
    expect(t.health.asked, isTrue);
    expect(find.text('Connected. Today is read from Health.'), findsOneWidget);

    await tapAndSettle(tester, find.text('Read Health now'));
    await settleUntil(
      tester,
      () => find.text('Today read from Health again.').evaluate().isNotEmpty,
    );

    t.health.fail = true;
    await tapAndSettle(tester, find.text('Read Health now'));
    await settleUntil(
      tester,
      () => find
          .textContaining('Apple Health couldn\'t be read')
          .evaluate()
          .isNotEmpty,
    );

    await tapAndSettle(tester, find.text('Stop reading Health'));
    await settleUntil(
      tester,
      () => find.textContaining('Not connected.').evaluate().isNotEmpty,
    );
    expect(
      find.text('Stopped. Values already read stay in your log.'),
      findsOneWidget,
    );
    await close(tester);
  });

  testWidgets('Data links open Food chips and Backup', (tester) async {
    await open(tester);
    final chips = find.text('Food chips');
    await tester.scrollUntilVisible(chips, 300);
    await tapAndSettle(tester, chips);
    expect(find.widgetWithText(AppBar, 'Food chips'), findsOneWidget);
    await tapAndSettle(tester, find.byTooltip('Back'));

    final backup = find.text('Backup, export and import');
    await tester.scrollUntilVisible(backup, 300);
    await tapAndSettle(tester, backup);
    await settleUntil(
      tester,
      () => find.text('iCloud Drive › Diet & Exercise').evaluate().isNotEmpty,
    );
    expect(find.widgetWithText(AppBar, 'Backup'), findsOneWidget);
    await close(tester);
  });
}
