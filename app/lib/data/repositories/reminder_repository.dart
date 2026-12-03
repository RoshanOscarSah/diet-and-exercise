import 'package:drift/drift.dart';

import '../../content/plan.dart';
import '../../core/clock.dart';
import '../../core/day.dart';
import '../../logic/reminders.dart';
import '../database.dart';
import '../notifications/notifier.dart';
import 'log_repository.dart';
import 'photo_repository.dart';
import 'settings_repository.dart';

/// Keeps the phone's scheduled reminders in step with the log and the
/// reminder settings.
class ReminderRepository {
  ReminderRepository({
    required this._db,
    required this._settings,
    required this._logs,
    required this._photos,
    required this._plan,
    required this._photoEveryDays,
    required this.notifier,
    this.clock = const Clock(),
  });

  final AppDatabase _db;
  final SettingsRepository _settings;
  final LogRepository _logs;
  final PhotoRepository _photos;
  final Plan _plan;
  final int _photoEveryDays;
  final Notifier notifier;
  final Clock clock;

  Future<void> _last = Future.value();

  Future<ReminderPrefs> prefs() async => ReminderPrefs.fromJson(
    await _settings.meta(SettingsRepository.reminders),
  );

  Future<void> savePrefs(ReminderPrefs prefs) =>
      _settings.setMeta(SettingsRepository.reminders, prefs.toJson());

  Future<bool> permitted() => notifier.permitted();

  /// Shows the iOS permission sheet if it hasn't been shown yet and a
  /// reminder is on. Returns whether notifications are allowed.
  Future<bool> askOnce() async {
    if (await _settings.meta(SettingsRepository.remindersAsked) != null) {
      return notifier.permitted();
    }
    if (!(await prefs()).anyOn) return false;
    final allowed = await notifier.requestPermission();
    await _settings.setMeta(SettingsRepository.remindersAsked, 'true');
    return allowed;
  }

  /// Re-plans every reminder from now on and hands them to the phone. Calls
  /// run one after another, so the last one's plan wins. Returns the plan.
  Future<List<PlannedReminder>> sync() {
    final run = _last.then((_) => _sync());
    _last = run.then((_) {}, onError: (_) {});
    return run;
  }

  /// [sync] for lifecycle hooks: a failure must never get in the way.
  Future<void> syncQuietly() async {
    try {
      await sync();
    } catch (_) {}
  }

  Future<List<PlannedReminder>> _sync() async {
    final profile = await _settings.profile();
    final planned = profile == null
        ? const <PlannedReminder>[]
        : planReminders(await prefs(), await _inputs(profile.startDate));
    if (planned.isNotEmpty && !await notifier.permitted()) {
      return const [];
    }
    await notifier.replaceAll(planned);
    return planned;
  }

  Future<ReminderInputs> _inputs(Day startDate) async {
    final now = clock.now();
    final today = Day.of(now);
    final snapshot = await _logs.snapshot(today);
    final sets = await _photos.setDays();
    return ReminderInputs(
      now: now,
      plan: _plan,
      startDate: startDate,
      todaySessionId: snapshot.session?.sessionId,
      todaySessionLogged: snapshot.hasSessionEntry,
      todayHasFood: snapshot.hasFood,
      latestPhotoSet: sets.lastOrNull,
      photoEveryDays: _photoEveryDays,
      photosSnoozedUntil: Day.tryParse(
        await _settings.meta(SettingsRepository.photosSnoozedUntil),
      ),
      lastWaistDay: await _lastWaistDay(today),
    );
  }

  Future<Day?> _lastWaistDay(Day today) async {
    final row =
        await (_db.select(_db.dayLogs)
              ..where(
                (t) =>
                    t.waistCm.isNotNull() &
                    t.date.isSmallerOrEqualValue(today.key),
              )
              ..orderBy([(t) => OrderingTerm.desc(t.date)])
              ..limit(1))
            .getSingleOrNull();
    return Day.tryParse(row?.date);
  }
}
