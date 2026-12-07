import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;

import '../../backup/backup_folders.dart';
import '../../backup/backup_format.dart';
import '../../core/clock.dart';
import '../../core/day.dart';
import '../database.dart';
import 'photo_repository.dart';
import 'settings_repository.dart';

enum ImportMode {
  /// Keep both; where the same record exists in both, the newer one wins.
  merge,

  /// Delete everything here, then write the file's records.
  replace,
}

class ImportResult {
  const ImportResult({
    required this.added,
    required this.updated,
    required this.kept,
    required this.snapshot,
    this.same = 0,
  });

  final int added;
  final int updated;

  /// Records already here exactly as the file has them (same `updatedAt`).
  final int same;

  /// Records already here that were newer than the file's, so left alone.
  final int kept;

  /// The copy of the database taken just before the import.
  final File snapshot;
}

class BackupFile {
  const BackupFile({
    required this.file,
    required this.kind,
    required this.modified,
    required this.label,
  });

  final File file;

  /// "Manual", "Automatic", "Before import"
  final String kind;
  final DateTime modified;

  /// Where it is, as the Files app shows it.
  final String label;
}

/// What an import did, record by record.
typedef _Counts = ({int added, int updated, int same, int kept});

/// Export, automatic backups, import and undo.
class BackupRepository {
  BackupRepository(
    this._db,
    this._settings,
    this._folders, {
    this.clock = const Clock(),
    this.autoBackupsKept = 7,
    this.exportReminderDays = 14,
    this.photos,
  });

  final AppDatabase _db;
  final SettingsRepository _settings;
  final BackupFolders _folders;
  final Clock clock;
  final int autoBackupsKept;
  final int exportReminderDays;

  /// Progress photos, copied by "Export everything" only.
  final PhotoRepository? photos;

  Future<BackupLocation> location() => _folders.location();

  // ── Reading the database ─────────────────────────────────

  Future<BackupData> readAll() async => BackupData(
    dayLogs: await _db.select(_db.dayLogs).get(),
    sessionLogs: await _db.select(_db.sessionLogs).get(),
    exerciseLogs: await _db.select(_db.exerciseLogs).get(),
    foodItems: await _db.select(_db.foodItems).get(),
    foodEntries: await _db.select(_db.foodEntries).get(),
    missedSessions: await _db.select(_db.missedSessions).get(),
    settings: await _db.select(_db.settings).get(),
  );

  Future<File> _write(File file, BackupData data) async {
    await file.parent.create(recursive: true);
    final text = backupText(encodeBackup(data, exportedAt: clock.now()));
    // Write beside the target, then rename, so a crash never leaves half a file.
    final temp = File('${file.path}.part');
    await temp.writeAsString(text, flush: true);
    return temp.rename(file.path);
  }

  String _stamp(DateTime t) {
    String two(int n) => n.toString().padLeft(2, '0');
    final l = t.toLocal();
    return '${Day.of(l).key}-${two(l.hour)}${two(l.minute)}${two(l.second)}';
  }

  // ── Manual export ────────────────────────────────────────

  /// Writes diet-and-exercise-backup-YYYY-MM-DD.json to the backup folder.
  Future<File> exportJson() async {
    final location = await _folders.location();
    final name = 'diet-and-exercise-backup-${Day.of(clock.now()).key}.json';
    final file = await _write(
      File(p.join(location.root.path, name)),
      await readAll(),
    );
    await _settings.setMetaTime(
      SettingsRepository.lastManualExportAt,
      clock.now(),
    );
    await _settings.setMeta(
      SettingsRepository.exportReminderSnoozedUntil,
      null,
    );
    return file;
  }

  /// Writes a folder holding the JSON backup and a photos folder with every
  /// progress photo. Photos are never in the JSON itself.
  Future<Directory> exportEverything() async {
    final location = await _folders.location();
    final today = Day.of(clock.now()).key;
    final folder = Directory(
      p.join(location.root.path, 'diet-and-exercise-everything-$today'),
    );
    await folder.create(recursive: true);
    await _write(
      File(p.join(folder.path, 'diet-and-exercise-backup-$today.json')),
      await readAll(),
    );
    final photosDir = Directory(p.join(folder.path, 'photos'));
    await photosDir.create();
    await photos?.copyAllTo(photosDir);
    await _settings.setMetaTime(
      SettingsRepository.lastManualExportAt,
      clock.now(),
    );
    await _settings.setMeta(
      SettingsRepository.exportReminderSnoozedUntil,
      null,
    );
    return folder;
  }

  // ── Automatic backups ────────────────────────────────────

  /// Writes an automatic backup if anything changed since the last one, and
  /// keeps only the newest [autoBackupsKept]. Returns the new file, or null
  /// when nothing changed. Failures are recorded for the Backup screen and
  /// rethrown.
  Future<File?> autoBackupIfChanged() async {
    try {
      final data = await readAll();
      if (data.totalRecords == 0) return null;
      final hash = dataHash(data);
      if (hash == await _settings.meta(SettingsRepository.lastAutoBackupHash)) {
        return null;
      }
      final location = await _folders.location();
      final file = await _write(
        File(
          p.join(
            location.automatic.path,
            'diet-and-exercise-auto-${_stamp(clock.now())}.json',
          ),
        ),
        data,
      );
      await _settings.setMeta(SettingsRepository.lastAutoBackupHash, hash);
      await _settings.setMetaTime(
        SettingsRepository.lastAutoBackupAt,
        clock.now(),
      );
      await _settings.setMeta(SettingsRepository.lastAutoBackupError, null);
      await _prune(location.automatic, autoBackupsKept);
      return file;
    } catch (e) {
      await _settings.setMeta(SettingsRepository.lastAutoBackupError, '$e');
      rethrow;
    }
  }

  Future<void> _prune(Directory dir, int keep) async {
    final files =
        [
          for (final f in await dir.list().toList())
            if (f is File && f.path.endsWith('.json')) f,
        ]..sort(
          (a, b) => b.path.compareTo(a.path),
        ); // names sort by time, newest first
    for (final old in files.skip(keep)) {
      await old.delete();
    }
  }

  // ── Reminder ─────────────────────────────────────────────

  /// True when there has been no manual export for [exportReminderDays] days
  /// and the reminder isn't snoozed.
  Future<bool> exportReminderDue() async {
    final now = clock.now();
    final snoozed = await _settings.metaTime(
      SettingsRepository.exportReminderSnoozedUntil,
    );
    if (snoozed != null && now.isBefore(snoozed)) return false;
    final last =
        await _settings.metaTime(SettingsRepository.lastManualExportAt) ??
        await _settings.metaTime(SettingsRepository.firstLaunchAt);
    if (last == null) return false;
    return now.difference(last) >= Duration(days: exportReminderDays);
  }

  /// "Remind me tomorrow": quiet until the start of tomorrow.
  Future<void> snoozeReminder() => _settings.setMetaTime(
    SettingsRepository.exportReminderSnoozedUntil,
    Day.of(clock.now()).addDays(1).startLocal,
  );

  // ── Import ───────────────────────────────────────────────

  /// Validates [file] and shows what it holds. Writes nothing.
  Future<ImportPreview> preview(File file) async {
    final String text;
    try {
      text = await file.readAsString();
    } on FileSystemException catch (e) {
      throw BackupRejected(
        'The file couldn\'t be read: ${e.osError?.message ?? e.message}.',
      );
    } on FormatException {
      throw const BackupRejected(
        'The file isn\'t text, so it can\'t be a backup.',
      );
    }
    return readBackup(text);
  }

  /// Validates a file picked from Files, given as bytes. Writes nothing.
  ImportPreview previewBytes(List<int> bytes) {
    final String text;
    try {
      text = utf8.decode(bytes);
    } on FormatException {
      throw const BackupRejected(
        'The file isn\'t text, so it can\'t be a backup.',
      );
    }
    return readBackup(text);
  }

  /// Takes a snapshot of the database, then writes [preview]'s records.
  Future<ImportResult> import(ImportPreview preview, ImportMode mode) async {
    final location = await _folders.location();
    final snapshot = await _write(
      File(
        p.join(
          location.beforeImport.path,
          'diet-and-exercise-snapshot-${_stamp(clock.now())}.json',
        ),
      ),
      await readAll(),
    );
    await _settings.setMeta(
      SettingsRepository.lastImportSnapshot,
      snapshot.path,
    );
    final counts = mode == ImportMode.replace
        ? await _replaceAll(preview.data)
        : await _merge(preview.data);
    return ImportResult(
      added: counts.added,
      updated: counts.updated,
      same: counts.same,
      kept: counts.kept,
      snapshot: snapshot,
    );
  }

  /// The snapshot taken before the last import, if it still exists.
  Future<File?> lastImportSnapshot() async {
    final path = await _settings.meta(SettingsRepository.lastImportSnapshot);
    if (path == null) return null;
    final file = File(path);
    return await file.exists() ? file : null;
  }

  /// Puts the database back as it was before the last import.
  Future<void> undoLastImport() async {
    final file = await lastImportSnapshot();
    if (file == null) throw const BackupRejected('There is no import to undo.');
    final preview = await this.preview(file);
    await _replaceAll(preview.data);
    await _settings.setMeta(SettingsRepository.lastImportSnapshot, null);
  }

  Future<_Counts> _replaceAll(BackupData d) => _db.transaction(() async {
    await _db.delete(_db.exerciseLogs).go();
    await _db.delete(_db.sessionLogs).go();
    await _db.delete(_db.dayLogs).go();
    await _db.delete(_db.foodEntries).go();
    await _db.delete(_db.foodItems).go();
    await _db.delete(_db.missedSessions).go();
    await _db.delete(_db.settings).go();
    await _db.batch((b) {
      b.insertAll(_db.dayLogs, d.dayLogs);
      b.insertAll(_db.sessionLogs, d.sessionLogs);
      b.insertAll(_db.exerciseLogs, d.exerciseLogs);
      b.insertAll(_db.foodItems, d.foodItems);
      b.insertAll(_db.foodEntries, d.foodEntries);
      b.insertAll(_db.missedSessions, d.missedSessions);
      b.insertAll(_db.settings, d.settings);
    });
    return (added: d.totalRecords, updated: 0, same: 0, kept: 0);
  });

  /// Keeps both sides. Where the same record is in both (same date, id or
  /// key), the one with the later `updatedAt` wins; a session wins or loses
  /// together with its exercises.
  Future<_Counts> _merge(BackupData d) => _db.transaction(() async {
    var added = 0, updated = 0, same = 0, kept = 0;

    Future<void> upsert<T extends Table, R extends Insertable<dynamic>>(
      TableInfo<T, dynamic> table,
      R row,
      DateTime incoming,
      DateTime? existing,
    ) async {
      if (existing == null) {
        await _db.into(table).insert(row);
        added++;
      } else if (incoming.isAfter(existing)) {
        await _db.into(table).insertOnConflictUpdate(row);
        updated++;
      } else if (incoming.isAtSameMomentAs(existing)) {
        same++;
      } else {
        kept++;
      }
    }

    final days = {
      for (final r in await _db.select(_db.dayLogs).get()) r.date: r.updatedAt,
    };
    for (final r in d.dayLogs) {
      await upsert(_db.dayLogs, r, r.updatedAt, days[r.date]);
    }

    final sessionsByDate = {
      for (final r in await _db.select(_db.sessionLogs).get()) r.date: r,
    };
    for (final s in d.sessionLogs) {
      final existing = sessionsByDate[s.date];
      final children = [
        for (final e in d.exerciseLogs)
          if (e.sessionLogId == s.id) e,
      ];
      if (existing != null && !s.updatedAt.isAfter(existing.updatedAt)) {
        if (s.updatedAt.isAtSameMomentAs(existing.updatedAt)) {
          same += 1 + children.length;
        } else {
          kept += 1 + children.length;
        }
        continue;
      }
      if (existing != null) {
        await (_db.delete(
          _db.sessionLogs,
        )..where((t) => t.id.equals(existing.id))).go();
        updated += 1 + children.length;
      } else {
        added += 1 + children.length;
      }
      await _db.into(_db.sessionLogs).insertOnConflictUpdate(s);
      for (final e in children) {
        await _db.into(_db.exerciseLogs).insertOnConflictUpdate(e);
      }
    }

    final items = {
      for (final r in await _db.select(_db.foodItems).get()) r.id: r.updatedAt,
    };
    for (final r in d.foodItems) {
      await upsert(_db.foodItems, r, r.updatedAt, items[r.id]);
    }

    final entries = {
      for (final r in await _db.select(_db.foodEntries).get())
        r.id: r.updatedAt,
    };
    for (final r in d.foodEntries) {
      await upsert(_db.foodEntries, r, r.updatedAt, entries[r.id]);
    }

    final missed = {
      for (final r in await _db.select(_db.missedSessions).get())
        r.date: r.updatedAt,
    };
    for (final r in d.missedSessions) {
      await upsert(_db.missedSessions, r, r.updatedAt, missed[r.date]);
    }

    final settings = {
      for (final r in await _db.select(_db.settings).get()) r.key: r.updatedAt,
    };
    for (final r in d.settings) {
      await upsert(_db.settings, r, r.updatedAt, settings[r.key]);
    }

    return (added: added, updated: updated, same: same, kept: kept);
  });

  // ── Listing ──────────────────────────────────────────────

  /// Backups in the backup folder, newest first.
  Future<List<BackupFile>> list() async {
    final location = await _folders.location();
    final found = <BackupFile>[];
    Future<void> scan(Directory dir, String kind) async {
      if (!await dir.exists()) return;
      for (final entity in await dir.list().toList()) {
        if (entity is File && entity.path.endsWith('.json')) {
          found.add(
            BackupFile(
              file: entity,
              kind: kind,
              modified: (await entity.stat()).modified,
              label: location.describe(entity.path),
            ),
          );
        }
      }
    }

    await scan(location.root, 'Manual');
    await scan(location.automatic, 'Automatic');
    await scan(location.beforeImport, 'Before import');
    for (final entity in await location.root.list().toList()) {
      if (entity is Directory &&
          p.basename(entity.path).startsWith('diet-and-exercise-everything-')) {
        await scan(entity, 'Everything');
      }
    }
    found.sort((a, b) => b.modified.compareTo(a.modified));
    return found;
  }
}
