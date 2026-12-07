import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:flutter/material.dart';

import '../../data/database.dart';

import 'package:flutter/services.dart';

import '../theme.dart';

/// At least [height] tall, and taller when the text inside needs it, as it
/// does at the largest text sizes. Use it in place of a fixed-height
/// SizedBox around anything with text in it, which would cut the text off.
class MinHeight extends StatelessWidget {
  const MinHeight(this.height, {super.key, required this.child});

  final double height;
  final Widget child;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(minHeight: height),
    child: child,
  );
}

/// A bottom sheet that can grow to the full screen and scrolls when what it
/// holds is taller than that, as it can be at the largest text sizes. A
/// short sheet looks the same as a plain one.
Future<T?> showSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isDismissible = true,
  bool enableDrag = true,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  isDismissible: isDismissible,
  enableDrag: enableDrag,
  builder: (context) => SingleChildScrollView(child: builder(context)),
);

/// A titled block of the check-in, with a hairline above it.
class Section extends StatelessWidget {
  const Section({
    super.key,
    required this.title,
    this.trailing,
    required this.child,
  });

  final String title;
  final Widget? trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 28),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: Text(title.toUpperCase(), style: kicker)),
            ?trailing,
          ],
        ),
        const SizedBox(height: 12),
        child,
      ],
    ),
  );
}

/// A large tappable value: "Weight / 70.4 kg". Empty shows a dash, or a
/// faint [ghost] (the last value) when there is one.
class ValueTile extends StatelessWidget {
  const ValueTile({
    super.key,
    required this.label,
    required this.value,
    required this.unit,
    required this.onTap,
    this.ghost,
    this.footnote,
  });

  final String label;
  final String? value;
  final String unit;
  final String? ghost;
  final String? footnote;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final empty = value == null;
    return Semantics(
      button: true,
      label: '$label, ${value ?? 'not set'} $unit',
      excludeSemantics: true,
      child: Material(
        color: Palette.paperDeep.withValues(alpha: empty ? 0.45 : 0.9),
        borderRadius: BorderRadius.circular(6),
        child: InkWell(
          borderRadius: BorderRadius.circular(6),
          onTap: () {
            HapticFeedback.selectionClick();
            onTap();
          },
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 84),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(label, style: lora(14, color: Palette.muted)),
                  const SizedBox(height: 2),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: value ?? ghost ?? '—',
                          style: lora(
                            26,
                            weight: FontWeight.w600,
                            color: empty ? Palette.muted : Palette.ink,
                          ),
                        ),
                        if (value != null || ghost != null)
                          TextSpan(
                            text: ' $unit',
                            style: lora(15, color: Palette.muted),
                          ),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.fade,
                    softWrap: false,
                  ),
                  if (footnote != null)
                    Text(
                      footnote!,
                      style: lora(13, italic: true, color: Palette.muted),
                      maxLines: 1,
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

/// Yes / No, with neither picked until answered. Tapping the picked one
/// again clears it.
class YesNoRow extends StatelessWidget {
  const YesNoRow({
    super.key,
    required this.question,
    required this.value,
    required this.onChanged,
  });

  final String question;
  final bool? value;
  final ValueChanged<bool?> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        Expanded(child: Text(question, style: lora(18))),
        const SizedBox(width: 8),
        _choice('Yes', true),
        const SizedBox(width: 6),
        _choice('No', false),
      ],
    ),
  );

  Widget _choice(String label, bool option) {
    final selected = value == option;
    return Semantics(
      button: true,
      selected: selected,
      label: '$question $label',
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 72, minHeight: 52),
        child: Material(
          color: selected
              ? Palette.ink
              : Palette.paperDeep.withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(6),
          child: InkWell(
            borderRadius: BorderRadius.circular(6),
            onTap: () {
              HapticFeedback.selectionClick();
              onChanged(selected ? null : option);
            },
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                child: Text(
                  label,
                  style: lora(
                    17,
                    weight: FontWeight.w600,
                    color: selected ? Palette.paper : Palette.ink,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A row of one-tap choices, such as Easy / About right / Hit failure.
class ChoiceRow<T> extends StatelessWidget {
  const ChoiceRow({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.label = '',
  });

  final List<(T, String)> options;
  final T? value;
  final ValueChanged<T?> onChanged;
  final String label;

  // Every choice as tall as the tallest, which large text can wrap onto
  // two lines.
  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, (option, text)) in options.indexed) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: Semantics(
              button: true,
              selected: value == option,
              label: '$label $text',
              excludeSemantics: true,
              child: MinHeight(
                44,
                child: Material(
                  color: value == option ? Palette.rust : Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22),
                    side: BorderSide(
                      color: value == option ? Palette.rust : Palette.rule,
                    ),
                  ),
                  child: InkWell(
                    customBorder: const StadiumBorder(),
                    onTap: () {
                      HapticFeedback.selectionClick();
                      onChanged(value == option ? null : option);
                    },
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        child: Text(
                          text,
                          textAlign: TextAlign.center,
                          style: lora(
                            14.5,
                            weight: FontWeight.w600,
                            color: value == option
                                ? Palette.paper
                                : Palette.ink,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    ),
  );
}

/// A time-of-day wheel in a bottom sheet. Returns minutes after midnight, -1
/// for "Clear", or null when dismissed.
Future<int?> showTimeWheel(
  BuildContext context, {
  required String title,
  required int initialMinute,
}) {
  var picked = initialMinute;
  return showSheet<int>(
    context: context,
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: lora(20, weight: FontWeight.w600)),
            SizedBox(
              height: 200,
              child: CupertinoTheme(
                data: CupertinoThemeData(
                  textTheme: CupertinoTextThemeData(
                    dateTimePickerTextStyle: lora(24, features: tabular),
                  ),
                ),
                child: Localizations.override(
                  context: context,
                  delegates: const [_TwoDigitHours.delegate],
                  child: CupertinoDatePicker(
                    mode: CupertinoDatePickerMode.time,
                    use24hFormat: true,
                    minuteInterval: 5,
                    initialDateTime: DateTime(
                      2000,
                      1,
                      1,
                      initialMinute ~/ 60,
                      (initialMinute % 60) ~/ 5 * 5,
                    ),
                    onDateTimeChanged: (t) => picked = t.hour * 60 + t.minute,
                  ),
                ),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context, -1),
                    child: const Text('Clear'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: FilledButton(
                    onPressed: () => Navigator.pop(context, picked),
                    child: const Text('Done'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

/// The time wheel's hours as "07" rather than "7", to match the "07:30"
/// shown beside each reminder.
class _TwoDigitHours extends DefaultCupertinoLocalizations {
  const _TwoDigitHours();

  static const delegate = _TwoDigitHoursDelegate();

  @override
  String datePickerHour(int hour) => hour.toString().padLeft(2, '0');
}

class _TwoDigitHoursDelegate
    extends LocalizationsDelegate<CupertinoLocalizations> {
  const _TwoDigitHoursDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<CupertinoLocalizations> load(Locale locale) =>
      SynchronousFuture(const _TwoDigitHours());

  @override
  bool shouldReload(_TwoDigitHoursDelegate old) => false;
}

void showNotice(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

/// The rust pill beside an exercise that closes the session, as the website
/// showed it: "Finisher".
class FinisherTag extends StatelessWidget {
  const FinisherTag({super.key});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 1),
    decoration: BoxDecoration(
      border: Border.all(color: Palette.rust),
      borderRadius: BorderRadius.circular(999),
    ),
    child: Text('Finisher', style: lora(14, italic: true, color: Palette.rust)),
  );
}

/// The green or red dot of a food chip's label: green fits the plan, red is
/// food it steers away from.
class RatingDot extends StatelessWidget {
  const RatingDot(this.rating, {super.key, this.size = 10});

  final FoodRating rating;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: rating == FoodRating.green ? Palette.green : Palette.red,
      shape: BoxShape.circle,
      border: Border.all(color: Palette.paper, width: 1),
    ),
  );
}
