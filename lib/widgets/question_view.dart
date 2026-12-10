import 'package:material_ui/material_ui.dart';

import '../curriculum/level.dart';
import '../curriculum/misconceptions.dart';
import '../l10n/lang.dart';
import '../model/fraction.dart';
import 'assistant.dart';
import 'tools.dart';
import 'visual_view.dart';

/// How a question is being played.
enum QMode {
  /// Guided try-it: the assistant talks through every step; not scored.
  explore,

  /// Hints on request (highlight, then nudge); retry after a mistake.
  practice,

  /// No hints, one try.
  challenge,
}

/// What happened on the child's first try.
class QResult {
  final bool right;
  final String? mc;
  final bool hinted;
  final bool? sure;
  const QResult(this.right, {this.mc, this.hinted = false, this.sure});
}

/// One question: the picture, the tool or answer buttons, the readout
/// strip, hints, and feedback that names the mistake and shows the proof.
class QuestionView extends StatefulWidget {
  final Question q;
  final QMode mode;

  /// Called once, with the first try.
  final ValueChanged<QResult> onAnswered;

  /// Called when the child taps Next.
  final VoidCallback onNext;

  const QuestionView({
    super.key,
    required this.q,
    required this.mode,
    required this.onAnswered,
    required this.onNext,
  });

  @override
  State<QuestionView> createState() => _QuestionViewState();
}

enum _Fb { none, right, wrong, form }

class _QuestionViewState extends State<QuestionView> {
  late Question _q = widget.q;

  // Tool values.
  int? _choice;
  String _typed = '';
  List<BarState> _bars = const [];
  int _grid = 0;
  Fraction? _point;
  int? _stone;
  (int, int, bool) _counters = (1, 0, true);
  List<int> _money = const [];

  int _hint = 0;
  bool _hinted = false;
  int _tries = 0;
  bool _reported = false;
  bool? _sure;
  _Fb _fb = _Fb.none;
  String? _mc;
  bool _done = false;

  /// Spot the mistake: the child said "wrong" and now fixes it.
  bool _fixing = false;

  bool get _explore => widget.mode == QMode.explore;

  @override
  void initState() {
    super.initState();
    if (_explore) _hint = 1;
  }

  void _resetTools() {
    _choice = null;
    _typed = '';
    _bars = const [];
    _grid = 0;
    _point = null;
    _stone = null;
    _counters = (1, 0, true);
    _money = const [];
  }

  // ------------------------------------------------------------ checking

  /// (right, misconception hit, right amount but wrong form)
  (bool, String?, bool) _evaluate() {
    final q = _q;
    switch (q.kind) {
      case QKind.choice:
        final c = _choice;
        if (c == null) return (false, null, false);
        return (c == q.answer, q.optionMc[c], false);
      case QKind.type:
        var s = _typed;
        if (q.suffix == '%') s = s.replaceAll('%', '');
        final parsed = Fraction.parse(s);
        if (parsed == null) return (false, null, true);
        final (v, form) = parsed;
        if (v == q.value) {
          final ok = q.forms.contains(form) ||
              (form == NumForm.decimal && q.forms.contains(NumForm.whole) && v.isWhole) ||
              (form == NumForm.whole && q.forms.contains(NumForm.decimal)) ||
              (form == NumForm.fraction && q.forms.contains(NumForm.whole) && v.isWhole && !q.forms.contains(NumForm.decimal));
          return (ok, null, !ok);
        }
        return (false, q.typedMc[v], false);
      case QKind.shadeBar:
        if (_bars.length != q.barTargets.length) return (false, null, false);
        for (var i = 0; i < _bars.length; i++) {
          if (_bars[i].value != q.barTargets[i]) return (false, null, false);
        }
        return (true, null, false);
      case QKind.recut:
        if (_bars.isEmpty) return (false, null, false);
        final same = _bars.every((b) => b.cuts == _bars.first.cuts);
        return (same, null, false);
      case QKind.shadeGrid:
        return (_grid == q.gridTarget, null, false);
      case QKind.line:
        return (_point != null && _point == q.lineTarget, null, false);
      case QKind.stone:
        return (_stone == q.stoneTarget, null, false);
      case QKind.counters:
        return (_counters.$3 && _counters.$2 == q.counterTarget, q.counterTarget != _counters.$2 && _counters.$1 == 1 ? null : null, false);
      case QKind.arrange:
        return (_counters.$3 && _counters.$1 == q.counterTarget, null, false);
      case QKind.money:
        final total = _money.fold(0, (a, b) => a + b);
        final ok = total == q.moneyTarget && (!q.fewest || _money.length == fewestPieces(q.moneyTarget));
        return (ok, null, total == q.moneyTarget && !ok);
    }
  }

  bool get _hasAnswer => switch (_q.kind) {
    QKind.choice => _choice != null,
    QKind.type => _typed.isNotEmpty,
    QKind.line => _point != null,
    QKind.stone => _stone != null,
    _ => true,
  };

  void _check() {
    final (right, mc, form) = _evaluate();
    if (form && !right) {
      setState(() => _fb = _Fb.form);
      return;
    }
    // Spot the mistake: saying "wrong" correctly leads to fixing it.
    if (_q.fix != null && right && !_fixing) {
      setState(() {
        _fixing = true;
        _q = _q.fix!;
        _fb = _Fb.none;
        _resetTools();
        if (_explore) _hint = 1;
      });
      return;
    }
    if (!_reported && !_explore) {
      _reported = true;
      widget.onAnswered(QResult(right, mc: mc, hinted: _hinted, sure: _sure));
    }
    setState(() {
      _tries++;
      _mc = mc;
      _fb = right ? _Fb.right : _Fb.wrong;
      if (right || widget.mode == QMode.challenge || _tries >= 3) _done = true;
      if (!right && !_done && _hint < 2) {
        _hint++;
        _hinted = true;
      }
    });
  }

  String _answerText(Question q) => switch (q.kind) {
    QKind.choice => q.options[q.answer],
    QKind.type => '${q.prefix}${q.value!.inForm(q.forms.first) ?? q.value!.decimal() ?? q.value!.text}${q.suffix}',
    QKind.shadeBar => q.barTargets.map((t) => q.readout == NumForm.fraction ? t.text : (t.inForm(q.readout) ?? t.text)).join(', '),
    QKind.recut => tr('both bars cut the same', 'दोनों पट्टियाँ एक जैसी कटी'),
    QKind.shadeGrid => tr('${q.gridTarget} squares', '${q.gridTarget} खाने'),
    QKind.line => labelForm(q.lineTarget!, q.line!.labels),
    QKind.stone => '${q.stoneTarget}',
    QKind.counters => '${q.counterTarget}',
    QKind.arrange => tr('${q.counterTarget} rows', '${q.counterTarget} पंक्तियाँ'),
    QKind.money => rupees(q.moneyTarget),
  };

  static String labelForm(Fraction v, NumForm f) => v.inForm(f) ?? v.text;

  // ------------------------------------------------------------ building

  @override
  Widget build(BuildContext context) {
    final q = _q;
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: Text(q.prompt, style: text.titleLarge?.copyWith(fontWeight: FontWeight.w600))),
            ReadAloudButton(id: 'q${q.key.hashCode}', text: q.prompt),
          ],
        ),
        const SizedBox(height: 12),
        if (q.visual != null) ...[VisualView(q.visual!), const SizedBox(height: 12)],
        _tool(q),
        _readout(q),
        if (q.kind == QKind.choice) _choices(q),
        if (q.kind == QKind.type) _keypad(q),
        const SizedBox(height: 8),
        if (_hint > 0 && q.hints.isNotEmpty && _fb != _Fb.right)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Assistant(
              id: 'hint${q.key.hashCode}$_hint',
              text: q.hints[(_hint - 1).clamp(0, q.hints.length - 1)],
              compact: true,
            ),
          ),
        _feedback(q),
        if (!_done) _actions(q),
        if (_done)
          FilledButton.icon(
            key: const ValueKey('next'),
            onPressed: widget.onNext,
            icon: const Icon(Icons.arrow_forward),
            label: Text(tr('Next', 'आगे')),
          ),
      ],
    );
  }

  Widget _tool(Question q) {
    final k = ValueKey('${q.key}$_fixing');
    switch (q.kind) {
      case QKind.shadeBar:
      case QKind.recut:
        return BarTool(
          key: k,
          cuts: q.barCuts,
          start: q.barStart,
          canSplit: q.canSplit,
          lockShade: q.kind == QKind.recut,
          labels: q.barLabels,
          onChanged: (b) => setState(() {
            _bars = b;
            if (_fb != _Fb.right) _fb = _Fb.none;
          }),
        );
      case QKind.shadeGrid:
        return GridTool(key: k, grids: q.grids, onChanged: (n) => setState(() => _grid = n));
      case QKind.line:
        return LineTool(key: k, spec: q.line!, onChanged: (p) => setState(() => _point = p));
      case QKind.stone:
        return StonesTool(key: k, max: q.stoneMax, frogs: q.frogs, onChanged: (s) => setState(() => _stone = s));
      case QKind.counters:
      case QKind.arrange:
        return CountersTool(
          key: k,
          total: q.counters,
          arrange: q.kind == QKind.arrange,
          onChanged: (c) => setState(() => _counters = c),
        );
      case QKind.money:
        return MoneyTool(key: k, onChanged: (m) => setState(() => _money = List.of(m)));
      case QKind.choice:
      case QKind.type:
        return const SizedBox.shrink();
    }
  }

  /// The current amount under the tool, in the form the unit teaches. In
  /// Connect it shows all three forms.
  Widget _readout(Question q) {
    Fraction? v;
    switch (q.kind) {
      case QKind.shadeBar:
        if (_bars.isEmpty) return const SizedBox.shrink();
        if (_bars.length > 1) {
          // Labelled bars already show their own fraction.
          if (q.barLabels.isNotEmpty) return const SizedBox.shrink();
          return Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              _bars.map((b) => b.value.inForm(q.readout) ?? b.value.text).join('   ·   '),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          );
        }
        v = _bars.first.value;
      case QKind.shadeGrid:
        v = Fraction(_grid, 100);
      case QKind.line:
        v = _point;
      default:
        return const SizedBox.shrink();
    }
    if (v == null) return const SizedBox.shrink();
    if (q.readoutAll) return ReadoutStrip(value: v);
    final s = q.kind == QKind.shadeGrid && q.readout == NumForm.fraction
        ? tr('$_grid of 100 squares', '100 में से $_grid खाने')
        : (v.inForm(q.readout) ?? v.text);
    return Container(
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(10)),
      child: Text(s, key: const ValueKey('readout'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
    );
  }

  Widget _choices(Question q) => Wrap(
    spacing: 8,
    runSpacing: 8,
    alignment: WrapAlignment.center,
    children: [
      for (var i = 0; i < q.options.length; i++)
        _option(i, q.options[i]),
    ],
  );

  /// One answer option. A card that grows to fit long text (a chip
  /// keeps one line) and keeps its size when picked, so nothing below it
  /// moves.
  Widget _option(int i, String text) {
    final cs = Theme.of(context).colorScheme;
    final on = _choice == i;
    return Material(
      key: ValueKey('opt$i'),
      color: on ? cs.secondaryContainer : cs.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: on ? cs.primary : cs.outlineVariant, width: on ? 2 : 1),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: _done ? null : () => setState(() {
          _choice = i;
          _fb = _Fb.none;
        }),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18, color: _done && !on ? cs.onSurface.withValues(alpha: 0.5) : cs.onSurface),
          ),
        ),
      ),
    );
  }

  Widget _keypad(Question q) {
    final keys = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '.', '0', '/'];
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(color: Theme.of(context).colorScheme.primary, width: 2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            '${q.prefix}${_typed.isEmpty ? ' ' : _typed}${q.suffix}',
            key: const ValueKey('typed'),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          alignment: WrapAlignment.center,
          children: [
            for (final k in keys)
              SizedBox(
                width: 64,
                height: 48,
                child: OutlinedButton(
                  key: ValueKey('key$k'),
                  onPressed: _done || _typed.length >= 8 ? null : () => setState(() {
                    _typed += k;
                    _fb = _Fb.none;
                  }),
                  child: Text(k, style: const TextStyle(fontSize: 20)),
                ),
              ),
            SizedBox(
              width: 64,
              height: 48,
              child: OutlinedButton(
                key: const ValueKey('keyBack'),
                onPressed: _done || _typed.isEmpty ? null : () => setState(() => _typed = _typed.substring(0, _typed.length - 1)),
                child: const Icon(Icons.backspace_outlined),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _actions(Question q) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!_explore && !_reported)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(tr('How sure?', 'कितने पक्के हो?')),
              const SizedBox(width: 8),
              ChoiceChip(label: Text(tr('Sure 👍', 'पक्का 👍')), selected: _sure == true, onSelected: (_) => setState(() => _sure = true)),
              const SizedBox(width: 6),
              ChoiceChip(label: Text(tr('Not sure 🤔', 'पक्का नहीं 🤔')), selected: _sure == false, onSelected: (_) => setState(() => _sure = false)),
            ],
          ),
        const SizedBox(height: 8),
        Row(
          children: [
            if (widget.mode == QMode.practice && q.hints.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: OutlinedButton.icon(
                  key: const ValueKey('hint'),
                  onPressed: _hint >= q.hints.length ? null : () => setState(() {
                    _hint++;
                    _hinted = true;
                  }),
                  icon: const Icon(Icons.lightbulb_outline),
                  label: Text(tr('Hint', 'संकेत')),
                ),
              ),
            Expanded(
              child: FilledButton(
                key: const ValueKey('check'),
                onPressed: _hasAnswer ? _check : null,
                child: Text(tr('Check', 'जाँचो'), style: const TextStyle(fontSize: 18)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _feedback(Question q) {
    if (_fb == _Fb.none) return const SizedBox.shrink();
    final m = _mc == null ? null : misconceptions[_mc];
    final String msg;
    Color colour;
    switch (_fb) {
      case _Fb.right:
        msg = [
          tr(['Yes! 🎉', 'Spot on! ⭐', 'You got it! 🙌'][q.key.length % 3], ['हाँ! 🎉', 'बिल्कुल सही! ⭐', 'शाबाश! 🙌'][q.key.length % 3]),
          ?q.explain,
        ].join(' ');
        colour = Colors.green.shade50;
      case _Fb.form:
        msg = q.kind == QKind.money
            ? tr('Right amount! Can you do it with fewer pieces?', 'रकम सही! क्या कम टुकड़ों से बना सकते हो?')
            : (_typed.isEmpty || Fraction.parse(_typed) == null
                ? tr('Type a number like 3/4, 0.75 or 12.', '3/4, 0.75 या 12 जैसी संख्या लिखो।')
                : tr('Right amount! Now write it as ${_formName(q.forms.first)}.', 'मात्रा सही! अब इसे ${_formName(q.forms.first)} में लिखो।'));
        colour = Colors.blue.shade50;
      case _Fb.wrong:
        final reveal = _done ? tr(' The answer is ${_answerText(q)}.', ' उत्तर है ${_answerText(q)}।') : '';
        msg = m != null
            ? m.feedback() + reveal
            : (_done
                ? tr('Not quite.', 'अभी नहीं।') + reveal
                : tr('Not yet — look again and try once more.', 'अभी नहीं — फिर से देखो और एक बार और करो।'));
        colour = Colors.orange.shade50;
      case _Fb.none:
        return const SizedBox.shrink();
    }
    return Container(
      key: const ValueKey('feedback'),
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: colour, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text(msg, style: const TextStyle(fontSize: 16))),
              ReadAloudButton(id: 'fb${q.key.hashCode}$_tries', text: msg),
            ],
          ),
          if (_fb == _Fb.wrong && q.proof != null && m != null) ...[
            const SizedBox(height: 8),
            Text(tr('See it on the tool:', 'टूल पर देखो:'), style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            VisualView(q.proof!),
          ],
        ],
      ),
    );
  }

  String _formName(NumForm f) => switch (f) {
    NumForm.decimal => tr('a decimal', 'दशमलव'),
    NumForm.fraction => tr('a fraction', 'भिन्न'),
    NumForm.percent => tr('a percent', 'प्रतिशत'),
    NumForm.whole => tr('a whole number', 'पूर्ण संख्या'),
  };
}

/// Fraction, decimal and percent side by side (Connect). Tap one to hide
/// it and work it out yourself.
class ReadoutStrip extends StatefulWidget {
  final Fraction value;
  const ReadoutStrip({super.key, required this.value});

  @override
  State<ReadoutStrip> createState() => _ReadoutStripState();
}

class _ReadoutStripState extends State<ReadoutStrip> {
  final Set<NumForm> _hidden = {};

  @override
  Widget build(BuildContext context) {
    final v = widget.value;
    final cells = [
      (NumForm.fraction, tr('Fraction', 'भिन्न'), v.text),
      (NumForm.decimal, tr('Decimal', 'दशमलव'), v.decimal() ?? '…'),
      (NumForm.percent, tr('Percent', 'प्रतिशत'), v.percent() ?? '…'),
    ];
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          for (final (f, name, s) in cells)
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _hidden.contains(f) ? _hidden.remove(f) : _hidden.add(f)),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  decoration: BoxDecoration(color: Colors.teal.shade50, borderRadius: BorderRadius.circular(10)),
                  child: Column(
                    children: [
                      Text(name, style: const TextStyle(fontSize: 11)),
                      Text(_hidden.contains(f) ? '?' : s, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
