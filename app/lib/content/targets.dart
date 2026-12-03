import 'dart:convert';

/// Rule targets from assets/targets.json.
class Targets {
  const Targets({
    required this.proteinMinG,
    required this.caloriesTarget,
    required this.caloriesMax,
    required this.deficitMinKcal,
    required this.sleepMinHours,
    required this.activeEnergyFactor,
    required this.waistToHeightBands,
    required this.exportReminderDays,
    required this.autoBackupsKept,
    this.photoEveryDays = 30,
  });

  factory Targets.fromJsonString(String source) =>
      Targets.fromJson(jsonDecode(source) as Map<String, Object?>);

  factory Targets.fromJson(Map<String, Object?> json) {
    num n(String key) {
      final v = json[key];
      if (v is! num) {
        throw FormatException('targets.json: "$key" must be a number');
      }
      return v;
    }

    final bands = [
      for (final b
          in (json['waistToHeightBands']! as List<Object?>)
              .cast<Map<String, Object?>>())
        WaistBand(
          ratio: (b['ratio']! as num).toDouble(),
          label: b['label']! as String,
        ),
    ]..sort((a, b) => b.ratio.compareTo(a.ratio));

    return Targets(
      proteinMinG: n('proteinMinG').toDouble(),
      caloriesTarget: n('caloriesTarget').toInt(),
      caloriesMax: n('caloriesMax').toInt(),
      deficitMinKcal: n('deficitMinKcal').toInt(),
      sleepMinHours: n('sleepMinHours').toDouble(),
      activeEnergyFactor: n('activeEnergyFactor').toDouble(),
      waistToHeightBands: bands,
      exportReminderDays: n('exportReminderDays').toInt(),
      autoBackupsKept: n('autoBackupsKept').toInt(),
      photoEveryDays: json.containsKey('photoEveryDays')
          ? n('photoEveryDays').toInt()
          : 30,
    );
  }

  final double proteinMinG;

  /// The daily calorie goal shown next to the total.
  final int caloriesTarget;

  /// The calorie rule passes up to and including this many.
  final int caloriesMax;
  final int deficitMinKcal;
  final double sleepMinHours;

  /// The default share of the Watch's Move calories that counts toward the
  /// deficit. The person can change it in Settings.
  final double activeEnergyFactor;

  /// Highest ratio first.
  final List<WaistBand> waistToHeightBands;
  final int exportReminderDays;
  final int autoBackupsKept;

  /// Days between progress-photo prompts.
  final int photoEveryDays;
}

class WaistBand {
  const WaistBand({required this.ratio, required this.label});

  final double ratio;
  final String label;
}
