import 'dart:math';

import 'package:flutter/widgets.dart';

import '../curriculum/level.dart';
import '../curriculum/units.dart';
import '../l10n/lang.dart';
import 'progress.dart';
import 'save_data.dart';
import 'store.dart';

/// What finishing a level changed, for the results screen.
class LevelOutcome {
  final bool passed;
  final int stars;
  final bool newBest;
  final bool badge;
  final int piggyAdded;
  final bool themeUnlocked;
  final int streak;
  const LevelOutcome({
    required this.passed,
    required this.stars,
    this.newBest = false,
    this.badge = false,
    this.piggyAdded = 0,
    this.themeUnlocked = false,
    this.streak = 0,
  });
}

/// Stars for a challenge: 1 = pass (4 of 5); 2 = 5 of 5; 3 = 5 of 5 with
/// no hints in practice. A test-out needs 5 of 5 and gives 2.
int starsFor(int correct, int total, {required bool hintsUsed, bool testOut = false}) {
  if (testOut) return correct == total ? 2 : 0;
  if (correct < passMark(total)) return 0;
  if (correct < total) return 1;
  return hintsUsed ? 2 : 3;
}

int passMark(int total) => total == 8 ? 7 : total - 1;

/// Every 10 stars opens one more theme.
int themesOpen(int stars) => 1 + stars ~/ 10;

/// The children's progress with the rules on top of it: unlock order,
/// badges, streak, piggy bank, misconceptions. Saves after every change.
class Session extends ChangeNotifier {
  final SaveData _d;
  final ProgressStore store;
  final DateTime Function() now;
  final AppLanguage deviceLanguage;

  Session({
    SaveData? data,
    ProgressStore? store,
    DateTime Function()? now,
    this.deviceLanguage = AppLanguage.en,
  }) : _d = data ?? SaveData.fresh(),
       store = store ?? MemoryProgressStore(),
       now = now ?? DateTime.now;

  static Future<Session> load(
    ProgressStore store, {
    AppLanguage deviceLanguage = AppLanguage.en,
  }) async {
    String? blob;
    try {
      blob = await store.load();
    } on Object {
      blob = null;
    }
    final (data, ok) = SaveData.decode(blob);
    if (!ok && blob != null) {
      try {
        await store.backup(blob);
      } on Object {
        // The app must still open.
      }
    }
    return Session(data: data, store: store, deviceLanguage: deviceLanguage);
  }

  Progress get progress => _d.current.progress;
  Progress get _p => progress;

  Future<void> _changed() async {
    notifyListeners();
    try {
      await store.save(_d.encode());
    } on Object {
      // Keep playing even if saving fails.
    }
  }

  // ------------------------------------------------------------ profiles

  List<Profile> get profiles => List.unmodifiable(_d.profiles);
  Profile get current => _d.current;
  bool get canAddProfile => _d.profiles.length < SaveData.maxProfiles;

  AppLanguage get language =>
      _d.current.language == null ? deviceLanguage : AppLanguage.fromCode(_d.current.language);

  void switchTo(String id) {
    if (_d.byId(id) == null) return;
    _d.currentId = id;
    _changed();
  }

  Profile addProfile(String name, {int color = 0, String? picture}) {
    final p = Profile(
      id: _d.newId(),
      name: _clean(name),
      color: color,
      picture: picture,
      language: _d.current.language,
    );
    _d.profiles.add(p);
    _d.currentId = p.id;
    _changed();
    return p;
  }

  void editProfile(String id, {String? name, int? color, String? picture, bool clearPicture = false}) {
    final p = _d.byId(id);
    if (p == null) return;
    if (name != null && name.trim().isNotEmpty) p.name = _clean(name);
    if (color != null) p.color = color;
    if (clearPicture) {
      p.picture = null;
    } else if (picture != null) {
      p.picture = picture;
    }
    _changed();
  }

  void removeProfile(String id) {
    if (_d.profiles.length <= 1) return;
    _d.profiles.removeWhere((p) => p.id == id);
    if (_d.byId(_d.currentId) == null) _d.currentId = _d.profiles.first.id;
    _changed();
  }

  void setLanguage(AppLanguage l) {
    _d.current.language = l.name;
    _changed();
  }

  String _clean(String s) {
    final t = s.trim();
    return t.length > SaveData.maxNameLength ? t.substring(0, SaveData.maxNameLength) : t;
  }

  bool get autoVoice => _d.autoVoice;
  set autoVoice(bool v) {
    _d.autoVoice = v;
    _changed();
  }

  // ------------------------------------------------------------ unlocking

  int starsOf(String levelId) => _p.stars[levelId] ?? 0;
  bool passed(String levelId) => starsOf(levelId) > 0;

  bool unitUnlocked(Unit u) {
    if (_p.unlockAll) return true;
    final i = units.indexOf(u);
    return i <= 0 || _p.badges.contains(units[i - 1].id);
  }

  /// The chapter's problem and explore are done, so its levels open.
  bool chapterStarted(Unit u) => _p.unlockAll || _p.whyOf(u.id).explored;

  /// Levels open in order. A money level opens after the level listed
  /// before it; maths levels skip over money levels.
  bool levelUnlocked(Level l) {
    final u = unitById(l.unit);
    if (_p.unlockAll || passed(l.id)) return true;
    if (!unitUnlocked(u) || !chapterStarted(u)) return false;
    final i = u.levels.indexOf(l);
    if (i == 0) return true;
    if (l.money) return passed(u.levels[i - 1].id);
    for (var j = i - 1; j >= 0; j--) {
      if (!u.levels[j].money) return passed(u.levels[j].id);
    }
    return true;
  }

  bool bossUnlocked(Unit u) =>
      _p.unlockAll || (unitUnlocked(u) && u.core.every((l) => passed(l.id)));

  bool hasBadge(String unit) => _p.badges.contains(unit);

  /// The closing puzzle and lesson open after the boss round.
  bool lessonUnlocked(Unit u) => _p.unlockAll || hasBadge(u.id);

  // ------------------------------------------------------------ chapter

  void lockGuess(String unit, int option) {
    _p.whyOf(unit).guess = option;
    _changed();
  }

  void markExplored(String unit) {
    _p.whyOf(unit).explored = true;
    _changed();
  }

  /// Records the closing puzzle. A right answer with a wrong reason is a
  /// lucky guess; a wrong reason that is a misconception counts as a hit.
  void closeWhy(String unit, {required bool answerRight, required bool reasonRight, String? mc}) {
    _p.whyOf(unit).result = !answerRight ? -1 : (reasonRight ? 2 : 1);
    if (mc != null) _p.mcOf(mc).hits++;
    _changed();
  }

  void markIntro(String levelId) {
    if (_p.introSeen.add(levelId)) _changed();
  }

  void markIdea(String levelId) {
    if (_p.bigIdeas.add(levelId)) _changed();
  }

  // ------------------------------------------------------------ answers

  /// Records one answer. [mcHit] is the misconception the wrong answer
  /// matched, if any; [sure] is the child's "How sure?" tap.
  void recordAnswer(Question q, {required bool right, String? mcHit, bool? sure, int seconds = 0}) {
    for (final id in q.invites) {
      _p.mcOf(id).record(right);
    }
    if (mcHit != null) {
      final s = _p.mcOf(mcHit);
      s.hits++;
      if (sure == true) s.sureWrong++;
    } else if (!right && sure == true) {
      _p.mcOf('gap').sureWrong++;
    }
    final day = _p.days.putIfAbsent(dayKey(now()), () => [0, 0, 0]);
    day[0] += seconds.clamp(0, 300);
    day[1]++;
    if (right) day[2]++;
    _trimDays();
    _changed();
  }

  void _trimDays() {
    if (_p.days.length <= 14) return;
    final keys = _p.days.keys.toList()..sort();
    for (final k in keys.take(keys.length - 14)) {
      _p.days.remove(k);
    }
  }

  /// The misconceptions this child hits most, most first.
  List<String> topMistakes() {
    final hit = _p.mc.entries.where((e) => e.value.hits > 0 && e.key.startsWith('MC')).toList()
      ..sort((a, b) => b.value.hits.compareTo(a.value.hits));
    return [for (final e in hit) e.key];
  }

  // ------------------------------------------------------------ levels

  LevelOutcome recordLevel(Level level, int correct, int total, {required bool hintsUsed, bool testOut = false}) {
    final stars = starsFor(correct, total, hintsUsed: hintsUsed, testOut: testOut);
    if (stars == 0) {
      _changed();
      return LevelOutcome(passed: false, stars: 0, streak: _p.streak.current(now()));
    }
    final before = starsOf(level.id);
    final themesBefore = themesOpen(_p.totalStars);
    final newBest = stars > before;
    if (newBest) _p.stars[level.id] = stars;
    var piggy = 0;
    if (level.money && newBest) {
      piggy = (before == 0 ? 5000 : 0) + (stars - before) * 1000;
      _p.piggy += piggy;
    }
    _play();
    _changed();
    return LevelOutcome(
      passed: true,
      stars: stars,
      newBest: newBest,
      piggyAdded: piggy,
      themeUnlocked: themesOpen(_p.totalStars) > themesBefore,
      streak: _p.streak.current(now()),
    );
  }

  LevelOutcome recordBoss(Unit u, int correct, int total) {
    final pass = correct >= passMark(total);
    var badge = false;
    if (pass) {
      badge = _p.badges.add(u.id);
      _play();
    }
    _changed();
    return LevelOutcome(passed: pass, stars: pass ? 3 : 0, badge: badge, streak: _p.streak.current(now()));
  }

  /// A level finished today: streak, and from M6 on the piggy bank grows
  /// 5% in each new week the child keeps a streak going.
  void _play() {
    final alive = _p.streak.current(now()) > 0;
    _p.streak.recordPlay(now());
    final week = weekKey(dayKey(now()));
    if (passed('M6') && alive && _p.piggyWeek != week && _p.piggy > 0) {
      _p.piggy += _p.piggy * 5 ~/ 100;
      _p.piggyWeek = week;
    } else if (passed('M6')) {
      _p.piggyWeek ??= week;
    }
  }

  // ------------------------------------------------------------ questions

  /// The 5 challenge questions. From the third level of a unit on, one comes
  /// from an earlier level of the same unit, picked from the mistakes this
  /// child makes most.
  List<Question> challenge(Level level, Random r, {Set<String> avoid = const {}}) {
    final qs = <Question>[];
    final seen = {...avoid};
    for (var i = 0; qs.length < 5 && i < 40; i++) {
      final q = level.gen(r, i + 5);
      if (seen.add(q.key)) qs.add(q);
    }
    while (qs.length < 5) {
      qs.add(level.gen(r, qs.length));
    }
    final u = unitById(level.unit);
    final idx = u.levels.indexOf(level);
    if (idx >= 2) {
      final earlier = u.levels.take(idx).toList();
      final top = topMistakes().toSet();
      Question? review;
      for (var k = 0; k < 12 && review == null; k++) {
        final q = earlier[r.nextInt(earlier.length)].gen(r, k);
        if (top.isEmpty || q.invites.any(top.contains)) review = q;
      }
      review ??= earlier[r.nextInt(earlier.length)].gen(r, 0);
      qs[r.nextInt(5)] = review;
    }
    return qs;
  }

  /// 8 mixed questions: 6 from this unit, 2 from earlier units.
  List<Question> boss(Unit u, Random r) {
    final mine = u.levels.toList();
    final before = [
      for (final x in units.take(units.indexOf(u))) ...x.levels,
    ];
    final qs = <Question>[
      for (var i = 0; i < 6; i++) mine[(i + r.nextInt(mine.length)) % mine.length].gen(r, i),
      for (var i = 0; i < 2; i++)
        (before.isEmpty ? mine : before)[r.nextInt(before.isEmpty ? mine.length : before.length)].gen(r, i + 1),
    ];
    qs.shuffle(r);
    return qs;
  }

  // ------------------------------------------------------------ parent

  set unlockAll(bool v) {
    _p.unlockAll = v;
    _changed();
  }

  void resetCurrent() {
    _d.current.progress = Progress();
    _changed();
  }

  void setTheme({int? bar, int? grid, int? tray}) {
    if (bar != null) _p.barTheme = bar;
    if (grid != null) _p.gridTheme = grid;
    if (tray != null) _p.trayTheme = tray;
    _changed();
  }

  /// Total seconds played over the last 7 days.
  int secondsThisWeek() {
    final today = dayKey(now());
    var s = 0;
    for (final e in _p.days.entries) {
      if (daysBetween(e.key, today) < 7) s += e.value[0];
    }
    return s;
  }
}

/// Gives the session to every screen; rebuilds dependents on change.
class SessionScope extends InheritedNotifier<Session> {
  const SessionScope({super.key, required Session session, required super.child})
    : super(notifier: session);

  static Session of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SessionScope>()!.notifier!;

  static Session read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<SessionScope>()!.notifier!;
}
