import 'package:flutter_test/flutter_test.dart';
import 'package:jewel_pop/domain/puzzle/puzzle_rules.dart';
import 'package:jewel_pop/domain/puzzle/puzzle_session.dart';
import 'package:jewel_pop/domain/puzzle/puzzle_state.dart';

import '../helpers/fixtures.dart';

void main() {
  test('undo restores the previous state', () {
    final session = PuzzleSession(PuzzleRules(simpleLevel()));
    final before = session.state;
    session.tap(1);
    expect(session.undo(), isTrue);
    expect(identical(session.state, before), isTrue);
    expect(session.undo(), isFalse);
    expect(session.boostersUsed(), 1);
  });

  test('extra slots revive a lost game, once only', () {
    final session = PuzzleSession(PuzzleRules(simpleLevel(trayCapacity: 3)));
    for (final id in [1, 3, 2]) {
      session.tap(id);
    }
    expect(session.status, PuzzleStatus.lost);
    expect(session.addExtraSlots(), isTrue);
    expect(session.status, PuzzleStatus.playing);
    expect(session.state.trayCapacity, 3 + PuzzleSession.extraSlotAmount);
    expect(session.addExtraSlots(), isFalse);
  });

  test('hammer breaks the stone and survives undo', () {
    final session = PuzzleSession(PuzzleRules(stoneLevel()));
    session.tap(1);
    expect(session.useHammer(), isNotNull);
    expect(session.state.intactStones, isEmpty);
    session.undo();
    expect(session.state.intactStones, isEmpty);
    expect(session.useHammer(), isNull);
  });

  test('illegal tap returns null and changes nothing', () {
    final session = PuzzleSession(PuzzleRules(stoneLevel()));
    expect(session.tap(4), isNull);
    expect(session.canUndo, isFalse);
  });

  test('restart resets everything', () {
    final session = PuzzleSession(PuzzleRules(simpleLevel()))
      ..tap(1)
      ..addExtraSlots()
      ..restart();
    expect(session.state.moves, 0);
    expect(session.extraSlotsActive, isFalse);
    expect(session.boostersUsed(), 0);
  });
}
