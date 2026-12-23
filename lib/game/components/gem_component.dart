import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/extensions.dart';

/// One gem. Knows nothing about rules: it renders its image, flies to the
/// target the game gives it, and reports taps.
///
/// Motion model (all in [update], no allocation):
/// - Flight: position follows a parabolic arc between start and target,
///   timed with an ease-in-out cubic. Arc height grows with distance
///   (h = 0.22·d, capped), so long throws loft and short hops stay flat.
/// - Landing: a damped spring on a "squash" coordinate q drives
///   squash-and-stretch (sx = s·(1+q), sy = s·(1−q)), so area stays roughly
///   constant. Integrated with semi-implicit Euler at a fixed 240 Hz step,
///   which is stable for these stiffness values on any frame rate.
/// - Pulse: the same spring takes impulses for "region sorted" waves.
/// - Crush: scale up, then shrink to nothing while spinning (win cascade).
class GemComponent extends SpriteComponent with TapCallbacks {
  GemComponent({required this.gemId, required Sprite sprite, required this.onTapped})
    : super(sprite: sprite, anchor: Anchor.center, priority: 1);

  final int gemId;
  final void Function(int gemId) onTapped;

  static const _dt = 1 / 240;
  static const _stiffness = 520.0; // k
  static const _damping = 11.0; // c (ζ ≈ 0.24: lively but settles in ~0.4 s)

  // Flight state.
  final Vector2 _from = Vector2.zero();
  final Vector2 _to = Vector2.zero();
  double _flightT = 1; // 0..1, 1 = landed
  double _flightDuration = 0.3;
  double _delay = 0;
  double _arc = 0;
  double _fromScale = 1;
  double _baseScale = 1;
  bool _hasTarget = false;

  // Spring state (squash coordinate).
  double _q = 0;
  double _qv = 0;
  double _accumulator = 0;

  // Shake (refused tap): damped sine on x.
  double _shakeT = -1;

  // Crush (win cascade).
  double _crushDelay = -1;
  double _crushT = -1;
  void Function()? _onCrushed;

  bool hiddenUnderStone = false;
  bool get flying => _flightT < 1;
  bool get crushed => _crushT >= 1;

  /// Moves to [target] at [scaleTo]; animates if [animate], else snaps.
  void goTo(Vector2 target, double scaleTo, {required bool animate, double delay = 0}) {
    if (_hasTarget && _to.distanceTo(target) < 0.5 && _baseScale == scaleTo) return;
    _hasTarget = true;
    if (!animate) {
      _to.setFrom(target);
      position.setFrom(target);
      _baseScale = scaleTo;
      _flightT = 1;
      _applyScale();
      return;
    }
    _from.setFrom(position);
    _to.setFrom(target);
    _fromScale = _baseScale;
    _baseScale = scaleTo;
    final d = _from.distanceTo(_to);
    _arc = math.min(d * 0.22, 140);
    _flightDuration = (0.2 + d / 2400).clamp(0.2, 0.46);
    _delay = delay;
    _flightT = 0;
    priority = 5; // fly above everything else
  }

  /// Gives the squash spring a kick (positive = stretch tall first).
  void pulse(double strength, {double delay = 0}) {
    if (delay <= 0) {
      _qv += strength;
    } else {
      _pendingPulse = strength;
      _pendingPulseDelay = delay;
    }
  }

  double _pendingPulse = 0;
  double _pendingPulseDelay = -1;

  /// Small side-to-side shake for a refused tap.
  void shake() => _shakeT = 0;

  /// Win cascade: pop after [delay], then call [onCrushed] once.
  void crush(double delay, void Function() onCrushed) {
    _crushDelay = delay;
    _onCrushed = onCrushed;
  }

  @override
  void update(double dt) {
    super.update(dt);
    // Flight.
    if (_flightT < 1) {
      if (_delay > 0) {
        _delay -= dt;
      } else {
        _flightT = math.min(1, _flightT + dt / _flightDuration);
        final e = _easeInOutCubic(_flightT);
        final lift = _arc * 4 * e * (1 - e); // parabola, peak at e = 0.5
        position
          ..setFrom(_from)
          ..lerp(_to, e)
          ..y -= lift;
        _currentScale = _fromScale + (_baseScale - _fromScale) * e;
        // Stretch along the motion while airborne.
        _q = -0.12 * math.sin(math.pi * e);
        if (_flightT >= 1) {
          position.setFrom(_to);
          _currentScale = _baseScale;
          priority = 1;
          _qv -= 5.5; // landing squash impulse
        }
      }
    }
    // Delayed pulse.
    if (_pendingPulseDelay >= 0) {
      _pendingPulseDelay -= dt;
      if (_pendingPulseDelay < 0) _qv += _pendingPulse;
    }
    // Spring, fixed step.
    if (_flightT >= 1) {
      _accumulator += math.min(dt, 0.05);
      while (_accumulator >= _dt) {
        final a = -_stiffness * _q - _damping * _qv;
        _qv += a * _dt; // semi-implicit Euler: velocity first,
        _q += _qv * _dt; // then position with the new velocity
        _accumulator -= _dt;
      }
      if (_q.abs() < 1e-4 && _qv.abs() < 1e-3) {
        _q = 0;
        _qv = 0;
      }
    }
    // Shake.
    var shakeX = 0.0;
    if (_shakeT >= 0) {
      _shakeT += dt;
      shakeX = 7 * math.exp(-_shakeT * 14) * math.sin(_shakeT * 55);
      if (_shakeT > 0.35) _shakeT = -1;
    }
    if (shakeX != 0 && _flightT >= 1) position.x = _to.x + shakeX;
    // Crush.
    var crushScale = 1.0;
    if (_crushDelay >= 0) {
      _crushDelay -= dt;
      if (_crushDelay < 0) _crushT = 0;
    }
    if (_crushT >= 0 && _crushT < 1) {
      _crushT = math.min(1, _crushT + dt / 0.22);
      // Swell to 1.35x, then collapse to zero.
      crushScale = _crushT < 0.4 ? 1 + 0.35 * (_crushT / 0.4) : 1.35 * (1 - (_crushT - 0.4) / 0.6);
      angle = _crushT * 1.2;
      if (_crushT >= 1) {
        _onCrushed?.call();
        _onCrushed = null;
      }
    } else if (_crushT >= 1) {
      crushScale = 0;
    }
    _applyScale(crushScale);
  }

  double _currentScale = 1;

  void _applyScale([double extra = 1]) {
    if (_flightT >= 1) _currentScale = _baseScale;
    final s = _currentScale * extra;
    final q = _q.clamp(-0.35, 0.35);
    scale.setValues(s * (1 + q), s * (1 - q));
  }

  static double _easeInOutCubic(double t) =>
      t < 0.5 ? 4 * t * t * t : 1 - math.pow(-2 * t + 2, 3) / 2;

  @override
  void render(Canvas canvas) {
    if (hiddenUnderStone || crushed) return;
    super.render(canvas);
  }

  @override
  bool containsLocalPoint(Vector2 point) {
    if (hiddenUnderStone || _crushT >= 0) return false;
    // Slightly generous circular hit area for small boards.
    final c = size / 2;
    return point.distanceTo(c) <= size.x * 0.62;
  }

  @override
  void onTapDown(TapDownEvent event) => onTapped(gemId);
}
