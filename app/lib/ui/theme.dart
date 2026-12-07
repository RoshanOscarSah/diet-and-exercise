import 'package:flutter/material.dart';

/// The palette of the website: cream paper, dark ink, rust.
abstract final class Palette {
  static const paper = Color(0xFFF2ECDE);
  static const paperDeep = Color(0xFFE6DCC7);
  static const ink = Color(0xFF2E2820);
  static const rust = Color(0xFFB8532F);
  static const muted = Color(0xFF948A78);
  static const rule = Color(0x402E2820);

  /// Food labels: green fits the plan, red is food it steers away from.
  static const green = Color(0xFF4F7A35);
  static const red = Color(0xFFA8231C);
}

/// Lora at a given size and weight. The bundled font is variable, so the
/// weight is set on its axis as well.
TextStyle lora(
  double size, {
  FontWeight weight = FontWeight.w400,
  Color color = Palette.ink,
  bool italic = false,
  double? height,
  double? letterSpacing,
  List<FontFeature>? features,
}) => TextStyle(
  fontFamily: 'Lora',
  fontSize: size,
  fontWeight: weight,
  fontVariations: [FontVariation.weight(weight.value.toDouble())],
  fontStyle: italic ? FontStyle.italic : FontStyle.normal,
  color: color,
  height: height,
  letterSpacing: letterSpacing,
  fontFeatures: features,
);

/// Small capitals in rust, for section labels: "SESSION".
TextStyle get kicker =>
    lora(13, weight: FontWeight.w600, color: Palette.rust, letterSpacing: 2.2);

/// Figures all one width, for digits that change in place (a timer, the
/// number pad, a counter) or line up in a column (chart axes, the waist
/// bands, reminder times). Lora's tabular set also widens the space, period,
/// colon and comma, so static readouts such as "7.5 h" or "72.4 kg" leave
/// it off: with it they read as "7 . 5  h".
const tabular = [FontFeature.tabularFigures()];

/// Minimum tap size: readable and hittable at arm's length mid-workout.
const tapSize = 56.0;

/// For every text field's `onTapOutside`: a tap anywhere else closes the
/// keyboard. iOS fields don't do this by themselves, and a box of several
/// lines has no Done key, so without it the keyboard can't be closed.
void closeKeyboard([PointerDownEvent? _]) =>
    FocusManager.instance.primaryFocus?.unfocus();

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: const ColorScheme.light(
      primary: Palette.rust,
      onPrimary: Palette.paper,
      secondary: Palette.ink,
      onSecondary: Palette.paper,
      surface: Palette.paper,
      onSurface: Palette.ink,
      surfaceContainerHighest: Palette.paperDeep,
      error: Palette.rust,
      outline: Palette.rule,
    ),
    scaffoldBackgroundColor: Palette.paper,
    fontFamily: 'Lora',
    splashFactory: InkSparkle.splashFactory,
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(
      fontFamily: 'Lora',
      bodyColor: Palette.ink,
      displayColor: Palette.ink,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Palette.paper,
      foregroundColor: Palette.ink,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: lora(22, weight: FontWeight.w600),
    ),
    dividerTheme: const DividerThemeData(
      color: Palette.rule,
      thickness: 1,
      space: 1,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: Palette.ink,
      contentTextStyle: lora(16, color: Palette.paper),
      behavior: SnackBarBehavior.floating,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Palette.paperDeep.withValues(alpha: 0.6),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: Palette.rule),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: Palette.rule),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: Palette.rust, width: 1.5),
      ),
      labelStyle: lora(16, color: Palette.muted),
      hintStyle: lora(16, color: Palette.muted, italic: true),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: Palette.rust,
        foregroundColor: Palette.paper,
        minimumSize: const Size(64, tapSize),
        textStyle: lora(17, weight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: Palette.ink,
        minimumSize: const Size(64, tapSize),
        side: const BorderSide(color: Palette.ink),
        textStyle: lora(17, weight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: Palette.rust,
        minimumSize: const Size(48, 48),
        textStyle: lora(16, weight: FontWeight.w600),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Palette.paper,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleColor: Palette.muted,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Palette.paper,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: lora(22, weight: FontWeight.w600),
      contentTextStyle: lora(17),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ),
  );
}
