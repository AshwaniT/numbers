import 'dart:math';

import '../model/fraction.dart';

/// The on-screen tools. They are drawn in code; there are no image files.
enum Tool { bar, grid, line, counters, tray, place, frogs }

/// A picture drawn above a question, or shown as the proof after a
/// mistake. Each kind is drawn by `VisualView`.
sealed class Visual {
  const Visual();
}

/// Bars, each cut into [cuts] pieces with the first `amount × cuts`
/// shaded. Amounts over 1 spill into extra bars.
class BarsVisual extends Visual {
  final List<(Fraction amount, int cuts)> bars;
  final List<String>? labels;

  /// Draw bar i at this share of full width (for "a small bar vs a big
  /// bar", MC9); null = all full width.
  final List<double>? widths;

  /// Bars drawn with uneven cuts (F1: "which cuts show quarters?").
  final Set<int> unequal;
  const BarsVisual(
    this.bars, {
    this.labels,
    this.widths,
    this.unequal = const {},
  });
}

/// 10×10 grids with these many squares shaded (one grid per entry).
class GridVisual extends Visual {
  final List<int> shaded;
  final List<String>? labels;
  const GridVisual(this.shaded, {this.labels});
}

/// A number line from [lo] to [hi] cut into [divisions], with points.
class LineVisual extends Visual {
  final Fraction lo, hi;
  final int divisions;
  final List<(Fraction, String)> points;
  const LineVisual(this.lo, this.hi, this.divisions, this.points);
}

/// [total] counters in [groups] equal groups, the first [taken] groups
/// picked out. [groups] 0 = one heap.
class CountersVisual extends Visual {
  final int total, groups, taken;
  const CountersVisual(this.total, {this.groups = 0, this.taken = 0});
}

/// Price tags and/or a tray of notes and coins.
class MoneyVisual extends Visual {
  final List<(String label, int paise)> tags;
  final List<int> tray;
  const MoneyVisual({this.tags = const [], this.tray = const []});
}

/// A place-value chart: each row is a number written into its places.
class PlaceVisual extends Visual {
  final List<String> rows;
  final List<String>? labels;
  const PlaceVisual(this.rows, {this.labels});
}

/// Stones 0..[max]; each frog jumps by its size [jumps] times.
class FrogsVisual extends Visual {
  final int max;
  final List<(int size, int jumps)> frogs;
  const FrogsVisual(this.max, this.frogs);
}

/// A friend's worked answer, for "spot the mistake".
class FriendVisual extends Visual {
  final String work;
  const FriendVisual(this.work);
}

enum QKind {
  /// Pick one option.
  choice,

  /// Type an amount on the keypad.
  type,

  /// Shade bars so each shows its target.
  shadeBar,

  /// Re-cut bars until they share one piece size (amounts kept).
  recut,

  /// Shade squares on the 10×10 grid(s).
  shadeGrid,

  /// Put a point on the number line.
  line,

  /// Tap the stone where the frogs meet / land.
  stone,

  /// Split counters into groups and take some.
  counters,

  /// Arrange counters in equal rows.
  arrange,

  /// Put notes and coins on the tray.
  money,
}

/// Settings for an interactive number line.
class LineSpec {
  final Fraction lo, hi;
  final int divisions;

  /// Tapping a gap zooms into it (10 more steps).
  final bool zoom;

  /// How tick labels are written.
  final NumForm labels;
  const LineSpec(
    this.lo,
    this.hi,
    this.divisions, {
    this.zoom = false,
    this.labels = NumForm.fraction,
  });
}

/// One question. Every question has a single right answer that can be
/// checked exactly, plus the wrong answers it expects, each tagged with
/// the misconception that produces it.
class Question {
  final String prompt;
  final QKind kind;
  final Visual? visual;

  // choice
  final List<String> options;
  final int answer;

  /// Option index → misconception it reveals.
  final Map<int, String> optionMc;

  // type
  final Fraction? value;
  final Set<NumForm> forms;
  final Map<Fraction, String> typedMc;
  final String prefix;
  final String suffix;

  // bars
  final List<int> barCuts; // 0 = child chooses
  final List<Fraction> barStart;
  final List<Fraction> barTargets;
  final bool canSplit;

  /// Names shown beside each bar ("Riya", "Aman").
  final List<String> barLabels;

  // grid
  final int gridTarget;
  final int grids;

  // line
  final LineSpec? line;
  final Fraction? lineTarget;

  // stones
  final int stoneMax;
  final List<int> frogs;
  final int stoneTarget;

  // counters
  final int counters;
  final int counterTarget;

  // money (paise)
  final int moneyTarget;

  /// Fewest pieces asked for (0 = any way).
  final bool fewest;

  /// Two-step hints for practice: first points at what matters, then nudges.
  final List<String> hints;

  /// Why the answer is right, shown after the child answers.
  final String? explain;

  /// The tool's proof shown with a misconception's feedback.
  final Visual? proof;

  /// Spot the mistake: after the child says "wrong", they fix it here.
  final Question? fix;

  /// Form shown on the readout strip under a tool.
  final NumForm readout;

  /// Connect unit: the readout shows fraction, decimal and percent.
  final bool readoutAll;

  const Question({
    required this.prompt,
    required this.kind,
    this.visual,
    this.options = const [],
    this.answer = 0,
    this.optionMc = const {},
    this.value,
    this.forms = const {NumForm.whole},
    this.typedMc = const {},
    this.prefix = '',
    this.suffix = '',
    this.barCuts = const [],
    this.barStart = const [],
    this.barTargets = const [],
    this.canSplit = false,
    this.barLabels = const [],
    this.gridTarget = 0,
    this.grids = 1,
    this.line,
    this.lineTarget,
    this.stoneMax = 0,
    this.frogs = const [],
    this.stoneTarget = 0,
    this.counters = 0,
    this.counterTarget = 0,
    this.moneyTarget = 0,
    this.fewest = false,
    this.hints = const [],
    this.explain,
    this.proof,
    this.fix,
    this.readout = NumForm.fraction,
    this.readoutAll = false,
  });

  /// Misconceptions this question invites (for "last 3" on the parent
  /// screen).
  Set<String> get invites => {
    ...optionMc.values,
    ...typedMc.values,
    ...?fix?.invites,
  };

  /// This question with its choice options in a random order, the answer
  /// and misconception tags moved with them. Explore steps are written
  /// right-answer-first; this keeps a child from learning "tap the first".
  Question shuffled(Random r) {
    if (kind != QKind.choice || options.length < 2) return this;
    final order = [for (var i = 0; i < options.length; i++) i]..shuffle(r);
    return Question(
      prompt: prompt,
      kind: kind,
      visual: visual,
      options: [for (final i in order) options[i]],
      answer: order.indexOf(answer),
      optionMc: {for (final e in optionMc.entries) order.indexOf(e.key): e.value},
      value: value,
      forms: forms,
      typedMc: typedMc,
      prefix: prefix,
      suffix: suffix,
      barCuts: barCuts,
      barStart: barStart,
      barTargets: barTargets,
      canSplit: canSplit,
      barLabels: barLabels,
      gridTarget: gridTarget,
      grids: grids,
      line: line,
      lineTarget: lineTarget,
      stoneMax: stoneMax,
      frogs: frogs,
      stoneTarget: stoneTarget,
      counters: counters,
      counterTarget: counterTarget,
      moneyTarget: moneyTarget,
      fewest: fewest,
      hints: hints,
      explain: explain,
      proof: proof,
      fix: fix,
      readout: readout,
      readoutAll: readoutAll,
    );
  }

  /// Same-question check, so a challenge doesn't repeat practice.
  String get key => '$kind|$prompt|${options.join(',')}';
}

/// A level's generator: makes question [i] of a set.
typedef Generator = Question Function(Random r, int i);

class Level {
  final String id;
  final String unit;
  final String Function() title;
  final String Function() learns;
  final Tool tool;
  final Generator gen;
  final bool money;

  const Level({
    required this.id,
    required this.unit,
    required this.title,
    required this.learns,
    required this.tool,
    required this.gen,
    this.money = false,
  });

  bool get isBoss => id.endsWith('★');
}

class Unit {
  final String id;
  final String Function() title;
  final List<Level> levels;
  final int color;
  const Unit(this.id, this.title, this.levels, this.color);

  /// Levels that must be passed for the boss (money levels don't block).
  Iterable<Level> get core => levels.where((l) => !l.money);
}
