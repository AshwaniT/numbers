import 'package:material_ui/material_ui.dart';

import '../curriculum/level.dart';
import '../curriculum/units.dart';
import '../l10n/lang.dart';
import '../state/session.dart';
import '../widgets/avatar.dart';
import 'chapter_screen.dart';
import 'guide_screen.dart';
import 'level_screen.dart';
import 'parent_screen.dart';
import 'profile_picker_screen.dart';
import 'records_screen.dart';
import 'settings_screen.dart';

/// The map: each unit is a chapter that runs Problem → Explore → Practice
/// (its levels and boss) → Lesson, with a Why · What · How link.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = SessionScope.of(context);
    final p = s.progress;
    return Scaffold(
      appBar: AppBar(
        // Shrinks to fit beside the streak and stars on small phones.
        titleSpacing: 8,
        title: const FittedBox(fit: BoxFit.scaleDown, child: Text('Interactive Maths')),
        leading: Padding(
          padding: const EdgeInsets.all(6),
          child: InkWell(
            key: const ValueKey('who'),
            customBorder: const CircleBorder(),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfilePickerScreen())),
            child: Avatar(profile: s.current, size: 40),
          ),
        ),
        actions: [
          Center(child: Text('🔥 ${p.streak.current(s.now())}  ⭐ ${p.totalStars}  ', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600))),
          PopupMenuButton<int>(
            key: const ValueKey('menu'),
            onSelected: (i) {
              final page = switch (i) {
                0 => const RecordsScreen(),
                1 => const SettingsScreen(),
                _ => const ParentScreen(),
              };
              Navigator.push(context, MaterialPageRoute(builder: (_) => page));
            },
            itemBuilder: (_) => [
              PopupMenuItem(value: 0, child: Text(tr('My records', 'मेरे रिकॉर्ड'))),
              PopupMenuItem(value: 1, child: Text(tr('Settings', 'सेटिंग्स'))),
              PopupMenuItem(value: 2, child: Text(tr('For parents', 'माता-पिता के लिए'))),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 32),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 4, 4, 12),
            child: Text(
              tr('Hi ${s.current.name}! Every number is an amount of a whole.', 'नमस्ते ${s.current.name}! हर संख्या एक पूरे की मात्रा है।'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          for (final u in units) _UnitCard(u),
        ],
      ),
    );
  }
}

class _UnitCard extends StatelessWidget {
  final Unit u;
  const _UnitCard(this.u);

  @override
  Widget build(BuildContext context) {
    final s = SessionScope.of(context);
    final open = s.unitUnlocked(u);
    final started = s.chapterStarted(u);
    final colour = Color(u.color);
    final why = s.progress.whyOf(u.id);
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: colour,
            padding: const EdgeInsets.fromLTRB(16, 10, 4, 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${s.hasBadge(u.id) ? '🏅 ' : ''}${u.title()}',
                    style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
                TextButton(
                  key: ValueKey('guide${u.id}'),
                  style: TextButton.styleFrom(foregroundColor: Colors.white),
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => GuideScreen(unit: u.id))),
                  child: Text(tr('Why · What · How', 'क्यों · क्या · कैसे')),
                ),
              ],
            ),
          ),
          if (!open)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(tr('🔒 Pass the boss round before this to open it. Or test out of a level below.',
                  '🔒 इसे खोलने के लिए पिछला बॉस राउंड पास करो। या नीचे किसी स्तर का टेस्ट दो।')),
            ),
          // 1. Problem + 2. Explore
          _Step(
            key: ValueKey('problem${u.id}'),
            icon: '❓',
            title: tr('1 · The problem', '1 · सवाल'),
            subtitle: why.guess == null
                ? tr('Start here: a puzzle, then try it on the tool', 'यहाँ से शुरू करो: एक पहेली, फिर टूल पर आज़माओ')
                : (why.explored ? tr('Done — your guess is locked in', 'हो गया — तुम्हारा अनुमान दर्ज है') : tr('Now explore it on the tool', 'अब टूल पर आज़माओ')),
            done: why.explored,
            enabled: open,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ChapterScreen(unit: u.id))),
          ),
          // 3. Practice: the levels
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Text(tr('2 · Practice', '2 · अभ्यास'), style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final l in u.levels) _LevelChip(l, enabledUnit: open && started),
                _BossChip(u),
              ],
            ),
          ),
          // 4. Lesson
          _Step(
            key: ValueKey('lesson${u.id}'),
            icon: '💡',
            title: tr('3 · The lesson', '3 · पाठ'),
            subtitle: why.result == 0
                ? tr('After the boss: solve the problem again and say why', 'बॉस के बाद: सवाल फिर हल करो और कारण बताओ')
                : (why.result == 2 ? tr('Solved with the right reason ✔', 'सही कारण के साथ हल ✔') : tr('Try the reason again', 'कारण फिर से आज़माओ')),
            done: why.result == 2,
            enabled: s.lessonUnlocked(u),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ChapterScreen(unit: u.id, closing: true))),
          ),
          const SizedBox(height: 6),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  final String icon, title, subtitle;
  final bool done, enabled;
  final VoidCallback onTap;
  const _Step({super.key, required this.icon, required this.title, required this.subtitle, required this.done, required this.enabled, required this.onTap});

  @override
  Widget build(BuildContext context) => ListTile(
    enabled: enabled,
    leading: Text(enabled ? icon : '🔒', style: const TextStyle(fontSize: 26)),
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
    subtitle: Text(subtitle),
    trailing: done ? const Icon(Icons.check_circle, color: Colors.green) : const Icon(Icons.chevron_right),
    onTap: onTap,
  );
}

class _LevelChip extends StatelessWidget {
  final Level l;
  final bool enabledUnit;
  const _LevelChip(this.l, {required this.enabledUnit});

  @override
  Widget build(BuildContext context) {
    final s = SessionScope.of(context);
    final open = s.levelUnlocked(l);
    final stars = s.starsOf(l.id);
    return SizedBox(
      width: 104,
      child: Card(
        color: l.money ? Colors.amber.shade50 : null,
        child: InkWell(
          key: ValueKey('level${l.id}'),
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            if (open) {
              Navigator.push(context, MaterialPageRoute(builder: (_) => LevelScreen(level: l)));
            } else {
              _testOut(context, l);
            }
          },
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              children: [
                Text('${l.money ? '₹ ' : ''}${l.id}', style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(l.title(), textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)),
                const SizedBox(height: 2),
                Text(open ? ('★' * stars + '☆' * (3 - stars)) : '🔒', style: TextStyle(color: Colors.amber.shade800)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _testOut(BuildContext context, Level l) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr('${l.id} is locked', '${l.id} बंद है')),
        content: Text(tr('Already know it? Test out: get 5 of 5 on its challenge and it counts as done with 2 stars.',
            'पहले से आता है? टेस्ट दो: चुनौती में 5 में से 5 लाओ, तो 2 तारों के साथ पूरा माना जाएगा।')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(tr('Not now', 'अभी नहीं'))),
          FilledButton(
            key: const ValueKey('testOut'),
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.push(context, MaterialPageRoute(builder: (_) => LevelScreen(level: l, testOut: true)));
            },
            child: Text(tr('Test out', 'टेस्ट दो')),
          ),
        ],
      ),
    );
  }
}

class _BossChip extends StatelessWidget {
  final Unit u;
  const _BossChip(this.u);

  @override
  Widget build(BuildContext context) {
    final s = SessionScope.of(context);
    final open = s.bossUnlocked(u);
    return SizedBox(
      width: 104,
      child: Card(
        color: Colors.deepPurple.shade50,
        child: InkWell(
          key: ValueKey('boss${u.id}'),
          onTap: open ? () => Navigator.push(context, MaterialPageRoute(builder: (_) => LevelScreen.boss(unit: u))) : null,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              children: [
                const Text('👑', style: TextStyle(fontSize: 18)),
                Text(tr('Boss round', 'बॉस राउंड'), style: const TextStyle(fontSize: 12)),
                Text(s.hasBadge(u.id) ? '🏅' : (open ? '8 Qs' : '🔒')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
