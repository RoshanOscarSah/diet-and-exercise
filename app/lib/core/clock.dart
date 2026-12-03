/// The current time, swappable in tests.
class Clock {
  const Clock();

  DateTime now() => DateTime.now();
}

class FixedClock implements Clock {
  FixedClock(this.moment);

  DateTime moment;

  @override
  DateTime now() => moment;
}
