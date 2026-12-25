# Jewelwise: Gem Sort Puzzle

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
```

## Gameplay

Jewelwise: Gem Sort Puzzle. Every color has a home region on the board.
Tap a gem sitting in the wrong region: it flies to a free hole in its home
region, or waits in the bracket (tray) until one opens. Sort the whole board
to win; a full bracket with no legal move loses ("Bracket Full!").
Stones lock a region until enough gems land home (or the Hammer breaks them).
Boosters: Hint, Undo, +4 Slots, Magnet, Hammer. 150 generated levels across
quadrant, stripe, heart, star, diamond and pixel-art boards.

## Project structure

```
lib/
  main.dart                 entry: bootstrap(JewelPopApp)
  bootstrap.dart            error handlers, orientation, builds AppServices
  app/                      app root, routes, DI (AppScope / AppServices)
  core/                     constants, theme, logger, shared widgets
  domain/                   PURE DART — no Flutter, no Flame
    geometry/               Vec2, Polygon, BoardShapes
    puzzle/                 PuzzleState, PuzzleRules, PuzzleSession, events
    levels/                 LevelDef, LevelCatalog (generator), LevelSolver
    progression/            star rating, coin rewards, gem collection
  data/                     storage abstraction, models, repositories, ProgressController
  services/                 audio, haptics, ads, analytics (interfaces + safe defaults)
  game/                     Flame: JewelPopGame, GameController bridge, components, layout
  features/                 Flutter screens: splash, shell (home/levels/shop), gameplay, settings, daily, collection, boosts
test/                       domain, data, levels, widget tests
docs/                       ARCHITECTURE.md, CONVENTIONS.md
```

See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) and [docs/CONVENTIONS.md](docs/CONVENTIONS.md).
