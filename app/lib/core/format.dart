/// Number formatting shared by the screens and the exports.
library;

/// 1790 -> "1,790"
String thousands(num value) {
  final negative = value < 0;
  final digits = value.abs().round().toString();
  final out = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) out.write(',');
    out.write(digits[i]);
  }
  return negative ? '-$out' : out.toString();
}

/// One decimal place, always: 70.4, 96.0.
String oneDecimal(num value) => value.toStringAsFixed(1);

/// One decimal place without a trailing ".0": 7.5 -> "7.5", 7.0 -> "7".
String trimmedDecimal(num value) {
  final s = value.toStringAsFixed(1);
  return s.endsWith('.0') ? s.substring(0, s.length - 2) : s;
}

/// Minutes after midnight -> "06:30".
String clockTime(int minuteOfDay) {
  final m = minuteOfDay % (24 * 60);
  return '${(m ~/ 60).toString().padLeft(2, '0')}:${(m % 60).toString().padLeft(2, '0')}';
}

/// "06:30" -> 390. Returns null for anything else.
int? parseClockTime(String? text) {
  if (text == null) return null;
  final match = RegExp(r'^(\d{2}):(\d{2})$').firstMatch(text);
  if (match == null) return null;
  final h = int.parse(match.group(1)!);
  final m = int.parse(match.group(2)!);
  if (h > 23 || m > 59) return null;
  return h * 60 + m;
}
