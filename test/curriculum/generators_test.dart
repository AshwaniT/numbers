import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:numbers/curriculum/chapters.dart';
import 'package:numbers/curriculum/generators.dart';
import 'package:numbers/curriculum/level.dart';
import 'package:numbers/curriculum/misconceptions.dart';
import 'package:numbers/curriculum/units.dart';
import 'package:numbers/l10n/lang.dart';
import 'package:numbers/model/fraction.dart';

/// Checks one question is well formed and its right answer really is right.
void checkQuestion(Question q, String where) {
  expect(q.prompt, isNotEmpty, reason: where);
  switch (q.kind) {
    case QKind.choice:
      expect(q.options.length, greaterThanOrEqualTo(2), reason: where);
      expect(q.options.toSet().length, q.options.length, reason: '$where duplicate options ${q.options}');
      expect(q.answer, inInclusiveRange(0, q.options.length - 1), reason: where);
      expect(q.optionMc.containsKey(q.answer), isFalse, reason: '$where right answer tagged as a mistake');
    case QKind.type:
      expect(q.value, isNotNull, reason: where);
      expect(q.typedMc.containsKey(q.value), isFalse, reason: '$where predicted mistake equals the answer');
    case QKind.shadeBar:
      expect(q.barTargets.length, q.barCuts.length, reason: where);
      for (var i = 0; i < q.barCuts.length; i++) {
        final t = q.barTargets[i];
        expect(t <= Fraction.one && t > Fraction.zero, isTrue, reason: where);
        if (q.barCuts[i] > 0) {
          expect((t * Fraction(q.barCuts[i])).isWhole, isTrue, reason: '$where target fits the cuts');
        }
      }
    case QKind.recut:
      expect(q.barStart.length, q.barCuts.length, reason: where);
    case QKind.shadeGrid:
      expect(q.gridTarget, inInclusiveRange(1, 100 * q.grids), reason: where);
    case QKind.line:
      final l = q.line!, t = q.lineTarget!;
      expect(t >= l.lo && t <= l.hi, isTrue, reason: '$where target on the line');
      if (!l.zoom) {
        final steps = (t - l.lo) / ((l.hi - l.lo) / Fraction(l.divisions));
        expect(steps.isWhole, isTrue, reason: '$where target sits on a tick');
      }
    case QKind.stone:
      expect(q.stoneTarget, lessThanOrEqualTo(q.stoneMax), reason: where);
      for (final f in q.frogs) {
        expect(q.stoneTarget % f, 0, reason: where);
      }
    case QKind.counters:
      expect(q.counterTarget, inInclusiveRange(1, q.counters), reason: where);
    case QKind.arrange:
      expect(q.counters % q.counterTarget, 0, reason: where);
    case QKind.money:
      expect(fewestPieces(q.moneyTarget), greaterThan(0), reason: where);
  }
  for (final id in q.invites) {
    expect(misconceptions.containsKey(id), isTrue, reason: '$where unknown $id');
  }
  if (q.fix != null) checkQuestion(q.fix!, '$where fix');
}

void main() {
  for (final lang in AppLanguage.values) {
    test('every level makes valid questions (${lang.name})', () {
      appLanguage = lang;
      for (final u in units) {
        for (final l in u.levels) {
          for (var seed = 0; seed < 40; seed++) {
            final r = Random(seed);
            for (var i = 0; i < 8; i++) {
              checkQuestion(l.gen(r, i), '${l.id} seed $seed i $i');
            }
          }
        }
      }
    });
  }

  test('37 levels, each with a problem-first story', () {
    final all = [for (final u in units) ...u.levels];
    expect(all.length, 37);
    expect(all.map((l) => l.id).toSet().length, 37);
    for (final l in all) {
      expect(stories[l.id], isNotNull, reason: l.id);
    }
  });

  test('every unit has a chapter with explore steps and a guide', () {
    for (final u in units) {
      final c = chapters[u.id]!;
      final pz = c.puzzle;
      expect(pz.answer, lessThan(pz.options().length));
      expect(pz.reason, lessThan(pz.reasons().length));
      expect(pz.reasonMc.containsKey(pz.reason), isFalse);
      for (final q in c.explore()) {
        checkQuestion(q, 'explore ${u.id}');
      }
      expect(c.guide.how(), isNotEmpty);
    }
  });

  group('misconceptions are predicted', () {
    setUp(() => appLanguage = AppLanguage.en);

    test('MC2: 1/3 + 1/4 = 2/7', () {
      for (var s = 0; s < 30; s++) {
        final q = genF9(Random(s), 0);
        final wrong = q.typedMc.entries.single;
        expect(wrong.value, 'MC2');
        expect(wrong.key < q.value!, isTrue, reason: 'the wrong sum is smaller than the real one');
      }
    });

    test('MC6: 0.6 + 0.5 = 0.11', () {
      var seen = false;
      for (var s = 0; s < 40; s++) {
        final q = genD6(Random(s), 0);
        if (q.typedMc.isEmpty) continue;
        seen = true;
        expect(q.typedMc.values.single, 'MC6');
        expect(q.value! >= Fraction.one, isTrue);
      }
      expect(seen, isTrue);
    });

    test('MC7: 3.6 × 10 = 3.60', () {
      final q = genD7(Random(1), 0);
      final typed = Fraction.parse('${q.typedMc.keys.single.decimal()}0')!.$1;
      expect(q.typedMc[typed], 'MC7');
    });

    test('MC1 and MC4 are on choice options', () {
      for (var s = 0; s < 20; s++) {
        expect(genF6(Random(s), 0).optionMc.values, contains('MC1'));
        expect(genD5(Random(s), 0).optionMc.values, contains('MC4'));
      }
    });

    test('MC11: 1/4 of 40 = 1/4', () {
      for (var s = 0; s < 20; s++) {
        final q = genF10(Random(s), 1);
        expect(q.typedMc.values, contains('MC11'));
      }
    });

    test('F2 teaches the denominator: MC13 and MC1 on same-numerator questions', () {
      var compares = 0, words = 0;
      for (var s = 0; s < 40; s++) {
        final q = genF2(Random(s), 2);
        expect(q.optionMc.values.toSet(), {'MC1', 'MC13'});
        compares++;
        final v = genF2(Random(s), 3);
        expect(v.prompt, contains('denominator'));
        words++;
      }
      expect(compares + words, 80);
    });

    test('F6 same-numerator: smaller is MC1, "equal" is MC13', () {
      for (var s = 0; s < 20; s++) {
        expect(genF6(Random(s), 0).optionMc.values.toSet(), {'MC1', 'MC13'});
      }
    });

    test('every level story with its own explore has valid steps, in both languages', () {
      for (final lang in AppLanguage.values) {
        appLanguage = lang;
        for (final e in stories.entries) {
          final steps = e.value.explore?.call();
          if (steps == null) continue;
          expect(steps, isNotEmpty);
          for (final q in steps) {
            checkQuestion(q, '${e.key} explore');
          }
        }
      }
      appLanguage = AppLanguage.en;
      expect([for (var n = 1; n <= 10; n++) 'F$n'].every((id) => stories[id]!.explore != null), isTrue);
      expect([for (var n = 1; n <= 8; n++) 'D$n'].every((id) => stories[id]!.explore != null), isTrue);
      expect(['P1', 'P2', 'P3', 'P4', 'P5', 'P6', 'M5', 'M6'].every((id) => stories[id]!.explore != null), isTrue);
      expect(['C1', 'C2', 'C3', 'C4'].every((id) => stories[id]!.explore != null), isTrue);
      expect(['W1', 'W2', 'W3', 'M1', 'M2', 'M3', 'M4'].every((id) => stories[id]!.explore != null), isTrue);
    });

    test('F6-F9 explores match their problems', () {
      final f6 = stories['F6']!.explore!();
      expect(f6[0].barTargets, [Fraction(1, 3), Fraction(1, 8)]);
      expect(f6[1].optionMc, {1: 'MC1', 2: 'MC13'});
      final f7 = stories['F7']!.explore!();
      expect(f7[0].barTargets, [Fraction(1, 2), Fraction(1, 2)]);
      final f8 = stories['F8']!.explore!();
      expect(f8[0].kind, QKind.recut);
      expect(f8[0].barCuts, [3, 4]);
      final f9 = stories['F9']!.explore!();
      expect(f9[0].barTargets, [Fraction(1, 3), Fraction(2, 7)]);
      expect(Fraction(2, 7) < Fraction(1, 3), isTrue);
      expect(f9.last.value, Fraction(7, 12));
      expect(f9.last.typedMc[Fraction(2, 7)], 'MC2');
    });

    test('F1, F3-F5 and F10 explores match their problems', () {
      final f1 = stories['F1']!.explore!();
      expect((f1[0].visual as BarsVisual).unequal, {0});
      expect(f1[0].optionMc, {1: 'MC12'});
      expect(f1[1].barTargets, [Fraction(1, 4)]);
      final f3 = stories['F3']!.explore!();
      expect(f3[0].barTargets, [Fraction(3, 4)]);
      expect(Fraction(1, 2) + Fraction(1, 4) + f3[1].value!, Fraction.one);
      final f4 = stories['F4']!.explore!();
      expect(f4[0].barCuts, [8]);
      expect(f4[1].value, Fraction(5, 8));
      final f5 = stories['F5']!.explore!();
      expect(f5[0].lineTarget, Fraction(5, 4));
      expect(f5[1].optionMc.values.toSet(), {'MC3'});
      final f10 = stories['F10']!.explore!();
      expect(f10[0].counters, 40);
      expect(f10[0].counterTarget, 10);
      expect(f10[1].optionMc, {1: 'MC11'});
    });

    test('Decimals explores match their problems', () {
      Fraction d(int n, int p) => Fraction.decimal(n, p);
      final d1 = stories['D1']!.explore!();
      expect(d1[0].barTargets, [d(7, 1)]);
      expect(d1[1].options[d1[1].answer], '0.7 cm');
      final d2 = stories['D2']!.explore!();
      expect(d2[0].lineTarget, d(312, 2));
      expect(d2[0].line!.zoom, isTrue);
      expect(d2[1].optionMc, {1: 'MC5'});
      final d3 = stories['D3']!.explore!();
      expect(d3[0].gridTarget, 45);
      expect(d3[1].options[d3[1].answer], '0.45');
      expect(d3[2].options[d3[2].answer], '0.07');
      final d4 = stories['D4']!.explore!();
      expect(d4[0].lineTarget, d(125, 3));
      expect(d4[1].options[d4[1].answer], '0.125');
      expect(d(125, 3) < d(13, 2), isTrue);
      final d5 = stories['D5']!.explore!();
      expect([d5[0].gridTarget, d5[1].gridTarget], [50, 45]);
      expect(d5[2].optionMc, {1: 'MC4'});
      final d6 = stories['D6']!.explore!();
      expect(d6[0].gridTarget, 110);
      expect(d6[0].grids, 2);
      expect(d6[1].options[d6[1].answer], '1.1 L');
      expect(d(6, 1) + d(5, 1), d(11, 1));
      expect(d6[1].optionMc, {1: 'MC6'});
      final d7 = stories['D7']!.explore!();
      expect(d7[0].optionMc, {1: 'MC7'});
      expect(d7[1].value, Fraction(36, 1));
      expect(d7[1].typedMc[d(36, 1)], 'MC7');
      final d8 = stories['D8']!.explore!();
      expect(d8[0].lineTarget, d(276, 2));
      expect(d8[1].options[d8[1].answer], '2.8');
    });

    test('Percent explores match their problems', () {
      Fraction w(int n) => Fraction(n, 1);
      final p1 = stories['P1']!.explore!();
      expect([p1[0].gridTarget, p1[1].gridTarget], [18 * 5, 40 * 2]);
      expect(p1[2].answer, 0);
      final p2 = stories['P2']!.explore!();
      expect([p2[0].gridTarget, p2[1].gridTarget], [50, 10]);
      expect(p2[2].options[p2[2].answer], '₹200');
      expect(p2[2].optionMc, {1: 'MC9'});
      final p3 = stories['P3']!.explore!();
      expect(p3[0].gridTarget, 35);
      expect(p3[1].value, w(200 * 35 ~/ 100));
      final p4 = stories['P4']!.explore!();
      expect([p4[0].counters, p4[0].counterTarget], [40, 10]);
      expect(p4[1].optionMc, {1: 'MC9'});
      final m5 = stories['M5']!.explore!();
      expect(m5[0].gridTarget, 10);
      expect(m5[2].value, w(250 - 250 ~/ 10));
      expect(m5[2].typedMc[w(240)], 'MC9');
      final p5 = stories['P5']!.explore!();
      expect(p5[0].barTargets, [Fraction(3, 4)]);
      expect([p5[1].value, p5[2].value], [w(25), w(75)]);
      final p6 = stories['P6']!.explore!();
      expect([p6[0].gridTarget, p6[0].grids], [110, 2]);
      expect(p6[1].optionMc, {1: 'MC10'});
      final m6 = stories['M6']!.explore!();
      expect(m6[0].gridTarget, 5);
      expect(m6[1].value, w(200 + 200 * 5 ~/ 100));
    });

    test('Connect explores match their problems', () {
      final c1 = stories['C1']!.explore!();
      expect(c1[0].barTargets, List.filled(3, Fraction(1, 4)));
      expect(c1[0].barTargets.fold(Fraction.zero, (a, b) => a + b), Fraction(3, 4));
      expect(c1[1].options[c1[1].answer], '3/4');
      expect(c1[2].value, Fraction(3, 4));
      final c2 = stories['C2']!.explore!();
      expect(c2[0].gridTarget, 75);
      expect(c2[1].options[c2[1].answer], '0.75');
      expect(c2[1].optionMc, {1: 'MC5'});
      final c3 = stories['C3']!.explore!();
      expect(c3[0].gridTarget, 50);
      expect(c3[0].readoutAll, isTrue);
      expect(c3[2].value, Fraction(40, 1));
      final c4 = stories['C4']!.explore!();
      expect([c4[0].gridTarget, c4[1].gridTarget], [50, 45]);
      expect(c4[2].options[c4[2].answer], '1/2');
      expect(c4[2].optionMc, {1: 'MC4'});
    });

    test('Multiples and money explores match their problems', () {
      Fraction w(int n) => Fraction(n, 1);
      final w1 = stories['W1']!.explore!();
      expect(w1[0].stoneTarget, 36);
      expect(40 % 6, isNot(0));
      expect(w1[2].value, w(54 ~/ 6));
      final w2 = stories['W2']!.explore!();
      expect(w2[0].stoneTarget, lcm(3, 4));
      final w3 = stories['W3']!.explore!();
      expect(12 % w3[0].counterTarget, 0);
      expect(w3[2].options[w3[2].answer], [for (var k = 1; k <= 12; k++) if (12 % k == 0) k].join(', '));
      final m1 = stories['M1']!.explore!();
      expect(m1[1].moneyTarget, 28700);
      expect(fewestPieces(28700), 6);
      final m2 = stories['M2']!.explore!();
      expect(m2[0].value! + w(100), m2[1].value);
      expect(m2[1].value, w(500 - 365));
      final m3 = stories['M3']!.explore!();
      expect(m3[0].gridTarget, 50);
      expect(m3[1].optionMc, {1: 'MC8'});
      expect(m3[2].options[m3[2].answer], '₹3.05');
      final m4 = stories['M4']!.explore!();
      expect(m4[2].value, Fraction.paise(10000 - 6350));
    });

    test('explore options are shuffled on screen, answer and tags kept', () {
      final q = stories['P2']!.explore!()[2];
      final firsts = <String>{};
      for (var seed = 0; seed < 20; seed++) {
        final s = q.shuffled(Random(seed));
        expect(s.options.toSet(), q.options.toSet());
        expect(s.options[s.answer], q.options[q.answer]);
        expect({for (final e in s.optionMc.entries) s.options[e.key]: e.value},
            {for (final e in q.optionMc.entries) q.options[e.key]: e.value});
        firsts.add(s.options.first);
      }
      expect(firsts.length, greaterThan(1));
    });

    test('F2 explore: 3/4 vs 3/8, then "the same" is MC13', () {
      final steps = stories['F2']!.explore!();
      expect(steps.length, 2);
      expect(steps[0].barTargets, [Fraction(3, 4), Fraction(3, 8)]);
      expect(steps[0].barLabels.length, 2);
      expect(steps[1].optionMc[2], 'MC13');
      for (final q in steps) {
        checkQuestion(q, 'F2 explore');
      }
      expect(stories['F2']!.words!().map((w) => w.$1), ['Numerator', 'Denominator']);
    });

    test('spot the mistake asks for the fix', () {
      final q = genF9(Random(3), 1);
      expect(q.visual, isA<FriendVisual>());
      expect(q.fix, isNotNull);
      expect(q.optionMc[0], 'MC2');
    });
  });
}
