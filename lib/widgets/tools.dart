import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../curriculum/level.dart';
import '../l10n/lang.dart';
import '../model/fraction.dart';
import '../state/session.dart';
import 'painters.dart';
import 'theme_colors.dart';

/// A bar's state: how many pieces and which are shaded.
class BarState {
  int cuts;
  Set<int> shaded;
  BarState(this.cuts, this.shaded);
  Fraction get value => Fraction(shaded.length, cuts);
}

/// The chocolate bar: cut into equal pieces (− / +), split every piece
/// finer (keeps the amount), tap pieces to shade them.
class BarTool extends StatefulWidget {
  /// Fixed cuts per bar; 0 = the child chooses (starts whole).
  final List<int> cuts;

  /// Amounts already shaded (re-cut questions).
  final List<Fraction> start;
  final bool canSplit;

  /// Shading is locked (re-cut questions keep the amount).
  final bool lockShade;

  /// A name above each bar, with its fraction once something is shaded.
  final List<String> labels;
  final ValueChanged<List<BarState>> onChanged;

  const BarTool({
    super.key,
    required this.cuts,
    this.start = const [],
    this.canSplit = false,
    this.lockShade = false,
    this.labels = const [],
    required this.onChanged,
  });

  @override
  State<BarTool> createState() => _BarToolState();
}

class _BarToolState extends State<BarTool> {
  late final List<BarState> _bars = [
    for (var i = 0; i < widget.cuts.length; i++)
      _initial(widget.cuts[i], i < widget.start.length ? widget.start[i] : Fraction.zero),
  ];

  BarState _initial(int cuts, Fraction start) {
    final c = cuts == 0 ? 1 : cuts;
    final n = (start * Fraction(c)).whole;
    return BarState(c, {for (var k = 0; k < n; k++) k});
  }

  void _changed() {
    setState(() {});
    widget.onChanged(_bars);
  }

  @override
  Widget build(BuildContext context) {
    final p = SessionScope.of(context).progress;
    final flavour = barFlavours[p.barTheme % barFlavours.length];
    return Column(
      children: [
        for (var i = 0; i < _bars.length; i++) ...[
          if (i < widget.labels.length)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                _bars[i].shaded.isEmpty
                    ? widget.labels[i]
                    : '${widget.labels[i]}: ${_bars[i].shaded.length}/${_bars[i].cuts}',
                key: ValueKey('barLabel$i'),
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          LayoutBuilder(
            builder: (context, box) => GestureDetector(
              onTapDown: widget.lockShade
                  ? null
                  : (d) {
                      final b = _bars[i];
                      final k = (d.localPosition.dx / box.maxWidth * b.cuts).floor().clamp(0, b.cuts - 1);
                      b.shaded.contains(k) ? b.shaded.remove(k) : b.shaded.add(k);
                      _changed();
                    },
              child: SizedBox(
                height: 64,
                width: box.maxWidth,
                child: CustomPaint(
                  key: ValueKey('bar$i'),
                  painter: BarPainter(cuts: _bars[i].cuts, shaded: _bars[i].shaded, flavour: flavour),
                ),
              ),
            ),
          ),
          _controls(i),
          const SizedBox(height: 6),
        ],
      ],
    );
  }

  Widget _controls(int i) {
    final b = _bars[i];
    final canCut = widget.cuts[i] == 0;
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 4,
      children: [
        if (canCut)
          IconButton.filledTonal(
            key: ValueKey('fewer$i'),
            tooltip: tr('Fewer pieces', 'कम टुकड़े'),
            onPressed: b.cuts > 1 ? () => _setCuts(b, b.cuts - 1) : null,
            icon: const Icon(Icons.remove),
          ),
        Text(b.cuts == 1 ? tr('1 piece', '1 टुकड़ा') : tr('${b.cuts} pieces', '${b.cuts} टुकड़े'), style: const TextStyle(fontWeight: FontWeight.w600)),
        if (canCut)
          IconButton.filledTonal(
            key: ValueKey('more$i'),
            tooltip: tr('More pieces', 'और टुकड़े'),
            onPressed: b.cuts < 12 ? () => _setCuts(b, b.cuts + 1) : null,
            icon: const Icon(Icons.add),
          ),
        if (widget.canSplit)
          for (final m in [2, 3])
            OutlinedButton(
              key: ValueKey('split$i-$m'),
              onPressed: b.cuts * m <= 24 ? () => _split(b, m) : null,
              child: Text(tr('Split each ×$m', 'हर टुकड़ा ×$m')),
            ),
        if (widget.canSplit)
          TextButton(
            onPressed: () {
              final c = widget.cuts[i];
              final s = i < widget.start.length ? widget.start[i] : Fraction.zero;
              _bars[i] = _initial(c, s);
              _changed();
            },
            child: Text(tr('Undo', 'वापस')),
          ),
      ],
    );
  }

  /// New cuts clear the shading: equal pieces of a new size.
  void _setCuts(BarState b, int c) {
    b.cuts = c;
    b.shaded = {};
    _changed();
  }

  /// Every piece into [m]: the amount stays the same.
  void _split(BarState b, int m) {
    b.shaded = {for (final s in b.shaded) for (var k = 0; k < m; k++) s * m + k};
    b.cuts *= m;
    _changed();
  }
}

/// One or two 10×10 grids. Tap or drag to shade; "10 at a time" shades a
/// whole column.
class GridTool extends StatefulWidget {
  final int grids;
  final ValueChanged<int> onChanged;
  const GridTool({super.key, this.grids = 1, required this.onChanged});

  @override
  State<GridTool> createState() => _GridToolState();
}

class _GridToolState extends State<GridTool> {
  late final List<Set<int>> _shaded = [for (var i = 0; i < widget.grids; i++) <int>{}];
  bool _columns = false;
  bool? _painting;

  int get _count => _shaded.fold(0, (a, s) => a + s.length);

  void _touch(int g, int i, {bool start = false}) {
    final s = _shaded[g];
    final ids = _columns ? [for (var k = 0; k < 10; k++) (i ~/ 10) * 10 + k] : [i];
    if (start) _painting = !s.contains(i);
    for (final id in ids) {
      _painting! ? s.add(id) : s.remove(id);
    }
    setState(() {});
    widget.onChanged(_count);
  }

  @override
  Widget build(BuildContext context) {
    final p = SessionScope.of(context).progress;
    final colour = gridColours[p.gridTheme % gridColours.length].$2;
    return LayoutBuilder(builder: (context, box) {
    // Two grids side by side must fit a narrow phone: shrink to the width.
    final fit = (box.maxWidth - 12.0 * widget.grids) / widget.grids;
    final size = min(widget.grids == 1 ? 240.0 : 160.0, fit);
    return Column(
      children: [
        SegmentedButton<bool>(
          segments: [
            ButtonSegment(value: false, label: Text(tr('1 square', '1 खाना'))),
            ButtonSegment(value: true, label: Text(tr('10 at a time', '10 एक साथ'))),
          ],
          selected: {_columns},
          onSelectionChanged: (s) => setState(() => _columns = s.first),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var g = 0; g < widget.grids; g++)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: GestureDetector(
                  key: ValueKey('grid$g'),
                  onTapDown: (d) => _touch(g, GridPainter.indexAt(d.localPosition, Size(size, size)), start: true),
                  onPanStart: (d) => _touch(g, GridPainter.indexAt(d.localPosition, Size(size, size)), start: true),
                  onPanUpdate: (d) {
                    final lp = d.localPosition;
                    if (lp.dx < 0 || lp.dy < 0 || lp.dx > size || lp.dy > size) return;
                    _touch(g, GridPainter.indexAt(lp, Size(size, size)));
                  },
                  child: CustomPaint(
                    size: Size(size, size),
                    painter: GridPainter(shaded: _shaded[g], colour: colour),
                  ),
                ),
              ),
          ],
        ),
        TextButton.icon(
          onPressed: () {
            for (final s in _shaded) {
              s.clear();
            }
            setState(() {});
            widget.onChanged(0);
          },
          icon: const Icon(Icons.refresh),
          label: Text(tr('Clear', 'साफ़ करो')),
        ),
      ],
    );
    });
  }
}

/// A number line. Tap a tick to put the point there; tap between two
/// ticks to zoom into 10 more steps (when zooming is on).
class LineTool extends StatefulWidget {
  final LineSpec spec;
  final ValueChanged<Fraction?> onChanged;
  const LineTool({super.key, required this.spec, required this.onChanged});

  @override
  State<LineTool> createState() => _LineToolState();
}

class _LineToolState extends State<LineTool> {
  late final List<(Fraction, Fraction, int)> _views = [(widget.spec.lo, widget.spec.hi, widget.spec.divisions)];
  Fraction? _placed;

  void _tap(Offset at, Size size) {
    final (lo, hi, div) = _views.last;
    final w = size.width - 2 * LinePainter.pad;
    final t = ((at.dx - LinePainter.pad) / w).clamp(0.0, 1.0) * div;
    final k = t.round();
    final step = (hi - lo) / Fraction(div);
    if ((t - k).abs() < 0.28 || !widget.spec.zoom || _views.length > 3) {
      setState(() => _placed = lo + step.times(k));
      widget.onChanged(_placed);
    } else {
      final g = t.floor().clamp(0, div - 1);
      final nlo = lo + step.times(g);
      setState(() => _views.add((nlo, nlo + step, 10)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final (lo, hi, div) = _views.last;
    return Column(
      children: [
        if (widget.spec.zoom)
          Text(
            _views.length == 1
                ? tr('Tap between two numbers to zoom in. Tap a mark to place.', 'ज़ूम के लिए दो संख्याओं के बीच दबाओ। रखने के लिए निशान दबाओ।')
                : tr('Zoomed in ×${_pow(_views.length - 1)}', 'ज़ूम ×${_pow(_views.length - 1)}'),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        LayoutBuilder(
          builder: (context, box) {
            final size = Size(box.maxWidth, 90);
            return GestureDetector(
              key: const ValueKey('line'),
              onTapDown: (d) => _tap(d.localPosition, size),
              child: CustomPaint(
                size: size,
                painter: LinePainter(
                  lo: lo,
                  hi: hi,
                  divisions: div,
                  label: labelFor(widget.spec.labels),
                  points: [if (_placed != null) (_placed!, '', Colors.deepOrange)],
                ),
              ),
            );
          },
        ),
        if (_views.length > 1)
          TextButton.icon(
            onPressed: () => setState(_views.removeLast),
            icon: const Icon(Icons.zoom_out),
            label: Text(tr('Zoom out', 'ज़ूम कम करो')),
          ),
      ],
    );
  }

  int _pow(int k) => k == 1 ? 10 : (k == 2 ? 100 : 1000);
}

/// Stones from 0 with frogs that jump by fixed steps. Tap a frog to jump
/// it; tap a stone to answer.
class StonesTool extends StatefulWidget {
  final int max;
  final List<int> frogs;
  final ValueChanged<int?> onChanged;
  const StonesTool({super.key, required this.max, required this.frogs, required this.onChanged});

  @override
  State<StonesTool> createState() => _StonesToolState();
}

class _StonesToolState extends State<StonesTool> {
  late final List<int> _jumps = [for (final _ in widget.frogs) 0];
  int? _picked;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 6,
          alignment: WrapAlignment.center,
          children: [
            for (var f = 0; f < widget.frogs.length; f++)
              FilledButton.icon(
                key: ValueKey('frog$f'),
                style: FilledButton.styleFrom(backgroundColor: frogColours[f]),
                onPressed: widget.frogs[f] * (_jumps[f] + 1) <= widget.max ? () => setState(() => _jumps[f]++) : null,
                icon: const Text('🐸', style: TextStyle(fontSize: 18)),
                label: Text(tr('Jump ${widget.frogs[f]}', '${widget.frogs[f]} कूदो')),
              ),
            TextButton(
              onPressed: () => setState(() => _jumps.fillRange(0, _jumps.length, 0)),
              child: Text(tr('Back to 0', '0 पर वापस')),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 4,
          runSpacing: 4,
          alignment: WrapAlignment.center,
          children: [for (var s = 0; s <= widget.max; s++) _stone(s)],
        ),
      ],
    );
  }

  Widget _stone(int s) {
    final on = [
      for (var f = 0; f < widget.frogs.length; f++)
        if (s > 0 && s % widget.frogs[f] == 0 && s ~/ widget.frogs[f] <= _jumps[f]) f,
    ];
    final here = [
      for (var f = 0; f < widget.frogs.length; f++) if (widget.frogs[f] * _jumps[f] == s) f,
    ];
    final picked = _picked == s;
    return GestureDetector(
      key: ValueKey('stone$s'),
      onTap: () {
        setState(() => _picked = s);
        widget.onChanged(s);
      },
      child: Container(
        width: 38,
        height: 44,
        decoration: BoxDecoration(
          color: picked ? Colors.amber.shade200 : Colors.blueGrey.shade50,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: picked ? Colors.amber.shade800 : Colors.blueGrey.shade200, width: picked ? 3 : 1),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(here.isNotEmpty ? '🐸' : '$s', style: TextStyle(fontSize: here.isNotEmpty ? 16 : 13, fontWeight: FontWeight.w600)),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final f in on)
                  Container(
                    width: 7,
                    height: 7,
                    margin: const EdgeInsets.all(1),
                    decoration: BoxDecoration(color: frogColours[f], shape: BoxShape.circle),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Counters split into equal groups. In arrange mode the groups are rows
/// and the question is whether they come out equal.
class CountersTool extends StatefulWidget {
  final int total;
  final bool arrange;

  /// (groups, counters taken, groups are equal)
  final ValueChanged<(int, int, bool)> onChanged;
  const CountersTool({super.key, required this.total, this.arrange = false, required this.onChanged});

  @override
  State<CountersTool> createState() => _CountersToolState();
}

class _CountersToolState extends State<CountersTool> {
  int _groups = 1;
  final Set<int> _taken = {};

  bool get _equal => widget.total % _groups == 0;

  void _emit() {
    final size = widget.total ~/ _groups;
    widget.onChanged((_groups, _equal ? _taken.length * size : 0, _equal));
  }

  @override
  Widget build(BuildContext context) {
    // Equal rows of total ÷ rows; any remainder sits apart, in red, so
    // the picture matches "N left over".
    final size = widget.total ~/ _groups;
    final extra = widget.total % _groups;
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton.filledTonal(
              key: const ValueKey('groupsLess'),
              onPressed: _groups > 1 ? () => setState(() { _groups--; _taken.clear(); _emit(); }) : null,
              icon: const Icon(Icons.remove),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                widget.arrange ? (_groups == 1 ? tr('1 row', '1 पंक्ति') : tr('$_groups rows', '$_groups पंक्तियाँ')) : (_groups == 1 ? tr('1 group', '1 समूह') : tr('$_groups groups', '$_groups समूह')),
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
            IconButton.filledTonal(
              key: const ValueKey('groupsMore'),
              onPressed: _groups < 12 ? () => setState(() { _groups++; _taken.clear(); _emit(); }) : null,
              icon: const Icon(Icons.add),
            ),
          ],
        ),
        if (!_equal)
          Text(
            tr('Not equal! ${widget.total % _groups} left over.', 'बराबर नहीं! ${widget.total % _groups} बचे।'),
            style: const TextStyle(color: Colors.red, fontWeight: FontWeight.w600),
          ),
        const SizedBox(height: 6),
        for (var g = 0; g < _groups; g++)
          Builder(builder: (context) {
            final n = size;
            final taken = _taken.contains(g);
            return GestureDetector(
              key: ValueKey('group$g'),
              onTap: widget.arrange || !_equal
                  ? null
                  : () => setState(() {
                      taken ? _taken.remove(g) : _taken.add(g);
                      _emit();
                    }),
              child: Container(
                margin: const EdgeInsets.symmetric(vertical: 3),
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: taken ? Colors.amber.shade100 : Colors.grey.shade100,
                  border: Border.all(color: taken ? Colors.amber.shade700 : Colors.grey.shade400),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Wrap(
                  spacing: 3,
                  runSpacing: 3,
                  children: [
                    for (var k = 0; k < n; k++)
                      Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          color: taken ? Colors.deepOrange : Colors.indigo.shade400,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
              ),
            );
          }),
        if (extra > 0)
          Padding(
            key: const ValueKey('leftover'),
            padding: const EdgeInsets.only(top: 4),
            child: Wrap(
              spacing: 3,
              children: [
                for (var k = 0; k < extra; k++)
                  Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(color: Colors.red.shade300, shape: BoxShape.circle),
                  ),
              ],
            ),
          ),
        if (!widget.arrange && _equal && _groups > 1)
          Text(tr('Tap groups to take them: ${_taken.length * (widget.total ~/ _groups)} taken', 'समूह लेने के लिए दबाओ: ${_taken.length * (widget.total ~/ _groups)} लिए')),
      ],
    );
  }
}

/// A tray for stylised notes and coins. Tap a note to add it, tap it in
/// the tray to take it back.
class MoneyTool extends StatefulWidget {
  final ValueChanged<List<int>> onChanged;
  const MoneyTool({super.key, required this.onChanged});

  @override
  State<MoneyTool> createState() => _MoneyToolState();
}

class _MoneyToolState extends State<MoneyTool> {
  final List<int> _tray = [];

  @override
  Widget build(BuildContext context) {
    final p = SessionScope.of(context).progress;
    final style = trayStyles[p.trayTheme % trayStyles.length].$2;
    return Column(
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 6,
          alignment: WrapAlignment.center,
          children: [
            for (final d in denominations)
              GestureDetector(
                key: ValueKey('add$d'),
                onTap: () {
                  setState(() => _tray.add(d));
                  widget.onChanged(_tray);
                },
                child: MoneyPiece(d),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          constraints: const BoxConstraints(minHeight: 70),
          width: double.infinity,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: style.withValues(alpha: 0.35),
            border: Border.all(color: style, width: 3),
            borderRadius: BorderRadius.circular(14),
          ),
          child: _tray.isEmpty
              ? Center(child: Text(tr('Tray is empty', 'ट्रे ख़ाली है')))
              : Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: [
                    for (var i = 0; i < _tray.length; i++)
                      GestureDetector(
                        onTap: () {
                          setState(() => _tray.removeAt(i));
                          widget.onChanged(_tray);
                        },
                        child: MoneyPiece(_tray[i], small: true),
                      ),
                  ],
                ),
        ),
        Text(
          tr('${_tray.length} pieces · ${rupees(_tray.fold(0, (a, b) => a + b))}',
              '${_tray.length} टुकड़े · ${rupees(_tray.fold(0, (a, b) => a + b))}'),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}

/// A stylised note (rectangle) or coin (circle): value and a colour cue.
class MoneyPiece extends StatelessWidget {
  final int paise;
  final bool small;
  const MoneyPiece(this.paise, {super.key, this.small = false});

  @override
  Widget build(BuildContext context) {
    final coin = isCoin(paise);
    final c = moneyColour(paise);
    final s = small ? 0.8 : 1.0;
    final label = Text(
      rupees(paise),
      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13 * s, color: Colors.black87),
    );
    if (coin) {
      return Container(
        width: 46 * s,
        height: 46 * s,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: c,
          border: Border.all(color: Colors.brown.shade300, width: 3),
        ),
        child: label,
      );
    }
    return Container(
      width: 70 * s,
      height: 38 * s,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: c,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: Colors.black26, width: 2),
      ),
      child: label,
    );
  }
}
