import 'dart:convert';

import 'package:drift/drift.dart';

import '../../core/clock.dart';
import '../../core/day.dart';
import '../../logic/profile.dart';
import '../database.dart';

/// The person's settings (exported in backups) and this install's
/// bookkeeping (not exported).
class SettingsRepository {
  SettingsRepository(this._db, {this.clock = const Clock()});

  final AppDatabase _db;
  final Clock clock;

  static const _height = 'heightCm';
  static const _age = 'age';
  static const _sex = 'sex';
  static const _start = 'startDate';
  static const _factor = 'activeEnergyFactor';

  // ── Profile ──────────────────────────────────────────────

  Future<Profile?> profile() async {
    final rows = await _db.select(_db.settings).get();
    final values = {for (final r in rows) r.key: jsonDecode(r.value)};
    final height = values[_height];
    final age = values[_age];
    final sex = values[_sex];
    final start = Day.tryParse(values[_start] as String?);
    if (height is! num || age is! num || sex is! String || start == null) {
      return null;
    }
    final factor = values[_factor];
    return Profile(
      heightCm: height.toDouble(),
      age: age.toInt(),
      sex: Sex.values.byName(sex),
      startDate: start,
      activeEnergyFactor: factor is num ? factor.toDouble() : null,
    );
  }

  Future<void> saveProfile(Profile p) => _db.transaction(() async {
    await _put(_height, p.heightCm);
    await _put(_age, p.age);
    await _put(_sex, p.sex.name);
    await _put(_start, p.startDate.key);
    await _put(_factor, p.activeEnergyFactor);
  });

  Future<void> _put(String key, Object? value) => _db
      .into(_db.settings)
      .insertOnConflictUpdate(
        SettingsCompanion.insert(
          key: key,
          value: jsonEncode(value),
          updatedAt: clock.now().toUtc(),
        ),
      );

  // ── Install bookkeeping ──────────────────────────────────

  static const lastManualExportAt = 'lastManualExportAt';
  static const exportReminderSnoozedUntil = 'exportReminderSnoozedUntil';
  static const firstLaunchAt = 'firstLaunchAt';
  static const lastImportSnapshot = 'lastImportSnapshot';
  static const lastAutoBackupHash = 'lastAutoBackupHash';
  static const lastAutoBackupAt = 'lastAutoBackupAt';
  static const lastAutoBackupError = 'lastAutoBackupError';
  static const photosSnoozedUntil = 'photosSnoozedUntil';

  /// Reminder settings (ReminderPrefs JSON): this phone's, not backed up.
  static const reminders = 'reminders';

  /// Set once the iOS notification permission sheet has been shown.
  static const remindersAsked = 'remindersAsked';

  /// Set once the Apple Health permission sheet has been shown.
  static const healthConnected = 'healthConnected';

  /// Set once sessions logged before the "count = done" rule have had their
  /// counted rounds filled (see LogRepository.repairCountedRounds).
  static const countedRoundsRepaired = 'countedRoundsRepaired';

  Future<String?> meta(String key) async {
    final row = await (_db.select(
      _db.appMeta,
    )..where((t) => t.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  Future<DateTime?> metaTime(String key) async =>
      DateTime.tryParse(await meta(key) ?? '');

  Future<void> setMeta(String key, String? value) async {
    if (value == null) {
      await (_db.delete(_db.appMeta)..where((t) => t.key.equals(key))).go();
    } else {
      await _db
          .into(_db.appMeta)
          .insertOnConflictUpdate(
            AppMetaCompanion.insert(key: key, value: value),
          );
    }
  }

  Future<void> setMetaTime(String key, DateTime? time) =>
      setMeta(key, time?.toUtc().toIso8601String());

  /// Records the first launch, once.
  Future<DateTime> ensureFirstLaunch() async {
    final existing = await metaTime(firstLaunchAt);
    if (existing != null) return existing;
    final now = clock.now();
    await setMetaTime(firstLaunchAt, now);
    return now;
  }

  /// The schema versions this database went through, oldest first.
  Future<List<SchemaMigration>> migrationLedger() => (_db.select(
    _db.schemaMigrations,
  )..orderBy([(t) => OrderingTerm.asc(t.version)])).get();
}
