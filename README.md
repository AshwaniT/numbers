# Numbers

An offline Android app (Flutter) that teaches children aged 8–11 that whole
numbers, fractions, decimals and percentages are one connected system, with
Indian money (₹ and paise) woven in. Standalone; no shared code with the
Spike Abacus app.

**The one idea:** every number is an amount of a whole. Fractions, decimals
and percents are three ways of writing the same amount.

## Problem first

Every chapter (unit) and every level starts with a real problem, not a rule:

| Step | Chapter (unit) | Level |
|---|---|---|
| 1. Problem (why) | A puzzle; the child locks in a guess (not scored) | An everyday problem the idea solves |
| 2. Explore (what) | Solve the puzzle on the tool; see what the idea solves | Try it on the tool with Numi the owl guiding |
| 3. Practice | The unit's levels and a boss round | 5 questions, two-step hints, retry |
| 4. Lesson (how) | Back to the puzzle: answer + reason, guess shown beside it, then Why · What · How | The rule in words, saved to the Big ideas shelf; then the 5-question challenge |

Why · What · How stays one tap away on every unit card.

## What's in it

- 5 units + a money thread, 37 levels (W1–W3, F1–F10, D1–D8, P1–P6, C1–C4, M1–M6).
- Tools drawn in code: chocolate bar (cut, split, shade), 10×10 grid, zoom
  number line, frogs on stones, counters, money tray, place chart, readout strip.
- Misconceptions MC1–MC12: each generator predicts the wrong answers children
  give; feedback shows the tool proving the mistake wrong.
- "How sure?" taps, spot-the-mistake, answer + reason in closing puzzles.
- Up to 4 player profiles; English and Hindi per player; read-aloud with the
  phone's own text-to-speech (auto or on tap).
- Records: stars, unit badges, streak with weekly freeze, piggy bank (grows 5%
  a week from M6), themes every 10 stars, Big ideas shelf, mistakes beaten.
- Parent screen behind a maths gate: misconception report ("2 of the last 3
  wrong"), Why puzzles before → after, time played, unlock all, reset.
- Test out of any locked level (5 of 5 = 2 stars); mixed review from level 3.
- Exact maths only: integer fractions, paise, hundredths. No `double` checks.

## Commands

```
flutter analyze
flutter test
flutter run
flutter build appbundle --release
```
