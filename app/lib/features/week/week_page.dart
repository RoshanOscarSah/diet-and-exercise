import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app/app_cubit.dart';
import '../../app/services.dart';
import '../../content/plan.dart';
import '../../core/day.dart';
import '../../core/safe_emit.dart';
import '../../data/repositories/log_repository.dart';
import '../../logic/day_snapshot.dart';
import '../../ui/theme.dart';

sealed class WeekState {
  const WeekState();
}

class WeekLoading extends WeekState {
  const WeekLoading();
}

class WeekFailed extends WeekState {
  const WeekFailed(this.message);

  final String message;
}

class WeekReady extends WeekState {
  const WeekReady({
    required this.monday,
    required this.today,
    required this.week,
    required this.days,
  });

  final Day monday;
  final Day today;
  final WeekPlan week;
  final List<WeekDayRow> days;
}

enum DayStatus {
  done,
  partial,

  /// Not logged, but something else was done instead.
  replaced,
  missed,
  upcoming,
  rest,
  beforeStart,
}

class WeekDayRow {
  const WeekDayRow({
    required this.day,
    required this.session,
    required this.logged,
    required this.status,
    this.instead,
  });

  final Day day;

  /// What was done in place of the session, for [DayStatus.replaced].
  final String? instead;

  /// What the plan says for the day.
  final SessionDef? session;

  /// A different session logged instead, if any.
  final SessionDef? logged;
  final DayStatus status;
}

/// The plan for one Monday-to-Sunday week, with what was done.
class WeekCubit extends Cubit<WeekState> with SafeEmit<WeekState> {
  WeekCubit(this._logs, this._plan, this._today, {this._firstDay})
    : super(const WeekLoading());

  final LogRepository _logs;
  final Plan _plan;
  final Day _today;

  /// The first tracked day: nothing before it counts as missed.
  final Day? _firstDay;

  Future<void> show(Day anyDay) async {
    try {
      final monday = anyDay.monday;
      final snaps = await _logs.snapshots(monday, monday.addDays(6));
      safeEmit(
        WeekReady(
          monday: monday,
          today: _today,
          week: _plan.weekPlanFor(monday),
          days: [for (final s in snaps) _row(s)],
        ),
      );
    } catch (e) {
      safeEmit(WeekFailed('This week couldn\'t be loaded: $e'));
    }
  }

  WeekDayRow _row(DaySnapshot s) {
    final scheduled = _plan.sessionFor(s.day);
    final loggedId = s.session?.sessionId;
    final logged = s.hasSessionEntry && loggedId != scheduled?.id
        ? _plan.sessions[loggedId]
        : null;
    final DayStatus status;
    if (scheduled == null) {
      status = DayStatus.rest;
    } else if (completesScheduled(s, scheduled)) {
      status = DayStatus.done;
    } else if (s.hasSessionEntry) {
      status = DayStatus.partial;
    } else if (s.replaced) {
      status = DayStatus.replaced;
    } else if (_firstDay != null && s.day.isBefore(_firstDay)) {
      status = DayStatus.beforeStart;
    } else if (s.day.isBefore(_today)) {
      status = DayStatus.missed;
    } else {
      status = DayStatus.upcoming;
    }
    return WeekDayRow(
      day: s.day,
      session: scheduled,
      logged: logged,
      status: status,
      instead: status == DayStatus.replaced ? s.missedOn?.note : null,
    );
  }
}

/// The weekly schedule view. Tapping a day opens its check-in.
class WeekPage extends StatelessWidget {
  const WeekPage({super.key});

  /// Pops with the [Day] tapped, if any.
  static Route<Day> route(Day day) => MaterialPageRoute(
    builder: (context) {
      final s = context.read<Services>();
      final app = context.read<AppCubit>().state;
      return BlocProvider(
        create: (_) => WeekCubit(
          s.logs,
          s.plan,
          Day.of(s.clock.now()),
          firstDay: app is AppReady ? app.profile.startDate : null,
        )..show(day),
        child: const WeekPage(),
      );
    },
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('The week')),
    body: BlocBuilder<WeekCubit, WeekState>(
      builder: (context, state) => switch (state) {
        WeekLoading() => const SizedBox.shrink(),
        WeekFailed(:final message) => Padding(
          padding: const EdgeInsets.all(20),
          child: Text(message, style: lora(17, color: Palette.rust)),
        ),
        WeekReady() => _body(context, state),
      },
    ),
  );

  Widget _body(BuildContext context, WeekReady s) {
    final cubit = context.read<WeekCubit>();
    final sunday = s.monday.addDays(6);
    final canGoOn = !s.monday.addDays(7).isAfter(s.today.addDays(13));
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 40),
      children: [
        Row(
          children: [
            IconButton(
              tooltip: 'Previous week',
              iconSize: 30,
              onPressed: () => cubit.show(s.monday.addDays(-7)),
              icon: const Icon(Icons.chevron_left, color: Palette.ink),
            ),
            Expanded(
              child: Column(
                children: [
                  Text(s.week.name.toUpperCase(), style: kicker),
                  Text(
                    '${s.monday.day} ${monthShort[s.monday.month - 1]} – '
                    '${sunday.day} ${monthShort[sunday.month - 1]}',
                    style: lora(22, weight: FontWeight.w600),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Next week',
              iconSize: 30,
              onPressed: canGoOn ? () => cubit.show(s.monday.addDays(7)) : null,
              icon: Icon(
                Icons.chevron_right,
                color: canGoOn ? Palette.ink : Palette.rule,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        for (final row in s.days) _DayTile(row: row, today: s.today),
      ],
    );
  }
}

class _DayTile extends StatelessWidget {
  const _DayTile({required this.row, required this.today});

  final WeekDayRow row;
  final Day today;

  @override
  Widget build(BuildContext context) {
    final isToday = row.day == today;
    final session = row.session;
    final (mark, markColor) = switch (row.status) {
      DayStatus.done => ('✓', Palette.ink),
      DayStatus.partial => ('½', Palette.rust),
      DayStatus.replaced => ('↺', Palette.ink),
      DayStatus.missed => ('✗', Palette.rust),
      DayStatus.upcoming => ('', Palette.muted),
      DayStatus.rest => ('', Palette.muted),
      DayStatus.beforeStart => ('', Palette.muted),
    };
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 3),
      decoration: BoxDecoration(
        color: isToday ? Palette.paperDeep : null,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: isToday ? Palette.ink : Palette.rule),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        // Only past days and today have a check-in.
        onTap: row.day.isAfter(today)
            ? null
            : () => Navigator.of(context).pop(row.day),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 54,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      weekdayShort[row.day.weekday - 1].toUpperCase(),
                      style: kicker,
                    ),
                    Text(
                      '${row.day.day}',
                      style: lora(24, weight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      session?.title ?? 'Rest',
                      style: lora(19, weight: FontWeight.w600),
                    ),
                    if (session != null)
                      Text(
                        session.isCircuit
                            ? '${session.rounds} rounds · ${session.exerciseIds.length} exercises'
                            : session.blocksText,
                        style: lora(15, color: Palette.muted),
                      ),
                    if (row.status == DayStatus.beforeStart)
                      Text(
                        'Before your first tracked day',
                        style: lora(15, italic: true, color: Palette.muted),
                      ),
                    if (row.logged != null)
                      Text(
                        'Did ${row.logged!.title} instead',
                        style: lora(15, italic: true, color: Palette.rust),
                      ),
                    if (row.status == DayStatus.replaced)
                      Text(
                        row.instead == null || row.instead!.trim().isEmpty
                            ? 'Did something else instead'
                            : 'Instead: ${row.instead!.trim()}',
                        style: lora(15, italic: true, color: Palette.rust),
                      ),
                    if (isToday)
                      Text(
                        'Today',
                        style: lora(
                          14,
                          weight: FontWeight.w600,
                          color: Palette.rust,
                        ),
                      ),
                  ],
                ),
              ),
              Text(
                mark,
                style: lora(26, weight: FontWeight.w600, color: markColor),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
