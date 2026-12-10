import 'package:material_ui/material_ui.dart';

import '../l10n/lang.dart';
import '../state/session.dart';
import '../widgets/theme_colors.dart';

/// Language and voice for this player, plus themes earned with stars.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = SessionScope.of(context);
    final p = s.progress;
    final open = themesOpen(p.totalStars);
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(tr('Settings', 'सेटिंग्स'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(tr('Language', 'भाषा'), style: text.titleLarge),
          const SizedBox(height: 6),
          SegmentedButton<AppLanguage>(
            key: const ValueKey('language'),
            segments: [for (final l in AppLanguage.values) ButtonSegment(value: l, label: Text(l.nativeName))],
            selected: {s.language},
            onSelectionChanged: (v) => s.setLanguage(v.first),
          ),
          const SizedBox(height: 16),
          SwitchListTile(
            key: const ValueKey('autoVoice'),
            title: Text(tr('Read aloud automatically', 'अपने-आप पढ़कर सुनाओ')),
            subtitle: Text(tr('Numi the owl reads each problem and hint. Uses the phone\'s own voice; nothing is recorded.',
                'उल्लू नूमी हर सवाल और संकेत पढ़ता है। फ़ोन की अपनी आवाज़; कुछ रिकॉर्ड नहीं होता।')),
            value: s.autoVoice,
            onChanged: (v) => s.autoVoice = v,
          ),
          const Divider(height: 32),
          Text(tr('Themes', 'थीम'), style: text.titleLarge),
          Text(tr('A new one opens every 10 stars. You have ${p.totalStars} ⭐.', 'हर 10 तारों पर एक नई खुलती है। तुम्हारे पास ${p.totalStars} ⭐ हैं।')),
          const SizedBox(height: 10),
          Text(tr('Chocolate bar', 'चॉकलेट पट्टी'), style: text.titleMedium),
          Wrap(
            spacing: 6,
            children: [
              for (var i = 0; i < barFlavours.length; i++)
                ChoiceChip(
                  avatar: CircleAvatar(backgroundColor: barFlavours[i].fill),
                  label: Text(i < open ? barFlavours[i].name() : '🔒 ${i * 10}⭐'),
                  selected: p.barTheme == i,
                  onSelected: i < open ? (_) => s.setTheme(bar: i) : null,
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(tr('Grid colour', 'ग्रिड रंग'), style: text.titleMedium),
          Wrap(
            spacing: 6,
            children: [
              for (var i = 0; i < gridColours.length; i++)
                ChoiceChip(
                  avatar: CircleAvatar(backgroundColor: gridColours[i].$2),
                  label: Text(i < open ? gridColours[i].$1() : '🔒 ${i * 10}⭐'),
                  selected: p.gridTheme == i,
                  onSelected: i < open ? (_) => s.setTheme(grid: i) : null,
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(tr('Money tray', 'पैसों की ट्रे'), style: text.titleMedium),
          Wrap(
            spacing: 6,
            children: [
              for (var i = 0; i < trayStyles.length; i++)
                ChoiceChip(
                  avatar: CircleAvatar(backgroundColor: trayStyles[i].$2),
                  label: Text(i < open ? trayStyles[i].$1() : '🔒 ${i * 10}⭐'),
                  selected: p.trayTheme == i,
                  onSelected: i < open ? (_) => s.setTheme(tray: i) : null,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
