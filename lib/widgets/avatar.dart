import 'package:material_ui/material_ui.dart';

import '../state/save_data.dart';

const List<Color> avatarColors = [
  Color(0xFF2E7D6B),
  Color(0xFF6D4C9F),
  Color(0xFFB23A48),
  Color(0xFF1F7A8C),
  Color(0xFFEF7D22),
  Color(0xFF5D7A2E),
];

/// Built-in pictures (emoji): never a real photo.
const List<String> avatarPictures = ['🦊', '🐯', '🐼', '🐸', '🦁', '🐵', '🐧', '🦄', '🐢', '🚀', '⚽', '🌟'];

class Avatar extends StatelessWidget {
  final Profile profile;
  final double size;
  const Avatar({super.key, required this.profile, this.size = 48});

  @override
  Widget build(BuildContext context) {
    final c = avatarColors[profile.color % avatarColors.length];
    final pic = profile.picture;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: c, shape: BoxShape.circle),
      child: Text(
        pic ?? (profile.name.isEmpty ? '?' : profile.name.characters.first.toUpperCase()),
        style: TextStyle(fontSize: size * (pic == null ? 0.45 : 0.55), color: Colors.white, fontWeight: FontWeight.bold),
      ),
    );
  }
}
