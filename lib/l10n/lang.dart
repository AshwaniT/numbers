/// The languages the app can show. Each player picks one; a new player
/// starts with the phone's language if it is Hindi, else English.
enum AppLanguage {
  en('English'),
  hi('हिन्दी');

  /// The language's name in itself, for the picker.
  final String nativeName;
  const AppLanguage(this.nativeName);

  static AppLanguage fromCode(String? code) =>
      code == 'hi' ? AppLanguage.hi : AppLanguage.en;

  static AppLanguage forDevice(String languageCode) =>
      languageCode == 'hi' ? AppLanguage.hi : AppLanguage.en;
}

/// The current player's language. Set by the app whenever the player or
/// their language changes; questions are generated in it.
AppLanguage appLanguage = AppLanguage.en;

/// Picks the text for the current language. Every piece of child-facing
/// text goes through here, so English and Hindi always come as a pair.
String tr(String en, String hi) => appLanguage == AppLanguage.hi ? hi : en;
