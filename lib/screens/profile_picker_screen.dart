import 'package:material_ui/material_ui.dart';

import '../l10n/lang.dart';
import '../state/save_data.dart';
import '../state/session.dart';
import '../widgets/avatar.dart';
import 'home_screen.dart';

/// "Who is playing?" Up to 4 children, each with their own progress.
class ProfilePickerScreen extends StatelessWidget {
  const ProfilePickerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = SessionScope.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(tr('Who is playing?', 'कौन खेल रहा है?'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final p in s.profiles)
            Card(
              child: ListTile(
                key: ValueKey('profile${p.id}'),
                leading: Avatar(profile: p),
                title: Text(p.name, style: const TextStyle(fontSize: 20)),
                subtitle: Text('⭐ ${p.progress.totalStars}  🏅 ${p.progress.badges.length}'),
                trailing: IconButton(
                  icon: const Icon(Icons.edit),
                  tooltip: tr('Edit', 'बदलो'),
                  onPressed: () => _edit(context, p),
                ),
                onTap: () {
                  s.switchTo(p.id);
                  _goHome(context);
                },
              ),
            ),
          if (s.canAddProfile)
            OutlinedButton.icon(
              key: const ValueKey('addPlayer'),
              onPressed: () => _edit(context, null),
              icon: const Icon(Icons.person_add),
              label: Text(tr('Add a player', 'खिलाड़ी जोड़ो')),
            ),
        ],
      ),
    );
  }

  void _goHome(BuildContext context) {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    } else {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomeScreen()));
    }
  }

  Future<void> _edit(BuildContext context, Profile? p) async {
    final s = SessionScope.read(context);
    final ctrl = TextEditingController(text: p?.name ?? '');
    var colour = p?.color ?? s.profiles.length % avatarColors.length;
    String? pic = p?.picture;
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => AlertDialog(
          title: Text(p == null ? tr('New player', 'नया खिलाड़ी') : tr('Edit player', 'खिलाड़ी बदलो')),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  key: const ValueKey('name'),
                  controller: ctrl,
                  maxLength: SaveData.maxNameLength,
                  decoration: InputDecoration(labelText: tr('First name or nickname', 'पहला नाम या उपनाम')),
                ),
                Wrap(
                  spacing: 6,
                  children: [
                    for (var i = 0; i < avatarColors.length; i++)
                      GestureDetector(
                        onTap: () => set(() => colour = i),
                        child: CircleAvatar(
                          backgroundColor: avatarColors[i],
                          radius: 16,
                          child: colour == i ? const Icon(Icons.check, color: Colors.white, size: 18) : null,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: [
                    for (final e in avatarPictures)
                      ChoiceChip(label: Text(e, style: const TextStyle(fontSize: 20)), selected: pic == e, onSelected: (on) => set(() => pic = on ? e : null)),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            if (p != null && s.profiles.length > 1)
              TextButton(
                onPressed: () {
                  s.removeProfile(p.id);
                  Navigator.pop(ctx, false);
                },
                child: Text(tr('Remove', 'हटाओ'), style: const TextStyle(color: Colors.red)),
              ),
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(tr('Cancel', 'रद्द करो'))),
            FilledButton(key: const ValueKey('savePlayer'), onPressed: () => Navigator.pop(ctx, true), child: Text(tr('Save', 'सहेजो'))),
          ],
        ),
      ),
    );
    if (saved != true) return;
    final name = ctrl.text.trim().isEmpty ? tr('Player', 'खिलाड़ी') : ctrl.text;
    if (p == null) {
      s.addProfile(name, color: colour, picture: pic);
    } else {
      s.editProfile(p.id, name: name, color: colour, picture: pic, clearPicture: pic == null);
    }
  }
}
