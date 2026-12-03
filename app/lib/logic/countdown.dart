/// A countdown measured against the clock rather than by counting ticks, so
/// it stays right when the phone is locked, the app is in the background or a
/// frame is late. The rest timer and the hold timers both use it.
class Countdown {
  Countdown(this.total) : _left = total;

  final Duration total;
  DateTime? _endsAt;
  Duration _left;
  bool _over = false;

  bool get running => _endsAt != null;

  /// Reached zero and hasn't been reset or started again.
  bool get over => _over;

  /// Stopped part-way.
  bool get paused => !running && !_over && _left < total;

  /// Untouched: full time, not running.
  bool get idle => !running && !_over && _left == total;

  Duration left(DateTime now) {
    final ends = _endsAt;
    if (ends == null) return _left;
    final d = ends.difference(now);
    return d.isNegative ? Duration.zero : d;
  }

  /// Whole seconds left, rounded up: 0:45 until a full second has gone.
  int secondsLeft(DateTime now) {
    final ms = left(now).inMilliseconds;
    return (ms + 999) ~/ 1000;
  }

  /// Starts, or carries on after a stop. Once over, starts from the top.
  void start(DateTime now) {
    if (running) return;
    if (_over || _left <= Duration.zero) _left = total;
    _over = false;
    _endsAt = now.add(_left);
  }

  void stop(DateTime now) {
    if (!running) return;
    _left = left(now);
    _endsAt = null;
  }

  void reset() {
    _endsAt = null;
    _left = total;
    _over = false;
  }

  /// Call on each tick. Returns true exactly once, on the tick that reaches
  /// zero, so the caller can chime.
  bool tick(DateTime now) {
    final ends = _endsAt;
    if (ends == null || now.isBefore(ends)) return false;
    _endsAt = null;
    _left = Duration.zero;
    _over = true;
    return true;
  }
}

/// "0:45", "1:00".
String clockText(int seconds) =>
    '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
