# Conventions

## Code
- Files are `snake_case.dart` and hold one public type each, with private helpers below it.
- Imports go in this order: dart, package, then relative. Use relative imports inside `lib/`.
- Prefer `final` and immutable models. Give models `copyWith`, `toJson` and `fromJson`.
- Never put game rules in widgets or Flame components. Add them to `domain/` and test them there.
- Don't allocate in `render()` or `update()`. Create Paints, Paths and Vector2s once and reuse them.
- Every `addListener` needs a matching `removeListener` (in `dispose` or `onRemove`).
- Put magic numbers in `GameConstants` or in level JSON.

## Feature folder template
```
features/<name>/
  <name>_screen.dart
  widgets/          private-to-feature widgets
```

## Adding a booster
1. Add a value to `Booster` in `domain/puzzle/booster.dart`.
2. Implement it in `PuzzleSession` and add a test in `test/domain/`.
3. Expose it in `GameController` and handle it in `GameplayScreen._useBooster`.
4. Add a button entry in `BoosterBar._items`.

## Adding a level
1. Add `assets/levels/level_NNN.json`.
2. Bump `GameConstants.levelCount`.
3. Run `dart run tool/validate_levels.dart`.

## Git and CI
- Work on short-lived branches and open a PR into `main`.
- CI must be green: `flutter analyze` with zero issues, `flutter test`, and level validation.
- Never commit keystores, `key.properties` or real ad unit IDs. Read those from local config.
