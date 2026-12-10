import 'package:material_ui/material_ui.dart';

import '../l10n/lang.dart';
import 'assistant.dart';

/// New words a level introduces, each with its meaning. For numerator and
/// denominator it also points at the two numbers of 3/4.
class WordsCard extends StatelessWidget {
  final List<(String, String)> words;
  final String id;
  const WordsCard({super.key, required this.words, required this.id});

  @override
  Widget build(BuildContext context) {
    final speech = words.map((w) => '${w.$1}: ${w.$2}.').join(' ');
    return Card(
      key: const ValueKey('words'),
      color: Colors.indigo.shade50,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text('📖', style: TextStyle(fontSize: 24)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(tr('New words', 'नए शब्द'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
                ReadAloudButton(id: 'words$id', text: speech),
              ],
            ),
            if (id == 'F2') const _FractionParts(),
            for (final (word, meaning) in words)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text.rich(
                  TextSpan(children: [
                    TextSpan(text: '$word: ', style: const TextStyle(fontWeight: FontWeight.bold)),
                    TextSpan(text: meaning),
                  ]),
                  style: const TextStyle(fontSize: 16),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// 3 over 4 with arrows to "numerator" and "denominator".
class _FractionParts extends StatelessWidget {
  const _FractionParts();

  @override
  Widget build(BuildContext context) {
    const big = TextStyle(fontSize: 34, fontWeight: FontWeight.bold);
    Widget tag(String s, Color c) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(8)),
      child: Text(s, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Column(
            children: [
              const Text('3', style: big),
              Container(width: 36, height: 3, color: Colors.black87),
              const Text('4', style: big),
            ],
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                const Text('← '),
                tag(tr('numerator: pieces you have', 'अंश: तुम्हारे टुकड़े'), Colors.deepOrange),
              ]),
              const SizedBox(height: 22),
              Row(children: [
                const Text('← '),
                tag(tr('denominator: pieces in the whole', 'हर: पूरे के टुकड़े'), Colors.indigo),
              ]),
            ],
          ),
        ],
      ),
    );
  }
}
