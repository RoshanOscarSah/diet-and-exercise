import 'package:health/health.dart';

import '../../core/day.dart';
import '../../logic/health_day.dart';

/// Read-only access to Apple Health. The app never writes to Health.
abstract interface class HealthSource {
  /// Shows the Health permission sheet (only the first time). Health never
  /// tells an app whether reading was allowed: a refusal just reads as no
  /// data, and the app carries on without it.
  Future<void> requestAccess();

  /// What Health has for [day].
  Future<HealthDay> read(Day day);
}

/// For tests and for platforms without Health.
class NoHealth implements HealthSource {
  const NoHealth();

  @override
  Future<void> requestAccess() async {}

  @override
  Future<HealthDay> read(Day day) async => const HealthDay();
}

class AppleHealth implements HealthSource {
  AppleHealth();

  final Health _health = Health();
  bool _configured = false;

  static const _asleep = [
    HealthDataType.SLEEP_ASLEEP,
    HealthDataType.SLEEP_LIGHT,
    HealthDataType.SLEEP_DEEP,
    HealthDataType.SLEEP_REM,
  ];

  static const types = [
    HealthDataType.STEPS,
    HealthDataType.ACTIVE_ENERGY_BURNED,
    HealthDataType.EXERCISE_TIME,
    HealthDataType.WEIGHT,
    ..._asleep,
  ];

  Future<void> _configure() async {
    if (_configured) return;
    await _health.configure();
    _configured = true;
  }

  @override
  Future<void> requestAccess() async {
    await _configure();
    await _health.requestAuthorization(
      types,
      permissions: [for (final _ in types) HealthDataAccess.READ],
    );
  }

  @override
  Future<HealthDay> read(Day day) async {
    await _configure();
    final start = day.startLocal;
    final end = day.addDays(1).startLocal;

    // Each read stands alone: one failing type mustn't lose the others.
    Future<T?> quietly<T>(Future<T?> Function() read) async {
      try {
        return await read();
      } catch (_) {
        return null;
      }
    }

    // Sums use HealthKit's statistics, which count overlapping Watch and
    // iPhone samples once.
    Future<int?> total(HealthDataType type) => quietly(() async {
      final points = await _health.getHealthIntervalDataFromTypes(
        startDate: start,
        endDate: end,
        types: [type],
        interval: 86400,
      );
      if (points.isEmpty) return null;
      var sum = 0.0;
      for (final p in points) {
        final v = p.value;
        if (v is NumericHealthValue) sum += v.numericValue;
      }
      return sum.round();
    });

    final steps = await quietly(() async {
      final n = await _health.getTotalStepsInInterval(start, end);
      return n > 0 ? n : null;
    });
    final move = await total(HealthDataType.ACTIVE_ENERGY_BURNED);
    final exercise = await total(HealthDataType.EXERCISE_TIME);

    final weight = await quietly(() async {
      final points = await _health.getHealthDataFromTypes(
        types: const [HealthDataType.WEIGHT],
        startTime: start,
        endTime: end,
      );
      return morningWeight([
        for (final p in points)
          if (p.value case NumericHealthValue(:final numericValue))
            (p.dateFrom, numericValue.toDouble()),
      ]);
    });

    final sleep = await quietly(() async {
      final (from, to) = nightWindow(day);
      final points = await _health.getHealthDataFromTypes(
        types: _asleep,
        startTime: from,
        endTime: to,
      );
      return sleepTimes([for (final p in points) (p.dateFrom, p.dateTo)], day);
    });

    return HealthDay(
      steps: steps,
      exerciseMinutes: exercise == null || exercise == 0 ? null : exercise,
      moveKcal: move == null || move == 0 ? null : move,
      weightKg: weight == null ? null : (weight * 10).roundToDouble() / 10,
      bedMinute: sleep?.$1,
      wakeMinute: sleep?.$2,
    );
  }
}
