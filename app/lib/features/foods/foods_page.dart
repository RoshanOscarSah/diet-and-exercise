import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app/services.dart';
import '../../core/format.dart';
import '../../core/safe_emit.dart';
import '../../data/database.dart';
import '../../data/repositories/food_repository.dart';
import '../../ui/theme.dart';
import '../../ui/widgets/parts.dart';

sealed class FoodsState {
  const FoodsState();
}

class FoodsLoading extends FoodsState {
  const FoodsLoading();
}

class FoodsReady extends FoodsState {
  const FoodsReady(this.items);

  final List<FoodItem> items;
}

class FoodsFailed extends FoodsState {
  const FoodsFailed(this.message);

  final String message;
}

/// The quick-add chips: add, edit, hide, reorder.
class FoodsCubit extends Cubit<FoodsState> with SafeEmit<FoodsState> {
  FoodsCubit(this._foods) : super(const FoodsLoading());

  final FoodRepository _foods;

  Future<void> load() async {
    try {
      safeEmit(FoodsReady(await _foods.active()));
    } catch (e) {
      safeEmit(FoodsFailed('The chips couldn\'t be loaded: $e'));
    }
  }

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } finally {
      await load();
    }
  }

  Future<void> add(FoodDraft d) => _run(
    () => _foods.add(
      name: d.name,
      shortName: d.shortName,
      proteinG: d.proteinG,
      kcal: d.kcal,
      rating: d.rating,
    ),
  );

  Future<void> edit(String id, FoodDraft d) => _run(
    () => _foods.update(
      id,
      name: d.name,
      shortName: d.shortName,
      proteinG: d.proteinG,
      kcal: d.kcal,
      rating: d.rating,
    ),
  );

  Future<void> archive(String id) => _run(() => _foods.archive(id));

  Future<void> move(int from, int to) async {
    final s = state;
    if (s is! FoodsReady) return;
    final items = [...s.items];
    final item = items.removeAt(from);
    items.insert(to, item);
    safeEmit(FoodsReady(items));
    await _run(() => _foods.reorder([for (final i in items) i.id]));
  }
}

/// A chip as typed into the editor.
class FoodDraft {
  const FoodDraft({
    required this.name,
    required this.shortName,
    required this.proteinG,
    required this.kcal,
    this.rating = FoodRating.green,
  });

  final String name;
  final String shortName;
  final double proteinG;
  final int kcal;
  final FoodRating rating;
}

class FoodsPage extends StatelessWidget {
  const FoodsPage({super.key});

  static Route<void> route() => MaterialPageRoute(
    builder: (context) => BlocProvider(
      create: (_) => FoodsCubit(context.read<Services>().foods)..load(),
      child: const FoodsPage(),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<FoodsCubit>();
    return Scaffold(
      appBar: AppBar(title: const Text('Food chips')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final draft = await _editFood(context, null);
          if (draft != null) await cubit.add(draft);
        },
        icon: const Icon(Icons.add),
        label: const Text('New chip'),
      ),
      body: BlocBuilder<FoodsCubit, FoodsState>(
        builder: (context, state) => switch (state) {
          FoodsLoading() => const SizedBox.shrink(),
          FoodsFailed(:final message) => Padding(
            padding: const EdgeInsets.all(20),
            child: Text(message, style: lora(18, color: Palette.rust)),
          ),
          FoodsReady(:final items) => ReorderableListView.builder(
            padding: const EdgeInsets.only(bottom: 100),
            header: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: Text(
                'Tap a chip to change it. Drag to reorder. The short name is what the coach export uses. '
                'Changing a chip leaves days already logged as they were. '
                'Green fits the plan; red only shows in the check-in when searched for.',
                style: lora(15, italic: true, color: Palette.muted),
              ),
            ),
            itemCount: items.length,
            onReorderItem: cubit.move,
            itemBuilder: (context, i) {
              final item = items[i];
              return ListTile(
                key: ValueKey(item.id),
                minTileHeight: tapSize,
                contentPadding: const EdgeInsets.only(left: 20, right: 8),
                title: Text(
                  item.name,
                  style: lora(18, weight: FontWeight.w600),
                ),
                subtitle: Row(
                  children: [
                    RatingDot(item.rating),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '${item.rating == FoodRating.red ? 'Red' : 'Green'} · '
                        '${trimmedDecimal(item.proteinG)} g protein · ${item.kcal} kcal · "${item.shortName}"',
                        style: lora(14, color: Palette.muted),
                      ),
                    ),
                  ],
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Hide ${item.name}',
                      icon: const Icon(Icons.visibility_off_outlined),
                      onPressed: () async {
                        final ok = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: Text('Hide ${item.name}?'),
                            content: const Text(
                              'It leaves the check-in. Days that used it keep it.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: const Text('Keep'),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(context, true),
                                child: const Text('Hide'),
                              ),
                            ],
                          ),
                        );
                        if (ok == true) await cubit.archive(item.id);
                      },
                    ),
                    ReorderableDragStartListener(
                      index: i,
                      child: const Padding(
                        padding: EdgeInsets.all(12),
                        child: Icon(Icons.drag_handle),
                      ),
                    ),
                  ],
                ),
                onTap: () async {
                  final draft = await _editFood(context, item);
                  if (draft != null) await cubit.edit(item.id, draft);
                },
              );
            },
          ),
        },
      ),
    );
  }
}

Future<FoodDraft?> _editFood(BuildContext context, FoodItem? item) =>
    showModalBottomSheet<FoodDraft>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _FoodEditor(item: item),
    );

class _FoodEditor extends StatefulWidget {
  const _FoodEditor({required this.item});

  final FoodItem? item;

  @override
  State<_FoodEditor> createState() => _FoodEditorState();
}

class _FoodEditorState extends State<_FoodEditor> {
  late final _name = TextEditingController(text: widget.item?.name ?? '');
  late final _short = TextEditingController(text: widget.item?.shortName ?? '');
  late final _protein = TextEditingController(
    text: widget.item == null ? '' : trimmedDecimal(widget.item!.proteinG),
  );
  late final _kcal = TextEditingController(
    text: widget.item?.kcal.toString() ?? '',
  );
  late FoodRating _rating = widget.item?.rating ?? FoodRating.green;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _short.dispose();
    _protein.dispose();
    _kcal.dispose();
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    final short = _short.text.trim().isEmpty
        ? name.toLowerCase()
        : _short.text.trim();
    final protein = double.tryParse(_protein.text.trim());
    final kcal = int.tryParse(_kcal.text.trim());
    final error = name.isEmpty
        ? 'Give it a name.'
        : protein == null || protein < 0 || protein > 300
        ? 'Protein must be a number of grams.'
        : kcal == null || kcal < 0 || kcal > 5000
        ? 'Calories must be a whole number.'
        : null;
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    Navigator.pop(
      context,
      FoodDraft(
        name: name,
        shortName: short,
        proteinG: protein!,
        kcal: kcal!,
        rating: _rating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.item == null ? 'New chip' : 'Change chip',
              style: lora(22, weight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _name,
              onTapOutside: closeKeyboard,
              autofocus: widget.item == null,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Name on the chip'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _short,
              onTapOutside: closeKeyboard,
              decoration: const InputDecoration(
                labelText: 'Short name for the export',
                hintText: 'e.g. scoop',
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _protein,
                    onTapOutside: closeKeyboard,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Protein',
                      suffixText: 'g',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _kcal,
                    onTapOutside: closeKeyboard,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Calories',
                      suffixText: 'kcal',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SegmentedButton<FoodRating>(
              segments: const [
                ButtonSegment(
                  value: FoodRating.green,
                  icon: RatingDot(FoodRating.green),
                  label: Text('Green: on plan'),
                ),
                ButtonSegment(
                  value: FoodRating.red,
                  icon: RatingDot(FoodRating.red),
                  label: Text('Red: off plan'),
                ),
              ],
              selected: {_rating},
              showSelectedIcon: false,
              onSelectionChanged: (s) => setState(() => _rating = s.single),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(_error!, style: lora(15, color: Palette.rust)),
              ),
            const SizedBox(height: 16),
            SizedBox(
              height: tapSize,
              child: FilledButton(onPressed: _save, child: const Text('Save')),
            ),
          ],
        ),
      ),
    ),
  );
}
