import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'l10n/lang.dart';
import 'state/session.dart';
import 'state/store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final session = await Session.load(
    DeviceProgressStore(),
    deviceLanguage: AppLanguage.forDevice(
      WidgetsBinding.instance.platformDispatcher.locale.languageCode,
    ),
  );
  runApp(NumbersApp(session: session));
}
