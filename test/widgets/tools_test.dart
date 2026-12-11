import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:numbers/app.dart';
import 'package:numbers/curriculum/level.dart';
import 'package:numbers/curriculum/units.dart';
import 'package:numbers/screens/level_screen.dart';
import 'package:numbers/l10n/lang.dart';
import 'package:numbers/model/fraction.dart';
import 'package:numbers/state/session.dart';
import 'package:numbers/widgets/question_view.dart';
import 'package:numbers/widgets/tools.dart';

/// Wraps [child] with a session so tools can read their theme.
Widget host(Widget child, {Session? session}) => SessionScope(
  session: session ?? Session(),
  child: MaterialApp(home: Scaffold(body: SingleChildScrollView(child: child))),
);

void main() {
  setUp(() => appLanguage = AppLanguage.en);

  testWidgets('bar: cut into 4, shade 1, reads 1/4', (t) async {
    List<BarState> bars = const [];
    await t.pumpWidget(host(BarTool(cuts: const [0], onChanged: (b) => bars = b)));
    for (var i = 0; i < 3; i++) {
      await t.tap(find.byKey(const ValueKey('more0')));
      await t.pump();
    }
    await t.tapAt(t.getTopLeft(find.byKey(const ValueKey('bar0'))) + const Offset(10, 20));
    await t.pump();
    expect(bars.single.value, Fraction(1, 4));
  });

  testWidgets('bar: splitting keeps the amount', (t) async {
    List<BarState> bars = const [];
    await t.pumpWidget(host(BarTool(
      cuts: const [3],
      start: [Fraction(1, 3)],
      canSplit: true,
      lockShade: true,
      onChanged: (b) => bars = b,
    )));
    await t.tap(find.byKey(const ValueKey('split0-2')));
    await t.pump();
    expect(bars.single.cuts, 6);
    expect(bars.single.value, Fraction(1, 3));
  });

  testWidgets('grid: one column is 10 squares', (t) async {
    var n = 0;
    await t.pumpWidget(host(GridTool(onChanged: (c) => n = c)));
    await t.tap(find.text('10 at a time'));
    await t.pump();
    await t.tapAt(t.getTopLeft(find.byKey(const ValueKey('grid0'))) + const Offset(5, 5));
    await t.pump();
    expect(n, 10);
  });

  testWidgets('line: tap a tick to place a point', (t) async {
    Fraction? p;
    await t.pumpWidget(host(LineTool(
      spec: const LineSpec(Fraction.zero, Fraction.one, 10, labels: NumForm.decimal),
      onChanged: (v) => p = v,
    )));
    final box = t.getRect(find.byKey(const ValueKey('line')));
    final w = box.width - 44;
    await t.tapAt(Offset(box.left + 22 + w * 0.7, box.top + 40));
    await t.pump();
    expect(p, Fraction(7, 10));
  });

  testWidgets('stones: a frog jumps and a stone is picked', (t) async {
    int? s;
    await t.pumpWidget(host(StonesTool(max: 12, frogs: const [3], onChanged: (v) => s = v)));
    await t.tap(find.byKey(const ValueKey('frog0')));
    await t.pump();
    expect(find.text('🐸'), findsWidgets);
    await t.tap(find.byKey(const ValueKey('stone6')));
    expect(s, 6);
  });

  testWidgets('counters: 4 groups of 40, take one = 10', (t) async {
    (int, int, bool) v = (1, 0, true);
    await t.pumpWidget(host(CountersTool(total: 40, onChanged: (x) => v = x)));
    for (var i = 0; i < 3; i++) {
      await t.tap(find.byKey(const ValueKey('groupsMore')));
      await t.pump();
    }
    await t.tap(find.byKey(const ValueKey('group0')));
    await t.pump();
    expect(v, (4, 10, true));
  });

  testWidgets('rows: 12 in 5 rows shows 5 rows of 2 and 2 left over', (t) async {
    (int, int, bool) v = (1, 0, true);
    await t.pumpWidget(host(CountersTool(total: 12, arrange: true, onChanged: (x) => v = x)));
    for (var i = 0; i < 4; i++) {
      await t.tap(find.byKey(const ValueKey('groupsMore')));
      await t.pump();
    }
    expect(v.$3, isFalse);
    expect(find.text('Not equal! 2 left over.'), findsOneWidget);
    int dots(Finder f) => t
        .widgetList<Container>(find.descendant(of: f, matching: find.byType(Container)))
        .where((c) => (c.decoration as BoxDecoration?)?.shape == BoxShape.circle)
        .length;
    for (var g = 0; g < 5; g++) {
      expect(dots(find.byKey(ValueKey('group$g'))), 2);
    }
    expect(dots(find.byKey(const ValueKey('leftover'))), 2);
  });

  testWidgets('money tray adds notes', (t) async {
    List<int> m = const [];
    await t.pumpWidget(host(MoneyTool(onChanged: (x) => m = List.of(x))));
    await t.tap(find.byKey(const ValueKey('add20000')));
    await t.tap(find.byKey(const ValueKey('add5000')));
    await t.pump();
    expect(m.fold(0, (a, b) => a + b), 25000);
  });

  testWidgets('a misconception answer shows its feedback, not just "wrong"', (t) async {
    QResult? got;
    final q = Question(
      prompt: '1/3 + 1/4 = ?',
      kind: QKind.type,
      value: Fraction(7, 12),
      forms: const {NumForm.fraction},
      typedMc: {Fraction(2, 7): 'MC2'},
    );
    await t.pumpWidget(host(QuestionView(q: q, mode: QMode.challenge, onAnswered: (r) => got = r, onNext: () {})));
    for (final k in ['2', '/', '7']) {
      await t.tap(find.byKey(ValueKey('key$k')));
    }
    await t.pump();
    await t.tap(find.byKey(const ValueKey('check')));
    await t.pump();
    expect(got!.right, isFalse);
    expect(got!.mc, 'MC2');
    expect(find.textContaining('piece sizes, so don'), findsOneWidget);
  });

  testWidgets('F2: problem, two explore steps, aha names the denominator', (t) async {
    t.view.physicalSize = const Size(1080, 2400);
    t.view.devicePixelRatio = 2.5;
    addTearDown(t.view.reset);
    final s = Session()..unlockAll = true;
    await t.pumpWidget(SessionScope(
      session: s,
      child: MaterialApp(home: LevelScreen(level: levelById('F2')!, seed: 1)),
    ));
    expect(find.textContaining('I ate 3 pieces'), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('toExplore')));
    await t.pumpAndSettle();
    expect(find.text('Step 1 of 2'), findsOneWidget);

    // Riya's bar into 4, Aman's into 8, shade 3 of each.
    for (var k = 0; k < 3; k++) {
      await t.tap(find.byKey(const ValueKey('more0')));
      await t.pump();
    }
    for (var k = 0; k < 7; k++) {
      await t.ensureVisible(find.byKey(const ValueKey('more1')));
      await t.tap(find.byKey(const ValueKey('more1')));
      await t.pump();
    }
    for (final (bar, cuts) in [(0, 4), (1, 8)]) {
      final r = t.getRect(find.byKey(ValueKey('bar$bar')));
      for (var p = 0; p < 3; p++) {
        await t.tapAt(Offset(r.left + r.width * (p + 0.5) / cuts, r.center.dy));
        await t.pump();
      }
    }
    expect(find.text('Riya: 3/4'), findsOneWidget);
    expect(find.text('Aman: 3/8'), findsOneWidget);
    await t.ensureVisible(find.byKey(const ValueKey('check')));
    await t.tap(find.byKey(const ValueKey('check')));
    await t.pump();
    await t.ensureVisible(find.byKey(const ValueKey('next')));
    await t.tap(find.byKey(const ValueKey('next')));
    await t.pumpAndSettle();

    // "The same" shows the MC13 feedback, then Riya is right.
    expect(find.text('Step 2 of 2'), findsOneWidget);
    // Options are shuffled on screen, so find them by their text.
    Finder opt(String text) => find
        .ancestor(
          of: find.text(text),
          matching: find.byWidgetPredicate((w) => w.key is ValueKey<String> && (w.key as ValueKey<String>).value.startsWith('opt')),
        )
        .first;
    await t.ensureVisible(opt('The same: both ate 3'));
    await t.tap(opt('The same: both ate 3'));
    await t.pump();
    await t.ensureVisible(find.byKey(const ValueKey('check')));
    await t.tap(find.byKey(const ValueKey('check')));
    await t.pump();
    expect(find.textContaining('not the same pieces'), findsOneWidget);
    await t.ensureVisible(opt('Riya'));
    await t.tap(opt('Riya'));
    await t.pump();
    await t.ensureVisible(find.byKey(const ValueKey('check')));
    await t.tap(find.byKey(const ValueKey('check')));
    await t.pump();
    await t.ensureVisible(find.byKey(const ValueKey('next')));
    await t.tap(find.byKey(const ValueKey('next')));
    await t.pumpAndSettle();
    expect(find.textContaining('The bottom number is the denominator'), findsOneWidget);
  });

  testWidgets('the app opens on the chapter map', (t) async {
    await t.pumpWidget(const NumbersApp());
    expect(find.text('Interactive Maths'), findsOneWidget);
    expect(find.text('Multiples & factors'), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('problemW')));
    await t.pumpAndSettle();
    expect(find.textContaining('Two frogs'), findsWidgets);
  });
}
