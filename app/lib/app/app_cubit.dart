import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/day.dart';
import '../core/safe_emit.dart';
import '../data/database.dart';
import '../data/repositories/settings_repository.dart';
import '../logic/profile.dart';
import '../logic/progress.dart';
import '../logic/sessions_history.dart';
import 'services.dart';

sealed class AppState {
  const AppState();
}

class AppStarting extends AppState {
  const AppStarting();
}

/// First launch: height, age and the starting point are needed.
class AppNeedsProfile extends AppState {
  const AppNeedsProfile({required this.defaultStart});

  final Day defaultStart;
}

class AppReady extends AppState {
  const AppReady({
    required this.profile,
    required this.missedDays,
    required this.exportReminderDue,
    this.photosDue = false,
  });

  final Profile profile;

  /// Scheduled sessions with no entry, oldest first, to ask about once each.
  final List<Day> missedDays;
  final bool exportReminderDue;

  /// Progress photos are a month old (or were never taken): ask once.
  final bool photosDue;

  AppReady copyWith({
    Profile? profile,
    List<Day>? missedDays,
    bool? exportReminderDue,
    bool? photosDue,
  }) => AppReady(
    profile: profile ?? this.profile,
    missedDays: missedDays ?? this.missedDays,
    exportReminderDue: exportReminderDue ?? this.exportReminderDue,
    photosDue: photosDue ?? this.photosDue,
  );
}

class AppFailed extends AppState {
  const AppFailed(this.message);

  final String message;
}

/// Launch: profile check, the silent automatic backup, and the questions to
/// ask once (missed sessions, overdue export).
class AppCubit extends Cubit<AppState> with SafeEmit<AppState> {
  AppCubit(this._services) : super(const AppStarting());

  final Services _services;

  Future<void> start() async {
    try {
      final settings = _services.settings;
      await settings.ensureFirstLaunch();
      final profile = await settings.profile();
      if (profile == null) {
        safeEmit(AppNeedsProfile(defaultStart: _services.plan.startDate));
        return;
      }
      await _backupQuietly();
      safeEmit(await _ready(profile));
    } catch (e) {
      safeEmit(AppFailed('The logbook couldn\'t open: $e'));
    }
  }

  /// An automatic backup failure must not stop the check-in; the Backup
  /// screen shows the error.
  Future<void> _backupQuietly() async {
    try {
      await _services.backups.autoBackupIfChanged();
    } catch (_) {}
  }

  Future<AppReady> _ready(Profile profile) async {
    await _repairCountedRoundsOnce();
    await _addNewChipsQuietly();
    unawaited(_remindersQuietly());
    return AppReady(
      profile: profile,
      missedDays: await _missedDays(profile),
      exportReminderDue: await _services.backups.exportReminderDue(),
      photosDue: await _photosDue(),
    );
  }

  /// Once per install: fills the counted rounds of circuits logged before
  /// the "count = done" rule. Never in the way of opening the app.
  Future<void> _repairCountedRoundsOnce() async {
    const key = SettingsRepository.countedRoundsRepaired;
    try {
      if (await _services.settings.meta(key) != null) return;
      await _services.logs.repairCountedRounds(_services.plan);
      await _services.settings.setMetaTime(key, _services.clock.now());
    } catch (_) {}
  }

  /// Chips added to the starting set in an update reach this install. Never
  /// in the way of opening the app.
  Future<void> _addNewChipsQuietly() async {
    try {
      await _services.foods.seedMissing();
    } catch (_) {}
  }

  /// Asks for notification permission once, then plans the reminders. Never
  /// in the way of opening the app.
  Future<void> _remindersQuietly() async {
    try {
      await _services.reminders.askOnce();
    } catch (_) {}
    await _services.reminders.syncQuietly();
  }

  Future<bool> _photosDue() async {
    try {
      final days = await _services.photos.setDays();
      final snoozed = Day.tryParse(
        await _services.settings.meta(SettingsRepository.photosSnoozedUntil),
      );
      return photosDue(
        latestSet: days.lastOrNull,
        today: Day.of(_services.clock.now()),
        everyDays: _services.targets.photoEveryDays,
        snoozedUntil: snoozed,
      );
    } catch (_) {
      return false;
    }
  }

  /// "Remind me tomorrow" on the photo prompt.
  Future<void> snoozePhotos() async {
    final tomorrow = Day.of(_services.clock.now()).addDays(1);
    await _services.settings.setMeta(
      SettingsRepository.photosSnoozedUntil,
      tomorrow.key,
    );
    _clearPhotos();
    unawaited(_services.reminders.syncQuietly());
  }

  void photosHandled() => _clearPhotos();

  void _clearPhotos() {
    final s = state;
    if (s is AppReady) safeEmit(s.copyWith(photosDue: false));
  }

  Future<List<Day>> _missedDays(Profile profile) async {
    final today = Day.of(_services.clock.now());
    final firstLaunch = await _services.settings.metaTime(
      SettingsRepository.firstLaunchAt,
    );
    var from = profile.startDate;
    if (firstLaunch != null && Day.of(firstLaunch).isAfter(from)) {
      from = Day.of(firstLaunch);
    }
    final until = today.addDays(-1);
    if (until.isBefore(from)) return const [];
    return unansweredMissedDays(
      from: from,
      until: until,
      isScheduled: (d) => _services.plan.sessionIdFor(d) != null,
      logged: await _services.logs.daysWithSessionEntry(from, until),
      asked: await _services.logs.missedAskedDays(),
    );
  }

  Future<void> completeOnboarding({
    required Profile profile,
    double? startWeightKg,
    double? startWaistCm,
  }) async {
    await _services.settings.saveProfile(profile);
    await _services.foods.seedMissing();
    if (startWeightKg != null || startWaistCm != null) {
      await _services.logs.updateDay(
        profile.startDate,
        DayLogsCompanion(
          weightKg: startWeightKg == null
              ? const Value.absent()
              : Value(startWeightKg),
          waistCm: startWaistCm == null
              ? const Value.absent()
              : Value(startWaistCm),
        ),
      );
    }
    await _backupQuietly();
    safeEmit(await _ready(profile));
  }

  Future<void> updateProfile(Profile profile) async {
    await _services.settings.saveProfile(profile);
    final s = state;
    if (s is AppReady) safeEmit(s.copyWith(profile: profile));
  }

  /// Records the answer (or the dismissal) for a missed session, so it is
  /// asked only once.
  Future<void> answerMissed(
    Day day, {
    MissedKind? kind,
    MissedReason? reason,
    String? note,
  }) async {
    final sessionId = _services.plan.sessionIdFor(day);
    if (sessionId != null) {
      await _services.logs.answerMissed(
        day: day,
        sessionId: sessionId,
        kind: kind,
        reason: reason,
        note: note,
      );
    }
    final s = state;
    if (s is AppReady) {
      safeEmit(
        s.copyWith(
          missedDays: [
            for (final d in s.missedDays)
              if (d != day) d,
          ],
        ),
      );
    }
  }

  Future<void> snoozeExportReminder() async {
    await _services.backups.snoozeReminder();
    _clearReminder();
  }

  void exportReminderHandled() => _clearReminder();

  void _clearReminder() {
    final s = state;
    if (s is AppReady) safeEmit(s.copyWith(exportReminderDue: false));
  }

  /// After an import the profile may have changed.
  Future<void> reload() async {
    final profile = await _services.settings.profile();
    if (profile == null) {
      safeEmit(AppNeedsProfile(defaultStart: _services.plan.startDate));
    } else {
      safeEmit(await _ready(profile));
    }
  }
}
