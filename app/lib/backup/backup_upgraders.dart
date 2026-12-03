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
};
