import 'package:material_ui/material_ui.dart';

import '../audio/voice.dart';
import '../l10n/lang.dart';
import '../state/session.dart';

/// Numi, the owl who reads the problem, talks the child through the tool
/// and gives hints. Drawn with text only; every line can be read aloud.
class Assistant extends StatefulWidget {
  final String text;

  /// Stable id for read-aloud (so a second tap stops).
  final String id;
  final bool compact;
  const Assistant({super.key, required this.text, required this.id, this.compact = false});

  @override
  State<Assistant> createState() => _AssistantState();
}

class _AssistantState extends State<Assistant> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeSpeak());
  }

  @override
  void didUpdateWidget(Assistant old) {
    super.didUpdateWidget(old);
    if (old.text != widget.text) _maybeSpeak();
  }

  void _maybeSpeak() {
    if (!mounted) return;
    final s = SessionScope.read(context);
    if (s.autoVoice) Voice.say(widget.id, widget.text, s.language);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('🦉', style: TextStyle(fontSize: widget.compact ? 28 : 40)),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
            decoration: BoxDecoration(
              color: scheme.secondaryContainer,
              borderRadius: const BorderRadius.only(
                topRight: Radius.circular(16),
                bottomLeft: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    widget.text,
                    style: TextStyle(fontSize: widget.compact ? 15 : 17, height: 1.3),
                  ),
                ),
                ReadAloudButton(id: widget.id, text: widget.text),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// A speaker button that reads [text] aloud, or stops.
class ReadAloudButton extends StatelessWidget {
  final String id;
  final String text;
  const ReadAloudButton({super.key, required this.id, required this.text});

  @override
  Widget build(BuildContext context) {
    final lang = SessionScope.of(context).language;
    return ValueListenableBuilder<String?>(
      valueListenable: Voice.speaking,
      builder: (context, now, _) => IconButton(
        visualDensity: VisualDensity.compact,
        tooltip: now == id ? tr('Stop', 'रोको') : tr('Read aloud', 'पढ़कर सुनाओ'),
        icon: Icon(now == id ? Icons.stop_circle_outlined : Icons.volume_up_outlined),
        onPressed: () async {
          final ok = await Voice.toggle(id, text, lang);
          if (!ok && context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text(tr('This phone has no voice for this language.', 'इस फ़ोन में इस भाषा की आवाज़ नहीं है।')),
            ));
          }
        },
      ),
    );
  }
}
