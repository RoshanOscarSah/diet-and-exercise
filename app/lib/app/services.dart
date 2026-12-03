import 'package:flutter/foundation.dart';

import '../content/plan.dart';
import '../content/targets.dart';
import '../core/clock.dart';
import '../data/database.dart';
import '../data/repositories/backup_repository.dart';
import '../data/repositories/food_repository.dart';
import '../data/repositories/health_repository.dart';
import '../data/repositories/log_repository.dart';
import '../data/repositories/photo_repository.dart';
import '../data/repositories/reminder_repository.dart';
import '../data/repositories/settings_repository.dart';

/// The repositories and content the cubits are built from.
class Services {
  Services({
    required this.db,
    required this.plan,
    required this.targets,
    required this.logs,
    required this.foods,
    required this.settings,
    required this.backups,
    required this.photos,
    required this.health,
    required this.reminders,
    this.clock = const Clock(),
  });

  final AppDatabase db;
  final Plan plan;
  final Targets targets;
  final LogRepository logs;
  final FoodRepository foods;
  final SettingsRepository settings;
  final BackupRepository backups;
  final PhotoRepository photos;
  final HealthRepository health;
  final ReminderRepository reminders;
  final Clock clock;

  /// Bumped when the data changes underneath the screens, as after an import,
  /// so open screens reload.
  final ValueNotifier<int> revision = ValueNotifier(0);

  void dataReplaced() => revision.value++;
}
