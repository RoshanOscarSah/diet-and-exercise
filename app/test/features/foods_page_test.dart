import 'package:diet_exercise/app/app_cubit.dart';
import 'package:diet_exercise/core/day.dart';
import 'package:diet_exercise/data/database.dart';
import 'package:diet_exercise/data/repositories/food_repository.dart';
import 'package:diet_exercise/features/foods/foods_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../app_harness.dart';

/// The Food chips screen: the list, the editor and its checks, hiding,
/// and dragging chips into a new order. The chips are made up.
void main() {
  final monday = Day(2026, 12, 7);

  late TestApp t;
  late AppCubit app;
  late Map<String, FoodItem> chips;

  FoodRepository foods() => t.services.foods;

  /// Opens Food chips with three chips: two green, one red. [broken] drops
  /// the chips table first, so the list can't be read.
  Future<void> open(WidgetTester tester, {bool broken = false}) async {
    await phoneSize(tester);
    await tester.runAsync(() async {
      t = await TestApp.open(DateTime(2026, 12, 7, 9));
      app = AppCubit(t.services);
      chips = {
        for (final c in [
          await foods().add(
            name: 'Eggs, 2',
            shortName: 'eggs',
            proteinG: 12,
            kcal: 140,
          ),
          await foods().add(
            name: 'Dal bhat, 1 plate',
            shortName: 'dal bhat',
            proteinG: 18,
            kcal: 600,
          ),
          await foods().add(
            name: 'Samosa, 2',
            shortName: 'samosa',
            proteinG: 6,
            kcal: 300,
            rating: FoodRating.red,
          ),
        ])
          c.shortName: c,
      };
      if (broken) await t.db.customStatement('DROP TABLE food_items');
    });
    await tester.pumpWidget(
      t.wrap(
        app,
        Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).push(FoodsPage.route()),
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
      () =>
          find.byType(ReorderableListView).evaluate().isNotEmpty ||
          find.textContaining('couldn\'t').evaluate().isNotEmpty,
    );
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() async {
      await app.close();
      await t.close();
    });
  }

  Finder field(String label) => find.widgetWithText(TextField, label);

  Future<void> type(WidgetTester tester, String label, String text) async {
    await tester.enterText(field(label), text);
    await tester.pump();
  }

  /// The chips' names, top to bottom as shown.
  List<String> shownOrder(WidgetTester tester) {
    final tiles = find.byType(ListTile).evaluate().toList()
      ..sort(
        (a, b) => tester
            .getTopLeft(find.byWidget(a.widget))
            .dy
            .compareTo(tester.getTopLeft(find.byWidget(b.widget)).dy),
      );
    return [
      for (final e in tiles) ((e.widget as ListTile).title! as Text).data!,
    ];
  }

  Future<List<String>> savedOrder(WidgetTester tester) async => [
    for (final c in (await tester.runAsync(() => foods().active()))!) c.name,
  ];

  testWidgets('lists the chips in their order, each with its colour, protein, '
      'calories and the short name the export uses', (tester) async {
    await open(tester);

    expect(find.widgetWithText(AppBar, 'Food chips'), findsOneWidget);
    expect(find.textContaining('Drag to reorder'), findsOneWidget);
    expect(shownOrder(tester), ['Eggs, 2', 'Dal bhat, 1 plate', 'Samosa, 2']);
    expect(
      find.text('Green · 12 g protein · 140 kcal · "eggs"'),
      findsOneWidget,
    );
    expect(
      find.text('Red · 6 g protein · 300 kcal · "samosa"'),
      findsOneWidget,
    );

    await close(tester);
  });

  testWidgets('a new chip needs a name and sensible numbers; the short name '
      'falls back to the name, and it can be red', (tester) async {
    await open(tester);
    await tapAndSettle(tester, find.byType(FloatingActionButton));
    expect(field('Name on the chip'), findsOneWidget);

    final save = find.widgetWithText(FilledButton, 'Save');
    await tapAndSettle(tester, save);
    expect(find.text('Give it a name.'), findsOneWidget);

    await type(tester, 'Name on the chip', '  Chana, 1 bowl ');
    await tapAndSettle(tester, save);
    expect(find.text('Protein must be a number of grams.'), findsOneWidget);
    for (final wrong in ['lots', '-1', '301']) {
      await type(tester, 'Protein', wrong);
      await tapAndSettle(tester, save);
      expect(find.text('Protein must be a number of grams.'), findsOneWidget);
    }

    await type(tester, 'Protein', '14.5');
    await tapAndSettle(tester, save);
    expect(find.text('Calories must be a whole number.'), findsOneWidget);
    for (final wrong in ['250.5', '-5', '5001']) {
      await type(tester, 'Calories', wrong);
      await tapAndSettle(tester, save);
      expect(find.text('Calories must be a whole number.'), findsOneWidget);
    }

    await type(tester, 'Calories', '250');
    await tapAndSettle(tester, find.text('Red: off plan'));
    await tapAndSettle(tester, save);
    await settleUntil(
      tester,
      () => find.text('Chana, 1 bowl').evaluate().isNotEmpty,
    );
    expect(field('Name on the chip'), findsNothing);
    expect(
      find.text('Red · 14.5 g protein · 250 kcal · "chana, 1 bowl"'),
      findsOneWidget,
    );
    final saved = (await tester.runAsync(() => foods().active()))!.last;
    expect(saved.name, 'Chana, 1 bowl');
    expect(saved.shortName, 'chana, 1 bowl');
    expect(saved.rating, FoodRating.red);

    await close(tester);
  });

  testWidgets('tapping a chip opens it filled in; saving changes the chip but '
      'not food already logged with it', (tester) async {
    await open(tester);
    await tester.runAsync(() => t.logs.addFood(monday, chips['eggs']!));

    await tapAndSettle(tester, find.text('Eggs, 2'));
    expect(find.text('Change chip'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Eggs, 2'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'eggs'), findsOneWidget);
    expect(find.widgetWithText(TextField, '12'), findsOneWidget);
    expect(find.widgetWithText(TextField, '140'), findsOneWidget);

    await type(tester, 'Short name for the export', 'boiled eggs');
    await type(tester, 'Protein', '12.5');
    await tapAndSettle(tester, find.text('Red: off plan'));
    await tapAndSettle(tester, find.widgetWithText(FilledButton, 'Save'));
    await settleUntil(
      tester,
      () => find
          .text('Red · 12.5 g protein · 140 kcal · "boiled eggs"')
          .evaluate()
          .isNotEmpty,
    );

    final logged = (await tester.runAsync(() => t.logs.snapshot(monday)))!
        .food
        .single;
    expect(logged.name, 'eggs');
    expect(logged.proteinG, 12);

    await close(tester);
  });

  testWidgets('closing the editor without saving changes nothing', (
    tester,
  ) async {
    await open(tester);
    await tapAndSettle(tester, find.text('Dal bhat, 1 plate'));
    await type(tester, 'Protein', '99');
    // Tap above the sheet, on the dimmed page.
    await tester.tapAt(const Offset(200, 40));
    await settle(tester);

    expect(find.text('Change chip'), findsNothing);
    expect(
      find.text('Green · 18 g protein · 600 kcal · "dal bhat"'),
      findsOneWidget,
    );

    await close(tester);
  });

  testWidgets('hiding asks first: Keep leaves the chip, Hide takes it off the '
      'list without deleting it', (tester) async {
    await open(tester);

    await tapAndSettle(tester, find.byTooltip('Hide Samosa, 2'));
    expect(find.text('Hide Samosa, 2?'), findsOneWidget);
    await tapAndSettle(tester, find.text('Keep'));
    expect(find.text('Samosa, 2'), findsOneWidget);

    await tapAndSettle(tester, find.byTooltip('Hide Samosa, 2'));
    await tapAndSettle(tester, find.widgetWithText(TextButton, 'Hide'));
    await settleUntil(tester, () => find.text('Samosa, 2').evaluate().isEmpty);
    expect(shownOrder(tester), ['Eggs, 2', 'Dal bhat, 1 plate']);

    final all = (await tester.runAsync(
      () => t.db.select(t.db.foodItems).get(),
    ))!;
    expect(all.firstWhere((c) => c.id == chips['samosa']!.id).archived, isTrue);

    await close(tester);
  });

  testWidgets('dragging a chip by its handle moves it, and the new order is '
      'saved', (tester) async {
    await open(tester);

    final handle = find.descendant(
      of: find.widgetWithText(ListTile, 'Eggs, 2'),
      matching: find.byIcon(Icons.drag_handle),
    );
    final below = tester.getCenter(find.text('Samosa, 2'));
    final gesture = await tester.startGesture(tester.getCenter(handle));
    await tester.pump(const Duration(milliseconds: 100));
    final step = (below.dy + 30 - tester.getCenter(handle).dy) / 10;
    for (var i = 0; i < 10; i++) {
      await gesture.moveBy(Offset(0, step));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await gesture.up();
    await settle(tester);

    expect(shownOrder(tester), ['Dal bhat, 1 plate', 'Samosa, 2', 'Eggs, 2']);
    expect(await savedOrder(tester), [
      'Dal bhat, 1 plate',
      'Samosa, 2',
      'Eggs, 2',
    ]);

    await close(tester);
  });

  testWidgets('a list that can\'t be read says so', (tester) async {
    await open(tester, broken: true);
    expect(
      find.textContaining('The chips couldn\'t be loaded'),
      findsOneWidget,
    );

    await close(tester);
  });
}
