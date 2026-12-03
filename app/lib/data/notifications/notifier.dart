import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../logic/reminders.dart';

/// Shows reminders: scheduled on the phone itself, so no server is involved
/// and they arrive with the phone offline.
abstract interface class Notifier {
  /// Whether iOS lets this app show notifications.
  Future<bool> permitted();

  /// Shows the iOS permission sheet the first time; afterwards returns the
  /// answer given then (or changed since in iOS Settings).
  Future<bool> requestPermission();

  /// Replaces every pending reminder with [reminders].
  Future<void> replaceAll(List<PlannedReminder> reminders);

  /// The app's page in iOS Settings, where notifications are turned back on.
  Future<void> openSettings();
}

/// For tests and anywhere notifications aren't wanted.
class NoNotifier implements Notifier {
  const NoNotifier();

  @override
  Future<bool> permitted() async => false;

  @override
  Future<bool> requestPermission() async => false;

  @override
  Future<void> replaceAll(List<PlannedReminder> reminders) async {}

  @override
  Future<void> openSettings() async {}
}

/// iOS local notifications through flutter_local_notifications.
class LocalNotifier implements Notifier {
  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _ready;

  IOSFlutterLocalNotificationsPlugin? get _ios => _plugin
      .resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin
      >();

  Future<void> _init() => _ready ??= () async {
    tz_data.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        // Asked for when a reminder is first switched on, not at launch.
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestSoundPermission: false,
          requestBadgePermission: false,
        ),
      ),
    );
  }();

  /// Follows the phone's time zone, which can change between plans.
  Future<void> _useLocalZone() async {
    try {
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
    } catch (_) {
      // Keep the last zone that worked (UTC at first).
    }
  }

  @override
  Future<bool> permitted() async {
    await _init();
    return (await _ios?.checkPermissions())?.isEnabled ?? false;
  }

  @override
  Future<bool> requestPermission() async {
    await _init();
    return await _ios?.requestPermissions(alert: true, sound: true) ?? false;
  }

  @override
  Future<void> replaceAll(List<PlannedReminder> reminders) async {
    await _init();
    await _useLocalZone();
    await _plugin.cancelAll();
    for (final r in reminders) {
      await _plugin.zonedSchedule(
        id: r.id,
        scheduledDate: tz.TZDateTime.from(r.at, tz.local),
        title: r.title,
        body: r.body,
        notificationDetails: NotificationDetails(
          iOS: DarwinNotificationDetails(threadIdentifier: r.kind.name),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }

  @override
  Future<void> openSettings() async {
    await _init();
    await _plugin.openAppNotificationSettings();
  }
}
