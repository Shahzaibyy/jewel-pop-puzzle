import 'booster.dart';
import 'puzzle_event.dart';
import 'puzzle_rules.dart';
import 'puzzle_state.dart';

/// Mutable play-through of one level: current state, undo stack and
/// booster bookkeeping. The game layer only talks to this class.
class PuzzleSession {
  PuzzleSession(this.rules) : _state = rules.initialState();

  static const extraSlotAmount = 4;

  final PuzzleRules rules;
  PuzzleState _state;
  final List<PuzzleState> _history = [];
  final Map<Booster, int> _used = {};
  bool _extraSlotsActive = false;

  PuzzleState get state => _state;
  PuzzleStatus get status => rules.status(_state);
  bool get canUndo => _history.isNotEmpty;
  bool get extraSlotsActive => _extraSlotsActive;
  int boostersUsed() => _used.values.fold(0, (a, b) => a + b);

  List<PuzzleEvent>? tap(int gemId) {
    if (!rules.canTap(_state, gemId)) return null;
    final result = rules.tap(_state, gemId);
    _history.add(_state);
    _state = result.state;
    return result.events;
  }

  bool undo() {
    if (_history.isEmpty) return false;
    _state = _history.removeLast();
    _count(Booster.undo);
    return true;
  }

  /// Adds [extraSlotAmount] tray slots once per attempt. Revives a lost game.
  bool addExtraSlots() {
    if (_extraSlotsActive) return false;
    _extraSlotsActive = true;
    _state = _state.copyWith(
      trayCapacity: _state.trayCapacity + extraSlotAmount,
    );
    for (var i = 0; i < _history.length; i++) {
      _history[i] = _history[i].copyWith(
        trayCapacity: _history[i].trayCapacity + extraSlotAmount,
      );
    }
    _count(Booster.extraSlots);
    return true;
  }

  /// Breaks the first intact stone. Not undoable (it is a paid booster).
  List<PuzzleEvent>? useHammer() {
    if (_state.intactStones.isEmpty) return null;
    final stoneId = rules.level.stones
        .map((s) => s.id)
        .firstWhere(_state.intactStones.contains);
    final result = rules.breakStone(_state, stoneId);
    _state = result.state;
    for (var i = 0; i < _history.length; i++) {
      final stones = Set<String>.of(_history[i].intactStones)..remove(stoneId);
      _history[i] = _history[i].copyWith(intactStones: stones);
    }
    _count(Booster.hammer);
    return result.events;
  }

  int? useHint() {
    final gemId = rules.hint(_state);
    if (gemId != null) _count(Booster.hint);
    return gemId;
  }

  void restart() {
    _state = rules.initialState();
    _history.clear();
    _used.clear();
    _extraSlotsActive = false;
  }

  void _count(Booster b) => _used[b] = (_used[b] ?? 0) + 1;
}
