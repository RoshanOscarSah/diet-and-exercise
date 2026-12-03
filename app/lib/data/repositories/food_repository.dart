import 'package:drift/drift.dart';

import '../../core/clock.dart';
import '../../core/ids.dart';
import '../database.dart';

/// The quick-add chips.
class FoodRepository {
  FoodRepository(this._db, {this.clock = const Clock()});

  final AppDatabase _db;
  final Clock clock;

  DateTime get _now => clock.now().toUtc();

  /// The starting chips. Ids are fixed, so a backup from another install
  /// merges with these instead of doubling them.
  static const seed =
      <(String id, String name, String short, double protein, int kcal)>[
        ('seed-scoop', '1 scoop protein in water', 'scoop', 25, 120),
        ('seed-banana', 'Banana', 'banana', 1, 105),
        ('seed-chana', 'Roasted chana, 40 g', 'chana', 8, 160),
        ('seed-eggs-2', '2 boiled eggs', '2 eggs', 12, 140),
        ('seed-eggs-3', '3 boiled eggs', '3 eggs', 18, 210),
        (
          'seed-veg-khana',
          'Veg khana, half rice + dal',
          'veg khana half rice',
          18,
          480,
        ),
        (
          'seed-chicken-khana',
          'Chicken khana, half rice',
          'chicken khana half rice',
          40,
          550,
        ),
        ('seed-chicken', 'Chicken 150 g', 'chicken 150 g', 45, 250),
        ('seed-fish', 'Fish 150 g', 'fish 150 g', 32, 220),
        ('seed-soya', 'Soya chunks, 100 g dry', 'soya 100 g', 52, 345),
        ('seed-tuna', 'Canned tuna, 1 tin', 'tuna', 25, 120),
        ('seed-fruit', 'Mixed fruit, half plate', 'fruit', 1, 110),
        ('seed-mohi', 'Glass of mohi', 'mohi', 4, 80),
      ];

  /// Adds the starting chips if there are none yet.
  Future<void> seedIfEmpty() => _db.transaction(() async {
    final count = await _db.foodItems.count().getSingle();
    if (count > 0) return;
    var order = 0;
    for (final (id, name, short, protein, kcal) in seed) {
      await _db
          .into(_db.foodItems)
          .insert(
            FoodItemsCompanion.insert(
              id: id,
              name: name,
              shortName: short,
              proteinG: protein,
              kcal: kcal,
              sortOrder: order++,
              updatedAt: _now,
            ),
          );
    }
  });

  /// The chips shown in the check-in, in order.
  Future<List<FoodItem>> active() =>
      (_db.select(_db.foodItems)
            ..where((t) => t.archived.equals(false))
            ..orderBy([
              (t) => OrderingTerm.asc(t.sortOrder),
              (t) => OrderingTerm.asc(t.name),
            ]))
          .get();

  Future<FoodItem> add({
    required String name,
    required String shortName,
    required double proteinG,
    required int kcal,
  }) async {
    final max = _db.foodItems.sortOrder.max();
    final top = await (_db.selectOnly(
      _db.foodItems,
    )..addColumns([max])).map((r) => r.read(max)).getSingle();
    final id = newId();
    await _db
        .into(_db.foodItems)
        .insert(
          FoodItemsCompanion.insert(
            id: id,
            name: name,
            shortName: shortName,
            proteinG: proteinG,
            kcal: kcal,
            sortOrder: (top ?? -1) + 1,
            updatedAt: _now,
          ),
        );
    return (_db.select(
      _db.foodItems,
    )..where((t) => t.id.equals(id))).getSingle();
  }

  /// Edits a chip. Past entries keep the values they were logged with.
  Future<void> update(
    String id, {
    required String name,
    required String shortName,
    required double proteinG,
    required int kcal,
  }) => (_db.update(_db.foodItems)..where((t) => t.id.equals(id))).write(
    FoodItemsCompanion(
      name: Value(name),
      shortName: Value(shortName),
      proteinG: Value(proteinG),
      kcal: Value(kcal),
      updatedAt: Value(_now),
    ),
  );

  /// Hides a chip. It isn't deleted, because past entries refer to it.
  Future<void> archive(String id) =>
      (_db.update(_db.foodItems)..where((t) => t.id.equals(id))).write(
        FoodItemsCompanion(archived: const Value(true), updatedAt: Value(_now)),
      );

  /// Saves a new order: [ids] first to last.
  Future<void> reorder(List<String> ids) => _db.transaction(() async {
    for (var i = 0; i < ids.length; i++) {
      await (_db.update(
        _db.foodItems,
      )..where((t) => t.id.equals(ids[i]))).write(
        FoodItemsCompanion(sortOrder: Value(i), updatedAt: Value(_now)),
      );
    }
  });
}
