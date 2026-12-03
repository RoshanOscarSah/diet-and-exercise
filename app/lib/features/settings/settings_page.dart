import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app/app_cubit.dart';
import '../../app/services.dart';
import '../../app_version.dart';
import '../../core/day.dart';
import '../../core/format.dart';
import '../../core/safe_emit.dart';
import '../../data/database.dart';
import '../../data/migrations.dart';
import '../../data/repositories/settings_repository.dart';
import '../../logic/profile.dart';
import '../../ui/theme.dart';
import '../../ui/widgets/number_pad.dart';
import '../../ui/widgets/parts.dart';
import '../backup/backup_page.dart';
import '../foods/foods_page.dart';
import 'reminders_section.dart';

sealed class LedgerState {
  const LedgerState();
}

class LedgerLoading extends LedgerState {
  const LedgerLoading();
}

class LedgerReady extends LedgerState {
  const LedgerReady(this.rows);

  final List<SchemaMigration> rows;
}

class LedgerFailed extends LedgerState {
  const LedgerFailed(this.message);

  final String message;
}

/// The migration ledger shown at the foot of Settings.
class LedgerCubit extends Cubit<LedgerState> with SafeEmit<LedgerState> {
  LedgerCubit(this._settings) : super(const LedgerLoading());

  final SettingsRepository _settings;

  Future<void> load() async {
    try {
      safeEmit(LedgerReady(await _settings.migrationLedger()));
    } catch (e) {
      safeEmit(LedgerFailed('$e'));
    }
  }
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  static Route<void> route() => MaterialPageRoute(
    builder: (context) => MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => LedgerCubit(context.read<Services>().settings)..load(),
        ),
        BlocProvider(
          create: (_) =>
              RemindersCubit(context.read<Services>().reminders)..load(),
        ),
      ],
      child: const SettingsPage(),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppCubit>().state;
    if (app is! AppReady) return const Scaffold();
    final p = app.profile;
    final targets = context.read<Services>().targets;
    final factor = p.activeEnergyFactor ?? targets.activeEnergyFactor;
    final cubit = context.read<AppCubit>();

    Future<void> save(Profile updated) => cubit.updateProfile(updated);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 48),
        children: [
          Section(
            title: 'You',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: ValueTile(
                        label: 'Height',
                        value: trimmedDecimal(p.heightCm),
                        unit: 'cm',
                        onTap: () async {
                          final r = await showNumberPad(
                            context,
                            title: 'Height',
                            hint: 'Used for waist ÷ height and resting energy.',
                            unit: 'cm',
                            decimal: true,
                            initial: p.heightCm,
                          );
                          if (r is PadValue &&
                              r.value >= 100 &&
                              r.value <= 230) {
                            await save(
                              p.copyWith(heightCm: r.value.toDouble()),
                            );
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ValueTile(
                        label: 'Age',
                        value: '${p.age}',
                        unit: '',
                        onTap: () async {
                          final r = await showNumberPad(
                            context,
                            title: 'Age',
                            unit: 'years',
                            maxLength: 2,
                            initial: p.age,
                          );
                          if (r is PadValue && r.value >= 14 && r.value <= 99) {
                            await save(p.copyWith(age: r.value.round()));
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ChoiceRow<Sex>(
                  label: 'Sex, for resting energy',
                  value: p.sex,
                  options: const [(Sex.male, 'Male'), (Sex.female, 'Female')],
                  onChanged: (s) {
                    if (s != null) save(p.copyWith(sex: s));
                  },
                ),
                const SizedBox(height: 8),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  minTileHeight: tapSize,
                  title: Text('First tracked day', style: lora(17)),
                  subtitle: Text(
                    longDate(p.startDate),
                    style: lora(15, color: Palette.muted),
                  ),
                  trailing: const Icon(Icons.edit_calendar_outlined),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: p.startDate.startLocal,
                      firstDate: DateTime(2024),
                      lastDate: DateTime.now(),
                    );
                    if (picked != null) {
                      await save(p.copyWith(startDate: Day.of(picked)));
                    }
                  },
                ),
              ],
            ),
          ),
          Section(
            title: 'Watch Move calories',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ValueTile(
                  label: 'Share of Move that counts',
                  value: '${(factor * 100).round()} %',
                  unit: '',
                  onTap: () async {
                    final r = await showNumberPad(
                      context,
                      title: 'Share of Move that counts',
                      hint: 'Percent, 0–100.',
                      unit: '%',
                      maxLength: 3,
                      initial: (factor * 100).round(),
                    );
                    if (r is PadValue && r.value >= 0 && r.value <= 100) {
                      await save(
                        p.copyWith(activeEnergyFactor: () => r.value / 100),
                      );
                    }
                    if (r is PadCleared) {
                      await save(p.copyWith(activeEnergyFactor: () => null));
                    }
                  },
                ),
                const SizedBox(height: 10),
                Text(
                  'Apple Watch active calories usually run 20–40 % high, so the deficit counts only '
                  '${(factor * 100).round()} % of Move. This is an estimate, not a measurement. If your '
                  'weight falls more slowly than the deficit says it should, lower this. '
                  'Clear it to go back to ${(targets.activeEnergyFactor * 100).round()} % from targets.json.',
                  style: lora(15, italic: true, color: Palette.muted),
                ),
              ],
            ),
          ),
          const RemindersSection(),
          const _HealthSection(),
          Section(
            title: 'Data',
            child: Column(
              children: [
                _Link(
                  label: 'Food chips',
                  onTap: () => Navigator.of(context).push(FoodsPage.route()),
                ),
                _Link(
                  label: 'Backup, export and import',
                  onTap: () => Navigator.of(context).push(BackupPage.route()),
                ),
              ],
            ),
          ),
          Section(
            title: 'About',
            child: BlocBuilder<LedgerCubit, LedgerState>(
              builder: (context, state) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Version $appVersion · database schema v$currentSchemaVersion',
                    style: lora(16),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Migrations applied',
                    style: lora(15, color: Palette.muted),
                  ),
                  ...switch (state) {
                    LedgerLoading() => const <Widget>[],
                    LedgerFailed(:final message) => [
                      Text(message, style: lora(15, color: Palette.rust)),
                    ],
                    LedgerReady(:final rows) => [
                      for (final r in rows)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            'v${r.version} · ${r.description} · ${shortDate(Day.of(r.appliedAt))}',
                            style: lora(15, features: tabular),
                          ),
                        ),
                    ],
                  },
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Link extends StatelessWidget {
  const _Link({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    minTileHeight: tapSize,
    title: Text(label, style: lora(18)),
    trailing: const Icon(Icons.chevron_right),
    onTap: onTap,
  );
}

/// Apple Health: connect, read again, or stop reading. Read-only.
class _HealthSection extends StatefulWidget {
  const _HealthSection();

  @override
  State<_HealthSection> createState() => _HealthSectionState();
}

class _HealthSectionState extends State<_HealthSection> {
  bool? _connected;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    final c = await context.read<Services>().health.connected();
    if (mounted) setState(() => _connected = c);
  }

  Future<void> _run(Future<void> Function() action, String done) async {
    final services = context.read<Services>();
    setState(() => _busy = true);
    try {
      await action();
      services.dataReplaced();
      if (mounted) showNotice(context, done);
    } catch (e) {
      if (mounted) showNotice(context, 'Apple Health couldn\'t be read: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
      await _check();
    }
  }

  @override
  Widget build(BuildContext context) {
    final health = context.read<Services>().health;
    final connected = _connected;
    return Section(
      title: 'Apple Health',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            connected == true
                ? 'Reading Apple Health.'
                : 'Not connected. Weight, Move and sleep are typed by hand.',
            style: lora(18, weight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            'The app reads steps, Move calories, exercise minutes, sleep and '
            'weight. It never writes to Health. Health values fill in what '
            'you haven\'t typed; anything you type always wins.',
            style: lora(15, color: Palette.muted),
          ),
          const SizedBox(height: 12),
          if (connected == false)
            SizedBox(
              height: tapSize,
              child: FilledButton(
                onPressed: _busy
                    ? null
                    : () => _run(
                        health.connect,
                        'Connected. Today is read from Health.',
                      ),
                child: const Text('Connect Apple Health'),
              ),
            ),
          if (connected == true) ...[
            SizedBox(
              height: tapSize,
              child: OutlinedButton(
                onPressed: _busy
                    ? null
                    : () => _run(() async {
                        final services = context.read<Services>();
                        final today = Day.of(services.clock.now());
                        if (!await health.refresh(today)) {
                          throw 'nothing came back';
                        }
                      }, 'Today read from Health again.'),
                child: const Text('Read Health now'),
              ),
            ),
            TextButton(
              onPressed: _busy
                  ? null
                  : () => _run(
                      health.disconnect,
                      'Stopped. Values already read stay in your log.',
                    ),
              child: const Text('Stop reading Health'),
            ),
          ],
          const SizedBox(height: 8),
          Text(
            'Health never tells an app what you allowed. If a value never '
            'appears, turn it on in the Health app: your profile picture › '
            'Apps › Diet & Exercise. If access was refused, the app works '
            'as before.',
            style: lora(14, italic: true, color: Palette.muted),
          ),
        ],
      ),
    );
  }
}
