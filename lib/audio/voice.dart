import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../l10n/lang.dart';

/// Reads text aloud with the phone's own text-to-speech, in English or
/// Hindi. No audio files; nothing is recorded or sent anywhere.
class Voice {
  Voice._();

  /// The id of the text being read now, or null.
  static final ValueNotifier<String?> speaking = ValueNotifier(null);

  /// Set by tests: gets what would be spoken, and nothing is spoken.
  static void Function(String text, AppLanguage language)? debugOnSpeak;

  /// Slower than normal, for children.
  static const double rate = 0.42;

  static FlutterTts? _tts;
  static final Map<AppLanguage, String?> _locale = {};

  static const _candidates = {
    AppLanguage.en: ['en-IN', 'en-GB', 'en-US'],
    AppLanguage.hi: ['hi-IN'],
  };

  static FlutterTts _make() {
    final t = FlutterTts();
    t.setCompletionHandler(() => speaking.value = null);
    t.setCancelHandler(() => speaking.value = null);
    t.setErrorHandler((_) => speaking.value = null);
    return t;
  }

  static Future<String?> _localeFor(AppLanguage language) async {
    if (_locale.containsKey(language)) return _locale[language];
    final tts = _tts ??= _make();
    String? found;
    for (final l in _candidates[language]!) {
      try {
        if (await tts.isLanguageAvailable(l) == true) {
          found = l;
          break;
        }
      } on Object {
        // Try the next one.
      }
    }
    return _locale[language] = found ?? (language == AppLanguage.en ? 'en-US' : null);
  }

  /// Reads [text], or stops if [id] is already being read.
  static Future<bool> toggle(String id, String text, AppLanguage language) async {
    if (speaking.value == id) {
      await stop();
      return true;
    }
    return say(id, text, language);
  }

  /// Reads [text] now, replacing anything being read.
  static Future<bool> say(String id, String text, AppLanguage language) async {
    await stop();
    final spy = debugOnSpeak;
    if (spy != null) {
      speaking.value = id;
      spy(forSpeech(text, language), language);
      return true;
    }
    try {
      final locale = await _localeFor(language);
      if (locale == null) return false;
      final tts = _tts ??= _make();
      await tts.setLanguage(locale);
      await tts.setSpeechRate(rate);
      speaking.value = id;
      await tts.speak(forSpeech(text, language));
      return true;
    } on Object {
      speaking.value = null;
      return false;
    }
  }

  static Future<void> stop() async {
    speaking.value = null;
    if (debugOnSpeak != null) return;
    try {
      await _tts?.stop();
    } on Object {
      // Nothing to stop.
    }
  }

  /// Signs a speech engine would read badly, said in words.
  @visibleForTesting
  static String forSpeech(String text, AppLanguage language) {
    final hi = language == AppLanguage.hi;
    var s = text
        .replaceAll('×', hi ? ' गुणा ' : ' times ')
        .replaceAll('÷', hi ? ' भाग ' : ' divided by ')
        .replaceAll('−', hi ? ' घटा ' : ' minus ')
        .replaceAll('₹', hi ? ' रुपये ' : ' rupees ')
        .replaceAll('%', hi ? ' प्रतिशत' : ' percent')
        .replaceAll('→', ', ')
        .replaceAll('·', ', ');
    // 3/4 → "3 over 4" so it is not read as a date.
    s = s.replaceAllMapped(RegExp(r'(\d+)/(\d+)'),
        (m) => hi ? '${m[2]} में से ${m[1]}' : '${m[1]} over ${m[2]}');
    return s.replaceAll(RegExp(r'\s+'), ' ').trim();
  }
}
