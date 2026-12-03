import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../features/checkin/home_page.dart';
import '../features/onboarding/onboarding_page.dart';
import '../ui/theme.dart';
import 'app_cubit.dart';
import 'services.dart';

class DietExerciseApp extends StatelessWidget {
  const DietExerciseApp({super.key, required this.services});

  final Services services;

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
