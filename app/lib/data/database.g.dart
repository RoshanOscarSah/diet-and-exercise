// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $DayLogsTable extends DayLogs with TableInfo<$DayLogsTable, DayLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DayLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weightKgMeta = const VerificationMeta(
    'weightKg',
  );
  @override
  late final GeneratedColumn<double> weightKg = GeneratedColumn<double>(
    'weight_kg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _waistCmMeta = const VerificationMeta(
    'waistCm',
  );
  @override
  late final GeneratedColumn<double> waistCm = GeneratedColumn<double>(
    'waist_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bedMinuteMeta = const VerificationMeta(
    'bedMinute',
  );
  @override
  late final GeneratedColumn<int> bedMinute = GeneratedColumn<int>(
    'bed_minute',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _wakeMinuteMeta = const VerificationMeta(
    'wakeMinute',
  );
  @override
  late final GeneratedColumn<int> wakeMinute = GeneratedColumn<int>(
    'wake_minute',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _moveKcalMeta = const VerificationMeta(
    'moveKcal',
  );
  @override
  late final GeneratedColumn<int> moveKcal = GeneratedColumn<int>(
    'move_kcal',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _halfRiceMeta = const VerificationMeta(
    'halfRice',
  );
  @override
  late final GeneratedColumn<bool> halfRice = GeneratedColumn<bool>(
    'half_rice',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("half_rice" IN (0, 1))',
    ),
  );
  static const VerificationMeta _friedMeta = const VerificationMeta('fried');
  @override
  late final GeneratedColumn<bool> fried = GeneratedColumn<bool>(
    'fried',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("fried" IN (0, 1))',
    ),
  );
  static const VerificationMeta _ateOutMeta = const VerificationMeta('ateOut');
  @override
  late final GeneratedColumn<bool> ateOut = GeneratedColumn<bool>(
    'ate_out',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("ate_out" IN (0, 1))',
    ),
  );
  static const VerificationMeta _foodNoteMeta = const VerificationMeta(
    'foodNote',
  );
  @override
  late final GeneratedColumn<String> foodNote = GeneratedColumn<String>(
    'food_note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _healthStepsMeta = const VerificationMeta(
    'healthSteps',
  );
  @override
  late final GeneratedColumn<int> healthSteps = GeneratedColumn<int>(
    'health_steps',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _healthExerciseMinutesMeta =
      const VerificationMeta('healthExerciseMinutes');
  @override
  late final GeneratedColumn<int> healthExerciseMinutes = GeneratedColumn<int>(
    'health_exercise_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _healthMoveKcalMeta = const VerificationMeta(
    'healthMoveKcal',
  );
  @override
  late final GeneratedColumn<int> healthMoveKcal = GeneratedColumn<int>(
    'health_move_kcal',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _healthWeightKgMeta = const VerificationMeta(
    'healthWeightKg',
  );
  @override
  late final GeneratedColumn<double> healthWeightKg = GeneratedColumn<double>(
    'health_weight_kg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _healthBedMinuteMeta = const VerificationMeta(
    'healthBedMinute',
  );
  @override
  late final GeneratedColumn<int> healthBedMinute = GeneratedColumn<int>(
    'health_bed_minute',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _healthWakeMinuteMeta = const VerificationMeta(
    'healthWakeMinute',
  );
  @override
  late final GeneratedColumn<int> healthWakeMinute = GeneratedColumn<int>(
    'health_wake_minute',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _healthReadAtMeta = const VerificationMeta(
    'healthReadAt',
  );
  @override
  late final GeneratedColumn<DateTime> healthReadAt = GeneratedColumn<DateTime>(
    'health_read_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    date,
    weightKg,
    waistCm,
    bedMinute,
    wakeMinute,
    moveKcal,
    halfRice,
    fried,
    ateOut,
    foodNote,
    note,
    updatedAt,
    healthSteps,
    healthExerciseMinutes,
    healthMoveKcal,
    healthWeightKg,
    healthBedMinute,
    healthWakeMinute,
    healthReadAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'day_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<DayLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('weight_kg')) {
      context.handle(
        _weightKgMeta,
        weightKg.isAcceptableOrUnknown(data['weight_kg']!, _weightKgMeta),
      );
    }
    if (data.containsKey('waist_cm')) {
      context.handle(
        _waistCmMeta,
        waistCm.isAcceptableOrUnknown(data['waist_cm']!, _waistCmMeta),
      );
    }
    if (data.containsKey('bed_minute')) {
      context.handle(
        _bedMinuteMeta,
        bedMinute.isAcceptableOrUnknown(data['bed_minute']!, _bedMinuteMeta),
      );
    }
    if (data.containsKey('wake_minute')) {
      context.handle(
        _wakeMinuteMeta,
        wakeMinute.isAcceptableOrUnknown(data['wake_minute']!, _wakeMinuteMeta),
      );
    }
    if (data.containsKey('move_kcal')) {
      context.handle(
        _moveKcalMeta,
        moveKcal.isAcceptableOrUnknown(data['move_kcal']!, _moveKcalMeta),
      );
    }
    if (data.containsKey('half_rice')) {
      context.handle(
        _halfRiceMeta,
        halfRice.isAcceptableOrUnknown(data['half_rice']!, _halfRiceMeta),
      );
    }
    if (data.containsKey('fried')) {
      context.handle(
        _friedMeta,
        fried.isAcceptableOrUnknown(data['fried']!, _friedMeta),
      );
    }
    if (data.containsKey('ate_out')) {
      context.handle(
        _ateOutMeta,
        ateOut.isAcceptableOrUnknown(data['ate_out']!, _ateOutMeta),
      );
    }
    if (data.containsKey('food_note')) {
      context.handle(
        _foodNoteMeta,
        foodNote.isAcceptableOrUnknown(data['food_note']!, _foodNoteMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('health_steps')) {
      context.handle(
        _healthStepsMeta,
        healthSteps.isAcceptableOrUnknown(
          data['health_steps']!,
          _healthStepsMeta,
        ),
      );
    }
    if (data.containsKey('health_exercise_minutes')) {
      context.handle(
        _healthExerciseMinutesMeta,
        healthExerciseMinutes.isAcceptableOrUnknown(
          data['health_exercise_minutes']!,
          _healthExerciseMinutesMeta,
        ),
      );
    }
    if (data.containsKey('health_move_kcal')) {
      context.handle(
        _healthMoveKcalMeta,
        healthMoveKcal.isAcceptableOrUnknown(
          data['health_move_kcal']!,
          _healthMoveKcalMeta,
        ),
      );
    }
    if (data.containsKey('health_weight_kg')) {
      context.handle(
        _healthWeightKgMeta,
        healthWeightKg.isAcceptableOrUnknown(
          data['health_weight_kg']!,
          _healthWeightKgMeta,
        ),
      );
    }
    if (data.containsKey('health_bed_minute')) {
      context.handle(
        _healthBedMinuteMeta,
        healthBedMinute.isAcceptableOrUnknown(
          data['health_bed_minute']!,
          _healthBedMinuteMeta,
        ),
      );
    }
    if (data.containsKey('health_wake_minute')) {
      context.handle(
        _healthWakeMinuteMeta,
        healthWakeMinute.isAcceptableOrUnknown(
          data['health_wake_minute']!,
          _healthWakeMinuteMeta,
        ),
      );
    }
    if (data.containsKey('health_read_at')) {
      context.handle(
        _healthReadAtMeta,
        healthReadAt.isAcceptableOrUnknown(
          data['health_read_at']!,
          _healthReadAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {date};
  @override
  DayLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DayLog(
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      weightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight_kg'],
      ),
      waistCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}waist_cm'],
      ),
      bedMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bed_minute'],
      ),
      wakeMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}wake_minute'],
      ),
      moveKcal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}move_kcal'],
      ),
      halfRice: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}half_rice'],
      ),
      fried: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}fried'],
      ),
      ateOut: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}ate_out'],
      ),
      foodNote: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}food_note'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      healthSteps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}health_steps'],
      ),
      healthExerciseMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}health_exercise_minutes'],
      ),
      healthMoveKcal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}health_move_kcal'],
      ),
      healthWeightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}health_weight_kg'],
      ),
      healthBedMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}health_bed_minute'],
      ),
      healthWakeMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}health_wake_minute'],
      ),
      healthReadAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}health_read_at'],
      ),
    );
  }

  @override
  $DayLogsTable createAlias(String alias) {
    return $DayLogsTable(attachedDatabase, alias);
  }
}

class DayLog extends DataClass implements Insertable<DayLog> {
  /// YYYY-MM-DD
  final String date;
  final double? weightKg;
  final double? waistCm;

  /// Minutes after midnight. Bed time is the night before [date].
  final int? bedMinute;
  final int? wakeMinute;

  /// The Watch's Move (active) calories, typed in until HealthKit is in.
  final int? moveKcal;
  final bool? halfRice;
  final bool? fried;
  final bool? ateOut;

  /// Free-text food, as typed or dictated. No longer read from schema v3:
  /// the v3 migration moved each day's text into a food entry without
  /// numbers, and new free-text food is a food entry of its own.
  final String? foodNote;
  final String? note;
  final DateTime updatedAt;
  final int? healthSteps;
  final int? healthExerciseMinutes;
  final int? healthMoveKcal;
  final double? healthWeightKg;
  final int? healthBedMinute;
  final int? healthWakeMinute;
  final DateTime? healthReadAt;
  const DayLog({
    required this.date,
    this.weightKg,
    this.waistCm,
    this.bedMinute,
    this.wakeMinute,
    this.moveKcal,
    this.halfRice,
    this.fried,
    this.ateOut,
    this.foodNote,
    this.note,
    required this.updatedAt,
    this.healthSteps,
    this.healthExerciseMinutes,
    this.healthMoveKcal,
    this.healthWeightKg,
    this.healthBedMinute,
    this.healthWakeMinute,
    this.healthReadAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['date'] = Variable<String>(date);
    if (!nullToAbsent || weightKg != null) {
      map['weight_kg'] = Variable<double>(weightKg);
    }
    if (!nullToAbsent || waistCm != null) {
      map['waist_cm'] = Variable<double>(waistCm);
    }
    if (!nullToAbsent || bedMinute != null) {
      map['bed_minute'] = Variable<int>(bedMinute);
    }
    if (!nullToAbsent || wakeMinute != null) {
      map['wake_minute'] = Variable<int>(wakeMinute);
    }
    if (!nullToAbsent || moveKcal != null) {
      map['move_kcal'] = Variable<int>(moveKcal);
    }
    if (!nullToAbsent || halfRice != null) {
      map['half_rice'] = Variable<bool>(halfRice);
    }
    if (!nullToAbsent || fried != null) {
      map['fried'] = Variable<bool>(fried);
    }
    if (!nullToAbsent || ateOut != null) {
      map['ate_out'] = Variable<bool>(ateOut);
    }
    if (!nullToAbsent || foodNote != null) {
      map['food_note'] = Variable<String>(foodNote);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || healthSteps != null) {
      map['health_steps'] = Variable<int>(healthSteps);
    }
    if (!nullToAbsent || healthExerciseMinutes != null) {
      map['health_exercise_minutes'] = Variable<int>(healthExerciseMinutes);
    }
    if (!nullToAbsent || healthMoveKcal != null) {
      map['health_move_kcal'] = Variable<int>(healthMoveKcal);
    }
    if (!nullToAbsent || healthWeightKg != null) {
      map['health_weight_kg'] = Variable<double>(healthWeightKg);
    }
    if (!nullToAbsent || healthBedMinute != null) {
      map['health_bed_minute'] = Variable<int>(healthBedMinute);
    }
    if (!nullToAbsent || healthWakeMinute != null) {
      map['health_wake_minute'] = Variable<int>(healthWakeMinute);
    }
    if (!nullToAbsent || healthReadAt != null) {
      map['health_read_at'] = Variable<DateTime>(healthReadAt);
    }
    return map;
  }

  DayLogsCompanion toCompanion(bool nullToAbsent) {
    return DayLogsCompanion(
      date: Value(date),
      weightKg: weightKg == null && nullToAbsent
          ? const Value.absent()
          : Value(weightKg),
      waistCm: waistCm == null && nullToAbsent
          ? const Value.absent()
          : Value(waistCm),
      bedMinute: bedMinute == null && nullToAbsent
          ? const Value.absent()
          : Value(bedMinute),
      wakeMinute: wakeMinute == null && nullToAbsent
          ? const Value.absent()
          : Value(wakeMinute),
      moveKcal: moveKcal == null && nullToAbsent
          ? const Value.absent()
          : Value(moveKcal),
      halfRice: halfRice == null && nullToAbsent
          ? const Value.absent()
          : Value(halfRice),
      fried: fried == null && nullToAbsent
          ? const Value.absent()
          : Value(fried),
      ateOut: ateOut == null && nullToAbsent
          ? const Value.absent()
          : Value(ateOut),
      foodNote: foodNote == null && nullToAbsent
          ? const Value.absent()
          : Value(foodNote),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      updatedAt: Value(updatedAt),
      healthSteps: healthSteps == null && nullToAbsent
          ? const Value.absent()
          : Value(healthSteps),
      healthExerciseMinutes: healthExerciseMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(healthExerciseMinutes),
      healthMoveKcal: healthMoveKcal == null && nullToAbsent
          ? const Value.absent()
          : Value(healthMoveKcal),
      healthWeightKg: healthWeightKg == null && nullToAbsent
          ? const Value.absent()
          : Value(healthWeightKg),
      healthBedMinute: healthBedMinute == null && nullToAbsent
          ? const Value.absent()
          : Value(healthBedMinute),
      healthWakeMinute: healthWakeMinute == null && nullToAbsent
          ? const Value.absent()
          : Value(healthWakeMinute),
      healthReadAt: healthReadAt == null && nullToAbsent
          ? const Value.absent()
          : Value(healthReadAt),
    );
  }

  factory DayLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DayLog(
      date: serializer.fromJson<String>(json['date']),
      weightKg: serializer.fromJson<double?>(json['weightKg']),
      waistCm: serializer.fromJson<double?>(json['waistCm']),
      bedMinute: serializer.fromJson<int?>(json['bedMinute']),
      wakeMinute: serializer.fromJson<int?>(json['wakeMinute']),
      moveKcal: serializer.fromJson<int?>(json['moveKcal']),
      halfRice: serializer.fromJson<bool?>(json['halfRice']),
      fried: serializer.fromJson<bool?>(json['fried']),
      ateOut: serializer.fromJson<bool?>(json['ateOut']),
      foodNote: serializer.fromJson<String?>(json['foodNote']),
      note: serializer.fromJson<String?>(json['note']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      healthSteps: serializer.fromJson<int?>(json['healthSteps']),
      healthExerciseMinutes: serializer.fromJson<int?>(
        json['healthExerciseMinutes'],
      ),
      healthMoveKcal: serializer.fromJson<int?>(json['healthMoveKcal']),
      healthWeightKg: serializer.fromJson<double?>(json['healthWeightKg']),
      healthBedMinute: serializer.fromJson<int?>(json['healthBedMinute']),
      healthWakeMinute: serializer.fromJson<int?>(json['healthWakeMinute']),
      healthReadAt: serializer.fromJson<DateTime?>(json['healthReadAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'date': serializer.toJson<String>(date),
      'weightKg': serializer.toJson<double?>(weightKg),
      'waistCm': serializer.toJson<double?>(waistCm),
      'bedMinute': serializer.toJson<int?>(bedMinute),
      'wakeMinute': serializer.toJson<int?>(wakeMinute),
      'moveKcal': serializer.toJson<int?>(moveKcal),
      'halfRice': serializer.toJson<bool?>(halfRice),
      'fried': serializer.toJson<bool?>(fried),
      'ateOut': serializer.toJson<bool?>(ateOut),
      'foodNote': serializer.toJson<String?>(foodNote),
      'note': serializer.toJson<String?>(note),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'healthSteps': serializer.toJson<int?>(healthSteps),
      'healthExerciseMinutes': serializer.toJson<int?>(healthExerciseMinutes),
      'healthMoveKcal': serializer.toJson<int?>(healthMoveKcal),
      'healthWeightKg': serializer.toJson<double?>(healthWeightKg),
      'healthBedMinute': serializer.toJson<int?>(healthBedMinute),
      'healthWakeMinute': serializer.toJson<int?>(healthWakeMinute),
      'healthReadAt': serializer.toJson<DateTime?>(healthReadAt),
    };
  }

  DayLog copyWith({
    String? date,
    Value<double?> weightKg = const Value.absent(),
    Value<double?> waistCm = const Value.absent(),
    Value<int?> bedMinute = const Value.absent(),
    Value<int?> wakeMinute = const Value.absent(),
    Value<int?> moveKcal = const Value.absent(),
    Value<bool?> halfRice = const Value.absent(),
    Value<bool?> fried = const Value.absent(),
    Value<bool?> ateOut = const Value.absent(),
    Value<String?> foodNote = const Value.absent(),
    Value<String?> note = const Value.absent(),
    DateTime? updatedAt,
    Value<int?> healthSteps = const Value.absent(),
    Value<int?> healthExerciseMinutes = const Value.absent(),
    Value<int?> healthMoveKcal = const Value.absent(),
    Value<double?> healthWeightKg = const Value.absent(),
    Value<int?> healthBedMinute = const Value.absent(),
    Value<int?> healthWakeMinute = const Value.absent(),
    Value<DateTime?> healthReadAt = const Value.absent(),
  }) => DayLog(
    date: date ?? this.date,
    weightKg: weightKg.present ? weightKg.value : this.weightKg,
    waistCm: waistCm.present ? waistCm.value : this.waistCm,
    bedMinute: bedMinute.present ? bedMinute.value : this.bedMinute,
    wakeMinute: wakeMinute.present ? wakeMinute.value : this.wakeMinute,
    moveKcal: moveKcal.present ? moveKcal.value : this.moveKcal,
    halfRice: halfRice.present ? halfRice.value : this.halfRice,
    fried: fried.present ? fried.value : this.fried,
    ateOut: ateOut.present ? ateOut.value : this.ateOut,
    foodNote: foodNote.present ? foodNote.value : this.foodNote,
    note: note.present ? note.value : this.note,
    updatedAt: updatedAt ?? this.updatedAt,
    healthSteps: healthSteps.present ? healthSteps.value : this.healthSteps,
    healthExerciseMinutes: healthExerciseMinutes.present
        ? healthExerciseMinutes.value
        : this.healthExerciseMinutes,
    healthMoveKcal: healthMoveKcal.present
        ? healthMoveKcal.value
        : this.healthMoveKcal,
    healthWeightKg: healthWeightKg.present
        ? healthWeightKg.value
        : this.healthWeightKg,
    healthBedMinute: healthBedMinute.present
        ? healthBedMinute.value
        : this.healthBedMinute,
    healthWakeMinute: healthWakeMinute.present
        ? healthWakeMinute.value
        : this.healthWakeMinute,
    healthReadAt: healthReadAt.present ? healthReadAt.value : this.healthReadAt,
  );
  DayLog copyWithCompanion(DayLogsCompanion data) {
    return DayLog(
      date: data.date.present ? data.date.value : this.date,
      weightKg: data.weightKg.present ? data.weightKg.value : this.weightKg,
      waistCm: data.waistCm.present ? data.waistCm.value : this.waistCm,
      bedMinute: data.bedMinute.present ? data.bedMinute.value : this.bedMinute,
      wakeMinute: data.wakeMinute.present
          ? data.wakeMinute.value
          : this.wakeMinute,
      moveKcal: data.moveKcal.present ? data.moveKcal.value : this.moveKcal,
      halfRice: data.halfRice.present ? data.halfRice.value : this.halfRice,
      fried: data.fried.present ? data.fried.value : this.fried,
      ateOut: data.ateOut.present ? data.ateOut.value : this.ateOut,
      foodNote: data.foodNote.present ? data.foodNote.value : this.foodNote,
      note: data.note.present ? data.note.value : this.note,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      healthSteps: data.healthSteps.present
          ? data.healthSteps.value
          : this.healthSteps,
      healthExerciseMinutes: data.healthExerciseMinutes.present
          ? data.healthExerciseMinutes.value
          : this.healthExerciseMinutes,
      healthMoveKcal: data.healthMoveKcal.present
          ? data.healthMoveKcal.value
          : this.healthMoveKcal,
      healthWeightKg: data.healthWeightKg.present
          ? data.healthWeightKg.value
          : this.healthWeightKg,
      healthBedMinute: data.healthBedMinute.present
          ? data.healthBedMinute.value
          : this.healthBedMinute,
      healthWakeMinute: data.healthWakeMinute.present
          ? data.healthWakeMinute.value
          : this.healthWakeMinute,
      healthReadAt: data.healthReadAt.present
          ? data.healthReadAt.value
          : this.healthReadAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DayLog(')
          ..write('date: $date, ')
          ..write('weightKg: $weightKg, ')
          ..write('waistCm: $waistCm, ')
          ..write('bedMinute: $bedMinute, ')
          ..write('wakeMinute: $wakeMinute, ')
          ..write('moveKcal: $moveKcal, ')
          ..write('halfRice: $halfRice, ')
          ..write('fried: $fried, ')
          ..write('ateOut: $ateOut, ')
          ..write('foodNote: $foodNote, ')
          ..write('note: $note, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('healthSteps: $healthSteps, ')
          ..write('healthExerciseMinutes: $healthExerciseMinutes, ')
          ..write('healthMoveKcal: $healthMoveKcal, ')
          ..write('healthWeightKg: $healthWeightKg, ')
          ..write('healthBedMinute: $healthBedMinute, ')
          ..write('healthWakeMinute: $healthWakeMinute, ')
          ..write('healthReadAt: $healthReadAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    date,
    weightKg,
    waistCm,
    bedMinute,
    wakeMinute,
    moveKcal,
    halfRice,
    fried,
    ateOut,
    foodNote,
    note,
    updatedAt,
    healthSteps,
    healthExerciseMinutes,
    healthMoveKcal,
    healthWeightKg,
    healthBedMinute,
    healthWakeMinute,
    healthReadAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DayLog &&
          other.date == this.date &&
          other.weightKg == this.weightKg &&
          other.waistCm == this.waistCm &&
          other.bedMinute == this.bedMinute &&
          other.wakeMinute == this.wakeMinute &&
          other.moveKcal == this.moveKcal &&
          other.halfRice == this.halfRice &&
          other.fried == this.fried &&
          other.ateOut == this.ateOut &&
          other.foodNote == this.foodNote &&
          other.note == this.note &&
          other.updatedAt == this.updatedAt &&
          other.healthSteps == this.healthSteps &&
          other.healthExerciseMinutes == this.healthExerciseMinutes &&
          other.healthMoveKcal == this.healthMoveKcal &&
          other.healthWeightKg == this.healthWeightKg &&
          other.healthBedMinute == this.healthBedMinute &&
          other.healthWakeMinute == this.healthWakeMinute &&
          other.healthReadAt == this.healthReadAt);
}

class DayLogsCompanion extends UpdateCompanion<DayLog> {
  final Value<String> date;
  final Value<double?> weightKg;
  final Value<double?> waistCm;
  final Value<int?> bedMinute;
  final Value<int?> wakeMinute;
  final Value<int?> moveKcal;
  final Value<bool?> halfRice;
  final Value<bool?> fried;
  final Value<bool?> ateOut;
  final Value<String?> foodNote;
  final Value<String?> note;
  final Value<DateTime> updatedAt;
  final Value<int?> healthSteps;
  final Value<int?> healthExerciseMinutes;
  final Value<int?> healthMoveKcal;
  final Value<double?> healthWeightKg;
  final Value<int?> healthBedMinute;
  final Value<int?> healthWakeMinute;
  final Value<DateTime?> healthReadAt;
  final Value<int> rowid;
  const DayLogsCompanion({
    this.date = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.waistCm = const Value.absent(),
    this.bedMinute = const Value.absent(),
    this.wakeMinute = const Value.absent(),
    this.moveKcal = const Value.absent(),
    this.halfRice = const Value.absent(),
    this.fried = const Value.absent(),
    this.ateOut = const Value.absent(),
    this.foodNote = const Value.absent(),
    this.note = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.healthSteps = const Value.absent(),
    this.healthExerciseMinutes = const Value.absent(),
    this.healthMoveKcal = const Value.absent(),
    this.healthWeightKg = const Value.absent(),
    this.healthBedMinute = const Value.absent(),
    this.healthWakeMinute = const Value.absent(),
    this.healthReadAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DayLogsCompanion.insert({
    required String date,
    this.weightKg = const Value.absent(),
    this.waistCm = const Value.absent(),
    this.bedMinute = const Value.absent(),
    this.wakeMinute = const Value.absent(),
    this.moveKcal = const Value.absent(),
    this.halfRice = const Value.absent(),
    this.fried = const Value.absent(),
    this.ateOut = const Value.absent(),
    this.foodNote = const Value.absent(),
    this.note = const Value.absent(),
    required DateTime updatedAt,
    this.healthSteps = const Value.absent(),
    this.healthExerciseMinutes = const Value.absent(),
    this.healthMoveKcal = const Value.absent(),
    this.healthWeightKg = const Value.absent(),
    this.healthBedMinute = const Value.absent(),
    this.healthWakeMinute = const Value.absent(),
    this.healthReadAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : date = Value(date),
       updatedAt = Value(updatedAt);
  static Insertable<DayLog> custom({
    Expression<String>? date,
    Expression<double>? weightKg,
    Expression<double>? waistCm,
    Expression<int>? bedMinute,
    Expression<int>? wakeMinute,
    Expression<int>? moveKcal,
    Expression<bool>? halfRice,
    Expression<bool>? fried,
    Expression<bool>? ateOut,
    Expression<String>? foodNote,
    Expression<String>? note,
    Expression<DateTime>? updatedAt,
    Expression<int>? healthSteps,
    Expression<int>? healthExerciseMinutes,
    Expression<int>? healthMoveKcal,
    Expression<double>? healthWeightKg,
    Expression<int>? healthBedMinute,
    Expression<int>? healthWakeMinute,
    Expression<DateTime>? healthReadAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (date != null) 'date': date,
      if (weightKg != null) 'weight_kg': weightKg,
      if (waistCm != null) 'waist_cm': waistCm,
      if (bedMinute != null) 'bed_minute': bedMinute,
      if (wakeMinute != null) 'wake_minute': wakeMinute,
      if (moveKcal != null) 'move_kcal': moveKcal,
      if (halfRice != null) 'half_rice': halfRice,
      if (fried != null) 'fried': fried,
      if (ateOut != null) 'ate_out': ateOut,
      if (foodNote != null) 'food_note': foodNote,
      if (note != null) 'note': note,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (healthSteps != null) 'health_steps': healthSteps,
      if (healthExerciseMinutes != null)
        'health_exercise_minutes': healthExerciseMinutes,
      if (healthMoveKcal != null) 'health_move_kcal': healthMoveKcal,
      if (healthWeightKg != null) 'health_weight_kg': healthWeightKg,
      if (healthBedMinute != null) 'health_bed_minute': healthBedMinute,
      if (healthWakeMinute != null) 'health_wake_minute': healthWakeMinute,
      if (healthReadAt != null) 'health_read_at': healthReadAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DayLogsCompanion copyWith({
    Value<String>? date,
    Value<double?>? weightKg,
    Value<double?>? waistCm,
    Value<int?>? bedMinute,
    Value<int?>? wakeMinute,
    Value<int?>? moveKcal,
    Value<bool?>? halfRice,
    Value<bool?>? fried,
    Value<bool?>? ateOut,
    Value<String?>? foodNote,
    Value<String?>? note,
    Value<DateTime>? updatedAt,
    Value<int?>? healthSteps,
    Value<int?>? healthExerciseMinutes,
    Value<int?>? healthMoveKcal,
    Value<double?>? healthWeightKg,
    Value<int?>? healthBedMinute,
    Value<int?>? healthWakeMinute,
    Value<DateTime?>? healthReadAt,
    Value<int>? rowid,
  }) {
    return DayLogsCompanion(
      date: date ?? this.date,
      weightKg: weightKg ?? this.weightKg,
      waistCm: waistCm ?? this.waistCm,
      bedMinute: bedMinute ?? this.bedMinute,
      wakeMinute: wakeMinute ?? this.wakeMinute,
      moveKcal: moveKcal ?? this.moveKcal,
      halfRice: halfRice ?? this.halfRice,
      fried: fried ?? this.fried,
      ateOut: ateOut ?? this.ateOut,
      foodNote: foodNote ?? this.foodNote,
      note: note ?? this.note,
      updatedAt: updatedAt ?? this.updatedAt,
      healthSteps: healthSteps ?? this.healthSteps,
      healthExerciseMinutes:
          healthExerciseMinutes ?? this.healthExerciseMinutes,
      healthMoveKcal: healthMoveKcal ?? this.healthMoveKcal,
      healthWeightKg: healthWeightKg ?? this.healthWeightKg,
      healthBedMinute: healthBedMinute ?? this.healthBedMinute,
      healthWakeMinute: healthWakeMinute ?? this.healthWakeMinute,
      healthReadAt: healthReadAt ?? this.healthReadAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (weightKg.present) {
      map['weight_kg'] = Variable<double>(weightKg.value);
    }
    if (waistCm.present) {
      map['waist_cm'] = Variable<double>(waistCm.value);
    }
    if (bedMinute.present) {
      map['bed_minute'] = Variable<int>(bedMinute.value);
    }
    if (wakeMinute.present) {
      map['wake_minute'] = Variable<int>(wakeMinute.value);
    }
    if (moveKcal.present) {
      map['move_kcal'] = Variable<int>(moveKcal.value);
    }
    if (halfRice.present) {
      map['half_rice'] = Variable<bool>(halfRice.value);
    }
    if (fried.present) {
      map['fried'] = Variable<bool>(fried.value);
    }
    if (ateOut.present) {
      map['ate_out'] = Variable<bool>(ateOut.value);
    }
    if (foodNote.present) {
      map['food_note'] = Variable<String>(foodNote.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (healthSteps.present) {
      map['health_steps'] = Variable<int>(healthSteps.value);
    }
    if (healthExerciseMinutes.present) {
      map['health_exercise_minutes'] = Variable<int>(
        healthExerciseMinutes.value,
      );
    }
    if (healthMoveKcal.present) {
      map['health_move_kcal'] = Variable<int>(healthMoveKcal.value);
    }
    if (healthWeightKg.present) {
      map['health_weight_kg'] = Variable<double>(healthWeightKg.value);
    }
    if (healthBedMinute.present) {
      map['health_bed_minute'] = Variable<int>(healthBedMinute.value);
    }
    if (healthWakeMinute.present) {
      map['health_wake_minute'] = Variable<int>(healthWakeMinute.value);
    }
    if (healthReadAt.present) {
      map['health_read_at'] = Variable<DateTime>(healthReadAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DayLogsCompanion(')
          ..write('date: $date, ')
          ..write('weightKg: $weightKg, ')
          ..write('waistCm: $waistCm, ')
          ..write('bedMinute: $bedMinute, ')
          ..write('wakeMinute: $wakeMinute, ')
          ..write('moveKcal: $moveKcal, ')
          ..write('halfRice: $halfRice, ')
          ..write('fried: $fried, ')
          ..write('ateOut: $ateOut, ')
          ..write('foodNote: $foodNote, ')
          ..write('note: $note, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('healthSteps: $healthSteps, ')
          ..write('healthExerciseMinutes: $healthExerciseMinutes, ')
          ..write('healthMoveKcal: $healthMoveKcal, ')
          ..write('healthWeightKg: $healthWeightKg, ')
          ..write('healthBedMinute: $healthBedMinute, ')
          ..write('healthWakeMinute: $healthWakeMinute, ')
          ..write('healthReadAt: $healthReadAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SessionLogsTable extends SessionLogs
    with TableInfo<$SessionLogsTable, SessionLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roundsMeta = const VerificationMeta('rounds');
  @override
  late final GeneratedColumn<int> rounds = GeneratedColumn<int>(
    'rounds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _doneMeta = const VerificationMeta('done');
  @override
  late final GeneratedColumn<bool> done = GeneratedColumn<bool>(
    'done',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("done" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    date,
    sessionId,
    rounds,
    done,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'session_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<SessionLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('rounds')) {
      context.handle(
        _roundsMeta,
        rounds.isAcceptableOrUnknown(data['rounds']!, _roundsMeta),
      );
    }
    if (data.containsKey('done')) {
      context.handle(
        _doneMeta,
        done.isAcceptableOrUnknown(data['done']!, _doneMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SessionLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SessionLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      rounds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rounds'],
      )!,
      done: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}done'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $SessionLogsTable createAlias(String alias) {
    return $SessionLogsTable(attachedDatabase, alias);
  }
}

class SessionLog extends DataClass implements Insertable<SessionLog> {
  final String id;
  final String date;

  /// The plan's session id: strength-a, strength-b, run, walk.
  final String sessionId;

  /// Rounds completed, for a circuit.
  final int rounds;

  /// Done, for a run or a walk.
  final bool done;
  final DateTime updatedAt;
  const SessionLog({
    required this.id,
    required this.date,
    required this.sessionId,
    required this.rounds,
    required this.done,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['date'] = Variable<String>(date);
    map['session_id'] = Variable<String>(sessionId);
    map['rounds'] = Variable<int>(rounds);
    map['done'] = Variable<bool>(done);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  SessionLogsCompanion toCompanion(bool nullToAbsent) {
    return SessionLogsCompanion(
      id: Value(id),
      date: Value(date),
      sessionId: Value(sessionId),
      rounds: Value(rounds),
      done: Value(done),
      updatedAt: Value(updatedAt),
    );
  }

  factory SessionLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SessionLog(
      id: serializer.fromJson<String>(json['id']),
      date: serializer.fromJson<String>(json['date']),
      sessionId: serializer.fromJson<String>(json['sessionId']),
      rounds: serializer.fromJson<int>(json['rounds']),
      done: serializer.fromJson<bool>(json['done']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'date': serializer.toJson<String>(date),
      'sessionId': serializer.toJson<String>(sessionId),
      'rounds': serializer.toJson<int>(rounds),
      'done': serializer.toJson<bool>(done),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  SessionLog copyWith({
    String? id,
    String? date,
    String? sessionId,
    int? rounds,
    bool? done,
    DateTime? updatedAt,
  }) => SessionLog(
    id: id ?? this.id,
    date: date ?? this.date,
    sessionId: sessionId ?? this.sessionId,
    rounds: rounds ?? this.rounds,
    done: done ?? this.done,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  SessionLog copyWithCompanion(SessionLogsCompanion data) {
    return SessionLog(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      rounds: data.rounds.present ? data.rounds.value : this.rounds,
      done: data.done.present ? data.done.value : this.done,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SessionLog(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('sessionId: $sessionId, ')
          ..write('rounds: $rounds, ')
          ..write('done: $done, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, date, sessionId, rounds, done, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SessionLog &&
          other.id == this.id &&
          other.date == this.date &&
          other.sessionId == this.sessionId &&
          other.rounds == this.rounds &&
          other.done == this.done &&
          other.updatedAt == this.updatedAt);
}

class SessionLogsCompanion extends UpdateCompanion<SessionLog> {
  final Value<String> id;
  final Value<String> date;
  final Value<String> sessionId;
  final Value<int> rounds;
  final Value<bool> done;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const SessionLogsCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.rounds = const Value.absent(),
    this.done = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SessionLogsCompanion.insert({
    required String id,
    required String date,
    required String sessionId,
    this.rounds = const Value.absent(),
    this.done = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       date = Value(date),
       sessionId = Value(sessionId),
       updatedAt = Value(updatedAt);
  static Insertable<SessionLog> custom({
    Expression<String>? id,
    Expression<String>? date,
    Expression<String>? sessionId,
    Expression<int>? rounds,
    Expression<bool>? done,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (sessionId != null) 'session_id': sessionId,
      if (rounds != null) 'rounds': rounds,
      if (done != null) 'done': done,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SessionLogsCompanion copyWith({
    Value<String>? id,
    Value<String>? date,
    Value<String>? sessionId,
    Value<int>? rounds,
    Value<bool>? done,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return SessionLogsCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      sessionId: sessionId ?? this.sessionId,
      rounds: rounds ?? this.rounds,
      done: done ?? this.done,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (rounds.present) {
      map['rounds'] = Variable<int>(rounds.value);
    }
    if (done.present) {
      map['done'] = Variable<bool>(done.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionLogsCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('sessionId: $sessionId, ')
          ..write('rounds: $rounds, ')
          ..write('done: $done, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExerciseLogsTable extends ExerciseLogs
    with TableInfo<$ExerciseLogsTable, ExerciseLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExerciseLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _sessionLogIdMeta = const VerificationMeta(
    'sessionLogId',
  );
  @override
  late final GeneratedColumn<String> sessionLogId = GeneratedColumn<String>(
    'session_log_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES session_logs (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _exerciseIdMeta = const VerificationMeta(
    'exerciseId',
  );
  @override
  late final GeneratedColumn<String> exerciseId = GeneratedColumn<String>(
    'exercise_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<int?>, String> reps =
      GeneratedColumn<String>(
        'reps',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<List<int?>>($ExerciseLogsTable.$converterreps);
  @override
  late final GeneratedColumnWithTypeConverter<Effort?, String> effort =
      GeneratedColumn<String>(
        'effort',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Effort?>($ExerciseLogsTable.$convertereffortn);
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    sessionLogId,
    exerciseId,
    reps,
    effort,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exercise_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExerciseLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('session_log_id')) {
      context.handle(
        _sessionLogIdMeta,
        sessionLogId.isAcceptableOrUnknown(
          data['session_log_id']!,
          _sessionLogIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sessionLogIdMeta);
    }
    if (data.containsKey('exercise_id')) {
      context.handle(
        _exerciseIdMeta,
        exerciseId.isAcceptableOrUnknown(data['exercise_id']!, _exerciseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_exerciseIdMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {sessionLogId, exerciseId};
  @override
  ExerciseLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExerciseLog(
      sessionLogId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_log_id'],
      )!,
      exerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise_id'],
      )!,
      reps: $ExerciseLogsTable.$converterreps.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}reps'],
        )!,
      ),
      effort: $ExerciseLogsTable.$convertereffortn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}effort'],
        ),
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ExerciseLogsTable createAlias(String alias) {
    return $ExerciseLogsTable(attachedDatabase, alias);
  }

  static TypeConverter<List<int?>, String> $converterreps =
      const RepsConverter();
  static JsonTypeConverter2<Effort, String, String> $convertereffort =
      const EnumNameConverter<Effort>(Effort.values);
  static JsonTypeConverter2<Effort?, String?, String?> $convertereffortn =
      JsonTypeConverter2.asNullable($convertereffort);
}

class ExerciseLog extends DataClass implements Insertable<ExerciseLog> {
  final String sessionLogId;
  final String exerciseId;

  /// One value per round; null for a round with nothing entered.
  final List<int?> reps;
  final Effort? effort;
  final DateTime updatedAt;
  const ExerciseLog({
    required this.sessionLogId,
    required this.exerciseId,
    required this.reps,
    this.effort,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['session_log_id'] = Variable<String>(sessionLogId);
    map['exercise_id'] = Variable<String>(exerciseId);
    {
      map['reps'] = Variable<String>(
        $ExerciseLogsTable.$converterreps.toSql(reps),
      );
    }
    if (!nullToAbsent || effort != null) {
      map['effort'] = Variable<String>(
        $ExerciseLogsTable.$convertereffortn.toSql(effort),
      );
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ExerciseLogsCompanion toCompanion(bool nullToAbsent) {
    return ExerciseLogsCompanion(
      sessionLogId: Value(sessionLogId),
      exerciseId: Value(exerciseId),
      reps: Value(reps),
      effort: effort == null && nullToAbsent
          ? const Value.absent()
          : Value(effort),
      updatedAt: Value(updatedAt),
    );
  }

  factory ExerciseLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExerciseLog(
      sessionLogId: serializer.fromJson<String>(json['sessionLogId']),
      exerciseId: serializer.fromJson<String>(json['exerciseId']),
      reps: serializer.fromJson<List<int?>>(json['reps']),
      effort: $ExerciseLogsTable.$convertereffortn.fromJson(
        serializer.fromJson<String?>(json['effort']),
      ),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'sessionLogId': serializer.toJson<String>(sessionLogId),
      'exerciseId': serializer.toJson<String>(exerciseId),
      'reps': serializer.toJson<List<int?>>(reps),
      'effort': serializer.toJson<String?>(
        $ExerciseLogsTable.$convertereffortn.toJson(effort),
      ),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ExerciseLog copyWith({
    String? sessionLogId,
    String? exerciseId,
    List<int?>? reps,
    Value<Effort?> effort = const Value.absent(),
    DateTime? updatedAt,
  }) => ExerciseLog(
    sessionLogId: sessionLogId ?? this.sessionLogId,
    exerciseId: exerciseId ?? this.exerciseId,
    reps: reps ?? this.reps,
    effort: effort.present ? effort.value : this.effort,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ExerciseLog copyWithCompanion(ExerciseLogsCompanion data) {
    return ExerciseLog(
      sessionLogId: data.sessionLogId.present
          ? data.sessionLogId.value
          : this.sessionLogId,
      exerciseId: data.exerciseId.present
          ? data.exerciseId.value
          : this.exerciseId,
      reps: data.reps.present ? data.reps.value : this.reps,
      effort: data.effort.present ? data.effort.value : this.effort,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExerciseLog(')
          ..write('sessionLogId: $sessionLogId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('reps: $reps, ')
          ..write('effort: $effort, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(sessionLogId, exerciseId, reps, effort, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExerciseLog &&
          other.sessionLogId == this.sessionLogId &&
          other.exerciseId == this.exerciseId &&
          other.reps == this.reps &&
          other.effort == this.effort &&
          other.updatedAt == this.updatedAt);
}

class ExerciseLogsCompanion extends UpdateCompanion<ExerciseLog> {
  final Value<String> sessionLogId;
  final Value<String> exerciseId;
  final Value<List<int?>> reps;
  final Value<Effort?> effort;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ExerciseLogsCompanion({
    this.sessionLogId = const Value.absent(),
    this.exerciseId = const Value.absent(),
    this.reps = const Value.absent(),
    this.effort = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExerciseLogsCompanion.insert({
    required String sessionLogId,
    required String exerciseId,
    required List<int?> reps,
    this.effort = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : sessionLogId = Value(sessionLogId),
       exerciseId = Value(exerciseId),
       reps = Value(reps),
       updatedAt = Value(updatedAt);
  static Insertable<ExerciseLog> custom({
    Expression<String>? sessionLogId,
    Expression<String>? exerciseId,
    Expression<String>? reps,
    Expression<String>? effort,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (sessionLogId != null) 'session_log_id': sessionLogId,
      if (exerciseId != null) 'exercise_id': exerciseId,
      if (reps != null) 'reps': reps,
      if (effort != null) 'effort': effort,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExerciseLogsCompanion copyWith({
    Value<String>? sessionLogId,
    Value<String>? exerciseId,
    Value<List<int?>>? reps,
    Value<Effort?>? effort,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return ExerciseLogsCompanion(
      sessionLogId: sessionLogId ?? this.sessionLogId,
      exerciseId: exerciseId ?? this.exerciseId,
      reps: reps ?? this.reps,
      effort: effort ?? this.effort,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sessionLogId.present) {
      map['session_log_id'] = Variable<String>(sessionLogId.value);
    }
    if (exerciseId.present) {
      map['exercise_id'] = Variable<String>(exerciseId.value);
    }
    if (reps.present) {
      map['reps'] = Variable<String>(
        $ExerciseLogsTable.$converterreps.toSql(reps.value),
      );
    }
    if (effort.present) {
      map['effort'] = Variable<String>(
        $ExerciseLogsTable.$convertereffortn.toSql(effort.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExerciseLogsCompanion(')
          ..write('sessionLogId: $sessionLogId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('reps: $reps, ')
          ..write('effort: $effort, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FoodItemsTable extends FoodItems
    with TableInfo<$FoodItemsTable, FoodItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FoodItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _shortNameMeta = const VerificationMeta(
    'shortName',
  );
  @override
  late final GeneratedColumn<String> shortName = GeneratedColumn<String>(
    'short_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _proteinGMeta = const VerificationMeta(
    'proteinG',
  );
  @override
  late final GeneratedColumn<double> proteinG = GeneratedColumn<double>(
    'protein_g',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kcalMeta = const VerificationMeta('kcal');
  @override
  late final GeneratedColumn<int> kcal = GeneratedColumn<int>(
    'kcal',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _archivedMeta = const VerificationMeta(
    'archived',
  );
  @override
  late final GeneratedColumn<bool> archived = GeneratedColumn<bool>(
    'archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<FoodRating, String> rating =
      GeneratedColumn<String>(
        'rating',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('green'),
      ).withConverter<FoodRating>($FoodItemsTable.$converterrating);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    shortName,
    proteinG,
    kcal,
    sortOrder,
    archived,
    updatedAt,
    rating,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'food_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<FoodItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('short_name')) {
      context.handle(
        _shortNameMeta,
        shortName.isAcceptableOrUnknown(data['short_name']!, _shortNameMeta),
      );
    } else if (isInserting) {
      context.missing(_shortNameMeta);
    }
    if (data.containsKey('protein_g')) {
      context.handle(
        _proteinGMeta,
        proteinG.isAcceptableOrUnknown(data['protein_g']!, _proteinGMeta),
      );
    } else if (isInserting) {
      context.missing(_proteinGMeta);
    }
    if (data.containsKey('kcal')) {
      context.handle(
        _kcalMeta,
        kcal.isAcceptableOrUnknown(data['kcal']!, _kcalMeta),
      );
    } else if (isInserting) {
      context.missing(_kcalMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    if (data.containsKey('archived')) {
      context.handle(
        _archivedMeta,
        archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FoodItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FoodItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      shortName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}short_name'],
      )!,
      proteinG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}protein_g'],
      )!,
      kcal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}kcal'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      archived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}archived'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      rating: $FoodItemsTable.$converterrating.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}rating'],
        )!,
      ),
    );
  }

  @override
  $FoodItemsTable createAlias(String alias) {
    return $FoodItemsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<FoodRating, String, String> $converterrating =
      const EnumNameConverter<FoodRating>(FoodRating.values);
}

class FoodItem extends DataClass implements Insertable<FoodItem> {
  final String id;

  /// On the chip: "2 boiled eggs".
  final String name;

  /// In the export's Food line: "2 eggs".
  final String shortName;
  final double proteinG;
  final int kcal;
  final int sortOrder;

  /// Hidden from the chips but kept, because past entries came from it.
  final bool archived;
  final DateTime updatedAt;

  /// Green or red (schema v4). Chips made before it are green.
  final FoodRating rating;
  const FoodItem({
    required this.id,
    required this.name,
    required this.shortName,
    required this.proteinG,
    required this.kcal,
    required this.sortOrder,
    required this.archived,
    required this.updatedAt,
    required this.rating,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['short_name'] = Variable<String>(shortName);
    map['protein_g'] = Variable<double>(proteinG);
    map['kcal'] = Variable<int>(kcal);
    map['sort_order'] = Variable<int>(sortOrder);
    map['archived'] = Variable<bool>(archived);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    {
      map['rating'] = Variable<String>(
        $FoodItemsTable.$converterrating.toSql(rating),
      );
    }
    return map;
  }

  FoodItemsCompanion toCompanion(bool nullToAbsent) {
    return FoodItemsCompanion(
      id: Value(id),
      name: Value(name),
      shortName: Value(shortName),
      proteinG: Value(proteinG),
      kcal: Value(kcal),
      sortOrder: Value(sortOrder),
      archived: Value(archived),
      updatedAt: Value(updatedAt),
      rating: Value(rating),
    );
  }

  factory FoodItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FoodItem(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      shortName: serializer.fromJson<String>(json['shortName']),
      proteinG: serializer.fromJson<double>(json['proteinG']),
      kcal: serializer.fromJson<int>(json['kcal']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      archived: serializer.fromJson<bool>(json['archived']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      rating: $FoodItemsTable.$converterrating.fromJson(
        serializer.fromJson<String>(json['rating']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'shortName': serializer.toJson<String>(shortName),
      'proteinG': serializer.toJson<double>(proteinG),
      'kcal': serializer.toJson<int>(kcal),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'archived': serializer.toJson<bool>(archived),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'rating': serializer.toJson<String>(
        $FoodItemsTable.$converterrating.toJson(rating),
      ),
    };
  }

  FoodItem copyWith({
    String? id,
    String? name,
    String? shortName,
    double? proteinG,
    int? kcal,
    int? sortOrder,
    bool? archived,
    DateTime? updatedAt,
    FoodRating? rating,
  }) => FoodItem(
    id: id ?? this.id,
    name: name ?? this.name,
    shortName: shortName ?? this.shortName,
    proteinG: proteinG ?? this.proteinG,
    kcal: kcal ?? this.kcal,
    sortOrder: sortOrder ?? this.sortOrder,
    archived: archived ?? this.archived,
    updatedAt: updatedAt ?? this.updatedAt,
    rating: rating ?? this.rating,
  );
  FoodItem copyWithCompanion(FoodItemsCompanion data) {
    return FoodItem(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      shortName: data.shortName.present ? data.shortName.value : this.shortName,
      proteinG: data.proteinG.present ? data.proteinG.value : this.proteinG,
      kcal: data.kcal.present ? data.kcal.value : this.kcal,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      archived: data.archived.present ? data.archived.value : this.archived,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      rating: data.rating.present ? data.rating.value : this.rating,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FoodItem(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('shortName: $shortName, ')
          ..write('proteinG: $proteinG, ')
          ..write('kcal: $kcal, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('archived: $archived, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rating: $rating')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    shortName,
    proteinG,
    kcal,
    sortOrder,
    archived,
    updatedAt,
    rating,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FoodItem &&
          other.id == this.id &&
          other.name == this.name &&
          other.shortName == this.shortName &&
          other.proteinG == this.proteinG &&
          other.kcal == this.kcal &&
          other.sortOrder == this.sortOrder &&
          other.archived == this.archived &&
          other.updatedAt == this.updatedAt &&
          other.rating == this.rating);
}

class FoodItemsCompanion extends UpdateCompanion<FoodItem> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> shortName;
  final Value<double> proteinG;
  final Value<int> kcal;
  final Value<int> sortOrder;
  final Value<bool> archived;
  final Value<DateTime> updatedAt;
  final Value<FoodRating> rating;
  final Value<int> rowid;
  const FoodItemsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.shortName = const Value.absent(),
    this.proteinG = const Value.absent(),
    this.kcal = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.archived = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rating = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FoodItemsCompanion.insert({
    required String id,
    required String name,
    required String shortName,
    required double proteinG,
    required int kcal,
    required int sortOrder,
    this.archived = const Value.absent(),
    required DateTime updatedAt,
    this.rating = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       shortName = Value(shortName),
       proteinG = Value(proteinG),
       kcal = Value(kcal),
       sortOrder = Value(sortOrder),
       updatedAt = Value(updatedAt);
  static Insertable<FoodItem> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? shortName,
    Expression<double>? proteinG,
    Expression<int>? kcal,
    Expression<int>? sortOrder,
    Expression<bool>? archived,
    Expression<DateTime>? updatedAt,
    Expression<String>? rating,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (shortName != null) 'short_name': shortName,
      if (proteinG != null) 'protein_g': proteinG,
      if (kcal != null) 'kcal': kcal,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (archived != null) 'archived': archived,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rating != null) 'rating': rating,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FoodItemsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? shortName,
    Value<double>? proteinG,
    Value<int>? kcal,
    Value<int>? sortOrder,
    Value<bool>? archived,
    Value<DateTime>? updatedAt,
    Value<FoodRating>? rating,
    Value<int>? rowid,
  }) {
    return FoodItemsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      shortName: shortName ?? this.shortName,
      proteinG: proteinG ?? this.proteinG,
      kcal: kcal ?? this.kcal,
      sortOrder: sortOrder ?? this.sortOrder,
      archived: archived ?? this.archived,
      updatedAt: updatedAt ?? this.updatedAt,
      rating: rating ?? this.rating,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (shortName.present) {
      map['short_name'] = Variable<String>(shortName.value);
    }
    if (proteinG.present) {
      map['protein_g'] = Variable<double>(proteinG.value);
    }
    if (kcal.present) {
      map['kcal'] = Variable<int>(kcal.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rating.present) {
      map['rating'] = Variable<String>(
        $FoodItemsTable.$converterrating.toSql(rating.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FoodItemsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('shortName: $shortName, ')
          ..write('proteinG: $proteinG, ')
          ..write('kcal: $kcal, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('archived: $archived, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rating: $rating, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FoodEntriesTable extends FoodEntries
    with TableInfo<$FoodEntriesTable, FoodEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FoodEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _foodItemIdMeta = const VerificationMeta(
    'foodItemId',
  );
  @override
  late final GeneratedColumn<String> foodItemId = GeneratedColumn<String>(
    'food_item_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _proteinGMeta = const VerificationMeta(
    'proteinG',
  );
  @override
  late final GeneratedColumn<double> proteinG = GeneratedColumn<double>(
    'protein_g',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _kcalMeta = const VerificationMeta('kcal');
  @override
  late final GeneratedColumn<int> kcal = GeneratedColumn<int>(
    'kcal',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _eatenAtMeta = const VerificationMeta(
    'eatenAt',
  );
  @override
  late final GeneratedColumn<DateTime> eatenAt = GeneratedColumn<DateTime>(
    'eaten_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    date,
    foodItemId,
    name,
    proteinG,
    kcal,
    eatenAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'food_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<FoodEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('food_item_id')) {
      context.handle(
        _foodItemIdMeta,
        foodItemId.isAcceptableOrUnknown(
          data['food_item_id']!,
          _foodItemIdMeta,
        ),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('protein_g')) {
      context.handle(
        _proteinGMeta,
        proteinG.isAcceptableOrUnknown(data['protein_g']!, _proteinGMeta),
      );
    }
    if (data.containsKey('kcal')) {
      context.handle(
        _kcalMeta,
        kcal.isAcceptableOrUnknown(data['kcal']!, _kcalMeta),
      );
    }
    if (data.containsKey('eaten_at')) {
      context.handle(
        _eatenAtMeta,
        eatenAt.isAcceptableOrUnknown(data['eaten_at']!, _eatenAtMeta),
      );
    } else if (isInserting) {
      context.missing(_eatenAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FoodEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FoodEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      foodItemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}food_item_id'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      proteinG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}protein_g'],
      ),
      kcal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}kcal'],
      ),
      eatenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}eaten_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $FoodEntriesTable createAlias(String alias) {
    return $FoodEntriesTable(attachedDatabase, alias);
  }
}

class FoodEntry extends DataClass implements Insertable<FoodEntry> {
  final String id;
  final String date;
  final String? foodItemId;
  final String name;
  final double? proteinG;
  final int? kcal;
  final DateTime eatenAt;
  final DateTime updatedAt;
  const FoodEntry({
    required this.id,
    required this.date,
    this.foodItemId,
    required this.name,
    this.proteinG,
    this.kcal,
    required this.eatenAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['date'] = Variable<String>(date);
    if (!nullToAbsent || foodItemId != null) {
      map['food_item_id'] = Variable<String>(foodItemId);
    }
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || proteinG != null) {
      map['protein_g'] = Variable<double>(proteinG);
    }
    if (!nullToAbsent || kcal != null) {
      map['kcal'] = Variable<int>(kcal);
    }
    map['eaten_at'] = Variable<DateTime>(eatenAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  FoodEntriesCompanion toCompanion(bool nullToAbsent) {
    return FoodEntriesCompanion(
      id: Value(id),
      date: Value(date),
      foodItemId: foodItemId == null && nullToAbsent
          ? const Value.absent()
          : Value(foodItemId),
      name: Value(name),
      proteinG: proteinG == null && nullToAbsent
          ? const Value.absent()
          : Value(proteinG),
      kcal: kcal == null && nullToAbsent ? const Value.absent() : Value(kcal),
      eatenAt: Value(eatenAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory FoodEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FoodEntry(
      id: serializer.fromJson<String>(json['id']),
      date: serializer.fromJson<String>(json['date']),
      foodItemId: serializer.fromJson<String?>(json['foodItemId']),
      name: serializer.fromJson<String>(json['name']),
      proteinG: serializer.fromJson<double?>(json['proteinG']),
      kcal: serializer.fromJson<int?>(json['kcal']),
      eatenAt: serializer.fromJson<DateTime>(json['eatenAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'date': serializer.toJson<String>(date),
      'foodItemId': serializer.toJson<String?>(foodItemId),
      'name': serializer.toJson<String>(name),
      'proteinG': serializer.toJson<double?>(proteinG),
      'kcal': serializer.toJson<int?>(kcal),
      'eatenAt': serializer.toJson<DateTime>(eatenAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  FoodEntry copyWith({
    String? id,
    String? date,
    Value<String?> foodItemId = const Value.absent(),
    String? name,
    Value<double?> proteinG = const Value.absent(),
    Value<int?> kcal = const Value.absent(),
    DateTime? eatenAt,
    DateTime? updatedAt,
  }) => FoodEntry(
    id: id ?? this.id,
    date: date ?? this.date,
    foodItemId: foodItemId.present ? foodItemId.value : this.foodItemId,
    name: name ?? this.name,
    proteinG: proteinG.present ? proteinG.value : this.proteinG,
    kcal: kcal.present ? kcal.value : this.kcal,
    eatenAt: eatenAt ?? this.eatenAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  FoodEntry copyWithCompanion(FoodEntriesCompanion data) {
    return FoodEntry(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      foodItemId: data.foodItemId.present
          ? data.foodItemId.value
          : this.foodItemId,
      name: data.name.present ? data.name.value : this.name,
      proteinG: data.proteinG.present ? data.proteinG.value : this.proteinG,
      kcal: data.kcal.present ? data.kcal.value : this.kcal,
      eatenAt: data.eatenAt.present ? data.eatenAt.value : this.eatenAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FoodEntry(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('foodItemId: $foodItemId, ')
          ..write('name: $name, ')
          ..write('proteinG: $proteinG, ')
          ..write('kcal: $kcal, ')
          ..write('eatenAt: $eatenAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    date,
    foodItemId,
    name,
    proteinG,
    kcal,
    eatenAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FoodEntry &&
          other.id == this.id &&
          other.date == this.date &&
          other.foodItemId == this.foodItemId &&
          other.name == this.name &&
          other.proteinG == this.proteinG &&
          other.kcal == this.kcal &&
          other.eatenAt == this.eatenAt &&
          other.updatedAt == this.updatedAt);
}

class FoodEntriesCompanion extends UpdateCompanion<FoodEntry> {
  final Value<String> id;
  final Value<String> date;
  final Value<String?> foodItemId;
  final Value<String> name;
  final Value<double?> proteinG;
  final Value<int?> kcal;
  final Value<DateTime> eatenAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const FoodEntriesCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.foodItemId = const Value.absent(),
    this.name = const Value.absent(),
    this.proteinG = const Value.absent(),
    this.kcal = const Value.absent(),
    this.eatenAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FoodEntriesCompanion.insert({
    required String id,
    required String date,
    this.foodItemId = const Value.absent(),
    required String name,
    this.proteinG = const Value.absent(),
    this.kcal = const Value.absent(),
    required DateTime eatenAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       date = Value(date),
       name = Value(name),
       eatenAt = Value(eatenAt),
       updatedAt = Value(updatedAt);
  static Insertable<FoodEntry> custom({
    Expression<String>? id,
    Expression<String>? date,
    Expression<String>? foodItemId,
    Expression<String>? name,
    Expression<double>? proteinG,
    Expression<int>? kcal,
    Expression<DateTime>? eatenAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (foodItemId != null) 'food_item_id': foodItemId,
      if (name != null) 'name': name,
      if (proteinG != null) 'protein_g': proteinG,
      if (kcal != null) 'kcal': kcal,
      if (eatenAt != null) 'eaten_at': eatenAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FoodEntriesCompanion copyWith({
    Value<String>? id,
    Value<String>? date,
    Value<String?>? foodItemId,
    Value<String>? name,
    Value<double?>? proteinG,
    Value<int?>? kcal,
    Value<DateTime>? eatenAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return FoodEntriesCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      foodItemId: foodItemId ?? this.foodItemId,
      name: name ?? this.name,
      proteinG: proteinG ?? this.proteinG,
      kcal: kcal ?? this.kcal,
      eatenAt: eatenAt ?? this.eatenAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (foodItemId.present) {
      map['food_item_id'] = Variable<String>(foodItemId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (proteinG.present) {
      map['protein_g'] = Variable<double>(proteinG.value);
    }
    if (kcal.present) {
      map['kcal'] = Variable<int>(kcal.value);
    }
    if (eatenAt.present) {
      map['eaten_at'] = Variable<DateTime>(eatenAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FoodEntriesCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('foodItemId: $foodItemId, ')
          ..write('name: $name, ')
          ..write('proteinG: $proteinG, ')
          ..write('kcal: $kcal, ')
          ..write('eatenAt: $eatenAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MissedSessionsTable extends MissedSessions
    with TableInfo<$MissedSessionsTable, MissedSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MissedSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<MissedKind?, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<MissedKind?>($MissedSessionsTable.$converterkindn);
  @override
  late final GeneratedColumnWithTypeConverter<MissedReason?, String> reason =
      GeneratedColumn<String>(
        'reason',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<MissedReason?>($MissedSessionsTable.$converterreasonn);
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _answeredAtMeta = const VerificationMeta(
    'answeredAt',
  );
  @override
  late final GeneratedColumn<DateTime> answeredAt = GeneratedColumn<DateTime>(
    'answered_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    date,
    sessionId,
    kind,
    reason,
    note,
    answeredAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'missed_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<MissedSession> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('answered_at')) {
      context.handle(
        _answeredAtMeta,
        answeredAt.isAcceptableOrUnknown(data['answered_at']!, _answeredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_answeredAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {date};
  @override
  MissedSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MissedSession(
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      kind: $MissedSessionsTable.$converterkindn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        ),
      ),
      reason: $MissedSessionsTable.$converterreasonn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}reason'],
        ),
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      answeredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}answered_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $MissedSessionsTable createAlias(String alias) {
    return $MissedSessionsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<MissedKind, String, String> $converterkind =
      const EnumNameConverter<MissedKind>(MissedKind.values);
  static JsonTypeConverter2<MissedKind?, String?, String?> $converterkindn =
      JsonTypeConverter2.asNullable($converterkind);
  static JsonTypeConverter2<MissedReason, String, String> $converterreason =
      const EnumNameConverter<MissedReason>(MissedReason.values);
  static JsonTypeConverter2<MissedReason?, String?, String?> $converterreasonn =
      JsonTypeConverter2.asNullable($converterreason);
}

class MissedSession extends DataClass implements Insertable<MissedSession> {
  /// The day the session was scheduled.
  final String date;
  final String sessionId;

  /// Null when the question was dismissed without an answer.
  final MissedKind? kind;
  final MissedReason? reason;

  /// What was done instead, for [MissedKind.replaced]: "5-hour hike"
  /// (schema v3).
  final String? note;
  final DateTime answeredAt;
  final DateTime updatedAt;
  const MissedSession({
    required this.date,
    required this.sessionId,
    this.kind,
    this.reason,
    this.note,
    required this.answeredAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['date'] = Variable<String>(date);
    map['session_id'] = Variable<String>(sessionId);
    if (!nullToAbsent || kind != null) {
      map['kind'] = Variable<String>(
        $MissedSessionsTable.$converterkindn.toSql(kind),
      );
    }
    if (!nullToAbsent || reason != null) {
      map['reason'] = Variable<String>(
        $MissedSessionsTable.$converterreasonn.toSql(reason),
      );
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['answered_at'] = Variable<DateTime>(answeredAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  MissedSessionsCompanion toCompanion(bool nullToAbsent) {
    return MissedSessionsCompanion(
      date: Value(date),
      sessionId: Value(sessionId),
      kind: kind == null && nullToAbsent ? const Value.absent() : Value(kind),
      reason: reason == null && nullToAbsent
          ? const Value.absent()
          : Value(reason),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      answeredAt: Value(answeredAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory MissedSession.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MissedSession(
      date: serializer.fromJson<String>(json['date']),
      sessionId: serializer.fromJson<String>(json['sessionId']),
      kind: $MissedSessionsTable.$converterkindn.fromJson(
        serializer.fromJson<String?>(json['kind']),
      ),
      reason: $MissedSessionsTable.$converterreasonn.fromJson(
        serializer.fromJson<String?>(json['reason']),
      ),
      note: serializer.fromJson<String?>(json['note']),
      answeredAt: serializer.fromJson<DateTime>(json['answeredAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'date': serializer.toJson<String>(date),
      'sessionId': serializer.toJson<String>(sessionId),
      'kind': serializer.toJson<String?>(
        $MissedSessionsTable.$converterkindn.toJson(kind),
      ),
      'reason': serializer.toJson<String?>(
        $MissedSessionsTable.$converterreasonn.toJson(reason),
      ),
      'note': serializer.toJson<String?>(note),
      'answeredAt': serializer.toJson<DateTime>(answeredAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  MissedSession copyWith({
    String? date,
    String? sessionId,
    Value<MissedKind?> kind = const Value.absent(),
    Value<MissedReason?> reason = const Value.absent(),
    Value<String?> note = const Value.absent(),
    DateTime? answeredAt,
    DateTime? updatedAt,
  }) => MissedSession(
    date: date ?? this.date,
    sessionId: sessionId ?? this.sessionId,
    kind: kind.present ? kind.value : this.kind,
    reason: reason.present ? reason.value : this.reason,
    note: note.present ? note.value : this.note,
    answeredAt: answeredAt ?? this.answeredAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  MissedSession copyWithCompanion(MissedSessionsCompanion data) {
    return MissedSession(
      date: data.date.present ? data.date.value : this.date,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      kind: data.kind.present ? data.kind.value : this.kind,
      reason: data.reason.present ? data.reason.value : this.reason,
      note: data.note.present ? data.note.value : this.note,
      answeredAt: data.answeredAt.present
          ? data.answeredAt.value
          : this.answeredAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MissedSession(')
          ..write('date: $date, ')
          ..write('sessionId: $sessionId, ')
          ..write('kind: $kind, ')
          ..write('reason: $reason, ')
          ..write('note: $note, ')
          ..write('answeredAt: $answeredAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(date, sessionId, kind, reason, note, answeredAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MissedSession &&
          other.date == this.date &&
          other.sessionId == this.sessionId &&
          other.kind == this.kind &&
          other.reason == this.reason &&
          other.note == this.note &&
          other.answeredAt == this.answeredAt &&
          other.updatedAt == this.updatedAt);
}

class MissedSessionsCompanion extends UpdateCompanion<MissedSession> {
  final Value<String> date;
  final Value<String> sessionId;
  final Value<MissedKind?> kind;
  final Value<MissedReason?> reason;
  final Value<String?> note;
  final Value<DateTime> answeredAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const MissedSessionsCompanion({
    this.date = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.kind = const Value.absent(),
    this.reason = const Value.absent(),
    this.note = const Value.absent(),
    this.answeredAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MissedSessionsCompanion.insert({
    required String date,
    required String sessionId,
    this.kind = const Value.absent(),
    this.reason = const Value.absent(),
    this.note = const Value.absent(),
    required DateTime answeredAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : date = Value(date),
       sessionId = Value(sessionId),
       answeredAt = Value(answeredAt),
       updatedAt = Value(updatedAt);
  static Insertable<MissedSession> custom({
    Expression<String>? date,
    Expression<String>? sessionId,
    Expression<String>? kind,
    Expression<String>? reason,
    Expression<String>? note,
    Expression<DateTime>? answeredAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (date != null) 'date': date,
      if (sessionId != null) 'session_id': sessionId,
      if (kind != null) 'kind': kind,
      if (reason != null) 'reason': reason,
      if (note != null) 'note': note,
      if (answeredAt != null) 'answered_at': answeredAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MissedSessionsCompanion copyWith({
    Value<String>? date,
    Value<String>? sessionId,
    Value<MissedKind?>? kind,
    Value<MissedReason?>? reason,
    Value<String?>? note,
    Value<DateTime>? answeredAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return MissedSessionsCompanion(
      date: date ?? this.date,
      sessionId: sessionId ?? this.sessionId,
      kind: kind ?? this.kind,
      reason: reason ?? this.reason,
      note: note ?? this.note,
      answeredAt: answeredAt ?? this.answeredAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $MissedSessionsTable.$converterkindn.toSql(kind.value),
      );
    }
    if (reason.present) {
      map['reason'] = Variable<String>(
        $MissedSessionsTable.$converterreasonn.toSql(reason.value),
      );
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (answeredAt.present) {
      map['answered_at'] = Variable<DateTime>(answeredAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MissedSessionsCompanion(')
          ..write('date: $date, ')
          ..write('sessionId: $sessionId, ')
          ..write('kind: $kind, ')
          ..write('reason: $reason, ')
          ..write('note: $note, ')
          ..write('answeredAt: $answeredAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings with TableInfo<$SettingsTable, Setting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<Setting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  Setting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Setting(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class Setting extends DataClass implements Insertable<Setting> {
  final String key;
  final String value;
  final DateTime updatedAt;
  const Setting({
    required this.key,
    required this.value,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(
      key: Value(key),
      value: Value(value),
      updatedAt: Value(updatedAt),
    );
  }

  factory Setting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Setting(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Setting copyWith({String? key, String? value, DateTime? updatedAt}) =>
      Setting(
        key: key ?? this.key,
        value: value ?? this.value,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  Setting copyWithCompanion(SettingsCompanion data) {
    return Setting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Setting(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Setting &&
          other.key == this.key &&
          other.value == this.value &&
          other.updatedAt == this.updatedAt);
}

class SettingsCompanion extends UpdateCompanion<Setting> {
  final Value<String> key;
  final Value<String> value;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const SettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String key,
    required String value,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value),
       updatedAt = Value(updatedAt);
  static Insertable<Setting> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppMetaTable extends AppMeta with TableInfo<$AppMetaTable, AppMetaData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppMetaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_meta';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppMetaData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppMetaData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppMetaData(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $AppMetaTable createAlias(String alias) {
    return $AppMetaTable(attachedDatabase, alias);
  }
}

class AppMetaData extends DataClass implements Insertable<AppMetaData> {
  final String key;
  final String value;
  const AppMetaData({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  AppMetaCompanion toCompanion(bool nullToAbsent) {
    return AppMetaCompanion(key: Value(key), value: Value(value));
  }

  factory AppMetaData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppMetaData(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  AppMetaData copyWith({String? key, String? value}) =>
      AppMetaData(key: key ?? this.key, value: value ?? this.value);
  AppMetaData copyWithCompanion(AppMetaCompanion data) {
    return AppMetaData(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppMetaData(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppMetaData &&
          other.key == this.key &&
          other.value == this.value);
}

class AppMetaCompanion extends UpdateCompanion<AppMetaData> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const AppMetaCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppMetaCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<AppMetaData> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppMetaCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return AppMetaCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppMetaCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SchemaMigrationsTable extends SchemaMigrations
    with TableInfo<$SchemaMigrationsTable, SchemaMigration> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SchemaMigrationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _appliedAtMeta = const VerificationMeta(
    'appliedAt',
  );
  @override
  late final GeneratedColumn<DateTime> appliedAt = GeneratedColumn<DateTime>(
    'applied_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [version, description, appliedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'schema_migrations';
  @override
  VerificationContext validateIntegrity(
    Insertable<SchemaMigration> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('applied_at')) {
      context.handle(
        _appliedAtMeta,
        appliedAt.isAcceptableOrUnknown(data['applied_at']!, _appliedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_appliedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {version};
  @override
  SchemaMigration map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SchemaMigration(
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      appliedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}applied_at'],
      )!,
    );
  }

  @override
  $SchemaMigrationsTable createAlias(String alias) {
    return $SchemaMigrationsTable(attachedDatabase, alias);
  }
}

class SchemaMigration extends DataClass implements Insertable<SchemaMigration> {
  final int version;
  final String description;
  final DateTime appliedAt;
  const SchemaMigration({
    required this.version,
    required this.description,
    required this.appliedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['version'] = Variable<int>(version);
    map['description'] = Variable<String>(description);
    map['applied_at'] = Variable<DateTime>(appliedAt);
    return map;
  }

  SchemaMigrationsCompanion toCompanion(bool nullToAbsent) {
    return SchemaMigrationsCompanion(
      version: Value(version),
      description: Value(description),
      appliedAt: Value(appliedAt),
    );
  }

  factory SchemaMigration.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SchemaMigration(
      version: serializer.fromJson<int>(json['version']),
      description: serializer.fromJson<String>(json['description']),
      appliedAt: serializer.fromJson<DateTime>(json['appliedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'version': serializer.toJson<int>(version),
      'description': serializer.toJson<String>(description),
      'appliedAt': serializer.toJson<DateTime>(appliedAt),
    };
  }

  SchemaMigration copyWith({
    int? version,
    String? description,
    DateTime? appliedAt,
  }) => SchemaMigration(
    version: version ?? this.version,
    description: description ?? this.description,
    appliedAt: appliedAt ?? this.appliedAt,
  );
  SchemaMigration copyWithCompanion(SchemaMigrationsCompanion data) {
    return SchemaMigration(
      version: data.version.present ? data.version.value : this.version,
      description: data.description.present
          ? data.description.value
          : this.description,
      appliedAt: data.appliedAt.present ? data.appliedAt.value : this.appliedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SchemaMigration(')
          ..write('version: $version, ')
          ..write('description: $description, ')
          ..write('appliedAt: $appliedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(version, description, appliedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SchemaMigration &&
          other.version == this.version &&
          other.description == this.description &&
          other.appliedAt == this.appliedAt);
}

class SchemaMigrationsCompanion extends UpdateCompanion<SchemaMigration> {
  final Value<int> version;
  final Value<String> description;
  final Value<DateTime> appliedAt;
  const SchemaMigrationsCompanion({
    this.version = const Value.absent(),
    this.description = const Value.absent(),
    this.appliedAt = const Value.absent(),
  });
  SchemaMigrationsCompanion.insert({
    this.version = const Value.absent(),
    required String description,
    required DateTime appliedAt,
  }) : description = Value(description),
       appliedAt = Value(appliedAt);
  static Insertable<SchemaMigration> custom({
    Expression<int>? version,
    Expression<String>? description,
    Expression<DateTime>? appliedAt,
  }) {
    return RawValuesInsertable({
      if (version != null) 'version': version,
      if (description != null) 'description': description,
      if (appliedAt != null) 'applied_at': appliedAt,
    });
  }

  SchemaMigrationsCompanion copyWith({
    Value<int>? version,
    Value<String>? description,
    Value<DateTime>? appliedAt,
  }) {
    return SchemaMigrationsCompanion(
      version: version ?? this.version,
      description: description ?? this.description,
      appliedAt: appliedAt ?? this.appliedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (appliedAt.present) {
      map['applied_at'] = Variable<DateTime>(appliedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SchemaMigrationsCompanion(')
          ..write('version: $version, ')
          ..write('description: $description, ')
          ..write('appliedAt: $appliedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $DayLogsTable dayLogs = $DayLogsTable(this);
  late final $SessionLogsTable sessionLogs = $SessionLogsTable(this);
  late final $ExerciseLogsTable exerciseLogs = $ExerciseLogsTable(this);
  late final $FoodItemsTable foodItems = $FoodItemsTable(this);
  late final $FoodEntriesTable foodEntries = $FoodEntriesTable(this);
  late final $MissedSessionsTable missedSessions = $MissedSessionsTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  late final $AppMetaTable appMeta = $AppMetaTable(this);
  late final $SchemaMigrationsTable schemaMigrations = $SchemaMigrationsTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    dayLogs,
    sessionLogs,
    exerciseLogs,
    foodItems,
    foodEntries,
    missedSessions,
    settings,
    appMeta,
    schemaMigrations,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'session_logs',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('exercise_logs', kind: UpdateKind.delete)],
    ),
  ]);
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $$DayLogsTableCreateCompanionBuilder = DayLogsCompanion Function({
  required String date,
  Value<double?> weightKg,
  Value<double?> waistCm,
  Value<int?> bedMinute,
  Value<int?> wakeMinute,
  Value<int?> moveKcal,
  Value<bool?> halfRice,
  Value<bool?> fried,
  Value<bool?> ateOut,
  Value<String?> foodNote,
  Value<String?> note,
  required DateTime updatedAt,
  Value<int?> healthSteps,
  Value<int?> healthExerciseMinutes,
  Value<int?> healthMoveKcal,
  Value<double?> healthWeightKg,
  Value<int?> healthBedMinute,
  Value<int?> healthWakeMinute,
  Value<DateTime?> healthReadAt,
  Value<int> rowid,
});
typedef $$DayLogsTableUpdateCompanionBuilder = DayLogsCompanion Function({
  Value<String> date,
  Value<double?> weightKg,
  Value<double?> waistCm,
  Value<int?> bedMinute,
  Value<int?> wakeMinute,
  Value<int?> moveKcal,
  Value<bool?> halfRice,
  Value<bool?> fried,
  Value<bool?> ateOut,
  Value<String?> foodNote,
  Value<String?> note,
  Value<DateTime> updatedAt,
  Value<int?> healthSteps,
  Value<int?> healthExerciseMinutes,
  Value<int?> healthMoveKcal,
  Value<double?> healthWeightKg,
  Value<int?> healthBedMinute,
  Value<int?> healthWakeMinute,
  Value<DateTime?> healthReadAt,
  Value<int> rowid,
});

class $$DayLogsTableFilterComposer
    extends Composer<_$AppDatabase, $DayLogsTable> {
  $$DayLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get waistCm => $composableBuilder(
    column: $table.waistCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bedMinute => $composableBuilder(
    column: $table.bedMinute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wakeMinute => $composableBuilder(
    column: $table.wakeMinute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get moveKcal => $composableBuilder(
    column: $table.moveKcal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get halfRice => $composableBuilder(
    column: $table.halfRice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get fried => $composableBuilder(
    column: $table.fried,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get ateOut => $composableBuilder(
    column: $table.ateOut,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get foodNote => $composableBuilder(
    column: $table.foodNote,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get healthSteps => $composableBuilder(
    column: $table.healthSteps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get healthExerciseMinutes => $composableBuilder(
    column: $table.healthExerciseMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get healthMoveKcal => $composableBuilder(
    column: $table.healthMoveKcal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get healthWeightKg => $composableBuilder(
    column: $table.healthWeightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get healthBedMinute => $composableBuilder(
    column: $table.healthBedMinute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get healthWakeMinute => $composableBuilder(
    column: $table.healthWakeMinute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get healthReadAt => $composableBuilder(
    column: $table.healthReadAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DayLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $DayLogsTable> {
  $$DayLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get waistCm => $composableBuilder(
    column: $table.waistCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bedMinute => $composableBuilder(
    column: $table.bedMinute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wakeMinute => $composableBuilder(
    column: $table.wakeMinute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get moveKcal => $composableBuilder(
    column: $table.moveKcal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get halfRice => $composableBuilder(
    column: $table.halfRice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get fried => $composableBuilder(
    column: $table.fried,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get ateOut => $composableBuilder(
    column: $table.ateOut,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get foodNote => $composableBuilder(
    column: $table.foodNote,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get healthSteps => $composableBuilder(
    column: $table.healthSteps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get healthExerciseMinutes => $composableBuilder(
    column: $table.healthExerciseMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get healthMoveKcal => $composableBuilder(
    column: $table.healthMoveKcal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get healthWeightKg => $composableBuilder(
    column: $table.healthWeightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get healthBedMinute => $composableBuilder(
    column: $table.healthBedMinute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get healthWakeMinute => $composableBuilder(
    column: $table.healthWakeMinute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get healthReadAt => $composableBuilder(
    column: $table.healthReadAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DayLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DayLogsTable> {
  $$DayLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<double> get weightKg =>
      $composableBuilder(column: $table.weightKg, builder: (column) => column);

  GeneratedColumn<double> get waistCm =>
      $composableBuilder(column: $table.waistCm, builder: (column) => column);

  GeneratedColumn<int> get bedMinute =>
      $composableBuilder(column: $table.bedMinute, builder: (column) => column);

  GeneratedColumn<int> get wakeMinute => $composableBuilder(
    column: $table.wakeMinute,
    builder: (column) => column,
  );

  GeneratedColumn<int> get moveKcal =>
      $composableBuilder(column: $table.moveKcal, builder: (column) => column);

  GeneratedColumn<bool> get halfRice =>
      $composableBuilder(column: $table.halfRice, builder: (column) => column);

  GeneratedColumn<bool> get fried =>
      $composableBuilder(column: $table.fried, builder: (column) => column);

  GeneratedColumn<bool> get ateOut =>
      $composableBuilder(column: $table.ateOut, builder: (column) => column);

  GeneratedColumn<String> get foodNote =>
      $composableBuilder(column: $table.foodNote, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get healthSteps => $composableBuilder(
    column: $table.healthSteps,
    builder: (column) => column,
  );

  GeneratedColumn<int> get healthExerciseMinutes => $composableBuilder(
    column: $table.healthExerciseMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get healthMoveKcal => $composableBuilder(
    column: $table.healthMoveKcal,
    builder: (column) => column,
  );

  GeneratedColumn<double> get healthWeightKg => $composableBuilder(
    column: $table.healthWeightKg,
    builder: (column) => column,
  );

  GeneratedColumn<int> get healthBedMinute => $composableBuilder(
    column: $table.healthBedMinute,
    builder: (column) => column,
  );

  GeneratedColumn<int> get healthWakeMinute => $composableBuilder(
    column: $table.healthWakeMinute,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get healthReadAt => $composableBuilder(
    column: $table.healthReadAt,
    builder: (column) => column,
  );
}

class $$DayLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DayLogsTable,
          DayLog,
          $$DayLogsTableFilterComposer,
          $$DayLogsTableOrderingComposer,
          $$DayLogsTableAnnotationComposer,
          $$DayLogsTableCreateCompanionBuilder,
          $$DayLogsTableUpdateCompanionBuilder,
          (DayLog, BaseReferences<_$AppDatabase, $DayLogsTable, DayLog>),
          DayLog,
          PrefetchHooks Function()
        > {
  $$DayLogsTableTableManager(_$AppDatabase db, $DayLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DayLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DayLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DayLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> date = const Value.absent(),
                Value<double?> weightKg = const Value.absent(),
                Value<double?> waistCm = const Value.absent(),
                Value<int?> bedMinute = const Value.absent(),
                Value<int?> wakeMinute = const Value.absent(),
                Value<int?> moveKcal = const Value.absent(),
                Value<bool?> halfRice = const Value.absent(),
                Value<bool?> fried = const Value.absent(),
                Value<bool?> ateOut = const Value.absent(),
                Value<String?> foodNote = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int?> healthSteps = const Value.absent(),
                Value<int?> healthExerciseMinutes = const Value.absent(),
                Value<int?> healthMoveKcal = const Value.absent(),
                Value<double?> healthWeightKg = const Value.absent(),
                Value<int?> healthBedMinute = const Value.absent(),
                Value<int?> healthWakeMinute = const Value.absent(),
                Value<DateTime?> healthReadAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DayLogsCompanion(
                date: date,
                weightKg: weightKg,
                waistCm: waistCm,
                bedMinute: bedMinute,
                wakeMinute: wakeMinute,
                moveKcal: moveKcal,
                halfRice: halfRice,
                fried: fried,
                ateOut: ateOut,
                foodNote: foodNote,
                note: note,
                updatedAt: updatedAt,
                healthSteps: healthSteps,
                healthExerciseMinutes: healthExerciseMinutes,
                healthMoveKcal: healthMoveKcal,
                healthWeightKg: healthWeightKg,
                healthBedMinute: healthBedMinute,
                healthWakeMinute: healthWakeMinute,
                healthReadAt: healthReadAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String date,
                Value<double?> weightKg = const Value.absent(),
                Value<double?> waistCm = const Value.absent(),
                Value<int?> bedMinute = const Value.absent(),
                Value<int?> wakeMinute = const Value.absent(),
                Value<int?> moveKcal = const Value.absent(),
                Value<bool?> halfRice = const Value.absent(),
                Value<bool?> fried = const Value.absent(),
                Value<bool?> ateOut = const Value.absent(),
                Value<String?> foodNote = const Value.absent(),
                Value<String?> note = const Value.absent(),
                required DateTime updatedAt,
                Value<int?> healthSteps = const Value.absent(),
                Value<int?> healthExerciseMinutes = const Value.absent(),
                Value<int?> healthMoveKcal = const Value.absent(),
                Value<double?> healthWeightKg = const Value.absent(),
                Value<int?> healthBedMinute = const Value.absent(),
                Value<int?> healthWakeMinute = const Value.absent(),
                Value<DateTime?> healthReadAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DayLogsCompanion.insert(
                date: date,
                weightKg: weightKg,
                waistCm: waistCm,
                bedMinute: bedMinute,
                wakeMinute: wakeMinute,
                moveKcal: moveKcal,
                halfRice: halfRice,
                fried: fried,
                ateOut: ateOut,
                foodNote: foodNote,
                note: note,
                updatedAt: updatedAt,
                healthSteps: healthSteps,
                healthExerciseMinutes: healthExerciseMinutes,
                healthMoveKcal: healthMoveKcal,
                healthWeightKg: healthWeightKg,
                healthBedMinute: healthBedMinute,
                healthWakeMinute: healthWakeMinute,
                healthReadAt: healthReadAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DayLogsTable, DayLog>(table),
                  BaseReferences<_$AppDatabase, $DayLogsTable, DayLog>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DayLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DayLogsTable,
      DayLog,
      $$DayLogsTableFilterComposer,
      $$DayLogsTableOrderingComposer,
      $$DayLogsTableAnnotationComposer,
      $$DayLogsTableCreateCompanionBuilder,
      $$DayLogsTableUpdateCompanionBuilder,
      (DayLog, BaseReferences<_$AppDatabase, $DayLogsTable, DayLog>),
      DayLog,
      PrefetchHooks Function()
    >;
typedef $$SessionLogsTableCreateCompanionBuilder =
    SessionLogsCompanion Function({
      required String id,
      required String date,
      required String sessionId,
      Value<int> rounds,
      Value<bool> done,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$SessionLogsTableUpdateCompanionBuilder =
    SessionLogsCompanion Function({
      Value<String> id,
      Value<String> date,
      Value<String> sessionId,
      Value<int> rounds,
      Value<bool> done,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$SessionLogsTableReferences
    extends BaseReferences<_$AppDatabase, $SessionLogsTable, SessionLog> {
  $$SessionLogsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ExerciseLogsTable, List<ExerciseLog>>
  _exerciseLogsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.exerciseLogs,
    aliasName: 'session_logs__id__exercise_logs__session_log_id',
  );

  $$ExerciseLogsTableProcessedTableManager get exerciseLogsRefs {
    final manager = $$ExerciseLogsTableTableManager(
      $_db,
      $_db.exerciseLogs,
    ).filter((f) => f.sessionLogId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_exerciseLogsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SessionLogsTableFilterComposer
    extends Composer<_$AppDatabase, $SessionLogsTable> {
  $$SessionLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rounds => $composableBuilder(
    column: $table.rounds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get done => $composableBuilder(
    column: $table.done,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> exerciseLogsRefs(
    Expression<bool> Function($$ExerciseLogsTableFilterComposer f) f,
  ) {
    final $$ExerciseLogsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.exerciseLogs,
      getReferencedColumn: (t) => t.sessionLogId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExerciseLogsTableFilterComposer(
            $db: $db,
            $table: $db.exerciseLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SessionLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $SessionLogsTable> {
  $$SessionLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rounds => $composableBuilder(
    column: $table.rounds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get done => $composableBuilder(
    column: $table.done,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SessionLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SessionLogsTable> {
  $$SessionLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get sessionId =>
      $composableBuilder(column: $table.sessionId, builder: (column) => column);

  GeneratedColumn<int> get rounds =>
      $composableBuilder(column: $table.rounds, builder: (column) => column);

  GeneratedColumn<bool> get done =>
      $composableBuilder(column: $table.done, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> exerciseLogsRefs<T extends Object>(
    Expression<T> Function($$ExerciseLogsTableAnnotationComposer a) f,
  ) {
    final $$ExerciseLogsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.exerciseLogs,
      getReferencedColumn: (t) => t.sessionLogId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExerciseLogsTableAnnotationComposer(
            $db: $db,
            $table: $db.exerciseLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SessionLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SessionLogsTable,
          SessionLog,
          $$SessionLogsTableFilterComposer,
          $$SessionLogsTableOrderingComposer,
          $$SessionLogsTableAnnotationComposer,
          $$SessionLogsTableCreateCompanionBuilder,
          $$SessionLogsTableUpdateCompanionBuilder,
          (SessionLog, $$SessionLogsTableReferences),
          SessionLog,
          PrefetchHooks Function({bool exerciseLogsRefs})
        > {
  $$SessionLogsTableTableManager(_$AppDatabase db, $SessionLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SessionLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SessionLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SessionLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<String> sessionId = const Value.absent(),
                Value<int> rounds = const Value.absent(),
                Value<bool> done = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SessionLogsCompanion(
                id: id,
                date: date,
                sessionId: sessionId,
                rounds: rounds,
                done: done,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String date,
                required String sessionId,
                Value<int> rounds = const Value.absent(),
                Value<bool> done = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => SessionLogsCompanion.insert(
                id: id,
                date: date,
                sessionId: sessionId,
                rounds: rounds,
                done: done,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SessionLogsTable, SessionLog>(table),
                  $$SessionLogsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({exerciseLogsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (exerciseLogsRefs) db.exerciseLogs],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (exerciseLogsRefs)
                    await $_getPrefetchedDataByColumns<
                      SessionLog,
                      $SessionLogsTable,
                      ExerciseLog,
                      $ExerciseLogsTable
                    >(
                      currentTable: table,
                      referencedTable: $$SessionLogsTableReferences
                          ._exerciseLogsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$SessionLogsTableReferences(
                            db,
                            table,
                            p0,
                          ).exerciseLogsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'session_log_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$SessionLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SessionLogsTable,
      SessionLog,
      $$SessionLogsTableFilterComposer,
      $$SessionLogsTableOrderingComposer,
      $$SessionLogsTableAnnotationComposer,
      $$SessionLogsTableCreateCompanionBuilder,
      $$SessionLogsTableUpdateCompanionBuilder,
      (SessionLog, $$SessionLogsTableReferences),
      SessionLog,
      PrefetchHooks Function({bool exerciseLogsRefs})
    >;
typedef $$ExerciseLogsTableCreateCompanionBuilder =
    ExerciseLogsCompanion Function({
      required String sessionLogId,
      required String exerciseId,
      required List<int?> reps,
      Value<Effort?> effort,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$ExerciseLogsTableUpdateCompanionBuilder =
    ExerciseLogsCompanion Function({
      Value<String> sessionLogId,
      Value<String> exerciseId,
      Value<List<int?>> reps,
      Value<Effort?> effort,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$ExerciseLogsTableReferences
    extends BaseReferences<_$AppDatabase, $ExerciseLogsTable, ExerciseLog> {
  $$ExerciseLogsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SessionLogsTable _sessionLogIdTable(_$AppDatabase db) => db
      .sessionLogs
      .createAlias('exercise_logs__session_log_id__session_logs__id');

  $$SessionLogsTableProcessedTableManager get sessionLogId {
    final $_column = $_itemColumn<String>('session_log_id')!;

    final manager = $$SessionLogsTableTableManager(
      $_db,
      $_db.sessionLogs,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionLogIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ExerciseLogsTableFilterComposer
    extends Composer<_$AppDatabase, $ExerciseLogsTable> {
  $$ExerciseLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<int?>, List<int>, String> get reps =>
      $composableBuilder(
        column: $table.reps,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Effort?, Effort, String> get effort =>
      $composableBuilder(
        column: $table.effort,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$SessionLogsTableFilterComposer get sessionLogId {
    final $$SessionLogsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionLogId,
      referencedTable: $db.sessionLogs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionLogsTableFilterComposer(
            $db: $db,
            $table: $db.sessionLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExerciseLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $ExerciseLogsTable> {
  $$ExerciseLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get effort => $composableBuilder(
    column: $table.effort,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$SessionLogsTableOrderingComposer get sessionLogId {
    final $$SessionLogsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionLogId,
      referencedTable: $db.sessionLogs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionLogsTableOrderingComposer(
            $db: $db,
            $table: $db.sessionLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExerciseLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExerciseLogsTable> {
  $$ExerciseLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<List<int?>, String> get reps =>
      $composableBuilder(column: $table.reps, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Effort?, String> get effort =>
      $composableBuilder(column: $table.effort, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$SessionLogsTableAnnotationComposer get sessionLogId {
    final $$SessionLogsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionLogId,
      referencedTable: $db.sessionLogs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionLogsTableAnnotationComposer(
            $db: $db,
            $table: $db.sessionLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExerciseLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExerciseLogsTable,
          ExerciseLog,
          $$ExerciseLogsTableFilterComposer,
          $$ExerciseLogsTableOrderingComposer,
          $$ExerciseLogsTableAnnotationComposer,
          $$ExerciseLogsTableCreateCompanionBuilder,
          $$ExerciseLogsTableUpdateCompanionBuilder,
          (ExerciseLog, $$ExerciseLogsTableReferences),
          ExerciseLog,
          PrefetchHooks Function({bool sessionLogId})
        > {
  $$ExerciseLogsTableTableManager(_$AppDatabase db, $ExerciseLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExerciseLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExerciseLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExerciseLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> sessionLogId = const Value.absent(),
                Value<String> exerciseId = const Value.absent(),
                Value<List<int?>> reps = const Value.absent(),
                Value<Effort?> effort = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExerciseLogsCompanion(
                sessionLogId: sessionLogId,
                exerciseId: exerciseId,
                reps: reps,
                effort: effort,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String sessionLogId,
                required String exerciseId,
                required List<int?> reps,
                Value<Effort?> effort = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ExerciseLogsCompanion.insert(
                sessionLogId: sessionLogId,
                exerciseId: exerciseId,
                reps: reps,
                effort: effort,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExerciseLogsTable, ExerciseLog>(table),
                  $$ExerciseLogsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sessionLogId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (sessionLogId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.sessionLogId,
                        referencedTable: $$ExerciseLogsTableReferences
                            ._sessionLogIdTable(db),
                        referencedColumn: $$ExerciseLogsTableReferences
                            ._sessionLogIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ExerciseLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExerciseLogsTable,
      ExerciseLog,
      $$ExerciseLogsTableFilterComposer,
      $$ExerciseLogsTableOrderingComposer,
      $$ExerciseLogsTableAnnotationComposer,
      $$ExerciseLogsTableCreateCompanionBuilder,
      $$ExerciseLogsTableUpdateCompanionBuilder,
      (ExerciseLog, $$ExerciseLogsTableReferences),
      ExerciseLog,
      PrefetchHooks Function({bool sessionLogId})
    >;
typedef $$FoodItemsTableCreateCompanionBuilder = FoodItemsCompanion Function({
  required String id,
  required String name,
  required String shortName,
  required double proteinG,
  required int kcal,
  required int sortOrder,
  Value<bool> archived,
  required DateTime updatedAt,
  Value<FoodRating> rating,
  Value<int> rowid,
});
typedef $$FoodItemsTableUpdateCompanionBuilder = FoodItemsCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> shortName,
  Value<double> proteinG,
  Value<int> kcal,
  Value<int> sortOrder,
  Value<bool> archived,
  Value<DateTime> updatedAt,
  Value<FoodRating> rating,
  Value<int> rowid,
});

class $$FoodItemsTableFilterComposer
    extends Composer<_$AppDatabase, $FoodItemsTable> {
  $$FoodItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shortName => $composableBuilder(
    column: $table.shortName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get proteinG => $composableBuilder(
    column: $table.proteinG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get kcal => $composableBuilder(
    column: $table.kcal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<FoodRating, FoodRating, String> get rating =>
      $composableBuilder(
        column: $table.rating,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$FoodItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $FoodItemsTable> {
  $$FoodItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shortName => $composableBuilder(
    column: $table.shortName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get proteinG => $composableBuilder(
    column: $table.proteinG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get kcal => $composableBuilder(
    column: $table.kcal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FoodItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FoodItemsTable> {
  $$FoodItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get shortName =>
      $composableBuilder(column: $table.shortName, builder: (column) => column);

  GeneratedColumn<double> get proteinG =>
      $composableBuilder(column: $table.proteinG, builder: (column) => column);

  GeneratedColumn<int> get kcal =>
      $composableBuilder(column: $table.kcal, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<bool> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<FoodRating, String> get rating =>
      $composableBuilder(column: $table.rating, builder: (column) => column);
}

class $$FoodItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FoodItemsTable,
          FoodItem,
          $$FoodItemsTableFilterComposer,
          $$FoodItemsTableOrderingComposer,
          $$FoodItemsTableAnnotationComposer,
          $$FoodItemsTableCreateCompanionBuilder,
          $$FoodItemsTableUpdateCompanionBuilder,
          (FoodItem, BaseReferences<_$AppDatabase, $FoodItemsTable, FoodItem>),
          FoodItem,
          PrefetchHooks Function()
        > {
  $$FoodItemsTableTableManager(_$AppDatabase db, $FoodItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FoodItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FoodItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FoodItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> shortName = const Value.absent(),
                Value<double> proteinG = const Value.absent(),
                Value<int> kcal = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<FoodRating> rating = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FoodItemsCompanion(
                id: id,
                name: name,
                shortName: shortName,
                proteinG: proteinG,
                kcal: kcal,
                sortOrder: sortOrder,
                archived: archived,
                updatedAt: updatedAt,
                rating: rating,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String shortName,
                required double proteinG,
                required int kcal,
                required int sortOrder,
                Value<bool> archived = const Value.absent(),
                required DateTime updatedAt,
                Value<FoodRating> rating = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FoodItemsCompanion.insert(
                id: id,
                name: name,
                shortName: shortName,
                proteinG: proteinG,
                kcal: kcal,
                sortOrder: sortOrder,
                archived: archived,
                updatedAt: updatedAt,
                rating: rating,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FoodItemsTable, FoodItem>(table),
                  BaseReferences<_$AppDatabase, $FoodItemsTable, FoodItem>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FoodItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FoodItemsTable,
      FoodItem,
      $$FoodItemsTableFilterComposer,
      $$FoodItemsTableOrderingComposer,
      $$FoodItemsTableAnnotationComposer,
      $$FoodItemsTableCreateCompanionBuilder,
      $$FoodItemsTableUpdateCompanionBuilder,
      (FoodItem, BaseReferences<_$AppDatabase, $FoodItemsTable, FoodItem>),
      FoodItem,
      PrefetchHooks Function()
    >;
typedef $$FoodEntriesTableCreateCompanionBuilder =
    FoodEntriesCompanion Function({
      required String id,
      required String date,
      Value<String?> foodItemId,
      required String name,
      Value<double?> proteinG,
      Value<int?> kcal,
      required DateTime eatenAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$FoodEntriesTableUpdateCompanionBuilder =
    FoodEntriesCompanion Function({
      Value<String> id,
      Value<String> date,
      Value<String?> foodItemId,
      Value<String> name,
      Value<double?> proteinG,
      Value<int?> kcal,
      Value<DateTime> eatenAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$FoodEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $FoodEntriesTable> {
  $$FoodEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get foodItemId => $composableBuilder(
    column: $table.foodItemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get proteinG => $composableBuilder(
    column: $table.proteinG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get kcal => $composableBuilder(
    column: $table.kcal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get eatenAt => $composableBuilder(
    column: $table.eatenAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FoodEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $FoodEntriesTable> {
  $$FoodEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get foodItemId => $composableBuilder(
    column: $table.foodItemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get proteinG => $composableBuilder(
    column: $table.proteinG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get kcal => $composableBuilder(
    column: $table.kcal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get eatenAt => $composableBuilder(
    column: $table.eatenAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FoodEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $FoodEntriesTable> {
  $$FoodEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get foodItemId => $composableBuilder(
    column: $table.foodItemId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get proteinG =>
      $composableBuilder(column: $table.proteinG, builder: (column) => column);

  GeneratedColumn<int> get kcal =>
      $composableBuilder(column: $table.kcal, builder: (column) => column);

  GeneratedColumn<DateTime> get eatenAt =>
      $composableBuilder(column: $table.eatenAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$FoodEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FoodEntriesTable,
          FoodEntry,
          $$FoodEntriesTableFilterComposer,
          $$FoodEntriesTableOrderingComposer,
          $$FoodEntriesTableAnnotationComposer,
          $$FoodEntriesTableCreateCompanionBuilder,
          $$FoodEntriesTableUpdateCompanionBuilder,
          (
            FoodEntry,
            BaseReferences<_$AppDatabase, $FoodEntriesTable, FoodEntry>,
          ),
          FoodEntry,
          PrefetchHooks Function()
        > {
  $$FoodEntriesTableTableManager(_$AppDatabase db, $FoodEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FoodEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FoodEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FoodEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<String?> foodItemId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double?> proteinG = const Value.absent(),
                Value<int?> kcal = const Value.absent(),
                Value<DateTime> eatenAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FoodEntriesCompanion(
                id: id,
                date: date,
                foodItemId: foodItemId,
                name: name,
                proteinG: proteinG,
                kcal: kcal,
                eatenAt: eatenAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String date,
                Value<String?> foodItemId = const Value.absent(),
                required String name,
                Value<double?> proteinG = const Value.absent(),
                Value<int?> kcal = const Value.absent(),
                required DateTime eatenAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => FoodEntriesCompanion.insert(
                id: id,
                date: date,
                foodItemId: foodItemId,
                name: name,
                proteinG: proteinG,
                kcal: kcal,
                eatenAt: eatenAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FoodEntriesTable, FoodEntry>(table),
                  BaseReferences<_$AppDatabase, $FoodEntriesTable, FoodEntry>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FoodEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FoodEntriesTable,
      FoodEntry,
      $$FoodEntriesTableFilterComposer,
      $$FoodEntriesTableOrderingComposer,
      $$FoodEntriesTableAnnotationComposer,
      $$FoodEntriesTableCreateCompanionBuilder,
      $$FoodEntriesTableUpdateCompanionBuilder,
      (FoodEntry, BaseReferences<_$AppDatabase, $FoodEntriesTable, FoodEntry>),
      FoodEntry,
      PrefetchHooks Function()
    >;
typedef $$MissedSessionsTableCreateCompanionBuilder =
    MissedSessionsCompanion Function({
      required String date,
      required String sessionId,
      Value<MissedKind?> kind,
      Value<MissedReason?> reason,
      Value<String?> note,
      required DateTime answeredAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$MissedSessionsTableUpdateCompanionBuilder =
    MissedSessionsCompanion Function({
      Value<String> date,
      Value<String> sessionId,
      Value<MissedKind?> kind,
      Value<MissedReason?> reason,
      Value<String?> note,
      Value<DateTime> answeredAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$MissedSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $MissedSessionsTable> {
  $$MissedSessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<MissedKind?, MissedKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<MissedReason?, MissedReason, String>
  get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get answeredAt => $composableBuilder(
    column: $table.answeredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MissedSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $MissedSessionsTable> {
  $$MissedSessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get answeredAt => $composableBuilder(
    column: $table.answeredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MissedSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MissedSessionsTable> {
  $$MissedSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get sessionId =>
      $composableBuilder(column: $table.sessionId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<MissedKind?, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumnWithTypeConverter<MissedReason?, String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get answeredAt => $composableBuilder(
    column: $table.answeredAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$MissedSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MissedSessionsTable,
          MissedSession,
          $$MissedSessionsTableFilterComposer,
          $$MissedSessionsTableOrderingComposer,
          $$MissedSessionsTableAnnotationComposer,
          $$MissedSessionsTableCreateCompanionBuilder,
          $$MissedSessionsTableUpdateCompanionBuilder,
          (
            MissedSession,
            BaseReferences<_$AppDatabase, $MissedSessionsTable, MissedSession>,
          ),
          MissedSession,
          PrefetchHooks Function()
        > {
  $$MissedSessionsTableTableManager(
    _$AppDatabase db,
    $MissedSessionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MissedSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MissedSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MissedSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> date = const Value.absent(),
                Value<String> sessionId = const Value.absent(),
                Value<MissedKind?> kind = const Value.absent(),
                Value<MissedReason?> reason = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<DateTime> answeredAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MissedSessionsCompanion(
                date: date,
                sessionId: sessionId,
                kind: kind,
                reason: reason,
                note: note,
                answeredAt: answeredAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String date,
                required String sessionId,
                Value<MissedKind?> kind = const Value.absent(),
                Value<MissedReason?> reason = const Value.absent(),
                Value<String?> note = const Value.absent(),
                required DateTime answeredAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => MissedSessionsCompanion.insert(
                date: date,
                sessionId: sessionId,
                kind: kind,
                reason: reason,
                note: note,
                answeredAt: answeredAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MissedSessionsTable, MissedSession>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $MissedSessionsTable,
                    MissedSession
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MissedSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MissedSessionsTable,
      MissedSession,
      $$MissedSessionsTableFilterComposer,
      $$MissedSessionsTableOrderingComposer,
      $$MissedSessionsTableAnnotationComposer,
      $$MissedSessionsTableCreateCompanionBuilder,
      $$MissedSessionsTableUpdateCompanionBuilder,
      (
        MissedSession,
        BaseReferences<_$AppDatabase, $MissedSessionsTable, MissedSession>,
      ),
      MissedSession,
      PrefetchHooks Function()
    >;
typedef $$SettingsTableCreateCompanionBuilder = SettingsCompanion Function({
  required String key,
  required String value,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$SettingsTableUpdateCompanionBuilder = SettingsCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$SettingsTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsTable,
          Setting,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
          Setting,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$AppDatabase db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion(
                key: key,
                value: value,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion.insert(
                key: key,
                value: value,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, Setting>(table),
                  BaseReferences<_$AppDatabase, $SettingsTable, Setting>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsTable,
      Setting,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
      Setting,
      PrefetchHooks Function()
    >;
typedef $$AppMetaTableCreateCompanionBuilder = AppMetaCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$AppMetaTableUpdateCompanionBuilder = AppMetaCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$AppMetaTableFilterComposer
    extends Composer<_$AppDatabase, $AppMetaTable> {
  $$AppMetaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppMetaTableOrderingComposer
    extends Composer<_$AppDatabase, $AppMetaTable> {
  $$AppMetaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppMetaTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppMetaTable> {
  $$AppMetaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$AppMetaTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppMetaTable,
          AppMetaData,
          $$AppMetaTableFilterComposer,
          $$AppMetaTableOrderingComposer,
          $$AppMetaTableAnnotationComposer,
          $$AppMetaTableCreateCompanionBuilder,
          $$AppMetaTableUpdateCompanionBuilder,
          (
            AppMetaData,
            BaseReferences<_$AppDatabase, $AppMetaTable, AppMetaData>,
          ),
          AppMetaData,
          PrefetchHooks Function()
        > {
  $$AppMetaTableTableManager(_$AppDatabase db, $AppMetaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppMetaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppMetaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppMetaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => AppMetaCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => AppMetaCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppMetaTable, AppMetaData>(table),
                  BaseReferences<_$AppDatabase, $AppMetaTable, AppMetaData>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppMetaTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppMetaTable,
      AppMetaData,
      $$AppMetaTableFilterComposer,
      $$AppMetaTableOrderingComposer,
      $$AppMetaTableAnnotationComposer,
      $$AppMetaTableCreateCompanionBuilder,
      $$AppMetaTableUpdateCompanionBuilder,
      (AppMetaData, BaseReferences<_$AppDatabase, $AppMetaTable, AppMetaData>),
      AppMetaData,
      PrefetchHooks Function()
    >;
typedef $$SchemaMigrationsTableCreateCompanionBuilder =
    SchemaMigrationsCompanion Function({
      Value<int> version,
      required String description,
      required DateTime appliedAt,
    });
typedef $$SchemaMigrationsTableUpdateCompanionBuilder =
    SchemaMigrationsCompanion Function({
      Value<int> version,
      Value<String> description,
      Value<DateTime> appliedAt,
    });

class $$SchemaMigrationsTableFilterComposer
    extends Composer<_$AppDatabase, $SchemaMigrationsTable> {
  $$SchemaMigrationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get appliedAt => $composableBuilder(
    column: $table.appliedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SchemaMigrationsTableOrderingComposer
    extends Composer<_$AppDatabase, $SchemaMigrationsTable> {
  $$SchemaMigrationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get appliedAt => $composableBuilder(
    column: $table.appliedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SchemaMigrationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SchemaMigrationsTable> {
  $$SchemaMigrationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get appliedAt =>
      $composableBuilder(column: $table.appliedAt, builder: (column) => column);
}

class $$SchemaMigrationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SchemaMigrationsTable,
          SchemaMigration,
          $$SchemaMigrationsTableFilterComposer,
          $$SchemaMigrationsTableOrderingComposer,
          $$SchemaMigrationsTableAnnotationComposer,
          $$SchemaMigrationsTableCreateCompanionBuilder,
          $$SchemaMigrationsTableUpdateCompanionBuilder,
          (
            SchemaMigration,
            BaseReferences<
              _$AppDatabase,
              $SchemaMigrationsTable,
              SchemaMigration
            >,
          ),
          SchemaMigration,
          PrefetchHooks Function()
        > {
  $$SchemaMigrationsTableTableManager(
    _$AppDatabase db,
    $SchemaMigrationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SchemaMigrationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SchemaMigrationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SchemaMigrationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> version = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<DateTime> appliedAt = const Value.absent(),
              }) => SchemaMigrationsCompanion(
                version: version,
                description: description,
                appliedAt: appliedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> version = const Value.absent(),
                required String description,
                required DateTime appliedAt,
              }) => SchemaMigrationsCompanion.insert(
                version: version,
                description: description,
                appliedAt: appliedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SchemaMigrationsTable, SchemaMigration>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SchemaMigrationsTable,
                    SchemaMigration
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SchemaMigrationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SchemaMigrationsTable,
      SchemaMigration,
      $$SchemaMigrationsTableFilterComposer,
      $$SchemaMigrationsTableOrderingComposer,
      $$SchemaMigrationsTableAnnotationComposer,
      $$SchemaMigrationsTableCreateCompanionBuilder,
      $$SchemaMigrationsTableUpdateCompanionBuilder,
      (
        SchemaMigration,
        BaseReferences<_$AppDatabase, $SchemaMigrationsTable, SchemaMigration>,
      ),
      SchemaMigration,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$DayLogsTableTableManager get dayLogs =>
      $$DayLogsTableTableManager(_db, _db.dayLogs);
  $$SessionLogsTableTableManager get sessionLogs =>
      $$SessionLogsTableTableManager(_db, _db.sessionLogs);
  $$ExerciseLogsTableTableManager get exerciseLogs =>
      $$ExerciseLogsTableTableManager(_db, _db.exerciseLogs);
  $$FoodItemsTableTableManager get foodItems =>
      $$FoodItemsTableTableManager(_db, _db.foodItems);
  $$FoodEntriesTableTableManager get foodEntries =>
      $$FoodEntriesTableTableManager(_db, _db.foodEntries);
  $$MissedSessionsTableTableManager get missedSessions =>
      $$MissedSessionsTableTableManager(_db, _db.missedSessions);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
  $$AppMetaTableTableManager get appMeta =>
      $$AppMetaTableTableManager(_db, _db.appMeta);
  $$SchemaMigrationsTableTableManager get schemaMigrations =>
      $$SchemaMigrationsTableTableManager(_db, _db.schemaMigrations);
}
