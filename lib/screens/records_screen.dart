import 'package:material_ui/material_ui.dart';

import '../curriculum/misconceptions.dart';
import '../curriculum/units.dart';
import '../l10n/lang.dart';
import '../model/fraction.dart';
import '../state/session.dart';
import '../widgets/assistant.dart';
import '../widgets/avatar.dart';

/// The child's own records: stars, badges, streak, piggy bank, the Big
/// ideas shelf and the mistakes they have beaten.
class RecordsScreen extends StatelessWidget {
  const RecordsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = SessionScope.of(context);
    final p = s.progress;
    final levels = [for (final u in units) ...u.levels];
    final beaten = [for (final e in p.mc.entries) if (e.value.fixed && misconceptions[e.key] != null) e.key];
    return Scaffold(
      appBar: AppBar(title: Text(tr('My records', 'मेरे रिकॉर्ड'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Avatar(profile: s.current, size: 64),
              const SizedBox(width: 12),
              Expanded(child: Text(s.current.name, style: Theme.of(context).textTheme.headlineSmall)),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _stat('⭐', '${p.totalStars}', tr('stars', 'तारे')),
              _stat('🏅', '${p.badges.length}/${units.length}', tr('badges', 'बैज')),
              _stat('🔥', '${p.streak.current(s.now())}', tr('day streak', 'दिन लगातार')),
              _stat('🐷', rupees(p.piggy), tr('piggy bank', 'गुल्लक')),
              _stat('✅', '${levels.where((l) => s.passed(l.id)).length}/${levels.length}', tr('levels', 'स्तर')),
            ],
          ),
          if (p.streak.freezeAvailable(s.now()))
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(tr('🧊 Streak freeze ready: miss one day this week and your streak stays.', '🧊 स्ट्रीक फ़्रीज़ तैयार: इस हफ़्ते एक दिन छूटे तो भी स्ट्रीक बनी रहेगी।')),
            ),
          if (s.passed('M6'))
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(tr('Your piggy bank grows 5% each new week you keep your streak going.', 'हर नए हफ़्ते स्ट्रीक बनाए रखो तो गुल्लक 5% बढ़ती है।')),
            ),
          const SizedBox(height: 20),
          Text(tr('Mistakes I have beaten', 'ग़लतियाँ जिन्हें मैंने हराया'), style: Theme.of(context).textTheme.titleLarge),
          if (beaten.isEmpty)
            Text(tr('None yet. When you get 3 in a row right after a mistake, it shows here.', 'अभी कोई नहीं। ग़लती के बाद लगातार 3 सही करोगे तो यहाँ दिखेगा।')),
          for (final id in beaten) ListTile(leading: const Text('🏆'), title: Text(misconceptions[id]!.belief())),
          const SizedBox(height: 20),
          Text(tr('Big ideas shelf', 'बड़े विचार अलमारी'), style: Theme.of(context).textTheme.titleLarge),
          if (p.bigIdeas.isEmpty) Text(tr('Finish a level\'s practice to add its lesson here.', 'किसी स्तर का अभ्यास पूरा करो, उसका पाठ यहाँ आएगा।')),
          for (final l in levels)
            if (p.bigIdeas.contains(l.id))
              Card(
                child: ExpansionTile(
                  leading: const Text('💡'),
                  title: Text('${l.id} · ${l.title()}'),
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 8, 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: Text(stories[l.id]!.lesson(), style: const TextStyle(fontSize: 16))),
                          ReadAloudButton(id: 'idea${l.id}', text: stories[l.id]!.lesson()),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          const SizedBox(height: 20),
          Text(tr('Stars by level', 'स्तर अनुसार तारे'), style: Theme.of(context).textTheme.titleLarge),
          for (final u in units) ...[
            Padding(padding: const EdgeInsets.only(top: 8), child: Text(u.title(), style: const TextStyle(fontWeight: FontWeight.bold))),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                for (final l in u.levels)
                  Chip(label: Text('${l.id} ${'★' * s.starsOf(l.id)}${'☆' * (3 - s.starsOf(l.id))}')),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _stat(String icon, String value, String label) => Container(
    width: 104,
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(12)),
    child: Column(
      children: [
        Text(icon, style: const TextStyle(fontSize: 24)),
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    ),
  );
}
