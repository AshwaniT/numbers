import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../curriculum/level.dart';
import '../curriculum/units.dart';
import '../l10n/lang.dart';
import '../state/session.dart';
import '../widgets/assistant.dart';
import '../widgets/question_view.dart';
import '../widgets/words_card.dart';
import 'guide_screen.dart';
import 'results_screen.dart';

enum LevelPhase { start, problem, explore, aha, practice, lesson, challengeIntro, challenge }

/// A level, problem first: Problem (why we need it) → Explore (try it on
/// the tool and see what it solves) → Practice (5, hints, retry) → Lesson
/// (the rule in words) → Challenge (5, no hints, pass = 4).
///
/// A test-out or a boss round goes straight to its challenge.
class LevelScreen extends StatefulWidget {
  final Level? level;
  final Unit? unit;
  final bool testOut;
  final int? seed;

  const LevelScreen({super.key, required Level this.level, this.testOut = false, this.seed}) : unit = null;
  const LevelScreen.boss({super.key, required Unit this.unit, this.seed})
    : level = null,
      testOut = false;

  @override
  State<LevelScreen> createState() => _LevelScreenState();
}

class _LevelScreenState extends State<LevelScreen> {
  late final Random _rng = Random(widget.seed ?? Random().nextInt(1 << 30));
  late LevelPhase _phase;
  /// The level's own try-it steps, or its first practice question.
  late final List<Question> _explore;
  int _exploreStep = 0;
  List<Question> _qs = const [];
  int _i = 0;
  int _right = 0;
  bool _hintsUsed = false;
  final Set<String> _seen = {};
  final Stopwatch _clock = Stopwatch()..start();

  bool get _boss => widget.unit != null;
  Level get _level => widget.level!;
  LevelStory? get _story => _boss ? null : stories[_level.id];

  @override
  void initState() {
    super.initState();
    final s = SessionScope.read(context);
    if (_boss) {
      _qs = s.boss(widget.unit!, _rng);
      _phase = LevelPhase.challenge;
    } else if (widget.testOut) {
      _qs = s.challenge(_level, _rng);
      _phase = LevelPhase.challenge;
    } else {
      _explore = [for (final q in _story?.explore?.call() ?? [_level.gen(Random(_level.id.hashCode), 0)]) q.shuffled(_rng)];
      _phase = s.progress.introSeen.contains(_level.id) ? LevelPhase.start : LevelPhase.problem;
    }
  }

  void _startPractice() {
    _seen.clear();
    final qs = <Question>[];
    for (var i = 0; qs.length < 5 && i < 30; i++) {
      final q = _level.gen(_rng, i);
      if (_seen.add(q.key)) qs.add(q);
    }
    setState(() {
      _qs = qs;
      _i = 0;
      _right = 0;
      _hintsUsed = false;
      _phase = LevelPhase.practice;
    });
  }

  void _startChallenge() {
    setState(() {
      _qs = SessionScope.read(context).challenge(_level, _rng, avoid: _seen);
      _i = 0;
      _right = 0;
      _phase = LevelPhase.challenge;
    });
  }

  void _answered(QResult r) {
    final s = SessionScope.read(context);
    s.recordAnswer(_qs[_i], right: r.right, mcHit: r.mc, sure: r.sure, seconds: _clock.elapsed.inSeconds);
    _clock
      ..reset()
      ..start();
    if (_phase == LevelPhase.practice && r.hinted) _hintsUsed = true;
    if (_phase == LevelPhase.challenge && r.right) _right++;
  }

  void _next() {
    if (_i + 1 < _qs.length) {
      setState(() => _i++);
      return;
    }
    if (_phase == LevelPhase.practice) {
      SessionScope.read(context).markIdea(_level.id);
      setState(() => _phase = LevelPhase.lesson);
      return;
    }
    final s = SessionScope.read(context);
    final outcome = _boss
        ? s.recordBoss(widget.unit!, _right, _qs.length)
        : s.recordLevel(_level, _right, _qs.length, hintsUsed: _hintsUsed, testOut: widget.testOut);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ResultsScreen(
          level: widget.level,
          unit: widget.unit,
          correct: _right,
          total: _qs.length,
          outcome: outcome,
          testOut: widget.testOut,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final u = _boss ? widget.unit! : unitById(_level.unit);
    final title = _boss
        ? tr('${u.title()}: boss round', '${u.title()}: बॉस राउंड')
        : '${_level.id} · ${_level.title()}${widget.testOut ? tr(' (test out)', ' (टेस्ट)') : ''}';
    return Scaffold(
      appBar: AppBar(title: Text(title), backgroundColor: Color(u.color), foregroundColor: Colors.white),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (!_boss && !widget.testOut) _stepper(),
            if (_phase == LevelPhase.practice || _phase == LevelPhase.challenge) _progress(),
            const SizedBox(height: 10),
            ..._body(),
          ],
        ),
      ),
    );
  }

  Widget _stepper() {
    final at = switch (_phase) {
      LevelPhase.start || LevelPhase.problem => 0,
      LevelPhase.explore || LevelPhase.aha => 1,
      LevelPhase.practice => 2,
      LevelPhase.lesson => 3,
      LevelPhase.challengeIntro || LevelPhase.challenge => 4,
    };
    final names = [tr('Problem', 'सवाल'), tr('Explore', 'खोजो'), tr('Practice', 'अभ्यास'), tr('Lesson', 'पाठ'), tr('Challenge', 'चुनौती')];
    return Row(
      children: [
        for (var i = 0; i < names.length; i++)
          Expanded(
            child: Column(
              children: [
                Container(
                  height: 6,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    color: i <= at ? Theme.of(context).colorScheme.primary : Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                Text(names[i], style: TextStyle(fontSize: 11, fontWeight: i == at ? FontWeight.bold : FontWeight.normal)),
              ],
            ),
          ),
      ],
    );
  }

  Widget _progress() => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Row(
      children: [
        Text(_phase == LevelPhase.practice ? tr('Practice', 'अभ्यास') : tr('Challenge', 'चुनौती'),
            style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(width: 8),
        Expanded(child: LinearProgressIndicator(value: (_i + 1) / _qs.length)),
        const SizedBox(width: 8),
        Text('${_i + 1}/${_qs.length}'),
      ],
    ),
  );

  List<Widget> _body() {
    final st = _story;
    switch (_phase) {
      case LevelPhase.start:
        return [
          Assistant(id: 'back${_level.id}', text: tr('Welcome back to ${_level.title()}!', '${_level.title()} में फिर से स्वागत!')),
          const SizedBox(height: 16),
          FilledButton(key: const ValueKey('fromProblem'), onPressed: () => setState(() => _phase = LevelPhase.problem), child: Text(tr('Start from the problem', 'सवाल से शुरू करो'))),
          const SizedBox(height: 8),
          OutlinedButton(key: const ValueKey('skipToPractice'), onPressed: _startPractice, child: Text(tr('Skip to practice', 'सीधे अभ्यास'))),
          const SizedBox(height: 8),
          TextButton(key: const ValueKey('skipToChallenge'), onPressed: _startChallenge, child: Text(tr('Straight to the challenge', 'सीधे चुनौती'))),
        ];
      case LevelPhase.problem:
        return [
          Text(tr('The problem', 'सवाल'), style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Assistant(id: 'problem${_level.id}', text: st!.problem()),
          const SizedBox(height: 16),
          Text(tr('What do you think? Keep your idea in your head — let\'s find out on the tool.',
              'तुम्हें क्या लगता है? अपना विचार याद रखो — चलो टूल पर पता करें।')),
          const SizedBox(height: 16),
          FilledButton.icon(
            key: const ValueKey('toExplore'),
            onPressed: () => setState(() => _phase = LevelPhase.explore),
            icon: const Icon(Icons.touch_app),
            label: Text(tr('Let\'s find out', 'चलो पता करें')),
          ),
        ];
      case LevelPhase.explore:
        return [
          Text(tr('Explore', 'खोजो'), style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          if (_explore.length > 1)
            Text(tr('Step ${_exploreStep + 1} of ${_explore.length}', 'चरण ${_exploreStep + 1} / ${_explore.length}')),
          QuestionView(
            key: ValueKey('explore$_exploreStep'),
            q: _explore[_exploreStep],
            mode: QMode.explore,
            onAnswered: (_) {},
            onNext: () {
              if (_exploreStep + 1 < _explore.length) {
                setState(() => _exploreStep++);
                return;
              }
              SessionScope.read(context).markIntro(_level.id);
              setState(() => _phase = LevelPhase.aha);
            },
          ),
        ];
      case LevelPhase.aha:
        return [
          Text(tr('What did it solve?', 'इससे क्या हल हुआ?'), style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Assistant(id: 'aha${_level.id}', text: st!.aha()),
          const SizedBox(height: 16),
          FilledButton(key: const ValueKey('toPractice'), onPressed: _startPractice, child: Text(tr('Now practise (5)', 'अब अभ्यास (5)'))),
        ];
      case LevelPhase.practice:
      case LevelPhase.challenge:
        return [
          QuestionView(
            key: ValueKey('${_phase.name}$_i'),
            q: _qs[_i],
            mode: _phase == LevelPhase.practice ? QMode.practice : QMode.challenge,
            onAnswered: _answered,
            onNext: _next,
          ),
        ];
      case LevelPhase.lesson:
        return [
          Text(tr('The lesson', 'पाठ'), style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Card(
            color: Colors.amber.shade50,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('💡', style: TextStyle(fontSize: 30)),
                  const SizedBox(width: 10),
                  Expanded(child: Text(st!.lesson(), style: const TextStyle(fontSize: 18, height: 1.35))),
                  ReadAloudButton(id: 'lesson${_level.id}', text: st.lesson()),
                ],
              ),
            ),
          ),
          if (st.words != null) WordsCard(words: st.words!(), id: _level.id),
          if (st.glimpse != null)
            Card(
              color: Colors.teal.shade50,
              child: Padding(padding: const EdgeInsets.all(12), child: Text('👀 ${st.glimpse!()}', style: const TextStyle(fontSize: 16))),
            ),
          Text(tr('Saved to your Big ideas shelf.', 'तुम्हारी बड़े विचार अलमारी में रखा गया।'), textAlign: TextAlign.center),
          TextButton(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => GuideScreen(unit: _level.unit))),
            child: Text(tr('Why · What · How for this chapter', 'इस अध्याय का क्यों · क्या · कैसे')),
          ),
          const SizedBox(height: 8),
          FilledButton(
            key: const ValueKey('toChallenge'),
            onPressed: () => setState(() => _phase = LevelPhase.challengeIntro),
            child: Text(tr('I\'m ready for the challenge', 'मैं चुनौती के लिए तैयार हूँ')),
          ),
        ];
      case LevelPhase.challengeIntro:
        return [
          Assistant(
            id: 'chIntro',
            text: tr('Challenge: 5 new questions, no hints. Get 4 right to pass. Take your time — there is no timer.',
                'चुनौती: 5 नए सवाल, कोई संकेत नहीं। पास होने के लिए 4 सही। आराम से करो — कोई घड़ी नहीं।'),
          ),
          const SizedBox(height: 16),
          FilledButton(key: const ValueKey('startChallenge'), onPressed: _startChallenge, child: Text(tr('Start', 'शुरू करो'))),
        ];
    }
  }
}
