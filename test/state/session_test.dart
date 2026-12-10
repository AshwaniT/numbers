import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:numbers/curriculum/units.dart';
import 'package:numbers/state/progress.dart';
import 'package:numbers/state/save_data.dart';
import 'package:numbers/state/session.dart';
import 'package:numbers/state/store.dart';

void main() {
  test('stars', () {
    expect(starsFor(3, 5, hintsUsed: false), 0);
    expect(starsFor(4, 5, hintsUsed: false), 1);
    expect(starsFor(5, 5, hintsUsed: true), 2);
    expect(starsFor(5, 5, hintsUsed: false), 3);
    expect(starsFor(5, 5, hintsUsed: false, testOut: true), 2);
    expect(starsFor(4, 5, hintsUsed: false, testOut: true), 0);
    expect(passMark(8), 7);
  });

  test('a chapter opens with its problem before its levels', () {
    final s = Session();
    final w = unitById('W');
    expect(s.unitUnlocked(w), isTrue);
    expect(s.levelUnlocked(w.levels.first), isFalse);
    s.lockGuess('W', 1);
    s.markExplored('W');
    expect(s.levelUnlocked(w.levels.first), isTrue);
    expect(s.levelUnlocked(w.levels[1]), isFalse);
    expect(s.unitUnlocked(unitById('F')), isFalse);
  });

  test('money levels do not block maths levels', () {
    final s = Session();
    final d = unitById('D');
    s.unlockAll = false;
    s.progress.badges.addAll(['W', 'F']);
    s.markExplored('D');
    for (final id in ['D1', 'D2', 'D3']) {
      s.recordLevel(levelById(id)!, 5, 5, hintsUsed: false);
    }
    expect(s.levelUnlocked(levelById('M3')!), isTrue);
    expect(s.levelUnlocked(levelById('D4')!), isTrue, reason: 'D4 follows D3, not M3');
    expect(s.bossUnlocked(d), isFalse);
  });

  test('boss gives a badge and opens the next unit and the lesson', () {
    final s = Session();
    final w = unitById('W');
    expect(s.recordBoss(w, 6, 8).passed, isFalse);
    final o = s.recordBoss(w, 7, 8);
    expect(o.badge, isTrue);
    expect(s.unitUnlocked(unitById('F')), isTrue);
    expect(s.lessonUnlocked(w), isTrue);
  });

  test('closing puzzle records a lucky guess', () {
    final s = Session();
    s.closeWhy('F', answerRight: true, reasonRight: false, mc: 'MC1');
    expect(s.progress.whyOf('F').result, 1);
    expect(s.progress.mcOf('MC1').hits, 1);
  });

  test('misconception tracking: hits, sure-but-wrong, last 3', () {
    final s = Session();
    final q = levelById('F9')!.gen(Random(0), 0);
    s.recordAnswer(q, right: false, mcHit: 'MC2', sure: true);
    s.recordAnswer(q, right: true);
    s.recordAnswer(q, right: true);
    final m = s.progress.mcOf('MC2');
    expect(m.hits, 1);
    expect(m.sureWrong, 1);
    expect(m.recentWrong, 1);
    s.recordAnswer(q, right: true);
    expect(m.fixed, isTrue);
    expect(s.topMistakes(), ['MC2']);
  });

  test('money levels fill the piggy bank', () {
    final s = Session();
    final o = s.recordLevel(levelById('M1')!, 5, 5, hintsUsed: false);
    expect(o.piggyAdded, greaterThan(0));
    expect(s.progress.piggy, o.piggyAdded);
  });

  test('challenge mixes in review from the third level on', () {
    final s = Session();
    final qs = s.challenge(levelById('F3')!, Random(1));
    expect(qs.length, 5);
    expect(s.boss(unitById('F'), Random(2)).length, 8);
  });

  test('streak with a weekly freeze', () {
    final st = Streak();
    st.recordPlay(DateTime(2026, 12, 7)); // Monday
    st.recordPlay(DateTime(2026, 12, 8));
    st.recordPlay(DateTime(2026, 12, 10)); // missed Wednesday: freeze
    expect(st.count, 3);
    st.recordPlay(DateTime(2026, 12, 12)); // missed again same week
    expect(st.count, 1);
  });

  test('save, load and profiles round-trip', () async {
    final store = MemoryProgressStore();
    final s = Session(store: store);
    s.recordLevel(levelById('W1')!, 5, 5, hintsUsed: false);
    s.addProfile('Asha', color: 2, picture: '🦊');
    s.lockGuess('F', 0);
    await Future<void>.delayed(Duration.zero);
    final back = await Session.load(store);
    expect(back.profiles.length, 2);
    expect(back.current.name, 'Asha');
    expect(back.progress.whyOf('F').guess, 0);
    back.switchTo('p1');
    expect(back.starsOf('W1'), 3);
  });

  test('an unreadable save is backed up and starts fresh', () async {
    final store = MemoryProgressStore()..blob = '{bad json';
    final s = await Session.load(store);
    expect(s.profiles.length, 1);
    expect(store.backedUp, '{bad json');
    expect(SaveData.decode(null).$2, isTrue);
  });
}
