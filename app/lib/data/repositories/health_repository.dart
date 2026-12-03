import 'package:drift/drift.dart';

import '../../core/clock.dart';
import '../../core/day.dart';
import '../../logic/health_day.dart';
import '../database.dart';
import '../health/health_source.dart';
import 'settings_repository.dart';

/// Copies what Apple Health has for a day into that day's log, so exports,
/// rules and backups work from the database alone.
///
/// Health values go in their own columns and never overwrite what was typed;
/// a typed value always wins (see DayLogValues). If Health was refused, or
/// never connected, nothing is read and the app works as before.
class HealthRepository {
  HealthRepository(
    this._db,
    this._settings,
    this._source, {
    this.clock = const Clock(),
  });

  final AppDatabase _db;
  final SettingsRepository _settings;
  final HealthSource _source;
  final Clock clock;

  Future<bool> connected() async =>
      await _settings.meta(SettingsRepository.healthConnected) == 'true';

  /// Asks Health for read access, then reads today.
  Future<void> connect() async {
    await _source.requestAccess();
    await _settings.setMeta(SettingsRepository.healthConnected, 'true');
    await refresh(Day.of(clock.now()));
  }

  Future<void> disconnect() =>
      _settings.setMeta(SettingsRepository.healthConnected, null);

  /// Reads [day] from Health and stores what changed. Returns false when
  /// Health isn't connected or couldn't be read; the check-in carries on.
  Future<bool> refresh(Day day) async {
    if (!await connected()) return false;
    final HealthDay h;
    try {
      h = await _source.read(day);
    } catch (_) {
      return false;
    }
    await save(day, h);
    return true;
  }

  /// Stores [h] for [day]. A field Health had nothing for keeps its earlier
  /// value. Nothing is written, and `updatedAt` isn't touched, when nothing
  /// changed.
  Future<void> save(Day day, HealthDay h) async {
    if (h.isEmpty) return;
    final existing = await (_db.select(
      _db.dayLogs,
    )..where((t) => t.date.equals(day.key))).getSingleOrNull();
    Value<T> changed<T>(T? now, T? before) =>
        now != null && now != before ? Value(now) : const Value.absent();
    final fields = DayLogsCompanion(
      healthSteps: changed(h.steps, existing?.healthSteps),
      healthExerciseMinutes: changed(
        h.exerciseMinutes,
        existing?.healthExerciseMinutes,
      ),
      healthMoveKcal: changed(h.moveKcal, existing?.healthMoveKcal),
      healthWeightKg: changed(h.weightKg, existing?.healthWeightKg),
      healthBedMinute: changed(h.bedMinute, existing?.healthBedMinute),
      healthWakeMinute: changed(h.wakeMinute, existing?.healthWakeMinute),
    );
    final anything = [
      fields.healthSteps,
      fields.healthExerciseMinutes,
      fields.healthMoveKcal,
      fields.healthWeightKg,
      fields.healthBedMinute,
      fields.healthWakeMinute,
    ].any((v) => v.present);
    if (!anything) return;
    final now = clock.now().toUtc();
    final row = fields.copyWith(
      healthReadAt: Value(now),
      updatedAt: Value(now),
    );
    await _db
        .into(_db.dayLogs)
        .insert(
          row.copyWith(date: Value(day.key)),
          onConflict: DoUpdate((_) => row),
        );
  }
}
