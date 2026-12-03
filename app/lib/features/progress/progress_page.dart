import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app/app_cubit.dart';
import '../../app/services.dart';
import '../../core/day.dart';
import '../../core/format.dart';
import '../../logic/body.dart';
import '../../logic/progress.dart';
import '../../ui/theme.dart';
import '../../ui/widgets/line_chart.dart';
import '../../ui/widgets/parts.dart';
import '../photos/photos_page.dart';
import 'progress_cubit.dart';

/// Trends over weeks: weight and waist as 7-day averages, sessions per week,
/// the current streak, personal bests, and the way to the progress photos.
class ProgressPage extends StatelessWidget {
  const ProgressPage({super.key});

  static Route<void> route() => MaterialPageRoute(
    builder: (context) {
      final services = context.read<Services>();
      final app = context.read<AppCubit>().state as AppReady;
      return BlocProvider(
        create: (_) => ProgressCubit(
          logs: services.logs,
          photos: services.photos,
          plan: services.plan,
          profile: app.profile,
          clock: services.clock,
        )..load(),
        child: const ProgressPage(),
      );
    },
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Progress')),
    body: BlocBuilder<ProgressCubit, ProgressState>(
      builder: (context, state) => switch (state) {
        ProgressLoading() => const SizedBox.shrink(),
        ProgressFailed(:final message) => Padding(
          padding: const EdgeInsets.all(20),
          child: Text(message, style: lora(17, color: Palette.rust)),
        ),
        ProgressReady(:final view) => _Body(view: view),
      },
    ),
  );
}

class _Body extends StatelessWidget {
  const _Body({required this.view});

  final ProgressView view;

  @override
  Widget build(BuildContext context) {
    final services = context.read<Services>();
    final app = context.read<AppCubit>().state as AppReady;
    final height = app.profile.heightCm;
    final bands = services.targets.waistToHeightBands;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 48),
      children: [
        Section(
          title: 'Weight, 7-day average',
          child: view.weight.isEmpty
              ? const _Empty('No weights logged yet.')
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Headline(
                      value: '${oneDecimal(view.weight.last.value)} kg',
                      change: _change(
                        view.weight.last.value,
                        view.firstWeight,
                        'kg',
                      ),
                    ),
                    const SizedBox(height: 12),
                    LineChart(points: view.weight, unit: 'kg'),
                    const SizedBox(height: 8),
                    Text(
                      'Each point averages the weighings of the 7 days ending '
                      'on it. Single days swing with water and food; this '
                      'line is the one to read.',
                      style: lora(14, italic: true, color: Palette.muted),
                    ),
                  ],
                ),
        ),
        Section(
          title: 'Waist, 7-day average',
          child: view.waist.isEmpty
              ? const _Empty('No waist measured yet.')
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Headline(
                      value:
                          '${oneDecimal(view.waist.last.value)} cm · WHtR '
                          '${whtrText(waistToHeight(view.waist.last.value, height))}',
                      change: _change(
                        view.waist.last.value,
                        view.firstWaist,
                        'cm',
                      ),
                    ),
                    const SizedBox(height: 12),
                    LineChart(
                      points: view.waist,
                      unit: 'cm',
                      guides: [
                        for (final b in bands)
                          ChartGuide(
                            waistForRatio(b.ratio, height),
                            '${b.ratio.toStringAsFixed(2)} ${b.label}',
                          ),
                      ],
                    ),
                  ],
                ),
        ),
        Section(
          title: 'Sessions',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: '${view.streak}',
                      style: lora(
                        40,
                        weight: FontWeight.w600,
                        features: tabular,
                      ),
                    ),
                    TextSpan(
                      text: view.streak == 1
                          ? '  scheduled session done in a row'
                          : '  scheduled sessions done in a row',
                      style: lora(17, color: Palette.muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              for (final w in view.weeks.reversed) _WeekRow(week: w),
            ],
          ),
        ),
        Section(
          title: 'Personal bests',
          child: view.bests.isEmpty
              ? const _Empty('Bests appear once reps are logged.')
              : Column(
                  children: [for (final b in view.bests) _BestRowView(row: b)],
                ),
        ),
        Section(
          title: 'Progress photos',
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            minTileHeight: tapSize,
            title: Text('Front, side and back', style: lora(18)),
            subtitle: Text(
              view.photoDays.isEmpty
                  ? 'None yet. Taken monthly; stored only on this phone.'
                  : 'Last taken ${shortDate(view.photoDays.last)} · '
                        '${view.photoDays.length} ${view.photoDays.length == 1 ? 'set' : 'sets'}',
              style: lora(15, color: Palette.muted),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              await Navigator.of(context).push(PhotosPage.route());
              if (context.mounted) await context.read<ProgressCubit>().load();
            },
          ),
        ),
      ],
    );
  }

  /// "−0.4 kg since 2 Dec"
  static String? _change(double now, ChartPoint? first, String unit) {
    if (first == null) return null;
    final d = now - first.value;
    final sign = d < 0 ? '−' : '+';
    return '$sign${oneDecimal(d.abs())} $unit since '
        '${first.day.day} ${monthShort[first.day.month - 1]}';
  }
}

class _Headline extends StatelessWidget {
  const _Headline({required this.value, this.change});

  final String value;
  final String? change;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        value,
        style: lora(30, weight: FontWeight.w600, features: tabular),
      ),
      if (change != null)
        Text(
          change!,
          style: lora(16, color: Palette.muted, features: tabular),
        ),
    ],
  );
}

class _Empty extends StatelessWidget {
  const _Empty(this.text);

  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: lora(17, italic: true, color: Palette.muted));
}

/// "Week of 30 Nov  ■■■□□□  3 of 6"
class _WeekRow extends StatelessWidget {
  const _WeekRow({required this.week});

  final WeekCount week;

  @override
  Widget build(BuildContext context) {
    final m = week.monday;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          SizedBox(
            width: 132,
            child: Text(
              'Week of ${m.day} ${monthShort[m.month - 1]}',
              maxLines: 1,
              style: lora(15),
            ),
          ),
          Expanded(
            child: Wrap(
              spacing: 4,
              children: [
                for (var i = 0; i < week.scheduled; i++)
                  Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      color: i < week.completed ? Palette.ink : null,
                      border: Border.all(color: Palette.ink, width: 1.2),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
              ],
            ),
          ),
          Text(
            '${week.completed} of ${week.scheduled}',
            style: lora(15, weight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _BestRowView extends StatelessWidget {
  const _BestRowView({required this.row});

  final BestRow row;

  @override
  Widget build(BuildContext context) {
    final b = row.best;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(row.name, style: lora(18)),
                Text(
                  [
                    'set ${b.day.day} ${monthShort[b.day.month - 1]}',
                    if (b.previous != null) 'was ${b.previous}${row.unit}',
                  ].join(' · '),
                  style: lora(14, color: Palette.muted),
                ),
              ],
            ),
          ),
          if (row.isNew)
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: Text(
                'NEW',
                style: lora(
                  12,
                  weight: FontWeight.w700,
                  color: Palette.rust,
                  letterSpacing: 1.5,
                ),
              ),
            ),
          Text(
            '${b.value}${row.unit}',
            style: lora(24, weight: FontWeight.w600, features: tabular),
          ),
        ],
      ),
    );
  }
}
