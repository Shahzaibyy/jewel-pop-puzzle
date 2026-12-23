# Architecture

## Layers and dependency rule

```
features (Flutter UI) ─┐
game (Flame)          ─┼─► domain (pure Dart)
data / services       ─┘
app (composition root) wires everything
```

Dependencies point **inward**. `domain/` imports nothing from Flutter, Flame,
`data/` or `services/`. That keeps rules deterministic and testable with plain
unit tests, and lets the same engine power the hint system, the level
validator and the game.

| Layer | Owns | Must not |
|---|---|---|
| `domain/` | Rules, state, events, level format, progression math | Import Flutter/Flame/plugins, do I/O |
| `game/` | Rendering, input, animation (Flame components) | Hold game rules or mutate state directly |
| `features/` | Screens, HUD, dialogs (Flutter) | Run per-frame logic |
| `data/` | Persistence, models, repositories | Know about widgets |
| `services/` | Audio, haptics, ads, analytics behind interfaces | Leak SDK types outside the folder |
| `app/` | Composition root, routes, DI | Contain feature logic |

## Gameplay data flow (unidirectional)

```
tap on GemComponent
  → GameController.tap(id)
    → PuzzleSession → PuzzleRules.tap → new immutable PuzzleState + [events]
    → onEvents(events)      → audio / haptics / analytics   (side effects)
    → notifyListeners()
        → JewelPopGame._sync → BoardComponent / TrayComponent reconcile to state
        → Flutter HUD (ListenableBuilder) rebuilds
```

Components never decide outcomes; they render the latest state. Undo, restart
and boosters therefore need no special rendering code.

## Flame practices used

- `CameraComponent.withFixedResolution(720×1280)`: one logical coordinate system, scaled to every screen.
- Content lives in the `World`; `viewfinder.anchor = Anchor.topLeft`.
- `HasGameReference<T>` instead of global singletons.
- `TapCallbacks` with a circular `containsLocalPoint` hit area.
- Effects (`ScaleEffect`, `MoveByEffect`) for feedback; `onComplete: removeFromParent`.
- Paints are allocated once per component, never inside `render`.
- The tray draws in one `render` pass instead of many child components.
- Flutter draws the background; the game's `backgroundColor()` is transparent.
- Listeners are removed in `onRemove` to avoid leaks.

## Flutter practices used

- `bootstrap()` installs `FlutterError.onError` and `platformDispatcher.onError`.
- Dependency injection through an `InheritedWidget` (`AppScope`), with no extra package.
- `ChangeNotifier` + `ListenableBuilder` for state; HUD rebuilds only on state change, not per frame.
- Named routes are kept in `AppRoutes`, and screens don't contain raw route strings.
- Storage, ads, audio and analytics sit behind interfaces with safe no-op defaults, so the app never blocks on them and tests need no plugins.

## Persistence

`PlayerProgress` and `GameSettings` are saved as versioned JSON in
`shared_preferences`. Corrupt data or an unknown schema falls back to defaults
and is logged, so the app never crashes on bad data. To change the schema, bump
`schemaVersion` and add a migration in `PlayerProgress.fromJson`.

## Ads

`AdService` is an interface, and `NoAdsService` is the default. Add AdMob
(google_mobile_ads + UMP consent) as a new implementation in `services/ads/`.
Frequency capping lives in `InterstitialPolicy` and is unit-tested. Rewarded
ads are always optional.

## Levels

`LevelCatalog` builds every level from its id with a fixed PRNG (mulberry32),
so the same id always gives the same board on every device and Dart version.
Each layout is a constructive multiset derangement of the solved board, and
`LevelSolver` (the greedy Euler-chain strategy that also powers Hint and
Magnet) must win it within the tray before the level is accepted; its move
count becomes par. `test/levels/catalog_test.dart` checks all levels in CI.
