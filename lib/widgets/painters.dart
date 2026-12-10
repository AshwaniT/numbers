import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../model/fraction.dart';
import 'theme_colors.dart';

/// One chocolate bar: [cuts] pieces, [shaded] pieces filled. With
/// [unequal], the cuts are drawn unevenly (not a fraction).
class BarPainter extends CustomPainter {
  final int cuts;
  final Set<int> shaded;
  final BarFlavour flavour;
  final bool unequal;

  /// Highlight the outline (the bar the guide points at).
  final bool glow;

  BarPainter({
    required this.cuts,
    required this.shaded,
    required this.flavour,
    this.unequal = false,
    this.glow = false,
  });

  /// Left edge of each piece as a share of the width.
  static List<double> edges(int cuts, {bool unequal = false}) {
    final w = List<double>.filled(cuts, 1 / cuts);
    if (unequal && cuts > 1) {
      w[0] *= 1.7;
      final rest = (1 - w[0]) / (cuts - 1);
      for (var i = 1; i < cuts; i++) {
        w[i] = rest;
      }
    }
    final out = <double>[0];
    for (final x in w) {
      out.add(out.last + x);
    }
    return out;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final r = RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(8));
    canvas.drawRRect(r, Paint()..color = flavour.empty);
    final e = edges(cuts, unequal: unequal);
    canvas.save();
    canvas.clipRRect(r);
    for (var i = 0; i < cuts; i++) {
      if (!shaded.contains(i)) continue;
      final rect = Rect.fromLTRB(e[i] * size.width, 0, e[i + 1] * size.width, size.height);
      canvas.drawRect(rect, Paint()..color = flavour.fill);
      // A little bevel so it reads as chocolate.
      canvas.drawRect(
        rect.deflate(5),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.10)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
    final line = Paint()
      ..color = flavour.line
      ..strokeWidth = 2;
    for (var i = 1; i < cuts; i++) {
      final x = e[i] * size.width;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), line);
    }
    canvas.restore();
    canvas.drawRRect(
      r,
      Paint()
        ..color = glow ? Colors.amber : flavour.line
        ..style = PaintingStyle.stroke
        ..strokeWidth = glow ? 4 : 2.5,
    );
  }

  @override
  bool shouldRepaint(BarPainter old) =>
      old.cuts != cuts ||
      old.shaded.length != shaded.length ||
      !old.shaded.containsAll(shaded) ||
      old.flavour != flavour ||
      old.glow != glow;
}

/// A 10×10 grid. Squares are numbered by column (0–9 is the first column),
/// so a column is a tenth and a square a hundredth.
class GridPainter extends CustomPainter {
  final Set<int> shaded;
  final Color colour;

  /// Paint the first [count] squares instead of [shaded] (static pictures).
  final int? count;

  GridPainter({this.shaded = const {}, required this.colour, this.count});

  static int indexAt(Offset p, Size size) {
    final c = (p.dx / size.width * 10).floor().clamp(0, 9);
    final r = (p.dy / size.height * 10).floor().clamp(0, 9);
    return c * 10 + r;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final cw = size.width / 10, ch = size.height / 10;
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);
    final fill = Paint()..color = colour;
    for (var i = 0; i < 100; i++) {
      final on = count != null ? i < count! : shaded.contains(i);
      if (!on) continue;
      final c = i ~/ 10, r = i % 10;
      canvas.drawRect(Rect.fromLTWH(c * cw, r * ch, cw, ch), fill);
    }
    final thin = Paint()
      ..color = Colors.black26
      ..strokeWidth = 1;
    for (var k = 1; k < 10; k++) {
      canvas.drawLine(Offset(0, k * ch), Offset(size.width, k * ch), thin);
      canvas.drawLine(Offset(k * cw, 0), Offset(k * cw, size.height), thin..strokeWidth = k == 5 ? 2 : 1);
    }
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..color = Colors.black54
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(GridPainter old) => true;
}

/// A number line from [lo] to [hi] in [divisions] steps, with points.
class LinePainter extends CustomPainter {
  final Fraction lo, hi;
  final int divisions;
  final String Function(Fraction) label;
  final List<(Fraction, String, Color)> points;

  LinePainter({
    required this.lo,
    required this.hi,
    required this.divisions,
    required this.label,
    this.points = const [],
  });

  static const double pad = 22;

  double xOf(Fraction v, Size size) {
    final t = (v - lo) / (hi - lo);
    return pad + (size.width - 2 * pad) * t.n / t.d;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height * 0.45;
    final p = Paint()
      ..color = Colors.black87
      ..strokeWidth = 3;
    canvas.drawLine(Offset(pad - 8, y), Offset(size.width - pad + 8, y), p);
    final step = (hi - lo) / Fraction(divisions);
    // Label every tick only if the labels fit; else every 2nd or 5th.
    var widest = 0.0;
    for (var k = 0; k <= divisions; k++) {
      final tp = TextPainter(text: TextSpan(text: label(lo + step.times(k)), style: const TextStyle(fontSize: 11)), textDirection: TextDirection.ltr)..layout();
      widest = max(widest, tp.width);
    }
    final gap = (size.width - 2 * pad) / divisions;
    final every = [1, 2, 5, 10].firstWhere((e) => gap * e >= widest + 6, orElse: () => divisions);
    for (var k = 0; k <= divisions; k++) {
      final v = lo + step.times(k);
      final x = xOf(v, size);
      final whole = v.isWhole;
      canvas.drawLine(Offset(x, y - (whole ? 12 : 8)), Offset(x, y + (whole ? 12 : 8)), p..strokeWidth = whole ? 3 : 2);
      if (k % every == 0 || k == divisions) {
        _text(canvas, label(v), Offset(x, y + 16), whole ? 13 : 11, whole ? FontWeight.bold : FontWeight.normal);
      }
    }
    for (final (v, name, c) in points) {
      if (v < lo || v > hi) continue;
      final x = xOf(v, size);
      canvas.drawCircle(Offset(x, y), 8, Paint()..color = c);
      canvas.drawCircle(Offset(x, y), 8, Paint()..color = Colors.white..style = PaintingStyle.stroke..strokeWidth = 2);
      if (name.isNotEmpty) _text(canvas, name, Offset(x, y - 34), 13, FontWeight.bold, color: c);
    }
  }

  void _text(Canvas c, String s, Offset at, double size, FontWeight w, {Color color = Colors.black87}) {
    final tp = TextPainter(
      text: TextSpan(text: s, style: TextStyle(fontSize: size, fontWeight: w, color: color)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(c, at - Offset(tp.width / 2, 0));
  }

  @override
  bool shouldRepaint(LinePainter old) => true;
}

/// Labels a value on a line in the form the unit teaches.
String Function(Fraction) labelFor(NumForm form) => switch (form) {
  NumForm.decimal => (v) => v.decimal() ?? v.text,
  NumForm.percent => (v) => v.percent() ?? v.text,
  _ => (v) => v.isWhole ? '${v.n}' : v.text,
};
