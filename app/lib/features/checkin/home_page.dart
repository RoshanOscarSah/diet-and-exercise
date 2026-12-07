import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app/app_cubit.dart';
import '../../app/services.dart';
import '../../core/day.dart';
import '../../core/format.dart';
import '../../logic/rules.dart';
import '../../ui/theme.dart';
import '../../ui/widgets/parts.dart';
import '../backup/backup_page.dart';
import '../photos/photos_page.dart';
import '../progress/progress_page.dart';
import '../week/week_page.dart';
import '../settings/settings_page.dart';
import 'checkin_cubit.dart';
import 'day_sections.dart';
import 'prompts.dart';
import 'session_section.dart';

/// The check-in: one day at a time, today first.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  late Day _day = _today;
  bool _promptsShown = false;

  /// Bumped when the app comes back to the front, so the check-in reloads
  /// and reads Apple Health again.
  int _resumes = 0;

  Services get _services => context.read<Services>();
  Day get _today => Day.of(context.read<Services>().clock.now());

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _askPrompts());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Back from the background on a new day: jump to today.
    if (state != AppLifecycleState.resumed || !mounted) return;
    setState(() {
      _resumes++;
      if (_day == _today.addDays(-1)) _day = _today;
    });
  }

  Future<void> _askPrompts() async {
    if (_promptsShown || !mounted) return;
    _promptsShown = true;
    final app = context.read<AppCubit>();
    final state = app.state;
    if (state is! AppReady) return;
    for (final missed in state.missedDays) {
      if (!mounted) return;
      final answer = await askMissedSession(
        context,
        missed,
        plan: _services.plan,
      );
      await app.answerMissed(
        missed,
        kind: answer?.kind,
        reason: answer?.reason,
        note: answer?.note,
      );
    }
    if (state.exportReminderDue && mounted) {
      final export = await askExportReminder(context);
      if (!mounted) return;
      if (export) {
        app.exportReminderHandled();
        await Navigator.of(context).push(BackupPage.route(exportNow: true));
      } else {
        await app.snoozeExportReminder();
      }
    }
    if (state.photosDue && mounted) {
      final first = (await _services.photos.setDays()).isEmpty;
      if (!mounted) return;
      final take = await askProgressPhotos(context, first: first);
      if (!mounted) return;
      if (take) {
        app.photosHandled();
        await Navigator.of(context).push(PhotosPage.route(takeNow: true));
      } else {
        await app.snoozePhotos();
      }
    }
  }

  void _go(int days) {
    final next = _day.addDays(days);
    if (next.isAfter(_today)) return;
    HapticFeedback.selectionClick();
    setState(() => _day = next);
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppCubit>().state;
    if (app is! AppReady) return const SizedBox.shrink();
    return ValueListenableBuilder<int>(
      valueListenable: _services.revision,
      builder: (context, revision, _) => BlocProvider(
        key: ValueKey('${_day.key}-$revision-$_resumes'),
        create: (_) => CheckInCubit(
          logs: _services.logs,
          foods: _services.foods,
          plan: _services.plan,
          targets: _services.targets,
          profile: app.profile,
          day: _day,
          clock: _services.clock,
          health: _services.health,
        )..start(),
        child: BlocListener<AppCubit, AppState>(
          listenWhen: (a, b) =>
              a is AppReady && b is AppReady && a.profile != b.profile,
          listener: (context, state) => context
              .read<CheckInCubit>()
              .profileChanged((state as AppReady).profile),
          child: _CheckInScaffold(
            day: _day,
            today: _today,
            onPrevious: () => _go(-1),
            onNext: _day == _today ? null : () => _go(1),
            onToday: () => setState(() => _day = _today),
            onPick: (d) {
              if (!d.isAfter(_today)) setState(() => _day = d);
            },
          ),
        ),
      ),
    );
  }
}

class _CheckInScaffold extends StatelessWidget {
  const _CheckInScaffold({
    required this.day,
    required this.today,
    required this.onPrevious,
    required this.onNext,
    required this.onToday,
    required this.onPick,
  });

  final Day day;
  final Day today;
  final VoidCallback onPrevious;
  final VoidCallback? onNext;
  final VoidCallback onToday;
  final ValueChanged<Day> onPick;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      bottom: false,
      child: BlocBuilder<CheckInCubit, CheckInState>(
        builder: (context, state) => switch (state) {
          CheckInLoading() => _Frame(
            day: day,
            today: today,
            onPrevious: onPrevious,
            onNext: onNext,
            onToday: onToday,
            onPick: onPick,
            children: const [SizedBox(height: 200)],
          ),
          CheckInFailed(:final message) => _Frame(
            day: day,
            today: today,
            onPrevious: onPrevious,
            onNext: onNext,
            onToday: onToday,
            onPick: onPick,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 40),
                child: Text(message, style: lora(18, color: Palette.rust)),
              ),
            ],
          ),
          CheckInReady(:final view) => _Frame(
            day: day,
            today: today,
            onPrevious: onPrevious,
            onNext: onNext,
            onToday: onToday,
            onPick: onPick,
            subtitle: view.week.label,
            totals: _Totals(view: view),
            children: [
              SessionSection(view: view),
              BodySection(view: view),
              SleepSection(view: view),
              FoodSection(view: view),
              AdherenceSection(view: view),
              NoteSection(view: view),
              RulesSection(view: view),
              ExportSection(view: view),
              const SizedBox(height: 48),
            ],
          ),
        },
      ),
    ),
  );
}

/// Header, totals and the scrolling sections.
class _Frame extends StatelessWidget {
  const _Frame({
    required this.day,
    required this.today,
    required this.onPrevious,
    required this.onNext,
    required this.onToday,
    required this.onPick,
    required this.children,
    this.subtitle,
    this.totals,
  });

  final Day day;
  final Day today;
  final VoidCallback onPrevious;
  final VoidCallback? onNext;
  final VoidCallback onToday;
  final ValueChanged<Day> onPick;
  final String? subtitle;
  final Widget? totals;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final relative = day == today
        ? 'Today'
        : day == today.addDays(-1)
        ? 'Yesterday'
        : null;
    return RefreshIndicator(
      color: Palette.rust,
      // Pull down to read Apple Health again.
      onRefresh: () async {
        final cubit = context.read<CheckInCubit?>();
        await cubit?.refreshHealth();
      },
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 4, 0),
              child: Row(
                children: [
                  Expanded(child: Text('DIET & EXERCISE', style: kicker)),
                  IconButton(
                    tooltip: 'This week',
                    onPressed: () async {
                      final picked = await Navigator.of(context)
                          .push(WeekPage.route(day));
                      if (picked != null) onPick(picked);
                    },
                    icon: const Icon(
                      Icons.calendar_view_week_outlined,
                      color: Palette.ink,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Progress',
                    onPressed: () =>
                        Navigator.of(context).push(ProgressPage.route()),
                    icon: const Icon(Icons.show_chart, color: Palette.ink),
                  ),
                  IconButton(
                    tooltip: 'Settings',
                    onPressed: () =>
                        Navigator.of(context).push(SettingsPage.route()),
                    icon: const Icon(Icons.tune, color: Palette.ink),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 0),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Previous day',
                    iconSize: 30,
                    onPressed: onPrevious,
                    icon: const Icon(Icons.chevron_left, color: Palette.ink),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: day == today ? null : onToday,
                      child: Column(
                        children: [
                          Text(
                            [?relative, ?subtitle].join(' · ').toUpperCase(),
                            style: kicker,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            longDate(day),
                            style: lora(22, weight: FontWeight.w600),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Next day',
                    iconSize: 30,
                    onPressed: onNext,
                    icon: Icon(
                      Icons.chevron_right,
                      color: onNext == null ? Palette.rule : Palette.ink,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (totals != null) SliverToBoxAdapter(child: totals),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverList.list(children: children),
          ),
        ],
      ),
    );
  }
}

/// Protein and calories, large, against their targets.
class _Totals extends StatelessWidget {
  const _Totals({required this.view});

  final CheckInView view;

  @override
  Widget build(BuildContext context) {
    final s = view.snapshot;
    final t = view.targets;
    // With food that has no numbers, the real totals are higher than these:
    // they show with "+ ?" and a line naming what is missing.
    final incomplete = s.hasFood && !s.foodComplete;
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: Palette.ink, width: 1.5),
          bottom: BorderSide(color: Palette.ink, width: 1.5),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _Total(
                  label: 'Protein',
                  value: '${s.proteinG.round()}',
                  target: '/ ${trimmedDecimal(t.proteinMinG)} g',
                  reached: s.proteinG >= t.proteinMinG,
                  over: false,
                  incomplete: incomplete,
                ),
              ),
              Container(width: 1, height: 56, color: Palette.rule),
              Expanded(
                child: _Total(
                  label: 'Calories',
                  value: thousands(s.kcal),
                  target: '/ ${thousands(t.caloriesTarget)}',
                  reached: false,
                  over: s.kcal > t.caloriesMax,
                  incomplete: incomplete,
                ),
              ),
            ],
          ),
          if (incomplete)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Incomplete: ${withoutNumbersText(s)}',
                textAlign: TextAlign.center,
                style: lora(15, italic: true, color: Palette.rust),
              ),
            ),
        ],
      ),
    );
  }
}

class _Total extends StatelessWidget {
  const _Total({
    required this.label,
    required this.value,
    required this.target,
    required this.reached,
    required this.over,
    this.incomplete = false,
  });

  final String label;
  final String value;
  final String target;
  final bool reached;
  final bool over;

  /// Some food has no numbers, so the real total is higher than [value].
  final bool incomplete;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$label $value${incomplete ? ' plus unknown' : ''} $target',
    excludeSemantics: true,
    child: Column(
      children: [
        Text(label.toUpperCase(), style: kicker),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: value,
                style: lora(
                  40,
                  weight: FontWeight.w600,
                  color: over ? Palette.rust : Palette.ink,
                  features: tabular,
                ),
              ),
              if (incomplete)
                TextSpan(
                  text: '+?',
                  style: lora(24, weight: FontWeight.w600, color: Palette.rust),
                ),
              TextSpan(
                text: ' $target',
                style: lora(17, color: Palette.muted, features: tabular),
              ),
              if (reached)
                TextSpan(
                  text: '  ✓',
                  style: lora(20, color: Palette.ink),
                ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Copies [text] and confirms.
Future<void> copyText(
  BuildContext context,
  Future<String> text,
  String what,
) async {
  final value = await text;
  await Clipboard.setData(ClipboardData(text: value));
  if (context.mounted) showNotice(context, 'Copied $what.');
}
