import '../data/database.dart';

/// The chips the check-in shows for what is typed in its search box.
///
/// With nothing typed: the green chips, in their order. Red chips show only
/// when searched for, so they are never one idle tap away; they can still
/// be logged honestly. With something typed: every chip, green or red, whose
/// name or short name holds each typed word, in their order.
List<FoodItem> chipsFor(String query, List<FoodItem> chips) {
  final words = [
    for (final w in query.toLowerCase().split(RegExp(r'\s+')))
      if (w.isNotEmpty) w,
  ];
  if (words.isEmpty) {
    return [
      for (final c in chips)
        if (c.rating == FoodRating.green) c,
    ];
  }
  return [
    for (final c in chips)
      if (words.every('${c.name} ${c.shortName}'.toLowerCase().contains)) c,
  ];
}
