import 'package:diet_exercise/core/clock.dart';
import 'package:diet_exercise/data/database.dart';
import 'package:diet_exercise/data/repositories/food_repository.dart';
import 'package:diet_exercise/features/foods/foods_page.dart';
import 'package:diet_exercise/logic/food_search.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

/// The food chips: seeding new ones into old installs, the green and red
/// labels, and search.
void main() {
  late AppDatabase db;
  late FoodRepository foods;

  setUp(() {
    db = memoryDb();
    foods = FoodRepository(db, clock: FixedClock(DateTime.utc(2026, 12, 7)));
  });
  tearDown(() => db.close());

  List<String> ids(Iterable<FoodItem> chips) => [for (final c in chips) c.id];

  group('seeding', () {
    test('a new install gets every chip in seed order, and running it again '
        'adds nothing', () async {
      expect(await foods.seedMissing(), FoodRepository.seed.length);
      final chips = await foods.active();
      expect(ids(chips), [for (final s in FoodRepository.seed) s.$1]);
      expect(ids(chips).toSet(), hasLength(chips.length));
      expect(
        chips.firstWhere((c) => c.id == 'seed-dal').rating,
        FoodRating.green,
      );
      expect(
        chips.firstWhere((c) => c.id == 'seed-beer').rating,
        FoodRating.red,
      );
      expect(await foods.seedMissing(), 0);
    });

    test('an install from build 2 gets only the new chips, after its own, '
        'and its hidden, changed and own chips are left alone', () async {
      // Build 2 shipped the first 13 chips. This install reordered them,
      // changed one, hid one and added its own.
      final old = FoodRepository.seed.take(13).toList();
      for (final (i, (id, name, short, protein, kcal, _)) in old.indexed) {
        await db
            .into(db.foodItems)
            .insert(
              FoodItemsCompanion.insert(
                id: id,
                name: name,
                shortName: short,
                proteinG: protein,
                kcal: id == 'seed-scoop' ? 130 : kcal,
                sortOrder: old.length - i,
                archived: Value(id == 'seed-banana'),
                updatedAt: DateTime.utc(2026, 12, 5),
              ),
            );
      }
      await foods.add(name: 'Oats', shortName: 'oats', proteinG: 5, kcal: 150);

      expect(await foods.seedMissing(), FoodRepository.seed.length - 13);

      final all = await db.select(db.foodItems).get();
      expect(all, hasLength(FoodRepository.seed.length + 1));
      expect(ids(all).toSet(), hasLength(all.length));
      FoodItem chip(String id) => all.firstWhere((c) => c.id == id);
      expect(chip('seed-banana').archived, isTrue);
      expect(chip('seed-scoop').kcal, 130);
      // The old chips keep their order; the new ones follow, in seed order.
      final active = await foods.active();
      expect(active.first.id, 'seed-mohi');
      expect(active[12].name, 'Oats');
      expect(ids(active.skip(13)), [
        for (final s in FoodRepository.seed.skip(13)) s.$1,
      ]);
      // Chips from before the labels are all green.
      expect({for (final c in active.take(13)) c.rating}, {FoodRating.green});
      expect(await foods.seedMissing(), 0);
    });

    test('a chip can be added and changed to red in Edit chips', () async {
      final cubit = FoodsCubit(foods);
      addTearDown(cubit.close);
      await cubit.add(
        const FoodDraft(
          name: 'Sel roti, 1',
          shortName: 'sel roti',
          proteinG: 3,
          kcal: 250,
          rating: FoodRating.red,
        ),
      );
      var items = (cubit.state as FoodsReady).items;
      final sel = items.single;
      expect(sel.rating, FoodRating.red);

      await cubit.edit(
        sel.id,
        const FoodDraft(
          name: 'Sel roti, 1',
          shortName: 'sel roti',
          proteinG: 3,
          kcal: 250,
        ),
      );
      items = (cubit.state as FoodsReady).items;
      expect(items.single.rating, FoodRating.green);
    });
  });

  group('search', () {
    late List<FoodItem> chips;
    setUp(() async {
      await foods.seedMissing();
      chips = await foods.active();
    });

    List<String> found(String query) => ids(chipsFor(query, chips));

    test('with no search, only green chips show', () {
      for (final q in ['', '   ']) {
        final shown = chipsFor(q, chips);
        expect(shown, isNotEmpty);
        expect({for (final c in shown) c.rating}, {FoodRating.green});
        expect(
          shown.length,
          chips.where((c) => c.rating == FoodRating.green).length,
        );
      }
    });

    test('a search finds red chips too, by any word in the name', () {
      expect(found('coke'), ['seed-soft-drink']);
      expect(found('Kurkure'), ['seed-chips']);
      expect(found('KFC'), ['seed-fried-chicken']);
      expect(
        found('chicken'),
        containsAll([
          'seed-chicken-momo',
          'seed-sekuwa',
          'seed-chicken-biryani',
          'seed-chowmein',
        ]),
      );
    });

    test('every word has to match', () {
      expect(found('chicken momo'), ['seed-chicken-momo']);
      expect(found('momo fried'), ['seed-fried-momo']);
      expect(found('pizza chiya'), isEmpty);
    });
  });
}
