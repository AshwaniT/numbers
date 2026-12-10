/// Calendar day as "yyyy-mm-dd" in local time.
String dayKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

DateTime _parseDay(String key) {
  final p = key.split('-').map(int.parse).toList();
  return DateTime.utc(p[0], p[1], p[2]);
}

int daysBetween(String a, String b) =>
    _parseDay(b).difference(_parseDay(a)).inDays;

/// The Monday that starts the week of [day].
String weekKey(String day) {
  final d = _parseDay(day);
  return dayKey(d.subtract(Duration(days: d.weekday - 1)));
}

/// Days in a row with at least one level finished. One missed day a week
/// is covered by a free streak freeze.
class Streak {
  int count;
  String? lastDay;
  String? freezeWeek;

  Streak({this.count = 0, this.lastDay, this.freezeWeek});

  bool _canFreeze(String missed) => freezeWeek != weekKey(missed);

  static String _dayAfter(String day) =>
      dayKey(_parseDay(day).add(const Duration(days: 1)));

  void recordPlay(DateTime now) {
    final today = dayKey(now);
    final last = lastDay;
    if (last == null) {
      count = 1;
    } else {
      final gap = daysBetween(last, today);
      if (gap <= 0) return;
      if (gap == 1) {
        count++;
      } else if (gap == 2 && _canFreeze(_dayAfter(last))) {
        freezeWeek = weekKey(_dayAfter(last));
        count++;
      } else {
        count = 1;
      }
    }
    lastDay = today;
  }

  int current(DateTime now) {
    final last = lastDay;
    if (last == null) return 0;
    final gap = daysBetween(last, dayKey(now));
    if (gap <= 1) return count;
    if (gap == 2 && _canFreeze(_dayAfter(last))) return count;
    return 0;
  }

  bool freezeAvailable(DateTime now) => freezeWeek != weekKey(dayKey(now));

  Map<String, Object?> toJson() =>
      {'count': count, 'lastDay': lastDay, 'freezeWeek': freezeWeek};

  factory Streak.fromJson(Map<String, Object?> j) => Streak(
    count: j['count'] as int? ?? 0,
    lastDay: j['lastDay'] as String?,
    freezeWeek: j['freezeWeek'] as String?,
  );
}

/// How a child does on one misconception.
class McStat {
  /// Times the child gave the wrong answer this misconception predicts.
  int hits;

  /// Times the child said "sure" and gave it.
  int sureWrong;

  /// Last results (true = right) on questions that invite it, newest last.
  List<bool> recent;

  McStat({this.hits = 0, this.sureWrong = 0, List<bool>? recent})
    : recent = recent ?? [];

  void record(bool right) {
    recent.add(right);
    if (recent.length > 3) recent.removeAt(0);
  }

  int get recentWrong => recent.where((r) => !r).length;

  /// Hit before, and the last 3 similar questions were all right.
  bool get fixed => hits > 0 && recent.length == 3 && recentWrong == 0;

  Map<String, Object?> toJson() =>
      {'h': hits, 's': sureWrong, 'r': [for (final b in recent) b ? 1 : 0]};

  factory McStat.fromJson(Map<String, Object?> j) => McStat(
    hits: j['h'] as int? ?? 0,
    sureWrong: j['s'] as int? ?? 0,
    recent: [for (final b in (j['r'] as List? ?? const [])) b == 1],
  );
}

/// The Why puzzle of one unit: the locked-in guess and the closing check.
class UnitWhy {
  int? guess;

  /// After the unit: 0 not yet, 1 right answer but wrong reason (lucky
  /// guess), 2 answer and reason right, -1 answer wrong.
  int result;
  bool explored;

  UnitWhy({this.guess, this.result = 0, this.explored = false});

  Map<String, Object?> toJson() =>
      {'g': guess, 'r': result, if (explored) 'e': 1};

  factory UnitWhy.fromJson(Map<String, Object?> j) => UnitWhy(
    guess: j['g'] as int?,
    result: j['r'] as int? ?? 0,
    explored: j['e'] == 1,
  );
}

/// One child's progress. Saved inside the profile as JSON.
class Progress {
  /// Best stars per level id (0–3).
  final Map<String, int> stars;

  /// Units whose boss round was passed (badges).
  final Set<String> badges;

  /// Levels whose problem and try-it were seen (skippable after).
  final Set<String> introSeen;

  /// Lessons opened: the Big ideas shelf.
  final Set<String> bigIdeas;

  final Map<String, McStat> mc;
  final Map<String, UnitWhy> why;
  final Streak streak;

  /// Seconds played and answers per day (last 14 kept).
  final Map<String, List<int>> days;

  /// Play money in paise. Money levels add to it; it cannot be spent.
  int piggy;

  /// Week the piggy bank last grew 5%.
  String? piggyWeek;

  bool unlockAll;

  /// Theme picks (index into the theme lists).
  int barTheme, gridTheme, trayTheme;

  Progress({
    Map<String, int>? stars,
    Set<String>? badges,
    Set<String>? introSeen,
    Set<String>? bigIdeas,
    Map<String, McStat>? mc,
    Map<String, UnitWhy>? why,
    Streak? streak,
    Map<String, List<int>>? days,
    this.piggy = 0,
    this.piggyWeek,
    this.unlockAll = false,
    this.barTheme = 0,
    this.gridTheme = 0,
    this.trayTheme = 0,
  }) : stars = stars ?? {},
       badges = badges ?? {},
       introSeen = introSeen ?? {},
       bigIdeas = bigIdeas ?? {},
       mc = mc ?? {},
       why = why ?? {},
       streak = streak ?? Streak(),
       days = days ?? {};

  int get totalStars => stars.values.fold(0, (a, b) => a + b);

  UnitWhy whyOf(String unit) => why.putIfAbsent(unit, UnitWhy.new);

  McStat mcOf(String id) => mc.putIfAbsent(id, McStat.new);

  Map<String, Object?> toJson() => {
    'stars': stars,
    'badges': badges.toList(),
    'intro': introSeen.toList(),
    'ideas': bigIdeas.toList(),
    'mc': {for (final e in mc.entries) e.key: e.value.toJson()},
    'why': {for (final e in why.entries) e.key: e.value.toJson()},
    'streak': streak.toJson(),
    'days': days,
    'piggy': piggy,
    'piggyWeek': piggyWeek,
    'unlockAll': unlockAll,
    'themes': [barTheme, gridTheme, trayTheme],
  };

  factory Progress.fromJson(Map<String, Object?> j) {
    Set<String> strs(Object? o) => {for (final s in (o as List? ?? const [])) s as String};
    final themes = (j['themes'] as List?)?.cast<int>() ?? const [0, 0, 0];
    return Progress(
      stars: {
        for (final e in (j['stars'] as Map? ?? const {}).entries)
          e.key as String: (e.value as int).clamp(0, 3),
      },
      badges: strs(j['badges']),
      introSeen: strs(j['intro']),
      bigIdeas: strs(j['ideas']),
      mc: {
        for (final e in (j['mc'] as Map? ?? const {}).entries)
          e.key as String: McStat.fromJson((e.value as Map).cast<String, Object?>()),
      },
      why: {
        for (final e in (j['why'] as Map? ?? const {}).entries)
          e.key as String: UnitWhy.fromJson((e.value as Map).cast<String, Object?>()),
      },
      streak: Streak.fromJson((j['streak'] as Map? ?? const {}).cast<String, Object?>()),
      days: {
        for (final e in (j['days'] as Map? ?? const {}).entries)
          e.key as String: (e.value as List).cast<int>(),
      },
      piggy: j['piggy'] as int? ?? 0,
      piggyWeek: j['piggyWeek'] as String?,
      unlockAll: j['unlockAll'] == true,
      barTheme: themes.isNotEmpty ? themes[0] : 0,
      gridTheme: themes.length > 1 ? themes[1] : 0,
      trayTheme: themes.length > 2 ? themes[2] : 0,
    );
  }
}
