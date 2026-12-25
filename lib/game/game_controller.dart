import 'package:flutter/foundation.dart';

import '../domain/levels/level_def.dart';
import '../domain/puzzle/puzzle_event.dart';
import '../domain/puzzle/puzzle_rules.dart';
import '../domain/puzzle/puzzle_session.dart';
import '../domain/puzzle/puzzle_state.dart';

/// Why a tap did nothing, so the UI can explain it.
enum TapRefusal { alreadyHome, locked, trayFull, noHole, paused }

/// Bridge between Flutter UI, Flame and the pure domain.
///
/// Data flows one way: input -> controller -> new state -> listeners
/// (Flame components and Flutter HUD) re-render from state. Nothing else
/// mutates the puzzle.
class GameController extends ChangeNotifier {
  GameController(this.level, {this.onEvents, this.onRefused})
    : rules = PuzzleRules(level),
      session = PuzzleSession(PuzzleRules(level));

  final LevelDef level;
  final PuzzleRules rules;
  final PuzzleSession session;

  /// Side effects (audio, haptics, analytics) hook in here.
  final void Function(List<PuzzleEvent> events)? onEvents;
  final void Function(TapRefusal reason, int gemId)? onRefused;

  Move? _hint;
  bool _paused = false;
  bool _hammerMode = false;

  /// Events of the latest change, tagged with [eventSerial] so the game can
  /// play effects exactly once.
  List<PuzzleEvent> lastEvents = const [];
  int eventSerial = 0;

  /// Consecutive moves that sent a gem home without using the bracket.
  /// Drives rising land pitch and "Great!/Sweet!" callouts.
  int combo = 0;

  PuzzleState get state => session.state;
  PuzzleStatus get status => session.status;
  Move? get hint => _hint;
  bool get paused => _paused;
  bool get hammerMode => _hammerMode;
  bool get isOver => status != PuzzleStatus.playing;
  LossReason get lossReason => rules.lossReason(state);

  /// Colors not yet fully sorted.
  int get unsortedRegions {
    var n = 0;
    for (var r = 0; r < level.geometry.regions.length; r++) {
      if (!rules.isRegionSorted(state, r)) n++;
    }
    return n;
  }

  /// Few moves left or a nearly full bracket: the "intense" state.
  bool get inDanger {
    if (isOver) return false;
    final s = state;
    final trayLeft = s.trayCapacity - s.tray.length;
    return s.movesLeft <= 3 || (s.tray.isNotEmpty && trayLeft <= 1);
  }

  void addMoves(int n) {
    session.addMoves(n);
    notifyListeners();
  }

  /// Board slot index or tray index of a gem.
  ({int? slot, int? tray}) whereIs(int gemId) {
    final slot = state.slotOfGem(gemId);
    if (slot != null) return (slot: slot, tray: null);
    final t = state.tray.indexOf(gemId);
    return (slot: null, tray: t < 0 ? null : t);
  }

  /// The single input entry point: the player tapped gem [gemId].
  bool tapGem(int gemId) {
    if (_paused || isOver) return false;
    final at = whereIs(gemId);
    final Move move;
    if (at.slot != null) {
      final slot = at.slot!;
      if (state.isStoneIntact(rules.slotRegion[slot])) {
        onRefused?.call(TapRefusal.locked, gemId);
        return false;
      }
      if (!rules.isMisplaced(state, slot)) {
        onRefused?.call(TapRefusal.alreadyHome, gemId);
        return false;
      }
      move = BoardMove(slot);
    } else if (at.tray != null) {
      move = TrayMove(at.tray!);
    } else {
      return false;
    }
    if (!rules.canMove(state, move)) {
      onRefused?.call(move is TrayMove ? TapRefusal.noHole : TapRefusal.trayFull, gemId);
      return false;
    }
    final events = session.play(move);
    if (events == null) return false;
    _hint = null;
    _emit(events);
    return true;
  }

  /// Hammer: smash the stone on [region] (only while [hammerMode]).
  bool smash(int region) {
    if (!_hammerMode) return false;
    final events = session.smash(region);
    if (events == null) return false;
    _hammerMode = false;
    _emit(events);
    return true;
  }

  void setHammerMode(bool on) {
    if (_hammerMode == on) return;
    _hammerMode = on;
    notifyListeners();
  }

  bool undo() => _change(session.undo);

  bool addExtraSlots() => _change(session.addExtraSlots);

  bool magnet() {
    final events = session.magnet();
    if (events == null) return false;
    _hint = null;
    _emit(events);
    return true;
  }

  bool showHint() {
    _hint = session.hint();
    notifyListeners();
    return _hint != null;
  }

  /// Gem the current hint points at.
  int? get hintedGem => switch (_hint) {
    BoardMove(:final slot) => state.slots[slot],
    TrayMove(:final index) => index < state.tray.length ? state.tray[index] : null,
    null => null,
  };

  void setPaused(bool value) {
    if (_paused == value) return;
    _paused = value;
    notifyListeners();
  }

  void restart() {
    session.restart();
    _hint = null;
    _paused = false;
    _hammerMode = false;
    lastEvents = const [];
    combo = 0;
    eventSerial++;
    notifyListeners();
  }

  bool _change(bool Function() action) {
    final ok = action();
    if (ok) {
      _hint = null;
      notifyListeners();
    }
    return ok;
  }

  void _emit(List<PuzzleEvent> events) {
    if (events.any((e) => e is GemToTray)) {
      combo = 0;
    } else if (events.any((e) => e is GemHome)) {
      combo++;
    }
    lastEvents = events;
    eventSerial++;
    onEvents?.call(events);
    notifyListeners();
  }
}
