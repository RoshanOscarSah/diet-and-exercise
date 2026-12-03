import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app/app_cubit.dart';
import '../../core/day.dart';
import '../../core/format.dart';
import '../../logic/profile.dart';
import '../../ui/theme.dart';
import '../../ui/widgets/number_pad.dart';
import '../../ui/widgets/parts.dart';

/// First launch: the numbers the rules need. They stay on the phone.
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key, required this.defaultStart});

  final Day defaultStart;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  double? _height;
  int? _age;
  Sex? _sex;
  late Day _start = widget.defaultStart;
  double? _weight;
  double? _waist;
  bool _saving = false;
  String? _error;

  bool get _complete => _height != null && _age != null && _sex != null;

  Future<void> _finish() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await context.read<AppCubit>().completeOnboarding(
        profile: Profile(
          heightCm: _height!,
          age: _age!,
          sex: _sex!,
          startDate: _start,
        ),
        startWeightKg: _weight,
        startWaistCm: _waist,
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = 'Couldn\'t save: $e';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
        children: [
          Text('DIET & EXERCISE', style: kicker),
          const SizedBox(height: 6),
          Text(
            'Before the first check-in',
            style: lora(30, weight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            'Height gives waist ÷ height; height, age and sex give resting energy for the deficit. '
            'All of it stays on this phone and in your own backups.',
            style: lora(17, color: Palette.muted),
          ),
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
                        value: _height == null
                            ? null
                            : trimmedDecimal(_height!),
                        unit: 'cm',
                        onTap: () async {
                          final r = await showNumberPad(
                            context,
                            title: 'Height',
                            unit: 'cm',
                            decimal: true,
                            initial: _height,
                          );
                          if (r is PadValue &&
                              r.value >= 100 &&
                              r.value <= 230) {
                            setState(() => _height = r.value.toDouble());
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ValueTile(
                        label: 'Age',
                        value: _age?.toString(),
                        unit: '',
                        onTap: () async {
                          final r = await showNumberPad(
                            context,
                            title: 'Age',
                            unit: 'years',
                            maxLength: 2,
                            initial: _age,
                          );
                          if (r is PadValue && r.value >= 14 && r.value <= 99) {
                            setState(() => _age = r.value.round());
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ChoiceRow<Sex>(
                  label: 'Sex, for resting energy',
                  value: _sex,
                  options: const [(Sex.male, 'Male'), (Sex.female, 'Female')],
                  onChanged: (s) => setState(() => _sex = s),
                ),
              ],
            ),
          ),
          Section(
            title: 'Starting point',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  minTileHeight: tapSize,
                  title: Text('First tracked day', style: lora(17)),
                  subtitle: Text(
                    longDate(_start),
                    style: lora(15, color: Palette.muted),
                  ),
                  trailing: const Icon(Icons.edit_calendar_outlined),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _start.startLocal,
                      firstDate: DateTime(2024),
                      lastDate: DateTime.now().add(const Duration(days: 60)),
                    );
                    if (picked != null) setState(() => _start = Day.of(picked));
                  },
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: ValueTile(
                        label: 'Weight, optional',
                        value: _weight == null ? null : oneDecimal(_weight!),
                        unit: 'kg',
                        onTap: () async {
                          final r = await showNumberPad(
                            context,
                            title: 'Starting weight',
                            unit: 'kg',
                            decimal: true,
                            initial: _weight,
                          );
                          if (r is PadValue) {
                            setState(() => _weight = r.value.toDouble());
                          }
                          if (r is PadCleared) setState(() => _weight = null);
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ValueTile(
                        label: 'Waist, optional',
                        value: _waist == null ? null : oneDecimal(_waist!),
                        unit: 'cm',
                        onTap: () async {
                          final r = await showNumberPad(
                            context,
                            title: 'Starting waist',
                            hint: 'At the navel, relaxed, after breathing out.',
                            unit: 'cm',
                            decimal: true,
                            initial: _waist,
                          );
                          if (r is PadValue) {
                            setState(() => _waist = r.value.toDouble());
                          }
                          if (r is PadCleared) setState(() => _waist = null);
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(_error!, style: lora(16, color: Palette.rust)),
            ),
          const SizedBox(height: 24),
          SizedBox(
            height: 60,
            child: FilledButton(
              onPressed: _complete && !_saving ? _finish : null,
              child: Text(_complete ? 'Start' : 'Height, age and sex first'),
            ),
          ),
        ],
      ),
    ),
  );
}
