import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;

import '../../core/day.dart';

/// The three progress-photo angles. Their names are in the file names: never
/// rename one.
enum Pose { front, side, back }

extension PoseLabel on Pose {
  String get label => switch (this) {
    Pose.front => 'Front',
    Pose.side => 'Side',
    Pose.back => 'Back',
  };
}

/// One progress photo on disk.
class ProgressPhoto {
  const ProgressPhoto({
    required this.day,
    required this.pose,
    required this.file,
  });

  final Day day;
  final Pose pose;
  final File file;
}

/// Progress photos: front, side and back, one of each per day.
///
/// They are files, not database rows, named `YYYY-MM-DD_pose.jpg` in the
/// app's private Application Support folder. They are never uploaded, never
/// in the JSON backup or the clipboard export, and excluded from the phone's
/// iCloud backup. Only "Export everything" copies them, into a folder the
/// person chooses to keep.
class PhotoRepository {
  PhotoRepository(this._directory, {Future<void> Function(String)? exclude})
    : _exclude = exclude ?? _excludeFromBackup;

  final Future<Directory> Function() _directory;
  final Future<void> Function(String path) _exclude;

  static const _channel = MethodChannel('diet_exercise/backup_folders');
  static final _name = RegExp(r'^(\d{4}-\d{2}-\d{2})_(front|side|back)\.jpg$');

  Future<Directory> folder() async {
    final dir = await _directory();
    if (!dir.existsSync()) {
      await dir.create(recursive: true);
      await _exclude(dir.path);
    }
    return dir;
  }

  /// Every photo, oldest day first.
  Future<List<ProgressPhoto>> all() async {
    final dir = await folder();
    final photos = <ProgressPhoto>[];
    await for (final entity in dir.list()) {
      if (entity is! File) continue;
      final match = _name.firstMatch(p.basename(entity.path));
      if (match == null) continue;
      photos.add(
        ProgressPhoto(
          day: Day.parse(match.group(1)!),
          pose: Pose.values.byName(match.group(2)!),
          file: entity,
        ),
      );
    }
    photos.sort((a, b) {
      final c = a.day.compareTo(b.day);
      return c != 0 ? c : a.pose.index.compareTo(b.pose.index);
    });
    return photos;
  }

  /// Days with at least one photo, oldest first.
  Future<List<Day>> setDays() async =>
      {for (final photo in await all()) photo.day}.toList()..sort();

  /// Copies [source] in as [day]'s [pose] photo, replacing an earlier one.
  Future<ProgressPhoto> save(Day day, Pose pose, File source) async {
    final dir = await folder();
    final target = File(p.join(dir.path, '${day.key}_${pose.name}.jpg'));
    await source.copy(target.path);
    return ProgressPhoto(day: day, pose: pose, file: target);
  }

  Future<void> delete(ProgressPhoto photo) async {
    if (photo.file.existsSync()) await photo.file.delete();
  }

  /// Copies every photo into [target], for "Export everything".
  Future<int> copyAllTo(Directory target) async {
    await target.create(recursive: true);
    var n = 0;
    for (final photo in await all()) {
      await photo.file.copy(p.join(target.path, p.basename(photo.file.path)));
      n++;
    }
    return n;
  }

  static Future<void> _excludeFromBackup(String path) async {
    try {
      await _channel.invokeMethod<bool>('excludeFromBackup', path);
    } on PlatformException {
      // Not fatal: the photos still work, they may just be in a device backup.
    } on MissingPluginException {
      // Tests and platforms without the channel.
    }
  }
}
