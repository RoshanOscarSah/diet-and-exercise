import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/format.dart';
import '../../core/safe_emit.dart';
import '../../data/repositories/reminder_repository.dart';
import '../../logic/reminders.dart';
import '../../ui/theme.dart';
import '../../ui/widgets/parts.dart';

class RemindersState {
  const RemindersState({required this.prefs, required this.permitted});

  final ReminderPrefs prefs;

  /// Whether iOS lets the app show notifications; null while checking.
  final bool? permitted;

  RemindersState copyWith({ReminderPrefs? prefs, bool? permitted}) =>
      RemindersState(
        prefs: prefs ?? this.prefs,
        permitted: permitted ?? this.permitted,
      );
}

/// The Reminders section of Settings: each reminder on or off, and when.
class RemindersCubit extends Cubit<RemindersState>
    with SafeEmit<RemindersState> {
  RemindersCubit(this._reminders)
    : super(RemindersState(prefs: ReminderPrefs.defaults(), permitted: null));

  final ReminderRepository _reminders;

  Future<void> load() async {
    final prefs = await _reminders.prefs();
    bool permitted;
    try {
      permitted = await _reminders.permitted();
    } catch (_) {
      permitted = false;
    }
    safeEmit(RemindersState(prefs: prefs, permitted: permitted));
  }

  Future<void> setOn(ReminderKind kind, bool on) async {
    await _save(kind, state.prefs[kind].copyWith(on: on));
    // Turning one on is when to ask iOS, if it hasn't been asked yet.
    if (on && state.permitted != true) {
      var allowed = false;
      try {
        allowed = await _reminders.notifier.requestPermission();
      } catch (_) {}
      safeEmit(state.copyWith(permitted: allowed));
    }
    await _reminders.syncQuietly();
  }

  Future<void> setMinute(ReminderKind kind, int minute) async {
    await _save(kind, state.prefs[kind].copyWith(minute: minute));
    await _reminders.syncQuietly();
  }

  Future<void> _save(ReminderKind kind, ReminderSetting setting) async {
    final prefs = state.prefs.withSetting(kind, setting);
    safeEmit(state.copyWith(prefs: prefs));
    await _reminders.savePrefs(prefs);
  }

  Future<void> openIosSettings() => _reminders.notifier.openSettings();
}

class RemindersSection extends StatefulWidget {
  const RemindersSection({super.key});

  @override
  State<RemindersSection> createState() => _RemindersSectionState();
}

class _RemindersSectionState extends State<RemindersSection> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Back from iOS Settings: notifications may have been turned on.
    _lifecycle = AppLifecycleListener(
      onResume: () => context.read<RemindersCubit>().load(),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<RemindersCubit, RemindersState>(
        builder: (context, state) {
          final cubit = context.read<RemindersCubit>();
          return Section(
            title: 'Reminders',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (state.permitted == false && state.prefs.anyOn) ...[
                  Text(
                    'Notifications are off for Diet & Exercise in iOS '
                    'Settings, so no reminders arrive.',
                    style: lora(
                      16,
                      weight: FontWeight.w600,
                      color: Palette.rust,
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      onPressed: cubit.openIosSettings,
                      child: const Text('Open iOS Settings'),
                    ),
                  ),
                ],
                for (final kind in ReminderKind.values)
                  _ReminderRow(
                    kind: kind,
                    setting: state.prefs[kind],
                    onChanged: (on) => unawaited(cubit.setOn(kind, on)),
                    onTime: () async {
                      final m = await showTimeWheel(
                        context,
                        title: kind.label,
                        initialMinute: state.prefs[kind].minute,
                      );
                      // -1 is the wheel's "Clear": a reminder keeps its time.
                      if (m != null && m >= 0) {
                        await cubit.setMinute(kind, m);
                      }
                    },
                  ),
                const SizedBox(height: 8),
                Text(
                  'Reminders are set on this phone, so they arrive offline. '
                  'They are not in backups.',
                  style: lora(14, italic: true, color: Palette.muted),
                ),
              ],
            ),
          );
        },
      );
}

class _ReminderRow extends StatelessWidget {
  const _ReminderRow({
    required this.kind,
    required this.setting,
    required this.onChanged,
    required this.onTime,
  });

  final ReminderKind kind;
  final ReminderSetting setting;
  final ValueChanged<bool> onChanged;
  final VoidCallback onTime;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(kind.label, style: lora(18)),
              Text(kind.about, style: lora(15, color: Palette.muted)),
            ],
          ),
        ),
        const SizedBox(width: 8),
        TextButton(
          onPressed: setting.on ? onTime : null,
          child: Text(
            clockTime(setting.minute),
            semanticsLabel: '${kind.label} time ${clockTime(setting.minute)}',
            style: lora(
              18,
              weight: FontWeight.w600,
              color: setting.on ? Palette.rust : Palette.muted,
              features: tabular,
            ),
          ),
        ),
        Switch(
          value: setting.on,
          onChanged: onChanged,
          activeTrackColor: Palette.rust,
        ),
      ],
    ),
  );
}
