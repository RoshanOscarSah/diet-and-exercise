import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../content/plan.dart';
import '../../core/day.dart';
import '../../data/database.dart';
import '../../ui/theme.dart';
import '../../ui/widgets/number_pad.dart';
import '../../ui/widgets/parts.dart';
import '../../logic/day_export.dart';
import '../workout/workout_page.dart';
import 'checkin_cubit.dart';
import 'prompts.dart';

/// The session: which one, rounds, reps per round, effort, and last time's
/// numbers to beat.
class SessionSection extends StatelessWidget {
  const SessionSection({super.key, required this.view});

  final CheckInView view;

  @override
  Widget build(BuildContext context) {
    final session = view.session;
    return Section(
      title: 'Session',
      trailing: TextButton(
        onPressed: () => _chooseSession(context),
        child: Text(session == null ? 'Choose' : 'Change'),
      ),
      child: session == null
          ? Text(
              'Nothing scheduled today.',
              style: lora(18, italic: true, color: Palette.muted),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(session.title, style: lora(30, weight: FontWeight.w600)),
                if (view.scheduled != null && view.scheduled!.id != session.id)
                  Text(
                    'Scheduled: ${view.scheduled!.title}',
                    style: lora(15, italic: true, color: Palette.rust),
                  ),
                if (_asksWhatHappened) _WhatHappened(view: view),
                const SizedBox(height: 4),
                if (session.isCircuit)
                  ..._circuit(context, session)
                else
                  ..._blocks(context, session),
              ],
            ),
    );
  }

  /// A past scheduled day with nothing logged says what happened instead,
  /// and lets that answer be given or changed.
  bool get _asksWhatHappened =>
      view.scheduled != null &&
      view.day.isBefore(view.today) &&
      !view.day.isBefore(view.profile.startDate) &&
      !view.snapshot.hasSessionEntry;

  List<Widget> _circuit(BuildContext context, SessionDef session) {
    final cubit = context.read<CheckInCubit>();
    final rounds = view.snapshot.roundsDone;
    final columns = rounds > session.rounds ? rounds : session.rounds;
    final last = view.lastTime;
    return [
      Row(
        children: [
          Expanded(
            child: Text(
              last == null
                  ? '${session.rounds} rounds · first time logged'
                  : 'Last ${session.title}: ${weekdayShort[last.day.weekday - 1]} ${last.day.day} ${monthShort[last.day.month - 1]}',
              style: lora(15, italic: true, color: Palette.muted),
            ),
          ),
        ],
      ),
      if (view.isToday) ...[
        const SizedBox(height: 12),
        MinHeight(
          64,
          child: FilledButton.icon(
            onPressed: () =>
                Navigator.of(context).push(WorkoutPage.route(context)),
            icon: const Icon(Icons.play_arrow_rounded, size: 30),
            label: Text(
              view.snapshot.roundsDone == 0
                  ? 'Start workout'
                  : 'Carry on with the workout',
            ),
          ),
        ),
      ],
      const SizedBox(height: 10),
      _RoundsStepper(
        rounds: rounds,
        planned: session.rounds,
        onChanged: cubit.setRounds,
      ),
      for (final ex in view.exercises)
        ExerciseRow(
          exercise: ex,
          columns: columns,
          values: view.snapshot.exerciseLog(ex.id)?.reps ?? const [],
          lastValues: last?.reps[ex.id],
          effort: view.snapshot.exerciseLog(ex.id)?.effort,
          best: view.bestBefore[ex.id],
        ),
    ];
  }

  List<Widget> _blocks(BuildContext context, SessionDef session) {
    final done =
        view.snapshot.session?.sessionId == session.id &&
        view.snapshot.session!.done;
    return [
      Text(session.blocksText, style: lora(18)),
      const SizedBox(height: 14),
      MinHeight(
        64,
        child: done
            ? FilledButton.icon(
                onPressed: () => context.read<CheckInCubit>().setDone(false),
                icon: const Icon(Icons.check),
                label: const Text('Done'),
              )
            : OutlinedButton(
                onPressed: () {
                  HapticFeedback.mediumImpact();
                  context.read<CheckInCubit>().setDone(true);
                },
                child: const Text('Mark done'),
              ),
      ),
    ];
  }

  Future<void> _chooseSession(BuildContext context) async {
    final cubit = context.read<CheckInCubit>();
    final sessions = view.allSessions;
    final picked = await showSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                'Which session?',
                style: lora(20, weight: FontWeight.w600),
              ),
            ),
            for (final s in sessions)
              ListTile(
                minTileHeight: tapSize,
                title: Text(s.title, style: lora(19)),
                subtitle: s.id == view.scheduled?.id
                    ? Text('Scheduled', style: lora(14, color: Palette.rust))
                    : null,
                trailing: s.id == view.session?.id
                    ? const Icon(Icons.check, color: Palette.rust)
                    : null,
                onTap: () => Navigator.pop(context, s.id),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (picked != null && picked != view.snapshot.session?.sessionId) {
      final hasEntries = view.snapshot.hasSessionEntry;
      if (hasEntries && context.mounted) {
        final ok = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Change session?'),
            content: const Text(
              'The reps and effort logged for this session will be removed.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Keep'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Change'),
              ),
            ],
          ),
        );
        if (ok != true) return;
      }
      await cubit.chooseSession(picked);
    }
  }
}

class _RoundsStepper extends StatelessWidget {
  const _RoundsStepper({
    required this.rounds,
    required this.planned,
    required this.onChanged,
  });

  final int rounds;
  final int planned;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 4),
    decoration: BoxDecoration(
      color: Palette.paperDeep,
      borderRadius: BorderRadius.circular(6),
    ),
    child: Row(
      children: [
        IconButton(
          tooltip: 'One round fewer',
          iconSize: 28,
          onPressed: rounds > 0 ? () => onChanged(rounds - 1) : null,
          icon: const Icon(Icons.remove),
        ),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '$rounds',
                  style: lora(28, weight: FontWeight.w600, features: tabular),
                ),
                TextSpan(
                  text: ' of $planned rounds',
                  style: lora(17, color: Palette.muted),
                ),
              ],
            ),
            textAlign: TextAlign.center,
          ),
        ),
        IconButton(
          tooltip: 'One round more',
          iconSize: 28,
          onPressed: () {
            HapticFeedback.selectionClick();
            onChanged(rounds + 1);
          },
          icon: const Icon(Icons.add),
        ),
      ],
    ),
  );
}

/// One exercise: name, last time, one cell per round, effort.
///
/// An empty cell shows last time's number faintly. One tap takes it; a tap on
/// a filled cell opens the keypad to change it. Marking a round done takes
/// every faint number in it (see [CheckInCubit.completeRounds]).
class ExerciseRow extends StatelessWidget {
  const ExerciseRow({
    super.key,
    required this.exercise,
    required this.columns,
    required this.values,
    required this.lastValues,
    required this.effort,
    this.best,
    this.showHeader = true,
    this.currentRound,
  });

  final ExerciseDef exercise;
  final int columns;
  final List<int?> values;
  final List<int?>? lastValues;
  final Effort? effort;

  /// The best single round before this day; null if never logged.
  final int? best;

  /// The workout screen shows the name and dose itself.
  final bool showHeader;

  /// The round the workout screen is on: its empty cell is outlined.
  final int? currentRound;

  int? _ghost(int round) => exercise.suggestionFor(round, lastValues);

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CheckInCubit>();
    final unit = exercise.isTimed ? 's' : '';
    final last = [for (final v in lastValues ?? const <int?>[]) ?v];
    final today = [for (final v in values) ?v];
    final top = today.isEmpty ? null : today.reduce((a, b) => a > b ? a : b);
    final beaten = best != null && top != null && top > best!;
    return Padding(
      padding: const EdgeInsets.only(top: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showHeader)
            // The dose wraps once it would take more than 60% of the row, so
            // the largest text sizes can't push it off the screen.
            LayoutBuilder(
              builder: (context, box) => Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          exercise.logName,
                          style: lora(20, weight: FontWeight.w600),
                        ),
                        if (exercise.finisher) const FinisherTag(),
                      ],
                    ),
                  ),
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: box.maxWidth * 0.6),
                    child: Text(
                      exercise.dose,
                      textAlign: TextAlign.end,
                      style: lora(15, color: Palette.muted),
                    ),
                  ),
                ],
              ),
            ),
          if (last.isNotEmpty)
            Text(
              'Last time: ${last.join(', ')}${exercise.isTimed ? ' s' : ''}',
              style: lora(17, weight: FontWeight.w600, color: Palette.rust),
            ),
          if (beaten)
            Text(
              'New best: $top$unit (was $best$unit)',
              style: lora(16, weight: FontWeight.w700, color: Palette.rust),
            )
          else if (best != null)
            Text('Best: $best$unit', style: lora(15, color: Palette.muted)),
          const SizedBox(height: 8),
          Row(
            children: [
              for (var round = 0; round < columns; round++) ...[
                if (round > 0) const SizedBox(width: 8),
                Expanded(
                  child: _RepCell(
                    round: round,
                    value: round < values.length ? values[round] : null,
                    ghost: _ghost(round),
                    unit: unit,
                    current: round == currentRound,
                    onTake: (v) => cubit.setReps(exercise.id, round, v),
                    onEdit: () async {
                      final current = round < values.length
                          ? values[round]
                          : null;
                      final result = await showNumberPad(
                        context,
                        title: '${exercise.logName}, round ${round + 1}',
                        hint: exercise.isTimed ? 'Seconds held' : exercise.dose,
                        initial: current ?? _ghost(round),
                        unit: exercise.isTimed ? 's' : 'reps',
                        maxLength: 3,
                      );
                      switch (result) {
                        case PadValue(:final value):
                          await cubit.setReps(
                            exercise.id,
                            round,
                            value.round(),
                          );
                        case PadCleared():
                          await cubit.setReps(exercise.id, round, null);
                        case null:
                          break;
                      }
                    },
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          ChoiceRow<Effort>(
            label: exercise.logName,
            value: effort,
            options: const [
              (Effort.easy, 'Easy'),
              (Effort.right, 'About right'),
              (Effort.failure, 'Hit failure'),
            ],
            onChanged: (e) => cubit.setEffort(exercise.id, e),
          ),
        ],
      ),
    );
  }
}

class _RepCell extends StatelessWidget {
  const _RepCell({
    required this.round,
    required this.value,
    required this.ghost,
    required this.unit,
    required this.onTake,
    required this.onEdit,
    this.current = false,
  });

  final bool current;
  final int round;
  final int? value;
  final int? ghost;
  final String unit;
  final ValueChanged<int> onTake;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final filled = value != null;
    return Semantics(
      button: true,
      label:
          'Round ${round + 1}: ${filled ? '$value' : 'empty${ghost != null ? ', tap for $ghost' : ''}'}',
      excludeSemantics: true,
      child: MinHeight(
        64,
        child: Material(
          color: filled ? Palette.ink : Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(6),
            side: BorderSide(
              color: filled
                  ? Palette.ink
                  : current
                  ? Palette.rust
                  : Palette.rule,
              width: current && !filled ? 2.5 : 1.5,
            ),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(6),
            onTap: () {
              if (!filled && ghost != null) {
                HapticFeedback.lightImpact();
                onTake(ghost!);
              } else {
                onEdit();
              }
            },
            onLongPress: onEdit,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  filled
                      ? '$value$unit'
                      : (ghost == null ? '+' : '$ghost$unit'),
                  style: lora(
                    26,
                    weight: FontWeight.w600,
                    color: filled
                        ? Palette.paper
                        : Palette.muted.withValues(alpha: 0.75),
                    features: tabular,
                  ),
                ),
                Text(
                  'R${round + 1}',
                  style: lora(
                    11,
                    color: filled ? Palette.paperDeep : Palette.muted,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "Skipped — travel", "Did something else: 5-hour hike" or "Nothing
/// logged", with a button to answer or change it.
class _WhatHappened extends StatelessWidget {
  const _WhatHappened({required this.view});

  final CheckInView view;

  @override
  Widget build(BuildContext context) {
    final m = view.snapshot.missedOn;
    final kind = m?.kind;
    final reason = m?.reason;
    final note = m?.note?.trim();
    final text = switch (kind) {
      null => 'Nothing logged.',
      MissedKind.skipped =>
        'Skipped${reason == null ? '' : ': ${missedReasonWord(reason)}'}.',
      MissedKind.forgotten =>
        'Done, not logged${reason == null ? '' : ': ${missedReasonWord(reason)}'}.',
      MissedKind.replaced =>
        note == null || note.isEmpty
            ? 'Did something else instead.'
            : 'Did something else: $note.',
    };
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      // The button takes at most half the row, wrapping its words at the
      // largest text sizes rather than pushing past the edge.
      child: LayoutBuilder(
        builder: (context, box) => Row(
          children: [
            Expanded(
              child: Text(
                text,
                style: lora(
                  17,
                  italic: true,
                  color: kind == MissedKind.replaced
                      ? Palette.ink
                      : Palette.rust,
                ),
              ),
            ),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: box.maxWidth * 0.5),
              child: TextButton(
                onPressed: () => _ask(context),
                child: Text(
                  kind == null ? 'Say what happened' : 'Change',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _ask(BuildContext context) async {
    final cubit = context.read<CheckInCubit>();
    final answer = await askMissedSession(
      context,
      view.day,
      plan: null,
      session: view.scheduled,
      changing: true,
    );
    if (answer != null) await cubit.answerMissed(answer);
  }
}
