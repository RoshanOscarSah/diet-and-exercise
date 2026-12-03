import '../content/targets.dart';
import '../core/format.dart';

/// Waist ÷ height. This tracks the real goal; body weight does not.
double waistToHeight(double waistCm, double heightCm) => waistCm / heightCm;

/// "0.571"
String whtrText(double ratio) => ratio.toStringAsFixed(3);

/// Where a waist-to-height ratio sits against the bands in targets.json.
class WaistStanding {
  const WaistStanding({required this.ratio, this.passed, this.next});

  final double ratio;

  /// The lowest band already reached, if any.
  final WaistBand? passed;

  /// The next band down still to reach, if any.
  final WaistBand? next;
}

WaistStanding waistStanding(double ratio, List<WaistBand> bands) {
  // Bands come highest first: 0.58, 0.50, 0.45.
  WaistBand? passed;
  WaistBand? next;
  for (final band in bands) {
    if (ratio <= band.ratio) {
      passed = band;
    } else {
      next = band;
      break;
    }
  }
  return WaistStanding(ratio: ratio, passed: passed, next: next);
}

/// The waist that gives [ratio] at [heightCm]: 0.50 × 168 = 84.0 cm.
double waistForRatio(double ratio, double heightCm) => ratio * heightCm;

/// "84 cm" or "75.6 cm"
String waistCmText(double cm) => '${trimmedDecimal(cm)} cm';

/// Hours slept between [bedMinute] (the night before) and [wakeMinute], both
/// minutes after midnight. Bed at 23:00 and wake at 06:30 gives 7.5.
double sleepHours(int bedMinute, int wakeMinute) {
  const day = 24 * 60;
  final minutes = ((wakeMinute - bedMinute) % day + day) % day;
  return minutes / 60;
}
