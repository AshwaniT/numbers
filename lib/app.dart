import 'package:material_ui/material_ui.dart';

import 'l10n/lang.dart';
import 'screens/home_screen.dart';
import 'screens/profile_picker_screen.dart';
import 'state/session.dart';

class NumbersApp extends StatefulWidget {
  /// Saved progress. When null (tests), a fresh in-memory session is used.
  final Session? session;
  const NumbersApp({super.key, this.session});

  @override
  State<NumbersApp> createState() => _NumbersAppState();
}

class _NumbersAppState extends State<NumbersApp> {
  late final Session _session = widget.session ?? Session();
  late final bool _pickFirst = _session.profiles.length > 1;

  static final _theme = ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1F7A8C)),
  );

  @override
  void dispose() {
    if (widget.session == null) _session.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SessionScope(
      session: _session,
      child: ListenableBuilder(
        listenable: _session,
        builder: (context, child) {
          // Questions, hints and screens follow the current player.
          appLanguage = _session.language;
          return MaterialApp(
            title: 'Interactive Maths',
            debugShowCheckedModeBanner: false,
            theme: _theme,
            home: child,
          );
        },
        child: _pickFirst ? const ProfilePickerScreen() : const HomeScreen(),
      ),
    );
  }
}
