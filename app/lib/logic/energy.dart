import 'profile.dart';

/// Resting energy per day from the Mifflin–St Jeor equation, in kcal.
///
/// Used until HealthKit (phase 3) can supply Health's own resting energy.
double restingKcal({
  required double weightKg,
  required double heightCm,
  required int age,
  required Sex sex,
}) =>
    10 * weightKg +
    6.25 * heightCm -
    5 * age +
    switch (sex) {
      Sex.male => 5,
      Sex.female => -161,
    };

/// The day's estimated calorie deficit: what was burned minus what was eaten.
///
/// Burned = resting energy + Move calories × [activeFactor]. The Watch's Move
/// figure runs 20–40 % high, so only [activeFactor] of it (0.75 by default)
/// counts. A negative result is a surplus.
double deficitKcal({
  required double restingKcal,
  required int moveKcal,
  required double activeFactor,
  required int intakeKcal,
}) => restingKcal + moveKcal * activeFactor - intakeKcal;

/// Rounded to the nearest 10 kcal, as the export shows it ("~430").
int roundToTen(double kcal) => (kcal / 10).round() * 10;
