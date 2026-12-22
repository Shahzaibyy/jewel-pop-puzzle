# Jewel Pop Puzzle

Offline-first 2D gem puzzle for Android, built with **Flutter + Flame**.
This repo is a production-style boilerplate: clean layering, a pure-Dart
rules engine, Flame rendering, Flutter UI, local persistence, ad/audio/
haptics abstractions, validated levels, tests and CI.

## Quick start

```bash
flutter create . --org com.zenithpulse --platforms=android --project-name jewel_pop   # once: adds android/
flutter pub get
flutter run
flutter test
dart run tool/validate_levels.dart
```

## Gameplay (example implementation)

Tap a free gem → it moves into the tray next to gems of the same color →
3 of a color pop. Clear the board and tray to win; a full tray loses.
Stones lock the gems under them; the hammer breaks one early, and a stone
breaks by itself when nothing else is free. Boosters: Hint, Undo, +4 Slots, Hammer.

## Project structure

```
lib/
  main.dart                 entry: bootstrap(JewelPopApp)
  bootstrap.dart            error handlers, orientation, builds AppServices
  app/                      app root, routes, DI (AppScope / AppServices)
  core/                     constants, theme, logger, shared widgets
  domain/                   PURE DART — no Flutter, no Flame
    puzzle/                 Gem, PuzzleState, PuzzleRules, PuzzleSession, events
    levels/                 LevelDef (JSON), LevelValidator, LevelSolver
    progression/            star rating, coin rewards, gem collection
  data/                     storage abstraction, models, repositories, ProgressController
  services/                 audio, haptics, ads, analytics (interfaces + safe defaults)
  game/                     Flame: JewelPopGame, GameController bridge, components, layout
  features/                 Flutter screens: splash, home, level_select, gameplay, achievements, settings
assets/levels/              level_001.json …
test/                       domain, data, game layout, levels, widget tests
tool/validate_levels.dart   CI gate: every level valid and solvable
docs/                       ARCHITECTURE.md, CONVENTIONS.md
```

See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) and [docs/CONVENTIONS.md](docs/CONVENTIONS.md).
