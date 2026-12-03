import 'package:flutter/material.dart';

import '../../content/plan.dart';
import '../../core/day.dart';
import '../../data/database.dart';
import '../../logic/day_export.dart';
import '../../ui/theme.dart';

/// The answer about a missed session; null when the sheet was dismissed.
typedef MissedAnswer = ({MissedKind kind, MissedReason reason});

/// Asks once about a scheduled session that has no entry: skipped or
/// forgotten, and why.
Future<MissedAnswer?> askMissedSession(
  BuildContext context,
  Day day,
  Plan plan,
) {
  final session = plan.sessionFor(day);
  final label = session?.shortLabel ?? 'session';
  return showModalBottomSheet<MissedAnswer>(
    context: context,
    isScrollControlled: true,
    isDismissible: false,
    enableDrag: false,
    builder: (context) => _MissedSheet(
      title: '${weekdayLong[day.weekday - 1]}\'s $label has no entry',
      subtitle: longDate(day),
    ),
  );
}

class _MissedSheet extends StatefulWidget {
  const _MissedSheet({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  State<_MissedSheet> createState() => _MissedSheetState();
}

class _MissedSheetState extends State<_MissedSheet> {
  MissedKind? _kind;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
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
                onTap: () =>
                    Navigator.pop(context, (kind: _kind!, reason: reason)),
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
              'Don\'t ask about this day',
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
