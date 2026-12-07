import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme.dart';
import 'parts.dart';

/// What the number pad returned.
sealed class PadResult {
  const PadResult();
}

class PadValue extends PadResult {
  const PadValue(this.value);
  final num value;
}

class PadCleared extends PadResult {
  const PadCleared();
}

/// A large on-screen keypad in a bottom sheet: one thumb, arm's length.
/// Returns null when dismissed.
Future<PadResult?> showNumberPad(
  BuildContext context, {
  required String title,
  num? initial,
  String unit = '',
  bool decimal = false,
  int maxLength = 5,
  String? hint,
}) => showSheet<PadResult>(
  context: context,
  builder: (_) => _NumberPad(
    title: title,
    initial: initial,
    unit: unit,
    decimal: decimal,
    maxLength: maxLength,
    hint: hint,
  ),
);

class _NumberPad extends StatefulWidget {
  const _NumberPad({
    required this.title,
    required this.initial,
    required this.unit,
    required this.decimal,
    required this.maxLength,
    required this.hint,
  });

  final String title;
  final num? initial;
  final String unit;
  final bool decimal;
  final int maxLength;
  final String? hint;

  @override
  State<_NumberPad> createState() => _NumberPadState();
}

class _NumberPadState extends State<_NumberPad> {
  late String _text = _initialText();

  String _initialText() {
    final v = widget.initial;
    if (v == null) return '';
    return widget.decimal ? v.toStringAsFixed(1) : v.round().toString();
  }

  bool _fresh = true; // the first key replaces the starting value

  void _key(String k) {
    HapticFeedback.selectionClick();
    setState(() {
      var t = _fresh ? '' : _text;
      _fresh = false;
      if (k == '.') {
        if (!widget.decimal || t.contains('.')) return;
        t = t.isEmpty ? '0.' : '$t.';
      } else {
        if (t.contains('.') && t.split('.').last.isNotEmpty) {
          return; // one decimal
        }
        if (t.replaceAll('.', '').length >= widget.maxLength) return;
        t = t == '0' ? k : '$t$k';
      }
      _text = t;
    });
  }

  void _back() {
    HapticFeedback.selectionClick();
    setState(() {
      _fresh = false;
      if (_text.isNotEmpty) _text = _text.substring(0, _text.length - 1);
    });
  }

  void _done() {
    final value = num.tryParse(_text);
    Navigator.of(context)
        .pop(value == null ? const PadCleared() : PadValue(value));
  }

  @override
  Widget build(BuildContext context) {
    final keys = [
      '1',
      '2',
      '3',
      '4',
      '5',
      '6',
      '7',
      '8',
      '9',
      widget.decimal ? '.' : '',
      '0',
      '⌫',
    ];
    Widget key(String k, double height) => k.isEmpty
        ? const SizedBox.shrink()
        : _Key(
            label: k,
            semantics: k == '⌫' ? 'Delete' : k,
            height: height,
            onTap: k == '⌫' ? _back : () => _key(k),
          );
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.title, style: lora(20, weight: FontWeight.w600)),
            if (widget.hint != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  widget.hint!,
                  style: lora(15, italic: true, color: Palette.muted),
                ),
              ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: Palette.paperDeep,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Expanded(
                    child: Text(
                      _text.isEmpty ? '—' : _text,
                      style: lora(
                        44,
                        weight: FontWeight.w600,
                        color: _fresh && _text.isNotEmpty
                            ? Palette.muted
                            : Palette.ink,
                        features: tabular,
                      ),
                    ),
                  ),
                  Text(widget.unit, style: lora(20, color: Palette.muted)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, box) {
                // The keys are as tall as they are at 2.1 wide to 1 high,
                // and taller when large text needs it.
                final keyHeight = (box.maxWidth - 16) / 3 / 2.1;
                return Column(
                  children: [
                    for (var row = 0; row < 4; row++) ...[
                      if (row > 0) const SizedBox(height: 8),
                      Row(
                        children: [
                          for (var col = 0; col < 3; col++) ...[
                            if (col > 0) const SizedBox(width: 8),
                            Expanded(
                              child: key(keys[row * 3 + col], keyHeight),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ],
                );
              },
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () =>
                        Navigator.of(context).pop(const PadCleared()),
                    child: const Text('Clear'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: FilledButton(
                    onPressed: _done,
                    child: const Text('Done'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Key extends StatelessWidget {
  const _Key({
    required this.label,
    required this.semantics,
    required this.height,
    required this.onTap,
  });

  final String label;
  final String semantics;
  final double height;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: semantics,
    excludeSemantics: true,
    child: MinHeight(
      height,
      child: Material(
        color: Palette.paperDeep,
        borderRadius: BorderRadius.circular(6),
        child: InkWell(
          borderRadius: BorderRadius.circular(6),
          onTap: onTap,
          child: Center(
            child: Text(label, style: lora(28, weight: FontWeight.w500)),
          ),
        ),
      ),
    ),
  );
}
