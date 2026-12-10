import 'package:material_ui/material_ui.dart';

import '../curriculum/level.dart';
import '../curriculum/units.dart';
import '../l10n/lang.dart';
import '../model/fraction.dart';
import '../state/session.dart';
import '../widgets/assistant.dart';
import 'chapter_screen.dart';
import 'level_screen.dart';

class ResultsScreen extends StatelessWidget {
  final Level? level;
  final Unit? unit;
  final int correct, total;
  final LevelOutcome outcome;
  final bool testOut;

  const ResultsScreen({
    super.key,
    this.level,
    this.unit,
    required this.correct,
    required this.total,
    required this.outcome,
    this.testOut = false,
  });

  /// The next level in this unit, if any.
  Level? get _next {
    final l = level;
    if (l == null) return null;
    final u = unitById(l.unit);
    final i = u.levels.indexOf(l);
    return i + 1 < u.levels.length ? u.levels[i + 1] : null;
  }

  @override
  Widget build(BuildContext context) {
    final o = outcome;
    final String msg;
    if (unit != null) {
      msg = o.passed
          ? tr('You beat the boss! 🏅 Now go back to the chapter\'s problem and explain why.',
              'तुमने बॉस को हरा दिया! 🏅 अब अध्याय के सवाल पर वापस जाओ और कारण बताओ।')
          : tr('$correct of $total. You need ${passMark(total)}. Have another go!', '$total में से $correct। ${passMark(total)} चाहिए। फिर कोशिश करो!');
    } else if (testOut) {
      msg = o.passed
          ? tr('5 of 5 — tested out! Marked done with 2 stars.', '5 में से 5 — टेस्ट पास! 2 तारों के साथ पूरा।')
          : tr('$correct of $total. A test-out needs 5 of 5. Try the level from the start instead.',
              '$total में से $correct। टेस्ट के लिए 5 में से 5 चाहिए। स्तर शुरू से करो।');
    } else {
      msg = o.passed
          ? switch (o.stars) {
              3 => tr('Perfect, and no hints! ⭐⭐⭐', 'एकदम सही, बिना संकेत! ⭐⭐⭐'),
              2 => tr('5 of 5! ⭐⭐ Try practice with no hints for the third star.', '5 में से 5! ⭐⭐ तीसरे तारे के लिए बिना संकेत अभ्यास करो।'),
              _ => tr('Passed! ⭐ $correct of $total.', 'पास! ⭐ $total में से $correct।'),
            }
          : tr('$correct of $total — you need 4. The practice will help.', '$total में से $correct — 4 चाहिए। अभ्यास मदद करेगा।');
    }
    return Scaffold(
      appBar: AppBar(title: Text(o.passed ? tr('Well done!', 'शाबाश!') : tr('Keep going', 'लगे रहो'))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(child: Text(o.passed ? (unit != null ? '🏅' : '★' * o.stars) : '💪', style: TextStyle(fontSize: 64, color: Colors.amber.shade700))),
          const SizedBox(height: 12),
          Assistant(id: 'result', text: msg),
          const SizedBox(height: 12),
          if (o.piggyAdded > 0)
            Card(child: ListTile(leading: const Text('🐷', style: TextStyle(fontSize: 28)), title: Text(tr('${rupees(o.piggyAdded)} added to your piggy bank', 'गुल्लक में ${rupees(o.piggyAdded)} जुड़े')))),
          if (o.themeUnlocked)
            Card(child: ListTile(leading: const Text('🎨', style: TextStyle(fontSize: 28)), title: Text(tr('New theme unlocked! Pick it in Settings.', 'नई थीम खुली! सेटिंग्स में चुनो।')))),
          if (o.passed && o.streak > 0)
            Card(child: ListTile(leading: const Text('🔥', style: TextStyle(fontSize: 28)), title: Text(tr('${o.streak}-day streak', '${o.streak} दिन लगातार')))),
          const SizedBox(height: 16),
          if (unit != null && o.passed)
            FilledButton(
              key: const ValueKey('toLesson'),
              onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => ChapterScreen(unit: unit!.id, closing: true))),
              child: Text(tr('Back to the problem', 'सवाल पर वापस')),
            ),
          if (level != null && o.passed && _next != null)
            FilledButton(
              key: const ValueKey('nextLevel'),
              onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => LevelScreen(level: _next!))),
              child: Text(tr('Next: ${_next!.title()}', 'अगला: ${_next!.title()}')),
            ),
          if (level != null)
            OutlinedButton(
              onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => LevelScreen(level: level!))),
              child: Text(tr('Play this level again', 'यह स्तर फिर खेलो')),
            ),
          if (unit != null && !o.passed)
            OutlinedButton(
              onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => LevelScreen.boss(unit: unit!))),
              child: Text(tr('Try the boss again', 'बॉस फिर से')),
            ),
          TextButton(key: const ValueKey('toMap'), onPressed: () => Navigator.pop(context), child: Text(tr('Back to the map', 'नक्शे पर वापस'))),
        ],
      ),
    );
  }
}
