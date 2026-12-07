import 'dart:io';

import 'package:diet_exercise/core/clock.dart';
import 'package:diet_exercise/data/database.dart';
import 'package:diet_exercise/data/repositories/log_repository.dart';
import 'package:diet_exercise/data/repositories/photo_repository.dart';
import 'package:diet_exercise/data/repositories/settings_repository.dart';
import 'package:diet_exercise/features/photos/photos_cubit.dart';
import 'package:diet_exercise/features/photos/photos_page.dart';
import 'package:diet_exercise/ui/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../helpers.dart';

/// Taking the monthly front / side / back set when camera access is off.
void main() {
  const channel = MethodChannel('plugins.flutter.io/image_picker');

  test('a failed try says why: a refusal points to the other source', () {
    expect(photoErrorNote('camera_access_denied'), contains('library'));
    expect(photoErrorNote('photo_access_denied'), contains('take a photo'));
    expect(
      photoErrorNote('no_available_camera', 'No camera'),
      'Couldn\'t get the photo: No camera',
    );
  });

  testWidgets('refusing the camera offers the same pose again with the '
      'reason, and the set goes on to side and back', (tester) async {
    late AppDatabase db;
    late Directory root;
    late PhotosCubit cubit;
    final asked = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      asked.add('${call.method} ${(call.arguments as Map)['source']}');
      throw PlatformException(code: 'camera_access_denied');
    });
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      ),
    );

    await tester.runAsync(() async {
      db = memoryDb();
      root = await Directory.systemTemp.createTemp('photos-page-test');
      final clock = FixedClock(DateTime(2026, 12, 7, 9));
      cubit = PhotosCubit(
        photos: PhotoRepository(
          () async => Directory(p.join(root.path, 'photos')),
          exclude: (_) async {},
        ),
        logs: LogRepository(db, clock: clock),
        settings: SettingsRepository(db, clock: clock),
        clock: clock,
      );
      await cubit.load();
    });
    await tester.binding.setSurfaceSize(const Size(430, 932));
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: BlocProvider.value(value: cubit, child: const PhotosPage()),
      ),
    );
    await tester.pump();

    Future<void> tap(String label) async {
      await tester.tap(find.text(label));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
    }

    const reason =
        'Camera access is off. Turn it on in Settings › Apps › '
        'Diet & Exercise, or choose from the library.';

    await tap('Take today\'s photos');
    expect(find.text('Front photo'), findsOneWidget);
    expect(find.text(reason), findsNothing);

    await tap('Take photo');
    expect(asked, ['pickImage 0']); // 0 is the camera
    expect(find.text('Front photo'), findsOneWidget);
    expect(find.text(reason), findsOneWidget);

    await tap('Skip this one');
    expect(find.text('Side photo'), findsOneWidget);
    expect(find.text(reason), findsNothing);

    await tap('Skip this one');
    expect(find.text('Back photo'), findsOneWidget);

    await tap('Skip this one');
    expect(find.byType(BottomSheet), findsNothing);
    expect(asked, hasLength(1));

    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() async {
      await cubit.close();
      await db.close();
      await root.delete(recursive: true);
    });
    await tester.binding.setSurfaceSize(null);
  });
}
