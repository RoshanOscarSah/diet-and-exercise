import 'package:diet_exercise/core/day.dart';
import 'package:diet_exercise/data/health/health_source.dart';
import 'package:diet_exercise/data/notifications/notifier.dart';
import 'package:diet_exercise/logic/health_day.dart';
import 'package:diet_exercise/logic/reminders.dart';

/// Apple Health, answering with [next].
class FakeHealth implements HealthSource {
  HealthDay next = const HealthDay();
  bool asked = false;
  bool fail = false;

  @override
  Future<void> requestAccess() async => asked = true;

  @override
  Future<HealthDay> read(Day day) async {
    if (fail) throw StateError('Health unavailable');
    return next;
  }
}

/// Records what would reach iOS.
class FakeNotifier implements Notifier {
  bool allowed = true;
  int asked = 0;
  int openedSettings = 0;
  List<PlannedReminder>? scheduled;

  @override
  Future<bool> permitted() async => allowed;

  @override
  Future<bool> requestPermission() async {
    asked++;
    return allowed;
  }

  @override
  Future<void> replaceAll(List<PlannedReminder> reminders) async =>
      scheduled = reminders;

  @override
  Future<void> openSettings() async => openedSettings++;
}
