import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../app_version.dart';
import '../core/day.dart';
import '../core/format.dart';
import '../data/database.dart';
import '../data/migrations.dart';
import 'backup_upgraders.dart';

/// The backup file: a manifest plus every record, pretty-printed so it can be
/// opened and read. See "Backup format" in the README.
const backupFormatId = 'diet-and-exercise-backup';

/// Everything the person owns in the database. Install bookkeeping (AppMeta)
/// and the migration ledger are not part of it.
class BackupData {
  const BackupData({
    this.dayLogs = const [],
    this.sessionLogs = const [],
    this.exerciseLogs = const [],
    this.foodItems = const [],
    this.foodEntries = const [],
    this.missedSessions = const [],
    this.settings = const [],
  });

  final List<DayLog> dayLogs;
  final List<SessionLog> sessionLogs;
  final List<ExerciseLog> exerciseLogs;
  final List<FoodItem> foodItems;
  final List<FoodEntry> foodEntries;
  final List<MissedSession> missedSessions;
  final List<Setting> settings;

  Map<String, int> get counts => {
    'dayLogs': dayLogs.length,
    'sessionLogs': sessionLogs.length,
    'exerciseLogs': exerciseLogs.length,
    'foodItems': foodItems.length,
    'foodEntries': foodEntries.length,
    'missedSessions': missedSessions.length,
    'settings': settings.length,
  };

  int get totalRecords => counts.values.fold(0, (a, b) => a + b);

  /// The first and last day any record covers, or null if there are none.
  (Day, Day)? get dateRange {
    final keys = [
      for (final r in dayLogs) r.date,
      for (final r in sessionLogs) r.date,
      for (final r in foodEntries) r.date,
      for (final r in missedSessions) r.date,
    ]..sort();
    if (keys.isEmpty) return null;
    return (Day.parse(keys.first), Day.parse(keys.last));
  }
}

/// A file that can't be imported, with the reason in plain words.
class BackupRejected implements Exception {
  const BackupRejected(this.reason);

  final String reason;

  @override
  String toString() => reason;
}

/// What an import would bring in, shown before anything is written.
class ImportPreview {
  const ImportPreview({
    required this.data,
    required this.fileSchemaVersion,
    required this.exportedAt,
    required this.appVersion,
  });

  final BackupData data;
  final int fileSchemaVersion;
  final DateTime? exportedAt;
  final String? appVersion;

  bool get needsUpgrade => fileSchemaVersion < currentSchemaVersion;

  /// "412 records, 2 Dec 2026 – 14 Mar 2027, schema v3 → will upgrade to v5."
  String get summary {
    final n = data.totalRecords;
    final parts = <String>['${thousands(n)} ${n == 1 ? 'record' : 'records'}'];
    final range = data.dateRange;
    if (range != null) {
      parts.add(
        range.$1 == range.$2
            ? shortDate(range.$1)
            : '${shortDate(range.$1)} – ${shortDate(range.$2)}',
      );
    }
    parts.add(
      needsUpgrade
          ? 'schema v$fileSchemaVersion → will upgrade to v$currentSchemaVersion'
          : 'schema v$fileSchemaVersion',
    );
    return '${parts.join(', ')}.';
  }
}

// ── Writing ────────────────────────────────────────────────

/// The whole backup as a JSON-ready map, records in a stable order.
Map<String, Object?> encodeBackup(
  BackupData data, {
  required DateTime exportedAt,
}) {
  final body = _encodeData(data);
  final range = data.dateRange;
  return {
    'manifest': {
      'format': backupFormatId,
      'appVersion': appVersion,
      'schemaVersion': currentSchemaVersion,
      'exportedAt': exportedAt.toUtc().toIso8601String(),
      'recordCounts': data.counts,
      'dateRange': range == null
          ? null
          : {'from': range.$1.key, 'to': range.$2.key},
      'dataHash': hashOfEncoded(body),
    },
    ...body,
  };
}

/// The file's text: two-space indents, one field per line.
String backupText(Map<String, Object?> encoded) =>
    '${const JsonEncoder.withIndent('  ').convert(encoded)}\n';

/// A fingerprint of the records, for "has anything changed since the last
/// automatic backup?". The manifest's timestamp is not part of it.
String dataHash(BackupData data) => hashOfEncoded(_encodeData(data));

String hashOfEncoded(Map<String, Object?> body) =>
    sha256.convert(utf8.encode(jsonEncode(body))).toString();

Map<String, Object?> _encodeData(BackupData d) {
  int byKey<T>(String Function(T) key, T a, T b) => key(a).compareTo(key(b));
  final exercisesBySession = <String, List<ExerciseLog>>{};
  for (final e in d.exerciseLogs) {
    (exercisesBySession[e.sessionLogId] ??= []).add(e);
  }
  return {
    'dayLogs': [
      for (final r in [
        ...d.dayLogs,
      ]..sort((a, b) => byKey((x) => x.date, a, b)))
        _compact({
          'date': r.date,
          'weightKg': r.weightKg,
          'waistCm': r.waistCm,
          'bedTime': r.bedMinute == null ? null : clockTime(r.bedMinute!),
          'wakeTime': r.wakeMinute == null ? null : clockTime(r.wakeMinute!),
          'moveKcal': r.moveKcal,
          'halfRice': r.halfRice,
          'fried': r.fried,
          'ateOut': r.ateOut,
          'note': r.note,
          'updatedAt': _time(r.updatedAt),
          'health': _orNull(
            _compact({
              'steps': r.healthSteps,
              'exerciseMinutes': r.healthExerciseMinutes,
              'moveKcal': r.healthMoveKcal,
              'weightKg': r.healthWeightKg,
              'bedTime': r.healthBedMinute == null
                  ? null
                  : clockTime(r.healthBedMinute!),
              'wakeTime': r.healthWakeMinute == null
                  ? null
                  : clockTime(r.healthWakeMinute!),
              'readAt': r.healthReadAt == null ? null : _time(r.healthReadAt!),
            }),
          ),
        }),
    ],
    'sessionLogs': [
      for (final r in [
        ...d.sessionLogs,
      ]..sort((a, b) => byKey((x) => x.date, a, b)))
        {
          'id': r.id,
          'date': r.date,
          'sessionId': r.sessionId,
          'rounds': r.rounds,
          'done': r.done,
          'updatedAt': _time(r.updatedAt),
          'exercises': [
            for (final e in [
              ...?exercisesBySession[r.id],
            ]..sort((a, b) => byKey((x) => x.exerciseId, a, b)))
              _compact({
                'exerciseId': e.exerciseId,
                'reps': e.reps,
                'effort': e.effort?.name,
                'updatedAt': _time(e.updatedAt),
              }),
          ],
        },
    ],
    'foodItems': [
      for (final r
          in [...d.foodItems]..sort(
            (a, b) => a.sortOrder != b.sortOrder
                ? a.sortOrder.compareTo(b.sortOrder)
                : a.id.compareTo(b.id),
          ))
        {
          'id': r.id,
          'name': r.name,
          'shortName': r.shortName,
          'proteinG': r.proteinG,
          'kcal': r.kcal,
          'sortOrder': r.sortOrder,
          'archived': r.archived,
          'rating': r.rating.name,
          'updatedAt': _time(r.updatedAt),
        },
    ],
    'foodEntries': [
      for (final r
          in [...d.foodEntries]..sort((a, b) {
            final c = a.eatenAt.compareTo(b.eatenAt);
            return c != 0 ? c : a.id.compareTo(b.id);
          }))
        _compact({
          'id': r.id,
          'date': r.date,
          'foodItemId': r.foodItemId,
          'name': r.name,
          'proteinG': r.proteinG,
          'kcal': r.kcal,
          'eatenAt': _time(r.eatenAt),
          'updatedAt': _time(r.updatedAt),
        }),
    ],
    'missedSessions': [
      for (final r in [
        ...d.missedSessions,
      ]..sort((a, b) => byKey((x) => x.date, a, b)))
        _compact({
          'date': r.date,
          'sessionId': r.sessionId,
          'kind': r.kind?.name,
          'reason': r.reason?.name,
          'note': r.note,
          'answeredAt': _time(r.answeredAt),
          'updatedAt': _time(r.updatedAt),
        }),
    ],
    'settings': [
      for (final r in [
        ...d.settings,
      ]..sort((a, b) => byKey((x) => x.key, a, b)))
        {
          'key': r.key,
          'value': jsonDecode(r.value),
          'updatedAt': _time(r.updatedAt),
        },
    ],
  };
}

String _time(DateTime t) => t.toUtc().toIso8601String();

Map<String, Object?> _compact(Map<String, Object?> m) => {
  for (final e in m.entries)
    if (e.value != null) e.key: e.value,
};

Map<String, Object?>? _orNull(Map<String, Object?> m) => m.isEmpty ? null : m;

// ── Reading ────────────────────────────────────────────────

/// Validates [text] and reads it into records, upgrading older schema
/// versions on the way. Throws [BackupRejected] with the exact reason when the
/// file can't be imported. Nothing is written here.
ImportPreview readBackup(String text) {
  final Object? decoded;
  try {
    decoded = jsonDecode(text);
  } on FormatException catch (e) {
    throw BackupRejected(
      'This file isn\'t valid JSON (${e.message}). It may be cut short or not a backup.',
    );
  }
  if (decoded is! Map<String, Object?>) {
    throw const BackupRejected(
      'This file isn\'t a Diet & Exercise backup: it holds no JSON object.',
    );
  }
  final manifest = decoded['manifest'];
  if (manifest is! Map<String, Object?>) {
    throw const BackupRejected(
      'This file has no manifest, so it isn\'t a Diet & Exercise backup.',
    );
  }
  if (manifest['format'] != backupFormatId) {
    throw BackupRejected(
      'This file isn\'t a Diet & Exercise backup: its manifest says format "${manifest['format']}".',
    );
  }
  final version = manifest['schemaVersion'];
  if (version is! int || version < 1) {
    throw BackupRejected(
      'The manifest\'s schemaVersion is "$version"; it should be a whole number from 1 up.',
    );
  }
  if (version > currentSchemaVersion) {
    throw BackupRejected(
      'This backup was made by a newer version of the app (schema v$version). '
      'This app reads up to v$currentSchemaVersion. Update the app, then import again.',
    );
  }

  // The counts are checked against the file as written, before any upgrade.
  final counts = manifest['recordCounts'];
  if (counts is! Map<String, Object?>) {
    throw const BackupRejected(
      'The manifest has no recordCounts, so the file can\'t be checked for missing records.',
    );
  }
  for (final entry in counts.entries) {
    final expected = entry.value;
    final actual = _countRecords(decoded, entry.key);
    if (expected is! int) {
      throw BackupRejected(
        'recordCounts.${entry.key} is "$expected"; it should be a number.',
      );
    }
    if (actual != expected) {
      throw BackupRejected(
        'The manifest says $expected ${entry.key} but the file has $actual. '
        'The file may be cut short or edited. Nothing was imported.',
      );
    }
  }

  var body = Map<String, Object?>.from(decoded)..remove('manifest');
  for (var v = version + 1; v <= currentSchemaVersion; v++) {
    final upgrade = backupUpgraders[v];
    if (upgrade == null) throw StateError('No backup upgrader to schema v$v');
    body = upgrade(body);
  }

  return ImportPreview(
    data: _decodeData(body),
    fileSchemaVersion: version,
    exportedAt: DateTime.tryParse(manifest['exportedAt'] as String? ?? ''),
    appVersion: manifest['appVersion'] as String?,
  );
}

int _countRecords(Map<String, Object?> json, String table) {
  if (table == 'exerciseLogs') {
    final sessions = json['sessionLogs'];
    if (sessions is! List<Object?>) return 0;
    var n = 0;
    for (final s in sessions) {
      if (s is Map<String, Object?> && s['exercises'] is List<Object?>) {
        n += (s['exercises']! as List<Object?>).length;
      }
    }
    return n;
  }
  final list = json[table];
  return list is List<Object?> ? list.length : 0;
}

BackupData _decodeData(Map<String, Object?> body) {
  final dayLogs = <DayLog>[];
  final sessionLogs = <SessionLog>[];
  final exerciseLogs = <ExerciseLog>[];
  final foodItems = <FoodItem>[];
  final foodEntries = <FoodEntry>[];
  final missed = <MissedSession>[];
  final settings = <Setting>[];

  for (final r in _records(body, 'dayLogs')) {
    final h = r.optRecord('health');
    dayLogs.add(
      DayLog(
        date: r.date('date'),
        weightKg: r.optNum('weightKg')?.toDouble(),
        waistCm: r.optNum('waistCm')?.toDouble(),
        bedMinute: r.optClock('bedTime'),
        wakeMinute: r.optClock('wakeTime'),
        moveKcal: r.optNum('moveKcal')?.round(),
        halfRice: r.optBool('halfRice'),
        fried: r.optBool('fried'),
        ateOut: r.optBool('ateOut'),
        note: r.optString('note'),
        updatedAt: r.time('updatedAt'),
        healthSteps: h?.optNum('steps')?.round(),
        healthExerciseMinutes: h?.optNum('exerciseMinutes')?.round(),
        healthMoveKcal: h?.optNum('moveKcal')?.round(),
        healthWeightKg: h?.optNum('weightKg')?.toDouble(),
        healthBedMinute: h?.optClock('bedTime'),
        healthWakeMinute: h?.optClock('wakeTime'),
        healthReadAt: h?.optTime('readAt'),
      ),
    );
  }

  for (final r in _records(body, 'sessionLogs')) {
    final id = r.string('id');
    sessionLogs.add(
      SessionLog(
        id: id,
        date: r.date('date'),
        sessionId: r.string('sessionId'),
        rounds: r.optNum('rounds')?.toInt() ?? 0,
        done: r.optBool('done') ?? false,
        updatedAt: r.time('updatedAt'),
      ),
    );
    for (final e in r.list('exercises')) {
      exerciseLogs.add(
        ExerciseLog(
          sessionLogId: id,
          exerciseId: e.string('exerciseId'),
          reps: e.repsList('reps'),
          effort: e.optEnum('effort', Effort.values),
          updatedAt: e.time('updatedAt'),
        ),
      );
    }
  }

  for (final r in _records(body, 'foodItems')) {
    foodItems.add(
      FoodItem(
        id: r.string('id'),
        name: r.string('name'),
        shortName: r.string('shortName'),
        proteinG: r.number('proteinG').toDouble(),
        kcal: r.number('kcal').round(),
        sortOrder: r.optNum('sortOrder')?.toInt() ?? 0,
        archived: r.optBool('archived') ?? false,
        rating: r.optEnum('rating', FoodRating.values) ?? FoodRating.green,
        updatedAt: r.time('updatedAt'),
      ),
    );
  }

  for (final r in _records(body, 'foodEntries')) {
    foodEntries.add(
      FoodEntry(
        id: r.string('id'),
        date: r.date('date'),
        foodItemId: r.optString('foodItemId'),
        name: r.string('name'),
        proteinG: r.optNum('proteinG')?.toDouble(),
        kcal: r.optNum('kcal')?.round(),
        eatenAt: r.time('eatenAt'),
        updatedAt: r.time('updatedAt'),
      ),
    );
  }

  for (final r in _records(body, 'missedSessions')) {
    missed.add(
      MissedSession(
        date: r.date('date'),
        sessionId: r.string('sessionId'),
        kind: r.optEnum('kind', MissedKind.values),
        reason: r.optEnum('reason', MissedReason.values),
        note: r.optString('note'),
        answeredAt: r.time('answeredAt'),
        updatedAt: r.time('updatedAt'),
      ),
    );
  }

  for (final r in _records(body, 'settings')) {
    settings.add(
      Setting(
        key: r.string('key'),
        value: jsonEncode(r.raw('value')),
        updatedAt: r.time('updatedAt'),
      ),
    );
  }

  _unique('dayLogs', [for (final r in dayLogs) r.date]);
  _unique('sessionLogs', [for (final r in sessionLogs) r.id]);
  _unique('sessionLogs (by date)', [for (final r in sessionLogs) r.date]);
  _unique('foodItems', [for (final r in foodItems) r.id]);
  _unique('foodEntries', [for (final r in foodEntries) r.id]);
  _unique('missedSessions', [for (final r in missed) r.date]);
  _unique('settings', [for (final r in settings) r.key]);

  return BackupData(
    dayLogs: dayLogs,
    sessionLogs: sessionLogs,
    exerciseLogs: exerciseLogs,
    foodItems: foodItems,
    foodEntries: foodEntries,
    missedSessions: missed,
    settings: settings,
  );
}

void _unique(String table, List<String> keys) {
  final seen = <String>{};
  for (final k in keys) {
    if (!seen.add(k)) {
      throw BackupRejected('$table has "$k" twice. Each one must appear once.');
    }
  }
}

Iterable<_Record> _records(Map<String, Object?> body, String table) sync* {
  final list = body[table];
  if (list == null) return;
  if (list is! List<Object?>) {
    throw BackupRejected('"$table" should be a list of records.');
  }
  for (var i = 0; i < list.length; i++) {
    final item = list[i];
    if (item is! Map<String, Object?>) {
      throw BackupRejected('$table[$i] should be a record (a JSON object).');
    }
    yield _Record('$table[$i]', item);
  }
}

/// Reads one record's fields, naming the exact field when one is wrong.
class _Record {
  _Record(this.path, this.json);

  final String path;
  final Map<String, Object?> json;

  Never _bad(String field, String expected) => throw BackupRejected(
    '$path.$field is ${_show(json[field])}; it should be $expected.',
  );

  static String _show(Object? v) => v == null ? 'missing' : '"$v"';

  Object? raw(String f) => json[f];

  String string(String f) {
    final v = json[f];
    return v is String && v.isNotEmpty ? v : _bad(f, 'text');
  }

  String? optString(String f) {
    final v = json[f];
    if (v == null) return null;
    return v is String ? v : _bad(f, 'text or left out');
  }

  num number(String f) {
    final v = json[f];
    return v is num ? v : _bad(f, 'a number');
  }

  num? optNum(String f) {
    final v = json[f];
    if (v == null) return null;
    return v is num ? v : _bad(f, 'a number or left out');
  }

  bool? optBool(String f) {
    final v = json[f];
    if (v == null) return null;
    return v is bool ? v : _bad(f, 'true, false or left out');
  }

  String date(String f) {
    final v = json[f];
    if (v is String && Day.tryParse(v) != null) return v;
    return _bad(f, 'a date (YYYY-MM-DD)');
  }

  DateTime time(String f) {
    final v = json[f];
    final t = v is String ? DateTime.tryParse(v) : null;
    return t?.toUtc() ??
        _bad(f, 'a time (ISO 8601, e.g. 2026-12-04T06:30:00Z)');
  }

  DateTime? optTime(String f) => json[f] == null ? null : time(f);

  /// A nested object, or null when it is left out.
  _Record? optRecord(String f) {
    final v = json[f];
    if (v == null) return null;
    if (v is! Map<String, Object?>) return _bad(f, 'an object or left out');
    return _Record('$path.$f', v);
  }

  int? optClock(String f) {
    final v = json[f];
    if (v == null) return null;
    return parseClockTime(v as String?) ??
        _bad(f, 'a time of day (HH:MM) or left out');
  }

  T? optEnum<T extends Enum>(String f, List<T> values) {
    final v = json[f];
    if (v == null) return null;
    for (final e in values) {
      if (e.name == v) return e;
    }
    return _bad(f, 'one of ${values.map((e) => e.name).join(', ')}');
  }

  List<int?> repsList(String f) {
    final v = json[f];
    if (v is! List<Object?>) return _bad(f, 'a list of numbers');
    return [
      for (final x in v)
        if (x == null)
          null
        else if (x is num)
          x.round()
        else
          _bad(f, 'a list of numbers'),
    ];
  }

  Iterable<_Record> list(String f) sync* {
    final v = json[f];
    if (v == null) return;
    if (v is! List<Object?>) _bad(f, 'a list');
    for (var i = 0; i < v.length; i++) {
      final item = v[i];
      if (item is! Map<String, Object?>) {
        throw BackupRejected(
          '$path.$f[$i] should be a record (a JSON object).',
        );
      }
      yield _Record('$path.$f[$i]', item);
    }
  }
}
