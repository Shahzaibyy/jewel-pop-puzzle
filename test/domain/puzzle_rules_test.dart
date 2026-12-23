import 'package:flutter_test/flutter_test.dart';
import 'package:jewel_pop/domain/geometry/board_shapes.dart';
import 'package:jewel_pop/domain/levels/level_def.dart';
import 'package:jewel_pop/domain/puzzle/palette.dart';
import 'package:jewel_pop/domain/puzzle/puzzle_event.dart';
import 'package:jewel_pop/domain/puzzle/puzzle_rules.dart';
import 'package:jewel_pop/domain/puzzle/puzzle_session.dart';
import 'package:jewel_pop/domain/puzzle/puzzle_state.dart';

/// 2x2-per-quadrant board (16 slots, 4 regions) with one swap between the
/// red (0) and blue (1) regions.
LevelDef _level({List<StoneDef> stones = const [], int tray = 4, int? moveLimit}) {
  final geo = BoardShapes.build(ShapeKind.quads, regions: 4, density: 2);
  final layout = List<int>.of(geo.slotRegion);
  final red = geo.regions[0].slots.first;
  final blue = geo.regions[1].slots.first;
  layout[red] = 1;
  layout[blue] = 0;
  return LevelDef(
    id: 1,
    shape: ShapeKind.quads,
    regions: 4,
    density: 2,
    palette: Palette.classic,
    trayCapacity: tray,
    par: PuzzleRules.eulerPar(layout, geo.slotRegion, 4),
    layout: layout,
    moveLimit: moveLimit,
    stones: stones,
  );
}

void main() {
  test('a swap takes par = 3: tray, direct, tray back', () {
    final level = _level();
    final rules = PuzzleRules(level);
    expect(level.par, 3);
    var s = rules.initialState();
    final red = level.geometry.regions[0].slots.first;
    final blue = level.geometry.regions[1].slots.first;

    // Blue gem in red region: no hole in blue yet -> tray.
    var r = rules.apply(s, BoardMove(red));
    expect(r.events.single, isA<GemToTray>());
    s = r.state;
    expect(s.tray, hasLength(1));

    // Red gem in blue region flies straight into the new red hole.
    r = rules.apply(s, BoardMove(blue));
    expect(r.events.whereType<GemHome>(), hasLength(1));
    expect(r.events.whereType<RegionSorted>().single.region, 0);
    s = r.state;

    // Tray gem goes home; board solved.
    s = rules.apply(s, const TrayMove(0)).state;
    expect(rules.status(s), PuzzleStatus.won);
    expect(s.moves, level.par);
  });

  test('gems already home cannot be lifted', () {
    final level = _level();
    final rules = PuzzleRules(level);
    final home = level.geometry.regions[2].slots.first;
    expect(rules.canMove(rules.initialState(), BoardMove(home)), isFalse);
  });

  test('stones lock a region until enough gems land home', () {
    final level = _level(stones: [const StoneDef(region: 1, hits: 1)]);
    final rules = PuzzleRules(level);
    final blue = level.geometry.regions[1].slots.first;
    final red = level.geometry.regions[0].slots.first;
    var s = rules.initialState();
    expect(rules.canMove(s, BoardMove(blue)), isFalse);
    s = rules.apply(s, BoardMove(red)).state; // to tray (blue region locked)
    expect(rules.status(s), PuzzleStatus.lost); // nothing can land: stuck
    final session = PuzzleSession(rules);
    session.play(BoardMove(red));
    expect(session.smash(1)!.single, isA<StoneBroken>());
    expect(rules.canMove(session.state, BoardMove(blue)), isTrue);
  });

  test('undo restores the previous state; extra slots grow the tray once', () {
    final level = _level(tray: 1);
    final session = PuzzleSession(PuzzleRules(level));
    final red = level.geometry.regions[0].slots.first;
    session.play(BoardMove(red));
    expect(session.state.trayFull, isTrue);
    expect(session.addExtraSlots(), isTrue);
    expect(session.addExtraSlots(), isFalse);
    expect(session.state.trayCapacity, 1 + PuzzleSession.extraSlotAmount);
    expect(session.undo(), isTrue);
    expect(session.state.tray, isEmpty);
    expect(session.state.trayCapacity, 1 + PuzzleSession.extraSlotAmount);
  });

  test('magnet finishes a small board for free', () {
    final session = PuzzleSession(PuzzleRules(_level()));
    expect(session.magnet(), isNotNull);
    expect(session.status, PuzzleStatus.won);
    expect(session.state.moves, 0);
  });

  test('running out of moves loses; +5 moves revives', () {
    final level = _level(moveLimit: 2);
    final rules = PuzzleRules(level);
    final session = PuzzleSession(rules);
    final red = level.geometry.regions[0].slots.first;
    final blue = level.geometry.regions[1].slots.first;
    session
      ..play(BoardMove(red))
      ..play(BoardMove(blue));
    expect(session.status, PuzzleStatus.lost);
    expect(rules.lossReason(session.state), LossReason.outOfMoves);
    session.addMoves(PuzzleSession.extraMoves);
    expect(session.status, PuzzleStatus.playing);
    session.play(const TrayMove(0));
    expect(session.status, PuzzleStatus.won);
  });
}
