import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/format.dart';
import '../../data/database.dart';
import '../../logic/body.dart';
import '../../logic/food_line.dart';
import '../../logic/food_search.dart';
import '../../logic/rules.dart';
import '../../ui/theme.dart';
import '../../ui/widgets/number_pad.dart';
import '../../ui/widgets/parts.dart';
import '../foods/foods_page.dart';
import 'checkin_cubit.dart';
import 'home_page.dart';

// ── Body ───────────────────────────────────────────────────

class BodySection extends StatelessWidget {
  const BodySection({super.key, required this.view});

  final CheckInView view;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CheckInCubit>();
    final log = view.log;
    return Section(
      title: 'Body',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: ValueTile(
                    label: 'Morning weight',
                    value: log?.weight == null
                        ? null
                        : oneDecimal(log!.weight!),
                    footnote: log?.weightFromHealth == true
                        ? 'from Health'
                        : null,
                    ghost: view.snapshot.latestWeightKg == null
                        ? null
                        : oneDecimal(view.snapshot.latestWeightKg!),
                    unit: 'kg',
                    onTap: () async {
                      final r = await showNumberPad(
                        context,
                        title: 'Morning weight',
                        unit: 'kg',
                        decimal: true,
                        initial: log?.weight ?? view.snapshot.latestWeightKg,
                      );
                      if (r is PadValue) {
                        await cubit.setWeight(r.value.toDouble());
                      }
                      if (r is PadCleared) await cubit.setWeight(null);
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ValueTile(
                    label: 'Waist, weekly',
                    value: log?.waistCm == null
                        ? null
                        : oneDecimal(log!.waistCm!),
                    ghost: view.latestWaistCm == null
                        ? null
                        : oneDecimal(view.latestWaistCm!),
                    unit: 'cm',
                    onTap: () async {
                      final r = await showNumberPad(
                        context,
                        title: 'Waist at the navel',
                        unit: 'cm',
                        decimal: true,
                        initial: log?.waistCm ?? view.latestWaistCm,
                      );
                      if (r is PadValue) {
                        await cubit.setWaist(r.value.toDouble());
                      }
                      if (r is PadCleared) await cubit.setWaist(null);
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ValueTile(
                    label: 'Watch Move',
                    value: log?.move == null ? null : thousands(log!.move!),
                    footnote: log?.moveFromHealth == true
                        ? 'from Health'
                        : null,
                    unit: 'kcal',
                    onTap: () async {
                      final r = await showNumberPad(
                        context,
                        title: 'Move calories',
                        hint: log?.moveFromHealth == true
                            ? 'Health says ${thousands(log!.healthMoveKcal!)}. Type a number to use yours instead; clear it to go back to Health.'
                            : 'The red ring\'s number in Fitness, for the whole day.',
                        unit: 'kcal',
                        maxLength: 4,
                        initial: log?.move,
                      );
                      if (r is PadValue) await cubit.setMove(r.value.round());
                      if (r is PadCleared) await cubit.setMove(null);
                    },
                  ),
                ),
              ],
            ),
          ),
          if (log?.healthSteps != null || log?.healthExerciseMinutes != null)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                '${[if (log?.healthSteps != null) '${thousands(log!.healthSteps!)} steps', if (log?.healthExerciseMinutes != null) '${log!.healthExerciseMinutes} min exercise'].join(' · ')}, from Apple Health',
                style: lora(15, italic: true, color: Palette.muted),
              ),
            ),
          if (view.latestWaistCm != null) _WaistRatio(view: view),
        ],
      ),
    );
  }
}

/// Waist ÷ height against the bands: this is the number that tracks the goal.
class _WaistRatio extends StatelessWidget {
  const _WaistRatio({required this.view});

  final CheckInView view;

  @override
  Widget build(BuildContext context) {
    final height = view.profile.heightCm;
    final waist = view.latestWaistCm!;
    final ratio = waistToHeight(waist, height);
    final standing = waistStanding(ratio, view.targets.waistToHeightBands);
    final next = standing.next;
    final bands = view.targets.waistToHeightBands;
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: 'Waist ÷ height  ',
                  style: lora(16, color: Palette.muted),
                ),
                TextSpan(
                  text: whtrText(ratio),
                  style: lora(26, weight: FontWeight.w600, features: tabular),
                ),
                if (view.log?.waistCm == null)
                  TextSpan(
                    text: '  last measured ${oneDecimal(waist)} cm',
                    style: lora(14, italic: true, color: Palette.muted),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          for (final band in bands)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  SizedBox(
                    width: 22,
                    child: Text(
                      ratio <= band.ratio ? '✓' : '',
                      style: lora(16, color: Palette.ink),
                    ),
                  ),
                  SizedBox(
                    width: 52,
                    child: Text(
                      band.ratio.toStringAsFixed(2),
                      style: lora(16, features: tabular),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      '${band.label} · ${waistCmText(waistForRatio(band.ratio, height))}',
                      style: lora(
                        16,
                        color: band == next ? Palette.rust : Palette.ink,
                        weight: band == next
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (next != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                '${trimmedDecimal(waist - waistForRatio(next.ratio, height))} cm to the ${next.label}.',
                style: lora(15, italic: true, color: Palette.muted),
              ),
            ),
        ],
      ),
    );
  }
}

// ── Sleep ──────────────────────────────────────────────────

class SleepSection extends StatelessWidget {
  const SleepSection({super.key, required this.view});

  final CheckInView view;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CheckInCubit>();
    final fromHealth = view.log?.sleepFromHealth == true;
    final bed = fromHealth ? view.log!.healthBedMinute : view.log?.bedMinute;
    final wake = fromHealth ? view.log!.healthWakeMinute : view.log?.wakeMinute;
    final hours = view.snapshot.sleepHoursValue;
    final previous = view.previousNight;
    return Section(
      title: 'Sleep',
      trailing: hours == null
          ? null
          : Text(
              '${trimmedDecimal(hours)} h',
              style: lora(20, weight: FontWeight.w600, features: tabular),
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: ValueTile(
                  label: 'Bed, last night',
                  value: bed == null ? null : clockTime(bed),
                  footnote: fromHealth ? 'from Health' : null,
                  ghost: previous == null ? null : clockTime(previous.$1),
                  unit: '',
                  onTap: () async {
                    final m = await showTimeWheel(
                      context,
                      title: 'Went to bed',
                      initialMinute: bed ?? previous?.$1 ?? 23 * 60,
                    );
                    if (m == null) return;
                    // Changing one Health time keeps the other, typed.
                    if (fromHealth && m >= 0) {
                      await cubit.setSleep(m, wake!);
                    } else {
                      await cubit.setBed(m < 0 ? null : m);
                    }
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ValueTile(
                  label: 'Woke up',
                  value: wake == null ? null : clockTime(wake),
                  footnote: fromHealth ? 'from Health' : null,
                  ghost: previous == null ? null : clockTime(previous.$2),
                  unit: '',
                  onTap: () async {
                    final m = await showTimeWheel(
                      context,
                      title: 'Woke up',
                      initialMinute: wake ?? previous?.$2 ?? 6 * 60 + 30,
                    );
                    if (m == null) return;
                    if (fromHealth && m >= 0) {
                      await cubit.setSleep(bed!, m);
                    } else {
                      await cubit.setWake(m < 0 ? null : m);
                    }
                  },
                ),
              ),
            ],
          ),
          if (bed == null && wake == null && previous != null)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () => cubit.setSleep(previous.$1, previous.$2),
                child: Text(
                  'Same as the night before (${clockTime(previous.$1)}–${clockTime(previous.$2)})',
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ── Food ───────────────────────────────────────────────────

/// The food chips under a search box. The same box takes food that isn't a
/// chip: typed or dictated, then added with its protein and calories.
class FoodSection extends StatefulWidget {
  const FoodSection({super.key, required this.view});

  final CheckInView view;

  @override
  State<FoodSection> createState() => _FoodSectionState();
}

class _FoodSectionState extends State<FoodSection> {
  /// Without a search, a long list shows this many chips (and any eaten
  /// today) until "Show more", so the rest of the day isn't pushed far down.
  static const _firstChips = 12;

  final _query = TextEditingController();
  final _fold = GlobalKey();
  bool _busy = false;
  bool _allChips = false;

  /// "Show fewer" takes away the chips above it, so it scrolls back to
  /// itself instead of leaving the page further down.
  void _toggleChips() {
    setState(() => _allChips = !_allChips);
    if (_allChips) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final at = _fold.currentContext;
      if (at != null && at.mounted) {
        unawaited(
          Scrollable.ensureVisible(
            at,
            alignment: 0.5,
            duration: const Duration(milliseconds: 200),
          ),
        );
      }
    });
  }

  CheckInView get view => widget.view;

  @override
  void didUpdateWidget(FoodSection old) {
    super.didUpdateWidget(old);
    if (old.view.day != view.day) _query.clear();
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  /// A chip found by searching clears the search, so the next food starts
  /// from the green chips again.
  Future<void> _tapChip(FoodItem item) async {
    final cubit = context.read<CheckInCubit>();
    if (_query.text.trim().isNotEmpty) {
      FocusScope.of(context).unfocus();
      setState(_query.clear);
    }
    await cubit.addFood(item);
  }

  Future<void> _addTyped() async {
    final name = typedFoodName(_query.text);
    if (name.isEmpty || _busy) return;
    final cubit = context.read<CheckInCubit>();
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    try {
      final numbers = await askFoodNumbers(context, name);
      await cubit.addTypedFood(
        name,
        proteinG: numbers.proteinG,
        kcal: numbers.kcal,
      );
      _query.clear();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _editNumbers(FoodEntry e) async {
    final cubit = context.read<CheckInCubit>();
    final numbers = await askFoodNumbers(
      context,
      e.name,
      proteinG: e.proteinG,
      kcal: e.kcal,
    );
    await cubit.setFoodNumbers(e.id, numbers.proteinG, numbers.kcal);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CheckInCubit>();
    final counts = <String, int>{};
    for (final e in view.snapshot.food) {
      final id = e.foodItemId;
      if (id != null) counts[id] = (counts[id] ?? 0) + 1;
    }
    final ratings = {for (final f in view.foods) f.id: f.rating};
    final query = _query.text.trim();
    final found = chipsFor(query, view.foods);
    // Folding hides at least a few chips, or it isn't worth a button.
    final foldable = query.isEmpty && found.length > _firstChips + 3;
    final shown = foldable && !_allChips
        ? [
            for (final (i, c) in found.indexed)
              if (i < _firstChips || counts.containsKey(c.id)) c,
          ]
        : found;
    final hasRed = view.foods.any((f) => f.rating == FoodRating.red);
    final note = lora(15, italic: true, color: Palette.muted);
    return Section(
      title: 'Food',
      trailing: TextButton(
        onPressed: () =>
            Navigator.of(context)
                .push(FoodsPage.route())
                .then((_) => cubit.load()),
        child: const Text('Edit chips'),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TextField(
                  controller: _query,
                  minLines: 1,
                  maxLines: 3,
                  textInputAction: TextInputAction.done,
                  textCapitalization: TextCapitalization.sentences,
                  onChanged: (_) => setState(() {}),
                  onTapOutside: closeKeyboard,
                  // Done with nothing matching adds it as typed food.
                  onSubmitted: (_) {
                    if (found.isEmpty) _addTyped();
                  },
                  // Scrolls the box up far enough that the chips it finds
                  // show above the keyboard, not behind it.
                  scrollPadding: const EdgeInsets.fromLTRB(20, 20, 20, 320),
                  style: lora(18),
                  decoration: InputDecoration(
                    hintText: 'Search or type food',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: query.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Clear the search',
                            icon: const Icon(Icons.close),
                            onPressed: () => setState(_query.clear),
                          ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                height: tapSize,
                child: FilledButton(
                  onPressed: _busy || typedFoodName(query).isEmpty
                      ? null
                      : _addTyped,
                  child: const Text('Add'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (shown.isNotEmpty)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final item in shown)
                  _FoodChip(
                    item: item,
                    count: counts[item.id] ?? 0,
                    onTap: () => _tapChip(item),
                  ),
              ],
            ),
          if (foldable && (_allChips || shown.length < found.length))
            Align(
              key: _fold,
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: _toggleChips,
                child: Text(
                  _allChips
                      ? 'Show fewer'
                      : 'Show ${found.length - shown.length} more',
                ),
              ),
            ),
          if (query.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              found.isEmpty
                  ? 'No chip matches. Add saves it as typed food.'
                  : 'Not here? Add saves it as typed food.',
              style: note,
            ),
          ] else if (hasRed) ...[
            const SizedBox(height: 8),
            Text('Red food shows when you search for it.', style: note),
          ],
          if (view.snapshot.food.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text('Eaten', style: lora(15, color: Palette.muted)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final e in view.snapshot.food)
                  _EatenChip(
                    entry: e,
                    rating: ratings[e.foodItemId],
                    onEdit: e.foodItemId != null ? null : () => _editNumbers(e),
                    onRemove: () {
                      HapticFeedback.selectionClick();
                      cubit.removeFood(e.id);
                    },
                  ),
              ],
            ),
          ],
          if (view.snapshot.foodWithoutNumbers.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Tap food marked "no numbers" to add its protein and calories. '
              'Until then the day\'s totals are incomplete.',
              style: lora(15, italic: true, color: Palette.rust),
            ),
          ],
        ],
      ),
    );
  }
}

/// Asks for the protein, then the calories, of typed food. An empty pad
/// means "don't know": that number stays unknown and the day incomplete.
/// Dismissing a pad keeps what was there before.
Future<({double? proteinG, int? kcal})> askFoodNumbers(
  BuildContext context,
  String name, {
  double? proteinG,
  int? kcal,
}) async {
  const hint = 'Your best guess is fine. Leave it empty if you don\'t know.';
  final protein = await showNumberPad(
    context,
    title: 'Protein in $name',
    initial: proteinG,
    unit: 'g',
    maxLength: 4,
    hint: hint,
  );
  final p = switch (protein) {
    PadValue(:final value) => value.toDouble(),
    PadCleared() => null,
    null => proteinG,
  };
  if (!context.mounted) return (proteinG: p, kcal: kcal);
  final calories = await showNumberPad(
    context,
    title: 'Calories in $name',
    initial: kcal,
    unit: 'kcal',
    maxLength: 5,
    hint: hint,
  );
  final k = switch (calories) {
    PadValue(:final value) => value.round(),
    PadCleared() => null,
    null => kcal,
  };
  return (proteinG: p, kcal: k);
}

/// One food in the Eaten list. Typed food shows its numbers, or "no numbers"
/// in rust, and a tap edits them.
class _EatenChip extends StatelessWidget {
  const _EatenChip({
    required this.entry,
    required this.rating,
    required this.onEdit,
    required this.onRemove,
  });

  final FoodEntry entry;

  /// The label of the chip it came from; null for typed food.
  final FoodRating? rating;
  final VoidCallback? onEdit;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final p = entry.proteinG;
    final k = entry.kcal;
    final known = p != null && k != null;
    final typed = entry.foodItemId == null;
    final numbers = !known
        ? 'no numbers'
        : typed
        ? '${trimmedDecimal(p)} g · ${thousands(k)} kcal'
        : '${trimmedDecimal(p)} g';
    final red = rating == FoodRating.red;
    return InputChip(
      avatar: rating == null ? null : RatingDot(rating!),
      label: Text(
        '${entry.name} · $numbers',
        style: lora(15, color: known ? Palette.ink : Palette.rust),
      ),
      tooltip: onEdit == null
          ? (red ? 'Red food: off the plan' : null)
          : 'Protein and calories in ${entry.name}',
      onPressed: onEdit,
      backgroundColor: Palette.paperDeep,
      side: !known
          ? const BorderSide(color: Palette.rust, width: 1.2)
          : red
          ? const BorderSide(color: Palette.red, width: 1.2)
          : BorderSide.none,
      deleteIcon: const Icon(Icons.close, size: 18),
      deleteButtonTooltipMessage: 'Remove ${entry.name}',
      onDeleted: onRemove,
    );
  }
}

class _FoodChip extends StatelessWidget {
  const _FoodChip({
    required this.item,
    required this.count,
    required this.onTap,
  });

  final FoodItem item;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final picked = count > 0;
    final red = item.rating == FoodRating.red;
    return Semantics(
      button: true,
      label:
          'Add ${item.name}, ${red ? 'red, off the plan' : 'green'}, ${trimmedDecimal(item.proteinG)} grams protein, ${item.kcal} calories${picked ? ', added $count' : ''}',
      excludeSemantics: true,
      child: Material(
        color: picked ? Palette.ink : Palette.paperDeep.withValues(alpha: 0.8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
          side: red
              ? const BorderSide(color: Palette.red, width: 1.4)
              : BorderSide.none,
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(6),
          onTap: () {
            HapticFeedback.lightImpact();
            onTap();
          },
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: tapSize, minWidth: 96),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    picked ? '${item.name}  ×$count' : item.name,
                    style: lora(
                      16,
                      weight: FontWeight.w600,
                      color: picked ? Palette.paper : Palette.ink,
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      RatingDot(item.rating),
                      const SizedBox(width: 6),
                      Text(
                        '${trimmedDecimal(item.proteinG)} g · ${item.kcal} kcal',
                        style: lora(
                          13,
                          color: picked ? Palette.paperDeep : Palette.muted,
                          features: tabular,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Adherence ──────────────────────────────────────────────

class AdherenceSection extends StatelessWidget {
  const AdherenceSection({super.key, required this.view});

  final CheckInView view;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CheckInCubit>();
    return Section(
      title: 'Diet',
      child: Column(
        children: [
          YesNoRow(
            question: 'Half rice at every khana?',
            value: view.log?.halfRice,
            onChanged: cubit.setHalfRice,
          ),
          YesNoRow(
            question: 'Anything deep-fried?',
            value: view.log?.fried,
            onChanged: cubit.setFried,
          ),
          YesNoRow(
            question: 'Ate out or drank alcohol?',
            value: view.log?.ateOut,
            onChanged: cubit.setAteOut,
          ),
        ],
      ),
    );
  }
}

// ── Note ───────────────────────────────────────────────────

class NoteSection extends StatelessWidget {
  const NoteSection({super.key, required this.view});

  final CheckInView view;

  @override
  Widget build(BuildContext context) => Section(
    title: 'Note',
    child: _AutosaveField(
      key: ValueKey('note-${view.day.key}'),
      initial: view.log?.note ?? '',
      hint: 'How it went, anything the coach should know.',
      onSave: context.read<CheckInCubit>().setNote,
    ),
  );
}

/// A text box that saves itself shortly after typing stops, and when it
/// loses focus.
class _AutosaveField extends StatefulWidget {
  const _AutosaveField({
    super.key,
    required this.initial,
    required this.hint,
    required this.onSave,
  });

  final String initial;
  final String hint;
  final Future<void> Function(String) onSave;

  @override
  State<_AutosaveField> createState() => _AutosaveFieldState();
}

class _AutosaveFieldState extends State<_AutosaveField> {
  late final _controller = TextEditingController(text: widget.initial);
  final _focus = FocusNode();
  Timer? _timer;
  late String _saved = widget.initial;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (!_focus.hasFocus) _flush();
    });
  }

  void _changed(String _) {
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 900), _flush);
  }

  void _flush() {
    _timer?.cancel();
    final text = _controller.text;
    if (text == _saved) return;
    _saved = text;
    unawaited(widget.onSave(text));
  }

  @override
  void dispose() {
    _flush();
    _timer?.cancel();
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: _controller,
    focusNode: _focus,
    onChanged: _changed,
    onTapOutside: closeKeyboard,
    minLines: 2,
    maxLines: 6,
    textCapitalization: TextCapitalization.sentences,
    style: lora(18),
    decoration: InputDecoration(hintText: widget.hint),
  );
}

// ── Rules ──────────────────────────────────────────────────

class RulesSection extends StatelessWidget {
  const RulesSection({super.key, required this.view});

  final CheckInView view;

  @override
  Widget build(BuildContext context) => Section(
    title: 'Rules',
    child: Column(
      children: [
        for (final r in view.rules)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 7),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 30,
                  child: Text(
                    switch (r.status) {
                      RuleStatus.pass => '✓',
                      RuleStatus.fail => '✗',
                      RuleStatus.replaced => '↺',
                      RuleStatus.noData ||
                      RuleStatus.incomplete ||
                      RuleStatus.pending => '–',
                    },
                    style: lora(
                      20,
                      weight: FontWeight.w700,
                      color: switch (r.status) {
                        RuleStatus.pass || RuleStatus.replaced => Palette.ink,
                        RuleStatus.fail => Palette.rust,
                        _ => Palette.muted,
                      },
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(r.label, style: lora(17)),
                      Text(
                        r.detail,
                        style: lora(
                          15,
                          italic: true,
                          color:
                              r.status == RuleStatus.fail ||
                                  r.status == RuleStatus.incomplete
                              ? Palette.rust
                              : Palette.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        if (view.deficit != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'Deficit = resting energy (Mifflin–St Jeor, latest weight) + Move × '
              '${(view.profile.activeEnergyFactor ?? view.targets.activeEnergyFactor).toStringAsFixed(2)} − eaten. '
              'The Watch overstates Move by 20–40 %, so only part of it counts.',
              style: lora(13.5, italic: true, color: Palette.muted),
            ),
          ),
      ],
    ),
  );
}

// ── Export ─────────────────────────────────────────────────

class ExportSection extends StatelessWidget {
  const ExportSection({super.key, required this.view});

  final CheckInView view;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CheckInCubit>();
    return Section(
      title: 'For the coach',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilledButton(
            onPressed: () => copyText(context, cubit.dayText(), 'this day'),
            child: const Text('Copy this day'),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () =>
                copyText(context, cubit.weekText(), 'the last 7 days'),
            child: const Text('Copy the last 7 days'),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => copyText(
              context,
              cubit.weeklyReviewText(),
              'the weekly review',
            ),
            child: const Text('Copy the weekly review'),
          ),
        ],
      ),
    );
  }
}
