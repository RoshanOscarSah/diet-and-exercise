import 'package:flutter/services.dart';

/// The chime and buzz when a rest or hold timer reaches zero, like the
/// website's. iOS plays its alert sound, or only vibrates when the phone is
/// on silent.
abstract final class TimerAlert {
  static const _channel = MethodChannel('diet_exercise/sound');

  static Future<void> play() async {
    await HapticFeedback.heavyImpact();
    try {
      await _channel.invokeMethod<void>('chime');
    } catch (_) {
      // No sound on this platform (or in tests): the haptic is enough.
    }
    await Future<void>.delayed(const Duration(milliseconds: 180));
    await HapticFeedback.heavyImpact();
  }
}
