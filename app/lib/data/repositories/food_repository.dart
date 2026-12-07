import 'package:drift/drift.dart';

import '../../core/clock.dart';
import '../../core/ids.dart';
import '../database.dart';

/// One starting chip: id, name, short name, protein (g), kcal, label.
typedef SeedChip = (
  String id,
  String name,
  String short,
  double protein,
  int kcal,
  FoodRating rating,
);

/// The quick-add chips.
class FoodRepository {
  FoodRepository(this._db, {this.clock = const Clock()});

  final AppDatabase _db;
  final Clock clock;

  DateTime get _now => clock.now().toUtc();

  /// The chips every install gets. Ids are fixed, so a backup from another
  /// install merges with these instead of doubling them. Numbers are for a
  /// typical serving, as named on the chip; change any of them in Edit chips.
  /// Names carry the words someone would search for ("coke", "kurkure").
  ///
  /// New ones may be added at the end at any time: [seedMissing] adds them
  /// to existing installs. Never reuse or change an id.
  static const seed = <SeedChip>[
    // The first set (3 Dec 2026).
    ('seed-scoop', '1 scoop protein in water', 'scoop', 25, 120, _g),
    ('seed-banana', 'Banana', 'banana', 1, 105, _g),
    ('seed-chana', 'Roasted chana, 40 g', 'chana', 8, 160, _g),
    ('seed-eggs-2', '2 boiled eggs', '2 eggs', 12, 140, _g),
    ('seed-eggs-3', '3 boiled eggs', '3 eggs', 18, 210, _g),
    (
      'seed-veg-khana',
      'Veg khana, half rice + dal',
      'veg khana half rice',
      18,
      480,
      _g,
    ),
    (
      'seed-chicken-khana',
      'Chicken khana, half rice',
      'chicken khana half rice',
      40,
      550,
      _g,
    ),
    ('seed-chicken', 'Chicken 150 g', 'chicken 150 g', 45, 250, _g),
    ('seed-fish', 'Fish 150 g', 'fish 150 g', 32, 220, _g),
    ('seed-soya', 'Soya chunks, 100 g dry', 'soya 100 g', 52, 345, _g),
    ('seed-tuna', 'Canned tuna, 1 tin', 'tuna', 25, 120, _g),
    ('seed-fruit', 'Mixed fruit, half plate', 'fruit', 1, 110, _g),
    ('seed-mohi', 'Glass of mohi', 'mohi', 4, 80, _g),

    // Everyday food, green (7 Dec 2026).
    ('seed-milk', 'Glass of milk, 250 ml', 'milk', 8, 150, _g),
    ('seed-chiya', 'Milk tea (chiya)', 'chiya', 2, 80, _g),
    ('seed-green-tea', 'Green tea', 'green tea', 0, 0, _g),
    ('seed-coffee', 'Milk coffee', 'coffee', 4, 100, _g),
    (
      'seed-khaja-set',
      'Khaja set: chiura, aloo, egg',
      'khaja set',
      13,
      480,
      _g,
    ),
    (
      'seed-chicken-momo',
      'Chicken momo, 10 steamed',
      'chicken momo',
      22,
      420,
      _g,
    ),
    (
      'seed-chicken-curry',
      'Chicken curry, 1 bowl',
      'chicken curry',
      28,
      320,
      _g,
    ),
    ('seed-mutton', 'Mutton curry, 150 g meat', 'mutton curry', 35, 420, _g),
    ('seed-sekuwa', 'Chicken sekuwa, 1 plate', 'sekuwa', 35, 330, _g),
    ('seed-egg-curry', 'Egg curry, 2 eggs', 'egg curry', 13, 250, _g),
    ('seed-paneer', 'Paneer, 100 g', 'paneer', 18, 290, _g),
    ('seed-dahi', 'Dahi (curd), 1 bowl', 'dahi', 7, 120, _g),
    ('seed-dal', 'Dal, 1 bowl', 'dal', 9, 150, _g),
    ('seed-rajma', 'Rajma, 1 bowl', 'rajma', 9, 210, _g),
    ('seed-rice-half', 'Rice (bhat), half plate', 'half rice', 4, 200, _g),
    ('seed-roti', 'Roti, 1', 'roti', 3, 100, _g),
    ('seed-tarkari', 'Saag or tarkari, 1 bowl', 'tarkari', 3, 120, _g),
    ('seed-makai', 'Roasted makai (corn), 1 cob', 'makai', 4, 130, _g),
    ('seed-apple', 'Apple', 'apple', 0.5, 95, _g),
    ('seed-badam', 'Peanuts (badam), 30 g', 'badam', 8, 170, _g),
    ('seed-muesli', 'Muesli with milk, 1 bowl', 'muesli', 12, 350, _g),

    // Red: fried, sweet, sugary drinks, alcohol, packet snacks (7 Dec 2026).
    ('seed-biscuits', 'Biscuits, 4 pieces', 'biscuits', 2, 160, _r),
    ('seed-chips', 'Chips or Kurkure, 1 packet', 'chips', 3, 270, _r),
    (
      'seed-soft-drink',
      'Soft drink (Coke, Sting), 500 ml',
      'soft drink',
      0,
      210,
      _r,
    ),
    (
      'seed-juice',
      'Packed juice (Frooti, Real), 200 ml',
      'packed juice',
      0,
      120,
      _r,
    ),
    ('seed-chatpate', 'Chatpate, 1 plate', 'chatpate', 5, 250, _r),
    ('seed-pani-puri', 'Pani puri, 1 plate', 'pani puri', 4, 220, _r),
    ('seed-samosa', 'Samosa, 1', 'samosa', 4, 260, _r),
    ('seed-pakoda', 'Pakoda, 1 plate', 'pakoda', 7, 350, _r),
    ('seed-paratha', 'Aloo paratha, 1', 'paratha', 6, 300, _r),
    (
      'seed-chicken-biryani',
      'Chicken biryani, 1 plate',
      'chicken biryani',
      30,
      750,
      _r,
    ),
    (
      'seed-chowmein',
      'Chicken chowmein, 1 plate',
      'chicken chowmein',
      20,
      600,
      _r,
    ),
    (
      'seed-fried-rice',
      'Chicken fried rice, 1 plate',
      'fried rice',
      20,
      600,
      _r,
    ),
    (
      'seed-chau-chau',
      'Chau chau or Wai Wai, 1 packet',
      'chau chau',
      6,
      350,
      _r,
    ),
    ('seed-fried-momo', 'Fried momo, 10', 'fried momo', 20, 600, _r),
    ('seed-katti-roll', 'Chicken katti roll', 'katti roll', 18, 450, _r),
    (
      'seed-fried-chicken',
      'Fried chicken (KFC), 2 pieces',
      'fried chicken',
      32,
      500,
      _r,
    ),
    (
      'seed-chilli-chicken',
      'Chilli chicken, 1 plate',
      'chilli chicken',
      25,
      450,
      _r,
    ),
    ('seed-sausage', 'Sausage, 2', 'sausage', 10, 220, _r),
    ('seed-naan', 'Butter naan, 1', 'naan', 8, 300, _r),
    ('seed-pizza', 'Pizza, 2 slices', 'pizza', 22, 550, _r),
    ('seed-burger', 'Burger', 'burger', 25, 500, _r),
    ('seed-fries', 'French fries, 1 plate', 'fries', 4, 400, _r),
    ('seed-laphing', 'Laphing, 1 plate', 'laphing', 3, 300, _r),
    ('seed-mustang-aloo', 'Mustang aloo, 1 plate', 'mustang aloo', 4, 350, _r),
    (
      'seed-sweets',
      'Sweets (laddu, peda, gudpak), 2 pieces',
      'sweets',
      3,
      300,
      _r,
    ),
    ('seed-jeri', 'Jeri (jalebi), 100 g', 'jeri', 2, 400, _r),
    ('seed-chocolate', 'Chocolate bar', 'chocolate', 3, 250, _r),
    ('seed-ice-cream', 'Ice cream, 1 cup', 'ice cream', 3, 200, _r),
    ('seed-cake', 'Cake or donut, 1 piece', 'cake', 4, 350, _r),
    ('seed-lassi', 'Sweet lassi, 1 glass', 'lassi', 8, 250, _r),
    ('seed-beer', 'Beer, 650 ml bottle', 'beer', 2, 290, _r),
  ];

  static const _g = FoodRating.green;
  static const _r = FoodRating.red;

  /// Adds every [seed] chip this install doesn't have yet, after the ones it
  /// has, in [seed] order. A chip that is there, hidden or changed, is left
  /// alone. Runs at first launch and on every launch after, so chips added
  /// to [seed] in an update reach existing installs.
  Future<int> seedMissing() => _db.transaction(() async {
    final have = {for (final r in await _db.select(_db.foodItems).get()) r.id};
    var order = await _nextOrder();
    var added = 0;
    for (final (id, name, short, protein, kcal, rating) in seed) {
      if (have.contains(id)) continue;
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
              rating: Value(rating),
              updatedAt: _now,
            ),
          );
      added++;
    }
    return added;
  });

  Future<int> _nextOrder() async {
    final max = _db.foodItems.sortOrder.max();
    final top = await (_db.selectOnly(
      _db.foodItems,
    )..addColumns([max])).map((r) => r.read(max)).getSingle();
    return (top ?? -1) + 1;
  }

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
    FoodRating rating = FoodRating.green,
  }) async {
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
            sortOrder: await _nextOrder(),
            rating: Value(rating),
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
    required FoodRating rating,
  }) => (_db.update(_db.foodItems)..where((t) => t.id.equals(id))).write(
    FoodItemsCompanion(
      name: Value(name),
      shortName: Value(shortName),
      proteinG: Value(proteinG),
      kcal: Value(kcal),
      rating: Value(rating),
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
