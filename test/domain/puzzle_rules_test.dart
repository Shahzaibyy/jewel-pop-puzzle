import 'package:flutter_test/flutter_test.dart';
import 'package:jewel_pop/domain/puzzle/gem_color.dart';
import 'package:jewel_pop/domain/puzzle/puzzle_event.dart';
import 'package:jewel_pop/domain/puzzle/puzzle_rules.dart';
import 'package:jewel_pop/domain/puzzle/puzzle_state.dart';

import '../helpers/fixtures.dart';

void main() {
  PuzzleState play(PuzzleRules rules, List<int> taps) {
    var s = rules.initialState();
    for (final id in taps) {
      s = rules.tap(s, id).state;
    }
    return s;
  }

  test('tapping a gem moves it to the tray', () {
    final rules = PuzzleRules(simpleLevel());
    final r = rules.tap(rules.initialState(), 1);
    expect(r.state.tray, [GemColor.red]);
    expect(r.state.board.length, 5);
    expect(r.state.moves, 1);
    expect((r.events.single as GemCollected).traySlot, 0);
  });

  test('same colors are grouped in the tray', () {
    final rules = PuzzleRules(simpleLevel());
    final s = play(rules, [1, 3]);
    final r = rules.tap(s, 2);
    expect(r.state.tray, [GemColor.red, GemColor.red, GemColor.blue]);
    expect((r.events.first as GemCollected).traySlot, 1);
  });

  test('three of a color pop', () {
    final rules = PuzzleRules(simpleLevel());
    final s = play(rules, [1, 3, 2]);
    final r = rules.tap(s, 5);
    expect(r.events.whereType<GemsMatched>().single.color, GemColor.red);
    expect(r.state.tray, [GemColor.blue]);
  });

  test('clearing everything wins', () {
    final rules = PuzzleRules(simpleLevel());
    final s = play(rules, [1, 2, 5, 3, 4, 6]);
    expect(rules.status(s), PuzzleStatus.won);
  });

  test('full tray loses', () {
    final rules = PuzzleRules(simpleLevel(trayCapacity: 3));
    final s = play(rules, [1, 3, 2]);
    expect(rules.status(s), PuzzleStatus.lost);
    expect(rules.canTap(s, 5), isFalse);
  });

  test('gems under an intact stone are locked', () {
    final rules = PuzzleRules(stoneLevel());
    final s = rules.initialState();
    expect(rules.canTap(s, 4), isFalse);
    expect(() => rules.tap(s, 4), throwsStateError);
  });

  test('stone auto-breaks when no free gem is left', () {
    final rules = PuzzleRules(stoneLevel());
    final s = play(rules, [1, 2]);
    final r = rules.tap(s, 3);
    expect(r.events.whereType<StoneBroken>().single.stoneId, 's1');
    expect(r.state.intactStones, isEmpty);
    expect(rules.canTap(r.state, 4), isTrue);
  });

  test('hint prefers the color closest to a match', () {
    final rules = PuzzleRules(simpleLevel());
    final s = play(rules, [3]);
    final hinted = rules.hint(s);
    expect(s.gemById(hinted!)!.color, GemColor.blue);
  });
}
