import 'dart:convert';

import 'progress.dart';

/// One child on this phone: a first name or nickname, an avatar colour and
/// their own progress. No age or other personal data is kept.
class Profile {
  final String id;
  String name;
  int color;

  /// Built-in emoji picture, or null for the first letter of the name.
  String? picture;

  /// 'en' or 'hi', or null for the phone's language.
  String? language;
  Progress progress;

  Profile({
    required this.id,
    required this.name,
    this.color = 0,
    this.picture,
    this.language,
    Progress? progress,
  }) : progress = progress ?? Progress();

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'color': color,
    if (picture != null) 'picture': picture,
    if (language != null) 'lang': language,
    'progress': progress.toJson(),
  };

  factory Profile.fromJson(Map<String, Object?> j) => Profile(
    id: j['id'] as String,
    name: j['name'] as String,
    color: j['color'] as int? ?? 0,
    picture: j['picture'] as String?,
    language: switch (j['lang']) {
      'en' || 'hi' => j['lang'] as String,
      _ => null,
    },
    progress: Progress.fromJson((j['progress'] as Map).cast<String, Object?>()),
  );
}

/// Everything the app remembers, saved as one JSON blob with a schema
/// version: up to [maxProfiles] children and which one is playing.
class SaveData {
  static const int schemaVersion = 1;
  static const int maxProfiles = 4;
  static const int maxNameLength = 20;

  final List<Profile> profiles;
  String currentId;

  /// Read new screens aloud automatically (else only on the speaker button).
  bool autoVoice;

  SaveData(this.profiles, this.currentId, {this.autoVoice = false});

  factory SaveData.fresh() =>
      SaveData([Profile(id: 'p1', name: 'Player 1')], 'p1');

  Profile get current => profiles.firstWhere(
    (p) => p.id == currentId,
    orElse: () => profiles.first,
  );

  Profile? byId(String id) {
    for (final p in profiles) {
      if (p.id == id) return p;
    }
    return null;
  }

  String newId() {
    for (var n = 1; ; n++) {
      if (byId('p$n') == null) return 'p$n';
    }
  }

  String encode() => jsonEncode({
    'schemaVersion': schemaVersion,
    'current': currentId,
    'profiles': [for (final p in profiles) p.toJson()],
    if (autoVoice) 'autoVoice': true,
  });

  /// Reads a saved blob. Anything unreadable starts fresh (the caller backs
  /// the old blob up first).
  static (SaveData, bool ok) decode(String? blob) {
    if (blob == null || blob.isEmpty) return (SaveData.fresh(), true);
    try {
      final j = jsonDecode(blob) as Map<String, Object?>;
      if (j['schemaVersion'] != schemaVersion) throw const FormatException();
      final profiles = [
        for (final p in j['profiles'] as List)
          Profile.fromJson((p as Map).cast<String, Object?>()),
      ];
      final ids = profiles.map((p) => p.id).toSet();
      if (profiles.isEmpty ||
          profiles.length > maxProfiles ||
          ids.length != profiles.length) {
        throw const FormatException();
      }
      final cur = j['current'] as String?;
      return (
        SaveData(
          profiles,
          ids.contains(cur) ? cur! : profiles.first.id,
          autoVoice: j['autoVoice'] == true,
        ),
        true,
      );
    } on Object {
      return (SaveData.fresh(), false);
    }
  }
}
