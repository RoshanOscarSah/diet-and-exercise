import 'dart:convert';

import 'package:drift/drift.dart';

import 'migrations.dart';

part 'database.g.dart';

/// Effort per exercise, one tap. The names are stored in the database and in
/// backups: never rename one.
enum Effort { easy, right, failure }

/// Why a scheduled session has no entry. Stored by name: never rename one.
///
/// [replaced]: something else was done instead, described in the note
/// (schema v3).
enum MissedKind { skipped, forgotten, replaced }

/// Stored by name: never rename one.
enum MissedReason { travel, work, tired, unwell, noReason }

/// A food chip's label (schema v4). [green] fits the plan. [red] is food
/// the plan steers away from (fried, sweet, sugary drinks, alcohol, packet
/// snacks): it is still logged honestly, but only shows when searched for
/// and stays marked red. Stored by name: never rename one.
enum FoodRating { green, red }

/// One row per calendar day: body, sleep, Move, the three adherence toggles
/// and the free-text boxes. Every field is optional.
class DayLogs extends Table {
  /// YYYY-MM-DD
  TextColumn get date => text()();
  RealColumn get weightKg => real().nullable()();
  RealColumn get waistCm => real().nullable()();

  /// Minutes after midnight. Bed time is the night before [date].
  IntColumn get bedMinute => integer().nullable()();
  IntColumn get wakeMinute => integer().nullable()();

  /// The Watch's Move (active) calories, typed in until HealthKit is in.
  IntColumn get moveKcal => integer().nullable()();
  BoolColumn get halfRice => boolean().nullable()();
  BoolColumn get fried => boolean().nullable()();
  BoolColumn get ateOut => boolean().nullable()();

  /// Free-text food, as typed or dictated. No longer read from schema v3:
  /// the v3 migration moved each day's text into a food entry without
  /// numbers, and new free-text food is a food entry of its own.
  TextColumn get foodNote => text().nullable()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  // ── From Apple Health (schema v2) ──
  // Read-only copies of what Health had for this day when it was last read.
  // A value typed in the check-in always wins over these; see DayLogValues.

  IntColumn get healthSteps => integer().nullable()();
  IntColumn get healthExerciseMinutes => integer().nullable()();
  IntColumn get healthMoveKcal => integer().nullable()();
  RealColumn get healthWeightKg => real().nullable()();
  IntColumn get healthBedMinute => integer().nullable()();
  IntColumn get healthWakeMinute => integer().nullable()();
  DateTimeColumn get healthReadAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {date};
}

/// The session done on a day. One per day.
class SessionLogs extends Table {
  TextColumn get id => text()();
  TextColumn get date => text().unique()();

  /// The plan's session id: strength-a, strength-b, run, walk.
  TextColumn get sessionId => text()();

  /// Rounds completed, for a circuit.
  IntColumn get rounds => integer().withDefault(const Constant(0))();

  /// Done, for a run or a walk.
  BoolColumn get done => boolean().withDefault(const Constant(false))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Reps (or seconds) per round, and effort, for one exercise in one session.
class ExerciseLogs extends Table {
  TextColumn get sessionLogId =>
      text().references(SessionLogs, #id, onDelete: KeyAction.cascade)();
  TextColumn get exerciseId => text()();

  /// One value per round; null for a round with nothing entered.
  TextColumn get reps => text().map(const RepsConverter())();
  TextColumn get effort => textEnum<Effort>().nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {sessionLogId, exerciseId};
}

/// The quick-add chips: recurring foods with their protein and calories.
class FoodItems extends Table {
  TextColumn get id => text()();

  /// On the chip: "2 boiled eggs".
  TextColumn get name => text()();

  /// In the export's Food line: "2 eggs".
  TextColumn get shortName => text()();
  RealColumn get proteinG => real()();
  IntColumn get kcal => integer()();
  IntColumn get sortOrder => integer()();

  /// Hidden from the chips but kept, because past entries came from it.
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
  DateTimeColumn get updatedAt => dateTime()();

  /// Green or red (schema v4). Chips made before it are green.
  TextColumn get rating =>
      textEnum<FoodRating>().withDefault(const Constant('green'))();

  @override
  Set<Column> get primaryKey => {id};
}

/// One food eaten: a tap on a chip, or something typed in.
///
/// For a chip, name, protein and calories are copied from it, so editing a
/// chip later doesn't rewrite past days. Typed food has no [foodItemId], and
/// its protein and calories are null until they are known (schema v3): a day
/// with such an entry is incomplete, never counted as if it were zero.
class FoodEntries extends Table {
  TextColumn get id => text()();
  TextColumn get date => text()();
  TextColumn get foodItemId => text().nullable()();
  TextColumn get name => text()();
  RealColumn get proteinG => real().nullable()();
  IntColumn get kcal => integer().nullable()();
  DateTimeColumn get eatenAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// The answer to "this session has no entry: skipped or forgotten, and why?"
class MissedSessions extends Table {
  /// The day the session was scheduled.
  TextColumn get date => text()();
  TextColumn get sessionId => text()();

  /// Null when the question was dismissed without an answer.
  TextColumn get kind => textEnum<MissedKind>().nullable()();
  TextColumn get reason => textEnum<MissedReason>().nullable()();

  /// What was done instead, for [MissedKind.replaced]: "5-hour hike"
  /// (schema v3).
  TextColumn get note => text().nullable()();
  DateTimeColumn get answeredAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {date};
}

/// The person's own settings: height, age, sex, start date, energy factor.
/// Values are JSON. Exported in backups.
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {key};
}

/// Bookkeeping about this install: last export, reminders, last import
/// snapshot. Not exported, because it describes the phone, not the person.
class AppMeta extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

/// The version ledger: one row per schema version this database has been
/// brought to, with when and what.
class SchemaMigrations extends Table {
  IntColumn get version => integer()();
  TextColumn get description => text()();
  DateTimeColumn get appliedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {version};
}

class RepsConverter extends TypeConverter<List<int?>, String> {
  const RepsConverter();

  @override
  List<int?> fromSql(String fromDb) => [
    for (final v in jsonDecode(fromDb) as List<Object?>) (v as num?)?.toInt(),
  ];

  @override
  String toSql(List<int?> value) => jsonEncode(value);
}

@DriftDatabase(
  tables: [
    DayLogs,
    SessionLogs,
    ExerciseLogs,
    FoodItems,
    FoodEntries,
    MissedSessions,
    Settings,
    AppMeta,
    SchemaMigrations,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// Bump this with every schema change, together with
  /// [currentSchemaVersion]; add the step to [migrationSteps], dump the
  /// schema, and add a backup fixture. See the README. It is a literal number
  /// because drift_dev reads it from the source; a test keeps the two equal.
  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await recordMigration(currentSchemaVersion, 'Created at this version');
    },
    onUpgrade: (m, from, to) async {
      for (var version = from + 1; version <= to; version++) {
        final step = migrationSteps[version];
        if (step == null) {
          throw StateError('No migration step to schema v$version');
        }
        await step.run(m, this);
        await recordMigration(version, step.description);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  Future<void> recordMigration(int version, String description) =>
      into(schemaMigrations).insertOnConflictUpdate(
        SchemaMigrationsCompanion.insert(
          version: Value(version),
          description: description,
          appliedAt: DateTime.now().toUtc(),
        ),
      );
}

/// The values a day counts with: what was typed in the check-in, else what
/// Apple Health had.
extension DayLogValues on DayLog {
  double? get weight => weightKg ?? healthWeightKg;
  int? get move => moveKcal ?? healthMoveKcal;

  /// Bed and wake minute, typed or from Health, as a pair.
  (int, int)? get sleep {
    if (bedMinute != null && wakeMinute != null) {
      return (bedMinute!, wakeMinute!);
    }
    if (healthBedMinute != null && healthWakeMinute != null) {
      return (healthBedMinute!, healthWakeMinute!);
    }
    return null;
  }

  bool get weightFromHealth => weightKg == null && healthWeightKg != null;
  bool get moveFromHealth => moveKcal == null && healthMoveKcal != null;
  bool get sleepFromHealth =>
      (bedMinute == null || wakeMinute == null) &&
      healthBedMinute != null &&
      healthWakeMinute != null;
}
