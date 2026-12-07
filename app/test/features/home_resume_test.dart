import 'package:diet_exercise/core/day.dart';
import 'package:diet_exercise/features/checkin/home_page.dart';
import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:flutter_test/flutter_test.dart';

/// What the check-in shows when the app comes back from the background.
void main() {
  final sunday = Day(2026, 12, 6);
  final monday = Day(2026, 12, 7);
  final tuesday = Day(2026, 12, 8);

  test('back on the same day, the page stays as it was, '
      'even when an earlier day is on screen', () {
    expect(dayAfterResume(shown: monday, leftOn: monday, today: monday), null);
    expect(dayAfterResume(shown: sunday, leftOn: monday, today: monday), null);
  });

  test('back on a new day, what was today moves on to today', () {
    expect(
      dayAfterResume(shown: monday, leftOn: monday, today: tuesday),
      tuesday,
    );
    // Away for more than a day.
    expect(
      dayAfterResume(shown: sunday, leftOn: sunday, today: tuesday),
      tuesday,
    );
  });

  test('back on a new day, an earlier day someone chose stays on screen', () {
    expect(
      dayAfterResume(shown: sunday, leftOn: monday, today: tuesday),
      sunday,
    );
  });

  group('ResumeWatcher', () {
    const inactive = AppLifecycleState.inactive;
    const hidden = AppLifecycleState.hidden;
    const paused = AppLifecycleState.paused;
    const resumed = AppLifecycleState.resumed;

    late ResumeWatcher watcher;
    setUp(() => watcher = ResumeWatcher());

    /// Feeds [states] in order on [today] with [shown] on screen; returns
    /// what the last one asked for.
    ResumeStep? run(
      List<AppLifecycleState> states, {
      required Day today,
      Day? shown,
    }) {
      ResumeStep? last;
      for (final s in states) {
        last = watcher.onChange(s, today: today, shown: shown ?? today);
      }
      return last;
    }

    test('Control Center, the shade or a prompt only make the app inactive: '
        'nothing happens', () {
      expect(run([inactive, resumed], today: monday), null);
      expect(run([inactive, inactive, resumed], today: monday), null);
    });

    test('back from the background on the same day: Health is read again in '
        'place', () {
      // iOS goes inactive → hidden → paused, then back the same way.
      expect(
        run([inactive, hidden, paused, hidden, inactive], today: monday),
        null,
      );
      expect(run([resumed], today: monday), const RefreshInPlace());
    });

    test('back on a new day: the check-in reloads on today', () {
      run([inactive, hidden, paused], today: sunday);
      expect(run([hidden, inactive, resumed], today: monday), ReloadOn(monday));
    });

    test('the day it left is the first one seen, not a later repeat', () {
      run([hidden], today: sunday);
      // A second "paused" after midnight, before coming back.
      run([paused], today: monday);
      expect(run([resumed], today: monday, shown: sunday), ReloadOn(monday));
    });

    test('an earlier day someone chose stays on screen through a new day', () {
      run([hidden], today: monday);
      expect(run([resumed], today: tuesday, shown: sunday), ReloadOn(sunday));
    });

    test('once back, the next quick cover is nothing again', () {
      run([hidden], today: sunday);
      expect(run([resumed], today: monday), ReloadOn(monday));
      expect(run([inactive, resumed], today: monday), null);
    });
  });
}
