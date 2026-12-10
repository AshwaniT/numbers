import 'package:material_ui/material_ui.dart';

import '../curriculum/level.dart';
import '../l10n/lang.dart';
import '../model/fraction.dart';
import '../state/session.dart';
import 'painters.dart';
import 'theme_colors.dart';
import 'tools.dart';

/// Draws a question's picture or a mistake's proof.
class VisualView extends StatelessWidget {
  final Visual visual;
  const VisualView(this.visual, {super.key});

  @override
  Widget build(BuildContext context) {
    final p = SessionScope.of(context).progress;
    final flavour = barFlavours[p.barTheme % barFlavours.length];
    final gridColour = gridColours[p.gridTheme % gridColours.length].$2;
    return switch (visual) {
      BarsVisual v => _bars(v, flavour),
      GridVisual v => Wrap(
        alignment: WrapAlignment.center,
        spacing: 12,
        runSpacing: 8,
        children: [
          for (var i = 0; i < v.shaded.length; i++)
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomPaint(
                  size: Size.square(v.shaded.length > 2 ? 90 : 120),
                  painter: GridPainter(colour: gridColour, count: v.shaded[i].clamp(0, 100)),
                ),
                if (v.labels != null) Text(v.labels![i], style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
        ],
      ),
      LineVisual v => LayoutBuilder(
        builder: (context, box) => CustomPaint(
          size: Size(box.maxWidth, 80),
          painter: LinePainter(
            lo: v.lo,
            hi: v.hi,
            divisions: v.divisions,
            label: labelFor(NumForm.decimal),
            points: [for (final (x, s) in v.points) (x, s, Colors.deepOrange)],
          ),
        ),
      ),
      CountersVisual v => _counters(v),
      MoneyVisual v => Wrap(
        spacing: 8,
        runSpacing: 8,
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final (label, paise) in v.tags) _tag(label, paise),
          for (final m in v.tray) MoneyPiece(m),
        ],
      ),
      PlaceVisual v => _place(v),
      FrogsVisual v => Wrap(
        spacing: 3,
        runSpacing: 3,
        alignment: WrapAlignment.center,
        children: [
          for (var s = 0; s <= v.max; s++)
            Container(
              width: 30,
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: s == 0 ? Colors.green.shade100 : Colors.blueGrey.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(s == 0 ? '🐸' : '$s', style: const TextStyle(fontSize: 12)),
                  // A dot for each frog that lands here within its jumps.
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var f = 0; f < v.frogs.length; f++)
                        if (s > 0 && s % v.frogs[f].$1 == 0 && s <= v.frogs[f].$1 * v.frogs[f].$2)
                          Container(
                            width: 5,
                            height: 5,
                            margin: const EdgeInsets.symmetric(horizontal: 0.5),
                            decoration: BoxDecoration(color: frogColours[f], shape: BoxShape.circle),
                          ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
      FriendVisual v => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('🧒', style: TextStyle(fontSize: 40)),
          const SizedBox(width: 8),
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.yellow.shade50,
                border: Border.all(color: Colors.orange.shade200, width: 2),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(v.work, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    };
  }

  Widget _bars(BarsVisual v, BarFlavour flavour) {
    final rows = <Widget>[];
    for (var i = 0; i < v.bars.length; i++) {
      var (amount, cuts) = v.bars[i];
      var left = amount;
      final widthShare = v.widths?[i] ?? 1.0;
      final pieces = <Widget>[];
      // Amounts over 1 spill into extra bars (MC3, MC10).
      do {
        final here = left > Fraction.one ? Fraction.one : left;
        final n = (here * Fraction(cuts)).whole;
        pieces.add(
          FractionallySizedBox(
            widthFactor: widthShare,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: SizedBox(
                height: 40,
                child: CustomPaint(
                  painter: BarPainter(
                    cuts: cuts,
                    shaded: {for (var k = 0; k < n; k++) k},
                    flavour: flavour,
                    unequal: v.unequal.contains(i),
                  ),
                ),
              ),
            ),
          ),
        );
        left = left - here;
      } while (left > Fraction.zero);
      rows.add(Row(
        children: [
          if (v.labels != null)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: SizedBox(
                width: 56,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(v.labels![i], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ),
              ),
            ),
          Expanded(child: Column(children: pieces)),
        ],
      ));
    }
    return Column(children: rows);
  }

  Widget _counters(CountersVisual v) {
    final groups = v.groups == 0 ? 1 : v.groups;
    final size = v.total ~/ groups;
    return Column(
      children: [
        for (var g = 0; g < groups; g++)
          Container(
            margin: const EdgeInsets.symmetric(vertical: 2),
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: g < v.taken ? Colors.amber.shade100 : null,
              border: v.groups == 0 ? null : Border.all(color: Colors.grey.shade400),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Wrap(
              spacing: 3,
              runSpacing: 3,
              children: [
                for (var k = 0; k < size; k++)
                  Container(
                    width: 11,
                    height: 11,
                    decoration: BoxDecoration(
                      color: g < v.taken ? Colors.deepOrange : Colors.indigo.shade400,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _tag(String label, int paise) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: Colors.red.shade300, width: 2),
      borderRadius: const BorderRadius.horizontal(left: Radius.circular(18), right: Radius.circular(6)),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: const TextStyle(fontSize: 12)),
        Text(rupees(paise, always2: paise % 100 != 0), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      ],
    ),
  );

  /// Place chart: H T O . t h, each row aligned on the point.
  Widget _place(PlaceVisual v) {
    final heads = [tr('H', 'सै'), tr('T', 'द'), tr('O', 'इ'), '.', tr('t', 'दसवाँ'), tr('h', 'सौवाँ')];
    List<String> cells(String s) {
      final parts = s.split('.');
      final w = parts[0].padLeft(3, ' ');
      final f = (parts.length > 1 ? parts[1] : '').padRight(2, ' ');
      return [w[0], w[1], w[2], parts.length > 1 ? '.' : ' ', f[0], f[1]];
    }

    return Table(
      border: TableBorder.all(color: Colors.grey.shade400),
      defaultColumnWidth: const FixedColumnWidth(44),
      children: [
        TableRow(
          decoration: BoxDecoration(color: Colors.teal.shade50),
          children: [for (final h in heads) _cell(h, bold: true, small: true)],
        ),
        for (var i = 0; i < v.rows.length; i++)
          TableRow(children: [for (final c in cells(v.rows[i])) _cell(c)]),
      ],
    );
  }

  Widget _cell(String s, {bool bold = false, bool small = false}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Text(
      s,
      textAlign: TextAlign.center,
      style: TextStyle(fontSize: small ? 11 : 22, fontWeight: bold ? FontWeight.bold : FontWeight.w600),
    ),
  );
}
