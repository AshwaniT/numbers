import 'package:material_ui/material_ui.dart';

import '../l10n/lang.dart';

/// Bar flavours, grid colours and tray styles. One more opens every 10
/// stars (see `themesOpen`).
class BarFlavour {
  final String Function() name;
  final Color fill, empty, line;
  const BarFlavour(this.name, this.fill, this.empty, this.line);
}

final List<BarFlavour> barFlavours = [
  BarFlavour(() => tr('Milk chocolate', 'मिल्क चॉकलेट'), const Color(0xFF8B5A2B), const Color(0xFFF3E6D8), const Color(0xFF4E2F14)),
  BarFlavour(() => tr('Dark chocolate', 'डार्क चॉकलेट'), const Color(0xFF4A2A18), const Color(0xFFEDE3DA), const Color(0xFF24130A)),
  BarFlavour(() => tr('Strawberry', 'स्ट्रॉबेरी'), const Color(0xFFE0607E), const Color(0xFFFCE8EE), const Color(0xFF8E2A43)),
  BarFlavour(() => tr('Mint', 'पुदीना'), const Color(0xFF3FA383), const Color(0xFFE3F5EF), const Color(0xFF1C5E49)),
  BarFlavour(() => tr('White chocolate', 'व्हाइट चॉकलेट'), const Color(0xFFE8CF9A), const Color(0xFFFFFAF0), const Color(0xFF8C7344)),
];

final List<(String Function(), Color)> gridColours = [
  (() => tr('Blue', 'नीला'), const Color(0xFF2F6FD6)),
  (() => tr('Orange', 'नारंगी'), const Color(0xFFEF7D22)),
  (() => tr('Purple', 'बैंगनी'), const Color(0xFF7E57C2)),
  (() => tr('Green', 'हरा'), const Color(0xFF2E9E57)),
  (() => tr('Red', 'लाल'), const Color(0xFFD64545)),
];

final List<(String Function(), Color)> trayStyles = [
  (() => tr('Wood', 'लकड़ी'), const Color(0xFFC79A63)),
  (() => tr('Blue cloth', 'नीला कपड़ा'), const Color(0xFF5C7FB8)),
  (() => tr('Green felt', 'हरा फ़ेल्ट'), const Color(0xFF3E8E5E)),
  (() => tr('Red velvet', 'लाल मख़मल'), const Color(0xFFA83A4A)),
  (() => tr('Gold', 'सुनहरा'), const Color(0xFFD4AF37)),
];

/// Colour cue for each note and coin (stylised, not replicas).
Color moneyColour(int paise) => switch (paise) {
  50000 => const Color(0xFF8E8E7A),
  20000 => const Color(0xFFF2B33D),
  10000 => const Color(0xFFA48BD1),
  5000 => const Color(0xFF59B8C9),
  2000 => const Color(0xFF9CC45A),
  1000 => const Color(0xFFB07A4F),
  _ => const Color(0xFFD9C27A),
};

/// Frog colours for the stones tool.
const List<Color> frogColours = [Color(0xFF2E9E57), Color(0xFFE0603A), Color(0xFF2F6FD6)];
