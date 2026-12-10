import 'package:material_ui/material_ui.dart';

import '../curriculum/chapters.dart';
import '../curriculum/units.dart';
import '../l10n/lang.dart';
import '../widgets/assistant.dart';

/// Why · What · How for a unit: always one tap away on the map.
class GuideScreen extends StatelessWidget {
  final String unit;
  const GuideScreen({super.key, required this.unit});

  @override
  Widget build(BuildContext context) {
    final u = unitById(unit);
    return Scaffold(
      appBar: AppBar(
        title: Text(tr('${u.title()}: Why · What · How', '${u.title()}: क्यों · क्या · कैसे')),
        backgroundColor: Color(u.color),
        foregroundColor: Colors.white,
      ),
      body: ListView(padding: const EdgeInsets.all(16), children: [GuideBody(unit: unit)]),
    );
  }
}

class GuideBody extends StatelessWidget {
  final String unit;
  const GuideBody({super.key, required this.unit});

  @override
  Widget build(BuildContext context) {
    final c = chapters[unit]!;
    final g = c.guide;
    final text = Theme.of(context).textTheme;
    Widget section(String id, String icon, String title, String body) => Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(icon, style: const TextStyle(fontSize: 24)),
                const SizedBox(width: 8),
                Expanded(child: Text(title, style: text.titleLarge?.copyWith(fontWeight: FontWeight.bold))),
                ReadAloudButton(id: '$id$unit', text: '$title. $body'),
              ],
            ),
            const SizedBox(height: 6),
            Text(body, style: const TextStyle(fontSize: 16, height: 1.35)),
          ],
        ),
      ),
    );
    final how = g.how();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          color: Theme.of(context).colorScheme.tertiaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Text('❓ ${c.puzzle.story()} ${c.puzzle.question()}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          ),
        ),
        section('why', '🤔', tr('Why do we need it?', 'हमें इसकी ज़रूरत क्यों है?'), g.why()),
        section('what', '🔍', tr('What is it?', 'यह क्या है?'), g.what()),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text('🛠️', style: TextStyle(fontSize: 24)),
                    const SizedBox(width: 8),
                    Expanded(child: Text(tr('How do we do it?', 'हम इसे कैसे करें?'), style: text.titleLarge?.copyWith(fontWeight: FontWeight.bold))),
                    ReadAloudButton(id: 'how$unit', text: how.join(' ')),
                  ],
                ),
                const SizedBox(height: 6),
                for (var i = 0; i < how.length; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Text('${i + 1}. ${how[i]}', style: const TextStyle(fontSize: 16)),
                  ),
              ],
            ),
          ),
        ),
        section('ex', '✏️', tr('Example', 'उदाहरण'), g.example()),
      ],
    );
  }
}
