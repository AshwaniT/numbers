import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../curriculum/chapters.dart';
import '../curriculum/misconceptions.dart';
import '../curriculum/units.dart';
import '../l10n/lang.dart';
import '../state/session.dart';

/// For parents, behind a small maths gate: the misconception report (the
/// main thing a parent sees, above stars), the Why puzzles, time played,
/// unlock all and reset.
class ParentScreen extends StatefulWidget {
  const ParentScreen({super.key});

  @override
  State<ParentScreen> createState() => _ParentScreenState();
}

class _ParentScreenState extends State<ParentScreen> {
  final _r = Random();
  late int _a = 6 + _r.nextInt(4), _b = 6 + _r.nextInt(4);
  final _ctrl = TextEditingController();
  bool _open = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr('For parents', 'माता-पिता के लिए'))),
      body: _open ? _report(context) : _gate(),
    );
  }

  Widget _gate() => Padding(
    padding: const EdgeInsets.all(24),
    child: Column(
      children: [
        Text(tr('Grown-ups only. What is $_a × $_b?', 'केवल बड़ों के लिए। $_a × $_b कितना है?'), style: const TextStyle(fontSize: 20)),
        const SizedBox(height: 12),
        TextField(
          key: const ValueKey('gate'),
          controller: _ctrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(border: OutlineInputBorder()),
          onSubmitted: (_) => _try(),
        ),
        const SizedBox(height: 12),
        FilledButton(key: const ValueKey('gateGo'), onPressed: _try, child: Text(tr('Open', 'खोलो'))),
      ],
    ),
  );

  void _try() {
    if (int.tryParse(_ctrl.text.trim()) == _a * _b) {
      setState(() => _open = true);
    } else {
      setState(() {
        _a = 6 + _r.nextInt(4);
        _b = 6 + _r.nextInt(4);
        _ctrl.clear();
      });
    }
  }

  Widget _report(BuildContext context) {
    final s = SessionScope.of(context);
    final p = s.progress;
    final hit = [
      for (final e in p.mc.entries)
        if (misconceptions[e.key] != null && (e.value.hits > 0 || e.value.sureWrong > 0)) e,
    ]..sort((a, b) => b.value.hits.compareTo(a.value.hits));
    final mins = s.secondsThisWeek() ~/ 60;
    final text = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(tr('${s.current.name}: mistakes to watch', '${s.current.name}: ध्यान देने वाली ग़लतियाँ'), style: text.titleLarge),
        const SizedBox(height: 4),
        Text(tr('Each line is a known misconception, how often it came up, and the last 3 similar questions.',
            'हर पंक्ति एक जानी-पहचानी ग़लतफ़हमी है, कितनी बार आई, और पिछले 3 मिलते-जुलते सवाल।')),
        if (hit.isEmpty)
          Padding(padding: const EdgeInsets.all(12), child: Text(tr('No misconceptions seen yet.', 'अभी कोई ग़लतफ़हमी नहीं दिखी।'))),
        for (final e in hit)
          Card(
            child: ListTile(
              leading: Text(e.value.fixed ? '✅' : (e.value.recentWrong >= 2 ? '⚠️' : '🔸'), style: const TextStyle(fontSize: 22)),
              title: Text('${e.value.fixed ? tr('Fixed: ', 'सुधरा: ') : tr('Still: ', 'अब भी: ')}${misconceptions[e.key]!.belief()} (${e.key})'),
              subtitle: Text([
                tr('Seen ${e.value.hits}×', '${e.value.hits} बार'),
                if (e.value.recent.isNotEmpty)
                  tr('${e.value.recentWrong} of the last ${e.value.recent.length} wrong', 'पिछले ${e.value.recent.length} में से ${e.value.recentWrong} ग़लत'),
                if (e.value.sureWrong > 0)
                  tr('sure but wrong ${e.value.sureWrong}× — likely a firm belief', '${e.value.sureWrong} बार पक्का पर ग़लत — शायद पक्की धारणा'),
              ].join(' · ')),
            ),
          ),
        const SizedBox(height: 16),
        Text(tr('Why puzzles (before → after)', 'क्यों पहेलियाँ (पहले → बाद)'), style: text.titleLarge),
        for (final u in units)
          ListTile(
            dense: true,
            title: Text(u.title()),
            subtitle: Text(_whyLine(p.whyOf(u.id).guess, p.whyOf(u.id).result, u.id)),
          ),
        const SizedBox(height: 16),
        Text(tr('This week: $mins minutes played · ${p.totalStars} stars · ${p.badges.length} badges',
            'इस हफ़्ते: $mins मिनट · ${p.totalStars} तारे · ${p.badges.length} बैज'), style: text.titleMedium),
        const SizedBox(height: 16),
        SwitchListTile(
          key: const ValueKey('unlockAll'),
          title: Text(tr('Unlock every level', 'सभी स्तर खोलो')),
          value: p.unlockAll,
          onChanged: (v) => s.unlockAll = v,
        ),
        ListTile(
          leading: const Icon(Icons.restart_alt, color: Colors.red),
          title: Text(tr('Reset ${s.current.name}\'s progress', '${s.current.name} की प्रगति मिटाओ')),
          onTap: () async {
            final ok = await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                title: Text(tr('Reset progress?', 'प्रगति मिटाएँ?')),
                content: Text(tr('Stars, badges, piggy bank and records for this player will be cleared. This cannot be undone.',
                    'इस खिलाड़ी के तारे, बैज, गुल्लक और रिकॉर्ड मिट जाएँगे। यह वापस नहीं होगा।')),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(tr('Cancel', 'रद्द करो'))),
                  FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(tr('Reset', 'मिटाओ'))),
                ],
              ),
            );
            if (ok == true) s.resetCurrent();
          },
        ),
        const SizedBox(height: 12),
        Text(tr('Interactive Maths works fully offline. No account, ads, network or data collection.',
            'Interactive Maths पूरी तरह ऑफ़लाइन है। कोई खाता, विज्ञापन, नेटवर्क या डेटा संग्रह नहीं।'), style: text.bodySmall),
      ],
    );
  }

  String _whyLine(int? guess, int result, String unit) {
    final opts = chapters[unit]!.puzzle.options();
    final g = guess == null ? tr('not started', 'शुरू नहीं') : tr('guessed ${opts[guess]}', 'अनुमान ${opts[guess]}');
    final r = switch (result) {
      2 => tr('answer and reason right', 'उत्तर और कारण सही'),
      1 => tr('right answer, wrong reason (lucky guess)', 'उत्तर सही, कारण ग़लत (तुक्का)'),
      -1 => tr('answer wrong at the end', 'अंत में उत्तर ग़लत'),
      _ => tr('closing puzzle not done', 'अंतिम पहेली बाक़ी'),
    };
    return '$g → $r';
  }
}
