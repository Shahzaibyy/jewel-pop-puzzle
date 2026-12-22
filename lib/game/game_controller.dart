import 'package:flutter/foundation.dart';

import '../domain/levels/level_def.dart';
import '../domain/puzzle/puzzle_event.dart';
import '../domain/puzzle/puzzle_rules.dart';
import '../domain/puzzle/puzzle_session.dart';
import '../domain/puzzle/puzzle_state.dart';

/// Bridge between Flutter UI, Flame and the pure domain.
///
/// Data flows one way: input -> controller -> new state -> listeners
/// (Flame components and Flutter HUD) re-render from state. Nothing else
/// mutates the puzzle.
class GameController extends ChangeNotifier {
  GameController(this.level, {this.onEvents})
    : session = PuzzleSession(PuzzleRules(level));

  final LevelDef level;
  final PuzzleSession session;

  /// Side effects (audio, haptics, analytics) hook in here.
  final void Function(List<PuzzleEvent> events)? onEvents;

  int? _hintedGem;
  bool _paused = false;

  PuzzleState get state => session.state;
  PuzzleStatus get status => session.status;
  int? get hintedGem => _hintedGem;
  bool get paused => _paused;
  bool get isOver =>
      status == PuzzleStatus.won || status == PuzzleStatus.lost;

  bool tap(int gemId) {
    if (_paused) return false;
    final events = session.tap(gemId);
    if (events == null) return false;
    _hintedGem = null;
    _emit(events);
    return true;
  }

  bool undo() => _change(session.undo);

  bool addExtraSlots() => _change(session.addExtraSlots);

  bool useHammer() {
    final events = session.useHammer();
    if (events == null) return false;
    _emit(events);
    return true;
  }

  bool showHint() {
    _hintedGem = session.useHint();
    notifyListeners();
    return _hintedGem != null;
  }

  void setPaused(bool value) {
    if (_paused == value) return;
    _paused = value;
    notifyListeners();
  }

  void restart() {
    session.restart();
    _hintedGem = null;
    _paused = false;
    notifyListeners();
  }

  bool _change(bool Function() action) {
    final ok = action();
    if (ok) {
      _hintedGem = null;
      notifyListeners();
    }
    return ok;
  }

  void _emit(List<PuzzleEvent> events) {
    onEvents?.call(events);
    notifyListeners();
  }
}
