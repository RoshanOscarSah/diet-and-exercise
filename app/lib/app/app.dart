import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../features/checkin/home_page.dart';
import '../features/onboarding/onboarding_page.dart';
import '../ui/theme.dart';
import 'app_cubit.dart';
import 'services.dart';

class DietExerciseApp extends StatefulWidget {
  const DietExerciseApp({super.key, required this.services});

  final Services services;

  @override
  State<DietExerciseApp> createState() => _DietExerciseAppState();
}

class _DietExerciseAppState extends State<DietExerciseApp> {
  late final AppLifecycleListener _lifecycle;

  Services get services => widget.services;

  @override
  void initState() {
    super.initState();
    // Re-plan reminders when the app comes back and when it leaves: what was
    // just logged decides what tonight's check-in reminder says.
    _lifecycle = AppLifecycleListener(
      onResume: services.reminders.syncQuietly,
      onPause: services.reminders.syncQuietly,
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepositoryProvider.value(
    value: services,
    child: BlocProvider(
      create: (_) => AppCubit(services)..start(),
      child: MaterialApp(
        title: 'Diet & Exercise',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: BlocBuilder<AppCubit, AppState>(
          buildWhen: (a, b) => a.runtimeType != b.runtimeType,
          builder: (context, state) => switch (state) {
            AppStarting() => const Scaffold(),
            AppNeedsProfile(:final defaultStart) => OnboardingPage(
              defaultStart: defaultStart,
            ),
            AppReady() => const HomePage(),
            AppFailed(:final message) => Scaffold(
              body: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(message, style: lora(18, color: Palette.rust)),
                ),
              ),
            ),
          },
        ),
      ),
    ),
  );
}
