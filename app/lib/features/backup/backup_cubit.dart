import 'dart:io';

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path/path.dart' as p;

import '../../backup/backup_folders.dart';
import '../../backup/backup_format.dart';
import '../../core/safe_emit.dart';
import '../../data/repositories/backup_repository.dart';
import '../../data/repositories/settings_repository.dart';

/// What the Backup screen shows whatever else is happening.
class BackupInfo {
  const BackupInfo({
    required this.location,
    required this.lastManual,
    required this.lastAuto,
    required this.autoError,
    required this.files,
    required this.canUndo,
  });

  final BackupLocation location;
  final DateTime? lastManual;
  final DateTime? lastAuto;
  final String? autoError;
  final List<BackupFile> files;
  final bool canUndo;
}

sealed class BackupState {
  const BackupState();
}

class BackupLoading extends BackupState {
  const BackupLoading();
}

/// Nothing in progress. [notice] reports the last thing done.
class BackupIdle extends BackupState {
  const BackupIdle(this.info, {this.notice});

  final BackupInfo info;
  final String? notice;
}

class BackupWorking extends BackupState {
  const BackupWorking(this.info, this.what);

  final BackupInfo info;
  final String what;
}

/// A valid file was read; nothing has been written yet.
class BackupPreviewing extends BackupState {
  const BackupPreviewing(this.info, this.preview, this.fileName);

  final BackupInfo info;
  final ImportPreview preview;
  final String fileName;
}

/// Something failed. Always shown; never silent.
class BackupError extends BackupState {
  const BackupError(this.info, this.message);

  final BackupInfo? info;
  final String message;
}

/// A picked file: its name and bytes. Null when the picker was cancelled.
typedef PickedFile = ({String name, List<int> bytes});

class BackupCubit extends Cubit<BackupState> with SafeEmit<BackupState> {
  BackupCubit({
    required this._backups,
    required this._settings,
    required this._pickFile,
    required this._onDataReplaced,
  }) : super(const BackupLoading());

  final BackupRepository _backups;
  final SettingsRepository _settings;
  final Future<PickedFile?> Function() _pickFile;
  final Future<void> Function() _onDataReplaced;

  BackupInfo? get _info => switch (state) {
    BackupIdle(:final info) ||
    BackupWorking(:final info) ||
    BackupPreviewing(:final info) => info,
    BackupError(:final info) => info,
    BackupLoading() => null,
  };

  Future<BackupInfo> _readInfo() async => BackupInfo(
    location: await _backups.location(),
    lastManual: await _settings.metaTime(SettingsRepository.lastManualExportAt),
    lastAuto: await _settings.metaTime(SettingsRepository.lastAutoBackupAt),
    autoError: await _settings.meta(SettingsRepository.lastAutoBackupError),
    files: await _backups.list(),
    canUndo: await _backups.lastImportSnapshot() != null,
  );

  Future<void> load({String? notice}) async {
    try {
      safeEmit(BackupIdle(await _readInfo(), notice: notice));
    } catch (e) {
      safeEmit(BackupError(_info, 'The backup folder couldn\'t be read: $e'));
    }
  }

  Future<void> _work(String what, Future<String> Function() action) async {
    final info = _info;
    if (info != null) safeEmit(BackupWorking(info, what));
    try {
      final notice = await action();
      await load(notice: notice);
    } on BackupRejected catch (e) {
      safeEmit(BackupError(await _safeInfo(), e.reason));
    } catch (e) {
      safeEmit(BackupError(await _safeInfo(), '$what failed: $e'));
    }
  }

  Future<BackupInfo?> _safeInfo() async {
    try {
      return await _readInfo();
    } catch (_) {
      return _info;
    }
  }

  Future<void> exportJson() => _work('Export', () async {
    final file = await _backups.exportJson();
    final location = await _backups.location();
    return 'Saved to ${location.describe(file.path)}.';
  });

  Future<void> exportEverything() => _work('Export', () async {
    final folder = await _backups.exportEverything();
    final location = await _backups.location();
    return 'Saved the folder ${location.describe(folder.path)}, with the '
        'JSON backup and the progress photos.';
  });

  /// Opens Files, then validates the chosen file and shows what it holds.
  Future<void> pickAndPreview() async {
    final info = _info;
    final PickedFile? picked;
    try {
      picked = await _pickFile();
    } catch (e) {
      safeEmit(BackupError(info, 'Files couldn\'t open: $e'));
      return;
    }
    if (picked == null) return;
    try {
      final preview = _backups.previewBytes(picked.bytes);
      if (info != null) safeEmit(BackupPreviewing(info, preview, picked.name));
    } on BackupRejected catch (e) {
      safeEmit(BackupError(info, '${picked.name}: ${e.reason}'));
    }
  }

  /// Validates one of the listed backups and shows what it holds.
  Future<void> previewFile(File file) async {
    final info = _info;
    try {
      final preview = await _backups.preview(file);
      if (info != null) {
        safeEmit(BackupPreviewing(info, preview, p.basename(file.path)));
      }
    } on BackupRejected catch (e) {
      safeEmit(BackupError(info, '${p.basename(file.path)}: ${e.reason}'));
    }
  }

  void cancelPreview() {
    final info = _info;
    if (info != null) safeEmit(BackupIdle(info));
  }

  Future<void> import(ImportMode mode) async {
    final s = state;
    if (s is! BackupPreviewing) return;
    await _work('Import', () async {
      final result = await _backups.import(s.preview, mode);
      await _onDataReplaced();
      return switch (mode) {
        ImportMode.replace =>
          'Replaced everything with ${s.fileName}. ${result.added} records written.',
        ImportMode.merge => mergeSummary(s.fileName, result),
      };
    });
  }

  Future<void> undoLastImport() => _work('Undo', () async {
    await _backups.undoLastImport();
    await _onDataReplaced();
    return 'Back to how it was before the last import.';
  });
}

/// The notice after a merge. Records the file has exactly as they are here
/// are "already up to date"; only records changed here since the file was
/// made are "kept because the copy here was newer".
@visibleForTesting
String mergeSummary(String fileName, ImportResult r) {
  final parts = [
    '${r.added} added',
    '${r.updated} updated',
    if (r.same > 0) '${r.same} already up to date',
    if (r.kept > 0) '${r.kept} kept because the copy here was newer',
  ];
  return 'Merged $fileName: ${parts.join(', ')}.';
}
