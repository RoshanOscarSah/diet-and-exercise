import 'package:flutter/material.dart';

import '../../content/plan.dart';
import '../../core/day.dart';
import '../../data/database.dart';
import '../../logic/day_export.dart';
import '../../ui/theme.dart';

/// The answer about a missed session; null when the sheet was dismissed.
/// [note] is what was done instead, for [MissedKind.replaced].
typedef MissedAnswer = ({MissedKind kind, MissedReason? reason, String? note});

/// Asks about a scheduled session that has no entry: skipped, forgotten, or
/// replaced by something else, and why or what. [changing] is for an answer
/// given before: the sheet can then be cancelled without changing anything.
Future<MissedAnswer?> askMissedSession(
  BuildContext context,
  Day day, {
  required Plan? plan,
  SessionDef? session,
  bool changing = false,
}) {
  session ??= plan?.sessionFor(day);
  final label = session?.shortLabel ?? 'session';
  final weekday = weekdayLong[day.weekday - 1];
  return showModalBottomSheet<MissedAnswer>(
    context: context,
    isScrollControlled: true,
    isDismissible: changing,
    enableDrag: changing,
    builder: (context) => _MissedSheet(
      title: changing
          ? 'What happened to $weekday\'s $label?'
          : '$weekday\'s $label has no entry',
      subtitle: longDate(day),
      changing: changing,
    ),
  );
}

class _MissedSheet extends StatefulWidget {
  const _MissedSheet({
    required this.title,
    required this.subtitle,
    required this.changing,
  });

  final String title;
  final String subtitle;
  final bool changing;

  @override
  State<_MissedSheet> createState() => _MissedSheetState();
}

class _MissedSheetState extends State<_MissedSheet> {
  MissedKind? _kind;
  final _instead = TextEditingController();

  @override
  void dispose() {
    _instead.dispose();
    super.dispose();
  }

  void _saveInstead() {
    final note = _instead.text.trim();
    if (note.isEmpty) return;
    Navigator.pop(context, (
      kind: MissedKind.replaced,
      reason: null,
      note: note,
    ));
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        4,
        20,
        12 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.subtitle.toUpperCase(), style: kicker),
          const SizedBox(height: 4),
          Text(widget.title, style: lora(24, weight: FontWeight.w600)),
          const SizedBox(height: 18),
          if (_kind == null) ...[
            _Option(
              label: 'Skipped it',
              onTap: () => setState(() => _kind = MissedKind.skipped),
            ),
            _Option(
              label: 'Did it, forgot to log',
              onTap: () => setState(() => _kind = MissedKind.forgotten),
            ),
            _Option(
              label: 'Did something else',
              onTap: () => setState(() => _kind = MissedKind.replaced),
            ),
          ] else if (_kind == MissedKind.replaced) ...[
            Text(
              'What did you do instead?',
              style: lora(18, color: Palette.muted),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _instead,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _saveInstead(),
              onChanged: (_) => setState(() {}),
              onTapOutside: closeKeyboard,
              style: lora(18),
              decoration: const InputDecoration(hintText: 'e.g. 5-hour hike'),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: tapSize,
              child: FilledButton(
                onPressed: _instead.text.trim().isEmpty ? null : _saveInstead,
                child: const Text('Save'),
              ),
            ),
            TextButton(
              onPressed: () => setState(() => _kind = null),
              child: const Text('Back'),
            ),
          ] else ...[
            Text(
              _kind == MissedKind.skipped
                  ? 'Why was it skipped?'
                  : 'Why wasn\'t it logged?',
              style: lora(18, color: Palette.muted),
            ),
            const SizedBox(height: 8),
            for (final reason in MissedReason.values)
              _Option(
                label: _capitalise(missedReasonWord(reason)),
                onTap: () => Navigator.pop(context, (
                  kind: _kind!,
                  reason: reason,
                  note: null,
                )),
              ),
            TextButton(
              onPressed: () => setState(() => _kind = null),
              child: const Text('Back'),
            ),
          ],
          const SizedBox(height: 4),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              widget.changing ? 'Cancel' : 'Don\'t ask about this day',
              style: lora(16, color: Palette.muted),
            ),
          ),
        ],
      ),
    ),
  );
}

String _capitalise(String s) =>
    s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';

class _Option extends StatelessWidget {
  const _Option({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: SizedBox(
      height: tapSize,
      child: OutlinedButton(onPressed: onTap, child: Text(label)),
    ),
  );
}

/// The 14-day export reminder. True means "export now".
Future<bool> askExportReminder(BuildContext context) async {
  final answer = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (context) => AlertDialog(
      title: const Text('Time to export'),
      content: const Text(
        'It has been two weeks since the last export. Automatic backups stay on this phone\'s iCloud; '
        'an export is a copy you keep yourself.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Remind me tomorrow'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Export now'),
        ),
      ],
    ),
  );
  return answer ?? false;
}

/// The monthly progress-photo prompt. True means "take them now".
Future<bool> askProgressPhotos(
  BuildContext context, {
  required bool first,
}) async {
  final answer = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (context) => AlertDialog(
      title: Text(first ? 'Progress photos' : 'Monthly photos are due'),
      content: Text(
        first
            ? 'Take a front, side and back photo now, to compare against each month. They stay on this phone.'
            : 'It has been a month since the last photos. Same place, same light, first thing in the morning.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Remind me tomorrow'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Take them now'),
        ),
      ],
    ),
  );
  return answer ?? false;
}
