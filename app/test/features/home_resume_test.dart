import 'package:diet_exercise/core/day.dart';
import 'package:diet_exercise/features/checkin/home_page.dart';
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
}
