import 'dart:io';

import 'package:diet_exercise/content/plan.dart';
import 'package:diet_exercise/content/targets.dart';
import 'package:diet_exercise/core/day.dart';
import 'package:diet_exercise/data/database.dart';
import 'package:diet_exercise/logic/profile.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';

/// The real plan and targets, read from the files the app bundles.
final plan = Plan.fromJsonString(
  File('assets/exercises.json').readAsStringSync(),
);
final targets = Targets.fromJsonString(
  File('assets/targets.json').readAsStringSync(),
);

final profile = Profile(
  heightCm: 168,
  age: 30,
  sex: Sex.male,
  startDate: Day(2026, 12, 2),
);

AppDatabase memoryDb() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return AppDatabase(NativeDatabase.memory());
}
