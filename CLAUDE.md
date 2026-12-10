# Numbers

Offline Android app (Flutter) on fractions, decimals, percent and money for ages 8–11.
Spec: "Number System App — Curriculum & Product Spec" (Nov 30, 2026).

## Working style
- Android only. No network code, analytics or ads; the release manifest has no INTERNET permission.
- Keep `flutter analyze` clean and `flutter test` green.
- Never use `double` for answers: `Fraction` (lib/model/fraction.dart), integer paise.
- All child-facing text goes through `tr(en, hi)`.
- Problem first: every chapter and level runs Problem → Explore → Practice → Lesson.

## Folder structure
```
lib/
  model/fraction.dart        exact Fraction, parse, rupees
  l10n/lang.dart             AppLanguage, tr()
  curriculum/
    level.dart               Question, QKind, Visual, Level, Unit
    generators.dart          one seeded generator per level, with predicted mistakes
    units.dart               the 37 levels and each level's problem / aha / lesson
    chapters.dart            each unit's Why puzzle, explore steps, Why·What·How
    misconceptions.dart      MC1–MC12
  state/                     progress, profiles (save_data), session rules, store
  audio/voice.dart           text-to-speech read-aloud
  widgets/                   tools, painters, question view, assistant (Numi), visuals
  screens/                   home map, chapter, level, results, guide, records, parent, settings, profiles
test/                        model, curriculum, state, widgets
```
