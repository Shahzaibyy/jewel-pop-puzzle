import '../levels/level_solver.dart';
import 'booster.dart';
import 'puzzle_event.dart';
import 'puzzle_rules.dart';
import 'puzzle_state.dart';

/// Mutable play-through of one level: current state, undo stack and
/// booster bookkeeping. The game layer only talks to this class.
class PuzzleSession {
  PuzzleSession(this.rules) : _state = rules.initialState();

  static const extraSlotAmount = 4;
  static const magnetMoves = 5;
  static const extraMoves = 5;

  final PuzzleRules rules;
  late final LevelSolver _solver = LevelSolver(rules);
  PuzzleState _state;
  final List<PuzzleState> _history = [];
  final Map<Booster, int> _used = {};
  bool _extraSlotsActive = false;
  int _peakTray = 0;

  PuzzleState get state => _state;
  PuzzleStatus get status => rules.status(_state);
  bool get canUndo => _history.isNotEmpty;
  bool get extraSlotsActive => _extraSlotsActive;
  bool get hasIntactStone => _state.stoneHits.values.any((h) => h > 0);
  int get peakTray => _peakTray;
  int boostersUsed() => _used.values.fold(0, (a, b) => a + b);

  List<PuzzleEvent>? play(Move move) {
    if (!rules.canMove(_state, move)) return null;
    final result = rules.apply(_state, move);
    _history.add(_state);
    _commit(result.state);
    return result.events;
  }

  bool undo() {
    if (_history.isEmpty) return false;
    _state = _history.removeLast();
    _count(Booster.undo);
    return true;
  }

  /// Opens [extraSlotAmount] tray slots once per attempt. Revives a lost
  /// game ("Bracket Full!").
  bool addExtraSlots() {
    if (_extraSlotsActive) return false;
    _extraSlotsActive = true;
    int grow(int c) => c + extraSlotAmount;
    _state = _state.copyWith(trayCapacity: grow(_state.trayCapacity));
    for (var i = 0; i < _history.length; i++) {
      _history[i] = _history[i].copyWith(trayCapacity: grow(_history[i].trayCapacity));
    }
    _count(Booster.extraSlots);
    return true;
  }

  /// "+N Moves": raises the move limit (revives an out-of-moves loss).
  void addMoves(int n) {
    _state = _state.copyWith(moveLimit: _state.moveLimit + n);
    for (var i = 0; i < _history.length; i++) {
      _history[i] = _history[i].copyWith(moveLimit: _history[i].moveLimit + n);
    }
  }

  /// Smashes the stone on [region]. Not undoable (it is a paid booster), so
  /// the stone is removed from history too.
  List<PuzzleEvent>? smash(int region) {
    if (!_state.isStoneIntact(region)) return null;
    final result = rules.smash(_state, region);
    _state = result.state;
    for (var i = 0; i < _history.length; i++) {
      _history[i] = _history[i].copyWith(stoneHits: {..._history[i].stoneHits, region: 0});
    }
    _count(Booster.hammer);
    return result.events;
  }

  /// Best next move, or null when there is none.
  Move? hint({bool count = true}) {
    final move = _solver.nextMove(_state);
    if (move != null && count) _count(Booster.hint);
    return move;
  }

  /// Plays up to [magnetMoves] best moves for free. Returns all events.
  List<PuzzleEvent>? magnet() {
    final events = <PuzzleEvent>[];
    for (var i = 0; i < magnetMoves; i++) {
      final move = _solver.nextMove(_state);
      if (move == null) break;
      final result = rules.apply(_state, move, countMove: false);
      if (i == 0) _history.add(_state);
      _commit(result.state);
      events.addAll(result.events);
      if (status != PuzzleStatus.playing) break;
    }
    if (events.isEmpty) return null;
    _count(Booster.magnet);
    return events;
  }

  void restart() {
    _state = rules.initialState();
    _history.clear();
    _used.clear();
    _extraSlotsActive = false;
    _peakTray = 0;
  }

  void _commit(PuzzleState next) {
    _state = next;
    if (next.tray.length > _peakTray) _peakTray = next.tray.length;
  }

  void _count(Booster b) => _used[b] = (_used[b] ?? 0) + 1;
}
