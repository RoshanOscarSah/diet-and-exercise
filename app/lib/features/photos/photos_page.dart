import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../app/services.dart';
import '../../core/day.dart';
import '../../core/format.dart';
import '../../data/repositories/photo_repository.dart';
import '../../ui/theme.dart';
import '../../ui/widgets/parts.dart';
import 'photos_cubit.dart';

/// Progress photos, front, side and back, side by side against last month's,
/// each with its date and weight. Stored only on this phone.
class PhotosPage extends StatefulWidget {
  const PhotosPage({super.key, this.takeNow = false});

  /// Opened from the monthly prompt: start taking today's set at once.
  final bool takeNow;

  static Route<void> route({bool takeNow = false}) => MaterialPageRoute(
    builder: (context) {
      final s = context.read<Services>();
      return BlocProvider(
        create: (_) => PhotosCubit(
          photos: s.photos,
          logs: s.logs,
          settings: s.settings,
          clock: s.clock,
        )..load(),
        child: PhotosPage(takeNow: takeNow),
      );
    },
  );

  @override
  State<PhotosPage> createState() => _PhotosPageState();
}

class _PhotosPageState extends State<PhotosPage> {
  Pose _pose = Pose.front;
  bool _tookNow = false;

  @override
  Widget build(BuildContext context) => BlocConsumer<PhotosCubit, PhotosState>(
    listener: (context, state) {
      if (widget.takeNow && !_tookNow && state is PhotosReady) {
        _tookNow = true;
        _takeSet(context);
      }
    },
    builder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('Progress photos')),
      body: switch (state) {
        PhotosLoading() => const SizedBox.shrink(),
        PhotosFailed(:final message) => Padding(
          padding: const EdgeInsets.all(20),
          child: Text(message, style: lora(17, color: Palette.rust)),
        ),
        PhotosReady() => _body(context, state),
      },
    ),
  );

  Widget _body(BuildContext context, PhotosReady s) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 8, 20, 48),
    children: [
      ChoiceRow<Pose>(
        label: 'Angle',
        value: _pose,
        options: [for (final p in Pose.values) (p, p.label)],
        onChanged: (p) {
          if (p != null) setState(() => _pose = p);
        },
      ),
      const SizedBox(height: 16),
      if (s.days.isEmpty)
        Text(
          'No photos yet. Take front, side and back in the same place and '
          'light each month, first thing in the morning.',
          style: lora(17, italic: true, color: Palette.muted),
        )
      else
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _Column(
                state: s,
                day: s.compare,
                pose: _pose,
                caption: 'Before',
                onPickDay: () => _pickDay(context, s, compare: true),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _Column(
                state: s,
                day: s.current,
                pose: _pose,
                caption: 'Latest',
                onPickDay: () => _pickDay(context, s, compare: false),
              ),
            ),
          ],
        ),
      const SizedBox(height: 24),
      SizedBox(
        height: 60,
        child: FilledButton.icon(
          onPressed: () => _takeSet(context),
          icon: const Icon(Icons.photo_camera_outlined),
          label: Text(
            s.takenToday ? 'Retake today\'s photos' : 'Take today\'s photos',
          ),
        ),
      ),
      const SizedBox(height: 12),
      Text(
        'Photos stay in this app on this phone. They are never uploaded, '
        'never in the clipboard export or the JSON backup, and left out of '
        'the phone\'s iCloud backup. "Export everything" in Backup is the '
        'only thing that copies them, into a folder you choose to keep.',
        style: lora(14, italic: true, color: Palette.muted),
      ),
    ],
  );

  Future<void> _pickDay(
    BuildContext context,
    PhotosReady s, {
    required bool compare,
  }) async {
    final cubit = context.read<PhotosCubit>();
    final picked = await showModalBottomSheet<Day>(
      context: context,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final d in s.days.reversed)
              ListTile(
                minTileHeight: tapSize,
                title: Text(longDate(d), style: lora(18)),
                trailing: d == (compare ? s.compare : s.current)
                    ? const Icon(Icons.check, color: Palette.rust)
                    : null,
                onTap: () => Navigator.pop(context, d),
              ),
          ],
        ),
      ),
    );
    if (picked == null) return;
    compare ? cubit.show(compare: picked) : cubit.show(current: picked);
  }

  /// Front, side, back in turn: camera or library for each, or skip. When a
  /// try fails, as when camera access is refused, the same pose is offered
  /// again with the reason, so the other source can be used and the set goes
  /// on.
  Future<void> _takeSet(BuildContext context) async {
    final cubit = context.read<PhotosCubit>();
    final picker = ImagePicker();
    for (final pose in Pose.values) {
      String? failed;
      while (true) {
        if (!context.mounted) return;
        final source = await askPhotoSource(context, pose, note: failed);
        if (source == null) break;
        try {
          final shot = await picker.pickImage(
            source: source,
            maxWidth: 1600,
            imageQuality: 85,
            preferredCameraDevice: CameraDevice.rear,
          );
          if (shot != null) {
            await cubit.add(pose, File(shot.path));
            if (mounted) setState(() => _pose = pose);
          }
          break;
        } on PlatformException catch (e) {
          failed = photoErrorNote(e.code, e.message);
        } catch (e) {
          failed = 'Couldn\'t get the photo: $e';
        }
      }
    }
  }
}

/// Why a try at a photo failed, shown on the pose's sheet when it is offered
/// again.
@visibleForTesting
String photoErrorNote(String code, [String? message]) => switch (code) {
  'camera_access_denied' =>
    'Camera access is off. Turn it on in Settings › Apps › '
        'Diet & Exercise, or choose from the library.',
  'photo_access_denied' =>
    'Photo access is off. Turn it on in Settings › Apps › '
        'Diet & Exercise, or take a photo.',
  _ => 'Couldn\'t get the photo: ${message ?? code}',
};

/// The camera / library / skip sheet for one pose. [note] says why the last
/// try failed. Returns null for "Skip this one" or a dismissed sheet.
@visibleForTesting
Future<ImageSource?> askPhotoSource(
  BuildContext context,
  Pose pose, {
  String? note,
}) => showModalBottomSheet<ImageSource?>(
  context: context,
  builder: (context) => SafeArea(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          child: Text(
            '${pose.label} photo',
            style: lora(22, weight: FontWeight.w600),
          ),
        ),
        if (note != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Text(
              note,
              style: lora(15, italic: true, color: Palette.rust),
            ),
          ),
        ListTile(
          minTileHeight: tapSize,
          leading: const Icon(Icons.photo_camera_outlined),
          title: Text('Take photo', style: lora(18)),
          onTap: () => Navigator.pop(context, ImageSource.camera),
        ),
        ListTile(
          minTileHeight: tapSize,
          leading: const Icon(Icons.photo_library_outlined),
          title: Text('Choose from library', style: lora(18)),
          onTap: () => Navigator.pop(context, ImageSource.gallery),
        ),
        ListTile(
          minTileHeight: tapSize,
          leading: const Icon(Icons.skip_next_outlined),
          title: Text('Skip this one', style: lora(18)),
          onTap: () => Navigator.pop(context),
        ),
        const SizedBox(height: 8),
      ],
    ),
  ),
);

/// One side of the comparison: date button, photo with date and weight.
class _Column extends StatelessWidget {
  const _Column({
    required this.state,
    required this.day,
    required this.pose,
    required this.caption,
    required this.onPickDay,
  });

  final PhotosReady state;
  final Day? day;
  final Pose pose;
  final String caption;
  final VoidCallback onPickDay;

  @override
  Widget build(BuildContext context) {
    final photo = state.photo(day, pose);
    final weight = day == null ? null : state.weights[day];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(caption.toUpperCase(), style: kicker),
        TextButton(
          style: TextButton.styleFrom(
            alignment: Alignment.centerLeft,
            padding: EdgeInsets.zero,
          ),
          onPressed: state.days.length > 1 ? onPickDay : null,
          child: Text(
            day == null ? 'No earlier set' : shortDate(day!),
            style: lora(16, weight: FontWeight.w600),
          ),
        ),
        AspectRatio(
          aspectRatio: 3 / 4,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: Container(
              color: Palette.paperDeep,
              child: photo == null
                  ? Center(
                      child: Text(
                        day == null ? '—' : 'No ${pose.name} photo',
                        style: lora(15, italic: true, color: Palette.muted),
                      ),
                    )
                  : GestureDetector(
                      onLongPress: () => _confirmDelete(context, photo),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image(
                            image: FileImage(photo.file),
                            fit: BoxFit.cover,
                            gaplessPlayback: true,
                          ),
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 0,
                            child: Container(
                              padding: const EdgeInsets.fromLTRB(8, 18, 8, 8),
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Color(0x002E2820),
                                    Color(0xCC2E2820),
                                  ],
                                ),
                              ),
                              child: Text(
                                [
                                  shortDate(photo.day),
                                  if (weight != null)
                                    '${oneDecimal(weight)} kg',
                                ].join('\n'),
                                style: lora(
                                  14,
                                  weight: FontWeight.w600,
                                  color: Palette.paper,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _confirmDelete(BuildContext context, ProgressPhoto photo) async {
    final cubit = context.read<PhotosCubit>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this photo?'),
        content: Text(
          'The ${photo.pose.name} photo from ${shortDate(photo.day)} will be '
          'deleted from this phone. It can\'t be undone unless it is in an '
          '"Export everything" folder.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true) await cubit.delete(photo);
  }
}
