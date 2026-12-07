import '../core/day.dart';
import '../data/database.dart';

/// Foods eaten within this long of the previous one count as one meal and are
/// joined with "+" in the export: "scoop+banana".
const mealGap = Duration(minutes: 30);

/// The Food line's parts, in the order eaten. Chip taps within [mealGap] of
/// the one before form one meal, joined with "+". Typed food is always a part
/// of its own, as typed.
List<String> foodSegments(List<FoodEntry> entries) {
  final sorted = [...entries]..sort((a, b) => a.eatenAt.compareTo(b.eatenAt));
  final segments = <String>[];
  DateTime? previous;
  final meal = <String>[];
  void endMeal() {
    if (meal.isNotEmpty) segments.add(meal.join('+'));
    meal.clear();
    previous = null;
  }

  for (final e in sorted) {
    if (e.foodItemId == null) {
      endMeal();
      segments.add(e.name);
      continue;
    }
    if (previous != null && e.eatenAt.difference(previous!) > mealGap) {
      endMeal();
    }
    meal.add(e.name);
    previous = e.eatenAt;
  }
  endMeal();
  return segments;
}

/// Typed food as it is stored: one line, line breaks turned into "; ".
String typedFoodName(String text) => text
    .split(RegExp(r'\s*\n\s*'))
    .map((s) => s.trim())
    .where((s) => s.isNotEmpty)
    .join('; ');

/// The id of the food entry made from a day's old free-text box (schema v3),
/// the same in the database migration and in an upgraded backup, so the two
/// never count it twice.
String movedFoodNoteId(String date) => 'note-$date';

/// When the old free-text box's food was eaten, as far as anyone knows: the
/// end of the day, so it follows that day's chips as it always did.
DateTime movedFoodNoteTime(Day day) =>
    day.startLocal.add(const Duration(hours: 23, minutes: 59)).toUtc();

/// Joins [segments] with "; " after [prefix], wrapping at [width] characters.
/// Lines break only between segments; continuation lines start with two
/// spaces. A segment longer than a line keeps a line to itself.
List<String> wrapSegments(
  String prefix,
  List<String> segments, {
  int width = 80,
}) {
  final lines = <String>[];
  var line = prefix;
  var lineHasSegment = false;
  for (var i = 0; i < segments.length; i++) {
    final piece = segments[i] + (i < segments.length - 1 ? ';' : '');
    final candidate = lineHasSegment ? '$line $piece' : '$line$piece';
    if (lineHasSegment && candidate.length > width) {
      lines.add(line);
      line = '  $piece';
    } else {
      line = candidate;
    }
    lineHasSegment = true;
  }
  lines.add(line);
  return lines;
}
