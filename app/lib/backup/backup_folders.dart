import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Where backups are written.
class BackupLocation {
  const BackupLocation(this.root, {required this.inICloud});

  /// The folder the person sees in the Files app.
  final Directory root;

  /// True for iCloud Drive › Diet & Exercise, which survives a reinstall or a
  /// lost phone. False for Files › On My iPhone › Diet & Exercise, which is
  /// deleted with the app.
  final bool inICloud;

  Directory get automatic => Directory(p.join(root.path, 'Automatic'));
  Directory get beforeImport => Directory(p.join(root.path, 'Before import'));

  /// How a file in here reads in the Files app:
  /// "iCloud Drive › Diet & Exercise › Automatic › file.json".
  String describe(String path) {
    final relative = p.split(p.relative(path, from: root.path));
    final base = inICloud
        ? ['iCloud Drive', 'Diet & Exercise']
        : ['On My iPhone', 'Diet & Exercise'];
    return [...base, ...relative].join(' › ');
  }
}

/// Finds the backup folder: iCloud Drive when the phone allows it, otherwise
/// the app's Documents folder.
class BackupFolders {
  BackupFolders({Future<BackupLocation> Function()? locate})
    : _locate = locate ?? _platformLocation;

  final Future<BackupLocation> Function() _locate;

  static const _channel = MethodChannel('diet_exercise/backup_folders');

  Future<BackupLocation> location() async {
    final location = await _locate();
    await location.root.create(recursive: true);
    return location;
  }

  static Future<BackupLocation> _platformLocation() async {
    String? iCloud;
    try {
      iCloud = await _channel.invokeMethod<String>('iCloudDocumentsPath');
    } on PlatformException {
      iCloud = null;
    } on MissingPluginException {
      iCloud = null;
    }
    if (iCloud != null) {
      return BackupLocation(Directory(iCloud), inICloud: true);
    }
    final docs = await getApplicationDocumentsDirectory();
    return BackupLocation(docs, inICloud: false);
  }
}
