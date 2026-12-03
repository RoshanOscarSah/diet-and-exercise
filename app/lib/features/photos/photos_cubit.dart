import 'dart:io';

import 'package:flutter/painting.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/clock.dart';
import '../../core/day.dart';
import '../../core/safe_emit.dart';
import '../../data/repositories/log_repository.dart';
import '../../data/repositories/photo_repository.dart';
import '../../data/repositories/settings_repository.dart';
import '../../logic/progress.dart';

sealed class PhotosState {
  const PhotosState();
}

class PhotosLoading extends PhotosState {
  const PhotosLoading();
}

class PhotosFailed extends PhotosState {
  const PhotosFailed(this.message);

  final String message;
}

class PhotosReady extends PhotosState {
  const PhotosReady({
    required this.today,
    required this.photos,
    required this.days,
    required this.current,
    required this.compare,
    required this.weights,
  });

  final Day today;
  final List<ProgressPhoto> photos;

  /// Days with photos, oldest first.
  final List<Day> days;

  /// The set shown on the right (latest by default) and the one it is
  /// compared with on the left (a month earlier by default).
  final Day? current;
  final Day? compare;

  /// The weight to overlay on each set: the latest on or before its day.
  final Map<Day, double?> weights;

  ProgressPhoto? photo(Day? day, Pose pose) {
    if (day == null) return null;
    for (final p in photos) {
      if (p.day == day && p.pose == pose) return p;
    }
    return null;
  }

  bool get takenToday => days.isNotEmpty && days.last == today;
}

class PhotosCubit extends Cubit<PhotosState> with SafeEmit<PhotosState> {
  PhotosCubit({
    required this._photos,
    required this._logs,
    required this._settings,
    this._clock = const Clock(),
  }) : super(const PhotosLoading());

  final PhotoRepository _photos;
  final LogRepository _logs;
  final SettingsRepository _settings;
  final Clock _clock;

  Future<void> load({Day? current, Day? compare}) async {
    try {
      final today = Day.of(_clock.now());
      final photos = await _photos.all();
      final days = {for (final p in photos) p.day}.toList()..sort();
      final shown = current != null && days.contains(current)
          ? current
          : days.lastOrNull;
      final other = compare != null && days.contains(compare)
          ? compare
          : (shown == null ? null : comparisonSet(days, shown));
      final weights = <Day, double?>{
        for (final d in [?shown, ?other])
          d: (await _logs.snapshot(d)).latestWeightKg,
      };
      safeEmit(
        PhotosReady(
          today: today,
          photos: photos,
          days: days,
          current: shown,
          compare: other,
          weights: weights,
        ),
      );
    } catch (e) {
      safeEmit(PhotosFailed('Photos couldn\'t be loaded: $e'));
    }
  }

  PhotosReady? get _ready => switch (state) {
    final PhotosReady s => s,
    _ => null,
  };

  void show({Day? current, Day? compare}) {
    final s = _ready;
    load(current: current ?? s?.current, compare: compare ?? s?.compare);
  }

  /// Saves today's [pose] photo from [file] and shows today's set.
  Future<void> add(Pose pose, File file) async {
    final today = Day.of(_clock.now());
    final saved = await _photos.save(today, pose, file);
    // Images are cached by path: a retaken photo must not show the old one.
    await FileImage(saved.file).evict();
    await _settings.setMeta(SettingsRepository.photosSnoozedUntil, null);
    await load(current: today);
  }

  Future<void> delete(ProgressPhoto photo) async {
    await _photos.delete(photo);
    await FileImage(photo.file).evict();
    final s = _ready;
    await load(current: s?.current, compare: s?.compare);
  }
}
