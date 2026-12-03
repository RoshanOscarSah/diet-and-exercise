import '../data/database.dart';

/// Foods eaten within this long of the previous one count as one meal and are
/// joined with "+" in the export: "scoop+banana".
const mealGap = Duration(minutes: 30);

/// The Food line's parts: chip taps grouped into meals, then the free-text
/// box split at semicolons or line breaks.
List<String> foodSegments(List<FoodEntry> entries, String? note) {
  final sorted = [...entries]..sort((a, b) => a.eatenAt.compareTo(b.eatenAt));
  final segments = <String>[];
  DateTime? previous;
  final meal = <String>[];
  for (final e in sorted) {
    if (previous != null && e.eatenAt.difference(previous) > mealGap) {
      segments.add(meal.join('+'));
      meal.clear();
    }
    meal.add(e.name);
    previous = e.eatenAt;
  }
  if (meal.isNotEmpty) segments.add(meal.join('+'));

  for (final part in (note ?? '').split(RegExp(r'[;\n]'))) {
    final t = part.trim();
    if (t.isNotEmpty) segments.add(t);
  }
  return segments;
}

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
