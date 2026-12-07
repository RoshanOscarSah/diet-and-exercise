import '../core/day.dart';
import '../logic/food_line.dart';

/// Turns a backup's records (everything but the manifest) written at one
/// schema version into the next version's shape.
typedef BackupUpgrader = Map<String, Object?> Function(
  Map<String, Object?> body,
);

/// The upgrader that brings a backup *to* each version, keyed by that version.
///
/// Every schema bump adds one here, next to its database migration step, plus
/// a fixture test/fixtures/backups/backup_vN.json written by the previous
/// version. Example for a future v2 that adds `steps` to day logs:
///
/// ```dart
/// 2: (body) => body, // steps is optional, so v1 records are already valid v2
/// ```
final Map<int, BackupUpgrader> backupUpgraders = {
  // v2 adds an optional `health` object to day logs, so a v1 backup is
  // already a valid v2 one.
  2: (body) => body,
  3: _moveFoodNotes,
  // v4 adds an optional `rating` to food chips; without one a chip is green,
  // which every chip before v4 was.
  4: (body) => body,
};

/// v3 drops the day's free-text food box: each day's text becomes a food
/// entry with no protein or calories, exactly as the database migration does
/// (same id, same time), so a backup and the database never count it twice.
/// Food entries may now leave their numbers out, so v2 ones stay valid.
Map<String, Object?> _moveFoodNotes(Map<String, Object?> body) {
  final days = body['dayLogs'];
  if (days is! List<Object?>) return body;
  final moved = <Map<String, Object?>>[];
  final newDays = <Object?>[];
  for (final d in days) {
    if (d is! Map<String, Object?> || d['foodNote'] == null) {
      newDays.add(d);
      continue;
    }
    final note = d['foodNote'];
    final date = d['date'];
    final day = date is String ? Day.tryParse(date) : null;
    final name = note is String ? typedFoodName(note) : '';
    if (day != null && name.isNotEmpty) {
      moved.add({
        'id': movedFoodNoteId(day.key),
        'date': day.key,
        'name': name,
        'eatenAt': movedFoodNoteTime(day).toIso8601String(),
        'updatedAt': d['updatedAt'],
      });
    }
    newDays.add({
      for (final e in d.entries)
        if (e.key != 'foodNote') e.key: e.value,
    });
  }
  final entries = body['foodEntries'];
  return {
    ...body,
    'dayLogs': newDays,
    if (moved.isNotEmpty || entries != null)
      'foodEntries': [if (entries is List<Object?>) ...entries, ...moved],
  };
}
