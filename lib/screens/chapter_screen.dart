import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../curriculum/chapters.dart';
import '../curriculum/misconceptions.dart';
import '../curriculum/units.dart';
import '../l10n/lang.dart';
import '../state/session.dart';
import '../widgets/assistant.dart';
import '../widgets/question_view.dart';
import 'guide_screen.dart';

/// A chapter's opening (Problem → Explore → what it solves) or, with
/// [closing], its end: the same puzzle again with an answer and a reason,
/// the locked-in guess beside it, then the Why · What · How lesson.
class ChapterScreen extends StatefulWidget {
  final String unit;
  final bool closing;
  const ChapterScreen({super.key, required this.unit, this.closing = false});

  @override
  State<ChapterScreen> createState() => _ChapterScreenState();
}

enum _Stage { problem, explore, solved, reason, result }

class _ChapterScreenState extends State<ChapterScreen> {
  late final Chapter _c = chapters[widget.unit]!;
  late final _explore = [for (final q in _c.explore()) q.shuffled(Random())];
  late _Stage _stage = _Stage.problem;
  int _step = 0;
  int? _pick;
  int? _reason;

  @override
  Widget build(BuildContext context) {
    final u = unitById(widget.unit);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.closing ? tr('${u.title()}: the lesson', '${u.title()}: पाठ') : tr('${u.title()}: the problem', '${u.title()}: सवाल')),
        backgroundColor: Color(u.color),
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [_stepper(), const SizedBox(height: 12), ..._body()],
        ),
      ),
    );
  }

  /// Problem → Explore → Practice → Lesson, with this screen's place lit.
  Widget _stepper() {
    final names = [tr('Problem', 'सवाल'), tr('Explore', 'खोजो'), tr('Practice', 'अभ्यास'), tr('Lesson', 'पाठ')];
    final at = widget.closing ? 3 : (_stage == _Stage.problem ? 0 : 1);
    return Row(
      children: [
        for (var i = 0; i < 4; i++)
          Expanded(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: i <= at ? Theme.of(context).colorScheme.primary : Colors.grey.shade300,
                  child: Text('${i + 1}', style: TextStyle(color: i <= at ? Colors.white : Colors.black54, fontSize: 13)),
                ),
                Text(names[i], style: TextStyle(fontSize: 12, fontWeight: i == at ? FontWeight.bold : FontWeight.normal)),
              ],
            ),
          ),
      ],
    );
  }

  List<Widget> _body() {
    final s = SessionScope.of(context);
    final why = s.progress.whyOf(widget.unit);
    final pz = _c.puzzle;
    switch (_stage) {
      case _Stage.problem:
        return [
          Assistant(id: 'story${widget.unit}', text: '${pz.story()} ${pz.question()}'),
          const SizedBox(height: 16),
          if (widget.closing && why.guess != null)
            Text(tr('Before the unit you guessed: ${pz.options()[why.guess!]}', 'इकाई से पहले तुम्हारा अनुमान: ${pz.options()[why.guess!]}'),
                style: const TextStyle(fontStyle: FontStyle.italic)),
          Text(pz.question(), style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          _options(pz.options()),
          const SizedBox(height: 16),
          FilledButton(
            key: const ValueKey('lockIn'),
            onPressed: _pick == null
                ? null
                : () {
                    if (widget.closing) {
                      setState(() => _stage = _Stage.reason);
                    } else {
                      s.lockGuess(widget.unit, _pick!);
                      setState(() => _stage = _Stage.explore);
                    }
                  },
            child: Text(widget.closing ? tr('That is my answer', 'यह मेरा उत्तर है') : tr('Lock in my guess', 'मेरा अनुमान पक्का करो')),
          ),
          if (!widget.closing)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                tr('No score here — just guess. We will come back to it at the end.', 'यहाँ अंक नहीं — बस अनुमान लगाओ। अंत में इस पर वापस आएँगे।'),
                textAlign: TextAlign.center,
              ),
            ),
        ];
      case _Stage.explore:
        return [
          Assistant(
            id: 'exploreIntro${widget.unit}$_step',
            text: tr('Let\'s use the tool to see what is really going on.', 'चलो टूल से देखें कि असल में क्या हो रहा है।'),
            compact: true,
          ),
          const SizedBox(height: 12),
          QuestionView(
            key: ValueKey('explore$_step'),
            q: _explore[_step],
            mode: QMode.explore,
            onAnswered: (_) {},
            onNext: () => setState(() {
              if (_step + 1 < _explore.length) {
                _step++;
              } else {
                _stage = _Stage.solved;
              }
            }),
          ),
        ];
      case _Stage.solved:
        return [
          Assistant(id: 'solved${widget.unit}', text: _c.solved()),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                tr('Your guess was: ${pz.options()[why.guess ?? 0]}. Keep it in mind — after the practice you will solve it again and explain why.',
                    'तुम्हारा अनुमान था: ${pz.options()[why.guess ?? 0]}। इसे याद रखो — अभ्यास के बाद इसे फिर हल करोगे और कारण बताओगे।'),
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            key: const ValueKey('startPractice'),
            onPressed: () {
              s.markExplored(widget.unit);
              Navigator.pop(context);
            },
            icon: const Icon(Icons.play_arrow),
            label: Text(tr('Start practising', 'अभ्यास शुरू करो')),
          ),
          TextButton(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => GuideScreen(unit: widget.unit))),
            child: Text(tr('Why · What · How', 'क्यों · क्या · कैसे')),
          ),
        ];
      case _Stage.reason:
        return [
          Text(tr('You said: ${pz.options()[_pick!]}. Why?', 'तुमने कहा: ${pz.options()[_pick!]}। क्यों?'), style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          _reasons(pz.reasons()),
          const SizedBox(height: 16),
          FilledButton(
            key: const ValueKey('reasonDone'),
            onPressed: _reason == null
                ? null
                : () {
                    final right = _pick == pz.answer, reason = _reason == pz.reason;
                    s.closeWhy(widget.unit, answerRight: right, reasonRight: reason, mc: reason ? null : pz.reasonMc[_reason]);
                    setState(() => _stage = _Stage.result);
                  },
            child: Text(tr('Check', 'जाँचो')),
          ),
        ];
      case _Stage.result:
        final right = _pick == pz.answer, reason = _reason == pz.reason;
        final mc = reason ? null : pz.reasonMc[_reason];
        final msg = !right
            ? tr('Not quite: the answer is ${pz.options()[pz.answer]}, because ${pz.reasons()[pz.reason].toLowerCase()}.',
                'अभी नहीं: उत्तर ${pz.options()[pz.answer]} है, क्योंकि ${pz.reasons()[pz.reason]}।')
            : reason
                ? tr('Yes! Right answer and the right reason. 🎉', 'हाँ! सही उत्तर और सही कारण। 🎉')
                : tr('Right answer, but that reason doesn\'t work — a lucky guess! The real reason: ${pz.reasons()[pz.reason].toLowerCase()}.',
                    'उत्तर सही, पर कारण ठीक नहीं — तुक्का लगा! असली कारण: ${pz.reasons()[pz.reason]}।');
        return [
          Row(
            children: [
              Expanded(child: _compare(tr('Before', 'पहले'), why.guess == null ? '—' : pz.options()[why.guess!])),
              const Icon(Icons.arrow_forward),
              Expanded(child: _compare(tr('Now', 'अब'), pz.options()[_pick!])),
            ],
          ),
          const SizedBox(height: 12),
          Assistant(id: 'closing${widget.unit}', text: [msg, if (mc != null) misconceptions[mc]!.feedback()].join(' ')),
          const SizedBox(height: 20),
          Text(tr('The lesson', 'पाठ'), style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          GuideBody(unit: widget.unit),
          const SizedBox(height: 16),
          if (!reason || !right)
            OutlinedButton(
              onPressed: () => setState(() {
                _stage = _Stage.problem;
                _pick = null;
                _reason = null;
              }),
              child: Text(tr('Try the puzzle again', 'पहेली फिर करो')),
            ),
          FilledButton(onPressed: () => Navigator.pop(context), child: Text(tr('Back to the map', 'नक्शे पर वापस'))),
        ];
    }
  }

  Widget _compare(String title, String value) => Card(
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Column(children: [Text(title), Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold))]),
    ),
  );

  Widget _options(List<String> opts) => Column(
    children: [
      for (var i = 0; i < opts.length; i++)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: ChoiceChip(
            key: ValueKey('pz$i'),
            label: SizedBox(width: double.infinity, child: Text(opts[i], style: const TextStyle(fontSize: 18))),
            selected: _pick == i,
            onSelected: (_) => setState(() => _pick = i),
          ),
        ),
    ],
  );

  Widget _reasons(List<String> rs) => Column(
    children: [
      for (var i = 0; i < rs.length; i++)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: ChoiceChip(
            key: ValueKey('rs$i'),
            label: SizedBox(width: double.infinity, child: Text(rs[i], style: const TextStyle(fontSize: 16))),
            selected: _reason == i,
            onSelected: (_) => setState(() => _reason = i),
          ),
        ),
    ],
  );
}
