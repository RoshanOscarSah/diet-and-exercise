import 'dart:io';
import 'dart:math';

import 'package:diet_exercise/app/app_cubit.dart';
import 'package:diet_exercise/core/day.dart';
import 'package:diet_exercise/data/database.dart';
import 'package:diet_exercise/data/repositories/settings_repository.dart';
import 'package:diet_exercise/features/checkin/home_page.dart';
import 'package:diet_exercise/features/onboarding/onboarding_page.dart';
import 'package:diet_exercise/logic/profile.dart';
import 'package:diet_exercise/ui/theme.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../app_harness.dart';

/// Every screen and sheet at the largest text sizes, laid out with the
/// app's own Lora font so text measures as it does on the phone. Nothing
/// may overflow: boxes grow with the text rather than clip it. 1.353 is the
/// top of iOS's standard Text Size slider; 3.118 is the largest
/// accessibility size. All numbers are made up.
void main() {
  // Monday 7 Dec 2026, 9 am; the plan started Wednesday 2 Dec.
  final monday = Day(2026, 12, 7);
  final someone = Profile(
    heightCm: 170,
    age: 35,
    sex: Sex.male,
    startDate: Day(2026, 12, 2),
  );

  setUpAll(() async {
    // A button pushed off the screen by big text is a failure, not a warning.
    WidgetController.hitTestWarningShouldBeFatal = true;
    Future<ByteData> font(String name) async =>
        ByteData.sublistView(await File('assets/fonts/$name').readAsBytes());
    await (FontLoader('Lora')
          ..addFont(font('Lora-Variable.ttf'))
          ..addFont(font('Lora-Italic-Variable.ttf')))
        .load();
  });

  late TestApp t;
  late AppCubit app;

  var found = <String>{};
  var current = 'start';

  /// Problems seen while [walk] runs: rows and columns that overflowed, as
  /// "step: file:line" of the widget, and text cut short by the box it is
  /// in, which draws no warning of its own. Any other error still fails the
  /// test.
  Future<Set<String>> problemsDuring(
    WidgetTester tester,
    double scale,
    Future<void> Function(void Function(String) step) walk,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    found = {};
    current = 'start';
    final previous = FlutterError.onError;
    FlutterError.onError = (details) {
      final text = details.toString();
      if (!text.contains('overflowed')) return previous?.call(details);
      final at = RegExp(r'lib/[\w/]+\.dart:\d+').firstMatch(text)?.group(0);
      final what = details.exceptionAsString().split('\n').first;
      found.add('$current: ${at ?? '?'} ($what)');
    };
    try {
      await walk((name) => current = name);
    } finally {
      FlutterError.onError = previous;
    }
    return found;
  }

  /// Notes any text on screen that its box cuts short.
  void checkText(WidgetTester tester) {
    for (final e in find.byType(RichText).evaluate()) {
      final text = e.renderObject! as RenderParagraph;
      if (!text.hasSize) continue;
      final needs = text.getMinIntrinsicHeight(text.size.width);
      if (needs > text.size.height + 0.5) {
        found.add('$current: "${text.text.toPlainText()}" cut short');
      }
    }
  }

  Future<void> open(
    WidgetTester tester, {
    Future<void> Function()? data,
    bool waitForCheckIn = true,
  }) async {
    await phoneSize(tester);
    await tester.runAsync(() async {
      t = await TestApp.open(DateTime(2026, 12, 7, 9));
      await t.settings.saveProfile(someone);
      await data?.call();
      app = await t.start();
    });
    await tester.pumpWidget(t.wrap(app, const HomePage()));
    if (waitForCheckIn) {
      await settleUntil(
        tester,
        () => find.text('PROTEIN').evaluate().isNotEmpty,
      );
    }
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() async {
      await app.close();
      await t.close();
    });
  }

  /// The list on the sheet or screen in front, if it has one: the biggest
  /// vertical one there, leaving out time wheels and text boxes.
  ScrollPosition? frontList(WidgetTester tester) {
    final lists =
        find
            .byType(Scrollable)
            .evaluate()
            .map((e) => (e as StatefulElement).state as ScrollableState)
            .where(
              (s) =>
                  s.widget.axisDirection == AxisDirection.down &&
                  s.position is! FixedExtentMetrics &&
                  (ModalRoute.of(s.context)?.isCurrent ?? true) &&
                  s.context.findAncestorWidgetOfExactType<EditableText>() ==
                      null,
            )
            .toList()
          ..sort(
            (a, b) =>
                (b.context.size!.height).compareTo(a.context.size!.height),
          );
    return lists.isEmpty ? null : lists.first.position;
  }

  /// Scrolls the screen in front from top to bottom, so every lazily built
  /// part is laid out, then back to the top.
  Future<void> scrollThrough(WidgetTester tester) async {
    final position = frontList(tester);
    if (position == null) return;
    for (
      var i = 0;
      i < 200 && position.pixels < position.maxScrollExtent;
      i++
    ) {
      checkText(tester);
      position.jumpTo(min(position.pixels + 250, position.maxScrollExtent));
      await tester.pump();
    }
    checkText(tester);
    position.jumpTo(0);
    await tester.pump();
  }

  /// Brings [f] into view on the screen in front, building it if need be.
  Future<void> reach(WidgetTester tester, Finder f) async {
    final position = frontList(tester);
    if (f.evaluate().isEmpty && position != null) {
      position.jumpTo(0);
      await tester.pump();
      for (var i = 0; i < 200 && f.evaluate().isEmpty; i++) {
        position.jumpTo(min(position.pixels + 250, position.maxScrollExtent));
        await tester.pump();
      }
    }
    await tester.ensureVisible(f.first);
    await tester.pumpAndSettle();
    checkText(tester);
  }

  Future<void> tapOn(WidgetTester tester, Finder f) async {
    await reach(tester, f);
    await tester.tap(f.first);
    await settle(tester);
    checkText(tester);
  }

  /// Opens a screen with [f] and waits for its list, which some screens
  /// load from the database or disk first.
  Future<void> openScreen(WidgetTester tester, Finder f) async {
    await tapOn(tester, f);
    await settleUntil(tester, () => frontList(tester) != null);
  }

  /// Closes the sheet, dialog or screen in front.
  Future<void> back(WidgetTester tester) async {
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await settle(tester);
  }

  /// A Monday part logged: a round of reps with effort, body, sleep, long
  /// food names and a note, so every kind of cell and row has text in it.
  Future<void> partDay() async {
    await t.settings.setMeta(
      SettingsRepository.photosSnoozedUntil,
      Day(2027, 1, 31).key,
    );
    await t.logs.setReps(monday, 'strength-a', 'goblet-squat', 0, 15);
    await t.logs.setReps(monday, 'strength-a', 'push-up', 0, 10);
    await t.logs.setReps(monday, 'strength-a', 'plank', 0, 45);
    await t.logs.updateDay(
      monday,
      const DayLogsCompanion(
        weightKg: Value(80.4),
        waistCm: Value(91),
        bedMinute: Value(23 * 60),
        wakeMinute: Value(6 * 60 + 30),
        note: Value('Slept well, legs a little sore after the squats.'),
      ),
    );
    await t.logs.addTypedFood(
      monday,
      'Chicken khana with half rice, dal and a big salad',
      proteinG: 40,
      kcal: 550,
    );
    await t.logs.addTypedFood(monday, 'Tea with milk');
  }

  for (final scale in [1.353, 3.118]) {
    testWidgets('at text size ×$scale the check-in, its sheets and the '
        'workout fit', (tester) async {
      final found = await problemsDuring(tester, scale, (step) async {
        step('check-in');
        await open(tester, data: partDay);
        await scrollThrough(tester);

        step('number pad');
        await tapOn(tester, find.bySemanticsLabel('Round 1: 15'));
        await back(tester);

        step('time wheel');
        await tapOn(tester, find.text('Bed, last night'));
        await back(tester);

        step('change session');
        await tapOn(tester, find.text('Change'));
        await back(tester);

        step('workout');
        await tapOn(tester, find.text('Carry on with the workout'));
        for (var i = 0; i < 5; i++) {
          await scrollThrough(tester);
          if (i == 0) {
            step('workout resting');
            await tester.tap(find.textContaining('Rest '));
            await tester.pump(const Duration(seconds: 1));
            step('workout');
          }
          final pages = tester.widget<PageView>(find.byType(PageView));
          pages.controller!.jumpToPage(i + 1);
          await tester.pumpAndSettle();
        }
        await back(tester);

        step('previous day');
        await tapOn(tester, find.byTooltip('Previous day'));
        await scrollThrough(tester);
      });
      await close(tester);
      for (final f in found) {
        printOnFailure('×$scale $f');
      }
      expect(found, isEmpty);
    });

    testWidgets('at text size ×$scale the other screens fit', (tester) async {
      final found = await problemsDuring(tester, scale, (step) async {
        await open(tester, data: partDay);

        step('week');
        await openScreen(tester, find.byTooltip('This week'));
        await scrollThrough(tester);
        await back(tester);

        step('progress');
        await openScreen(tester, find.byTooltip('Progress'));
        await scrollThrough(tester);

        step('photos');
        await openScreen(tester, find.text('Front, side and back'));
        await scrollThrough(tester);

        step('photo source');
        await tapOn(tester, find.text('Take today\'s photos'));
        await back(tester);
        await back(tester);
        await back(tester);
        await back(tester);
        await back(tester);

        step('settings');
        await openScreen(tester, find.byTooltip('Settings'));
        await scrollThrough(tester);

        step('food chips');
        await openScreen(tester, find.text('Food chips'));
        await scrollThrough(tester);

        step('chip editor');
        await tester.tap(find.byType(FloatingActionButton));
        await settle(tester);
        await scrollThrough(tester);
        checkText(tester);
        await back(tester);
        await back(tester);

        step('backup');
        await openScreen(tester, find.text('Backup, export and import'));
        await scrollThrough(tester);
        await back(tester);
      });
      await close(tester);
      for (final f in found) {
        printOnFailure('×$scale $f');
      }
      expect(found, isEmpty);
    });

    testWidgets('at text size ×$scale the questions on opening and the '
        'first screen fit', (tester) async {
      final found = await problemsDuring(tester, scale, (step) async {
        step('missed session');
        await open(
          tester,
          waitForCheckIn: false,
          data: () => t.settings.setMetaTime(
            SettingsRepository.firstLaunchAt,
            DateTime(2026, 12, 5, 8),
          ),
        );
        await settleUntil(
          tester,
          () => find.textContaining('has no entry').evaluate().isNotEmpty,
        );
        await tapOn(tester, find.text('Skipped it'));
        await tapOn(tester, find.text('Back'));
        await tapOn(tester, find.text('Did something else'));
        await close(tester);

        step('onboarding');
        await phoneSize(tester);
        await tester.pumpWidget(
          MaterialApp(
            theme: buildTheme(),
            home: OnboardingPage(defaultStart: monday),
          ),
        );
        await tester.pumpAndSettle();
        await scrollThrough(tester);
        await tester.pumpWidget(const SizedBox());
      });
      for (final f in found) {
        printOnFailure('×$scale $f');
      }
      expect(found, isEmpty);
    });
  }
}
