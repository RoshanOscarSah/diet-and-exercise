import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/day.dart';
import '../../logic/progress.dart';
import '../theme.dart';

/// A labelled horizontal line on a chart: "0.50 health threshold".
class ChartGuide {
  const ChartGuide(this.value, this.label);

  final double value;
  final String label;
}

/// A plain line chart in ink on paper: one series, dates along the bottom,
/// the range up the side, and optional guide lines. A day with no point
/// breaks the line.
class LineChart extends StatelessWidget {
  const LineChart({
    super.key,
    required this.points,
    required this.unit,
    this.guides = const [],
    this.height = 200,
    this.decimals = 1,
  });

  final List<ChartPoint> points;
  final String unit;
  final List<ChartGuide> guides;
  final double height;
  final int decimals;

  @override
  Widget build(BuildContext context) {
    final first = points.first.day;
    final last = points.last.day;
    return Semantics(
      label:
          'Chart from ${shortDate(first)} to ${shortDate(last)}, '
          'latest ${points.last.value.toStringAsFixed(decimals)} $unit',
      excludeSemantics: true,
      child: SizedBox(
        height: height,
        child: CustomPaint(
          size: Size.infinite,
          painter: _LinePainter(
            points: points,
            guides: guides,
            unit: unit,
            decimals: decimals,
          ),
        ),
      ),
    );
  }
}

class _LinePainter extends CustomPainter {
  _LinePainter({
    required this.points,
    required this.guides,
    required this.unit,
    required this.decimals,
  });

  final List<ChartPoint> points;
  final List<ChartGuide> guides;
  final String unit;
  final int decimals;

  static const _left = 48.0;
  static const _bottom = 26.0;
  static const _top = 8.0;

  TextPainter _text(String s, TextStyle style) => TextPainter(
    text: TextSpan(text: s, style: style),
    textDirection: TextDirection.ltr,
  )..layout();

  @override
  void paint(Canvas canvas, Size size) {
    final first = points.first.day;
    final last = points.last.day;
    final spanDays = math.max(1, first.daysUntil(last));

    var lo = points.map((p) => p.value).reduce(math.min);
    var hi = points.map((p) => p.value).reduce(math.max);
    // Show guides close to the data, so the gap to the next band is visible.
    for (final g in guides) {
      if (g.value >= lo - (hi - lo) - 2 && g.value <= hi + (hi - lo) + 2) {
        lo = math.min(lo, g.value);
        hi = math.max(hi, g.value);
      }
    }
    final pad = math.max((hi - lo) * 0.12, 0.3);
    lo -= pad;
    hi += pad;

    final plot = Rect.fromLTRB(
      _left,
      _top,
      size.width - 4,
      size.height - _bottom,
    );
    Offset at(Day d, double v) => Offset(
      plot.left + plot.width * first.daysUntil(d) / spanDays,
      plot.bottom - plot.height * (v - lo) / (hi - lo),
    );

    final rule = Paint()
      ..color = Palette.rule
      ..strokeWidth = 1;
    canvas
      ..drawLine(plot.bottomLeft, plot.bottomRight, rule)
      ..drawLine(plot.topLeft, plot.bottomLeft, rule);

    final small = lora(11, color: Palette.muted, features: tabular);
    for (final v in [hi - pad, lo + pad]) {
      final y = plot.bottom - plot.height * (v - lo) / (hi - lo);
      final t = _text(v.toStringAsFixed(decimals), small);
      t.paint(canvas, Offset(_left - t.width - 6, y - t.height / 2));
      canvas.drawLine(Offset(plot.left - 3, y), Offset(plot.left, y), rule);
    }

    final dash = Paint()
      ..color = Palette.rust.withValues(alpha: 0.7)
      ..strokeWidth = 1;
    for (final g in guides) {
      if (g.value < lo || g.value > hi) continue;
      final y = plot.bottom - plot.height * (g.value - lo) / (hi - lo);
      for (var x = plot.left; x < plot.right; x += 8) {
        canvas.drawLine(
          Offset(x, y),
          Offset(math.min(x + 4, plot.right), y),
          dash,
        );
      }
      final t = _text(g.label, lora(11, color: Palette.rust, italic: true));
      t.paint(canvas, Offset(plot.right - t.width, y - t.height - 1));
    }

    final d1 = _text(shortDate(first), small);
    d1.paint(canvas, Offset(plot.left, plot.bottom + 6));
    if (last != first) {
      final d2 = _text(shortDate(last), small);
      d2.paint(canvas, Offset(plot.right - d2.width, plot.bottom + 6));
    }

    final line = Paint()
      ..color = Palette.ink
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    final path = Path();
    Day? previous;
    for (final p in points) {
      final o = at(p.day, p.value);
      if (previous == null || previous.daysUntil(p.day) > 1) {
        path.moveTo(o.dx, o.dy);
      } else {
        path.lineTo(o.dx, o.dy);
      }
      previous = p.day;
    }
    canvas.drawPath(path, line);
    if (points.length == 1) {
      canvas.drawCircle(
        at(points.single.day, points.single.value),
        4,
        Paint()..color = Palette.ink,
      );
    }
    final end = at(points.last.day, points.last.value);
    canvas.drawCircle(end, 4.5, Paint()..color = Palette.rust);
  }

  @override
  bool shouldRepaint(_LinePainter old) =>
      old.points != points || old.guides != guides;
}
