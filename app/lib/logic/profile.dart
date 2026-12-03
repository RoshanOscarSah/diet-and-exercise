import '../core/day.dart';

enum Sex { male, female }

/// The person, as entered once on first launch. Kept on the phone and in
/// backups only, never in the repository.
class Profile {
  const Profile({
    required this.heightCm,
    required this.age,
    required this.sex,
    required this.startDate,
    this.activeEnergyFactor,
  });

  final double heightCm;
  final int age;
  final Sex sex;

  /// The first day the app tracks.
  final Day startDate;

  /// The person's own Move-calorie factor; null means "use targets.json".
  final double? activeEnergyFactor;

  Profile copyWith({
    double? heightCm,
    int? age,
    Sex? sex,
    Day? startDate,
    double? Function()? activeEnergyFactor,
  }) => Profile(
    heightCm: heightCm ?? this.heightCm,
    age: age ?? this.age,
    sex: sex ?? this.sex,
    startDate: startDate ?? this.startDate,
    activeEnergyFactor: activeEnergyFactor == null
        ? this.activeEnergyFactor
        : activeEnergyFactor(),
  );
}
